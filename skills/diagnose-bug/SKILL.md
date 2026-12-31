---
name: diagnose-bug
description: Finds the root cause of a hard bug by reproducing it, narrowing it down and testing explanations before changing code. Use for intermittent failures, regressions, slowdowns, wrong results with no clear cause, or a fix that did not hold. Skip it when the error already points to the cause.
argument-hint: "[symptom, error or issue]"
disable-model-invocation: true
---

# Diagnose a bug

Get from a symptom to a proven cause, then fix that cause. The usual way this goes wrong is a plausible explanation, a change that seems to help, and a bug that returns. Evidence at each step prevents that.

## 1. Reproduce it

Find one command that fails because of this bug and will pass once it is fixed. Run it and see it fail before you settle on an explanation. It should check the symptom the user reported, since a nearby failure can lead to the wrong fix.

Use the cheapest thing that reaches the real code path: an existing test, a new test, a request to a local server, a script with a saved input, or a comparison between a good and a bad version. Then make it quick and repeatable by fixing the time, random seed, data and network where they matter.

Read [references/hard-cases.md](references/hard-cases.md) if the failure is intermittent, it is about speed, it used to work, or you can't reproduce it.

## 2. Narrow it down

Remove input, configuration and steps, one at a time, while the command keeps failing. Whatever you can't remove is where the cause is, and it usually becomes the regression test.

## 3. Test explanations

Write down the few explanations that fit all the evidence, most likely first. For each one, name an observation that would rule it out. If nothing could, it is too vague to use.

Test them in order, changing one thing at a time. Prefer a debugger or a direct look at the state over many log lines. Give any temporary logging a unique marker so you can find and remove it later. When a result surprises you, go back to the evidence instead of adjusting the explanation to fit.

You have the cause when you can explain every symptom, including why it doesn't always fail, and can switch the failure on and off by changing that one thing.

## 4. Fix the cause

Fix it where the wrong behavior starts, which may not be where the error appears. Look for other callers or copies with the same mistake: fix those that share this cause, and list the rest.

Add a regression test that goes through the path that really failed, and see it fail without the fix. If no reachable test can show the bug, say so, because a test that can't fail gives false confidence.

## 5. Finish

Run the original reproduction again, not only the narrowed one. Remove temporary logging, scripts and settings. Then report:

- **Cause**: what was wrong and the evidence for it
- **Fix**: what changed and why there
- **Proof**: the command that failed before and passes now
- **Remaining risk**: anything you couldn't check

If you didn't reach a proven cause, say that plainly. Report what you ruled out and the next most useful observation, and present any mitigation as a mitigation.
