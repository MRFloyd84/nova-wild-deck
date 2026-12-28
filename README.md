# NOVA – Wild Deck

Strategisches Poker-Roguelike für Android, gebaut mit Godot 4.8 und GDScript. Offline, ohne Werbung, ohne Käufe.

**Stand: 0.3.0.** Vollständiger Durchlauf über acht Sektoren mit Shop, 64 Anomalien, 12 Resonanzen, 16 Bossen, 7 Startdecks, 48 Verbrauchskarten und Endlosmodus.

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
| Balancing-Simulation | `godot --headless --path . -s sim/simulate.gd -- 60 alle bericht.md` |
| Grafik, Schrift, Klang neu erzeugen | `python3 tools/gen_art.py`, `gen_font.py`, `gen_audio.py` |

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

[Architektur](docs/ARCHITEKTUR.md) · [Balancing](docs/BALANCING.md) · [Changelog](CHANGELOG.md) · [Fahrplan](docs/FAHRPLAN.md)

## Lizenzen

Grafiken, Musik, Soundeffekte und die Ziffernschrift sind eigene Werke, erzeugt durch die Skripte in `tools/`. Die Schriften Chakra Petch und Pixelify Sans stehen unter der SIL Open Font License (Texte in `assets/fonts/`). Godot steht unter der MIT-Lizenz.
