# Tag 16 – Praxis-Musterlösung (DORA-Metriken)

Die Praxis folgt direkt auf Theorie 1 und macht die fünf DORA-Metriken rechenbar. Sie läuft in Gruppen à 3–4 mit einem **Nimbus-Board pro Gruppe**: P1 entscheidet die Gruppe auf dem Board, den Rechenkern in P2 schreibt jede Person im eigenen Classroom-Repository (`tag16-praxis`), die Gruppe hilft sich gegenseitig. Danach folgt das Spiel «Release Rush», und im Projekt setzen die Gruppen denselben Rechenkern auf die echten Daten ihrer TechStyle-Pipeline an (Repo `techstyle`, Branch `day_16_solution`).

**Zeit:** 45 Min inklusive 10 Min Pause, die Gruppe legt die Pause selbst.

| Auftrag | Zeit | Ergebnis | Erklärung |
|---------|------|----------|-----------|
| **P0** Setup und **P1** Streitfälle | 10 Min | Entscheid und Begründung pro Fall auf dem Nimbus-Board | [tag16_Praxisauftrag01.md](tag16_Praxisauftrag01.md) |
| **P2** Rechenkern `dora.py` | 25 Min | Sechs Funktionen ergänzt, alle Tests grün | [tag16_Praxisauftrag02.md](tag16_Praxisauftrag02.md) |
| **P3** Zwei Teams vergleichen (für Schnelle) | – | Vergleich in `DOKUMENTATION.md` | [tag16_Praxisauftrag03.md](tag16_Praxisauftrag03.md) |

---

## Aufbau

Dieser Branch entspricht einem fertig bearbeiteten Classroom-Repository (`tag16-praxis`), ohne die Autograding-Dateien:

```
dora.py                             # P2: die sechs Funktionen sind ergänzt
test_dora.py                        # unverändert aus der Vorlage
data/team-kasse.csv                 # Protokoll: 37 kleine Deployments in 28 Tagen
data/team-katalog.csv               # Protokoll: 6 Wochen-Releases in 28 Tagen
DOKUMENTATION.md                    # P3: Vergleich und Antwort
.github/workflows/tag16-praxis.yml  # wiederholt P2 und P3 im Runner
tag16/
├── README.md                       # diese Übersicht
├── verify.sh                       # lokale Selbstkontrolle
├── tag16_Praxisauftrag01.md        # P0 und P1 (Nimbus-Board)
├── tag16_Praxisauftrag02.md        # P2
└── tag16_Praxisauftrag03.md        # P3
```

## Kernaussagen für die Besprechung

- **Definitionen vor Zahlen.** Die Streitfälle aus P1 zeigen, dass dieselben Daten je nach Festlegung andere Werte ergeben. Ein Team legt fest, bevor es misst, und bleibt dann dabei.
- **Median statt Durchschnitt.** Ein liegengebliebener Commit über das Wochenende zieht den Durchschnitt der Lead Time weit nach oben, den Median kaum.
- **Leere Fälle sind keine Null.** Ohne fehlgeschlagene Deployments gibt es keine Recovery Time. `None` (Anzeige «–») ist ehrlicher als `0`.
- **Grenzen genau lesen.** Die Kursskala nutzt `>=` bei der Frequenz, `<` bei Zeiten und `<=` bei der Change Failure Rate. Wer die Grenzen im Docstring überliest, scheitert an `TestClassify`.
- **Kein Zielkonflikt.** Team Kasse liefert oft und stabil, Team Katalog selten und instabil. Das Spiel «Release Rush» direkt nach der Praxis zeigt denselben Effekt.

---

## Eigene Lösung überprüfen

### Lokal

```bash
python -m unittest -v       # alle 19 Tests
bash tag16/verify.sh        # P2 und P3
bash tag16/verify.sh 2      # nur P2
```

Das Skript prüft P2 mit denselben Regeln wie die Classroom-Prüfung (`praxis-day16`, `.github/classroom/checks/day-16.sh`, 7 Kriterien) und kontrolliert, dass die Werte in `DOKUMENTATION.md` zu dem passen, was `dora.py` rechnet. Erwartete Ausgabe:

```
✅ Erfüllt:    9
❌ Fehlen:     0
```

### In GitHub Actions

Nach jedem Push läuft [`tag16-praxis.yml`](../.github/workflows/tag16-praxis.yml):

| Job | Beweist |
|-----|---------|
| P2 und P3 prüfen | Alle Tests grün, `tag16/verify.sh` ist grün |
| Beide Teams durchrechnen | `dora.py` rechnet beide Protokolle, die Tabellen stehen in der Zusammenfassung des Laufs |

---

## Voraussetzungen (für die eigene Durchführung)

- GitHub Codespace (empfohlen) oder lokal Python 3
- Keine Pakete: `dora.py` und `test_dora.py` brauchen nur die Standardbibliothek
- Für P1: Zugang zum Nimbus-Board der Gruppe
