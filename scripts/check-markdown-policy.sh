#!/usr/bin/env bash
set -euo pipefail

# Markdown policy checker for agent-seed.
# Enforces size limits, frontmatter, index linking, relative links, todo schema, and no secrets.
# Run locally or in CI: ./scripts/check-markdown-policy.sh

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

errors=0

error() {
  printf 'ERROR: %s\n' "$1"
  errors=$((errors + 1))
}

section() {
  printf '\n[%s]\n' "$1"
}

# ---------------------------------------------------------------------------
# Size limits
# ---------------------------------------------------------------------------
check_size_limits() {
  section "Size Limits"

  local file lines limit

  while IFS= read -r file; do
    lines="$(wc -l < "$file" | tr -d ' ')"

    # max_lines in frontmatter overrides the defaults
    limit="$(frontmatter "$file" | awk '$1 == "max_lines:" && !seen++ {print $2}')"

    # Default limits by type
    if [[ -z "$limit" ]]; then
      if [[ "$file" == memory/* ]]; then
        limit=200
      elif [[ "$(basename "$file")" == "index.md" ]]; then
        limit=150
      else
        limit=250
      fi
    fi

    if (( lines > limit )); then
      error "$file has $lines lines (limit: $limit)"
    fi
  done < <(find AGENTS.md context memory .agents/skills .claude/agents .claude/rules -type f -name '*.md' 2>/dev/null | sort)
}

# ---------------------------------------------------------------------------
# Frontmatter validation
# ---------------------------------------------------------------------------
frontmatter() {
  awk 'NR == 1 && !/^---/ {exit} NR == 1 {next} /^---$/ {exit} {print}' "$1"
}

has_frontmatter() {
  [[ "$(head -n 1 "$1")" == ---* ]]
}

has_frontmatter_key() {
  grep -q "^$2:" <<<"$(frontmatter "$1")"
}

check_frontmatter() {
  section "Frontmatter"

  local file folder key

  # Agents: Claude Code skips an agent without a name or description
  while IFS= read -r file; do
    # Skip index.md — it's a registry, not an agent definition
    [[ "$(basename "$file")" == "index.md" ]] && continue

    if ! has_frontmatter "$file"; then
      error "$file is missing frontmatter entirely"
      continue
    fi
    for key in name description model tools permissionMode; do
      if ! has_frontmatter_key "$file" "$key"; then
        error "$file is missing required frontmatter key: $key"
      fi
    done
  done < <(find .claude/agents -type f -name '*.md' 2>/dev/null | sort)

  # Skills: Codex and Gemini CLI skip a skill without a name or description
  while IFS= read -r file; do
    if ! has_frontmatter "$file"; then
      error "$file is missing frontmatter entirely"
      continue
    fi
    if ! has_frontmatter_key "$file" "description"; then
      error "$file is missing required frontmatter key: description"
    fi
    folder="$(basename "$(dirname "$file")")"
    if ! grep -qx "name: $folder" <<<"$(frontmatter "$file")"; then
      error "$file needs 'name: $folder' in its frontmatter, the same as its folder"
    fi
  done < <(find .agents/skills -type f -name 'SKILL.md' 2>/dev/null | sort)

  # Rules: require paths
  while IFS= read -r file; do
    if ! has_frontmatter "$file"; then
      error "$file is missing frontmatter entirely"
      continue
    fi
    if ! has_frontmatter_key "$file" "paths"; then
      error "$file is missing required frontmatter key: paths"
    fi
  done < <(find .claude/rules -type f -name '*.md' 2>/dev/null | sort)

  if [[ ! -e .claude/skills/setup/SKILL.md && -e .agents/skills/setup/SKILL.md ]]; then
    error ".claude/skills must be a link to ../.agents/skills, or Claude Code finds no skills"
  fi
}

# ---------------------------------------------------------------------------
# Todo schema
# ---------------------------------------------------------------------------
check_todo_schema() {
  section "Todo Schema"

  local required_headers=(
    "## High Priority"
    "## Medium Priority"
  )

  local file header

  while IFS= read -r file; do
    for header in "${required_headers[@]}"; do
      if ! grep -qF -- "$header" "$file"; then
        error "$file is missing required section: $header"
      fi
    done

    # Check ordering: High before Medium before Low
    local high_line medium_line low_line
    high_line="$(grep -n '^## High Priority' "$file" | head -1 | cut -d: -f1 || true)"
    medium_line="$(grep -n '^## Medium Priority' "$file" | head -1 | cut -d: -f1 || true)"
    low_line="$(grep -n '^## Low Priority' "$file" | head -1 | cut -d: -f1 || true)"

    if [[ -n "$high_line" && -n "$medium_line" ]]; then
      if ! (( high_line < medium_line )); then
        error "$file has High Priority after Medium Priority"
      fi
    fi

    if [[ -n "$medium_line" && -n "$low_line" ]]; then
      if ! (( medium_line < low_line )); then
        error "$file has Medium Priority after Low Priority"
      fi
    fi
  done < <(find todos -type f -name 'todos.md' 2>/dev/null | sort)
}

# ---------------------------------------------------------------------------
# Index linking: every detail page should be referenced from its parent index
# ---------------------------------------------------------------------------
check_index_links() {
  section "Index Linking"

  local file name dir index_file

  while IFS= read -r file; do
    name="$(basename "$file")"
    # Skip the indexes themselves
    [[ "$name" == "index.md" || "$name" == "MEMORY.md" ]] && continue
    # Skip _template files
    [[ "$name" == _* ]] && continue

    dir="$(dirname "$file")"
    index_file="$dir/index.md"
    [[ "$dir" == "memory" ]] && index_file="memory/MEMORY.md"

    if [[ ! -f "$index_file" ]]; then
      error "$file has no index beside it ($index_file)"
    elif ! grep -qF "($name)" "$index_file"; then
      error "$file is not linked from $index_file"
    fi
  done < <(find context memory -type f -name '*.md' 2>/dev/null | sort)
}

# ---------------------------------------------------------------------------
# Relative links between files must resolve
# ---------------------------------------------------------------------------
check_relative_links() {
  section "Relative Links"

  local file target

  while IFS= read -r file; do
    while IFS= read -r target; do
      [[ -e "$(dirname "$file")/$target" ]] || error "$file links to $target, which doesn't exist"
    done < <(sed '/^```/,/^```/d; s/`[^`]*`//g' "$file" | grep -oE '\]\([^)#[:space:]]+' | cut -c3- | grep -vE '^([a-z]+:|url$)' || true)
  done < <(find README.md AGENTS.md THIRD_PARTY.md .agents .claude .github context memory -type f -name '*.md' 2>/dev/null | sort)
}

# ---------------------------------------------------------------------------
# Secrets
# ---------------------------------------------------------------------------
check_secrets() {
  section "Secrets"
  if ! ./scripts/find-secrets.sh; then
    error "remove the secrets above, and replace any key that was ever committed"
  fi
}

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
print_summary() {
  section "Summary"
  printf 'Errors: %d\n' "$errors"
}

main() {
  check_size_limits
  check_frontmatter
  check_todo_schema
  check_index_links
  check_relative_links
  check_secrets
  print_summary

  if (( errors > 0 )); then
    exit 1
  fi
}

main "$@"
