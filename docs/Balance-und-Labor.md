# ONEBOUND 0.1.2 · Balance und Testlabor

## Stand und Zuständigkeit

Die Zahlen sind eigene Arbeitsentscheidungen für den Testbuild. Verbindlich sind drei getrennte Helden, kein gemeinsames Wirtschaftskonto und maximal Level 99. Die vier Klassen starten mit unterschiedlichen Lebenspunkten, Angriffswerten, Schlagzeiten, Reichweiten, Verteidigungswerten und kritischen Chancen. Die vollständigen Tabellen stehen in `data/balance.gd` unter JOBS und MOBS, jeweils in der Reihenfolge der Auswahl und der Gegnerkennungen. Aussehen verändert keinen Rechenwert.

## Wachstum und Beute

Mit n = Level − 1 gelten folgende Regeln.

- EP für den nächsten Rang = 48 + 14n + 3n². Jeder Aufstieg füllt LP und MP und gibt einen Fertigkeitspunkt. EP verfallen ab Level 99.
- Für reguläre Gegner gelten nach Herkunftsgebiet die EP-Grenzen 12, 18 und 25. Auf den letzten vier Stufen vor jeder Grenze beträgt die Ausbeute 80, 60, 40 und 20 Prozent, auf ganze Punkte gerundet. Der letzte Sieg gibt genau die noch fehlenden Punkte, falls sonst die Grenze überschritten würde. Danach bleiben Gold, Materialien, Meisterschaft und Beute verfügbar. Der Kampfeffekt zeigt dann Gold. Kō gewährt aktiv bis Level 99 volle 320 EP, beim letzten Aufstieg höchstens die noch fehlenden Punkte.
- LP = Klassenbasis + 9n. Verteidigung = Klassenbasis + abgerundet(n / 3) + 3 × Rüstungsstufe.
- Angriff = 3 × Waffentyp (0 bis 2) + Klassenbasis + 2n + 3 × Waffenstufe + 2 × Sockelrang + Affix + Meisterschaft. Meisterschaft steigt mit der abgerundeten Quadratwurzel aus Siegen / 50 bis maximal 10 Bonusangriff.
- Trefferchance 95 %. Kritischer Schaden ×1,75. Die vier Klassen unterscheiden sich auch bei Spezialtreffern, siehe `src/field.gd`.
- Pro Sieg gibt es festes Gold und unabhängige Chancen auf Erz, Bücher, Runen und Rüstung. Eine Rüstung schaltet die jeweilige Stufe dauerhaft frei. Bei Rüstungsfunden wird zusätzlich der beste bisherige Angriffszusatz aus gleichverteilten Würfen von 1 bis 3 behalten. Kō garantiert ein Buch, eine Rune und die höchste Rüstung (interner Index 2, im Labor Rüstung III). Ein Sammlungseintrag pro Gegnertyp zählt die Siege.
- Bei Waffenstufe p kostet ein Versuch 10 × (p + 1) Gold und 1 + abgerundet(p / 2) Erz. Chancen ab +0 betragen 100, 100, 95, 85, 75, 65, 55, 45 und 35 Prozent. Nach drei Fehlschlägen gelingt der nächste reguläre Versuch garantiert. Fehlschläge verbrauchen die Kosten und erhalten die Stufe. Bei +9 ändern sich weder Material noch Gold.

## Speicherung

`src/slot_store.gd` prüft die Platzkennung und eine SHA-256-Prüfsumme eines binären Datenumschlags ohne Objektdeserialisierung. Für Platz 1 bis 3 entstehen jeweils `user://onebound_N.sav` und eine gleich aktuelle Reserve `.bak`. Jeder Schreibvorgang legt eine temporäre Datei an, schließt und validiert sie und benennt sie im selben Verzeichnis um. Bei beschädigter Hauptdatei springt die Reserve ein. Die Reserve dient der Fehlerkorrektur, sie bietet keine Versionshistorie. Die Prüfsumme schützt vor zufälliger Korruption. Eine manuelle Manipulation mit neu berechneter Prüfsumme ist möglich. Version 1 des neuen Datenumschlags migriert coins zu gold und ergänzt fehlende Felder. Für die separate ältere M1-App besteht kein Import.

`resume` liest beim Einlösen den zuletzt gespeicherten Stand erneut ein und veröffentlicht Ertrag und neuen Zeitstempel gemeinsam. Ein veralteter zweiter Aufruf kann dieselbe Zeitspanne dadurch nicht nochmals einlösen. Negative Zeitabstände erzielen keinen Ertrag. Die höchste gespeicherte Uhrzeit bleibt bestehen. Ein absichtlich vorgestelltes Gerät lässt sich rein lokal nicht zuverlässig erkennen.

