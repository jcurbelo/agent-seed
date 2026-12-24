#!/usr/bin/env bash
# For the public agent-seed repo only: the personal folders must stay blank templates.
# /setup deletes this file from your own copy.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

errors=0
error() { echo "ERROR: $1"; errors=$((errors + 1)); }

expected="context/index.md
context/voice/index.md
context/voice/patterns.md
context/work/index.md
context/work/tools.md
handoffs/.gitkeep
memory/MEMORY.md
memory/improvements.md
memory/learnings.md
memory/patterns.md
memory/preferences.md
todos/_template.md"

while IFS= read -r file; do
  grep -qxF -- "$file" <<<"$expected" || error "$file is not part of the blank template"
done < <(git ls-files --cached --others --exclude-standard context memory todos handoffs)

# Outside of comments, a blank template has no list items.
for file in context/voice/*.md context/work/*.md memory/*.md; do
  if grep -qE '^[-*] ' <<<"$(sed 's/<!--.*-->//; /<!--/,/-->/d' "$file")"; then
    error "$file has entries in it. Keep examples inside <!-- comments -->"
  fi
done

for file in context/voice/index.md context/voice/patterns.md context/work/index.md context/work/tools.md; do
  grep -qF 'This file is populated by `/setup`' "$file" || error "$file has been filled in"
done

if ((errors > 0)); then exit 1; fi
echo "Personal folders are blank."
