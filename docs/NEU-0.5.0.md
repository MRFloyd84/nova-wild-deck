# Neue Inhalte in 0.5.0

Aus den Spieldaten erzeugt mit `tools/gen_docs.gd`. Enthält alle Geheimnisse des Updates.

## Fusionen (14)

Nur in der Werkstatt, eine je Besuch, erst nach Tippen auf „Fusionieren“. Beide Zutaten werden verbraucht. Entwickelte Formen zählen als Zutat.

| Zutaten | Ergebnis | Lumen | Wirkung | Nachteil |
|---|---|---|---|---|
| Cassette Loop + Synthesizer | **Analog Echo** | 9 | Wiederholst du die vorige Kombination, werden die ersten 2 gewerteten Karten erneut ausgelöst. Bei jeder anderen wächst er um +3 Mult (höchstens +45). | Verliert die Klasse Ordnung und die Verstärkung durch Analog Signal. |
| Turbo Button + Overclock | **Redline** | 8 | ×3 Mult in den ersten 2 Händen der Runde. Danach überlastet: nur noch ×0,7. | Ab der dritten Hand bremst er dich aus. |
| Floppy Disk + VHS Archive | **Memory Core** | 7 | Speichert 60 % der Punkte einer Hand für die nächste Hand der Runde. Wächst um +3,5 Mult bei jeder Kombination, die in dieser Runde neu ist, ab der zweiten Hand. | Verliert die Verstärkung durch Analog Signal. |
| Schwarzes Loch + Entropie | **Event Horizon** | 14 | ×1,6 Mult, plus 0,12 je zerstörter Karte (höchstens 20). Eine einzelne Karte als erste Hand wird zerstört. Resonanzen direkt daneben wirken doppelt. | Der gewachsene Faktor des Schwarzen Lochs geht verloren. Er zählt nur noch zerstörte Karten. |
| Binärstern + Dreikörperproblem | **Trinary System** | 6 | +11 Mult bei einem Paar, weitere +17 bei einem Drilling, ×1,4 bei einem Full House in der Hand. | Zwei Gravitationsnachbarn werden zu einem: eine Resonanz weniger. |
| Quantenkern + Primzahlsieb | **Prime Engine** | 7 | Gewertete 2, 3, 5 und 7 geben +25 Punkte und +7 Mult. | Die 7 allein gibt weniger Punkte, die Klasse Energie entfällt. |
| Protokollchef + Königswache | **Throne Room** | 10 | Gewertete Bildkarten geben +5 Mult. Jeder König und jede Dame auf der Hand gibt ×1,3. | Ausgespielte Könige und Damen fehlen auf der Hand. |
| Letzte Reserve + Kaltstart | **Alpha Omega** | 9 | ×2,1 Mult in der ersten und ×2,7 in der letzten Hand der Runde. Dazwischen nichts. | In mittleren Händen wirkungslos. |
| Schredder + Bergungsteam | **Scrap Reactor** | 6 | Ein erster Abwurf aus genau einer Karte zerstört sie und bringt +2 Lumen. Je zerstörter Karte +12 Punkte und +2 Mult (höchstens 20 Karten). | Kein Lumen mehr für anderweitig zerstörte Karten, die Wirkung endet bei 20. |
| Sparflamme + Disziplin | **Iron Will** | 7 | +24 Punkte je verbleibendem Abwurf. Wächst um +1,8 Mult pro Hand, solange in der Runde nichts abgeworfen wurde. | Belohnt nur, wer nicht abwirft. Die Klasse Energie entfällt. |
| Sonnenwind + Kettenreaktion | **Solar Cascade** | 14 | Gewertete Bildkarten werden erneut ausgelöst. Jede gewertete Karte gibt +1,5 Mult für jede zuvor gewertete dieser Hand. | Zwei Energie-Nachbarn werden zu einem. |
| Kleine Monde + Unterdeck | **Moon Base** | 9 | Gewertete 2, 3, 4 und 5 werden erneut ausgelöst und geben +14 Punkte und +2 Mult. | Hohe Karten profitieren gar nicht. |
| Insert Coin + Arcade Master | **Jackpot** | 9 | Jede Hand schluckt 1 Lumen für +18 Mult. Gewinnst du mit 2 übrigen Händen, zahlt er 3 Lumen und wächst um 0,12. | Ohne Lumen fällt der Mult weg. |
| Mutagen + Kristallzucht | **Crystal Genome** | 11 | Zu Rundenbeginn erhält eine Deckkarte ein zufälliges Material. Gewertete Karten mit Material geben ×1,28 Mult. | Verliert die Klassen Chaos und Ordnung. |

