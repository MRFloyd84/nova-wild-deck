# Tests und Einschränkungen 0.5.1

Durchgeführt am 30.12.2026.

## Tatsächlich ausgeführt

| Prüfung | Ergebnis |
|---|---|
| Regeltests mit allen 2.598.960 Pokerhänden, lokal | 30.743 bestanden, 0 fehlgeschlagen |
| Oberfläche automatisch durchgespielt in 1280×720, 1600×720 und 1280×960 | Je 0 Fehler, 120 Bildschirmfotos |
| Audiotest mit allen 25 Stücken | 88 bestanden, 0 fehlgeschlagen |
| Regeldaten gegen 0.5.0 verglichen | In allen 17 Dateien gleich, nur Texte geändert |
| Spielstand aus 0.5.0 geladen und eine Runde weitergespielt | Zustand vor und nach der Runde gleich wie in 0.5.0, Fortschritt und Einstellungen erhalten |
| APK | Signatur gültig, gleicher Schlüssel wie bisher, Versionscode 501, einzige Berechtigung Vibration |

## Was die neuen Prüfungen abdecken

- **Beschreibungen:** Für jede Anomalie steht jeder Wert, Grundwert, jede Obergrenze und jede Chance im deutschen und englischen Text, additiv und multiplikativ passend zur Regel. Nachteile sind vorhanden, Texte kurz, ohne offene Platzhalter und ohne vage Wörter
- **Aussagen ohne Zahl:** Stichproben wie Supernova, Paritätsprüfer, Kristallabnutzung und Cassette Loop mit der echten Wertung nachgespielt
- **Nichts abgeschnitten:** Detailansichten und Beispiele aller 122 Anomalien sowie aller Verbrauchskarten, dazu alle Aufgaben, in beiden Sprachen und drei Bildformaten vermessen
- **Wertungsanalyse:** über 100 zufällige Hände aus den angezeigten Zeilen nachgerechnet, Ergebnis stimmt mit der Wertung überein, Spielzustand bleibt gleich
- **Aktueller Stand:** Zähler, Wachstum, Resonanz und Abschaltung durch Bosse in Stichproben
- **Synergien:** Unentdeckte geheime werden nicht genannt
- **Training:** alle 34 Aufgaben in beiden Sprachen gelöst. Wo eine falsche Lösung geprüft wurde, zählte sie nicht
- **Labor und Training:** Statistik, Freischaltungen, Rangliste und Spielstand bleiben unverändert

## Beim Testen gefunden und behoben

- Hinweise erschienen als schmaler Streifen am Bildrand
- Absturz beim Anzeigen der Modifikation „Verbrannt“
- Trainingskarten klebten unter der Überschrift
- Synergie-Hinweise nannten Resonanzen, die schon aktiv waren

## Bekannte Einschränkungen

- **Nicht auf einem echten Android-Gerät getestet**, auch nicht die Aktualisierung über eine installierte 0.5.0
- Ob die Texte und das Training für Einsteiger wirklich leicht verständlich sind, hat noch kein Mensch erprobt. Die angestrebten 30 bis 90 Sekunden je Abschnitt sind nicht gemessen
- Englische Texte wurden nicht von Muttersprachlern gelesen
- Die Prüfung „jeder Wert steht im Text“ gilt für Anomalien. Texte von Verbrauchskarten, Decks, Bossen und Ereignissen wurden von Hand mit den Regeln abgeglichen
- Anomalien, die nur Lumen bringen oder nur Regeln ändern, haben kein Rechenbeispiel
- Synergie-Hinweise zeigen höchstens zwei Zusammenhänge, nicht alle möglichen
