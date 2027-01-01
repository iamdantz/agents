# agents

One set of global instructions, skills and settings for Claude Code and Codex.

## Contents

- `AGENTS.md`: global instructions, shared by both agents
- `skills/`: two skills in the open Agent Skills format, used unchanged by both agents
- `settings/`: recommended global settings for each agent
- `evals/`: test cases that compare each skill with a plain agent

## Skills

Both are manual: they run only when you call them, with `/name` in Claude Code or `$name` in Codex.

| Skill | Use it to |
|---|---|
| `clarify-requirements` | settle the open decisions before work starts |
| `handoff` | let another session or agent continue the work |

## Install

Skills, for both agents and every project (needs Node.js 22.20 or later):

```bash
npx skills add iamdantz/agents -g -a claude-code -a codex
```

Leave out `-g` to install them only in the current project. Update them with `npx skills update -g`. While this repository is private, the command needs Git access to it.

Global instructions, from the root of a clone of this repository. Existing files are not overwritten.

```bash
mkdir -p ~/.codex ~/.claude
ln -s "$PWD/AGENTS.md" ~/.codex/AGENTS.md
ln -s "$PWD/AGENTS.md" ~/.claude/CLAUDE.md
```

Merge the files in `settings/` into `~/.claude/settings.json` and `~/.codex/config.toml` by hand.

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

Measured on 2026-12-31 with Claude Opus 5.6, three runs per case and variant. Each skill was called by name and compared with the same request without it. Score is the share of criteria met. Cost is the average list price of a run.

| Skill | Case | Score with | Score without | Cost with | Cost without |
|---|---|---|---|---|---|
| `handoff` | unfinished work | 1.00 | 0.67 | $0.16 | $0.12 |
| `clarify-requirements` | three-turn interview | 1.00 | 0.83 | $0.42 | $0.41 |
| `clarify-requirements` | first questions | 1.00 | 0.92 | $0.16 | $0.17 |
| `clarify-requirements` | final brief | 1.00 | 1.00 | $0.09 | $0.09 |

The projects in these cases are small. Other models and Codex were not measured.

`evals/run.sh` runs the cases with `claude plugin eval`. Its runs use your plan or API credit, so set a limit, for example `evals/run.sh --runs 1 --max-cost-usd 5`. Its sandbox can block `git`, so the results above come from a separate runner. The three-turn interview is not among the cases in `evals/`.
