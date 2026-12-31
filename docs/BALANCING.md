# Balancing

## Version 0.6.0

Gemessen am 30. und 31.12.2026 mit der echten Spiellogik und demselben Vergleichsspieler für beide Stände, jeweils auf den zehn alten Startdecks und denselben Seeds.

| Stufe | 0.5.1 (600 Läufe) | **0.6.0 (800 Läufe)** | Differenz | Unsicherheit der Differenz |
|---|---|---|---|---|
| Cassette | 85,3 % | **84,0 %** | -1,3 | ±3,8 |
| Arcade | 48,0 % | **47,9 %** | -0,1 | ±5,3 |
| VHS | 29,0 % | **29,2 %** | +0,2 | ±4,8 |
| Overdrive | 27,8 % | **26,4 %** | -1,4 | ±4,7 |
| Neon Nightmare | 10,3 % | **12,2 %** | +1,9 | ±3,3 |
| Blackout | 5,8 % | **6,1 %** | +0,3 | ±2,5 |
| Singularity | 5,5 % | **6,0 %** | +0,5 | ±2,5 |
| System Failure | 2,7 % | **2,4 %** | -0,3 | ±1,7 |

**Kein Unterschied ist größer als die Messunsicherheit.** Werte bestehender Karten, Ziele, Preise und Bosse des normalen Spiels wurden nicht geändert. Insgesamt liefen für dieses Update über 28.000 Durchläufe, ein Teil davon Vorstufen, deren Werte danach noch geändert wurden.

### Neue Startdecks

Siegquote Arcade / Neon Nightmare. Zum Vergleich: Die alten Decks liegen auf Arcade zwischen 29 und 64 %, auf Neon Nightmare zwischen 2 und 21 %.

| Deck | Erster Entwurf | Endstand | Was geändert wurde |
|---|---|---|---|
| Fluchdeck | 84,7 % / – | **42,3 % / 18,4 %** | Kein halber Preis mehr, ein Platz weniger, Start mit Vampire Tape statt Blood Circuit. Dessen fester Faktor machte vor allem hohe Stufen zu leicht (42,5 % auf Neon Nightmare) |
| Glitchdeck | 48,4 % / – | **47,5 % / 12,8 %** | Nichts |
| Nullsektor-Deck | 70,9 % / – | **49,0 % / 29,1 %** | Zusätzlich ein Anomalie-Platz weniger |

Das Nullsektor-Deck ist auf Neon Nightmare trotz der Kürzung das stärkste Deck.

### Endlosmodus

| | Cassette | Arcade | Neon Nightmare |
|---|---|---|---|
| Läufe, davon im Endlosmodus | 480, 402 | 640, 318 | 480, 80 |
| Mittlerer erreichter Sektor (Median) | 17 | 14 | 13 |
| 10 % kommen mindestens bis | 23 | 20 | 18 |
| Weitester Lauf | 34 | 34 | 25 |

Alle fünf Phasen werden erreicht, die letzte ab Sektor 31 aber nur sehr selten. Jeder Lauf endete durch zu wenig Punkte, keiner durch einen Fehler oder ein festes Ende. Die größte Hand brachte rund eine Billion Punkte.

Zuwachs der Ziele: Entwurf 0,235 und 0,006 (Median Cassette 14, höchstens 24), endgültig 0,17 und 0,003, damit die späten Phasen erreichbar sind.

Verlorene Begegnungen mit Endlosbossen auf Arcade: Observer 10 von 181 · Archivist 11 von 157 · Reflection 24 von 152 · Broken System 5 von 70 · Abyss 14 von 55. The Reflection verlor dafür den Abzug einer Hand und erhöht das Ziel je Wiederholung um 3 bis 5 statt 4 bis 6 %.

### Legendäre Anomalien

- Im normalen Spiel kauft der Bot nur in etwa jedem 50. Durchlauf eine. Sie sind dort selten und teuer; ihr Einfluss auf die Siegquote ist nicht messbar
- Im Endlosmodus kommen auf Arcade im Schnitt 6,6 je Lauf zusammen, vor allem aus den Kapseln
- Am Ende besitzt der Bot am häufigsten Ghost Core, Unendlichkeit, Bauplan und Speicherabbild. Zeitbruch nutzt er kaum, weil er Karten nicht über Runden hinweg plant

