#!/usr/bin/env bash
# Lokale Verifikation der Praxis-Musterlösung von Tag 16 (DORA-Metriken).
#
#   bash tag16/verify.sh        # alles
#   bash tag16/verify.sh 2      # nur P2
#   bash tag16/verify.sh 3      # nur P3
#
# Prüft P2 mit derselben Logik wie die Classroom-Prüfung
# (praxis-day16, .github/classroom/checks/day-16.sh): P2a nachgerechnet,
# P2b data/team-shop.csv nach der Kursdefinition aufbereitet, Werte und
# Stufen in DOKUMENTATION.md. P1 entscheiden die Gruppen auf dem Nimbus-Board,
# die Musterlösung dazu steht in tag16/tag16_Praxisauftrag01.md.

set -uo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 2
DOC=DOKUMENTATION.md
SHOP=data/team-shop.csv
PASS=0
FAIL=0

ok()    { echo "✅ $1"; PASS=$((PASS + 1)); }
nok()   { echo "❌ $1"; FAIL=$((FAIL + 1)); }
head1() { echo ""; echo "━━━ $1 ━━━"; }

# Prüflogik, identisch mit checks/day-16.sh im Template
p2() {
  python3 - "$1" "$DOC" "$SHOP" <<'PY'
import csv, re, sys
from datetime import datetime

what, doc_path, shop_path = sys.argv[1:4]

# ---- Sollwerte --------------------------------------------------------------
WOCHE = {  # data/woche.csv, 7 Tage
    "Deployment Frequency": (1.0, 0.05),
    "Lead Time for Changes": (4.0, 0.1),
    "Change Failure Rate": (2 / 7, 0.015),
    "Failed Deployment Recovery Time": (1.0, 0.06),
    "Rework Rate": (1 / 7, 0.015),
}
SHOP = {  # data/team-shop.csv, 14 Tage
    "Deployment Frequency": (9 / 14, 0.05),
    "Lead Time for Changes": (5.0, 0.1),
    "Change Failure Rate": (2 / 9, 0.015),
    "Failed Deployment Recovery Time": (1.525, 0.06),
    "Rework Rate": (1 / 9, 0.015),
}
SHOP_LEVELS = {
    "Deployment Frequency": "hoch",
    "Lead Time for Changes": "elite",
    "Change Failure Rate": "niedrig",
    "Failed Deployment Recovery Time": "hoch",
}
PERCENT = ("Change Failure Rate", "Rework Rate")

# deployed_at -> (committed_at, failed, restored_at)
PROD = {
    "2026-11-09T09:00": ("2026-11-09T07:00", False, None),
    "2026-11-10T15:00": ("2026-11-10T09:00", False, None),
    "2026-11-11T10:00": ("2026-11-11T07:00", True, "2026-11-11T10:03"),
    "2026-11-12T16:00": ("2026-11-11T20:00", False, None),
    "2026-11-13T11:00": ("2026-11-13T06:00", True, "2026-11-13T14:00"),
    "2026-11-13T14:00": ("2026-11-13T13:00", False, None),
    "2026-11-17T09:00": ("2026-11-15T07:00", False, None),
    "2026-11-18T13:00": ("2026-11-18T09:00", False, None),
    "2026-11-20T10:00": ("2026-11-20T02:00", False, None),
}

# ---- DOKUMENTATION.md -------------------------------------------------------
def section(title):
    try:
        text = open(doc_path, encoding="utf-8").read()
    except OSError:
        return ""
    text = re.sub(r"<!--.*?-->", "", text, flags=re.S)
    m = re.search(r"^## " + re.escape(title) + r".*?$(.*?)(?=^## |\Z)", text, re.S | re.M)
    return m.group(1) if m else ""

def table(title):
    rows = {}
    for line in section(title).splitlines():
        line = line.strip()
        if not line.startswith("|") or re.fullmatch(r"\|[\s:|-]+\|", line):
            continue
        cells = [c.strip() for c in line.strip("|").split("|")]
        rows[cells[0].replace("*", "").strip()] = cells[1:]
    return rows

NUM = r"\d+(?:[.,]\d+)?"

def number(cell, metric):
    # Mit Rechenweg («2/7 = 28.6 %») zählt das Ergebnis nach dem letzten «=».
    cell = cell.replace("'", "").replace("÷", "/").split("=")[-1]
    m = re.search(rf"({NUM})\s*/\s*({NUM})", cell)
    if m:
        a, b = (float(x.replace(",", ".")) for x in m.groups())
        return a / b if b else None
    m = re.search(NUM, cell)
    if not m:
        return None
    value = float(m.group().replace(",", "."))
    if metric in PERCENT and ("%" in cell or value > 1):
        value /= 100
    return value

def values_ok(rows, col, soll, metrics):
    for metric in metrics:
        cells = rows.get(metric)
        if not cells or len(cells) <= col:
            return False
        value = number(cells[col], metric)
        target, tol = soll[metric]
        if value is None or abs(value - target) > tol:
            return False
    return True

# ---- data/team-shop.csv -----------------------------------------------------
def minute(text):
    text = (text or "").strip()
    if not text:
        return None
    try:
        t = datetime.fromisoformat(text.replace("Z", "+00:00"))
    except ValueError:
        return "ungültig"
    return t.strftime("%Y-%m-%dT%H:%M")

def shop():
    try:
        with open(shop_path, newline="", encoding="utf-8-sig") as handle:
            rows = list(csv.DictReader(handle))
    except OSError:
        return None
    return {minute(r.get("deployed_at")): r for r in rows}

def yes(text):
    return (text or "").strip().lower() in ("ja", "true", "1", "yes")

def check():
    if what == "p2a-throughput":
        return values_ok(table("P2a"), 0, WOCHE, ["Deployment Frequency", "Lead Time for Changes"])
    if what == "p2a-instability":
        return values_ok(table("P2a"), 0, WOCHE, ["Change Failure Rate", "Rework Rate"])
    if what == "p2a-recovery":
        return values_ok(table("P2a"), 0, WOCHE, ["Failed Deployment Recovery Time"])
    if what == "p2b-report":
        rows = table("P2b")
        if not values_ok(rows, 0, SHOP, list(SHOP)):
            return False
        return all(len(rows[m]) > 1 and SHOP_LEVELS[m] in rows[m][1].lower()
                   for m in SHOP_LEVELS)
    data = shop()
    if data is None:
        return False
    if what == "p2b-production":
        return set(data) == set(PROD)
    if not set(PROD) <= set(data):
        return False
    if what == "p2b-leadtime":
        return all(minute(data[k].get("committed_at")) == v[0] for k, v in PROD.items())
    if what == "p2b-failures":
        for k, (_, failed, restored) in PROD.items():
            row = data[k]
            if yes(row.get("failed")) != failed:
                return False
            if failed and minute(row.get("restored_at")) != restored:
                return False
        return True
    return False

sys.exit(0 if check() else 1)
PY
}

