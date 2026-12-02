#!/usr/bin/env bash
# Cut a release of this repo.
#
#   scripts/release.sh <repo-dir> <patch|minor|major> ["one-line summary"]
#
# What it does, in order:
#   1. Finds the latest vX.Y.Z tag (v0.0.0 if none) and bumps it.
#   2. Moves the "## [Unreleased]" notes in CHANGELOG.md under the new version
#      (adds the summary line if given), commits CHANGELOG.md only.
#   3. Tags vX.Y.Z, pushes main + tag, creates a GitHub Release with those notes.
#
# Run it after each change lands on main. Refuses to run if the branch is not main or if
# main is behind origin. Other uncommitted files are left alone.
set -euo pipefail

dir=${1:?repo dir}; level=${2:?patch|minor|major}; summary=${3:-}
cd "$dir"

[ "$(git branch --show-current)" = main ] || { echo "not on main" >&2; exit 1; }
git fetch -q origin main
[ -z "$(git rev-list HEAD..origin/main)" ] || { echo "main is behind origin; pull first" >&2; exit 1; }

last=$(git tag -l 'v[0-9]*.[0-9]*.[0-9]*' --sort=-v:refname | head -1)
IFS=. read -r MA MI PA <<<"${last#v}"; MA=${MA:-0}; MI=${MI:-0}; PA=${PA:-0}
case $level in
  major) MA=$((MA+1)); MI=0; PA=0 ;;
  minor) MI=$((MI+1)); PA=0 ;;
  patch) PA=$((PA+1)) ;;
  *) echo "level must be patch, minor or major" >&2; exit 1 ;;
esac
ver="v$MA.$MI.$PA"; today=$(date +%F)

[ -f CHANGELOG.md ] || printf '# Changelog\n\nAll notable changes, newest first. Versions follow semantic versioning (v0.x.y while pre-1.0).\n\n## [Unreleased]\n' > CHANGELOG.md

python3 - "$ver" "$today" "$summary" <<'PY'
import re, sys
ver, today, summary = sys.argv[1:]
s = open("CHANGELOG.md").read()
m = re.search(r"^## \[Unreleased\]\n(.*?)(?=^## \[|\Z)", s, re.S | re.M)
if not m:
    sys.exit("CHANGELOG.md has no '## [Unreleased]' section")
body = m.group(1).strip()
if summary:
    body = f"- {summary}" + ("\n" + body if body else "")
if not body:
    sys.exit("Nothing under [Unreleased] and no summary given")
new = f"## [Unreleased]\n\n## [{ver}] - {today}\n{body}\n\n"
s = s[:m.start()] + new + s[m.end():]
open("CHANGELOG.md", "w").write(s)
open(".release-notes.tmp", "w").write(body + "\n")
PY

git add CHANGELOG.md
git commit -q -m "Release $ver"
git tag -a "$ver" -m "Release $ver"
git push -q origin main "$ver"
gh release create "$ver" --title "$ver" --notes-file .release-notes.tmp >/dev/null
rm -f .release-notes.tmp
echo "$(basename "$PWD") $ver released"