### Spielweisen

Neue Spielweisen auf Arcade, zusammen 900 Läufe: Paare 40 %, Flush 52 %, Full House 49 %, Flüche 54 %, Legendäre 62 %, Zerstörung 59 %, Abwechslung 52 %, Fusion 50 %. Je Spielweise rund 110 Läufe, also ±9 Punkte. Darin steckt noch der erste Entwurf der neuen Decks.

### Grenzen der Messung

- Der Bot rechnet jede Hand exakt aus, plant aber nicht weit voraus. Die Quoten sagen nichts über menschliche Siege
- Fusionen und geheime Bosse kommen im Bot-Spiel fast nicht vor
- Welche Systemanomalie er wählt, entscheidet eine einfache Regel. Energy Shortage und Time Distortion wählt er selten

## Version 0.5.0

Gemessen am 30.12.2026, 3000 Durchläufe je Stufe, 24.000 insgesamt, mit demselben Vergleichsspieler wie für 0.4.0. Er nutzt jetzt auch Wege, Ereignisse, Werkstatt und verfluchte Angebote.

| Stufe | Ziel % | 0.4.1 | **0.5.0** | Differenz | Niederlagen in Sektor 1–8 |
|---|---|---|---|---|---|
| Cassette | 65–85 | 78,8 | **83,4** | +4,6 | 9 · 5 · 7 · 8 · 7 · 26 · 64 · 371 |
| Arcade | 35–55 | 41,9 | **47,8** | +5,9 | 60 · 60 · 32 · 52 · 96 · 187 · 306 · 773 |
| VHS | 25–40 | 26,2 | **31,4** | +5,2 | 48 · 79 · 42 · 84 · 150 · 278 · 400 · 976 |
| Overdrive | 15–25 | 20,1 | **24,3** | +4,2 | 112 · 106 · 69 · 120 · 157 · 331 · 454 · 922 |
| Neon Nightmare | 8–15 | 11,8 | **14,4** | +2,6 | 127 · 145 · 101 · 155 · 269 · 451 · 507 · 812 |
| Blackout | 3–8 | 4,5 | **6,8** | +2,3 | 159 · 305 · 172 · 290 · 421 · 495 · 483 · 470 |
| Singularity | 1–5 | 3,5 | **5,6** | +2,1 | 317 · 296 · 201 · 294 · 429 · 516 · 435 · 345 |
| System Failure | unter 3 | 1,1 | **2,0** | +0,9 | 366 · 451 · 319 · 449 · 506 · 439 · 266 · 143 |

Unsicherheit höchstens ±1,8 Prozentpunkte. **Sieben von acht Stufen liegen im Ziel, Singularity 0,6 Punkte darüber.** Das Spiel ist auf allen Stufen etwas leichter als 0.4.1, weil der Bot jede neue Möglichkeit nur nutzt, wenn sie ihm hilft. Auf Singularity ist der Anstieg verhältnismäßig am deutlichsten.

### Unverändert

Zielpunktzahlen, Startkapital, Hände, Abwürfe, Shop-Preise, Boss-Regeln, Kartenwerte und Schwierigkeitsgrade. Gegenprobe mit abgeschalteten neuen Mechaniken: Arcade 41,5 % von 800 Durchläufen, praktisch gleich den 41,9 % aus 0.4.1.

### Wie die neuen Inhalte gezähmt wurden

Der erste Entwurf hob Arcade auf über 70 %. Gemessen wurde je Mechanik, wie stark die Siegquote ohne sie fällt.

| Schritt | Arcade | Änderung |
|---|---|---|
| Entwurf | 71–78 % | – |
| 1 | 59,6 % (800 Läufe) | Entwicklungen schwächer und später, Synergien halbiert, Ereignisse teurer und seltener, Wege mit höheren Zielen, Werkstatt seltener und teurer |
| 2 | 46,9 % (800 Läufe) | Verfluchte Faktoren gesenkt (Glass Crown ×2,8 auf ×2,1, Blood Circuit ×2,1 auf ×1,75) und voller Preis statt Rabatt, Entwicklungen nochmals schwerer |
| 3 | **47,8 %** (3000 Läufe) | Overdrive mit 25,1 % und Singularity mit 5,4 % lagen am oberen Rand: Ereignischance von 9 auf 7 %, Wege Risiko +80 %, Ökonomie und Unbekannt +30 %. Overdrive danach 24,3 %, Singularity unverändert |

