#!/usr/bin/env bash
set -euo pipefail

MODE="${1:---check}"
if [[ "$MODE" != "--check" && "$MODE" != "--apply" ]]; then
  echo "usage: $0 [--check|--apply]" >&2
  exit 2
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
WORKSPACE_ROOT="$(cd "$REPO_ROOT/.." && pwd)"
SOURCE_FILE="$REPO_ROOT/.agents/org-rules.md"

if [[ ! -f "$SOURCE_FILE" ]]; then
  echo "error: missing source file $SOURCE_FILE" >&2
  exit 1
fi

python3 - "$MODE" "$SOURCE_FILE" "$WORKSPACE_ROOT" "$REPO_ROOT" <<'PY'
import glob, os, sys

mode, source_file, workspace_root, repo_root = sys.argv[1:5]
begin_marker = "<!-- BEGIN CORGI-ORG-RULES -->"
end_marker = "<!-- END CORGI-ORG-RULES -->"

with open(source_file, "r", encoding="utf-8") as f:
    rule_lines = [line.rstrip("\r\n") for line in f.read().strip().splitlines()]

targets = sorted(
    p for p in glob.glob(os.path.join(workspace_root, "*", "AGENTS.md"))
    if os.path.dirname(os.path.abspath(p)) != os.path.abspath(repo_root)
)

if not targets:
    print("error: no sibling repository AGENTS.md files found", file=sys.stderr)
    sys.exit(1)

invalid = 0
plans = []
for path in targets:
    rel = os.path.relpath(path, workspace_root)
    with open(path, "r", encoding="utf-8") as f:
        content = f.read()

    lines = content.splitlines()
    begin_idxs = [i for i, line in enumerate(lines) if line.strip() == begin_marker]
    end_idxs = [i for i, line in enumerate(lines) if line.strip() == end_marker]

    if len(begin_idxs) != 1 or len(end_idxs) != 1:
        print(
            f"invalid markers ({len(begin_idxs)} begin, {len(end_idxs)} end): {rel}",
            file=sys.stderr,
        )
        invalid += 1
        continue

    begin_idx, end_idx = begin_idxs[0], end_idxs[0]
    if begin_idx >= end_idx:
        print(f"reversed markers: {rel}", file=sys.stderr)
        invalid += 1
        continue

    # Pad the list with blank lines so Markdown formatters keep it separated from the markers.
    block = [""] + rule_lines + [""]
    new_lines = lines[:begin_idx + 1] + block + lines[end_idx:]
    updated = "\n".join(new_lines) + ("\n" if content.endswith("\n") or new_lines else "")
    plans.append((path, rel, content, updated))

if invalid > 0:
    sys.exit(1)

drifted = 0
for path, rel, content, updated in plans:
    if updated != content:
        drifted += 1
        if mode == "--apply":
            with open(path, "w", encoding="utf-8") as f:
                f.write(updated)
            print(f"updated: {rel}")
        else:
            print(f"out of sync: {rel}", file=sys.stderr)
    else:
        print(f"ok: {rel}")

if mode == "--check" and drifted > 0:
    sys.exit(1)
PY
