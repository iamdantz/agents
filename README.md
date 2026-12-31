# agents

One set of global instructions, skills and settings for Claude Code and Codex.

## Contents

- `AGENTS.md`: global instructions, shared by both agents
- `skills/`: seven skills in the open Agent Skills format, used unchanged by both agents
- `settings/`: recommended global settings for each agent
- `evals/`: test cases that compare each skill with a plain agent

## Skills

All of them are manual: they run only when you call them, with `/name` in Claude Code or `$name` in Codex.

| Skill | Use it to |
|---|---|
| `clarify-requirements` | settle the open decisions before work starts |
| `handoff-session` | let another session or agent continue the work |
| `diagnose-bug` | prove the cause of a hard bug before fixing it |
| `audit-codebase` | rank what is worth fixing in a whole repository |
| `improve-architecture` | find structural changes that pay for themselves |
| `develop-test-first` | build in small cycles that start with a failing test |
| `orchestrate-plan` | run a long written plan through subagents |

The first two are useful in any project. Install the others where you need them.

## Install

Run these from the root of this repository. They don't overwrite existing files.

```bash
mkdir -p ~/.codex ~/.claude/skills ~/.agents/skills
ln -s "$PWD/AGENTS.md" ~/.codex/AGENTS.md
ln -s "$PWD/AGENTS.md" ~/.claude/CLAUDE.md
for s in clarify-requirements handoff-session; do
  ln -s "$PWD/skills/$s" ~/.claude/skills/
  ln -s "$PWD/skills/$s" ~/.agents/skills/
done
```

For a single project, link or copy a skill into its `.claude/skills/` and `.agents/skills/`. Merge the files in `settings/` into `~/.claude/settings.json` and `~/.codex/config.toml` by hand.

## Settings

| Claude Code | Value | Why |
|---|---|---|
| `CLAUDE_CODE_SUBAGENT_MODEL` | `sonnet` | subagents cost less than the main model |
| `permissions.defaultMode` | `auto` | fewer interruptions, with the built-in safety rules |
| `outputStyle` | `Concise` | shorter answers |
| `tui` | `fullscreen` | display preference |
| Automatic compaction | on (`/autocompact`) | long contexts are the largest cost; not stored in `settings.json` |
| Effort | default | leave `effortLevel` unset |
| Plugins, hooks, global MCP servers | none | add them per project |

The reasons for the Codex values are in its `config.toml`.

## Evals

`evals/run.sh` needs Claude Code, and its runs use your plan or API credit. Set a limit, for example `evals/run.sh --runs 1 --max-cost-usd 10`.
