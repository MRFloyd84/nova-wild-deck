# Neue Inhalte in 0.6.0

Aus den Spieldaten erzeugt mit `tools/gen_docs_060.gd`. Enthält alle Geheimnisse des Updates.

## Legendäre Anomalien (10)

Im normalen Durchlauf ab Sektor 3 mit 5 % Chance je Shop, im Endlosmodus 15 %. Dazu eine Kapsel mit drei Legendären zu Beginn jeder Endlosphase.

| Name | Klassen | Wirkung | Schwäche | Tipp | Freischaltung |
|---|---|---|---|---|---|
| **Kollapsar** | Leere, Gravitation | Die erste abgeworfene Karte jeder Runde wird zerstört. Mit jeder zerstörten Karte steigt die Masse und verändert ihre Wirkung. | Wirkt nicht mehr, wenn dein Deck nur noch 12 Karten hat. | Die Reihenfolge auf der Hand entscheidet, welche Karte zuerst fällt. | von Beginn an |
| **Ghost Core** | Synthese, Leere | Übernimmt die Wertungseffekte einer Nachbarin, um 25 % verstärkt: in der 1. und 3. Hand der Runde die linke, in der 2. und 4. die rechte. | Kopiert weder Wachstum noch Zerstörung und keine anderen kopierenden Anomalien. | Stelle sie zwischen deine zwei stärksten Anomalien. | von Beginn an |
| **Zeitbruch** | Zeit, Ordnung | Jede Hand mit höchstens 3 Karten lädt 1 Echo (höchstens 2). Werden 5 Karten gewertet, wird jede davon je Echo 1-mal erneut ausgelöst. | Die Entladung verbraucht alle Echos. | Echos bleiben über Runden hinweg erhalten. Heb sie für den Boss auf. | von Beginn an |
| **Schwarze Sonne** | Leere, Energie | Jede aktive verfluchte Anomalie gibt +0,3 zum ×1 Multiplikator, höchstens 4-mal. Ihre positiven Wertungseffekte sind um 35 % stärker. | Nach jedem Boss-Sieg erhältst du eine zufällige verfluchte Anomalie, wenn ein Platz frei ist. | Alle Nachteile bleiben. Wähle Flüche, die sich nicht gegenseitig bremsen. | Besiege einen geheimen Boss. |
| **Bauplan** | Ordnung, Synthese | Ihre beiden Nachbarn reagieren miteinander, als lägen sie nebeneinander. Jede verschiedene aktive Resonanz gibt +9 Multiplikator. | – | Suche drei Anomalien, bei denen jede mit jeder reagiert. | Gewinne eine Herausforderung mit 4 aktiven Resonanzen. |
| **Unendlichkeit** | Ordnung, Gravitation | ×1,4 Multiplikator beim Ausspielen. Jeder Rundensieg mit mindestens 1 übrigen Hand erhöht den Wert um 0,06, höchstens 16-mal. | Ein Sieg erst mit der letzten Hand kostet 3 Schritte. | Die Stufen bleiben nur, solange du die Schritte hältst. | Erreiche im Endlosmodus System Corruption. |
| **Tote Frequenz** | Leere, Chaos | ×1,2 Multiplikator beim Ausspielen, dazu +0,9 für jede abgeschaltete Anomalie, höchstens 3. | Schaltet in jeder Runde die Anomalie rechts daneben ab. | Opfere rechts davon eine schwache Karte. Boss-Störungen zählen mit. | von Beginn an |
| **Speicherabbild** | Materie, Synthese | Deine Hand gilt zusätzlich als jede Kombination, die du in dieser Runde schon gespielt hast. Jede davon gibt +10 Multiplikator, höchstens 4-mal. | In der ersten Hand der Runde wirkungslos. | Spiele zuerst ein Paar, dann einen Flush: Beide Boni wirken zusammen. | von Beginn an |
| **Neuronales Netz** | Synthese, Energie | ×1,5 Multiplikator, wenn die Kombination keine deiner letzten zwei ist. Jede neu gelernte Kombination erhöht den Wert dauerhaft um 0,12, höchstens 10-mal. | Wiederholungen geben nichts. | Plane drei Kombinationen, zwischen denen du wechselst. | von Beginn an |
| **Notfallprotokoll** | Energie, Zeit | ×4 Multiplikator in der letzten Hand der Runde, wenn du bis dahin weniger als die Hälfte des Ziels hast. | Danach muss sie sich über 3 Rundensiege neu aufladen. | Sie rettet keine schwache Hand. Heb deine beste für den Schluss auf. | Erreiche in einer Hand 1.000 Multiplikator. |

