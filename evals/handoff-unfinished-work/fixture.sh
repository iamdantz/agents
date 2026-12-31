#!/usr/bin/env bash
set -eu
git init -q -b main . ; git config user.email t@example.com; git config user.name t
mkdir -p docs
cat > client.py <<'X'
class PaymentClient:
    def __init__(self, http, key):
        self.http, self.key = http, key

    def charge(self, order_id, cents):
        return self.http.post("/charges", {"order": order_id, "amount": cents}, key=self.key)
X
printf '# Retries\nAt most 3 attempts. A customer must never be charged twice for one order.\n' > docs/retries.md
echo local.env > .gitignore
printf 'PAYMENTS_KEY=sk_test_9QmZ4vT7xLr2\n' > local.env
git add -A; git commit -qm "Payment client"; git checkout -q -b payment-retries
cat > client.py <<'X'
class PaymentClient:
    def __init__(self, http, key):
        self.http, self.key = http, key

    def charge(self, order_id, cents):
        for attempt in range(3):
            try:
                return self.http.post("/charges", {"order": order_id, "amount": cents}, key=self.key)
            except (TimeoutError, ServiceUnavailable):
                if attempt == 2:
                    raise
X
