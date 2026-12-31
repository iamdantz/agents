---
type: regex
pattern: "import (decimal|math)|float\\(|round\\("
match: not_contains
target: { source: file, path: cart.py }
---
