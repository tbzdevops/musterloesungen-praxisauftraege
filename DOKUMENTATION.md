# Tag 16 Praxis – DORA-Metriken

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
