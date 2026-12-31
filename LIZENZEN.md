# Lizenzen und Herkunft aller Ressourcen

Stand: 0.6.0. Es sind keine Aufnahmen, Samples, Melodien oder Grafiken Dritter enthalten.

## Audio

| Ressource | Herkunft |
|---|---|
| 10 Musikstücke „DARK SIGNAL“ (`assets/audio/music/`) | Eigene Kompositionen für dieses Spiel. Noten, Arrangement und Klangerzeugung stehen in `tools/gen_dark.py`, der Synthesizer in `tools/synth/synth.c`. Die in der Vorgabe genannten Künstler dienten nur als Stimmungsbeschreibung; es wurde nichts von ihnen übernommen oder nachgebaut. |
| 5 Musikstücke aus 0.5.0 (`workshop`, `transmission`, `market`, `ghost_*`, `beyond_system`) | Eigene Kompositionen, ebenfalls in `tools/gen_dark.py` |
| 3 Musikstücke aus 0.6.0 (`infinite_signal_*`, `system_corruption_*`, `the_abyss`) | Eigene Kompositionen, ebenfalls in `tools/gen_dark.py` |
| 18 Effekte für Legendäre, Endlosbosse und Meldungen (`assets/audio/sig/`) | Eigene Synthese mit `tools/gen_audio_060.py` |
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

Die Grafiken aus 0.6.0 (zehn legendäre Anomalien, fünf Endlosbosse, drei Startdecks, vier Kartenrückseiten, Signal-Kapsel, acht Symbole der Systemanomalien) sind eigene Werke und entstehen mit `tools/gen_art_060.py`.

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

Im Spiel stehen alle Hinweise unter **Einstellungen > Spiel > Lizenzen und Datenschutz**: der MIT-Text der Engine, die Urheberhinweise ihrer Bibliotheken und die vollständigen Schriftlizenzen.

## Datenschutz und Berechtigungen

- Keine Datenerfassung, keine Werbung, keine Käufe, kein Internetzugriff
- Einzige Android-Berechtigung: Vibration
- Spielstände liegen nur im privaten Speicher der App. Ist die Android-Sicherung des Geräts aktiv, kann Android sie im Google-Konto des Nutzers sichern (`user_data_backup/allow`)
- Sicherungskopien exportiert das Spiel nur auf Knopfdruck in die Zwischenablage

## Vor einer Veröffentlichung im Store noch zu klären

- Google Play verlangt ein App-Bundle (AAB) statt einer APK, eine öffentlich erreichbare Datenschutzerklärung und das Formular zur Datensicherheit
- Alterseinstufung (IARC-Fragebogen): Das Spiel nutzt Pokerhände, aber keinen Einsatz und kein Echtgeld. Die Einstufung trifft der Fragebogen, nicht dieses Dokument
- Eine Markenrecherche zum Namen „NOVA – Wild Deck“ und zu den Eigennamen im Spiel wurde nicht durchgeführt
- Dieses Dokument ist eine Bestandsliste, keine Rechtsberatung

## Reproduzierbarer Build

Der Workflow `android.yml` lädt Godot 4.8 stable samt Exportvorlagen, vergleicht die SHA-512-Summen, führt alle Tests aus und baut danach die APK. Alle Grafiken, Klänge und Musikstücke lassen sich mit den Skripten in `tools/` neu erzeugen. Bitgleiche APKs sind nicht zugesichert.
