# Tag 16 – P2: Rechenkern dora.py

**Zeit:** 25 Min (Praxis, timeboxed) | **Format:** jede Person im eigenen Repository, die Gruppe hilft sich

## Musterlösung

Die ergänzten Funktionen stehen in [`dora.py`](../dora.py). Gegeben waren `load()`, `hours()` und `period_days()`.

```python
def deployment_frequency(deployments, days):
    if not deployments or not days:
        return 0
    return len(deployments) / days


def lead_time_hours(deployments):
    if not deployments:
        return None
    return statistics.median(hours(d["deployed_at"] - d["committed_at"]) for d in deployments)


def change_failure_rate(deployments):
    if not deployments:
        return None
    return sum(1 for d in deployments if d["failed"]) / len(deployments)


def recovery_time_hours(deployments):
    times = [hours(d["restored_at"] - d["deployed_at"])
             for d in deployments if d["failed"] and d["restored_at"]]
    return statistics.median(times) if times else None


def rework_rate(deployments):
    if not deployments:
        return None
    return sum(1 for d in deployments if d["rework"]) / len(deployments)


def classify(metric, value):
    if value is None:
        return "–"
    if metric == "frequency":
        limits = (value >= 1, value >= 1 / 7, value >= 1 / 30)
    elif metric == "lead_time":
        limits = (value < 24, value < 168, value < 720)
    elif metric == "change_failure_rate":
        limits = (value <= 0.05, value <= 0.10, value <= 0.20)
    elif metric == "recovery":
        limits = (value < 1, value < 24, value < 168)
    else:
        raise ValueError(f"Unbekannte Metrik: {metric}")
    for stufe, erfuellt in zip(STUFEN, limits):
        if erfuellt:
            return stufe
    return STUFEN[-1]
```

## Kontrolle

```bash
python -m unittest -v test_dora.TestLeadTime   # eine Testklasse
python -m unittest -v                          # alle 19 Tests
python dora.py data/team-kasse.csv --tage 28
```

Erwartete Ausgabe für Team Kasse:

```
Messzeitraum: 28 Tage, 37 Deployments

| Metrik | Wert | Stufe |
|--------|------|-------|
| Deployment Frequency | 1.3 pro Tag | Elite |
| Lead Time for Changes | 2.9 h | Elite |
| Change Failure Rate | 3 % | Elite |
| Failed Deployment Recovery Time | 0.4 h | Elite |
| Rework Rate | 3 % | – |
```

Die Classroom-Prüfung (7 Kriterien) läuft je Kriterium eine Testklasse und verlangt zum Schluss, dass `test_dora.py` unverändert ist und die ganze Suite grün läuft.

## Typische Fehler

| Symptom | Ursache | Hinweis |
|---------|---------|---------|
| `TestRecoveryTime` rot, `ZeroDivisionError` oder Median über alle Deployments | Die Recovery Time wird über alle Deployments gerechnet | Nur fehlgeschlagene Deployments mit `restored_at` zählen |
| `TestRecoveryTime` erwartet `None`, bekommt `0` | Leerer Fall als Null zurückgegeben | Ohne Fehler gibt es keine Erholungszeit: `None` |
| `TestClassify` rot bei genau `1.0`, `24` oder `0.05` | `>` statt `>=`, `<=` statt `<` | Grenzen im Docstring genau lesen |
| `TestLeadTime` rot um wenige Stunden | Durchschnitt statt Median | `statistics.median()` |
| `TypeError: unsupported operand type(s) for -: 'str'` | Zeitstempel selbst aus der CSV gelesen | `load()` liefert bereits `datetime`-Objekte |
| Letztes Kriterium rot, obwohl alle Tests grün | `test_dora.py` geändert | `git checkout $(git rev-list --max-parents=0 HEAD) -- test_dora.py` |

## Ausblick ins Projekt

Im Projekt kopiert die Gruppe `dora.py` unverändert nach `scripts/dora.py`. `scripts/dora_collect.py` erzeugt dasselbe CSV-Format aus der GitHub-API, darum braucht der Rechenkern keine Anpassung.
