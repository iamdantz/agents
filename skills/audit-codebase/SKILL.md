---
name: audit-codebase
description: Reviews a whole repository or folder and reports bugs, security and data-loss risks, scaling limits, untested critical code and unnecessary code, ranked by impact. Changes nothing. Use when inheriting a project, before a release, or when asked what to fix or delete first. Skip it for reviewing a single change or pull request.
argument-hint: "[folder or area]"
disable-model-invocation: true
---

# Audit a codebase

Produce a ranked list of what is worth fixing, for someone who has to decide where to spend time. Each finding has to be true and matter at the scale this project runs at. This is a report, so leave the code as it is.

## Learn what matters here

Audit the area the user named, or the whole repository. From the README, configuration, entry points and tests, work out what the project does, who relies on it, and how much load it carries. A script that one person runs and a service that many people use at once have different problems. State the load you assumed.

Then follow the paths where a mistake costs most from start to finish: untrusted input, permissions, money, stored data, and work shared between processes. In a large repository, cover those in depth instead of skimming every file, and keep track of what you didn't read.

## What to look for

In order of importance:

1. **Wrong results**: broken edge cases, callers that expect something different from what a function returns, one rule implemented in two ways
2. **Security and data loss**: missing checks on input or access, exposed secrets, swallowed errors, writes that can stop halfway
3. **Breaks under the expected load**: races, a query for each item, memory or files that only grow
4. **Critical code without a useful test**: a mistake there would go unnoticed
5. **Code that costs more than it gives**: dead code, duplicates that must change together, dependencies or layers that a built-in feature could replace

Formatting and personal taste don't belong in the report.

## Prove each finding

Back each one with a real example, traced or run: what goes in, what the code does, and what it should have done. For code that costs more than it gives, name the copies or the unused paths. A finding with nothing to show for it gets dropped. Before you call code unused, search for dynamic references, configuration, scripts and tests. If a comment or document explains that a limit is deliberate, respect it unless the project has already outgrown it.

Run tests or small local checks when they settle a question. Avoid anything that reaches a live service or changes data. For an exposed secret, give its location and never its value.

## Report

Open with two or three sentences on what the project does, the load you assumed and its overall health. Then list the findings by urgency, numbered in one sequence so the user can answer "fix 1 and 4":

- **Fix now**: wrong results, security, data loss, or failure at the expected load
- **Fix next**: likely to cause trouble or slow down every change
- **Optional**: small and safe improvements

For each finding:

> **3. A failed import still deletes the old catalog** (`catalog/import.py:58`)
> The job empties the table before it reads the new file. If the file is damaged, the shop shows no products until someone restores them.
> Fix: read the file first, then replace the rows in one transaction. Small change.

Use plain language that works for someone who hasn't seen the code. Leave out empty groups. Keep to about 15 findings, and say how many smaller ones you left out. A short list, or none, is a valid result.

End with what you didn't read or couldn't check.
