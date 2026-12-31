# Bestandsanalyse vor 0.6.0

Grundlage: Quellcode und Daten von 0.5.1 sowie 4.800 Simulationen mit genau diesem Stand.

## Wertung

- Die Reihenfolge war bereits fest, stand aber nur als Kommentar im Code. Sie ist jetzt in `docs/ARCHITEKTUR.md` beschrieben
- Wiederholungen je Karte (12) und Ereignisse je Hand (4000) waren schon begrenzt. Kopien reichten schon nur eine Ebene tief
- **Gefundener Fehler, auch in 0.5.1 vorhanden:** Zerfiel eine Anomalie während der Abrechnung, griff die Prüfung auf Resonanzverstärker neben die Liste. Behoben

## Ähnliche Karten

Verglichen wurden Auslöser, Bedingung, Wirkung und Zähler aller 79 Shop-Anomalien. Nur drei Gruppen haben denselben Aufbau:

| Karten | Urteil |
|---|---|
| Grundrauschen, Analog Signal | Gleicher Bonus, Analog Signal verstärkt zusätzlich Retro-Nachbarn. Bleibt |
| Regolith, Freilos | Gleicher Punktebonus, Freilos hat eine Shop-Wirkung. Bleibt |
| Big Bang, Ghost in the Machine | Beide Faktoren, einer fest und teuer, einer spielt Verkauftes nach. Bleibt |

Vier Namen aus der Vorgabe waren schon vergeben: Singularity, The Architect, Time Paradox und Memory Leak. Die neuen Karten heißen deshalb Kollapsar, Bauplan, Zeitbruch und Speicherabbild. Das vorgeschlagene Void Deck gibt es bereits als Leerendeck, neu ist das Nullsektor-Deck mit anderem Prinzip. Mirror und Collector existierten als Bosse, neu sind The Reflection und The Archivist.

## Schwache und starke Karten

Siegquote bei Besitz am Ende, Arcade, 0.6.0, 800 Läufe mit 47,9 % Siegen insgesamt.

| Auffällig schwach | Auffällig stark |
|---|---|
| Protokollchef 14 % (51 Fälle) | Singularität 94 % (31) |
| Nachtseite 22 % (27) | Supernova 88 % (34) |
| Perlschnur 24 % (46) | Disziplin 77 % (92) |
| Moosmond 25 % (12) | Instabiler Kern 77 % (62) |

**Keine bestehende Karte wurde geändert.** Gründe:

- Die Zahlen zeigen einen Zusammenhang, keine Ursache. Einfache Karten bleiben eher in schwachen Durchläufen liegen, wachsende und teure stehen nur in langen
- Alle acht Schwierigkeitsstufen liegen innerhalb der Messunsicherheit bei den Werten von 0.5.1
- Eine Änderung hätte laufende Durchläufe und Seeds betroffen

Protokollchef ist der deutlichste Kandidat für eine spätere Verstärkung.

## Archetypen

Paare, Flush, Full House, Flüche, Zerstörung, Abwechslung, Fusion und Legendäre wurden als eigene Spielweisen simuliert (je rund 110 Läufe auf Arcade): 40 bis 62 % Siege. Paare sind mit 40 % am schwächsten, liegen aber noch im Zielbereich 35 bis 55 %. Sechs neue Synergien verbinden Karten, die thematisch passten, aber nichts miteinander taten.
