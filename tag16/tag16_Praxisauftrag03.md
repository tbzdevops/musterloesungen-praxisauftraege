# Tag 16 – P3 (für Schnelle): Zwei Teams vergleichen

**Format:** jede Person, freiwillig (die Classroom-Prüfung zeigt ⭐, bewertet aber nicht)

## Musterlösung

```bash
python dora.py data/team-kasse.csv --tage 28
python dora.py data/team-katalog.csv --tage 28
```

| Metrik | Team Kasse | Team Katalog |
|--------|------------|--------------|
| Deployment Frequency | 1.3 pro Tag (Elite) | 0.2 pro Tag (Hoch) |
| Lead Time for Changes | 2.9 h (Elite) | 145.5 h (Hoch) |
| Change Failure Rate | 3 % (Elite) | 33 % (Niedrig) |
| Failed Deployment Recovery Time | 0.4 h (Elite) | 17.5 h (Hoch) |
| Rework Rate | 3 % | 33 % |

Die ausgefüllte Fassung mit Antwort steht in [`DOKUMENTATION.md`](../DOKUMENTATION.md).

## Stimmt «Wir deployen selten, dafür sicher»?

**Nein.** Team Katalog deployt seltener **und** unsicherer: Zwei von sechs Deployments brauchten sofort einen Eingriff, die Behebung dauerte im Median 17.5 Stunden. Team Kasse liefert 37 kleine Änderungen mit genau einem Fehler, der nach rund 25 Minuten behoben war.

Das ist der fehlende Zielkonflikt aus der DORA-Forschung: Ein Wochen-Release sammelt viele Änderungen und damit viel Risiko, und wenn es schiefgeht, sucht man den Fehler in vielen Änderungen gleichzeitig.

## Welche Fähigkeit zuerst?

Mehrere Antworten sind gut, solange Metrik, Fähigkeit und erwartete Wirkung zusammenpassen:

| Fähigkeit | Wirkt zuerst auf | Begründung |
|-----------|------------------|------------|
| **Testautomatisierung, Quality Gates** | Change Failure Rate | Weniger Fehler erreichen Produktion. Erst damit traut sich das Team kleinere, häufigere Releases zu |
| **Kleine Batches, Trunk-Based Development** | Lead Time, Deployment Frequency | Änderungen warten nicht mehr eine Woche auf das nächste Release |
| **Rollback und Monitoring** | Recovery Time | 17.5 Stunden bis zur Erholung heisst: Der Fehler wird spät bemerkt oder ist schwer zurückzurollen |

Eine gute Antwort nennt alle vier Teile wie die Massnahme im Projekt: Metrik, Fähigkeit, Massnahme und Erfolgsmessung, z.B. «Change Failure Rate 33 % → Testautomatisierung → Smoke-Test des Katalogs vor jedem Deployment → in vier Wochen unter 20 %».

## Bezug zum Spiel

Im Spiel «Release Rush» direkt nach der Praxis erleben die Gruppen denselben Unterschied selbst. Das Spielprotokoll aus Nimbus hat dasselbe CSV-Format und lässt sich mit `python dora.py <export>.csv --tage 42` durchrechnen (sechs Runden = sechs Wochen).
