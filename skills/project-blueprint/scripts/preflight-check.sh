#!/usr/bin/env bash
# preflight-check.sh — Technology-agnostic pre-commit / pre-handover compliance check.
# Usage:
#   ./preflight-check.sh [repo_dir] [commit_msg_file]
# Optional env vars:
#   EXPECTED_AUTHOR="Your Name"
#   EXPECTED_EMAIL="you@example.com"

set -euo pipefail

REPO_DIR="${1:-.}"
COMMIT_MSG_FILE="${2:-}"

if ! command -v git >/dev/null 2>&1; then
  echo "[FAIL] git is not available in PATH."
  exit 1
fi

if ! git -C "$REPO_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "[FAIL] Not a git repository: $REPO_DIR"
  exit 1
fi

FAIL=0
WARN=0

pass() { printf '[PASS] %s\n' "$1"; }
warn() { printf '[WARN] %s\n' "$1"; WARN=$((WARN + 1)); }
fail() { printf '[FAIL] %s\n' "$1"; FAIL=$((FAIL + 1)); }

echo "=== Project Blueprint Preflight Check ==="
echo "Repo: $(git -C "$REPO_DIR" rev-parse --show-toplevel)"

# 1. Branch, working tree, and stash status
BRANCH="$(git -C "$REPO_DIR" symbolic-ref --short HEAD 2>/dev/null || echo 'DETACHED')"
echo "Branch: $BRANCH"
STATUS_OUT="$(git -C "$REPO_DIR" status --short)"
if [ -n "$STATUS_OUT" ]; then
  warn "Working tree has uncommitted/untracked changes:"
  printf '%s\n' "$STATUS_OUT" | sed 's/^/       /'
else
  pass "Working tree is clean."
fi

STASH_OUT="$(git -C "$REPO_DIR" stash list)"
if [ -n "$STASH_OUT" ]; then
  warn "Repository has existing stashes (verify before handover):"
  printf '%s\n' "$STASH_OUT" | sed 's/^/       /'
else
  pass "No pending stashes."
fi

# 2. Git author identity
AUTHOR_NAME="$(git -C "$REPO_DIR" config user.name || true)"
AUTHOR_EMAIL="$(git -C "$REPO_DIR" config user.email || true)"
if [ -z "$AUTHOR_NAME" ] || [ -z "$AUTHOR_EMAIL" ]; then
  fail "git user.name or user.email is not configured."
else
  if [ -n "${EXPECTED_AUTHOR:-}" ] && [ "$AUTHOR_NAME" != "$EXPECTED_AUTHOR" ]; then
    fail "git user.name ('$AUTHOR_NAME') does not match EXPECTED_AUTHOR ('$EXPECTED_AUTHOR')."
  elif [ -n "${EXPECTED_EMAIL:-}" ] && [ "$AUTHOR_EMAIL" != "$EXPECTED_EMAIL" ]; then
    fail "git user.email ('$AUTHOR_EMAIL') does not match EXPECTED_EMAIL ('$EXPECTED_EMAIL')."
  else
    pass "Git author identity: $AUTHOR_NAME <$AUTHOR_EMAIL>"
  fi
fi

# 3. Check latest commit (and optional commit message file) for AI/Agent Co-authored-by trailers
AGENT_TRAILER_RE='^co-authored-by:.*(anthropic|claude|openai|chatgpt|gemini|copilot|cursor|deepseek|antigravity|noreply@.*bot|\[bot\]|agent)'
if [ -n "$COMMIT_MSG_FILE" ] && [ -f "$COMMIT_MSG_FILE" ]; then
  if grep -iEq "$AGENT_TRAILER_RE" "$COMMIT_MSG_FILE"; then
    fail "Commit message file contains an AI/Agent Co-authored-by trailer: $COMMIT_MSG_FILE"
  else
    pass "Commit message file has no AI/Agent Co-authored-by trailer."
  fi
fi

if git -C "$REPO_DIR" rev-parse --verify HEAD >/dev/null 2>&1; then
  LAST_MSG="$(git -C "$REPO_DIR" log -n 1 --format=%B)"
  if printf '%s\n' "$LAST_MSG" | grep -iEq "$AGENT_TRAILER_RE"; then
    fail "Latest commit (HEAD) contains an AI/Agent Co-authored-by trailer."
  else
    pass "Latest commit (HEAD) has no AI/Agent Co-authored-by trailer."
  fi
fi

# 4. Scan pending diff (staged + unstaged against HEAD if present) for high-risk secret patterns
DIFF_TEXT=""
if git -C "$REPO_DIR" rev-parse --verify HEAD >/dev/null 2>&1; then
  DIFF_TEXT="$(git -C "$REPO_DIR" diff HEAD --no-color -U0 2>/dev/null || true)"
else
  DIFF_TEXT="$(git -C "$REPO_DIR" diff --cached --no-color -U0 2>/dev/null || true)"
fi

if [ -n "$DIFF_TEXT" ]; then
  ADDED_LINES="$(printf '%s\n' "$DIFF_TEXT" | awk '/^\+[^+]/ {print substr($0, 2)}')"

  # Private keys
  if printf '%s\n' "$ADDED_LINES" | grep -Eq 'BEGIN (RSA |EC |DSA |OPENSSH |PGP )?PRIVATE KEY'; then
    fail "Pending diff contains a private key block header."
  else
    pass "No private key blocks detected in pending diff."
  fi

  # Common token prefixes (GitHub, OpenAI/Anthropic-style, AWS access key)
  if printf '%s\n' "$ADDED_LINES" | grep -Eq '(ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|AKIA[0-9A-Z]{16}|sk-[A-Za-z0-9_-]{24,})'; then
    fail "Pending diff contains high-confidence API token prefix."
  else
    pass "No high-confidence API token prefixes detected in pending diff."
  fi

  # Hardcoded secret/password/ipcSecret assignments excluding obvious placeholders
  SECRET_HITS="$(
    printf '%s\n' "$ADDED_LINES" \
      | grep -iE '(ipc_?secret|api_?key|access_?token|client_?secret|password)[[:space:]]*[:=][[:space:]]*["'\''][^"'\''[:space:]]{16,}["'\'']' \
      | grep -viE '(example|dummy|placeholder|sample|changeme|your[_-]|xxxx|\*\*\*\*|<[^>]+>|test[_-]?key|mock)' \
      || true
  )"
  if [ -n "$SECRET_HITS" ]; then
    fail "Pending diff may contain hardcoded secret/credential assignment(s):"
    printf '%s\n' "$SECRET_HITS" | head -n 5 | sed 's/^/       /'
  else
    pass "No hardcoded secret assignments detected in pending diff."
  fi
else
  pass "No pending diff to scan for secrets."
fi

echo "=== Summary: FAIL=$FAIL WARN=$WARN ==="
if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
exit 0
