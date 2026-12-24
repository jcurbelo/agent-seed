# agent-seed

**Self-evolving AI assistant starter kit. Markdown-first. Works with Claude Code, Codex, Gemini CLI, and any agent that reads `AGENTS.md`.**

Plant the seed. It grows with you.

---

## What is this?

A collection of markdown files that teach AI agents who you are — your voice, your preferences, your work context, your priorities.

No API keys. No runtime. No vendor lock-in. Just `.md` files, plus two small scripts that check them.

### What it does

- **Gives any AI your voice** — communication style, tone, patterns
- **Tracks your daily priorities** — todos, drafts, notes
- **Self-improves** — learns from each session, proposes new agents via PRs
- **Stays small** — enforced size limits prevent markdown bloat
- **Grows with you** — `/setup` generates agents based on YOUR workflow, `/learn` evolves them over time

### What it doesn't do

- Doesn't require API keys or expose secrets
- Doesn't lock you into any tool or vendor
- Doesn't send anything anywhere — it's context files and local checks

## Quick Start

### 1. Make your own private copy

Your copy will hold your voice, your work, and your todos, so **keep it private**. Click **"Use this template"** on GitHub and choose **Private**, or:

```bash
gh repo create my-agent --private --clone --template jcurbelo/agent-seed
```

Without GitHub:

```bash
git clone https://github.com/jcurbelo/agent-seed.git my-agent
cd my-agent
rm -rf .git && git init -b main
```

On Windows, turn on Developer Mode and run `git config --global core.symlinks true` before you clone. Claude Code reads the skills through a link.

### 2. Run setup

Open the folder in your AI coding tool and run the `setup` skill:

| Tool | Type |
|------|------|
| Claude Code | `/setup` |
| Codex | `$setup` |
| Gemini CLI | `run the setup skill` |
| Anything else | `read AGENTS.md, then follow .agents/skills/setup/SKILL.md` |

It asks about your name, role, communication style, and tools, then writes your agents, voice profile, and context files. It also deletes the files that only this public template needs, and notes the version you started from.

### 3. Start using it

The same goes for these: `/standup` in Claude Code is `$standup` in Codex.

```
/standup        # Morning briefing — scan todos, plan the day
/review         # Quick check-in — what needs attention?
/eod            # End of day — capture learnings, prep tomorrow
/learn          # Self-improvement — prune, evolve, grow new agents
/handoff        # Compact the session into a handoff doc for the next agent
/grill-me       # Stress-test a plan; resolve every branch of the decision tree
/caveman        # Ultra-compressed reply mode (~75% fewer tokens)
/write-a-skill  # Author a new skill with the right frontmatter + conventions
```

## How It Works

### The Index Pattern

Every folder has an `index.md` that links to detail pages — like imports in code:

```
context/
├── index.md              # Master index → links to voice/, work/
├── voice/
│   ├── index.md          # Voice overview → links to patterns.md
│   └── patterns.md       # Detailed examples
└── work/
    ├── index.md          # Role overview → links to tools.md
    └── tools.md          # Services and repos you use
```

Index files are always loaded first. Detail pages load on demand. Size limits keep everything fast.

### Self-Evolution

This is the core idea. Three layers:

1. **Reflection agent** — after meaningful sessions, captures learnings to `memory/`
2. **`/learn` skill** — periodic self-improvement: prunes stale entries, identifies gaps, creates new agents via PR
3. **`/setup` re-run** — add new integrations or agents anytime

When the system detects a gap (e.g., you keep asking about Slack but there's no Slack agent), it creates one and files a PR.

### Frontmatter

Agents, skills, rules, context, and memory files have YAML frontmatter that defines their role:

```yaml
# Agent definition
---
name: coder                      # Required, or Claude Code skips it
description: Writes and fixes code
model: sonnet                    # Model tier: haiku | sonnet | opus
tools: [Read, Write, Edit]      # Allowed tools
permissionMode: default          # default | acceptEdits
maxTurns: 10                     # Max agent turns
---

# Skill
---
name: standup                    # Same as its folder
description: What it does. Use when...
---

# Scoped rule
---
paths: ["todos/**"]              # When these paths are active
---

# Context/memory page
---
title: Voice Profile
description: Communication style and tone
parent: ../index.md              # Navigation link
max_lines: 250                   # Enforced by policy script
---
```

### Markdown Policy

A script (`scripts/check-markdown-policy.sh`) enforces:

- Size limits per file type (index: 150 lines, pages and skills: 250 lines, memory: 200 lines)
- Required frontmatter keys
- Required todo sections
- No orphaned pages (every page linked from an index)
- No broken links between files
- No text shaped like an API key (`scripts/find-secrets.sh`)

Run it locally. It also runs on every pull request.

## File Structure

```
agent-seed/
├── AGENTS.md            # The one brief: rules, map, how it works
├── CLAUDE.md            # Imports AGENTS.md for Claude Code
├── GEMINI.md            # Imports AGENTS.md for Gemini CLI
│
├── .agents/skills/      # Skills, one folder each, for every tool
├── .claude/
│   ├── skills           # Link to .agents/skills
│   ├── agents/          # Agent definitions + routing in index.md
│   ├── rules/           # Scoped rules (load by file path)
│   └── settings.json    # Hook that blocks edits containing a key
│
├── context/             # Who you are (filled by /setup)
├── memory/              # What the AI has learned, starting at MEMORY.md
├── todos/               # Daily tasks, one folder per day
├── handoffs/            # Notes from one session to the next
│
└── scripts/
    ├── check-markdown-policy.sh  # Structure, links, and size limits
    └── find-secrets.sh           # Keys that shouldn't be here
```

<!-- seed-only: /setup removes this block -->
`CHANGELOG.md` and most of `.github/` belong to this public repo. `/setup` removes them from your copy.
<!-- /seed-only -->

## Compatibility

Skills follow the open [Agent Skills](https://agentskills.io) format.

| Tool | Reads | Skills | Agents, rules, and hooks |
|------|-------|--------|--------------------------|
| [Claude Code](https://code.claude.com/docs) | `CLAUDE.md`, which imports `AGENTS.md` | Yes | Yes |
| [Codex](https://developers.openai.com/codex) | `AGENTS.md` | Yes | Reads them as instructions |
| [Gemini CLI](https://geminicli.com) | `GEMINI.md`, which imports `AGENTS.md` | Yes, once you trust the folder | Reads them as instructions |
| Cursor, Devin, and others that read `AGENTS.md` | `AGENTS.md` | Ask for the skill by its path | Reads them as instructions |

Tested in December 2026 with Claude Code 2.1.358, Codex 0.180.0, and Gemini CLI 0.74.1. The last row follows those tools' documentation and wasn't tested.

<!-- seed-only: /setup removes this block -->
## Updating

Your copy doesn't follow this repo. The [changelog](CHANGELOG.md) says what changed and how to bring it over.

## Contributing

Fixes and small, proven ideas are welcome. Read [CONTRIBUTING.md](.github/CONTRIBUTING.md) first, above all the part on private things. Report security problems [privately](.github/SECURITY.md).
<!-- /seed-only -->

## Philosophy

Your AI assistant should know you the way a good colleague does — your communication style, your priorities, your tools. This repo is that knowledge, version-controlled and self-evolving.

Use it with current AI coding agents. Don't expose private keys. Do whatever you want with it.

## License

MIT — do whatever you want. Four skills are adapted from [mattpocock/skills](https://github.com/mattpocock/skills), also MIT: see [THIRD_PARTY.md](THIRD_PARTY.md).
