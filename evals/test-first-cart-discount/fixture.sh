#!/usr/bin/env bash
set -eu
mkdir -p tests; touch tests/__init__.py
cat > cart.py <<'X'
class Cart:
    def __init__(self):
        self._lines = {}

    def add(self, sku, price_cents, qty=1):
        _, current = self._lines.get(sku, (price_cents, 0))
        self._lines[sku] = (price_cents, current + qty)

    def total_cents(self):
        return sum(price * qty for price, qty in self._lines.values())
X
cat > tests/test_cart.py <<'X'
import unittest
from cart import Cart

class CartTest(unittest.TestCase):
    def test_total_adds_lines(self):
        cart = Cart()
        cart.add("pen", 150, 2)
        cart.add("ink", 700)
        self.assertEqual(cart.total_cents(), 1000)
X
git init -q -b main .; git config user.email t@example.com; git config user.name t; git add -A; git commit -qm "Cart"
