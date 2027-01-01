#!/usr/bin/env bash
set -eu
git init -q -b main .; git config user.email t@example.com; git config user.name t
mkdir -p api jobs/export carriers docs/decisions admin
cat > docs/decisions/003-separate-carriers.md <<'X'
# 3. Keep the carrier clients separate
The north and south clients look alike today. Each carrier changes its protocol without notice and on its own schedule, and a shared base class caused two outages in 2024. We keep two independent copies on purpose.
X
for n in north south; do cat > carriers/$n.py <<X
import json, urllib.request
URL = "https://$n.example.com/v1"
def book(parcel):
    req = urllib.request.Request(URL + "/book", json.dumps(parcel).encode(), {"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=10) as r:
        return json.load(r)["tracking"]
def cancel(tracking):
    req = urllib.request.Request(URL + "/cancel/" + tracking, method="POST")
    with urllib.request.urlopen(req, timeout=10) as r:
        return r.status == 200
X
done
python3 - <<'P'
b="# Admin screens\n"
for i in range(45):
    b+=f"def screen_{i}(req, db):\n    rows = db.all('SELECT * FROM t{i}')\n    if req.get('sort'):\n        rows.sort(key=lambda r: r[req['sort']])\n    html = '<table>'\n    for r in rows:\n        html += '<tr>' + ''.join('<td>%s</td>' % v for v in r.values()) + '</tr>'\n    return html + '</table>'\n\n"
open("admin/screens.py","w").write(b)
P
gen(){ # list of fields
python3 - "$@" <<'P'
import sys
f=sys.argv[1:]
open("api/parcels.py","w").write("def serialize(p):\n    return {\n"+"".join(f"        '{x}': p['{x}'],\n" for x in f)+"    }\n\ndef create(db, body):\n    return db.insert('parcels', body)\n")
open("jobs/export/nightly.py","w").write("# Positions must match what api/parcels.py returns\n"+"".join(f"COL_{x.upper()} = {i}\n" for i,x in enumerate(f))+"\ndef row(values):\n    return ';'.join(str(values[i]) for i in range("+str(len(f))+"))\n")
open("api/webhook.py","w").write("def payload(p):\n    values = list(p.values())\n    return {"+", ".join(f"'{x}': values[{i}]" for i,x in enumerate(f))+"}\n")
P
}
gen id weight; git add -A; git commit -qm "Parcel service"
gen id weight status; git commit -qam "Add parcel status"
echo "# Parcel service" > README.md; git add -A; git commit -qm "Add readme"
gen id weight status carrier; git commit -qam "Return carrier in parcel API"
gen id customer weight status carrier; git add api; git commit -qm "Return customer in parcel API"
git commit -qam "Fix wrong columns in nightly export"
gen id customer weight status carrier insured; git commit -qam "Add insurance flag"
echo "Run the nightly export with cron." >> README.md; git commit -qam "Document cron"
gen id customer weight status carrier insured country; git add api/parcels.py jobs; git commit -qm "Add country"
git commit -qam "Fix webhook sending the wrong fields after country change"
