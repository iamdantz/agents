# Hard cases

Read only the section that applies.

- [Intermittent failure](#intermittent-failure)
- [Slowdown](#slowdown)
- [It used to work](#it-used-to-work)
- [Can't reproduce it](#cant-reproduce-it)

## Intermittent failure

Raise the failure rate until it is useful. Run the case in a loop and count failures. Then add load, run copies in parallel, shuffle the order, or insert a delay where two operations could overlap.

Record the rate before you change anything, such as 14 failures in 200 runs. After the fix, run enough repetitions that the old rate would almost certainly have shown up. If it failed once in 50 runs, 50 clean runs prove little, and 300 are convincing.

Common sources are shared state between tests, unordered collections, time and time zones, unawaited work, and check-then-act on shared data. A retry or a longer timeout hides the failure, so treat either as a mitigation.

## Slowdown

Measure before you read code. Get a repeatable timing with realistic data, note how much it varies, and use a profiler or query plan to see where the time goes. Fix the largest contributor and measure again under the same conditions.

Check how the time grows with the input. A cost that quadruples when the data doubles points to repeated work, such as a query for each item, and not to a slow machine.

## It used to work

Find a version, configuration or dataset that works, and compare. If the change is in version control and the reproduction is one command, let `git bisect run <command>` find it, using a separate worktree so the user's working copy stays as it is. Otherwise, swap one difference at a time between the good and bad setups.

The change that exposed the bug isn't always the one that contains it. Explain why it triggers the failure before you revert it.

## Can't reproduce it

List how the failing environment differs from yours: versions, configuration, data, permissions, load, locale and time. Try the differences that could explain the symptom.

If it still doesn't fail, stop and tell the user what you tried. Ask for the one thing that would help most, such as a captured request, a log around the failure, a copy of the data without personal details, or access to that environment. You can also propose logging that would capture the next occurrence. Label any explanation you offer at this point as unproven.
