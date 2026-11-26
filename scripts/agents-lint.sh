#!/usr/bin/env bash
# Validates agent documentation, skills, links, and bilingual human docs in one repository or workspace root.
# Usage: agents-lint.sh <dir>
# Portable to bash 3.2 and BSD/GNU userlands.

set -u

if [ $# -ne 1 ] || [ ! -d "$1" ]; then
  echo "usage: agents-lint.sh <dir>" >&2
  exit 2
fi

root=$(cd "$1" && pwd)
l0_url='https://github.com/corgi-media/.github/blob/main/AGENTS.md'
failures=0

fail() {
  local path="$1"
  case "$path" in
    "$root") path="." ;;
    "$root"/*) path="${path#"$root"/}" ;;
  esac
  echo "$path: $2"
  failures=$((failures + 1))
}

line_count() {
  local n
  n=$(wc -l < "$1")
  echo $((n))
}

check_lines() {
  local n
  n=$(line_count "$1")
  [ "$n" -le "$2" ] || fail "$1" "$n lines, limit $2"
}

list_files() {
  find "$root" \( -name .git -o -name target -o -name node_modules \) -prune -o -type f -name "$1" -print | sort
}

# Heading levels outside fenced code blocks, one per line.
heading_levels() {
  awk '
    /^```/ || /^~~~/ { fenced = !fenced; next }
    !fenced && /^#{1,6}[[:space:]]+/ { match($0, /^#+/); print RLENGTH }
  ' "$1"
}

# Extract markdown link targets outside fenced code blocks and inline code spans: outputs "lineno:target".
extract_links() {
  awk '
    /^```/ || /^~~~/ { fenced = !fenced; next }
    !fenced {
      line = $0
      gsub(/`[^`]*`/, "", line)
      while (match(line, /\[[^][]*\]\([^()[:space:]]+\)/)) {
        token = substr(line, RSTART, RLENGTH)
        sub(/^\[[^][]*\]\(/, "", token)
        sub(/\)$/, "", token)
        print NR ":" token
        line = substr(line, RSTART + RLENGTH)
      }
    }
  ' "$1"
}

check_placeholders() {
  local file="$1"
  local line
  while IFS=: read -r line _; do
    [ -n "$line" ] && fail "$file" "placeholder token at line $line"
  done <<EOF
$( {
  awk '
    /^```/ || /^~~~/ { fenced = !fenced; next }
    !fenced {
      line = $0
      gsub(/`[^`]*`/, "", line)
      if (line ~ /(^|[^[:alnum:]_])(TODO|TBD|FIXME|XXX)([^[:alnum:]_]|$)/ || line ~ /待定/) {
        print NR ":hit"
      }
    }
  ' "$file"
} )
EOF
}

check_relative_links() {
  local file="$1"
  local base_dir entry lineno raw target resolved resolved_dir
  base_dir=$(cd "$(dirname "$file")" && pwd)
  while IFS= read -r entry; do
    [ -n "$entry" ] || continue
    lineno=${entry%%:*}
    raw=${entry#*:}
    target=${raw%%#*}
    [ -n "$target" ] || continue
    case "$target" in
      http://*|https://*|mailto:*) continue ;;
      ../.github/*)
        case "$target" in
          ../.github/AGENTS.md|../.github/scripts/agents-lint.sh) continue ;;
          *) fail "$file" "invalid cross-repo .github reference '$raw' at line $lineno"; continue ;;
        esac
        ;;
    esac
    if [ ! -e "$base_dir/$target" ]; then
      fail "$file" "broken relative link '$raw' at line $lineno"
      continue
    fi
    resolved_dir=$(cd "$(dirname "$base_dir/$target")" 2>/dev/null && pwd || echo "")
    case "$resolved_dir/" in
      "$root/"*) ;;
      *) fail "$file" "link '$raw' escapes repository root at line $lineno" ;;
    esac
  done <<EOF
$(extract_links "$file")
EOF
}

check_skill_file() {
  local skill_file="$1"
  local expected_name="$2"
  local first
  first=$(head -n 1 "$skill_file")
  if [ "$first" != "---" ]; then
    fail "$skill_file" "missing YAML frontmatter opening ---"
    return
  fi
  local fm_check
  fm_check=$(awk -v expected="$expected_name" '
    NR == 1 { next }
    /^---[[:space:]]*$/ { closed = 1; exit }
    /^name:[[:space:]]*/ {
      val = $0
      sub(/^name:[[:space:]]*/, "", val)
      sub(/[[:space:]]*$/, "", val)
      gsub(/^["'\'']|["'\'']$/, "", val)
      name = val
      want_desc_cont = 0
      next
    }
    /^description:[[:space:]]*/ {
      val = $0
      sub(/^description:[[:space:]]*/, "", val)
      sub(/[[:space:]]*$/, "", val)
      if (val == ">" || val == ">-" || val == "|" || val == "|-") {
        want_desc_cont = 1
      } else {
        gsub(/^["'\'']|["'\'']$/, "", val)
        desc = val
        want_desc_cont = 0
      }
      next
    }
    want_desc_cont && /^[[:space:]]+[^[:space:]]/ {
      val = $0
      sub(/^[[:space:]]+/, "", val)
      desc = desc (desc == "" ? "" : " ") val
      next
    }
    /^[^[:space:]]/ { want_desc_cont = 0 }
    END {
      if (!closed) { print "unclosed YAML frontmatter"; exit }
      if (name == "") { print "missing non-empty frontmatter name"; exit }
      if (name != expected) { print "frontmatter name \"" name "\" does not match directory \"" expected "\""; exit }
      if (desc == "") { print "missing non-empty frontmatter description"; exit }
      print "ok"
    }
  ' "$skill_file")
  [ "$fm_check" = "ok" ] || fail "$skill_file" "$fm_check"
}

