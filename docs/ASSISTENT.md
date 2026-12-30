# Poker-Assistent

## Hilfestufen

| Stufe | Was du siehst |
|---|---|
| Aus | Nichts. Der Assistent rechnet auch nicht |
| Dezent (Vorgabe für neue Spieler) | Die Karten der besten Empfehlung leuchten, darüber steht der Name der Kombination |
| Erweitert | Zusätzlich ein Feld mit allen möglichen Kombinationen, Varianten, Erklärung, Grundwerten und Punktevorschau. „Karten auswählen“ markiert die Karten |

Ändern: Einstellungen > Hilfe, auch über die Pause im laufenden Durchlauf. Der Assistent sperrt keine Freischaltungen. Die Rangliste vermerkt die höchste genutzte Stufe.

## Was er berücksichtigt

- Jede Auswahl von ein bis fünf Karten, in der alle Karten zur Kombination gehören. Zusätzliche Karten ohne Beitrag bleiben deine Entscheidung
- Superposition, Holografisch, Obsidian, Verbrannt und alle anderen Modifikationen
- Bossregeln: Verbotene oder nullgewertete Kombinationen werden nie empfohlen und leuchten nicht
- Deine Auswahl: Sobald du Karten antippst, zeigt er nur noch Kombinationen, die genau diese Karten enthalten

Empfohlen wird die höchste **Punktzahl**, nicht die ranghöchste Pokerhand. Ein hoch gestuftes Paar kann einen Flush schlagen.

## Was er nicht tut

- Karten selbst auswählen oder ausspielen
- Verdeckte Karten, den Nachziehstapel oder künftigen Zufall kennen
- Abwürfe planen oder vorausschauen: Er bewertet nur die aktuelle Hand
- Unentdeckte Synergien verraten: Die echte Punktzahl kann dann höher sein als die Vorschau

Hängt ein Effekt vom Zufall ab, steht „mindestens“ vor der Zahl.

## Technik

`game/assistant.gd` nutzt `Poker.evaluate` und `Scoring.preview`, also dieselben Funktionen wie das Ausspielen. Eine zweite Pokererkennung gibt es nicht. Ein Fingerabdruck des Spielzustands löst nur bei echten Änderungen eine neue Berechnung aus. Sie läuft in Portionen von rund 3 ms je Bild.

| Handkarten | Rechenzeit gesamt | Portionen |
|---|---|---|
| 8 | 3,7 ms | 2 |
| 10 | 9,9 ms | 4 |
| 12 | 21,2 ms | 8 |

Gemessen auf dem Entwicklungsrechner mit einfacher Hand, nicht auf einem Handy. Je Kombination werden höchstens 24 Varianten durchgerechnet.

## Geprüft

- Alle 13 Kombinationen, dazu 40 Zufallshände gegen eine vollständige Suche
- Bis zu 120 zufällige Durchläufe mit Bossen, Flüchen und Modifikationen: Zustand vor und nach dem Assistenten bytegleich, Ergebnis wiederholbar, sichere Vorschau gleich dem echten Ergebnis
- Alle 29 Bosse: Empfehlung ist spielbar und zählt
- Verdeckte Karten tauchen in keinem Vorschlag auf
