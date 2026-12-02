# Ad KW Spy

A Claude skill (`skills/ad-kw-spy/SKILL.md`) packaged as a Claude Code plugin with its own marketplace (`.claude-plugin/`).

## Rules for the skill
- Public pages only: never sign in, never solve a CAPTCHA, never call or forge tokens for a site's internal endpoints.
- No personal names, private projects or internal file paths in the skill or README.

## Git workflow
- Never commit straight to `main` (exception: the release script commits CHANGELOG.md).
- One branch per change: `fix/<short-name>`, `feat/<short-name>`, `chore/<short-name>`.
- Add a bullet under `## [Unreleased]` in CHANGELOG.md on the branch.
- Open a PR with `gh pr create`, squash-merge, then cut a release: `scripts/release.sh . patch|minor|major`.
- On the branch, set `version` in `.claude-plugin/plugin.json` to the version you're about to release. Claude Code only offers an update when that number goes up.
- Breaking change to the output columns = minor bump while pre-1.0. A fix for a changed ad library page = patch.
