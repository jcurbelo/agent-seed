# Changelog

What changed in the template, newest first. Your copy doesn't update itself: read the entries above the version it started from and bring over what you want.

## 0.3.0 - 2026-12-24

Works from the first minute in Claude Code, Codex, and Gemini CLI, and has public rules.

**To update an older copy**

1. Move `.claude/skills/` to `.agents/skills/`, and link it back: `ln -s ../.agents/skills .claude/skills`.
2. Add `name: <folder>` to the frontmatter of each `SKILL.md`.
3. Merge your `CLAUDE.md` into `AGENTS.md`. Copy the new `CLAUDE.md` and `GEMINI.md`, which only import it, and delete `.cursorrules`.
4. In `.claude/agents/`, change `bypassPermissions` to `acceptEdits`.
5. Copy `scripts/` and `.claude/settings.json`.
6. Make sure your copy is private.

**Fixed**

- Codex and Gemini CLI found none of the skills, so `/setup` didn't work there.
- Gemini CLI didn't read any of the instructions.
- Two agents skipped every permission prompt. Now only their file edits go through without asking.
- `/setup` tried to open a pull request with no GitHub remote.
- The policy check missed unlinked memory pages and oversized skills.
- The safety hooks were an empty list. One now blocks edits that contain a key.

**Added**

- `/setup` stops if your copy is public, before it saves anything personal.
- A check for keys, on every pull request and by hand.
- Rules for contributing, security reports, versions, and third-party licenses.

**Changed**

- `AGENTS.md` is the one full brief.
- Notes on borrowed skills moved from `memory/` to `THIRD_PARTY.md`, with their license.

## 0.2.0 - 2026-05-20

- Added `/handoff`, `/grill-me`, `/caveman`, and `/write-a-skill`, adapted from Matt Pocock's skills.

## 0.1.0 - 2026-03-10

- First version.
