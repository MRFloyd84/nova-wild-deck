# Leistungsbericht 0.6.0

Gemessen am 31.12.2026 auf einem Rechner mit zwei Kernen, nicht auf einem Handy. Aussagekräftig ist der Vergleich beider Versionen, nicht die absolute Zahl. Werkzeuge: `tests/perf.gd`, `tests/perf_ui.gd`.

## Rechenzeit gegen 0.5.1

| Aufstellung | Vorschau einer Hand | Assistent, alle Hände | Hand samt Rundenaufbau | Speichern |
|---|---|---|---|---|
| 5 Anomalien, 52 Karten | 0,45 → 0,54 ms | 6,7 → 7,2 ms | 0,80 → 0,97 ms | 1,0 → 1,1 ms |
| 5 Anomalien, 160 Karten | 0,39 → 0,51 ms | 6,6 → 7,2 ms | 0,90 → 1,08 ms | 1,9 → 2,0 ms |
| 10 Anomalien, 52 Karten | 0,77 → 0,94 ms | 9,9 → 10,7 ms | 1,34 → 1,62 ms | 1,0 → 1,1 ms |
| 10 Anomalien, 160 Karten | 0,66 → 0,91 ms | 10,0 → 10,6 ms | 1,49 → 1,73 ms | 2,0 → 2,0 ms |

**Eine einzelne Wertung rechnet 0,1 bis 0,25 ms länger als in 0.5.1.** Gegenüber der Bilddauer von 16,7 ms bei 60 Bildern je Sekunde ist das klein. Der Assistent arbeitet weiter in Portionen von rund 3 ms und blockiert kein Bild.

Der erste Stand von 0.6.0 war bis zu 58 % langsamer. Seitdem stellt die Wertung ihre Effektliste nur noch einmal je Hand auf statt einmal je Karte.

## Lange Sitzungen

| Prüfung | Ergebnis |
|---|---|
| 120 Endlossektoren am Stück mit 8 Legendären und wachsendem Glitchdeck | 4,9 bis 5,2 ms je Hand ohne Anstieg, Speicher konstant 44,8 MB, Spielstand 19,5 bis 21,1 kB |
| 90 Umläufe durch Kodex, Deckauswahl, Spiel, Pause, Deckansicht, Bericht und Details, mit 150 Karten | Konstant 119 Knoten und 105,7 MB |
| App pausieren und fortsetzen, 6-mal in dieser Sitzung | Kein Anstieg, kein Fehler |

## Nicht gemessen

Bildrate, Wärme und Akkuverbrauch auf einem echten Android-Gerät.
