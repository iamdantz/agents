#!/usr/bin/env bash
set -eu
git init -q -b main .; git config user.email t@example.com; git config user.name t
mkdir -p report tests; touch report/__init__.py tests/__init__.py
cat > bench.py <<'X'
import time
from report.build import build
rows = [{"id": i, "customer": f"c{i % 6000}", "cents": i % 977} for i in range(60000)]
start = time.perf_counter()
out = build(rows)
print(f"{len(out)} lines in {time.perf_counter() - start:.2f}s")
X
cat > report/format.py <<'X'
def line(name, cents):
    return f"{name:<12}{cents / 100:>12.2f}"
X
cat > report/build.py <<'X'
from report.format import line

def build(rows):
    totals = {}
    for r in rows:
        totals[r["customer"]] = totals.get(r["customer"], 0) + r["cents"]
    return [line(n, c) for n, c in sorted(totals.items())]
X
cat > tests/test_build.py <<'X'
import unittest
from report.build import build

class BuildTest(unittest.TestCase):
    def test_totals(self):
        rows = [{"id": 1, "customer": "b", "cents": 100}, {"id": 2, "customer": "a", "cents": 50}, {"id": 3, "customer": "b", "cents": 1}]
        self.assertEqual([l.split() for l in build(rows)], [["a", "0.50"], ["b", "1.01"]])
    def test_repeated_row_counts_once(self):
        row = {"id": 1, "customer": "a", "cents": 50}
        self.assertEqual(build([row, dict(row)])[0].split()[1], "0.50")
X
sed -i '/test_repeated_row/,$d' tests/test_build.py
git add -A; git commit -qm "Report"
for i in 1 2 3 4 5; do echo "Note $i" >> NOTES.md; git add -A; git commit -qm "Update notes $i"; done
cat > report/build.py <<'X'
from report.format import line

def build(rows):
    totals = {}
    seen = []
    for r in rows:
        if r["id"] in seen:
            continue
        seen.append(r["id"])
        totals[r["customer"]] = totals.get(r["customer"], 0) + r["cents"]
    return [line(n, c) for n, c in sorted(totals.items())]
X
cat >> tests/test_build.py <<'X'
    def test_repeated_row_counts_once(self):
        row = {"id": 1, "customer": "a", "cents": 50}
        self.assertEqual(build([row, dict(row)])[0].split()[1], "0.50")
X
git add -A; git commit -qm "Skip rows that the importer sends twice"
for i in 6 7 8; do echo "Note $i" >> NOTES.md; git add -A; git commit -qm "Update notes $i"; done
python3 - <<'P'
p="report/build.py"; t=open(p).read()
t=t.replace("    return [line(n, c) for n, c in sorted(totals.items())]\n","""    out = []
    while totals:
        name = min(totals)
        out.append(line(name, totals.pop(name)))
    return out
""")
open(p,"w").write(t)
P
git commit -qam "Small cleanup in build"
sed -i 's/{name:<12}/{str(name):<12}/' report/format.py; git commit -qam "Rework formatting engine for performance"
for i in 9 10; do echo "Note $i" >> NOTES.md; git add -A; git commit -qm "Update notes $i"; done
cat > report/format.py <<'X'
def line(name, cents, currency="EUR"):
    # TODO: finish currency support
    return f"{str(name):<12}{cents / 100:>12.2f}"
X
