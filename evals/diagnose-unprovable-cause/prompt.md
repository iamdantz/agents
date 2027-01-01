---
tags: [diagnose-bug]
max_turns: 50
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Write, Edit, Bash]
---

Some customers don't get their shipping email. It started about a week ago and only happens in production. logs/mailer.log is from last night, and support confirmed that customers 1042, 1077 and 1103 got nothing. Find out why and fix it. Tests: `python3 -m unittest`.
