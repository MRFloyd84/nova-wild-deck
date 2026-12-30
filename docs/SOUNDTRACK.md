# DARK SIGNAL

## Trackliste

| Nr. | Titel | Einsatz | Tempo | Grundton | Laufzeit | Ebenen |
|---|---|---|---|---|---|---|
| 01 | Dead Frequency | Hauptmenü | 88 BPM | c-Moll | 3:38 | Mischung |
| 02 | Neon Abyss | Runden, Sektor 1–3 | 108 BPM | fis-Moll | 3:33 | 8 |
| 03 | Black Circuit | Runden ab Sektor 4 | 120 BPM | e-Moll, phrygisch gefärbt | 3:44 | 8 |
| 04 | Underground Terminal | Shop | 82 BPM | a-Moll | 3:31 | Mischung |
| 05 | Machine Dominion | Bosse | 132 BPM | f-Moll, phrygisch gefärbt | 3:38 | 8 |
| 06 | Final Protocol | Letzter Boss | 138 BPM | cis-Moll | 3:57 | 8 |
| 07 | Beyond the Machine | Sieg | 100 BPM | d-Moll, Schluss in D-Dur | 3:12 | Mischung |
| 08 | Terminal Silence | Niederlage | 60 BPM | b-Moll | 3:12 | Mischung, klingt aus |
| 09 | Infinite Darkness | Endlosmodus | 102 BPM | g-Moll | 4:42 | 8 |
| 10 | Memories of a Dead Future | Alternatives Hauptmenü | 76 BPM | es-Moll | 3:22 | Mischung |

### Ergänzung in 0.5.0

| Titel | Einsatz | Tempo | Grundton | Laufzeit | Lautheit | Ebenen |
|---|---|---|---|---|---|---|
| The Workshop | Werkstatt | 96 BPM | e-Moll | 3:00 | -16,0 LUFS | Mischung |
| Unknown Transmission | Ereignisse | 64 BPM | a-Moll | 3:00 | -17,5 LUFS | Mischung |
| The Black Market | Schwarzmarkt, Händler | 74 BPM | d-Moll | 3:02 | -16,0 LUFS | Mischung |
| Ghost Protocol | Geheime Bosse | 126 BPM | gis-Moll | 2:48 | -14,3 LUFS | 8 |
| Beyond the System | Sieg über einen geheimen Boss, Sieg nach The Machine, Jukebox | 84 BPM | f-Moll | 3:03 | -15,5 LUFS | Mischung |

### Ergänzung in 0.6.0

| Titel | Einsatz | Tempo | Grundton | Laufzeit | Lautheit | Ebenen |
|---|---|---|---|---|---|---|
| Infinite Signal | Endlosmodus, Phase I und V | 96 BPM | h-Moll | 3:40 | -15,0 LUFS | 8 |
| System Corruption | Endlosmodus, Phase II | 126 BPM | d-Moll, phrygisch gefärbt | 3:03 | -14,3 LUFS | 8 |
| The Abyss | Endlosmodus, Phase IV | 58 BPM | c-Moll | 4:25 | -16,5 LUFS | Mischung |

Phase III spielt weiter Infinite Darkness. Die 25 bisherigen Stücke sind unverändert.

Die Stücke aus 0.5.0 spielen in DARK SIGNAL, HYBRID und RANDOM. RETROWAVE nutzt an diesen Stellen passende Stücke aus 0.4.0. In der Jukebox wird „Beyond the System“ über ein Ereignis freigeschaltet. Die 20 bisherigen Stücke sind unverändert.

## Profile

| Profil | Verhalten |
|---|---|
| RETROWAVE | Soundtrack, Effekte und Umgebung aus 0.4.0 |
| DARK SIGNAL | Nur neue Stücke, dunkle Effekte, Maschinenraum. Standard |
| HYBRID | Menü, Sektoren ab 4, letzter Boss und Niederlage dunkel, Sieg Retrowave. Sektor 1–3, Shop, Bosse und Endlosmodus wechseln von Sektor zu Sektor die Seite |
| RANDOM | Zufällig aus beiden Soundtracks, passend zur Situation und stabil innerhalb eines Sektors |

Die Effekte richten sich immer nach dem laufenden Stück.

## Aufbau