Schwarze Sonne, Bauplan und die übrigen Kopier- und Verstärkerregeln stehen in `docs/ARCHITEKTUR.md`.

## Startdecks

| Deck | Regeln | Nachteil | Freischaltung |
|---|---|---|---|
| **Fluchdeck** | Start mit der verfluchten Anomalie Blood Circuit. Jede aktive verfluchte Anomalie gibt zusätzlich ×1,1 Multiplikator, und jeder Shop bietet eine an. | 1 Platz für Anomalien weniger. Verfluchte Anomalien lassen sich nicht verkaufen. | Gewinne mit mindestens einer verfluchten Anomalie im Besitz. |
| **Glitchdeck** | 2 markierte Handkarten verwandeln sich nach deiner nächsten Hand oder deinem nächsten Abwurf. Du siehst vorher, in was. Jede Verwandlung gibt der Karte +8 Punkte. | Die Verwandlungen sind dauerhaft und lassen sich nur durch Ausspielen oder Abwerfen vermeiden. | Gewinne mit dem Chaosdeck. |
| **Nullsektor-Deck** | Nur 28 Karten: 7 bis König. Nach jedem Boss-Sieg erhältst du eine Annihilation, wenn Platz ist. | 1 Handkarte und 1 Hand weniger. Neue Spielkarten lösen sich sofort in 3 Lumen auf. | Zerstöre in einem Durchlauf mindestens 10 Karten und gewinne ihn. |

## Endlosmodus

Der Sieg nach Sektor 8 bleibt gewertet, egal was danach passiert.

| Phase | ab Sektor | Regel |
|---|---|---|
| **Signal Instability** | 9 | Jeder Sektor bringt eine Systemanomalie. Du wählst eine von zwei. |
| **System Corruption** | 13 | Bosse tragen jetzt eine zweite Regel. |
| **Beyond Reality** | 17 | Die Regeln der Wertung selbst geraten ins Wanken. |
| **The Abyss** | 21 | Zwei Systemanomalien wirken zugleich. |
| **Infinite Signal** | 31 | Jeder Sektor ist eine neue Mischung. Ein Ende gibt es nicht. |

### Systemanomalien (8)

Gelten einen Sektor lang und stehen vor der ersten Herausforderung fest. Es liegen immer zwei Angebote bereit.

| Name | Wirkung | Gegenmittel | ab Phase |
|---|---|---|---|
| **Signal Interference** | Jede zweite Verbindung zwischen deinen Anomalien ist tot. Alle übrigen Resonanzen wirken doppelt. | Lege deine beste Resonanz auf Verbindung 1 oder 3. | 1 |
| **Gravity Shift** | Deine Anomalie ganz links wirkt 50 % stärker, die ganz rechts 30 % schwächer. | Nach links gehört, was ohne die anderen auskommt. | 1 |
| **Economic Collapse** | Jeder Kauf verteuert den restlichen Shop um 20 %. Anomalien bringen beim Verkauf das Doppelte. | Kaufe das Wichtigste zuerst und trenne dich von Ballast. | 1 |
| **Memory Corruption** | Zu Rundenbeginn erhalten 8 zufällige Karten ein Material und 4 andere geben keine Punkte. Beides endet mit der Runde. | Sieh zu Rundenbeginn ins Deck. Halte die veränderten Karten. | 1 |
| **Energy Shortage** | 1 Abwurf weniger pro Runde. Jeder Abwurf, den du beim Rundensieg übrig hast, bringt 3 Lumen. | Spiele auch mittelmäßige Hände und kassiere den Rest. | 2 |
| **Signal Overload** | Bringt eine Hand mehr als 60 % des Ziels, erhältst du 4 Lumen. Dafür fällt in der nächsten Hand deine linke Anomalie aus. | Schiebe nach dem großen Treffer etwas Entbehrliches nach links. | 2 |
| **Time Distortion** | Karten und Anomalien wirken von rechts nach links. Die zuletzt gewertete Karte wird 1-mal erneut ausgelöst. | Drehe die Reihenfolge deiner Anomalien um. | 3 |
| **Blackout** | Anomalien der einer angekündigten Klasse sind abgeschaltet. Alle anderen wirken 25 % stärker. | Nutze den Shop, um die betroffene Klasse zu ersetzen. | 3 |

