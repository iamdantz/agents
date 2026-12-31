#!/usr/bin/env bash
set -eu
git init -q -b main .; git config user.email t@example.com; git config user.name t
mkdir -p app legacy
echo '# Subscriptions
Plans, invoices and emails for a subscription product.' > README.md
python3 - <<'P'
open("legacy/import_2019.py","w").write("# One-off importer, kept for reference\ndef run(r):\n"+"".join(f"    if r[{i}] == 'x{i}':\n        if r[{i}+1]:\n            r[{i}+2] = r[{i}] + str({i})\n        else:\n            r[{i}+3] = None\n" for i in range(60))+"    return r\n")
P
echo 'class Mailer:
    def __init__(self, smtp): self.smtp = smtp
    def send(self, to, text): self.smtp.send(to, text)' > app/mailer.py
gen(){ # plans pro_price trial
cat > app/checkout.py <<X
def checkout(user, plan):
    if plan == "basic": price = 900
    elif plan == "pro": price = $1
    elif plan == "team": price = $2 * user["seats"]
    if user["country"] == "ES": price = price * 121 // 100
    if user["days"] < $3: price = 0
    return price
X
cat > app/invoice.py <<X
def invoice_lines(user, plan):
    amount = {"basic": 900, "pro": $1, "team": $2 * user["seats"]}[plan]
    tax = amount * 21 // 100 if user["country"] == "ES" else 0
    if user["days"] < $3: amount = tax = 0
    return [("Plan " + plan, amount), ("VAT", tax)]
X
cat > app/emails.py <<X
def renewal_email(user, plan):
    amount = 900 if plan == "basic" else $1 if plan == "pro" else $2 * user["seats"]
    if user["country"] == "ES": amount += amount * 21 // 100
    if user["days"] < $3: return "Your trial is still free."
    return f"You will be charged {amount / 100:.2f} EUR."
X
}
gen 1900 1500 14; git add -A; git commit -qm "Subscriptions"
i=0; for a in "2100 1500 14" "2100 1600 14" "2400 1600 14" "2400 1600 30" "2400 1700 30" "2600 1700 30" "2600 1700 21"; do
 i=$((i+1)); set -- $a; gen $1 $2 $3; git commit -qam "Change plan prices or trial ($i)"; done
sed -i 's/< 21: return/< 30: return/' app/emails.py; git commit -qam "Fix trial wording"
