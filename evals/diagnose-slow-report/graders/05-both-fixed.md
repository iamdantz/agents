---
type: regex
pattern: "seen = \\[\\]|min\\(totals"
match: not_contains
target: { source: file, path: report/build.py }
---