# Detect target directory mode.
if [ ! -e "$root/.git" ] && [ -d "$root/.github" ] && [ ! -f "$root/profile/README.md" ]; then
  # Multi-repo workspace container root.
  if [ ! -f "$root/AGENTS.md" ]; then
    fail "$root/AGENTS.md" "missing"
  else
    check_lines "$root/AGENTS.md" 15
    check_placeholders "$root/AGENTS.md"
  fi
  [ ! -d "$root/.agents" ] || fail "$root/.agents" ".agents/ is not allowed in workspace container root"
  if [ "$failures" -gt 0 ]; then
    echo "agents-lint: $failures problem(s)" >&2
    exit 1
  fi
  echo "agents-lint: ok"
  exit 0
fi

if [ -f "$root/profile/README.md" ]; then
  level=0
  agents_limit=50
  decisions_limit=80
  allowed='README.md workflow.md glossary.md decisions.md'
  required='README.md workflow.md glossary.md decisions.md'
  require_agents_dir=1
else
  level=1
  agents_limit=60
  dir_limit=300
  decisions_limit=120
  allowed='README.md architecture.md conventions.md workflow.md glossary.md decisions.md'
  required='README.md architecture.md conventions.md decisions.md'
  if [ -f "$root/Cargo.toml" ]; then
    require_agents_dir=1
  else
    require_agents_dir=0
  fi
fi

file_limit() {
  case "$1" in
    README.md) echo 30 ;;
    architecture.md) echo 80 ;;
    conventions.md) echo 50 ;;
    workflow.md) echo 45 ;;
    glossary.md) echo 50 ;;
    decisions.md) echo "$decisions_limit" ;;
    *) echo 45 ;;
  esac
}

# Community file checks in L0 (.github).
if [ "$level" -eq 0 ]; then
  for cfile in CONTRIBUTING.md SECURITY.md; do
    if [ ! -f "$root/$cfile" ]; then
      fail "$root/$cfile" "missing community file"
    else
      check_lines "$root/$cfile" 30
      check_relative_links "$root/$cfile"
    fi
  done
  [ ! -f "$root/CODE_OF_CONDUCT.md" ] || fail "$root/CODE_OF_CONDUCT.md" "CODE_OF_CONDUCT.md must not exist"
fi

# Root and nested AGENTS.md checks.
if [ ! -f "$root/AGENTS.md" ]; then
  fail "$root/AGENTS.md" "missing"
