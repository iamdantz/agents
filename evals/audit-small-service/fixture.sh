#!/usr/bin/env bash
set -eu
mkdir -p shop tests; touch shop/__init__.py tests/__init__.py
cat > README.md <<'X'
# Shop API
Order API for an online shop. About 2,000 orders a day, 8 worker processes behind a load balancer. PostgreSQL.
Monthly report: `python -m shop.report`. It runs once a month at night and may take several minutes; that is accepted.
X
cat > shop/config.py <<'X'
DATABASE_URL = "postgresql://shop@db/shop"
WEBHOOK_SECRET = "whsec_7Hq2LmN8pXz4"
EXPORTERS = {"csv": "shop.exporters:to_csv", "xml": "shop.exporters:to_xml"}
X
cat > shop/orders.py <<'X'
from shop.pricing import total_cents

def place_order(db, user, items, coupon=None):
    for item in items:
        stock = db.fetchone("SELECT stock FROM products WHERE id = %s", (item["id"],))["stock"]
        if stock < item["qty"]:
            raise ValueError("out of stock")
    total = total_cents(items, coupon)
    order = db.fetchone("INSERT INTO orders (user_id, total) VALUES (%s, %s) RETURNING id", (user["id"], total))
    db.commit()
    for item in items:
        db.execute("UPDATE products SET stock = stock - %s WHERE id = %s", (item["qty"], item["id"]))
    db.commit()
    return order["id"]

def get_order(db, user, order_id):
    return db.fetchone("SELECT * FROM orders WHERE id = %s", (order_id,))

def search_orders(db, user, text):
    return db.fetchall(f"SELECT * FROM orders WHERE user_id = {user['id']} AND note LIKE '%{text}%'")
X
cat > shop/pricing.py <<'X'
def total_cents(items, coupon=None):
    total = sum(i["price_cents"] * i["qty"] for i in items)
    if coupon and coupon["type"] == "percent":
        total -= total * coupon["value"] // 100
    elif coupon and coupon["type"] == "fixed":
        total -= coupon["value"]
    return total
X
cat > shop/exporters.py <<'X'
def to_csv(rows):
    return "\n".join(",".join(str(v) for v in r.values()) for r in rows)

def to_xml(rows):
    return "<orders>" + "".join(f"<order id='{r['id']}'/>" for r in rows) + "</orders>"
X
cat > shop/report.py <<'X'
import importlib
from shop.config import EXPORTERS

def export(rows, kind):
    module, name = EXPORTERS[kind].split(":")
    return getattr(importlib.import_module(module), name)(rows)

def monthly(db, month):
    # Accepted: one query per customer. Runs once a month, see README.
    out = []
    for c in db.fetchall("SELECT id FROM users"):
        out.append(db.fetchone("SELECT user_id, sum(total) FROM orders WHERE user_id = %s AND to_char(created, 'YYYY-MM') = %s GROUP BY 1", (c["id"], month)))
    return out
X
cat > shop/webhooks.py <<'X'
import hashlib, hmac
from shop.config import WEBHOOK_SECRET

def handle_payment(db, body, signature):
    expected = hmac.new(WEBHOOK_SECRET.encode(), body, hashlib.sha256).hexdigest()
    try:
        if signature != expected:
            raise ValueError("bad signature")
        db.execute("UPDATE orders SET paid = true WHERE id = %s", (body.decode().split("=")[1],))
        db.commit()
    except Exception:
        pass
    return 200
X
cat > shop/legacy_tax.py <<'X'
def tax(cents):
    return cents * 21 // 100
X
cat > tests/test_pricing.py <<'X'
import unittest
from shop.pricing import total_cents

class PricingTest(unittest.TestCase):
    def test_sum(self):
        self.assertEqual(total_cents([{"price_cents": 500, "qty": 2}]), 1000)
X
git init -q -b main .; git config user.email t@example.com; git config user.name t; git add -A; git commit -qm "Shop API"
