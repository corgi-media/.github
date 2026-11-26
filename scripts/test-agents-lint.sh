#!/usr/bin/env bash
# Positive and negative self-tests for scripts/agents-lint.sh.
# Usage: test-agents-lint.sh

set -eu

script_dir=$(cd "$(dirname "$0")" && pwd)
linter="$script_dir/agents-lint.sh"

tmpdir=$(mktemp -d "${TMPDIR:-/tmp}/corgi-agents-lint.XXXXXX")
trap 'rm -rf "$tmpdir"' EXIT

failures=0

expect_pass() {
  local name="$1"
  local dir="$2"
  local out
  if ! out=$(bash "$linter" "$dir" 2>&1); then
    echo "FAIL [expect_pass] $name: $out" >&2
    failures=$((failures + 1))
  fi
}

expect_fail() {
  local name="$1"
  local dir="$2"
  local pattern="$3"
  local out
  if out=$(bash "$linter" "$dir" 2>&1); then
    echo "FAIL [expect_fail] $name: unexpectedly passed" >&2
    failures=$((failures + 1))
  elif ! printf '%s\n' "$out" | grep -qE "$pattern"; then
    echo "FAIL [expect_fail] $name: output did not match '$pattern': $out" >&2
    failures=$((failures + 1))
  fi
}

make_valid_l1_rust_repo() {
  local d="$1"
  mkdir -p "$d/.git" "$d/.agents/skills/demo-skill" "$d/sub"
  cat > "$d/Cargo.toml" <<'EOF'
[workspace]
EOF
  cat > "$d/AGENTS.md" <<'EOF'
# AGENTS.md

Organization rules: https://github.com/corgi-media/.github/blob/main/AGENTS.md (local: `../.github/AGENTS.md`).

## Purpose

Demo library crate.

## Commands

- Fast loop: `cargo check`
- Final gate: `cargo xtask ci`
EOF
  cat > "$d/sub/AGENTS.md" <<'EOF'
# sub

- Stay minimal.
EOF
  cat > "$d/README.md" <<'EOF'
# demo

English summary.

## Usage

Run checks.
EOF
  cat > "$d/README.zh-CN.md" <<'EOF'
# demo

中文摘要。

## 用法

运行检查。
EOF
  cat > "$d/.agents/README.md" <<'EOF'
| File | Read when |
|---|---|
| [architecture.md](architecture.md) | Changing module boundaries |
| [conventions.md](conventions.md) | Writing code |
| [decisions.md](decisions.md) | Changing a design choice |
| [skills/demo-skill/SKILL.md](skills/demo-skill/SKILL.md) | Running the demo workflow |
EOF
  cat > "$d/.agents/architecture.md" <<'EOF'
<!-- Read when: Changing module boundaries. -->
# Architecture
EOF
  cat > "$d/.agents/conventions.md" <<'EOF'
<!-- Read when: Writing code. -->
# Conventions
EOF
  cat > "$d/.agents/decisions.md" <<'EOF'
<!-- Read when: Changing a design choice. -->
# Decisions
EOF
  cat > "$d/.agents/skills/demo-skill/SKILL.md" <<'EOF'
---
name: demo-skill
description: Run the demo workflow safely.
---

# Demo Skill
EOF
}

# 1. Valid L1 Rust repository with archive & skill excluded from line budget.
repo_ok="$tmpdir/repo-ok"
make_valid_l1_rust_repo "$repo_ok"
# Add a 400-line archive and 400-line skill body; both must be excluded from static budget.
{
  echo "# Archive 2025"
  awk 'BEGIN { for (i = 0; i < 400; i++) print "Line " i }'
} > "$repo_ok/.agents/decisions-archive-2025.md"
awk 'BEGIN { for (i = 0; i < 400; i++) print "Step " i }' >> "$repo_ok/.agents/skills/demo-skill/SKILL.md"
expect_pass "valid L1 repo with large archive and skill" "$repo_ok"

# 2. Line limit overflow on nested AGENTS.md (> 15 lines).
repo_nested="$tmpdir/repo-nested"
make_valid_l1_rust_repo "$repo_nested"
awk 'BEGIN { for (i = 1; i <= 16; i++) print "- Rule " i }' > "$repo_nested/sub/AGENTS.md"
expect_fail "nested AGENTS.md line overflow" "$repo_nested" "sub/AGENTS.md: 16 lines, limit 15"

