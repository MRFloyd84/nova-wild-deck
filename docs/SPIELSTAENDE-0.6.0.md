# Spielstände und Seeds in 0.6.0

## Fortschritt

| Inhalt | Verhalten |
|---|---|
| Statistik, Rangliste, Freischaltungen, Kodex, Training, Einstellungen | Bleiben erhalten |
| Datei-Format | Version 6. Vor der ersten Änderung legt das Spiel eine unveränderte Kopie der alten Dateien an (`*.v5`), die nie überschrieben wird |
| Schreiben | Wie bisher erst in eine Temp-Datei, gegenlesen, dann umbenennen. Die vorige Fassung bleibt als Sicherung |

## Laufende Durchläufe

- Ein Durchlauf aus 0.5.x wird nach seinen Regeln zu Ende gespielt: keine Legendären, keine neuen Synergien
- Wer ihn gewinnt und den Endlosmodus wählt, spielt dort den neuen
- Wer schon im alten Endlosmodus ist, behält diesen bis zum Ende
- Neue Durchläufe nutzen alles

## Prüfung

Drei echte Spielstände aus 0.5.1 (Runde, Shop, Boss) wurden geladen und 40 Schritte weitergespielt. Der komplette Zustand ist danach gleich dem Ergebnis, das 0.5.1 selbst liefert. Dazu ein Fortschritts-Stand mit Sieg, Rangliste, Freischaltung und Einstellungen. Die älteren Prüfungen für 0.4.1 laufen weiter mit.

## Seeds

- Bosse, normale Shop-Angebote, Module und Wege erscheinen bei gleichem Seed in derselben Folge wie in 0.5.1
- Neu dazu kommen legendäre Angebote aus einem eigenen Zufallsstrom. Sie hängen davon ab, welche Legendären freigeschaltet sind. Ein Seed ist also zwischen zwei Spielern nur dann ganz gleich, wenn beide dieselben Freischaltungen haben
- Der Endlosmodus eines Seeds ist nicht mit 0.5.1 vergleichbar
- Vorschau, Assistent, Menüs und Analyse verbrauchen keinen Zufall

## Zurück zu 0.5.1

Android erlaubt keine ältere Version über einer neueren. Wer zurück möchte, exportiert vorher eine Sicherung; ein Stand aus 0.6.0 wird von 0.5.1 nicht unterstützt.
