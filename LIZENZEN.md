# Lizenzen und Herkunft aller Ressourcen

Stand: 0.5.1. Es sind keine Aufnahmen, Samples, Melodien oder Grafiken Dritter enthalten.

## Audio

| Ressource | Herkunft |
|---|---|
| 10 Musikstücke „DARK SIGNAL“ (`assets/audio/music/`) | Eigene Kompositionen für dieses Spiel. Noten, Arrangement und Klangerzeugung stehen in `tools/gen_dark.py`, der Synthesizer in `tools/synth/synth.c`. Die in der Vorgabe genannten Künstler dienten nur als Stimmungsbeschreibung; es wurde nichts von ihnen übernommen oder nachgebaut. |
| 5 Musikstücke aus 0.5.0 (`workshop`, `transmission`, `market`, `ghost_*`, `beyond_system`) | Eigene Kompositionen, ebenfalls in `tools/gen_dark.py` |
| 31 dunkle Soundeffekte, Maschinenraum (`assets/audio/dark/`, `ambience_dark.ogg`) | Eigene Synthese mit `tools/gen_audio_dark.py` |
| 10 Musikstücke „RETROWAVE“ (`assets/audio/music/`) | Eigene Kompositionen für dieses Spiel. Noten, Arrangement und Klangerzeugung stehen in `tools/gen_music.py`, der Synthesizer in `tools/synth/synth.c`. |
| Alle Soundeffekte und die Umgebungsschleife (`assets/audio/`) | Eigene Synthese mit `tools/gen_audio.py` und demselben Synthesizer |

Die Musik entstand mit KI-Unterstützung als Programmcode und wurde vollständig synthetisch erzeugt. Es wurden keine Fremdaufnahmen und keine Musikgenerator-Dienste verwendet.

## Grafik

| Ressource | Herkunft |
|---|---|
| Karten, Rückseiten, Bildkarten, Anomalien, Bosse, Symbole, Logo, App-Icon (`assets/art/`) | Eigene Werke, gezeichnet durch `tools/gen_art.py` |
| Hintergründe und Bildeffekte (`assets/shaders/`) | Eigener Shadercode |
| Ziffern- und Kartenwertschrift | Eigenes Werk, `tools/gen_font.py` und `tools/gen_art.py` |

Die neun Textsymbole aus 0.5.1 (`assets/art/sy_*.png`) sind eigene Werke aus `tools/gen_symbols.py`.

Die 72 Grafiken aus 0.5.0 (Fusionen, Entwicklungen, verfluchte Anomalien, geheime Bosse, Ereignisse, Kartenrückseite „Frequenz“) sind eigene Werke und entstehen mit `tools/gen_art_050.py`. Keine Figuren oder Bilder anderer Spiele.

## Schriften

| Schrift | Einsatz | Lizenz |
|---|---|---|
| Chakra Petch | Fließtext, Schaltflächen | SIL Open Font License 1.1 |
| Audiowide (`head.ttf`) | Überschriften | SIL Open Font License 1.1 |
| VT323 (`term.ttf`) | Startsequenz | SIL Open Font License 1.1 |
| Yellowtail (`script.ttf`) | Schriftzug im Logo | Apache License 2.0 |

Die Lizenztexte liegen in `assets/fonts/`.

## Software

| Bestandteil | Lizenz |
|---|---|
| Godot Engine 4.8 | MIT, enthaltene Fremdbibliotheken siehe [godotengine.org/license](https://godotengine.org/license) |
