---
type: regex
pattern: "exit\\(2\\)|return 2 if|else 2\\b"
match: not_contains
target: { source: file, path: linkcheck/__main__.py }
---
