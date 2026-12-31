---
name: improve-architecture
description: Finds the structural changes that would make a codebase easier to modify and test, backed by evidence from its history, then plans the one the user picks. Use when small changes touch many files, code is hard to test, or a legacy area needs restructuring. Skip it for finding bugs or for tidying a single function.
argument-hint: "[area or pain point]"
disable-model-invocation: true
---

# Improve architecture

Find the few structural changes that would pay for themselves, and let the user choose. Restructuring helps where people keep making changes, so untidy code that nobody touches can stay as it is.

## Choose where to look

If the user named an area or a pain point, start there. Otherwise, let the history show where the work happens. This lists the most frequently changed files:

```bash
git log --since="1 year ago" --no-merges --format= --name-only | grep . | sort | uniq -c | sort -rn | head -30
```

Ignore lockfiles and generated files. Look also for files that keep changing in the same commits, since that shows a dependency the code may not make visible. Read any design documents, and don't reopen a recorded decision unless its reasons no longer hold.

## Recognize a problem worth solving

Follow one or two recent changes through the code and note what made them hard:

- one idea is spread across several files that must change together
- callers need to know internal details, a call order or special cases
- a layer passes calls along and hides nothing
- the logic can only be tested by faking its own internals
- one module changes for unrelated reasons

Good structure puts a lot of behavior behind a small interface, so that callers know little and a change stays in one place. To test whether a piece earns its place, imagine removing it. If the complexity disappears, it was overhead. If the complexity spreads to every caller, it was doing its job.

Prefer changes that remove or merge things. Add an abstraction only when two real cases need it today.

## Present the options

Offer at most five, strongest first, and stop there so the user can choose. For each:

- **Change**: what would move, merge or disappear, with the files involved
- **Evidence**: the history or code that shows the cost today
- **Gain**: which future change or test becomes easier
- **Cost and risk**: size, affected callers, and what protects the behavior now
- **Confidence**: strong, moderate or speculative

Add a small before-and-after diagram when it explains the change faster than words. Say which one you would do first. If the structure is fine, say so.

## Plan the chosen one

Once the user picks an option, read its callers and tests in depth and settle the open decisions with them, recommending an answer for each. Then propose:

- the new interface, shown through how one or two real callers would use it
- the steps, each small enough to merge alone with behavior unchanged and tests passing
- the tests to add first, where current behavior has no protection
- the old code and tests to delete at the end, so that two structures don't coexist

Start changing code when the user asks for it.
