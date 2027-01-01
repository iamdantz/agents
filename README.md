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
| `handoff` | let another session or agent continue the work |
| `diagnose-bug` | prove the cause of a hard bug before fixing it |
| `audit-codebase` | rank what is worth fixing in a whole repository |
| `improve-architecture` | find structural changes that pay for themselves |
| `tdd` | build in small cycles that start with a failing test |
| `subagent-driven-development` | run a long written plan through subagents |

Install `clarify-requirements` and `handoff` globally. Add `subagent-driven-development` to a project with long plans. The other four showed no measurable gain with Claude Opus 5.6, as the results below show.

## Install

Run these from the root of this repository. They don't overwrite existing files.

```bash
mkdir -p ~/.codex ~/.claude/skills ~/.agents/skills
ln -s "$PWD/AGENTS.md" ~/.codex/AGENTS.md
ln -s "$PWD/AGENTS.md" ~/.claude/CLAUDE.md
for s in clarify-requirements handoff; do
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

Measured on 2026-12-31 with Claude Opus 5.6, two or three runs per case and variant. Each skill was called by name and compared with the same request without it. Score is the share of criteria met. Cost is the average list price of a run.

| Skill | Case | Score with | Score without | Cost with | Cost without |
|---|---|---|---|---|---|
| `handoff` | unfinished work | 1.00 | 0.67 | $0.16 | $0.12 |
| `clarify-requirements` | three-turn interview | 1.00 | 0.83 | $0.42 | $0.41 |
| `clarify-requirements` | first questions | 1.00 | 0.92 | $0.16 | $0.17 |
| `clarify-requirements` | final brief | 1.00 | 1.00 | $0.09 | $0.09 |
| `subagent-driven-development` | three tasks | 1.00 | 0.75 | $1.61 | $0.83 |
| `improve-architecture` | repeated rules | 1.00 | 0.92 | $0.14 | $0.13 |
| `improve-architecture` | hidden coupling | 1.00 | 1.00 | $0.16 | $0.16 |
| `audit-codebase` | small service | 1.00 | 1.00 | $0.22 | $0.19 |
| `audit-codebase` | healthy script | 1.00 | 1.00 | $0.13 | $0.10 |
| `diagnose-bug` | duplicate invoices | 1.00 | 1.00 | $0.30 | $0.20 |
| `diagnose-bug` | slow report | 1.00 | 1.00 | $0.33 | $0.27 |
| `diagnose-bug` | cause outside the code | 1.00 | 1.00 | $0.17 | $0.13 |
| `tdd` | cart discount | 1.00 | 1.00 | $0.22 | $0.16 |

- `subagent-driven-development` gained a separate branch, a commit for each task and a final review. The resulting program passed the same 13 checks with and without it.
- The projects in these cases are small. Large codebases, long plans, other models and Codex were not measured.

`evals/run.sh` runs the cases with `claude plugin eval`. Its runs use your plan or API credit, so set a limit, for example `evals/run.sh --runs 1 --max-cost-usd 10`. Its sandbox can block `git`, which makes the cases about architecture, slow reports and subagents unreliable. The results above come from a separate runner where `git` worked, and the three-turn interview is not among the cases in `evals/`.
