#!/usr/bin/env bash
set -eu
cat > README.md <<'X'
# Expenses
Command-line expense tracker. `python expenses.py add|list`. Amounts are stored in cents. Data lives in SQLite.
X
cat > expenses.py <<'X'
"""Columns: id, owner, day (YYYY-MM-DD), category, amount_cents, currency, note"""
def list_expenses(db, owner):
    return db.execute("SELECT * FROM expenses WHERE owner = ? ORDER BY day", (owner,)).fetchall()
X
