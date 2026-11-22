# Tag 16 – P2: Messen und prüfen

**Zeit:** 25 Min (P2a 10 Min, P2b 15 Min) | **Format:** jede Person im eigenen Repository, die Gruppe hilft sich

`dora.py` ist ein fertiges Werkzeug. Niemand programmiert. Die Studierenden rechnen das Werkzeug einmal nach (P2a) und bereiten dann Rohdaten aus der Pipeline so auf, dass das Werkzeug das Richtige misst (P2b). Das ist die Arbeit eines Cloud Engineers rund um jedes Dashboard: festlegen, was zählt, Daten aufbereiten, Ergebnis prüfen und einordnen.

## P2a: Eine Woche nachrechnen

Die Lösung steht in [`DOKUMENTATION.md`](../DOKUMENTATION.md) unter **P2a**. Rechenweg für [`data/woche.csv`](../data/woche.csv), Messzeitraum 7 Tage:

| # | deployed_at | Lead Time | failed | Recovery | rework |
|---|-------------|-----------|--------|----------|--------|
| 1 | Mo 09:00 | 3 h | nein | | nein |
| 2 | Di 10:00 | 5 h | nein | | nein |
| 3 | Mi 11:00 | 2 h | **ja** | 0.5 h | nein |
| 4 | Do 14:00 | 30 h | nein | | nein |
| 5 | Fr 09:00 | 4 h | **ja** | 1.5 h | nein |
| 6 | Fr 10:30 | 0.5 h | nein | | **ja** |
| 7 | Fr 16:00 | 6 h | nein | | nein |

| Metrik | Rechnung | Wert | Stufe |
|--------|----------|------|-------|
| Deployment Frequency | 7 ÷ 7 Tage | 1.0 pro Tag | Elite (genau auf der Grenze `>= 1`) |
| Lead Time for Changes | sortiert 0.5, 2, 3, **4**, 5, 6, 30 | 4 h | Elite |
| Change Failure Rate | 2 ÷ 7 | 28.6 % | Niedrig |
| Failed Deployment Recovery Time | Median von 0.5 h und 1.5 h = (0.5 + 1.5) ÷ 2 | 1.0 h | Hoch (Elite verlangt **unter** 1 h) |
| Rework Rate | 1 ÷ 7 | 14.3 % | – |

Die Classroom-Prüfung akzeptiert Brüche (`2/7`), Prozente (`28.6 %`, `29 %`) und Dezimalzahlen (`0.29`), mit kleiner Rundungstoleranz.

## P2b: Rohdaten aufbereiten

Die Lösung ist [`data/team-shop.csv`](../data/team-shop.csv). Aus den zwölf Zeilen in [`data/rohdaten.csv`](../data/rohdaten.csv) werden neun Deployments:

| Zeile in den Rohdaten | Korrektur | Regel (Streitfall) |
|-----------------------|-----------|--------------------|
| 09.11. 14:00, `staging` | gelöscht | Nur Produktion zählt (3) |
| 11.11. 10:00, automatischer Rollback um 10:03 | `failed = ja`, `restored_at = 2026-11-11T10:03:00Z` | Rollback ist ein sofortiger Eingriff (1) |
| 12.11. 08:00, Feature Flag im Admin-Panel | gelöscht | Kein Pipeline-Lauf, also kein Deployment (2) |
| 16.11. 10:00, `staging` | gelöscht | Nur Produktion zählt (3) |
| 17.11. 09:00, AWS-Ausfall | `failed = nein`, `restored_at` geleert | Keine eigene Änderung, gehört ins Incident-Management (4) |
| Kopfzeile | `first_commit_at` → `committed_at` | Lead Time ab dem ersten Commit (5) |

```bash
python dora.py data/team-shop.csv --tage 14
```

```
Messzeitraum: 14 Tage, 9 Deployments

| Metrik | Wert | Stufe |
|--------|------|-------|
| Deployment Frequency | 0.6 pro Tag | Hoch |
| Lead Time for Changes | 5.0 h | Elite |
| Change Failure Rate | 22 % | Niedrig |
| Failed Deployment Recovery Time | 1.5 h | Hoch |
| Rework Rate | 11 % | – |
```

Zum Vergleich die Rohdaten mit nur umbenannter Spalte: 12 Deployments, Change Failure Rate 17 % (Mittel), Recovery Time 2.5 h. **Die bereinigten Zahlen sehen schlechter aus.** Das ist der wichtigste Punkt für die Besprechung: Eine lockere Definition macht die Zahlen schöner, nicht die Lieferung besser (Goodhart, Theorie 2).

## Typische Fehler

| Symptom in der Prüfung | Ursache | Hinweis |
|------------------------|---------|---------|
| P2a Recovery rot mit 0 h oder 0.29 h | Median oder Durchschnitt über alle sieben Deployments statt nur über die fehlgeschlagenen | Nur Zeilen mit `failed = ja` zählen |
| P2a Lead Time rot mit 7.2 h | Durchschnitt statt Median | Werte sortieren, mittleren nehmen |
| P2b «nur Produktions-Deployments» rot | Staging-Zeilen oder die Feature-Flag-Zeile stehen noch | Zeilen löschen, nicht nur `failed` ändern |
| P2b «Lead Time ab dem ersten Commit» rot | `merged_at` in `committed_at` umbenannt | `first_commit_at` ist der Beginn der Lead Time |
| P2b «Fehler nach der Kursdefinition» rot | Rollback nicht markiert, AWS-Ausfall noch `ja` oder `restored_at` vergessen | `restored_at` = Zeitpunkt des Rollbacks, 10:03 |
| `dora.py` meldet `KeyError: 'committed_at'` | Spalte nicht umbenannt | Kopfzeile in `team-shop.csv` anpassen |
| P2b-Werte rot, obwohl die CSV stimmt | Werte aus der unbereinigten Datei eingetragen | `dora.py` nochmals auf `team-shop.csv` laufen lassen |

## Ausblick ins Projekt

Im Projekt kopiert die Gruppe `dora.py` unverändert nach `scripts/dora.py`. Dort erzeugt `scripts/dora_collect.py` das Protokoll direkt aus der GitHub-API, nach denselben Definitionen wie in P2b: nur erfolgreiche Läufe auf `main`, Fehler nur über Incident-Issues, Lead Time ab dem ältesten neuen Commit.
