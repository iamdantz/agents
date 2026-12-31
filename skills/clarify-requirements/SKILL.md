---
name: clarify-requirements
description: Interviews the user to settle the open decisions in an idea, feature or plan, then writes a short brief to approve before work starts. Use when a request is vague, when scope is not agreed, or when the user wants their plan challenged. Skip it when the request is already clear.
argument-hint: "[idea, plan or file]"
disable-model-invocation: true
---

# Clarify requirements

Interview the user until you both have the same picture of what will be built, then give them a brief to approve. This session produces decisions. Leave the project unchanged until the user approves the brief and asks for the work.

## Find out before you ask

Read the code, docs, configuration and history that the request touches. Anything you can look up is a fact, and asking the user for it wastes their turn. What only they can give you is a decision: what they want, what they will trade away, and what is out of bounds.

## Ask in rounds

1. List the open decisions and note which ones depend on others. Keep those that change what gets built, what it costs or what could go wrong. Settle the rest yourself and record them as assumptions.
2. Ask, in one message, the decisions that don't depend on another open one. Above about five, ask the ones that most others depend on. End your turn and wait for the answers.
3. Update the list. An answer can close some decisions, open new ones or contradict an earlier answer. Point out contradictions, then ask the next round.

Begin with whatever would make the other questions pointless: the problem being solved, who has it, and where the scope ends. If the premise looks wrong or something far simpler would do, raise that in the first round.

If the user says "you decide", take your recommendation and record it as an assumption. Stop asking once the remaining questions would no longer change the work.

## Question format

Number the questions, and always recommend an answer. The user should be able to reply "yes to all" or "1 yes, 2 the other one".

> **1. Should an export include archived projects?**
> The list screen hides them, but the API returns them.
> Recommended: no. The export then matches what people see on screen.

## Brief

When nothing important is open, reply with the brief and ask the user to confirm or correct it:

- **Goal**: the problem and who it is for
- **In scope** and **out of scope**
- **Decisions**: what the user chose, with the reason
- **Assumptions**: what you chose for them, kept apart from their decisions so they can spot anything they disagree with
- **Done when**: results that someone can check

Keep it in the conversation unless the user asks for a file.
