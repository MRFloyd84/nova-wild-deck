# Architektur

## Schichten

| Ordner | Aufgabe | Kennt die Oberfläche? |
|---|---|---|
| `core/` | Große Zahlen, Zufall, Speichern, Statistik | nein |
| `game/` | Regeln: Poker, Wertung, Resonanz, Shop, Verbrauchskarten, Durchlauf | nein |
| `data/` | Alle Inhalte und Werte als JSON | – |
| `ui/` | Bildschirme, Karten, Ton. Liest `RunState` und spielt Ereignisse ab | – |
| `tests/`, `sim/` | Regeltests, Oberflächentest, Bots | – |

## Ablauf einer Aktion

1. Die Oberfläche ruft eine Methode von `RunState`, `Shop` oder `Items`.
2. Die Aktion prüft ihre Eingaben, verändert den Zustand sofort und vollständig und liefert eine Ereignisliste.
3. Der Zustand wird gespeichert.
4. Erst danach spielt `GameScreen` die Ereignisse als Animation ab.

Deshalb kann eine abgebrochene Animation weder Karten verlieren noch Belohnungen verdoppeln.

## Zuordnung der geforderten Komponenten

| Anforderung | Umsetzung |
|---|---|
| GameManager | `ui/main.gd` |
| RunManager, DeckManager, HandManager, BossManager, EconomyManager | `game/run_state.gd` |
| PokerEvaluator | `game/poker.gd` |
| ScoreCalculator, EffectResolver, AnomalyManager | `game/scoring.gd` |
| ResonanceManager | `game/resonance.gd` |
| ShopManager | `game/shop.gd` |
| SaveManager | `core/save_store.gd` |
| StatisticsManager, ProgressionManager | `core/meta.gd` und `core/unlocks.gd`, `game/challenges.gd` |
| AudioManager | `ui/sound.gd` |
| LocalizationManager | `ui/loc.gd` |
| SeedManager | `core/seed_rng.gd` |
| PokerAssistant | `game/assistant.gd`, Anzeige in `ui/assist_panel.gd` und `ui/hint_frame.gd` |
| Fusion, Entwicklung, Werkstatt | `game/fusion.gd`, `game/evolution.gd`, `game/workshop.gd` |
| Ereignisse, Wege, Synergien, geheime Bosse | `game/events.gd`, `game/routes.gd`, `game/synergy.gd`, `game/secret_boss.gd` |
| Rangliste | `core/scores.gd` |
| Endlosmodus | `game/endless.gd`, Anzeige in `ui/endless_panel.gd` |
| Durchlaufbericht, Meldungen | `ui/report_panel.gd`, `ui/signal_banner.gd` |
| Detailansicht, Beispiele, Synergien | `ui/card_info.gd`, `game/sandbox.gd` |
| Wertungsanalyse | `game/analysis.gd`, Anzeige in `ui/analysis_panel.gd` |
| Training, Labor, Hinweise | `ui/training.gd` und `ui/learn_screen.gd`, `ui/lab_screen.gd`, `ui/hints.gd` |

## Effekte

Eine Anomalie besteht nur aus Daten:

```json
{"id": "redshift", "r": 0, "cls": ["energy"], "art": "redshift",
 "de": ["Rotverschiebung", "Jedes gewertete <c>Herz</> gibt <m>+{0} Multiplikator</>."],
 "tip": ["…", "…"],
 "fx": [{"on": "card", "if": [["suit", 1]], "do": "mult", "v": 3}]}
```

- **Auslöser `on`:** `round_start`, `before`, `retrigger`, `card`, `held`, `hand`, `after`, `discard_card`, `card_destroyed`, `consumable`, `item_bought`, `item_sold`, `round_won`, `boss_defeated`, `shop_enter`
- **Bedingungen `if`:** siehe `Scoring._cond`
- **Wirkung `do`:** siehe `Scoring._apply`
- **Wert `v`:** Zahl oder `[Basis, je Einheit, Zähler, Obergrenze]`, Zähler siehe `Scoring.counter`
- **`{0}` im Text** zieht den Wert aus `fx[0]`. Text und Regel können so nicht auseinanderlaufen.

