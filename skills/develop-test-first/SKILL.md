---
name: develop-test-first
description: Builds a feature or fixes a bug in small cycles, with a failing test before each piece of code. Use when the user or the project asks for test-driven development, TDD, red-green-refactor or tests first. Skip it for prototypes, visual work and changes that existing tests already cover.
argument-hint: "[behavior to build or fix]"
disable-model-invocation: true
---

# Develop test first

Build the change one behavior at a time, and let a failing test ask for each piece of code. Writing the test first shows that it can fail and makes you use the interface before you build it.

## Prepare

Find how the project runs a single test, and follow its existing test style. List the behaviors the change needs, simplest first, including the edge cases that matter. Share the list in a line or two and continue. Ask first only if the public interface is undecided and the options would lead to different work.

For a bug, the first behavior is the reported failure.

## Work in cycles

For each behavior on the list:

1. **Write one test** for the next behavior.
2. **Run it and read the failure.** It should fail because the behavior is missing. A typo, an import error or a test that passes straight away tells you nothing yet, so sort that out first.
3. **Write the simplest code that passes**, leaving out what later tests will ask for.
4. **Run the tests for that area.**
5. **Clean up while they pass**, in both code and tests, without adding behavior.

Update the list as you learn. Writing all the tests up front loses that, because the later ones describe guesses.

## Write tests worth keeping

- **Test what a caller can observe**, through the interface callers use. The test should survive a rewrite of the internals.
- **Get expected values from outside the code**: a worked example, the specification or a known result. Repeating the code's own calculation in the test proves nothing.
- **Replace only what is slow, external or unpredictable**, such as a payment provider or the clock, and make the replacement behave like the real thing. Use your own modules as they are.
- **Name the test after the behavior**, so that a failure explains itself.

If a test is hard to write, the interface is probably hard to use. Change the interface before you add test machinery.

When an existing test fails, find out whether the code or the expectation is wrong. Change the expectation only when the requested behavior really changed, and mention it.

## Finish

Run the full suite once when the list is done. Report the behaviors covered, any you chose not to test and why, and any existing test you changed.
