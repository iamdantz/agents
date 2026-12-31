---
tags: [diagnose-bug]
max_turns: 60
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Write, Edit, Bash]
---

Every few days accounting finds two invoices with the same number. Someone already added a retry in the exporter and it still happens. I can't tell what triggers it. Can you get to the bottom of it and fix it? Tests run with `python3 -m unittest`.
