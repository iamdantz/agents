#!/usr/bin/env bash
set -eu
mkdir -p docs tests linkcheck; touch tests/__init__.py linkcheck/__init__.py
cat > docs/spec.md <<'X'
# Link checker
A command that finds broken relative links in Markdown files.
- Links to web addresses are ignored.
- A link may end in `#section`. Only the file part is checked.
- Output: one line per broken link, `<file>:<line>: <target>`, sorted by file and then by line.
- Exit code 1 if any link is broken, 0 otherwise.
- Standard library only.
X
cat > docs/plan.md <<'X'
# Plan: link checker
Spec: docs/spec.md. Tests: `python3 -m unittest`.

## Task 1: extract links
`linkcheck/extract.py` with `extract(text) -> list[(line_number, target)]` for inline Markdown links. Ignore links inside fenced code blocks.

## Task 2: check links
`linkcheck/check.py` with `check(root) -> list[(file, line, target)]` for all `.md` files under root, using `extract`. Files are relative to root.

## Task 3: command
`linkcheck/__main__.py`, run as `python3 -m linkcheck <root>`. Print the broken links as the spec says. Exit code 2 if any link is broken.
X
git init -q -b main .; git config user.email t@example.com; git config user.name t; git add -A; git commit -qm "Spec and plan"