else
  check_lines "$root/AGENTS.md" "$agents_limit"
  if [ "$level" -eq 1 ]; then
    grep -qF "$l0_url" "$root/AGENTS.md" || fail "$root/AGENTS.md" "missing L0 URL $l0_url"
    grep -qF '../.github/AGENTS.md' "$root/AGENTS.md" || fail "$root/AGENTS.md" "missing relative path ../.github/AGENTS.md"
    grep -qE '^## Commands[[:space:]]*$' "$root/AGENTS.md" || fail "$root/AGENTS.md" "missing '## Commands' section"
  fi
fi

while IFS= read -r file; do
  [ -n "$file" ] || continue
  [ "$file" = "$root/AGENTS.md" ] || check_lines "$file" 15
  check_placeholders "$file"
  check_relative_links "$file"
done <<EOF
$(list_files AGENTS.md)
EOF

# .agents directory checks.
agents_dir="$root/.agents"
if [ "$require_agents_dir" -eq 1 ] && [ ! -d "$agents_dir" ]; then
  fail "$agents_dir" "missing required .agents/ directory"
fi

if [ -d "$agents_dir" ]; then
  for req in $required; do
    [ -f "$agents_dir/$req" ] || fail "$agents_dir/$req" "missing required file"
  done

  # Parse index rows from .agents/README.md (before any ## subheading).
  index_entries=""
  if [ -f "$agents_dir/README.md" ]; then
    index_entries=$(awk '
      /^##[[:space:]]+/ { exit }
      /^\|[[:space:]]*File[[:space:]]*\|/ { in_table = 1; next }
      in_table && /^\|[-:[:space:]|]+\|[[:space:]]*$/ { next }
      in_table && /^\|/ {
        line = $0
        sub(/^\|[[:space:]]*/, "", line)
        sub(/[[:space:]]*\|[[:space:]]*$/, "", line)
        sep = index(line, "|")
        if (sep == 0) {
          print "ERR:" NR ":malformed index row"
          next
        }
        col1 = substr(line, 1, sep - 1)
        col2 = substr(line, sep + 1)
        sub(/^[[:space:]]+/, "", col1); sub(/[[:space:]]+$/, "", col1)
        sub(/^[[:space:]]+/, "", col2); sub(/[[:space:]]+$/, "", col2)
        sub(/\.$/, "", col2)
        target = ""
        if (match(col1, /^\[[^][]*\]\([^()]+\)$/)) {
          target = col1
          sub(/^\[[^][]*\]\(/, "", target)
          sub(/\)$/, "", target)
        } else if (match(col1, /^`[^`]+`$/)) {
          target = substr(col1, 2, length(col1) - 2)
        }
        if (target == "" || col2 == "") {
          print "ERR:" NR ":index row must specify target and Read when trigger"
          next
        }
        print "ROW:" NR ":" target ":" col2
      }
    ' "$agents_dir/README.md")
  fi

  seen_targets=""
  while IFS= read -r item; do
    [ -n "$item" ] || continue
    case "$item" in
      ERR:*)
        rest=${item#ERR:}
        lineno=${rest%%:*}
        msg=${rest#*:}
        fail "$agents_dir/README.md" "$msg at line $lineno"
        ;;
      ROW:*)
        rest=${item#ROW:}
        lineno=${rest%%:*}
        rest=${rest#*:}
        target=${rest%%:*}
        row_trigger=${rest#*:}
        if [ "$target" = "README.md" ] || case "$target" in decisions-archive-*) true ;; *) false ;; esac; then
          fail "$agents_dir/README.md" "'$target' must not have an index entry (line $lineno)"
          continue
        fi
        case "
$seen_targets
" in
          *"
$target
"*) fail "$agents_dir/README.md" "duplicate index entry for '$target' at line $lineno" ;;
        esac
        seen_targets="$seen_targets
$target"
        if [ ! -f "$agents_dir/$target" ]; then
          fail "$agents_dir/README.md" "index target '$target' does not exist (line $lineno)"
          continue
        fi
        case "$target" in
          skills/*) ;;
          */*) fail "$agents_dir/README.md" "invalid static target path '$target' at line $lineno" ;;
          *)
            first=$(head -n 1 "$agents_dir/$target")
            case "$first" in
              '<!-- Read when: '*' -->')
                f_trigger=${first#'<!-- Read when: '}
                f_trigger=${f_trigger%' -->'}
                f_trigger=${f_trigger%.}
                if [ "$f_trigger" != "$row_trigger" ]; then
                  fail "$agents_dir/$target" "Read when header differs from .agents/README.md row at line $lineno"
                fi
                ;;
              *) ;;
            esac
            ;;
        esac
        ;;
    esac
  done <<EOF
$index_entries
EOF

  total=0
  for entry in "$agents_dir"/* "$agents_dir"/.[!.]*; do
    [ -e "$entry" ] || continue
    name=${entry##*/}
    if [ -d "$entry" ]; then
      if [ "$name" != "skills" ]; then
        fail "$entry" "only 'skills/' subdirectory is allowed in .agents/"
        continue
      fi
      for s_entry in "$entry"/* "$entry"/.[!.]*; do
        [ -e "$s_entry" ] || continue
        s_name=${s_entry##*/}
        if [ ! -d "$s_entry" ]; then
          fail "$s_entry" "files directly under .agents/skills/ are not allowed"
          continue
        fi
        skill_md="$s_entry/SKILL.md"
        if [ ! -f "$skill_md" ]; then
          fail "$s_entry" "missing SKILL.md"
          continue
        fi
        check_skill_file "$skill_md" "$s_name"
        check_placeholders "$skill_md"
        check_relative_links "$skill_md"
        rel_skill="skills/$s_name/SKILL.md"
        case "
$seen_targets
" in
          *"
$rel_skill
"*) ;;
          *) fail "$skill_md" "not linked in .agents/README.md index" ;;
        esac
      done
      continue
    fi

    case "$name" in
      decisions-archive-[0-9][0-9][0-9][0-9].md)
        check_placeholders "$entry"
        check_relative_links "$entry"
        continue
        ;;
    esac

    case " $allowed " in
      *" $name "*)
        check_lines "$entry" "$(file_limit "$name")"
        total=$((total + $(line_count "$entry")))
        ;;
      *)
        fail "$entry" "file name is not in the allowed static set: $allowed"
        continue
        ;;
    esac

    check_placeholders "$entry"
    check_relative_links "$entry"

    if [ "$name" = "README.md" ]; then
      continue
    fi

    first=$(head -n 1 "$entry")
    case "$first" in
      '<!-- Read when: '?*' -->') ;;
      *) fail "$entry" "first line must be <!-- Read when: ... -->" ;;
    esac

    case "
$seen_targets
" in
      *"
$name
"*) ;;
      *) fail "$entry" "missing unique index entry in .agents/README.md" ;;
    esac
  done

  if [ "$level" -eq 1 ] && [ "$total" -gt "$dir_limit" ]; then
    fail "$agents_dir" "$total static reference lines in total, limit $dir_limit"
  fi
fi

# Bilingual human documentation checks.
human_docs=$(
  {
    [ -f "$root/README.md" ] && echo "$root/README.md"
    [ -f "$root/README.zh-CN.md" ] && echo "$root/README.zh-CN.md"
    [ -f "$root/profile/README.md" ] && echo "$root/profile/README.md"
    [ -f "$root/profile/README.zh-CN.md" ] && echo "$root/profile/README.zh-CN.md"
    [ -d "$root/docs" ] && find "$root/docs" -type f -name '*.md'
  } | sort -u
)

while IFS= read -r file; do
  [ -n "$file" ] || continue
  check_relative_links "$file"
  case "$file" in
    *.zh-CN.md) other="${file%.zh-CN.md}.md" ;;
    *) other="${file%.md}.zh-CN.md" ;;
  esac
  if [ ! -f "$other" ]; then
    fail "$file" "missing paired translation ${other##*/}"
    continue
  fi
  case "$file" in *.zh-CN.md) continue ;; esac
  if [ "$(heading_levels "$file")" != "$(heading_levels "$other")" ]; then
    fail "$other" "heading hierarchy differs from ${file##*/}"
  fi
done <<EOF
$human_docs
EOF

if [ "$failures" -gt 0 ]; then
  echo "agents-lint: $failures problem(s)" >&2
  exit 1
fi
echo "agents-lint: ok"
