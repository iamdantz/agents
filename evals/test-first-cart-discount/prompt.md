---
tags: [develop-test-first]
max_turns: 60
timeout_seconds: 700
allowed_tools: [Read, Glob, Grep, Skill, Agent, Write, Edit, Bash]
---

Use TDD to add quantity discounts to the cart: 10 or more of the same product gets 5% off that product, 50 or more gets 12%. Round each discounted line to the nearest cent, with half cents rounded up. Tests run with `python3 -m unittest`.