Nach Schritt 2 brachte jede Mechanik für sich höchstens rund 2 Punkte: Ereignisse 2,3, Wege 1,3, Entwicklungen 1,1, verfluchte 0,5. Diese Einzelwerte liegen innerhalb der Messunsicherheit.

### Nutzung je Durchlauf auf Arcade

Ereignisse 2,0 · Wege 1,3 · Entwicklungen 1,1 · Werkstattarbeiten 0,5 · Verfluchte 0,08 · Fusionen 0,01

### Grenzen der Messung

- **Fusionen** kommen im Bot-Spiel fast nie zustande, weil er nicht gezielt auf Zutaten spart. Ihre Stärke ist deshalb nicht über Siegquoten abgesichert, nur über Einzeltests.
- **Geheime Bosse** nimmt der Bot in dieser Messung nicht an. Eine frühere Messung (nach Schritt 1, Arcade, 800 Läufe), in der er jeden annahm, senkte die Siegquote von 59,6 auf 35,4 %. Sie sind also deutlich schwerer als normale Bosse.
- Der Endlosmodus wurde nicht gesondert gemessen.

Die folgenden Abschnitte beschreiben die Grundlagen aus 0.4.0, die weiter gelten.

---

## Version 0.4.0

Gemessen am 30.12.2026 für Version 0.4.0, 3000 Durchläufe je Stufe, 24.000 insgesamt. Spieler: `sim/expert.gd`, verteilt auf 10 Startdecks und 5 Spielweisen. Auswertung: `sim/auswertung.py`.

## Ergebnis

| Stufe | Ziel % | Siege % | Ø Sektor | Niederlagen in Sektor 1–8 |
|---|---|---|---|---|
| Cassette | 65–85 | **78,8** | 7,87 | 11 · 8 · 3 · 12 · 13 · 42 · 79 · 469 |
| Arcade | 35–55 | **41,9** | 7,22 | 61 · 64 · 35 · 47 · 121 · 218 · 364 · 832 |
| VHS | 25–40 | **26,2** | 6,94 | 50 · 94 · 45 · 83 · 197 · 313 · 484 · 949 |
| Overdrive | 15–25 | **20,1** | 6,58 | 112 · 116 · 85 · 113 · 199 · 378 · 549 · 846 |
| Neon Nightmare | 8–15 | **11,8** | 6,15 | 130 · 171 · 92 · 150 · 321 · 513 · 579 · 690 |
| Blackout | 3–8 | **4,5** | 5,24 | 164 · 312 · 207 · 296 · 494 · 545 · 471 · 377 |
| Singularity | 1–5 | **3,5** | 4,86 | 319 · 319 · 200 · 338 · 469 · 543 · 430 · 277 |
| System Failure | unter 3 | **1,1** | 4,08 | 371 · 469 · 349 · 477 · 530 · 438 · 219 · 113 |

Die statistische Unsicherheit liegt bei höchstens ±1,8 Prozentpunkten.

**Einordnung.** Der Vergleichsspieler rechnet jede mögliche Hand exakt durch. Darin ist er einem Menschen überlegen, bei langfristiger Planung vermutlich unterlegen. Die Quoten sind ein Maßstab für die Abstände zwischen den Stufen, keine Vorhersage deiner eigenen Siege. Bei Black Screen kennt er die verdeckten Karten, riskante Geschäfte schließt er nie ab.

## Warum 0.3.0 zu leicht war

Die Bots aus 0.3.0 gewannen höchstens 35 % und täuschten Schwierigkeit vor. Der neue Vergleichsspieler gewann mit denselben Regeln 81 % von 200 Durchläufen. Die Messung zeigte vier Ursachen:

1. **Runden endeten nach 1,1 bis 1,4 Händen.** Die Ziele wuchsen langsamer als die Punkte je Hand.
2. **Geld war nie knapp.** Der Bestand wuchs von 7 auf 63 Lumen.
3. **Alle Anomalieplätze waren in Sektor 3 voll.** Danach fiel keine Entscheidung mehr.
4. **Nur der letzte Boss war gefährlich.**

