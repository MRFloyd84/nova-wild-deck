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

SplitMix64 mit zehn getrennten Strömen (neu seit 0.5.0: `event`, `route`, `workshop`), unabhängig von der Godot-Version. Der Zustand jedes Stroms wird mitgespeichert.

## Speichern

`MAGIC + SHA-256 + Daten`. Geschrieben wird in eine Temp-Datei, die gegengelesen und dann umbenannt wird; die vorige Fassung bleibt als `.bak`. Beim Laden gilt: Hauptdatei, sonst vollständige Temp-Datei, sonst Sicherung. `SaveStore.VERSION` und `migrate()` heben alte Stände an. Objekte werden beim Einlesen nicht akzeptiert, auch nicht aus importierten Sicherungen.

### Alte Durchläufe

`RunState.era` steht bei neuen Durchläufen auf 5. Ein Durchlauf aus einer früheren Version lädt mit 0 und behält bis zu seinem Ende die alten Regeln: keine Ereignisse, Wege, Synergien, Entwicklungen, Werkstatt oder verfluchten Angebote. Der Poker-Assistent wirkt auch dort. `tests/fixtures/*_041.sav` sind echte Spielstände aus 0.4.1 samt dem Ergebnis von 40 weiteren Schritten in 0.4.1; der Test verlangt exakt dasselbe Ergebnis.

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
