#!/usr/bin/env python3
"""Zero-dependency validator for arch-skills repository integrity and governance."""

from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILLS_DIR = ROOT / "skills"

ERRORS: list[str] = []

FRAMEWORK_LOCKIN_PATTERNS = [
    r"\bReact\b",
    r"\bVue\b",
    r"\bTailwind\b",
    r"\bframer-motion\b",
    r"motion/react",
    r"\bFlutter\b",
    r"\bElectron\b",
    r"\bTauri\b",
    r"@number-flow",
    r"\bcmdk\b",
    r"\bsonner\b",
    r"\brecharts\b",
]

PRIVATE_KEY_RE = re.compile(r"BEGIN (?:RSA |EC |DSA |OPENSSH |PGP )?PRIVATE KEY")
TOKEN_RE = re.compile(
    r"(?:ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|AKIA[0-9A-Z]{16}|sk-[A-Za-z0-9_-]{24,})"
)
REL_LINK_RE = re.compile(r"\]\((\./[^)#]+|\.\./[^)#]+)\)")
INLINE_CODE_RE = re.compile(r"`[^`\n]+`")


def err(msg: str) -> None:
    ERRORS.append(msg)
    print(f"[FAIL] {msg}")


def ok(msg: str) -> None:
    print(f"[PASS] {msg}")


def parse_frontmatter(text: str) -> dict[str, str]:
    if not text.startswith("---\n"):
        return {}
    end = text.find("\n---\n", 4)
    if end == -1:
        return {}
    block = text[4:end]
    result: dict[str, str] = {}
    key: str | None = None
    buf: list[str] = []
    for raw in block.splitlines():
        if raw and not raw[0].isspace() and ":" in raw:
            if key is not None:
                result[key] = " ".join(s.strip() for s in buf if s.strip()).strip()
            k, v = raw.split(":", 1)
            key = k.strip()
            val = v.strip()
            buf = [] if val in (">-", ">", "|", "|-", "") else [val]
        elif key is not None:
            buf.append(raw)
    if key is not None:
        result[key] = " ".join(s.strip() for s in buf if s.strip()).strip()
    return result


def validate_license() -> None:
    lic = ROOT / "LICENSE"
    if not lic.is_file():
        err("Missing root LICENSE file.")
        return
    txt = lic.read_text(encoding="utf-8")
    if "MITNC-1.0" not in txt:
        err("LICENSE does not contain MITNC-1.0 identifier.")
    else:
        ok("LICENSE verified (MITNC-1.0).")


def validate_skills() -> list[str]:
    if not SKILLS_DIR.is_dir():
        err("Missing skills/ directory.")
        return []
    skill_dirs = sorted(p for p in SKILLS_DIR.iterdir() if p.is_dir())
    if not skill_dirs:
        err("No skills found under skills/.")
        return []
    skill_names: list[str] = []
    for d in skill_dirs:
        name = d.name
        skill_names.append(name)
        skill_md = d / "SKILL.md"
        if not skill_md.is_file():
            err(f"Skill '{name}' is missing SKILL.md.")
            continue
        fm = parse_frontmatter(skill_md.read_text(encoding="utf-8"))
        if fm.get("name") != name:
            err(f"Skill '{name}' frontmatter name ({fm.get('name')!r}) != directory name.")
        elif not fm.get("description"):
            err(f"Skill '{name}' frontmatter description is empty.")
        else:
            ok(f"Skill frontmatter valid: {name}")
    return skill_names


def validate_links_and_independence(skill_names: list[str]) -> None:
    broken = 0
    cross_refs = 0
    lockin_hits = 0

    for path in sorted(ROOT.rglob("*.md")):
        if ".git" in path.parts:
            continue
        txt = path.read_text(encoding="utf-8")
        # Relative links (ignore inline code examples like `[English](./README.md)`)
        txt_no_code = INLINE_CODE_RE.sub("", txt)
        for m in REL_LINK_RE.finditer(txt_no_code):
            target = (path.parent / m.group(1)).resolve()
            if not target.exists():
                err(f"Broken relative link in {path.relative_to(ROOT)}: {m.group(1)}")
                broken += 1
        # Check skill independence (skills must not reference sibling skill names)
        if SKILLS_DIR in path.parents:
            rel = path.relative_to(SKILLS_DIR)
            own_skill = rel.parts[0]
            for other in skill_names:
                if other != own_skill and other in txt:
                    err(f"Cross-skill reference in {path.relative_to(ROOT)}: mentions '{other}'")
                    cross_refs += 1
            if own_skill == "motion-experience-architecture":
                for pat in FRAMEWORK_LOCKIN_PATTERNS:
                    if re.search(pat, txt, flags=re.IGNORECASE):
                        err(f"Framework lock-in term ({pat}) found in {path.relative_to(ROOT)}")
                        lockin_hits += 1

    if broken == 0:
        ok("All Markdown relative links are valid.")
    if cross_refs == 0:
        ok("All skills are strictly independent (zero cross-skill references).")
    if lockin_hits == 0:
        ok("motion-experience-architecture verified framework-agnostic.")


def validate_shell_scripts() -> None:
    bash = shutil.which("bash")
    sh_files = sorted(p for p in ROOT.rglob("*.sh") if ".git" not in p.parts)
    if not sh_files:
        return
    if not bash:
        print("[WARN] bash not found; skipping shell syntax checks.")
        return
    bad = 0
    for sh in sh_files:
        res = subprocess.run([bash, "-n", str(sh)], capture_output=True, text=True)
        if res.returncode != 0:
            err(f"Shell syntax error in {sh.relative_to(ROOT)}: {res.stderr.strip()}")
            bad += 1
    if bad == 0:
        ok(f"All {len(sh_files)} shell script(s) pass bash -n syntax check.")


def validate_no_secrets() -> None:
    hits = 0
    skip_suffixes = {".png", ".jpg", ".jpeg", ".gif", ".ico", ".gz", ".zip"}
    for path in sorted(ROOT.rglob("*")):
        if not path.is_file() or ".git" in path.parts:
            continue
        if path.suffix.lower() in skip_suffixes:
            continue
        if path.resolve() == Path(__file__).resolve():
            continue
        try:
            txt = path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        if PRIVATE_KEY_RE.search(txt):
            err(f"Private key block header detected in {path.relative_to(ROOT)}")
            hits += 1
        if TOKEN_RE.search(txt):
            err(f"High-confidence API token prefix detected in {path.relative_to(ROOT)}")
            hits += 1
    if hits == 0:
        ok("Zero private key headers or high-confidence token prefixes found.")


def main() -> int:
    print(f"=== Validating arch-skills at {ROOT} ===")
    validate_license()
    skill_names = validate_skills()
    validate_links_and_independence(skill_names)
    validate_shell_scripts()
    validate_no_secrets()
    if ERRORS:
        print(f"=== Validation FAILED ({len(ERRORS)} error(s)) ===")
        return 1
    print("=== Validation PASSED ===")
    return 0


if __name__ == "__main__":
    os.chdir(ROOT)
    sys.exit(main())
