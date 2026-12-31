# Tests und Einschränkungen 0.6.0

Durchgeführt am 30. und 31.12.2026.

## Tatsächlich ausgeführt

| Prüfung | Ergebnis |
|---|---|
| Regeltests mit allen 2.598.960 Pokerhänden, lokal | 92.878 bestanden, 0 fehlgeschlagen |
| Oberfläche automatisch durchgespielt in 1280×720, 1600×720 und 1280×960 | Je 0 Fehler, je 157 Bildschirmfotos, ein Teil davon angesehen |
| Audiotest mit allen 28 Stücken | 97 bestanden, 0 fehlgeschlagen |
| Simulationen mit der echten Spiellogik | Über 28.000 Durchläufe, siehe `docs/BALANCING.md` |
| Rechenzeit und Speicher | Siehe `docs/LEISTUNG-0.6.0.md` |
| Drei Durchläufe aus 0.5.1 geladen und je 40 Schritte gespielt | Zustand danach gleich wie in 0.5.1 |
| Bau auf GitHub mit denselben Regel- und Oberflächentests | Erfolgreich |
| APK | Signatur gültig, gleicher Schlüssel wie bisher, Versionscode 600, Paket-ID unverändert, einzige Berechtigung Vibration |

## Was die neuen Prüfungen abdecken

- **Legendäre:** jede einzeln nachgerechnet, mit Obergrenzen, Kopierregeln und Entladung
- **Effektketten:** 500 zufällige Aufstellungen mit bis zu neun Anomalien auf allen Stufen und Decks. Vorschauen ändern nichts am Zustand und stimmen mit dem Ergebnis überein, alle Summen sind gültige Zahlen
- **Startdecks:** Fluchbindung, angekündigte Verwandlungen, Auflösung neuer Karten. Der Assistent kennt verwandelte Karten
- **Endlosmodus:** Sektoren 9 bis 59 mit 60 Seeds: immer zwei verträgliche Angebote, keine unlösbaren Bosspaare, gleiche Auswahl bei gleichem Seed. Ziel in Sektor 5000 weiter gültig
- **Systemanomalien, Bosse, Direktiven:** jede einzeln
- **Sieg bleibt gewertet**, auch wenn der Endlosmodus danach verloren geht
- **Große Zahlen:** 4000 Zufallspaare, Überlauf, ungültige Eingaben, Vergleich, Speichern

## Beim Testen gefunden und behoben

- Möglicher Fehlzugriff bei einer Anomalie, die während der Abrechnung zerfällt (auch in 0.5.1)
- Der Startknopf rutschte vor Endlosbossen mit langem Text aus dem Bild
- In manchen Sektoren gab es nur ein Systemangebot statt zwei
- Einzelne Bosse konnten mit einer unlösbaren Zusatzregel zusammenfallen
- Das Schild der Glitchkarten verdeckte den Kartenwert
- Fluchdeck und Nullsektor-Deck waren viel zu stark
- Die Wertung war zwischenzeitlich deutlich langsamer als in 0.5.1

## Bekannte Einschränkungen

- **Nicht auf einem echten Android-Gerät getestet**, auch nicht die Aktualisierung über eine installierte 0.5.1
- Die drei neuen Musikstücke sind technisch geprüft (Länge, Lautheit, Ebenen, Übergänge), aber von keinem Menschen angehört
- Die Phase Infinite Signal ab Sektor 31 erreichte der Bot nur in Einzelfällen. Ihre Regeln sind geprüft, ihr Spielgefühl nicht
- Eine einzelne Wertung rechnet etwas länger als in 0.5.1
- Das Nullsektor-Deck ist auf Neon Nightmare das stärkste Deck
- Protokollchef bleibt eine schwache Karte
- Gleiche Seeds zeigen legendäre Angebote nur bei gleichen Freischaltungen
- Englische Texte wurden nicht von Muttersprachlern gelesen
