#!/usr/bin/env bash
# /setup runs this once in a new copy. It deletes what only the public agent-seed repo needs, itself included.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

origin="$(git remote get-url origin 2>/dev/null || true)"
if grep -qiE '[/:]jcurbelo/agent-seed(\.git)?/?$' <<<"$origin"; then
  echo "This is a clone of the public template, not your own copy. Run: git remote remove origin" >&2
  exit 1
fi

version="$(sed -n 's/^## \([0-9][0-9.]*\).*/\1/p' CHANGELOG.md | head -n 1)"
for file in README.md AGENTS.md; do
  sed '/<!-- seed-only/,/<!-- \/seed-only -->/d' "$file" > "$file.tmp"
  cat "$file.tmp" > "$file"
  rm "$file.tmp"
done
printf '\nStarted from [agent-seed](https://github.com/jcurbelo/agent-seed) %s.\n' "$version" >> README.md

rm CHANGELOG.md .github/CONTRIBUTING.md .github/SECURITY.md .github/check-seed.sh .github/workflows/seed.yml
rm .github/clear-seed.sh
echo "Seed-only files are gone. This copy started from agent-seed $version."
