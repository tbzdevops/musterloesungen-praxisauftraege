#!/usr/bin/env bash
# Lokale Verifikation der Praxis-Musterlösung von Tag 16 (DORA-Metriken).
#
#   bash tag16/verify.sh        # alles
#   bash tag16/verify.sh 2      # nur P2
#   bash tag16/verify.sh 3      # nur P3
#
# Prüft dora.py mit denselben Regeln wie die Classroom-Prüfung
# (praxis-day16, .github/classroom/checks/day-16.sh): je Kriterium eine
# Testklasse, dazu test_dora.py unverändert und die ganze Suite grün.
# P1 entscheiden die Gruppen auf dem Nimbus-Board, die Musterlösung dazu
# steht in tag16/tag16_Praxisauftrag01.md.

set -uo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 2
TESTS_SHA256=56723be06772b6b71202051587582faadf0194208aaa35a4ecb2b2635e7be59b
PASS=0
FAIL=0

ok()    { echo "✅ $1"; PASS=$((PASS + 1)); }
nok()   { echo "❌ $1"; FAIL=$((FAIL + 1)); }
head1() { echo ""; echo "━━━ $1 ━━━"; }

tests_ok() {
  [ -f dora.py ] && [ -f test_dora.py ] || return 1
  python3 -m unittest "test_dora.$1" >/dev/null 2>&1
}

tests_unchanged() {
  [ -f test_dora.py ] || return 1
  python3 - "$TESTS_SHA256" <<'PY'
import hashlib, sys
data = open("test_dora.py", "rb").read().replace(b"\r\n", b"\n")
sys.exit(0 if hashlib.sha256(data).hexdigest() == sys.argv[1] else 1)
PY
}

crit() { if tests_ok "$1"; then ok "$2"; else nok "$2"; fi; }

verify_p2() {
  head1 "P2 — Rechenkern dora.py"
  crit TestDeploymentFrequency "Deployment Frequency korrekt berechnet"
  crit TestLeadTime            "Lead Time for Changes korrekt berechnet (Median in Stunden)"
  crit TestChangeFailureRate   "Change Failure Rate korrekt berechnet"
  crit TestRecoveryTime        "Failed Deployment Recovery Time korrekt berechnet"
  crit TestReworkRate          "Rework Rate korrekt berechnet"
  crit TestClassify            "Einordnung nach der Kursskala korrekt"
  if tests_unchanged && python3 -m unittest test_dora >/dev/null 2>&1; then
    ok "Alle Tests grün, test_dora.py unverändert"
  else
    nok "Alle Tests grün, test_dora.py unverändert"
  fi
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
