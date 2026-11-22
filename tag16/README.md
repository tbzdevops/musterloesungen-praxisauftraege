# Tag 16 – Praxis-Musterlösung (DORA-Metriken)

Die Praxis folgt auf Theorie 1 und das Spiel «Release Rush» und macht die fünf DORA-Metriken messbar, ohne dass jemand programmiert: `dora.py` ist ein fertiges Werkzeug. Sie läuft in Gruppen à 3–4 mit einem **Nimbus-Board pro Gruppe**: P1 entscheidet die Gruppe auf dem Board, P2 bearbeitet jede Person im eigenen Classroom-Repository (`tag16-praxis`), die Gruppe hilft sich gegenseitig. Im Projekt setzen die Gruppen dasselbe Werkzeug auf die echten Daten ihrer TechStyle-Pipeline an (Repo `techstyle`, Branch `day_16_solution`).

**Zeit:** 45 Min inklusive 10 Min Pause, die Gruppe legt die Pause selbst.

| Auftrag | Zeit | Ergebnis | Erklärung |
|---------|------|----------|-----------|
| **P0** Setup und **P1** Streitfälle | 10 Min | Entscheid und Begründung pro Fall auf dem Nimbus-Board | [tag16_Praxisauftrag01.md](tag16_Praxisauftrag01.md) |
| **P2** Messen und prüfen | 25 Min | P2a: eine Woche nachgerechnet; P2b: `data/team-shop.csv` aufbereitet, Werte und Stufen | [tag16_Praxisauftrag02.md](tag16_Praxisauftrag02.md) |
| **P3** Zwei Teams vergleichen (für Schnelle) | – | Vergleich in `DOKUMENTATION.md` | [tag16_Praxisauftrag03.md](tag16_Praxisauftrag03.md) |

---

## Aufbau

Dieser Branch entspricht einem fertig bearbeiteten Classroom-Repository (`tag16-praxis`), ohne die Autograding-Dateien:

```
dora.py                             # fertiges Werkzeug, unverändert aus der Vorlage
data/woche.csv                      # P2a: 7 Deployments in einer Woche
data/rohdaten.csv                   # P2b: Pipeline-Export, unverändert aus der Vorlage
data/team-shop.csv                  # P2b: Lösung, nach der Kursdefinition bereinigt
data/team-kasse.csv                 # P3: 37 kleine Deployments in 28 Tagen
data/team-katalog.csv               # P3: 6 Wochen-Releases in 28 Tagen
DOKUMENTATION.md                    # P2a, P2b und P3: Werte und Antworten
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
- **Einem Werkzeug vertraut man erst, wenn man es einmal nachgerechnet hat.** In P2a liegt die Lead Time im Median bei 4 h, im Durchschnitt bei 7.2 h. Ein liegengebliebener Commit zieht den Durchschnitt weit nach oben, den Median kaum.
- **Recovery Time nur über fehlgeschlagene Deployments.** Wer alle Deployments mitrechnet, bekommt 0 h.
- **Grenzen genau lesen.** Recovery Time genau 1.0 h ist **Hoch**, nicht Elite, weil Elite «unter 1 h» verlangt. Deployment Frequency genau 1.0 pro Tag ist Elite («mind. 1»).
- **Aufbereiten ist die eigentliche Arbeit.** Die bereinigten Rohdaten sehen schlechter aus (Change Failure Rate 22 % statt 17 %). Eine lockere Definition macht die Zahlen schöner, nicht die Lieferung besser: Goodhart.
- **Kein Zielkonflikt.** Team Kasse liefert oft und stabil, Team Katalog selten und instabil. Das Spiel «Release Rush» vor der Praxis hat denselben Effekt gezeigt.

---

## Eigene Lösung überprüfen

### Lokal

```bash
bash tag16/verify.sh        # P2 und P3
bash tag16/verify.sh 2      # nur P2
```

Das Skript prüft P2 mit derselben Logik wie die Classroom-Prüfung (`praxis-day16`, `.github/classroom/checks/day-16.sh`, 7 Kriterien) und kontrolliert für P3, dass die Werte in `DOKUMENTATION.md` zu dem passen, was `dora.py` rechnet. Erwartete Ausgabe:

```
✅ Erfüllt:    9
❌ Fehlen:     0
```

### In GitHub Actions

Nach jedem Push läuft [`tag16-praxis.yml`](../.github/workflows/tag16-praxis.yml):

| Job | Beweist |
|-----|---------|
| P2 und P3 prüfen | `tag16/verify.sh` ist grün |
| Protokolle durchrechnen | `dora.py` rechnet alle vier Protokolle, die Tabellen stehen in der Zusammenfassung des Laufs |

---

## Voraussetzungen (für die eigene Durchführung)

- GitHub Codespace (empfohlen) oder lokal Python 3
- Keine Pakete: `dora.py` braucht nur die Standardbibliothek
- Für P1: Zugang zum Nimbus-Board der Gruppe