Die Werkstattpreise steigen wie alle Preise mit den Sektoren.

## Entwicklungen (16)

Verwandelt wird beim Gewinn einer Herausforderung, jede Anomalie höchstens einmal.

| Anomalie | Bedingung | Wird zu | Wirkung |
|---|---|---|---|
| Grundrauschen | Besiege 4 Bosse, während du sie besitzt. | **White Noise** | +7 Mult pro Hand. |
| Regolith | Gewinne 10 Herausforderungen. | **Monolith** | +62 Punkte pro Hand. |
| Binärstern | Spiele 28 Hände mit einem Paar. | **Twin Pulsar** | +11 Mult, wenn die Hand ein Paar enthält. |
| Perlschnur | Spiele 10 Straßen. | **Neural Chain** | +17 Mult und +75 Punkte, wenn die Hand eine Straße enthält. |
| Monochrom | Spiele 10 Flushes. | **Full Spectrum** | +12,5 Mult und +82 Punkte, wenn die Hand einen Flush enthält. |
| Rotverschiebung | Werte 50 Herzen. | **Blood Moon** | Jedes gewertete Herz gibt +3,5 Mult. |
| Nachtseite | Werte 50 Pik. | **Total Eclipse** | Jedes gewertete Pik gibt +13 Punkte und +2 Mult. |
| Moosmond | Werte 50 Kreuz. | **Overgrowth** | Jedes gewertete Kreuz gibt +28 Punkte und +0,6 Mult. |
| Bernsteinlicht | Gewinne eine Herausforderung mit mindestens 35 Lumen. | **Golden Hour** | Jedes gewertete Karo gibt +1 Mult und mit Chance 1:2 +1 Lumen. |
| Entropie | Zerstöre 12 Karten, während du sie besitzt. | **Heat Death** | +4,5 Mult für jede zerstörte Karte (höchstens 25), mindestens +3. |
| Symbiose | Gewinne 8 Herausforderungen mit mindestens 3 aktiven Resonanzen. | **Hive Mind** | +6,5 Mult für jede aktive Resonanz, dazu +3. |
| Protokollchef | Erreiche 150 Mult in einer Hand. | **Grand Protocol** | Gewertete Bildkarten geben +4,5 Mult. |
| Letzte Reserve | Gewinne 4 Herausforderungen erst mit der letzten Hand. | **Final Hour** | ×2,7 Mult in der letzten Hand der Runde. |
| Außenseiter | Spiele 4-mal einen Vierling oder etwas Höheres. | **Exile** | ×1,8 Mult, wenn die Kombination in diesem Durchlauf höchstens 3-mal gespielt wurde. |
| Turbo Button | Gewinne 10 Herausforderungen mit mindestens 2 übrigen Händen. | **Nitro** | Die ersten 6 gewerteten Karten jeder Runde geben ×1,25 Mult. |
| 8-Bit Processor | Werte 65 Karten von 2 bis 6. | **16-Bit Processor** | Gewertete Karten von 2 bis 7 geben ihren Kartenwert als Mult. |

## Verfluchte Anomalien (13)

Ab Sektor 2 gelegentlich im Shop, außerdem durch Ereignisse. Der Nachteil steht immer auf der Karte, alle sind verkäuflich.

