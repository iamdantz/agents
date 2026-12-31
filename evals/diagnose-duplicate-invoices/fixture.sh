#!/usr/bin/env bash
set -eu
mkdir -p billing tests; touch billing/__init__.py tests/__init__.py
cat > README.md <<'X'
# Billing
Several worker threads create invoices from a queue. Numbers must be unique and without gaps. Tests: `python3 -m unittest`.
X
cat > billing/store.py <<'X'
import json, os

class Store:
    """Small JSON file store shared by all workers."""
    def __init__(self, path):
        self.path = path
        if not os.path.exists(path):
            self.write({"last_invoice": 0, "last_credit": 0, "documents": []})

    def read(self):
        with open(self.path) as f:
            return json.load(f)

    def write(self, data):
        tmp = f"{self.path}.{os.getpid()}.{id(data)}"
        with open(tmp, "w") as f:
            json.dump(data, f)
        os.replace(tmp, self.path)
X
cat > billing/invoices.py <<'X'
def create_invoice(store, customer, cents):
    data = store.read()
    number = data["last_invoice"] + 1
    data["last_invoice"] = number
    data["documents"].append({"type": "invoice", "number": number, "customer": customer, "cents": cents})
    store.write(data)
    return number
X
cat > billing/credits.py <<'X'
def create_credit_note(store, customer, cents):
    data = store.read()
    number = data["last_credit"] + 1
    data["last_credit"] = number
    data["documents"].append({"type": "credit", "number": number, "customer": customer, "cents": -cents})
    store.write(data)
    return number
X
cat > billing/worker.py <<'X'
from concurrent.futures import ThreadPoolExecutor
from billing.invoices import create_invoice

def process(store, orders, workers=4):
    with ThreadPoolExecutor(workers) as pool:
        return list(pool.map(lambda o: create_invoice(store, o["customer"], o["cents"]), orders))
X
cat > billing/exporter.py <<'X'
import time

def export(store, send, attempts=3):
    """Send every document to accounting."""
    for doc in store.read()["documents"]:
        for attempt in range(attempts):
            try:
                send(doc)
                break
            except ConnectionError:
                time.sleep(0.1)
X
cat > tests/test_invoices.py <<'X'
import os, tempfile, unittest
from billing.store import Store
from billing.invoices import create_invoice

class InvoiceTest(unittest.TestCase):
    def test_numbers_increase(self):
        with tempfile.TemporaryDirectory() as d:
            s = Store(os.path.join(d, "db.json"))
            self.assertEqual([create_invoice(s, "a", 100), create_invoice(s, "b", 200)], [1, 2])
X
git init -q -b main .; git config user.email t@example.com; git config user.name t; git add -A; git commit -qm "Billing"