Die feste Reihenfolge steht im Kopf von `game/scoring.gd`. Effekte lösen nie neue Effekte derselben Art aus, Wiederholungen sind je Karte auf 12 begrenzt, Ereignislisten auf 4000 Einträge.

### Wertungsreihenfolge

1. Kombination und Stufe, Boss-Einfluss auf die Grundwerte
2. `before`: Wachstum vor der Wertung
3. Je gewerteter Karte, gegebenenfalls mehrfach: Kartenwert, Material, Eigenschaft, Siegel, dann `card` je Anomalie von links nach rechts. Nach jeder Anomalie folgt die Brücke des Bauplans, falls sie dort sitzt, dann die Resonanz zum rechten Nachbarn, zuletzt die Synergien
4. `held`: Karten, die auf der Hand bleiben
5. `hand`: Anomalien, Resonanzen, Synergien
6. Boss-Faktor, Fluchdeck, dauerhafter Faktor, dann Punkte × Multiplikator, zuletzt die Deckelung durch The Abyss
7. `after`: Entwicklungen, Zerstörung, Kopien, Wachstum

Time Distortion und die Spiegelregel kehren Schritt 3 und 5 um.

### Verstärker und Kopien

- `Scoring._boosts` sammelt Ghost Core, Schwarze Sonne, Gravity Shift und Blackout einmal je Hand. Bei Faktoren wird nur der Teil über ×1 verstärkt
- Schwarze Sonne verstärkt nur Vorteile, die übrigen auch Nachteile
- Kopien reichen eine Ebene tief: Kopierer übernehmen nie andere Kopierer. `NO_COPY` nennt Wirkungen, die Bestand oder Wachstum ändern und nie kopiert werden
- `Scoring._plan` stellt die Effektliste je Auslöser einmal pro Hand auf. Erlaubt nur für `STEADY`-Auslöser, bei denen keine Anomalie kommen oder gehen kann

### Quellen im Ereignisprotokoll

`a:<uid>` Anomalie · `r:<Verbindung>` Resonanz · `b:<uid>` Brücke · `s:<Name>` Synergie · `boss` · `deck` Fluchdeck · `global` dauerhafter Faktor · leer: Karte. `_book` summiert daraus die gemessenen Beiträge für den Durchlaufbericht.

## Endlosmodus

`game/endless.gd` und `data/endless.json`. `roll()` legt beim Betreten eines Sektors zwei Angebote, die Zusatzregeln des Bosses und die Direktive fest. Unverträgliche Paare stehen als Daten daneben (`no`, `clash`, `extra_no`). Der Zielzuwachs je Sektor `k` nach Sektor 8 ist `growth·k + accel·k²` in Zehnerpotenzen.

## Beschreibungen

Texte stehen neben den Regeln in `data/*.json` und enthalten keine eigenen Zahlen der Effekte, sondern Platzhalter, die `T.fill` aus denselben Daten füllt, mit denen `Scoring` rechnet.

| Feld | Inhalt |
|---|---|
| `de`, `en` | Name und Fähigkeit |
| `bad` | Nachteil, nur wenn vorhanden |
| `tip` | Ein kurzer strategischer Satz, nur wenn hilfreich |

- `{0}` Wert von `fx[0]`, `{0b}` Grundwert, `{0c}` Obergrenze, `{0a}` Betrag, `{0%}` Prozent, `{c0}` Wahrscheinlichkeit
- `<p>` Punkte (Cyan), `<m>` additiver Multiplikator (Orange), `<x>` multiplikativer (Violett), `<l>` Lumen (Gold), `<g>` positiv, `<b>` negativ, `<o>` deaktiviert. `T.icons` setzt je ein Symbol davor, damit die Farbe nie allein steht
- Auslöser, aktueller Stand, Synergien und Rechenbeispiele stehen in keinem Text. `CardInfo` leitet sie aus Regeldaten und Spielzustand ab, `Sandbox.example` rechnet das Beispiel mit der echten Wertung
- `test_texte_passen_zu_regeln` prüft für jede Anomalie, dass jeder Wert, Grundwert, jede Obergrenze und Chance vorkommt und die Farbe zur Wirkung passt

