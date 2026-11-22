# Tag 16 Praxis – DORA-Metriken

## P2a: Eine Woche nachrechnen

<!--
Rechnet die fünf Metriken für data/woche.csv von Hand, mit dem Taschenrechner
oder einer Tabellenkalkulation aus (Messzeitraum: 7 Tage). Tragt das Ergebnis
in die Spalte «Von Hand» ein, als Zahl mit Einheit, z.B. «0.5 pro Tag»,
«12 h» oder «25 %». Danach:
    python dora.py data/woche.csv --tage 7
und das Ergebnis des Werkzeugs in die Spalte «dora.py» übertragen.
-->

| Metrik | Von Hand | dora.py |
|--------|----------|---------|
| Deployment Frequency | 7 ÷ 7 = 1 pro Tag | 1.0 pro Tag (Elite) |
| Lead Time for Changes | 4 h | 4.0 h (Elite) |
| Change Failure Rate | 2/7 = 28.6 % | 29 % (Niedrig) |
| Failed Deployment Recovery Time | Median von 0.5 h und 1.5 h = 1 h | 1.0 h (Hoch) |
| Rework Rate | 1/7 = 14.3 % | 14 % |

### Median oder Durchschnitt?

<!--
Wie gross wäre der Durchschnitt der Lead Time? Warum nimmt DORA den Median?
Ein bis zwei Sätze genügen.
-->

Sortiert sind die Lead Times 0.5, 2, 3, 4, 5, 6 und 30 Stunden. Der Median ist
der mittlere Wert, 4 h. Der Durchschnitt wäre 50.5 ÷ 7 = 7.2 h, weil die eine
Änderung, die über Nacht liegen blieb (30 h), ihn stark nach oben zieht. Der
Median zeigt, wie lange eine typische Änderung braucht.

## P2b: Rohdaten aufbereiten

<!--
Erstellt aus data/rohdaten.csv die Datei data/team-shop.csv nach der
Kursdefinition in der Aufgabe. Danach:
    python dora.py data/team-shop.csv --tage 14
und Werte und Stufen aus dem Bericht hier eintragen.
-->

| Metrik | Wert | Stufe |
|--------|------|-------|
| Deployment Frequency | 0.6 pro Tag | Hoch |
| Lead Time for Changes | 5.0 h | Elite |
| Change Failure Rate | 22 % | Niedrig |
| Failed Deployment Recovery Time | 1.5 h | Hoch |
| Rework Rate | 11 % | – |

### Was hat das Aufbereiten verändert?

<!--
Welche Korrektur hat die Zahlen am stärksten verändert? Sehen die
bereinigten Zahlen besser oder schlechter aus als die Rohdaten, und warum
ist das trotzdem richtig?
-->

Am stärksten hat sich die Change Failure Rate verändert: Unbereinigt zeigt
dora.py 17 % (Mittel), bereinigt 22 % (Niedrig). Der automatische Rollback
war in den Rohdaten nicht als Fehler markiert, dafür zählte der AWS-Ausfall
mit, und die Staging-Deployments und die Feature-Flag-Umschaltung haben die
Zahl der Deployments von 9 auf 12 aufgebläht. Die bereinigten Zahlen sehen
schlechter aus, messen aber das, was wir festgelegt haben: Lieferungen in
Produktion und Fehler, die eine eigene Änderung verursacht hat. Schönere
Zahlen durch eine lockere Definition wären genau die Falle aus Goodharts
Gesetz.

## P3 (für Schnelle): Zwei Teams im Vergleich

<!--
Lasst dora.py auf beide Protokolle laufen:
    python dora.py data/team-kasse.csv --tage 28
    python dora.py data/team-katalog.csv --tage 28
und tragt die Werte mit Stufe ein, z.B. «1.3 pro Tag (Elite)».
-->

| Metrik | Team Kasse | Team Katalog |
|--------|------------|--------------|
| Deployment Frequency | 1.3 pro Tag (Elite) | 0.2 pro Tag (Hoch) |
| Lead Time for Changes | 2.9 h (Elite) | 145.5 h (Hoch) |
| Change Failure Rate | 3 % (Elite) | 33 % (Niedrig) |
| Failed Deployment Recovery Time | 0.4 h (Elite) | 17.5 h (Hoch) |
| Rework Rate | 3 % | 33 % |

### Stimmt «Wir deployen selten, dafür sicher»?

<!--
Das Team Katalog sagt: «Wir deployen nur einmal pro Woche, dafür sicher.»
Was zeigen die Daten? Welche Fähigkeit (Capability) würdet ihr beim Team
Katalog zuerst verbessern, und welche Metrik sollte sich dadurch bewegen?
-->

Nein. Team Katalog deployt seltener **und** unsicherer: Zwei von sechs
Deployments brauchten sofort einen Eingriff (Change Failure Rate 33 %, Stufe
Niedrig), und die Behebung dauerte im Median 17.5 Stunden statt 0.4 Stunden.
Team Kasse liefert 37 kleine Änderungen und hat genau einen Fehler. Das ist der
fehlende Zielkonflikt aus der Theorie: Grosse Wochen-Batches sammeln Risiko,
und wenn sie schiefgehen, sucht man den Fehler in vielen Änderungen.

Zuerst würden wir beim Team Katalog **Testautomatisierung mit Quality Gates**
verbessern, damit kleinere Batches sicher ausgeliefert werden können. Bewegen
sollte sich zuerst die **Change Failure Rate** (Ziel: unter 20 %), danach mit
kleineren, häufigeren Deployments die **Lead Time** und die **Deployment
Frequency**.