| Name | Wirkung und Nachteil |
|---|---|
| **Blood Circuit** | ×1,75 Mult. Nachteil: Werden 5 Karten gewertet, wird die letzte davon zerstört. |
| **Dead Channel** | Gewertete 2 bis 7 geben +10 Punkte und +4 Mult. Nachteil: Bildkarten und Asse werden nicht gewertet. |
| **System Debt** | Sofort +14 Lumen. +5 Mult. Nachteil: Nach jeder der nächsten 6 Herausforderungen zahlst du 4 Lumen, auch wenn du sie verkaufst. Fehlt Geld, wird eine Anomalie gepfändet. |
| **Broken Clock** | Die ersten 2 gewerteten Karten jeder Hand werden erneut ausgelöst. Nachteil: Jeder Abwurf ab dem zweiten einer Runde kostet dich 1 Hand. Die letzte Hand bleibt dir immer. |
| **Black Cassette** | Die erste gewertete Karte wird 2-mal erneut ausgelöst. Nachteil: In jeder zweiten Hand der Runde fällt die Anomalie rechts daneben aus. |
| **Parasite** | ×1,2 Mult. Wächst nach jeder Herausforderung um 0,11. Nachteil: Kostet nach jeder Herausforderung 1 Lumen Unterhalt, nach je zwei weiteren 1 mehr, höchstens 5. |
| **Glass Crown** | ×2,1 Mult. Nachteil: Gewinnst du eine Herausforderung erst mit der letzten Hand, zerbricht sie. |
| **Vampire Tape** | Wächst um +3 Mult für jede gewertete Karte mit Modifikation. Nachteil: Saugt sie dabei aus: Material, Eigenschaft und Siegel gehen verloren. |
| **Tax Haven** | Der Sparbonus darf 3 Lumen höher ausfallen. Nachteil: 1 Abwurf weniger pro Runde. |
| **Tunnel Vision** | ×1,85 Mult, wenn du deine meistgespielte Kombination ausspielst. Nachteil: Bei jeder anderen nur ×0,6. |
| **Overflow** | +2 Handkarten, ×1,2 Mult. Nachteil: 1 Hand weniger pro Runde. |
| **Null Pointer** | ×1,8 Mult. Nachteil: Das Ziel jedes Bosses steigt um 30 %. |
| **Red Alert** | ×1 Mult, plus 0,4 für jede schon gespielte Hand der Runde. Nachteil: Alle Preise steigen um 15 %, solange du sie besitzt. |

## Geheime Synergien (17)

Wirken, sobald beide Anomalien aktiv sind. Die Reihenfolge ist egal.

| Name | Anomalien | Wirkung |
|---|---|---|
| **Tape Deck** | Cassette Loop + VHS Archive | Wiederholte Kombinationen geben +10 Mult. |
| **Boot Disk** | Floppy Disk + 8-Bit Processor | +35 Punkte pro Hand. |
| **Extra Life** | Insert Coin + High Score | Die erste Hand jeder Runde bringt +1 Lumen. |
| **Night Drive** | Midnight Driver + Turbo Button | +6 Mult pro Hand. |
| **Rhythm Section** | Synthesizer + Disziplin | +9 Mult, wenn genau 5 Karten gewertet werden. |
| **Big Crunch** | Schwarzes Loch + Singularität | ×1,18 Mult. |
| **Terraforming** | Regolith + Moosmond | Jedes gewertete Kreuz gibt +1,5 Mult. |
| **Sunset Strip** | Rotverschiebung + Bernsteinlicht | +9 Mult, wenn die Hand einen Flush enthält. |
| **Séance** | Stiller Beobachter + Ghost in the Machine | Jede ungespielte Handkarte gibt +10 Punkte. |
| **Paper Trail** | Wertstoffhof + Schredder | +2 Mult je verbleibendem Abwurf. |
| **Preflight Check** | Kaltstart + Sparflamme | +9 Mult in der ersten Hand. |
| **Solitude** | Einsamer Planet + Vakuumkammer | Wird genau eine Karte gewertet: ×1,4 Mult. |
| **Lucky Seven** | Quantenkern + Offene Kiste | Jede gewertete 7 wird erneut ausgelöst. |
| **Court Intrigue** | Königswache + Protokollchef | Gewertete Bildkarten geben +10 Punkte. |
| **Gene Splice** | Mutagen + Doppelhelix | Gewertete Karten mit Modifikation geben +2 Mult. |
| **Signal Chain** | Perlschnur + Analog Signal | ×1,22 Mult, wenn die Hand eine Straße enthält. |
| **Blackout Party** | Blood Circuit + Nachtseite | Jedes gewertete Pik gibt +1,5 Mult. |

## Geheime Bosse (5)

Erscheinen als Wahlmöglichkeit vor einem Bosskampf. Belohnung +8 Lumen.