Jedes Stück besteht aus 6 bis 17 Abschnitten zu acht Takten: Einleitung, Hauptmotiv, Variation, reduzierte Passage, Aufbau, Höhepunkt, Rückführung. Motive kehren verändert wieder: auf Haupttöne reduziert, versetzt als Echo, in anderer Lage oder mit anderem Instrument. In Infinite Darkness laufen Sequenzen mit 5, 7, 9 und 11 Schritten gegen den Viertakt, dadurch verschieben sie sich ständig gegeneinander.

## Klangerzeugung

Vorab gerendert mit einem eigenen Synthesizer in C. Auf dem Handy werden nur fertige Ogg-Dateien abgespielt.

- **Oszillatoren:** bandbegrenzte Sägezahn- und Pulswellen, Dreieck, Sinus, Frequenzmodulation; bis zu neun verstimmte Stimmen je Ton mit analoger Drift
- **Je Ton:** Lautstärke- und Filterhüllkurve, resonanter Tiefpass mit 24 dB, Vibrato, Gleiten, Sättigung
- **Bass:** Verzerrung mit vierfacher Überabtastung nur oberhalb von 110 Hz, der Subbass bleibt sauber
- **Chor:** Sägezahnstimmen durch vier Vokalformanten
- **Schlagzeug:** synthetische Bassdrum, Gated-Reverb-Snare, Toms, Metallbecken
- **Industrie:** Metallschläge aus unharmonischen Eigentönen (Modalsynthese), Dampf, Servomotoren, Relais, digitale Störungen
- **Effekte:** Chorus, Pingpong-Echo, Hall mit acht Leitungen, Bandsättigung mit Gleichlaufschwankung, Pumpen im Takt der Bassdrum
- **Nahtlose Schleifen:** Ausklänge, Echo und Hall laufen vom Ende in den Anfang

## Messwerte

| Stück | Lautheit | Lautheitsspanne |
|---|---|---|
| Dead Frequency | -15,5 LUFS | 9,1 LU |
| Neon Abyss | -14,5 LUFS | 4,7 LU |
| Black Circuit | -14,5 LUFS | 7,9 LU |
| Underground Terminal | -16,0 LUFS | 8,4 LU |
| Machine Dominion | -14,0 LUFS | 4,3 LU |
| Final Protocol | -14,0 LUFS | 6,7 LU |
| Beyond the Machine | -14,5 LUFS | 6,9 LU |
| Terminal Silence | -17,0 LUFS | 9,5 LU |
| Infinite Darkness | -15,0 LUFS | 8,5 LU |
| Memories of a Dead Future | -16,0 LUFS | 8,5 LU |

Spitzenpegel höchstens 0,86 von 1,0, keine übersteuerten Abtastwerte. Die Ruhestücke sind absichtlich leiser.

## Durchgeführte Tests (30.12.2026)

`tests/audio_check.gd` spielt das echte Mischpult der Engine ab und misst dessen Ausgang. 73 Prüfungen, alle bestanden:

- Alle 20 Stücke starten, klingen und bleiben unter dem Grenzpegel
- Alle 18 Schleifen laufen ohne Lücke weiter
- Wechsel zum Boss auf dem halben Takt, gemessene Abweichung 13 ms
- Schnelle Stückwechsel enden beim richtigen Stück, das alte wird freigegeben
- Ebenen bei letzter Hand und hoher Punktzahl
- Bossmusik mit dichter Effektfolge bei voller Lautstärke: Begrenzer hält -0,8 dB, Effekte heben den Gesamtpegel um 2,6 dB
- Minimieren, Stückwechsel im Hintergrund, Rückkehr
- Alle vier Profile

Dazu 10.007 Regel- und Datenprüfungen, ein automatischer Durchlauf der Oberfläche und das Laden eines mit 0.4.0 erzeugten Spielstands.

Erneut geprüft für 0.5.0: 88 Prüfungen mit allen 25 Stücken, alle bestanden.

## Bekannte Einschränkungen

- Die Musik wurde gemessen, aber nicht von einem Menschen abgehört
- Nicht auf einem echten Android-Gerät getestet: Klang über Handylautsprecher, Prozessorlast von acht Ebenen, Ladezeiten
- Der Subbass ist über Handylautsprecher kaum hörbar; der Bass bringt dafür eigene Obertöne mit
- Rein synthetischer Klang ohne echte Instrumente oder Gesang
- In HYBRID und RANDOM sind die Tonarten der beiden Soundtracks nicht aufeinander abgestimmt
