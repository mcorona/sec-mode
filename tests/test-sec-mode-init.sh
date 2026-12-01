#!/bin/sh
# Tests for scripts/sec-mode-init and the Semgrep hook it installs.
# Requirements: git, jq. Semgrep is replaced by a fake binary, so no network is needed.
set -u

here=$(cd "$(dirname "$0")" && pwd)
init="$here/../scripts/sec-mode-init"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

pass=0
fail=0
check() {
  name=$1
  shift
  if "$@"; then
    pass=$((pass + 1)); printf 'ok   %s\n' "$name"
  else
    fail=$((fail + 1)); printf 'FAIL %s\n' "$name"
  fi
}

new_repo() {
  repo="$work/$1"
  mkdir -p "$repo"
  git -C "$repo" init -q
}

hooks_path() {
  printf '%s/%s' "$repo" "$(git -C "$repo" rev-parse --git-path hooks)"
}

fake_semgrep() {
  fake="$work/fake-$1"
  mkdir -p "$fake"
  printf '#!/bin/sh\necho "fake semgrep output"\nexit %s\n' "$1" > "$fake/semgrep"
  chmod +x "$fake/semgrep"
}

run_hook() {
  fake_semgrep "$1"
  printf '%s' "$2" | PATH="$fake:$PATH" "$repo/.claude/hooks/semgrep-gate.sh" > "$work/hook.out" 2>&1
}

hook_entries() {
  jq '[.hooks.PostToolUse[] | select(.matcher == "Edit|Write")] | length' "$repo/.claude/settings.json"
}

# 1. Refuses to run outside a git repository
mkdir -p "$work/not-a-repo"
(cd "$work/not-a-repo" && sh "$init" > /dev/null 2>&1)
rc=$?
check "refuses to run outside a git repository" [ "$rc" -ne 0 ]

# 2. Fresh repository: every component is installed
new_repo fresh
(cd "$repo" && sh "$init" > /dev/null 2>&1)
check "creates an executable hook script" [ -x "$repo/.claude/hooks/semgrep-gate.sh" ]
check "registers the hook in .claude/settings.json" [ "$(hook_entries)" = 1 ]
check "creates the CI workflow" [ -f "$repo/.github/workflows/sec-gates.yml" ]
check "installs the gitleaks pre-commit hook" grep -q "gitleaks git --pre-commit" "$(hooks_path)/pre-commit"

# 3. Idempotent: a second run does not duplicate the hook entry
(cd "$repo" && sh "$init" > /dev/null 2>&1)
check "second run keeps exactly one hook entry" [ "$(jq '.hooks.PostToolUse | length' "$repo/.claude/settings.json")" = 1 ]

# 4. Existing settings and hooks are preserved
new_repo existing
mkdir -p "$repo/.claude"
printf '%s\n' '{"permissions":{"allow":["Bash(ls)"]},"hooks":{"PostToolUse":[{"matcher":"Bash","hooks":[{"type":"command","command":"echo hi"}]}]}}' > "$repo/.claude/settings.json"
(cd "$repo" && sh "$init" > /dev/null 2>&1)
check "keeps existing permissions" [ "$(jq -r '.permissions.allow[0]' "$repo/.claude/settings.json")" = "Bash(ls)" ]
check "keeps existing hooks and adds the Semgrep hook" [ "$(jq '.hooks.PostToolUse | length' "$repo/.claude/settings.json")" = 2 ]

# 5. Existing workflow and pre-commit hook are never overwritten
new_repo no-overwrite
mkdir -p "$repo/.github/workflows" "$(hooks_path)"
echo "original workflow" > "$repo/.github/workflows/sec-gates.yml"
printf '#!/bin/sh\necho original\n' > "$(hooks_path)/pre-commit"
(cd "$repo" && sh "$init" > /dev/null 2>&1)
check "does not overwrite an existing workflow" [ "$(cat "$repo/.github/workflows/sec-gates.yml")" = "original workflow" ]
check "does not overwrite an existing pre-commit hook" grep -q "echo original" "$(hooks_path)/pre-commit"

# 6. Hook behavior for each Semgrep outcome
new_repo hook
(cd "$repo" && sh "$init" > /dev/null 2>&1)
touch "$repo/a.py"
event="{\"tool_input\":{\"file_path\":\"$repo/a.py\"}}"

run_hook 0 "$event"
rc=$?
check "hook: no findings -> exit 0" [ "$rc" -eq 0 ]

run_hook 1 "$event"
rc=$?
check "hook: findings -> exit 2" [ "$rc" -eq 2 ]
check "hook: findings are labeled as findings" grep -q "SEMGREP FINDINGS" "$work/hook.out"

run_hook 2 "$event"
rc=$?
check "hook: tool error -> exit 2" [ "$rc" -eq 2 ]
check "hook: tool error is labeled as NOT a finding" grep -q "SEMGREP TOOL ERROR" "$work/hook.out"

run_hook 1 '{"tool_input":{}}'
rc=$?
check "hook: event without file_path -> exit 0" [ "$rc" -eq 0 ]

run_hook 1 "{\"tool_input\":{\"file_path\":\"$repo/missing.py\"}}"
rc=$?
check "hook: nonexistent file -> exit 0" [ "$rc" -eq 0 ]

printf '\n%s passed, %s failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