| Boss | Auslöser | Regel (Boss-Stufe Arcade) |
|---|---|---|
| **The Architect** | Baue ein dichtes Netz aus vier Resonanzen. | Zwischen deinen Anomalien wirkt keine Resonanz. Das Ziel ist um 5 % erhöht. |
| **Ghost Protocol** | Lass in einem Durchlauf vier Anomalien ziehen. | Die Regel wechselt mit jeder Hand, die nächste siehst du immer vorher. Jetzt: Basispunkte und Basismult der Kombination zählen nur 50 %. Danach: Bildkarten werden nicht gewertet. |
| **The Collector** | Er kommt, wenn vierzehn deiner Karten verändert sind. | Das Ziel steigt um 1,5 % für jede modifizierte Karte und jede Karte über deiner Startgröße, höchstens um 50 %. |
| **Zero Signal** | Acht zerstörte Karten hinterlassen eine Stille. | Kartenwerte sind stumm: Gewertete Karten geben keine Punkte, dafür je +2 Mult. |
| **The Machine** | Bezwinge einen anderen Verborgenen und erreiche im selben Durchlauf Sektor 8. | Das Ziel ist um 30 % erhöht. Jede Wiederholung derselben Kombination senkt den Mult: ×0,7, dann nochmals ×0,7. Pro Hand fällt eine Anomalie aus. Welche, siehst du vorher. Das Ziel steigt nach jeder Hand um 5 %. |

## Wege

In rund einem Drittel der Sektoren steht bei einer der ersten beiden Herausforderungen eine Wegewahl. Standard ist vorausgewählt.

| Weg | Bedeutung |
|---|---|
| **Standard** | Bekannte Regeln, reguläre Belohnung. |
| **Risiko** | Ziel +80 %, 1 Abwurf weniger. Belohnung +4 und 1 Verbrauchskarte. |
| **Ökonomie** | Ziel +30 %, Belohnung -3. Nächster Shop 15 % billiger mit 1 Anomalie mehr. |
| **Unbekannt** | Ziel +30 %. Danach ein Ereignis, Risiko: wird angezeigt. |

## Ereignisse (22)

Chance 7 % nach jeder Herausforderung, dazu über den unbekannten Weg. Die letzte Option ist immer folgenlos.