crit() { if p2 "$1"; then ok "$2"; else nok "$2"; fi; }

verify_p2() {
  head1 "P2a — Eine Woche nachrechnen"
  crit p2a-throughput  "Deployment Frequency und Lead Time nachgerechnet"
  crit p2a-instability "Change Failure Rate und Rework Rate nachgerechnet"
  crit p2a-recovery    "Recovery Time nachgerechnet (Median nur über fehlgeschlagene Deployments)"
  head1 "P2b — Rohdaten aufbereiten"
  crit p2b-production  "team-shop.csv enthält nur Produktions-Deployments aus der Pipeline"
  crit p2b-leadtime    "team-shop.csv misst die Lead Time ab dem ersten Commit"
  crit p2b-failures    "team-shop.csv markiert Fehler nach der Kursdefinition"
  crit p2b-report      "Messwerte und Stufen in DOKUMENTATION.md eingetragen"
}

verify_p3() {
  head1 "P3 — Zwei Teams vergleichen (für Schnelle)"
  # Die Werte in DOKUMENTATION.md müssen zu dem passen, was dora.py rechnet.
  if python3 - <<'PY'
import re, subprocess, sys
doc = re.sub(r"<!--.*?-->", "", open("DOKUMENTATION.md", encoding="utf-8").read(), flags=re.S)
rows = {}
for line in doc.splitlines():
    cells = [c.strip() for c in line.strip().strip("|").split("|")]
    if len(cells) == 3 and re.search(r"\d", cells[1]):
        rows[cells[0]] = cells[1:]
for col, team in enumerate(("kasse", "katalog")):
    run = subprocess.run([sys.executable, "dora.py", f"data/team-{team}.csv", "--tage", "28"],
                         capture_output=True, text=True)
    if run.returncode != 0:
        print(f"   dora.py bricht bei Team {team} ab")
        sys.exit(1)
    out = run.stdout
    for line in out.splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) == 3 and cells[0] in rows:
            if not rows[cells[0]][col].startswith(cells[1]):
                print(f"   {cells[0]} / Team {team}: dora.py rechnet {cells[1]}, Doku sagt {rows[cells[0]][col]}")
                sys.exit(1)
sys.exit(0 if len(rows) >= 5 else 1)
PY
  then ok "Vergleichstabelle stimmt mit dora.py überein"; else nok "Vergleichstabelle stimmt mit dora.py überein"; fi
  if grep -qiE 'change failure rate' <(sed -n '/Stimmt/,$p' DOKUMENTATION.md | sed '/<!--/,/-->/d'); then
    ok "Frage «selten, dafür sicher» beantwortet"
  else
    nok "Frage «selten, dafür sicher» beantwortet"
  fi
}

case "${1:-all}" in
  2) verify_p2 ;;
  3) verify_p3 ;;
  *) verify_p2; verify_p3 ;;
esac

echo ""
echo "✅ Erfüllt:    $PASS"
echo "❌ Fehlen:     $FAIL"
[ "$FAIL" -eq 0 ]
