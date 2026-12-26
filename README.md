# arch-skills

English | [简体中文](./README.zh-CN.md)

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-111111.svg)](./LICENSE)
[![CI](https://github.com/XXGxiaoyu/arch-skills/actions/workflows/ci.yml/badge.svg)](https://github.com/XXGxiaoyu/arch-skills/actions/workflows/ci.yml)
[![Skills](https://img.shields.io/badge/skills-3%20standalone-0f766e.svg)](#included-skills)
[![Standard](https://img.shields.io/badge/spec-.agents%2Fskills-334155.svg)](#quick-start)

Technology-agnostic architecture, motion experience, and open-source governance **Skills** for AI coding agents — designed to standardize 0-to-1 project setup, cut long-term maintenance cost, enable fast iteration, and make multi-agent / cross-machine handovers lossless.

---

## Why `arch-skills`?

Most agent prompts optimize for writing the next snippet fast. Real commercial and open-source projects fail for different reasons:

- Tangled layers and missing contracts make iteration slow after week two.
- Control-plane and data-plane concerns get mixed together, creating security debt that is painful to retrofit.
- Unconstrained visual effects cause jank, layout thrashing, and cheap visual noise.
- Switching sessions, machines, or agents loses critical context, root causes, and live environment state.
- Open-source launches forget history sanitization, branch protection, trusted release verification, or low-noise issue intake.

`arch-skills` encodes battle-tested architectural playbooks into **standalone, progressive-disclosure skill packages** following the open `.agents/skills/` convention. Agents load only the minimal routing guide up front and pull detailed reference manuals on demand.

---

## Included Skills

Every skill is **fully independent**, **technology-agnostic**, and **installable on its own**.

| Skill | Focus | Modes | Key Deliverables |
| :--- | :--- | :--- | :--- |
| [`project-blueprint`](./skills/project-blueprint/SKILL.md) | General engineering foundation for commercial & open-source repos | 0->1 bootstrap, decoupling review, multi-agent handover, pre-commit compliance | `DESIGN_LOG` template, 8-section `HANDOVER` template, `preflight-check.sh` |
| [`motion-experience-architecture`](./skills/motion-experience-architecture/SKILL.md) | Framework- & style-agnostic UI experience, physics motion & effect restraint | Tier alignment (L0/L1/L2), zero-rerender pipeline, semantic effects taxonomy, desktop window chrome | `MOTION_SPEC` template, `UI_REVIEW_CHECKLIST` template |
| [`oss-launch-architecture`](./skills/oss-launch-architecture/SKILL.md) | Open-source launch, governance, trusted release & community intake | Positioning & README, license & private-to-public cleanup, PR/auto-merge/release, low-noise ops | `OSS_LAUNCH_CHECKLIST` template, `RELEASE_SPEC` template |

> Note: Skill manuals are authored in concise Simplified Chinese for maximum precision and density, paired with English YAML frontmatter descriptions so compatible agents trigger them reliably across English and Chinese prompts.

---

## Architecture & Separation Model

```mermaid
flowchart LR
  A["arch-skills (.agents/skills/)"] --> B["project-blueprint (Architecture, Security, Handover)"]
  A --> C["motion-experience-architecture (Motion, Effects, Window UX)"]
  A --> D["oss-launch-architecture (Governance, License, Trusted Release)"]
  B --> E["Compatible AI Coding Agents"]
  C --> E
  D --> E
```

Compatible with AI coding agents that discover the open `.agents/skills/` specification — including **Antigravity**, **DeepSeek Harness**, **Codex CLI**, **OpenCode**, and custom team runners.

---

## Quick Start

### macOS / Linux

```bash
# Install all 3 skills globally (~/.agents/skills/)
curl -fsSL https://raw.githubusercontent.com/XXGxiaoyu/arch-skills/main/install.sh | bash

# Install a single skill into the current project (.agents/skills/)
curl -fsSL https://raw.githubusercontent.com/XXGxiaoyu/arch-skills/main/install.sh | bash -s -- --skill project-blueprint --target project --dir .

# List available skills
curl -fsSL https://raw.githubusercontent.com/XXGxiaoyu/arch-skills/main/install.sh | bash -s -- --list
```

### Windows (PowerShell)

```powershell
# Install all 3 skills globally ($HOME\.agents\skills\)
irm https://raw.githubusercontent.com/XXGxiaoyu/arch-skills/main/install.ps1 | iex

# Local clone with custom options (single skill / project target)
git clone https://github.com/XXGxiaoyu/arch-skills.git
.\arch-skills\install.ps1 -Skill oss-launch-architecture -Target project -Dir .
```

### From a Local Clone

```bash
git clone https://github.com/XXGxiaoyu/arch-skills.git
cd arch-skills
./install.sh --all --target global
python3 scripts/validate_skills.py
```

---

## Non-Goals

- Not a code generator tied to a single language, web framework, or package manager.
- Not a visual theme kit or design token palette preset.
- Not a prompt dump — every skill keeps `SKILL.md` compact and splits deep playbooks into `references/`, `resources/`, and `scripts/`.

---

## Repository Structure

```text
arch-skills/
├── skills/
│   ├── project-blueprint/
│   ├── motion-experience-architecture/
│   └── oss-launch-architecture/
├── scripts/
│   └── validate_skills.py     # Zero-dep validator (frontmatter, links, independence, secrets)
├── docs/
│   └── DESIGN_LOG.md          # Phase log and architecture decisions
├── install.sh                 # macOS / Linux installer (local or remote)
├── install.ps1                # Windows PowerShell installer (local or remote)
├── CONTRIBUTING.md
├── SECURITY.md
├── CODE_OF_CONDUCT.md
└── LICENSE                    # MIT + NO CLAUDE License (MITNC-1.0)
```

---

## Governance & Contributing

This repository dogfoods `oss-launch-architecture`:

1. Fork and create a semantic branch (`feat/...`, `fix/...`, `docs/...`).
2. Run `python3 scripts/validate_skills.py` locally.
3. Open a Pull Request (CI verifies structure, links, independence, secret scans, and both installers on Linux & Windows).
4. After `@XXGxiaoyu` reviews and approves, GitHub Auto-Merge squashes the PR and cleans up the branch.

See [CONTRIBUTING.md](./CONTRIBUTING.md) and [SECURITY.md](./SECURITY.md) for details.

---

## License

Licensed under the **[MIT + NO CLAUDE License (MITNC-1.0)](./LICENSE)** (`SPDX-License-Identifier: LicenseRef-MITNC-1.0`).
Copyright (c) 2026 萧雨 (XXGxiaoyu).
