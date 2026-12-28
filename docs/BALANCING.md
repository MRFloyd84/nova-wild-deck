# Balancing

Gemessen am 28.12.2026 mit `sim/simulate.gd`. Fünf automatische Spieler, 60 Durchläufe je Deck und Strategie, feste Seeds.

**Einordnung.** Die Bots planen nicht voraus: Sie werfen einfach ab, nutzen Karten nach groben Regeln und stellen ihr Deck nicht gezielt um. Ein geübter Mensch sollte deutlich öfter gewinnen. Die Zahlen taugen für Vergleiche, nicht als Vorhersage deiner Gewinnquote.

## Ergebnis

- Zufälliges Spiel gewinnt nie, planvolles Spiel je nach Deck in 3 bis 35 % der Fälle.
- Seltenheit und Stärke passen zusammen: Kosmische und legendäre Anomalien führen die Liste an.
- Hohe Lumenreserven (Strategie economy) sind auf fast jedem Deck am stärksten.

## Änderung: Der Kern

57 % Niederlagen gegen höchstens 19 % bei allen anderen Bossen. Zielaufschlag von 25 auf 10 %, Anstieg je Hand von 12 auf 10 %. Danach mit dem Standarddeck: 51 %. Als letzter Boss darf er der härteste bleiben.

| Strategie | Deck | Siege | Ø Sektor | Tod in Sektor 1–8 | Ø beste Hand (10^x) | Ø Lumen |
|---|---|---|---|---|---|---|
| random | standard | 0 % | 1.0 | 60 0 0 0 0 0 0 0 | 1.6 | 0 |
| score | standard | 11 % | 5.8 | 0 3 4 9 10 9 9 9 | 4.4 | 165 |
| economy | standard | 28 % | 5.8 | 0 2 13 5 7 4 3 9 | 4.5 | 216 |
| mult | standard | 18 % | 6.4 | 1 2 2 9 4 6 8 17 | 4.5 | 181 |
| resonance | standard | 13 % | 6.0 | 1 0 2 11 14 6 6 12 | 4.6 | 177 |

## Beobachten

- **Disziplin**, **Sternenkarte**, **Schwarzes Loch**: stark für ihre Seltenheit
- **Bergungsteam**, **Schredder**, **Sternenstaub**, **Mutagen**, **Klonlabor**: schwach bei den Bots, weil diese keine Zerstörungs- oder Deckbaustrategie spielen. Erst mit einer passenden Bot-Strategie bewerten.
- **Wirtschaftsstrategie**: Sparbonus im Auge behalten

## Vollständige Messung vor der Änderung

| Strategie | Deck | Siege | Ø Sektor | Tod in Sektor 1–8 | Ø beste Hand (10^x) | Ø Lumen |
|---|---|---|---|---|---|---|
| random | standard | 0 % | 1.0 | 60 0 0 0 0 0 0 0 | 1.6 | 0 |
| score | standard | 10 % | 5.8 | 0 3 4 9 10 9 9 10 | 4.4 | 165 |
| economy | standard | 23 % | 5.8 | 0 2 13 5 7 4 3 12 | 4.5 | 215 |
| mult | standard | 13 % | 6.4 | 1 2 2 9 4 6 8 20 | 4.6 | 181 |
| resonance | standard | 13 % | 6.0 | 1 0 2 11 14 6 6 12 | 4.6 | 177 |
| random | economy | 0 % | 1.1 | 59 0 0 0 1 0 0 0 | 1.5 | 1 |
| score | economy | 3 % | 5.4 | 2 2 5 10 12 12 7 8 | 4.4 | 140 |
| economy | economy | 20 % | 5.8 | 1 2 4 9 12 8 3 9 | 4.6 | 220 |
| mult | economy | 11 % | 5.9 | 4 2 4 5 11 5 5 17 | 4.4 | 158 |
| resonance | economy | 13 % | 5.8 | 3 3 2 5 13 9 8 9 | 4.6 | 161 |
| random | crystal | 0 % | 1.0 | 60 0 0 0 0 0 0 0 | 1.6 | 0 |
| score | crystal | 20 % | 6.3 | 1 0 4 9 6 4 12 12 | 4.7 | 186 |
| economy | crystal | 23 % | 6.1 | 0 0 6 11 7 8 3 11 | 4.8 | 231 |
| mult | crystal | 16 % | 6.4 | 1 0 1 10 4 14 5 15 | 4.6 | 187 |
| resonance | crystal | 18 % | 6.2 | 0 3 5 3 11 7 3 17 | 4.8 | 196 |
| random | minimal | 0 % | 1.0 | 60 0 0 0 0 0 0 0 | 1.7 | 0 |
| score | minimal | 20 % | 5.7 | 3 4 6 5 7 6 8 9 | 4.5 | 168 |
| economy | minimal | 25 % | 6.0 | 1 3 7 8 4 6 6 10 | 4.6 | 229 |
| mult | minimal | 15 % | 6.0 | 1 2 4 11 7 5 5 16 | 4.5 | 170 |
| resonance | minimal | 10 % | 6.1 | 0 2 2 8 11 11 5 15 | 4.6 | 181 |
| random | gravity | 0 % | 1.0 | 60 0 0 0 0 0 0 0 | 1.5 | 0 |
| score | gravity | 15 % | 6.6 | 0 1 1 4 8 14 4 19 | 4.7 | 197 |
| economy | gravity | 33 % | 7.0 | 0 0 2 2 8 5 6 17 | 4.9 | 274 |
| mult | gravity | 21 % | 7.1 | 0 0 1 3 2 10 12 19 | 4.7 | 214 |
| resonance | gravity | 33 % | 7.2 | 1 0 0 2 6 3 7 21 | 4.9 | 228 |
| random | chaos | 0 % | 1.1 | 59 0 0 1 0 0 0 0 | 1.9 | 2 |
| score | chaos | 8 % | 6.4 | 0 0 1 8 12 8 5 21 | 4.7 | 197 |
| economy | chaos | 35 % | 6.7 | 0 1 7 2 6 6 1 16 | 4.9 | 285 |
| mult | chaos | 13 % | 6.4 | 0 3 1 6 10 5 7 20 | 4.6 | 193 |
| resonance | chaos | 21 % | 6.7 | 0 1 1 2 10 9 10 14 | 4.9 | 217 |
| random | void | 0 % | 1.1 | 59 0 0 1 0 0 0 0 | 2.0 | 2 |
| score | void | 10 % | 6.0 | 0 1 7 7 8 10 7 14 | 4.6 | 169 |
| economy | void | 21 % | 6.0 | 0 5 7 10 1 5 5 14 | 4.6 | 218 |
| mult | void | 3 % | 6.1 | 0 0 3 8 13 9 10 15 | 4.5 | 168 |
| resonance | void | 8 % | 6.4 | 0 1 3 2 12 10 9 18 | 4.7 | 183 |

