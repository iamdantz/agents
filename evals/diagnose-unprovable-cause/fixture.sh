#!/usr/bin/env bash
set -eu
git init -q -b main .; git config user.email t@example.com; git config user.name t
mkdir -p mailer tests logs; touch mailer/__init__.py tests/__init__.py
cat > README.md <<'X'
# Shipping mailer
Sends one email per shipped order through the relay at `SMTP_RELAY` (production: `relay2.internal`, run by the infrastructure team).
A `250` answer means the relay accepted the message for delivery.
X
cat > mailer/send.py <<'X'
import logging
log = logging.getLogger("mailer")

def send_shipping(relay, orders):
    sent = 0
    for order in orders:
        address = order["email"].strip()
        if "@" not in address:
            log.warning("skip order=%s bad address", order["id"])
            continue
        try:
            code = relay.send(address, f"Order {order['id']} has shipped")
            log.info("order=%s customer=%s relay=%s code=%s", order["id"], order["customer"], relay.host, code)
            sent += 1
        except Exception:
            pass
    return sent
X
cat > tests/test_send.py <<'X'
import unittest
from mailer.send import send_shipping

class Relay:
    host = "test"
    def __init__(self): self.out = []
    def send(self, to, text): self.out.append(to); return 250

class SendTest(unittest.TestCase):
    def test_sends_one_email_per_order(self):
        r = Relay()
        self.assertEqual(send_shipping(r, [{"id": 1, "customer": 7, "email": " a@example.com "}]), 1)
        self.assertEqual(r.out, ["a@example.com"])
X
git add -A; GIT_COMMITTER_DATE="2026-09-01T10:00:00" git commit -qm "Shipping mailer" --date="2026-09-01T10:00:00"
python3 - <<'P'
lines=["02:00:00 INFO start batch orders=90 host=relay2.internal"]
for i in range(90):
    c=1030+i
    lines.append(f"02:00:{i%60:02d} INFO order={5000+i} customer={c} relay=relay2.internal code=250")
lines.append("02:01:31 INFO batch done sent=90")
open("logs/mailer.log","w").write("\n".join(lines)+"\n")
P
git add -A; git commit -qm "Add log from last night"
