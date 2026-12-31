# NOVA – Wild Deck

Strategisches Poker-Roguelike für Android, gebaut mit Godot 4.8 und GDScript. Offline, ohne Werbung, ohne Käufe.

**Stand: 0.6.0 „Infinite Signal“.** Endlosmodus mit fünf Phasen, zehn legendäre Anomalien, zwölf Trainingsmodule, Anomalie-Labor, Wertungsanalyse und Poker-Assistent, acht Schwierigkeitsstufen, acht Sektoren mit Shop, 79 Anomalien plus 14 Fusionen, 16 Entwicklungen und 13 verfluchte, 12 Resonanzen, 23 Synergien, 24 Bosse plus 5 geheime und 5 im Endlosmodus, 22 Ereignisse, 13 Startdecks, 48 Verbrauchskarten, freischaltbare Herausforderungen, lokale Rangliste und Endlosmodus.

## Spielen

APK auf das Android-Gerät laden (ARM64, ab Android 7) und die Installation aus dieser Quelle erlauben. Das Spiel läuft im Querformat.

## Entwickeln

1. [Godot 4.8 stable](https://godotengine.org/download) installieren (Standardversion, nicht .NET).
2. Repository klonen und `project.godot` öffnen. F5 startet das Spiel.

| Zweck | Befehl |
|---|---|
| Import | `godot --headless --path . --import` |
| Regeltests | `godot --headless --path . -s tests/run_tests.gd` |
| Regeltests mit allen 2.598.960 Pokerhänden | `... -s tests/run_tests.gd -- --full` |
| Oberfläche automatisch durchspielen | `godot --headless --path . -s tests/ui_smoke.gd` |
| Audiotest in Echtzeit | `godot --headless --path . -s tests/audio_check.gd` (rund vier Minuten) |
| Balancing einer Stufe | `godot --headless --path . -s sim/difficulty.gd -- arcade 200 0 out.json`, danach `python3 sim/auswertung.py out.json` |
| Balancing aller Stufen | Läufe in `sim/plan.txt` eintragen und auf den Branch `simulation` pushen |
| Rechenzeit und Speicher | `godot --headless --path . -s tests/perf.gd` |
| Grafik, Schrift, Klang neu erzeugen | `python3 tools/gen_art.py`, `gen_art_050.py`, `gen_art_060.py`, `gen_symbols.py`, `gen_font.py`, `gen_audio.py`, `gen_music.py`, `gen_dark.py`, `gen_audio_dark.py`, `gen_audio_060.py` (brauchen einen C-Compiler und ffmpeg) |

## APK bauen

Jeder Push auf `main` startet den Workflow **Tests und Android-APK**. Er lädt Godot samt Exportvorlagen, vergleicht die Prüfsummen, führt alle Tests aus und baut die APK.

Lokal: Exportvorlagen installieren, in den Editor-Einstellungen Java-17- und Android-SDK-Pfad setzen, dann

```
godot --headless --path . --export-release Android build/nova-wild-deck.apk
```

mit den Umgebungsvariablen `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `_USER` und `_PASSWORD`.

### Signaturschlüssel

Android installiert ein Update nur, wenn es mit demselben Schlüssel signiert ist. Der Schlüssel gehört **nie** ins Repository, sondern in **Settings → Secrets and variables → Actions**:

- `ANDROID_KEYSTORE_BASE64`: Inhalt der Keystore-Datei als Base64
- `ANDROID_KEYSTORE_PASSWORD`: Passwort (Alias: `nova`)

Sind beide gesetzt, signiert der Workflow damit und legt bei jeder neuen Versionsnummer ein GitHub-Release mit APK an. Fehlen sie, trägt die APK eine Wegwerf-Signatur und landet auf dem Branch `ci-apk`.

### Neue Version

`config/version` in `project.godot`, `version/name` und `version/code` in `export_presets.cfg` erhöhen und `CHANGELOG.md` ergänzen.

## Weiteres

[Architektur](docs/ARCHITEKTUR.md) · [Balancing](docs/BALANCING.md) · [Poker-Assistent](docs/ASSISTENT.md) · [Neue Inhalte 0.6.0](docs/NEU-0.6.0.md) · [Tests 0.6.0](docs/TESTS-0.6.0.md) · [Leistung](docs/LEISTUNG-0.6.0.md) · [Spielstände](docs/SPIELSTAENDE-0.6.0.md) · [Bestandsanalyse](docs/ANALYSE-0.6.0.md) · [Neue Inhalte 0.5.0](docs/NEU-0.5.0.md) · [Changelog](CHANGELOG.md) · [Fahrplan](docs/FAHRPLAN.md)

## Lizenzen

Grafik, Musik und Klang sind eigene Werke. Schriften und Engine stehen unter freien Lizenzen. Vollständige Übersicht: [LIZENZEN.md](LIZENZEN.md)