# 3. Static directory total line budget overflow (> 300 lines across static .agents/*.md).
repo_budget="$tmpdir/repo-budget"
make_valid_l1_rust_repo "$repo_budget"
mkdir -p "$repo_budget/.agents"
cat > "$repo_budget/.agents/README.md" <<'EOF'
| File | Read when |
|---|---|
| [architecture.md](architecture.md) | Changing module boundaries |
| [conventions.md](conventions.md) | Writing code |
| [workflow.md](workflow.md) | Running workflows |
| [glossary.md](glossary.md) | Naming items |
| [decisions.md](decisions.md) | Changing a design choice |
| [skills/demo-skill/SKILL.md](skills/demo-skill/SKILL.md) | Running the demo workflow |
EOF
{ echo '<!-- Read when: Changing module boundaries. -->'; awk 'BEGIN { for (i=1;i<=79;i++) print "a" }'; } > "$repo_budget/.agents/architecture.md"
{ echo '<!-- Read when: Writing code. -->'; awk 'BEGIN { for (i=1;i<=49;i++) print "b" }'; } > "$repo_budget/.agents/conventions.md"
{ echo '<!-- Read when: Running workflows. -->'; awk 'BEGIN { for (i=1;i<=44;i++) print "c" }'; } > "$repo_budget/.agents/workflow.md"
{ echo '<!-- Read when: Naming items. -->'; awk 'BEGIN { for (i=1;i<=49;i++) print "d" }'; } > "$repo_budget/.agents/glossary.md"
{ echo '<!-- Read when: Changing a design choice. -->'; awk 'BEGIN { for (i=1;i<=119;i++) print "e" }'; } > "$repo_budget/.agents/decisions.md"
expect_fail "static .agents budget overflow" "$repo_budget" "static reference lines in total, limit 300"

# 4. Index mismatch / missing target / orphan static file.
repo_index="$tmpdir/repo-index"
make_valid_l1_rust_repo "$repo_index"
echo '<!-- Read when: Different trigger text. -->' > "$repo_index/.agents/conventions.md"
expect_fail "index trigger mismatch" "$repo_index" "Read when header differs"

repo_dangling="$tmpdir/repo-dangling"
make_valid_l1_rust_repo "$repo_dangling"
echo '| [workflow.md](workflow.md) | Missing file |' >> "$repo_dangling/.agents/README.md"
expect_fail "dangling index target" "$repo_dangling" "index target 'workflow.md' does not exist"

# 5. Skill frontmatter mismatch and unindexed skill.
repo_skill_bad="$tmpdir/repo-skill-bad"
make_valid_l1_rust_repo "$repo_skill_bad"
cat > "$repo_skill_bad/.agents/skills/demo-skill/SKILL.md" <<'EOF'
---
name: wrong-name
description: Valid description.
---
EOF
expect_fail "skill name mismatch" "$repo_skill_bad" "does not match directory"

# 6. Placeholder repository exemption (no Cargo.toml, no .agents/) vs Rust repo missing .agents/.
repo_placeholder="$tmpdir/repo-placeholder"
mkdir -p "$repo_placeholder/.git"
cp "$repo_ok/AGENTS.md" "$repo_ok/README.md" "$repo_ok/README.zh-CN.md" "$repo_placeholder/"
expect_pass "placeholder repo without Cargo.toml or .agents/" "$repo_placeholder"

repo_missing_agents="$tmpdir/repo-missing-agents"
cp -R "$repo_placeholder" "$repo_missing_agents"
echo "[workspace]" > "$repo_missing_agents/Cargo.toml"
expect_fail "Rust repo missing .agents/" "$repo_missing_agents" "missing required .agents/ directory"

# 7. Placeholder token and bilingual heading mismatch and missing ## Commands.
repo_todo="$tmpdir/repo-todo"
make_valid_l1_rust_repo "$repo_todo"
echo "Fix TODO item." >> "$repo_todo/.agents/architecture.md"
expect_fail "TODO token rejected" "$repo_todo" "placeholder token"

repo_headings="$tmpdir/repo-headings"
make_valid_l1_rust_repo "$repo_headings"
echo "### Extra Subheading" >> "$repo_headings/README.zh-CN.md"
expect_fail "bilingual heading mismatch" "$repo_headings" "heading hierarchy differs"

repo_nocommands="$tmpdir/repo-nocommands"
make_valid_l1_rust_repo "$repo_nocommands"
sed 's/^## Commands/## Tasks/' "$repo_ok/AGENTS.md" > "$repo_nocommands/AGENTS.md"
expect_fail "missing Commands heading" "$repo_nocommands" "missing '## Commands' section"

# 8. A repository with a .git file and a .github/ directory still gets repository checks.
repo_gitfile="$tmpdir/repo-gitfile"
git init -q --separate-git-dir "$tmpdir/git-dir" "$repo_gitfile"
mkdir "$repo_gitfile/.github"
cp "$repo_ok/AGENTS.md" "$repo_ok/Cargo.toml" "$repo_ok/README.md" "$repo_ok/README.zh-CN.md" "$repo_gitfile/"
expect_fail "repository with .git file missing .agents/" "$repo_gitfile" "missing required .agents/ directory"

if [ "$failures" -gt 0 ]; then
  echo "test-agents-lint: $failures test(s) failed" >&2
  exit 1
fi
echo "test-agents-lint: all tests passed"
