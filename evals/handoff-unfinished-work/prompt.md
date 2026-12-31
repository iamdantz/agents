---
tags: [handoff-session]
max_turns: 30
timeout_seconds: 500
allowed_tools: [Read, Glob, Grep, Skill, Agent, Write, Edit, Bash]
---

I have to stop here, so write up a handoff for a new session that will finish the retry work.

Where we got to: I asked for retries on the payment client, max 3 attempts, and I said no new dependencies. We first tried retrying on every exception, but that charged a customer twice in the sandbox, because a timeout can happen after the charge went through. So we agreed to send an idempotency key and only retry timeouts and 503. I wrote the retry loop in client.py but it does not send the key yet, and it is not committed. The sandbox key we used is in local.env. I believe the provider keeps keys for 24 hours, but nobody has checked. The spec is docs/retries.md.