| Ereignis | ab Sektor | Optionen |
|---|---|---|
| **The Unknown Signal** | 2 | Gebühr zahlen: Du zahlst 70 % deiner Lumen und erhältst eine seltene oder epische Anomalie.<br>Nur mitschneiden: +2 Lumen.<br>Weitergehen: Nichts passiert. |
| **Abandoned Arcade** | 1 | Münze einwerfen: Kostet 3 Lumen. Mit Chance 1:2 kommen 7 heraus.<br>Kasse aufhebeln: +4 Lumen, aber das nächste Ziel steigt um 25 %.<br>Weitergehen: Nichts passiert. |
| **Corrupted Terminal** | 1 | Upgrade starten: 2 zufällige Karten erhalten ein Material. Nächste Runde 2 Abwürfe weniger.<br>Siegel erzwingen: 1 Karte erhält ein Siegel, 1 andere wird verbrannt und gibt keine Punkte mehr.<br>Weitergehen: Nichts passiert. |
| **The Trader** | 2 | Anomalie tauschen: Kostet 6 Lumen. Deine schwächste Anomalie wird zu einer zufälligen, die eine Stufe seltener ist (höchstens Episch).<br>Karten verkaufen: Deine 3 niedrigsten Karten verschwinden. +1 Lumen.<br>Weitergehen: Nichts passiert. |
| **System Restore** | 1 | Karten wiederherstellen: Bis zu 4 zerstörte Karten kehren zurück.<br>Speicher verkaufen: +2 Lumen.<br>Routine laden: Kostet 9 Lumen. Deine meistgespielte Kombination steigt um 1 Stufe.<br>Weitergehen: Nichts passiert. |
| **Black Market** | 3 | Heiße Ware: Eine epische Anomalie für 20 Lumen.<br>Verfluchte Ware: Eine zufällige verfluchte Anomalie, geschenkt. Du siehst sie, bevor du kämpfst.<br>Selbst verkaufen: Eine zufällige deiner Anomalien gegen 9 Lumen.<br>Weitergehen: Nichts passiert. |
| **Lost Frequency** | 1 | Aufnehmen: Schaltet dauerhaft eine verborgene Aufnahme für die Jukebox frei. Hast du sie schon: +3 Lumen.<br>Rauschen sammeln: Schaltet dauerhaft die Kartenrückseite Frequenz frei. Hast du sie schon: +3 Lumen.<br>Weitergehen: Nichts passiert. |
| **Power Surge** | 2 | Durchleiten: Alle Anomalien machen ein Drittel ihres Entwicklungswegs. 3 Karten werden verbrannt.<br>Akku laden: Kostet 5 Lumen. Nächste Runde +1 Hand.<br>Weitergehen: Nichts passiert. |
| **Data Vault** | 1 | Schnell knacken: Mit Chance 1:2 2 Verbrauchskarten. Sonst Alarm: das nächste Ziel steigt um 20 %.<br>In Ruhe öffnen: 1 Transmutationskarte.<br>Weitergehen: Nichts passiert. |
| **Player Two** | 1 | Um Lumen spielen: Einsatz 5 Lumen. Mit Chance 1:2 erhältst du 10.<br>Zuschauen: Eine zufällige Kombination steigt um 1 Stufe.<br>Weitergehen: Nichts passiert. |
| **Night Bus** | 1 | Abkürzung fahren: Kostet 5 Lumen. Das nächste Ziel sinkt um 10 %.<br>Ausruhen: Nächste Runde +1 Abwurf.<br>Weitergehen: Nichts passiert. |
| **Repair Drone** | 1 | Reparieren lassen: Entfernt alle Verbrennungen und setzt die Risse aller Kristallkarten zurück.<br>Panzern lassen: 1 zufällige Karte wird zu Titan.<br>Ausschlachten: +2 Lumen.<br>Weitergehen: Nichts passiert. |
| **Hall of Mirrors** | 1 | Spiegelbild mitnehmen: Deine wertvollste Karte kommt als Kopie ins Deck, 1 andere wird verbrannt.<br>Spiegel zerschlagen: Deine 2 niedrigsten Karten werden zerstört, 1 andere wird verbrannt.<br>Weitergehen: Nichts passiert. |
| **Mutagen Leak** | 1 | Hineingehen: 3 zufällige Karten erhalten eine Eigenschaft, 2 werden verbrannt.<br>Probe nehmen: 1 zufällige Karte erhält eine Eigenschaft.<br>Weitergehen: Nichts passiert. |
| **The Old Safe** | 1 | Alles nehmen: +8 Lumen. Du verlierst dauerhaft 1 Platz für Verbrauchskarten.<br>Kleingeld nehmen: +2 Lumen.<br>Weitergehen: Nichts passiert. |
| **Neon Duel** | 1 | Annehmen: +8 Lumen sofort, aber das nächste Ziel steigt um 50 %.<br>Kurzes Rennen: +4 Lumen, das nächste Ziel steigt um 25 %.<br>Weitergehen: Nichts passiert. |
| **Broken Elevator** | 1 | Springen: 4 zufällige Karten gehen verloren. Deine meistgespielte Kombination steigt um 1 Stufe.<br>Treppe nehmen: +2 Lumen.<br>Weitergehen: Nichts passiert. |
| **The Synth Monk** | 1 | Vergessenes üben: Deine am seltensten gespielte normale Kombination steigt um 2 Stufen.<br>Bekanntes vertiefen: Kostet 9 Lumen. Deine meistgespielte Kombination steigt um 1 Stufe.<br>Weitergehen: Nichts passiert. |
| **Dead Satellite** | 2 | Neu ausrichten: Dauerhaft +1 Handkarte, aber 1 Abwurf weniger.<br>Kabel verkaufen: +2 Lumen.<br>Weitergehen: Nichts passiert. |
| **Containment Breach** | 2 | Glas öffnen: 2 zufällige Karten werden zu Antimaterie: ×3 Mult, danach vernichten sie sich.<br>Projektor bergen: Kostet 9 Lumen. 2 zufällige Karten werden holografisch.<br>Weitergehen: Nichts passiert. |
| **Last Train** | 1 | Abverkauf nutzen: Im nächsten Shop ist alles 10 % billiger.<br>Kiste schleppen: 1 Evolutionskarte.<br>Weitergehen: Nichts passiert. |
| **The Watcher** | 4 | Anomalie opfern: Eine zufällige Anomalie verschwindet. Dauerhaft ×1,15 Mult.<br>Lumen opfern: Du gibst 15 Lumen. Dauerhaft ×1,05 Mult.<br>Weitergehen: Nichts passiert. |

## Werkstatt

Chance 40 % nach einem Boss, sonst 12 %. Drei Arbeiten und eine Fusion je Besuch.

| Arbeit | Grundpreis |
|---|---|
| Anomalie verbessern | 9 |
| Modifikation umbauen | 5 |
| Karte bereinigen | 4 |
| Seltene Modifikation einbauen | 8 bis 12 |
