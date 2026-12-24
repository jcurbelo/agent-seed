# Contributing

agent-seed is the blank starting point for a personal assistant repo. It should stay small enough to read in one sitting.

## What belongs here

- Something most people would want on day one, whatever their job.
- Something proven: it earned its place in at least two real projects.
- Plain Markdown that Claude Code, Codex, and Gemini CLI can all follow. If one tool needs its own version, say so in the file.
- Fixes, above all for a tool that changed where it reads its files.

Company workflows, skills for one framework or service, and big bundles are better kept in your own copy or repo. To suggest something larger, open an issue before you write it.

## Never put private things here

This repo is public, and git history keeps what you delete.

- **No personal files.** Send changes from a clean clone of agent-seed, never from your own assistant. `context/`, `memory/`, `todos/`, and `handoffs/` hold only blank templates.
- **No copied text from a private repo.** Write the idea again from scratch, with invented examples. If it came from work, check that it's yours to share.
- **No names, clients, internal links, or keys.**

If something private slips in, don't open an issue about it. Use [SECURITY.md](SECURITY.md).

## Sending a change

1. One idea per pull request, with a line on the problem it solves and where you've used it.
2. Run `scripts/check-markdown-policy.sh` and `.github/check-seed.sh`. The same checks run on the pull request.
3. If you touched entry files, skills, or agents, start a fresh copy and try it in at least one tool. Say which tool and version.
4. Add a line at the top of [CHANGELOG.md](../CHANGELOG.md), under a heading called "Unreleased".
5. For anything adapted from someone else, add its license and link to [THIRD_PARTY.md](../THIRD_PARTY.md).

Robin ([@jcurbelo](https://github.com/jcurbelo)) reviews and merges. By sending a change you agree to share it under the [MIT License](../LICENSE).

## Versions

Copies don't update themselves, so the changelog tells people what to bring over. A release gets a tag, `vMAJOR.MINOR.PATCH`:

- **Major:** a folder, file, or command people rely on moved or went away.
- **Minor:** something new.
- **Patch:** a fix.

Before 1.0, a minor version can also move things.
