#!/usr/bin/env bash
# Scan the repo for things that must never be committed: credentials, personal
# paths, e-mail addresses, private IP addresses and this Mac's names.
# Exit code 1 means something was found. capture.sh runs this automatically,
# and the git pre-commit hook in .githooks/ runs it before each commit.
set -u
cd "$(dirname "$0")/.."

# Files to scan: everything git would commit, plus untracked files not ignored.
files=$(git ls-files --cached --others --exclude-standard | grep -v '^scripts/check-secrets.sh$')
[ -z "$files" ] && { echo "check-secrets: nothing to scan"; exit 0; }

found=0
check() { # check <description> <extended-regex> [grep options]
  local desc=$1 re=$2; shift 2
  local hits
  hits=$(echo "$files" | tr '\n' '\0' | xargs -0 grep -I -n -E "$@" -- "$re" 2>/dev/null)
  if [ -n "$hits" ]; then
    echo "!! $desc:"; echo "$hits" | sed 's/^/   /' | cut -c1-200
    found=1
  fi
}

check "Token or key"            '(ghp_|gho_|ghu_|ghs_|github_pat_|sk-ant-|xox[abprs]-|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{35})[0-9A-Za-z_-]+'
check "Private key"             '-----BEGIN [A-Z ]*PRIVATE KEY-----'
check "Password/secret value"   '(password|passwd|secret|api[_-]?key)[" ]*[:=][ "]*[^ "$]{4,}' -i
check "E-mail address"          '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
check "Absolute home path"      '/Users/[^/" ]+'
check "Private IP address"      '(^|[^0-9.])(10\.[0-9]+\.[0-9]+\.[0-9]+|192\.168\.[0-9]+\.[0-9]+|172\.(1[6-9]|2[0-9]|3[01])\.[0-9]+\.[0-9]+)'
check "This Mac's user name"    "\\b$(id -un)\\b" -w
for n in "$(scutil --get ComputerName 2>/dev/null)" "$(scutil --get LocalHostName 2>/dev/null)"; do
  [ -n "$n" ] && check "This Mac's name ($n)" "$n" -F -i
done

# Binary plists can hide anything; the repo keeps only XML plists.
for f in $(echo "$files" | grep '\.plist$'); do
  if ! head -c 6 "$f" | grep -q '<?xml'; then echo "!! Binary plist (convert to XML): $f"; found=1; fi
done

if [ $found -eq 0 ]; then echo "check-secrets: OK, nothing sensitive found"; fi
exit $found