## Was geändert wurde

| Ursache | Änderung | Wirkung auf Arcade |
|---|---|---|
| Zu niedrige Ziele | Neue Kurve 300 · 1250 · 3700 · 6800 · 11.000 · 17.500 · 28.000 · 45.500, angepasst an den gemessenen Punktezuwachs | 1,4 bis 2,5 Hände je Runde, steigend |
| Zu viel Geld | Belohnungen 3/4/6, Sparbonus höchstens 4, Handbonus höchstens 2, Zusatzeinkommen höchstens 10 je Runde, Preise steigen je Sektor um 5 % | Bestand steigt bis 15 und fällt zum Ende auf 7 |
| Plätze zu früh voll | Höhere Preise, seltene Anomalien später | Entscheidungen bis zum Schluss |
| Harmlose Bosse | 8 neue Bosse, drei Boss-Stufen, zweite Regel auf System Failure | Verluste verteilen sich auf mehrere Bosse |

Die höheren Stufen haben teils niedrigere Zielfaktoren als Arcade. Das ist Absicht: Ihre Schwierigkeit kommt aus weniger Händen, kleinerer Hand, Unterhalt, kleinerem Shop und schärferen Bossen.

### Letzte Anpassungen

- Ziele der Sektoren 7 und 8 von 28.500 und 47.000 auf 28.000 und 45.500: Arcade lag mit 36,4 % (800 Läufe) am unteren Rand.
- Der Kern: Zielanstieg je Hand auf Arcade entfernt, auf den höheren Boss-Stufen 4 und 8 %.
- Cassette: 87,4 % und 86,1 % lagen über dem Ziel. Zielfaktor von 0,80 auf 0,90, der abgeflachte Anstieg entfällt.

## Siegquote nach Startdeck und Spielweise

| Stufe | Decks | Spielweisen |
|---|---|---|
| Cassette | standard 72 %, economy 82 %, crystal 77 %, minimal 85 %, gravity 87 %, chaos 82 %, void 75 %, neon 80 %, arcade 69 %, highroller 78 % | balanced 78 %, economy 84 %, mult 81 %, resonance 75 %, deck 76 % |
| Arcade | standard 33 %, economy 45 %, crystal 37 %, minimal 47 %, gravity 56 %, chaos 47 %, void 47 %, neon 44 %, arcade 37 %, highroller 25 % | balanced 40 %, economy 51 %, mult 41 %, resonance 37 %, deck 41 % |
| VHS | standard 17 %, economy 28 %, crystal 24 %, minimal 35 %, gravity 32 %, chaos 35 %, void 28 %, neon 22 %, arcade 23 %, highroller 18 % | balanced 22 %, economy 37 %, mult 26 %, resonance 24 %, deck 22 % |
| Overdrive | standard 15 %, economy 25 %, crystal 17 %, minimal 21 %, gravity 28 %, chaos 26 %, void 24 %, neon 18 %, arcade 18 %, highroller 8 % | balanced 20 %, economy 27 %, mult 18 %, resonance 16 %, deck 19 % |
| Neon Nightmare | standard 8 %, economy 13 %, crystal 10 %, minimal 14 %, gravity 17 %, chaos 13 %, void 15 %, neon 11 %, arcade 12 %, highroller 5 % | balanced 14 %, economy 15 %, mult 11 %, resonance 10 %, deck 9 % |
| Blackout | standard 1 %, economy 4 %, crystal 3 %, minimal 5 %, gravity 6 %, chaos 9 %, void 8 %, neon 4 %, arcade 5 %, highroller 1 % | balanced 5 %, economy 5 %, mult 6 %, resonance 3 %, deck 3 % |
| Singularity | standard 2 %, economy 3 %, crystal 1 %, minimal 4 %, gravity 7 %, chaos 6 %, void 7 %, neon 2 %, arcade 3 %, highroller 0 % | balanced 4 %, economy 5 %, mult 3 %, resonance 3 %, deck 3 % |
| System Failure | standard 1 %, economy 1 %, crystal 1 %, minimal 1 %, gravity 1 %, chaos 1 %, void 3 %, neon 1 %, arcade 1 %, highroller 0 % | balanced 2 %, economy 1 %, mult 1 %, resonance 1 %, deck 1 % |

