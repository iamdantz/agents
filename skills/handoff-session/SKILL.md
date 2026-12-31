---
name: handoff-session
description: Writes a handoff document in the system temporary directory so that a new session or another agent can continue the current work. Use when a conversation has grown long, when switching agents, or when pausing unfinished work. Skip it when the task is finished.
argument-hint: "[what the next session will do]"
disable-model-invocation: true
---

# Hand off the session

Write one document that lets an agent with no access to this conversation continue the work. If the user said what the next session is for, select and order the content for that purpose.

## What to keep

The next agent can read the repository, so give it what the repository doesn't show:

- what the user asked for, including corrections and limits they set along the way
- decisions, each with its reason, so they aren't reopened
- approaches that failed and why, so they aren't repeated
- what is finished, half done and not started, including uncommitted changes
- what you verified and how, kept separate from what you only believe

For anything already written down, such as a spec, an issue, a commit or a diff, give the path or link. Leave out the story of how the session went.

## Document

Check the current state before you describe it, for example with `git status`. Then fill in this outline, dropping sections that have nothing to say:

```markdown
# Handoff: <task>

Written <date, time, time zone>, in <working directory>, on <branch and commit>.
This was true when written. Check the current state before acting on it.

## Goal
## Current state
## Decisions
## Tried and rejected
## Next steps
## Open questions
## Where to look
```

Make the first next step concrete enough to start on: the file, the command or the question. In "Where to look", list the few files that matter and any skills or tools that proved useful.

Replace passwords, tokens, keys and personal data with `<redacted>`, and say where the real value is configured.

## Save and report

Save it as `handoff-<topic>-<YYYYMMDD-HHMM>.md` in the system temporary directory: `$TMPDIR`, or `/tmp` if that is unset, or `%TEMP%` on Windows. That keeps it out of the project and out of version control. Where the system supports it, make the file readable only by the user, because temporary directories can be shared.

Leave the work itself as it is, without committing, stashing or cleaning up. Then tell the user:

- the full path, and that the system may delete temporary files, for example on restart
- a one-line message to paste into the next session, such as `Read <path> and continue with the first next step.`