## Offline-Simulation

Auto-Kampf muss in einem Kampfgebiet aktiv sein. Die Zeitgrenze beträgt 72 Stunden, die Effizienz 85 Prozent. Simulationen unter fünf Sekunden entfallen. Die Begegnungen wechseln zwischen den zwei regulären Gegnern des aktuellen Gebiets. Bei Priorität für geringe LP wird der schwächere gewählt. Bosse und Kartenwechsel sind ausgeschlossen.

`src/offline.gd` schätzt Schaden mit Angriff × Trefferchance × (1 + 0,75 × kritische Chance). Eine verfügbare Spezialaktion kostet 20 MP, hat vier Sekunden Abklingzeit und reduziert die erwartete Schlagzahl um 1 + 0,15 × Fertigkeitsrang. Regeneration pro Sekunde beträgt vier MP. Ein Zyklus dauert mindestens die halbe Respawnzeit, sonst 0,95 Sekunden Weg plus Schlagzahl × Schlagzeit. Der Reichweitenvorteil verringert die Exposition um die Differenz in Pixeln geteilt durch 70. Jeder Gegentreffer verursacht mindestens einen LP Verlust. Ein Trank heilt 45 Prozent der maximalen LP an der gewählten Schwelle. Vor einem tödlichen Kampf endet die Abrechnung. Im Nahkampf löst ein notwendiger Folgeschlag mindestens einen gegnerischen Angriff aus. Erst an der EP-Grenze werden sichere Einzelschläge paarweise zusammengefasst, alle Beutewürfe bleiben einzeln. Für diese Gruppen wird Mana gespart.

Die Simulation ist eine Näherung. Flächenwirkung, Sonderheilung, Verlangsamungen und konkrete Plattformwege werden nicht bildgenau simuliert. Der Bericht verwendet tatsächlich gutgeschriebene EP. Bei einer sicheren 72-Stunden-Probe in Gebiet 1 erreichte der Windläufer mit 137.662 Siegen genau Level 12 und 2.453 Gesamt-EP. **Balance-Risiko** Mit 481.817 Gold und 39.223 Erz genügt die Ausbeute für sehr viele Waffen. Die Wirtschaft benötigt vor Veröffentlichung weitere Tests und sinnvolle Verwendungen für überschüssige Materialien.

## Labor bedienen

Unter Figur die Klasse wechseln, Stufen verändern, Heilung testen oder einen Tod auslösen. Unter Schmiede zuerst Vorrat + Waffen. Direkte Auswahl setzt +0 bis +9 ohne Kosten und löscht den Fehlerzähler. Erzwungene Versuche verwenden den normalen Preis. Für den Pechschutz +8 wählen, dreimal Fehler erzwingen und dann regulär schmieden. Bei +9 erneut versuchen und den unveränderten Kontostand prüfen.

Welt bietet Gebietswechsel, Queststufen, Siegzähler, einzelne Gegner und den Boss. Zeit & Tests bietet Zeitlupe bis achtfache Geschwindigkeit, manuelle Offline-Zeiträume, Tränke, Auto-Kampf und eine temporäre Kopie der Figur. Für die Zeitprobe ein Kampfgebiet wählen und Auto-Kampf einschalten. Die Testkopie umfasst Heldendaten und Inventar. Beim Wiederherstellen starten Gegner und Position im Gebiet neu. Labor verlassen lädt den ursprünglichen Spielstand über das Hauptmenü des Labors. Die Laborfunktionen selbst rufen keine Speicherfunktion auf.

## Wiederholbare Tests

- `godot --headless -s tests/model_test.gd` prüft 69 Bedingungen einschließlich Reserve, Migration, Platztrennung, Offline-Doppeleinlösung, Zeitgrenze, Bossbeute, Levelgrenze und Schmiede.
- `godot --headless -s tests/admin_test.gd` prüft 127 Bedingungen einschließlich Schaltflächengeometrie, Seiten, Gegnerwahl, Testkopie und Schmiede. Der Test verwendet eine simulierte Oberfläche mit echter Spiellogik. Er ersetzt keinen Touchtest auf einem Gerät.

Beide Testläufe unter Godot 4.8 auf Linux bestanden am 17.12.2026. Die gemessene 72-Stunden-Simulation im Modelltest brauchte in einem Lauf 52 ms. Der Messwert gilt nur für die Testumgebung.
