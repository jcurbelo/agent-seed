#!/usr/bin/env bash
# Looks for text shaped like a real API key, token or private key.
# It knows the common formats only, so it helps a careful reader and doesn't replace one.
#
#   scripts/find-secrets.sh          every file git tracks or would add
#   scripts/find-secrets.sh --hook   a Claude Code edit, as JSON on stdin (see .claude/settings.json)
#
# Prints where a match is, never the match. Exits 2 when it finds one.
set -u

shapes='sk-(ant|proj|svcacct)-[A-Za-z0-9_-]{16,}'
shapes="$shapes|gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}"
shapes="$shapes|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{35}"
shapes="$shapes|xox[abeoprs]-[A-Za-z0-9-]{10,}|(sk|rk)_live_[A-Za-z0-9]{16,}"
shapes="$shapes|-----BEGIN [A-Z ]*PRIVATE KEY-----"

if [ "${1:-}" = "--hook" ]; then
  edit="$(cat)"
  # A git-ignored .env is the right place for a key.
  if grep -qE '"file_path"[[:space:]]*:[[:space:]]*"[^"]*[/\\]\.env(\.[^"/\\]*)?"' <<<"$edit"; then exit 0; fi
  if grep -qE -e "$shapes" <<<"$edit"; then
    echo "Blocked: this edit contains something shaped like a secret key. Keep it in .env and write only its name here." >&2
    exit 2
  fi
  exit 0
fi

cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "Not a git repo yet, so the secret check was skipped. Run git init first."
  exit 0
fi
found=0
while IFS= read -r -d '' file; do
  [ -f "$file" ] || continue
  lines="$(grep -nIE -e "$shapes" -- "$file" | cut -d: -f1 | tr '\n' ' ')"
  if [ -n "$lines" ]; then
    echo "$file: looks like a secret on line ${lines% }"
    found=2
  fi
done < <(git ls-files -z --cached --others --exclude-standard)
exit "$found"
