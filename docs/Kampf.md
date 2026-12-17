# Bewegung und Kampf • Build 0.1.2

## So spielt sich der Abschnitt

Auf den Boden oder die erhöhte Brücke tippen, um dorthin zu laufen. Ein Tipp auf einen Gegner löst Anreise und Folgeangriffe aus. Ein Tipp auf freien Boden bricht die Angriffsserie ab. Bei aktivem Auto-Kampf sucht die Figur nach dem Lauf selbst wieder ein Ziel. Die Spezialtechnik ohne ausgewähltes Ziel wählt den nächsten erreichbaren Gegner aus. Auch Kō kann dabei gewählt werden, da der Tastendruck ein manueller Befehl ist.

Kō lädt seinen Schlag 0,95 Sekunden auf. Die roten Markierungen am Boden laufen zur Mitte. Beim Einschlag schützt ein aktiver Block, ein Sprung oder ein Abstand über 102 Pixel. Der Block hält 0,75 Sekunden und ist nach 1,4 Sekunden erneut verfügbar. Ein sehr früher Block läuft vor dem Einschlag aus. Der Wächter erscheint in Gebiet 3, solange er in diesem Spielstand noch unbesiegt ist. Weitere Kämpfe starten über die Karte im Schrein oder das Labor.

## Technische Festlegungen

Diese Werte dienen dem ersten Spieltest. Gleichgewicht und Schwierigkeit sind noch offen.

- Der Fußpunkt bewegt sich zwischen x = 12 und 1088 mit 126 px/s. Zwei Oberflächen auf y = 0 und −68 sind über eine oder zwei Leitern verbunden. Die obere Plattform reicht im Dorf von 340 bis 660, am Nebelsteg von 212 bis 788. Beim Höhenwechsel wählt die Figur einen kürzesten Leiterweg mit 81 px/s. Sprünge erfolgen auf Tastendruck. Beim Fallen fängt die erste gekreuzte Oberfläche den Fußpunkt ab. Die Berechnung nutzt eigene Kollisionslogik und Simulationsschritte bis 1/60 s.
- In den drei Kampfgebieten variiert die Verteilung der Gegner. Das Grundgerüst der Plattformen ist gleich. Die Navigation ist auf diese Geometrie ausgelegt. Für Lücken oder freie Plattformketten muss sie erweitert werden.
- Ein Schlag dauert 0,45 Sekunden. Bei 0,23 Sekunden prüft das Spiel die Position des noch lebenden Ziels. Nur auf gleicher Ebene und innerhalb der Reichweite erfolgt der Treffer. Sprung, Block und neuer Laufbefehl können einen noch nicht ausgeführten Schlag abbrechen. Die Ausgabe von MP erfolgt bereits beim Start der Technik.
- Ein Standardangriff trifft mit 95 % Wahrscheinlichkeit. Der Erwartungswert vor Rundung beträgt Angriff × 0,95 × (1 + 0,75 × Kritchance). Ein kritischer Treffer verursacht das 1,75-Fache. Spezialtechniken im gültigen Zielbereich treffen sicher, kosten 20 MP, laden vier Sekunden und verursachen Angriff × (2 + 0,15 × Fertigkeitsrang) vor weiteren Multiplikatoren. Pro Sekunde regenerieren vier MP bis höchstens 100.
- Eisenwacht trifft bei der Technik zusätzlich Gegner bis 68 px um die Figur. Windläufer erhält den Faktor 1,35 auf ein Einzelziel. Siegelweber trifft zusätzlich Gegner bis 100 px um das Hauptziel und senkt das Bewegungstempo für 2,4 Sekunden auf 35 %. Laternenhüter hat denselben Wirkbereich und heilt einmalig 13 % der maximalen LP.
- Eingehender Schaden beträgt mindestens 1, sonst Angriff minus Verteidigung. Kō verdoppelt seinen Angriff vor dem Abzug. Ein Trank füllt 45 % der maximalen LP auf. Nach 1,2 Sekunden Todesanimation folgt die Wiederkehr mit vollen LP und MP und 2,5 Sekunden Schutz.
- Die Parameter für Gegner und Klassen liegen in `data/balance.gd`, Gruppen und Technikmultiplikatoren in `data/encounters.gd`. `src/path.gd` löst die Wege, `src/field.gd` verwaltet Ziele und Aktionen, `src/battle_fx.gd` zeichnet Projektil und Warnung. Die Offline-Berechnung nutzt einen eigenen Näherungswert und simuliert keine einzelnen Bewegungsbilder.

## Ausgeführte Tests

Godot 4.8, Linux, headless. Aufruf im Projektverzeichnis.

- `godot --headless --script tests/field_test.gd` prüfte 37 Bedingungen erfolgreich. Unter anderem Aufstieg und Abstieg, Richtungswechsel auf der Leiter, Sprung durch die Plattform, Trefferzeitpunkt, Verlassen der Reichweite, vier Klassen, Auto-Kampf, Bosspriorität, Trank, Tod, Wiederkehr und 4 × 1.200 zufällig variierte Eingabeschritte mit anschließendem Rückweg.
- `godot --headless --script tests/fx_test.gd` führte zwölf Zeichenaufrufe ohne gemeldeten Skriptfehler aus. Das prüft ausschließlich die Aufrufbarkeit im Zeichenkontext. Die sichtbare Darstellung ist separat zu bewerten.
