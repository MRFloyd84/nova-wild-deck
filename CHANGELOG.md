# Changelog

## [0.4.1] – 2026-12-30 · DARK SIGNAL

Reines Musik- und Klangupdate. Balancing, Spielregeln, Karten und Design sind unverändert, Spielstände bleiben erhalten.

### Musik
- Zweiter Soundtrack „DARK SIGNAL“ mit zehn eigenen Darksynth-Stücken, zusammen gut 36 Minuten. Trackliste in `docs/SOUNDTRACK.md`
- Soundtrack-Profile unter Einstellungen > Ton: RETROWAVE, DARK SIGNAL (Standard), HYBRID, RANDOM
- Alle Stücke in der Jukebox, nach Soundtrack gruppiert
- „Memories of a Dead Future“ als alternatives Hauptmenü ohne Freischaltung wählbar

### Dynamisches Musiksystem
- Acht Ebenen für die neuen Rundenstücke: Subbass, Bass, Schlagzeug, Arpeggio, Lead, Dark Ambient, Industrie, Flächen
- Letzte Hand ohne erreichtes Ziel: Schlagzeug und Melodie treten zurück, Drones und Maschinen rücken nach vorn
- Stückwechsel auf dem nächsten halben Takt, Ebenen wechseln auf dem Taktschlag
- Musik lädt im Hintergrund, das vorige Stück wird sofort aus dem Speicher entfernt

### Effekte
- Eigener dunkler Effektsatz mit 31 Klängen, der zu dunklen Stücken automatisch spielt. RETROWAVE behält die bisherigen Effekte
- Lange Wertungen bekommen einen wachsenden Unterbau, übertroffene Ziele einen eigenen Schlag
- Maschinenraum als neue Umgebung

### Behoben
- Ausklingende Effekte liefen nach dem Minimieren der App stumm weiter

## [0.4.0] – 2026-12-30 · RETROWAVE OVERDRIVE

Spielstände, Statistik und laufende Durchläufe aus 0.3.0 bleiben erhalten. Ein laufender alter Durchlauf wird auf der Stufe Cassette fortgesetzt.

### Schwierigkeit
- Acht Stufen von Cassette bis System Failure, Standard ist Arcade. Jede Stufe zeigt ihre genauen Änderungen vor dem Start.
- Neue Zielkurve, steiler ab Sektor 2
- Neuer Vergleichsspieler für die Simulation, der voraussieht, umbaut und spart. Details in `docs/BALANCING.md`

### Wirtschaft
- Geringere Belohnungen, Obergrenzen für Sparbonus, Handbonus und Zusatzeinkommen je Runde
- Preise steigen mit den Sektoren, Auswürfeln wird im selben Shop immer teurer
- Sonderangebote und drei riskante Geschäfte: Termingeschäft, Kredit, Blackbox

### Inhalte
- 8 neue Bosse: System Failure, Corrupted Data, Overheat, Memory Leak, Black Screen, Virus 1984, Blue Screen, Final Protocol
- 15 Retro-Anomalien, insgesamt 79
- 3 freischaltbare Startdecks: Neondeck, Automatendeck, Highroller
- 14 dauerhafte Herausforderungen mit Kartenrückseiten, Decks, Hintergründen und einem Musikstück als Belohnung

### Bild
- Vollständig neues Retrowave-Design: Logo, Menüs, Karten, Bildkarten, Rückseiten, alle Anomalien und Bosse
- Fünf animierte Hintergründe, abschaltbar oder als Standbild
- Röhren- und Videobandeffekte mit fünf Profilen, zehn Effekte einzeln regelbar
- Laufende Lichtrahmen für seltene Anomalien
- Überspringbare und abschaltbare Startsequenz

### Ton
- Zehn neue Synthwave-Stücke, fünf davon mit je fünf Ebenen, die auf den Rundenverlauf reagieren
- Alle Soundeffekte neu, Wertungstöne in der Tonart der laufenden Musik
- Jukebox, Titelanzeige, Umgebungsgeräusche, Retro-Filter, getrennte Lautstärken, Begrenzer gegen Übersteuern

### Leistung
- 30, 60, 90 oder 120 Bilder pro Sekunde, drei Qualitätsstufen, Energiesparmodus
- Kein Ton im Hintergrund, Musik läuft nach der Rückkehr weiter

## [0.3.0] – 2026-12-28

Erste spielbare Fassung. Umfasst die Etappen 0.1.0 bis 0.3.0.

### Kern
- Alle 13 Pokerkombinationen, auch mit Jokern, Hologrammen und farblosen Karten
- Wertung mit fester Effektreihenfolge, sichtbarem Beitrag jeder Karte und Punktevorschau
- Zahlensystem mit Mantisse und Exponent
- Eigener, seed-basierter Zufall mit getrennten Strömen

### Roguelike
- Acht Sektoren mit je drei Herausforderungen, danach Endlosmodus
- 64 Anomalien in sechs Seltenheiten, 12 Resonanzen, 16 Bosse, 7 Startdecks
- 7 Materialien, 7 Eigenschaften, 5 Siegel
- 48 Verbrauchskarten: Evolution, Transmutation, Ereignis, Paradox
- Shop mit Auswürfeln, 5 Kapselarten und 9 Modulen, Sparbonus

### Technik
- Automatisches Speichern nach jeder Aktion, Sicherungskopie, Wiederherstellung, Migration, Export und Import über die Zwischenablage
- Deutsch und Englisch
- Regeltests, Oberflächentest mit echten Berührungen, Balancing-Simulation, GitHub Actions

### Präsentation
- Eigene Pixelgrafiken, Kartenmaterialien mit Glanz, Hintergrund als Sternkarte
- 24 Soundeffekte und drei Musikstücke mit Überblendung
- Fünf Wertungstempi, überspringbare Animationen, Vibration