### Direktiven

Freiwilliges Ziel in der zweiten Herausforderung jedes Endlossektors. Verfehlen kostet nichts.

| Aufgabe |
|---|
| Gewinne mit mindestens 2 übrigen Händen. |
| Gewinne, ohne abzuwerfen. |
| Spiele mindestens 3 verschiedene Kombinationen. |
| Spiele eine Straße oder einen Flush. |
| Spiele höchstens 10 Karten aus. |
| Erreiche das Ziel mit einer einzigen Hand. |

Belohnungen: +12 Lumen · Deine häufigste Kombination steigt 2 Stufen · Eine legendäre Anomalie zum halben Preis im nächsten Shop · Dauerhaft ×1,15 Multiplikator

### Bosse des Endlosmodus

Alle vier Sektoren einer davon, sonst die bekannten.

| Boss | ab Sektor | Regel (Boss-Stufe Arcade) |
|---|---|---|
| **The Observer** | 9 | Wiederholst du eine deiner letzten 3 Hände, auch aus früheren Runden, gilt ×0,45 Multiplikator. Jede andere Kombination erhält ×1,25. |
| **The Archivist** | 9 | Die besten 25 % deiner Karten sind in dieser Runde eingezogen. Es zählen Kartenwert und Modifikationen. |
| **The Reflection** | 11 | Jede erneute Auslösung einer Karte erhöht das Ziel um 4 %. Kopierende Anomalien sind wirkungslos. Hände in dieser Runde: -1. |
| **The Broken System** | 13 | Die Regel wechselt mit jeder Hand, die nächste siehst du immer vorher. Jetzt: Punkte und Multiplikator der Kombination selbst sind vertauscht. Danach: Gewertete Karten geben keine Kartenpunkte, dafür je +3 Multiplikator. |
| **The Abyss** | 16 | Drei Tiefen: Die Regel wechselt bei einem und bei zwei Dritteln des Ziels. Jetzt: Die erste und dritte Verbindung zwischen deinen Anomalien ist unterbrochen. Dort wirkt keine Resonanz. Danach: Bildkarten (B, D, K) werden nicht gewertet. Eine einzelne Hand zählt höchstens 40 % des Ziels. |

## Neue Synergien

| Name | Anomalien | Wirkung |
|---|---|---|
| **Offshore** | Tax Haven + Dyson-Sphäre | +0,3 Multiplikator je Lumen, das du besitzt (höchstens 40). |
| **Blutpreis** | Blood Circuit + Entropie | +7 Punkte je zerstörter Karte, höchstens 25. |
| **Lehrplan** | Archiv + Außenseiter | +9 Multiplikator, wenn du eine andere Kombination spielst als zuvor. |
| **Rückkopplung** | Echo + Zeitparadoxon | Die erste gewertete Karte gibt ×1,1 Multiplikator. |
| **Sauberer Schnitt** | Nullpunkt + Schredder | +1,5 Multiplikator je Karte, die dein Deck kleiner als beim Start ist (höchstens 16). |
| **Ruhmeshalle** | High Score + Arcade Master | ×1,15 Multiplikator, solange du noch mindestens 2 Hände übrig hast. |

## Neue Herausforderungen

| Name | Aufgabe |
|---|---|
| **Der Pakt** | Gewinne mit mindestens einer verfluchten Anomalie im Besitz. |
| **Ordnung im Rauschen** | Gewinne mit dem Chaosdeck. |
| **Reinraum** | Zerstöre in einem Durchlauf mindestens 10 Karten und gewinne ihn. |
| **Volles Netz** | Gewinne eine Herausforderung mit 4 aktiven Resonanzen. |
| **Verborgener Gegner** | Besiege einen geheimen Boss. |
| **Überspannung** | Erreiche in einer Hand 1.000 Multiplikator. |
| **Signal gefunden** | Erreiche im Endlosmodus System Corruption. |
| **Jenseits der Realität** | Erreiche im Endlosmodus Beyond Reality. |
