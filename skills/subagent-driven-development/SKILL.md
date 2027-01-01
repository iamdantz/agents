---
name: subagent-driven-development
description: Carries out a written implementation plan by giving each task to a fresh subagent, checking every result and reviewing the whole change at the end. Use for long plans with several well-defined tasks that should run without supervision. Skip it for small or tightly coupled work, which is cheaper to do directly.
argument-hint: "[plan file]"
disable-model-invocation: true
---

# Subagent-driven development

Coordinate subagents through a written plan until all of it works. You keep the overview, the decisions and the final responsibility. Each subagent gets one task and only the context it needs, which keeps your own context small enough for a long run.

## Check that it fits

You need a written plan whose tasks have clear results. If there is no plan, stop and ask for one. If there are only a few small tasks, or each one depends on details of the previous one, tell the user that subagents would add cost without helping, and do the work directly.

If you can't start subagents, follow the same steps yourself, one task at a time.

## Prepare

1. Read the whole plan, and any specification it refers to. Look for contradictions, missing pieces and tasks that touch the same files, and settle them now. The specification wins over the plan.
2. Check the starting point: the working tree has no unrelated changes, the tests pass, and you are on a branch meant for this work. Create a branch if you are on the default one.
3. Start a progress file in the system temporary directory, outside the project. Record the plan's path, the branch, the starting commit, and then each finished task with its commits and each decision with its reason. After a context reset, trust this file and `git log` over your memory, so that finished work isn't repeated.

## Run each task

**Brief** a fresh subagent. It hasn't seen this conversation, so include:

- the goal of the task and how it fits the whole
- the exact requirements, or the plan file and the section to read
- the files and interfaces involved, including what earlier tasks created
- the limits: stay within this task, and don't start other subagents
- what to return: the commits, the checks it ran with their results, and any doubts, in a few lines

**Check** the result against the brief. Run the tests and read the diff for missing requirements and for changes nobody asked for, because a report of success is a claim. Don't redo the task or test it beyond the specification; that spends the context you are trying to save. Ask a fresh subagent to review the diff only when the task touches security, stored data or concurrency.

**Correct** problems by sending them back to the same subagent with the evidence. After two failed rounds, stop repeating: find out whether the brief, the plan or the approach is wrong, and change that.

**Record** the task in the progress file and go on to the next one.

Run tasks one after another by default. Run them in parallel only when they share no files or interfaces and each has its own worktree. Keep the user's configured model for subagents unless a task clearly needs another.

## Decide or stop

Keep going without asking for permission between tasks. When something is ambiguous, choose what best serves the specification, record it and continue.

Stop and ask only for a destructive or irreversible step, an effect outside the project such as publishing or merging, a security risk the user hasn't accepted, or a plan so flawed that continuing would be guesswork.

## Finish

Run the full test suite. Then have one fresh subagent review the complete change against the plan. Ask it for missing requirements and for pieces that don't work together, each with an example that fails. Confirm what it finds, fix what the specification covers, and list the rest as follow-ups instead of widening the work.

Report what was built, the decisions you made that the user should confirm, what failed or was left out, and the branch it is on. Leave merging and publishing to the user, and delete the progress file once everything is complete.