## Sandkasten

Training, Labor und Beispiele laufen auf eigenen `RunState`-Objekten aus `Sandbox.make`. Sie werden nie an `Main.run`, `Meta.save_run` oder `Meta.record_end` übergeben. Gespeichert werden allein erledigte Aufgaben (`Meta.learned`) und gezeigte Hinweise (`Meta.hints`).

## Zufall

SplitMix64 mit dreizehn getrennten Strömen (0.5.0: `event`, `route`, `workshop`; 0.6.0: `legend`, `glitch`, `endless`), unabhängig von der Godot-Version. Der Zustand jedes Stroms wird mitgespeichert.

## Speichern

`MAGIC + SHA-256 + Daten`. Geschrieben wird in eine Temp-Datei, die gegengelesen und dann umbenannt wird; die vorige Fassung bleibt als `.bak`. Beim Laden gilt: Hauptdatei, sonst vollständige Temp-Datei, sonst Sicherung. `SaveStore.VERSION` und `migrate()` heben alte Stände an. Objekte werden beim Einlesen nicht akzeptiert, auch nicht aus importierten Sicherungen.

### Alte Durchläufe

`RunState.era` steht bei neuen Durchläufen auf 6. Ein Durchlauf aus 0.5.x lädt mit 5 und kennt keine Legendären, neuen Synergien und keinen neuen Endlosmodus; erst „Endlosmodus“ nach einem Sieg hebt ihn auf 6. Ein Durchlauf aus einer früheren Version lädt mit 0 und behält bis zu seinem Ende die alten Regeln: keine Ereignisse, Wege, Synergien, Entwicklungen, Werkstatt oder verfluchten Angebote. Der Poker-Assistent wirkt auch dort. `tests/fixtures/*_041.sav` sind echte Spielstände aus 0.4.1 samt dem Ergebnis von 40 weiteren Schritten in 0.4.1; der Test verlangt exakt dasselbe Ergebnis.

## Neue Anomalien

Fusionen, Entwicklungen und verfluchte Anomalien stehen in `data/special.json` und fehlen absichtlich in `Content.anomaly_order`. Zufällige Angebote ziehen dadurch weiter nur aus den bisherigen 79.

## Schwierigkeit und Bossregeln

`data/difficulties.json` beschreibt jede Stufe vollständig. `RunState.diff()` liefert die aktive Stufe. Ein Boss besteht aus Regeln (`rules` in `data/bosses.json`); drei Werte in einer Liste gelten für die Boss-Stufen 0 bis 2. Der angezeigte Text entsteht aus denselben Werten (`data/rules.json`). Zufällige Ziele eines Bosses legt `prepare_boss()` schon beim Lagebericht fest, damit sie vor der Runde sichtbar sind.

`Scoring.preview()` rechnet eine Hand vollständig durch und setzt den Zustand danach zurück. Vorschau und Simulation nutzen dieselbe Funktion.

## Musik

`Sound.pick(rolle, sektor)` wählt nach dem Profil (`Meta.settings.soundtrack`) ein Stück aus `Sound.ROLES`. Rundenstücke bestehen aus fünf (Retrowave) oder acht (Dark Signal) gleich langen Ebenen in einem `AudioStreamSynchronized`. `Sound.round_state()` setzt die Zielpegel aus Punktestand, verbleibenden Händen und Boss; sie gelten ab dem nächsten Taktschlag und blenden weich.

`Sound._start()` merkt ein Stück nur vor. `_try_launch()` startet es, sobald es geladen ist und das laufende Stück einen halben Takt erreicht. Neue Stücke brauchen deshalb in `TRACKS` das richtige `bpm`. Busse: Master mit Begrenzer, darunter Musik, Effekte und Umgebung.

## Hintergrund und Bildeffekte

`ui/backdrop.gd` rechnet die Szene auf einem Drittel der Auflösung mit 24 Bildern pro Sekunde. `post.gdshader` bündelt alle Röhren- und Bandeffekte in einem Durchgang und entfällt, wenn alle Regler auf null stehen.
