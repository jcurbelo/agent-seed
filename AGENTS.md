# agent-seed

> Self-evolving AI assistant. Markdown-first. Grows with you.

The one brief every agent reads. `CLAUDE.md` and `GEMINI.md` only import it, so change rules here.

<!-- seed-only: /setup removes this block -->
Asked to work on agent-seed itself, not to be someone's assistant? Follow `.github/CONTRIBUTING.md` and don't run `/setup`.
<!-- /seed-only -->

## How This Repo Works

This is a context engine. Its Markdown files teach you (the AI) about the user: their voice, preferences, work context, and priorities.

**Read order:**
1. This file (entrypoint + rules)
2. `context/index.md` (who the user is)
3. `memory/MEMORY.md` (what you've learned)
4. Agents, skills, and rules, when a task needs them

## Hard Rules

1. **Never expose secrets.** No `.env`, API keys, credentials, or private keys in any file, not even an old one.
2. **Keep a personalized copy private.** It holds the user's voice, work, and todos. If its GitHub repo is public, say so before you save anything personal.
3. **Branch + PR for changes.** With a GitHub remote, never push directly to `main`. Without one, commit locally.
4. **Respect frontmatter.** Agents, skills, rules, context, and memory files have YAML frontmatter defining their role.
5. **Respect size limits.** Index files: 150 lines. Detail pages and skills: 250 lines. Memory files: 200 lines. Split when growing.
6. **Ask before anything reaches other people.** Draft messages, and let the user send them.

## Where Things Live

| What | Where | How it loads |
|------|-------|--------------|
| Skills | `.agents/skills/<name>/SKILL.md` | Found by Claude Code, Codex, and Gemini CLI. `.claude/skills` is a link to it |
| Agents | `.claude/agents/`, routing in `index.md` | Claude Code runs them. Other tools: read the file and do its job yourself |
| Scoped rules | `.claude/rules/` | Claude Code loads them by path. Other tools: read the ones whose `paths` match before you edit |
| Context | `context/` | Who the user is. Filled by `/setup`, updated by `/learn` |
| Memory | `memory/` | What you've learned. Start at `MEMORY.md`, open the rest on demand |
| Todos | `todos/YYYY-MM-DD/` | `todos.md`, `drafts/`, `notes/` |
| Handoffs | `handoffs/` | Notes for the next session, written by `/handoff` |

Write what you learn into `memory/` here, not into a tool's own private memory, so every agent can use it.

## Model Tiering

Use the cheapest model that can do the job. Agent files name Claude's tiers. On another tool, use its closest match.
- **haiku**: simple lookups, reads, searches
- **sonnet**: analysis, coding, drafting
- **opus**: orchestration, complex reasoning, code review

## Self-Evolution

The system improves itself over time:
1. **Reflection agent** captures learnings after sessions
2. **`/learn`** prunes memory, fills gaps, and creates new agents or skills
3. **`/setup`** can be re-run anytime to add integrations

## The Index Pattern

Every folder of pages has an index that links to its detail pages:
```
context/index.md → voice/index.md → patterns.md
                 → work/index.md  → tools.md
```
Index files are loaded first. Detail pages on demand. This keeps context small and navigable.

## Git Workflow

Branch prefixes: `feat/`, `fix/`, `docs/`, `chore/`.
PRs need `## Summary` + `## Test plan`. Target `main`.
Run `scripts/check-markdown-policy.sh` before you commit.

## Getting Started

If `memory/MEMORY.md` has no name under "User", this repo isn't personalized yet. Offer to run the `setup` skill (`.agents/skills/setup/SKILL.md`).
