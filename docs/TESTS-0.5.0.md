# Tests und Einschränkungen 0.5.0

Durchgeführt am 30.12.2026.

## Tatsächlich ausgeführt

| Prüfung | Ergebnis |
|---|---|
| Regeltests mit allen 2.598.960 Pokerhänden, lokal und auf GitHub | 16.995 bestanden, 0 fehlgeschlagen |
| Oberfläche automatisch durchgespielt in 1280×720, 1600×720 und 1280×960 | Je 0 Fehler, 96 bis 97 Bildschirmfotos |
| Audiotest am echten Mischpult mit allen 25 Stücken | 88 bestanden, 0 fehlgeschlagen |
| Drei echte Spielstände aus 0.4.1 (Runde, Shop, Boss), je 40 Schritte weitergespielt | Feld für Feld gleich wie in 0.4.1 |
| Simulation | 24.000 Durchläufe, siehe `BALANCING.md` |
| APK | Signatur gültig, gleicher Schlüssel wie bisher, Versionscode 500, einzige Berechtigung Vibration |

Die Regeltests decken ab: alle 13 Kombinationen und Varianten im Assistenten, Bossregeln, verdeckte Karten, unveränderten Spielzustand, Wiederholbarkeit, Rechenzeit; alle Fusionen, Entwicklungen, verfluchten Anomalien, Ereignisoptionen, Wege, Synergien und geheimen Bosse (diese auf allen acht Stufen); Rangliste, Spielstandübernahme und getrennte Zufallsströme.

## Bekannte Einschränkungen

- **Nicht auf einem echten Android-Gerät getestet.** Bildrate, Rechenzeit des Assistenten und Wärme sind dort ungemessen, ebenso die Aktualisierung über eine installierte 0.4.1
- Die neue Musik wurde gemessen, aber nicht von einem Menschen abgehört
- Der Assistent bewertet nur die aktuelle Hand und plant keine Abwürfe
- Bei sehr großen Händen rechnet er höchstens 24 Varianten je Kombination durch
- Fusionen sind selten, weil beide Zutaten gleichzeitig nötig sind. Ihre Stärke ist nicht über Siegquoten abgesichert
- Singularity liegt mit 5,6 % leicht über dem Ziel von höchstens 5 %
- Englische Texte wurden auf Vollständigkeit geprüft, nicht von Muttersprachlern gelesen