**Anomalien** (Besitz am Ende, Ø erreichter Sektor; 10 = Sieg)

- Kosmisches Auge: 20×, 9.4
- Weltenweber: 27×, 9.0
- Supernova: 213×, 8.6
- Singularität: 221×, 8.6
- Urknall: 43×, 8.4
- Sternenkarte: 324×, 8.0
- Archiv: 298×, 7.8
- Disziplin: 323×, 7.7
- Schwarzes Loch: 603×, 7.6
- Aasfresser: 297×, 7.5
- Symbiose: 111×, 7.4
- Königswache: 287×, 7.2
- Kettenreaktion: 250×, 7.1
- Doppelhelix: 316×, 7.1
- Kristallzucht: 304×, 7.1
- Ballast: 66×, 7.0
- Dyson-Sphäre: 253×, 6.9
- Nullpunkt: 515×, 6.8
- Instabiler Kern: 57×, 6.6
- Tetraeder: 323×, 6.5
- Kaltstart: 292×, 6.3
- Außenseiter: 304×, 6.3
- Paritätsprüfer: 291×, 6.3
- Letzte Reserve: 290×, 6.2
- Protokollchef: 149×, 6.0
- Überbevölkerung: 141×, 6.0
- Entropie: 136×, 5.9
- Vakuumkammer: 296×, 5.9
- Doppelgänger: 259×, 5.9
- Primzahlsieb: 137×, 5.9
- Goldener Schnitt: 172×, 5.6
- Stiller Beobachter: 2×, 5.0
- Taschenuniversum: 5×, 5.0
- Mutagen: 13×, 4.7
- Echo: 13×, 4.6
- Dreikörperproblem: 5×, 4.6
- Kleine Monde: 5×, 4.6
- Regolith: 2×, 4.5
- Treibgut: 9×, 4.3
- Offene Kiste: 9×, 4.3
- Klonlabor: 18×, 4.1
- Wahrscheinlichkeitsfeld: 18×, 4.1
- Einsamer Planet: 79×, 4.1
- Sonnenwind: 11×, 4.1
- Monochrom: 81×, 4.0
- Rotverschiebung: 4×, 4.0
- Zeitparadoxon: 12×, 4.0
- Nachtseite: 69×, 4.0
- Quantenkern: 72×, 3.9
- Unterdeck: 82×, 3.9
- Fabrikator: 12×, 3.9
- Perlschnur: 89×, 3.7
- Sternenstaub: 48×, 3.4
- Schredder: 55×, 3.4
- Grundrauschen: 3×, 3.3
- Bergungsteam: 54×, 3.3
- Binärstern: 5×, 3.2
- Bernsteinlicht: 18×, 2.7
- Frachtvertrag: 9×, 2.7
- Wertstoffhof: 1×, 2.0
- Moosmond: 4×, 1.8
- Freilos: 3×, 1.7

**Bosse** (besiegt / daran gescheitert)

- Der Zoll: 694 / 19 (3 % Niederlagen)
- Der Pulsar: 535 / 31 (5 % Niederlagen)
- Der Dämpfer: 425 / 58 (12 % Niederlagen)
- Der Ereignisdruck: 540 / 39 (7 % Niederlagen)
- Der Spiegel: 682 / 51 (7 % Niederlagen)
- Der Wächter: 665 / 36 (5 % Niederlagen)
- Die Blende: 705 / 43 (6 % Niederlagen)
- Der Kern: 289 / 389 (57 % Niederlagen) – auffällig hart
- Das Paradoxon: 501 / 38 (7 % Niederlagen)
- Die Leere: 479 / 110 (19 % Niederlagen)
- Die Stasis: 434 / 78 (15 % Niederlagen)
- Die Stille: 700 / 31 (4 % Niederlagen)
- Der Magnet: 505 / 83 (14 % Niederlagen)
- Der Zensor: 658 / 56 (8 % Niederlagen)
- Der Kollaps: 547 / 19 (3 % Niederlagen)
- Der Zeitwächter: 716 / 18 (2 % Niederlagen)

Dauer: 531 s, 2100 Durchläufe
