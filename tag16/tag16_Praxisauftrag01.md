# Tag 16 – P0 Setup und P1 Streitfälle

**Zeit:** P0 nebenbei, P1 10 Min (Praxis, timeboxed) | **Format:** Gruppen à 3–4, ein Nimbus-Board pro Gruppe

## P0: Setup

| Schritt | Ergebnis |
|---------|----------|
| Classroom-Auftrag `tag16-praxis` annehmen | Eigenes Repository mit `dora.py`, `test_dora.py`, `data/` und `DOKUMENTATION.md` |
| Codespace öffnen (**Code** → **Codespaces** → **Create codespace on main**) | Python läuft, `python -m unittest` zeigt 19 Tests, die meisten rot |
| Nimbus-Board der Gruppe öffnen | Fünf Karten mit den Streitfällen sind sichtbar |

## P1: Musterlösung

Die Gruppen entscheiden auf dem Nimbus-Board und schreiben pro Fall eine Zeile Begründung. P1 wird nicht automatisch bewertet. Die Lehrperson bespricht die Boards zu Beginn von Theorie 2 (Folie «Rückblick P1»).

| Nr | Fall | Lesart von DORA | Begründung |
|----|------|-----------------|------------|
| 1 | Automatischer Rollback nach drei Minuten, keine Kundin hat etwas bemerkt. Fehlgeschlagenes Deployment? | **Ja** | Es brauchte einen sofortigen Eingriff, auch wenn ihn die Automatik erledigt hat. Ein schneller Rollback zeigt sich in einer kurzen Recovery Time, nicht in einer tieferen Change Failure Rate. |
| 2 | Feature Flag umgeschaltet, ohne neuen Code. Deployment? | **Je nach Festlegung** | Läuft die Konfiguration als Änderung durch die Pipeline in Produktion, zählt sie als Deployment. Entscheidend ist, dass das Team es einheitlich festlegt und dabei bleibt. |
| 3 | Deployment auf Staging. Zählt es für die Deployment Frequency? | **Nein** | DORA misst Lieferungen in Produktion, nur dort entsteht Wert für die Kundschaft. |
| 4 | AWS-Ausfall legt den Shop zwei Stunden lahm. Zählt das für die Change Failure Rate? | **Nein** | Der Ausfall entstand nicht durch eine eigene Änderung. Er gehört ins Incident-Management. Genau darum heisst die Metrik seit 2023 Failed *Deployment* Recovery Time. |
| 5 | Beginnt die Lead Time beim ersten Commit statt beim Merge? | **Ja** | DORA misst vom Commit bis zur Produktion. Wer erst ab dem Merge misst, versteckt die Zeit, die ein Pull Request auf ein Review wartet. |

## Woran man eine gute Entscheidung erkennt

| Gut | Schwach |
|-----|---------|
| Die Begründung stützt sich auf eine Definition aus Theorie 1: «sofortiger Eingriff», «in Produktion», «durch eine eigene Änderung» | «Fühlt sich so an», «ist ja nicht so schlimm» |
| Bei Fall 2 nennt die Gruppe eine Regel, die sie künftig anwendet | Bei Fall 2 entscheidet die Gruppe ohne Regel, beim nächsten Fall vielleicht anders |
| Die Gruppe merkt, dass Fall 1 die Change Failure Rate verschlechtert, aber die Recovery Time verbessert | Die Gruppe zählt Fall 1 nicht, weil «niemand etwas bemerkt hat» |

## Fragen für die Besprechung

- **«Ein automatischer Rollback ist doch ein Erfolg?»** Ja, für die Recovery Time. Das Deployment selbst war trotzdem fehlerhaft. Wer es nicht zählt, beschönigt die Change Failure Rate und verliert das Signal, dass die Tests vor dem Deployment etwas übersehen haben.
- **«Warum nicht einfach alles zählen, was durch die Pipeline geht?»** Weil dann Staging, Branch-Builds und Dokumentationsänderungen die Frequenz aufblähen. Das ist Goodhart in Reinform (Theorie 2).
- **«Wo setzt ihr das im Projekt um?»** In `DORA.md` unter **Definitionen** und in `scripts/dora_collect.py`: `status: success` auf `main` (Fall 3), Issues mit Label `incident` und SHA (Fälle 1 und 4), `first_commit_time()` (Fall 5).

## Typische Fehler

- **Fall 4 als Ja:** Die Gruppe denkt an «Ausfall = Fehler». Nachfragen: Welche eigene Änderung hat ihn ausgelöst?
- **Fall 5 als Nein mit «Merge ist der Start der Arbeit»:** Nachfragen: Wo wartet eine Änderung am längsten? Meist im Review.
- **Keine Begründung, nur Ja/Nein:** Ohne Begründung kann die Gruppe ihre Entscheidung im Projekt nicht in `DORA.md` übernehmen.