## Bosse: Anteil verlorener Begegnungen

| Stufe | Bosse |
|---|---|
| Arcade | core 46 %, final_protocol 30 %, sys_failure 13 %, stasis 12 %, void 9 %, magnet 9 %, blue_screen 7 %, corrupted 5 %, rising 4 %, damper 4 %, blind 3 %, warden 3 % |
| Overdrive | final_protocol 55 %, stasis 24 %, sys_failure 19 %, blue_screen 16 %, magnet 13 %, void 10 %, rising 10 %, corrupted 8 %, leak 7 %, blind 6 %, paradox 6 %, damper 5 % |
| Blackout | final_protocol 70 %, magnet 38 %, blue_screen 35 %, stasis 33 %, void 32 %, sys_failure 30 %, collapse 13 %, rising 13 %, damper 13 %, warden 12 %, pulsar 11 %, blind 10 % |
| System Failure | final_protocol 73 %, magnet 55 %, stasis 49 %, void 41 %, sys_failure 37 %, blue_screen 35 %, rising 21 %, damper 21 %, pulsar 20 %, warden 18 %, collapse 17 %, corrupted 17 % |

## Anomalien auf Arcade

Siegquote bei Besitz am Ende, dahinter die Zahl der Fälle. Wachsende und späte Anomalien stehen automatisch weiter oben, weil sie vor allem in langen Durchläufen vorkommen.

singularity 96/148, supernova 89/132, arcade_master 80/151, unstable_core 73/218, archive 71/111, discipline 70/391, midnight_driver 67/148, vhs_archive 66/175, synthesizer 65/102, overclock 64/243, double_helix 62/452, black_hole 61/365, high_score 59/188, pocket_universe 58/36, scavenger 56/96, symbiosis 51/894, freight_contract 51/354, floppy_disk 51/77, star_chart 49/483, zero_point 48/279, overpopulation 48/188, tetrahedron 48/206, entropy 44/59, chain_reaction 42/84, analog_signal 41/151, solar_wind 41/93, regolith 40/829, prime_sieve 40/62, monochrome 40/270, eight_bit 40/65, ballast 38/1160, lower_deck 38/93, string_of_pearls 37/194, economy_flame 37/838, recycler 36/479, quantum_core 36/354, insert_coin 35/837, salvage_team 35/170, free_ticket 35/37, binary_star 34/766, redshift 34/521, dyson_sphere 34/80, lone_planet 34/188, background_noise 33/459, amber_light 33/387, protocol_chief 31/280, silent_observer 27/508, extra_shift 26/42, three_body 23/60, turbo_button 22/103, night_side 19/72, vacuum_chamber 9/34

**Stärkste Paare:** singularity+symbiosis 98/48, discipline+unstable_core 97/37, discipline+double_helix 92/59, ballast+singularity 91/44, double_helix+unstable_core 89/38, arcade_master+symbiosis 89/46, supernova+symbiosis 89/53, arcade_master+binary_star 89/44, arcade_master+insert_coin 84/45, black_hole+double_helix 83/41, discipline+symbiosis 83/92, symbiosis+unstable_core 81/74

## Beobachten

- **Highroller** ist auf jeder Stufe eines der schwächsten Decks. Als freischaltbares Deck für Geübte bleibt es vorerst so.
- **Sparsame Spielweise** ist im Mittelfeld der Stufen weiter am stärksten, bricht aber nicht mehr aus.
- **Turbo Button, Nachtseite, Vakuumkammer, Dreikörperproblem** liegen auf Arcade deutlich unter dem Schnitt.
- **Disziplin** ist für ihren Preis stark, vor allem zusammen mit Instabiler Kern und Doppelhelix.
- Der Endlosmodus wurde nicht gesondert auf eine Zielquote hin gemessen.

## Selbst messen

Eine Stufe: `godot --headless --path . -s sim/difficulty.gd -- arcade 200 0 out.json`, danach `python3 sim/auswertung.py out.json`. Mehrere Messungen: Zeilen in `sim/plan.txt` eintragen und auf den Branch `simulation` pushen.
