# ONEBOUND Projektbibel 0.4
Marcel Ubrig  /  17. Dezember 2026  /  Android 0.1.2 Admin

## Verbindlicher Rahmen
Ein Held pro Reise. Drei unabhängige Plätze enthalten jeweils Aussehen, Inventar, Aufgaben, besuchte Orte und eigene Zeitstempel. Andere Figuren verleihen keine Vorteile. Das deutsche Spiel läuft offline, bleibt frei von Pay-to-Win und setzt keine bezahlten Dienste voraus. Die aktuelle Vorgabe ersetzt abweichende Entwürfe der Version 0.2. Das ursprüngliche M1-Paket bleibt separat erhalten.

Godot 4 und GDScript tragen das seitlich scrollende Pixel-RPG. Das Galaxy Z Fold7 gibt die beiden Zielformate vor. Level 99 begrenzt das Charakterlevel. Meisterschaften, Ausrüstung, Sammlungen und Berufe sollen langfristig darüber hinaus motivieren.

## Der erste Spielabend
In Aprikosenhain schläft die Frühstücksglocke aus. Yuna bittet um fünf Siege. Wer vom Bambuspfad zurückkehrt, kann bei Bao die erste Waffe härten. Rin verkauft Tränke und öffnet die Werkstatt. Über den Nebelsteg führt der Weg zum Glockenschrein. Dort lädt Kō einen schweren Schlag auf. Wer den roten Warnbereich liest, kann springen oder den Schlag blocken.

## Täuschend harmlos
Die Oberfläche bleibt warm und humorvoll. Eine kleine Glocke erklingt zu früh. Ein Wegstein scheint sich an die Figur zu erinnern. Beide Hinweise sind optional. Später sollen gewöhnliche Regeln wie Respawn und Offline-Zeit eine zweite Lesart erhalten. Die Hauptaufgaben geben dafür keine Lösung vor.

# Held und Kampf
## Entscheidungen für diesen Build
Gesicht, Haut, Frisur, Haarfarbe, Augen und Erscheinungsbild bleiben kosmetisch. Eine Vorschau zeigt die gewählte Kombination. Der Beutel unterscheidet drei sichtbare Rüstungsstufen und drei Waffen je Klasse. Die stärkste gefundene Zusatzwirkung bleibt als Angriffsbonus erhalten.

## Vier Grundklassen
Eisenwacht hält mit Schild und Schwert die Nähe zum Ziel. Der Sonnenhieb trifft Gegner im Umkreis. Windläufer nutzt den schnellen Bogen und konzentriert Pfeilhagel auf ein Ziel. Siegelweber verlangsamt Gruppen mit dem Riss. Laternenhüter trifft mit Sturmlicht mehrere Ziele und heilt sich dabei.

Die vorgeschlagenen Schulen Klingenmeister und Bastion, Schattenklinge und Sturmschütze, Runenklinge und Fluchwirker sowie Geistwächter und Sturmrufer bleiben offen. Langfristig soll derselbe Held die Schule wechseln können. Immer nur eine Spezialisierung wirkt gleichzeitig.

## Wege und Ziele
Ein Tipp auf einen Gegner löst Anreise und Folgeangriffe aus. Auf dem Bambuspfad warten Blattmops und Glutspatz. Am Nebelsteg teilen sich Brückenkrabbe und Nebelkarpfen die Wege. Am Schrein stehen Siegelgeist und Glockenfuchs vor Kō. Nach einem Sieg lässt sich Kō über die Karte im Schrein erneut rufen.

## Spielgefühl
Bei einem Treffer prüft die Simulation nach 0,23 Sekunden erneut Ebene und Entfernung. Auto-Kampf priorisiert Nähe, wenig Leben oder den Boss. Bossvermeidung, Spezialtechnik und Trankschwelle sind einstellbar. Das Inventar sammelt Beute automatisch ein. Die vier Klassen brauchen noch längere Vergleichsläufe bis zum Boss.

# Fortschritt und Testlabor
## Arbeitswerte für die Morgenlande
Mit n gleich Level minus eins benötigt der nächste Aufstieg 48 + 14n + 3n² EP. Normale Gegner geben bis Level 12, 18 oder 25 EP. In den letzten vier Stufen sinkt der Ertrag schrittweise. Kō gewährt bis Level 99 Erfahrung. Die Begrenzung verhindert, dass ein kurzer Aufenthalt in einer frühen Zone die ganze Reise ersetzt.

Automatische Kämpfe werden beim Wiederöffnen für höchstens 72 Stunden mit 85 Prozent Effizienz abgerechnet. Das Modell berücksichtigt Schaden, Reichweite, Laufzeit, Respawn, Treffer, Tränke und Überlebenschance. Es beendet den Lauf vor einem tödlichen Kampf. Unbekannte Gebiete und Bosskämpfe bleiben ausgespart. Gold und Erz brauchen weitere Balancearbeit.

## Schmiede und Berufe
Die Waffe reicht von +0 bis +9. Ein Fehlversuch kostet Gold und Erz, die Stufe bleibt erhalten. Nach drei Fehlschlägen gelingt der nächste reguläre Versuch. Runen erhöhen die Angriffskraft. Bücher geben Technikpunkte. Bergbau, Schmieden und ein passiver Erzauftrag während aktiver Spielzeit bilden den ersten Wirtschaftskreislauf.

## Wiederholbarer Schmiedetest
Im Spiel Admin öffnen und Schmiede wählen. Vorrat + Waffen, +8 wählen und dreimal Fehler erzwingen. Der reguläre Versuch muss jetzt gelingen. Bei +9 muss ein weiterer Versuch ohne Abbuchung enden. Unter Zeit & Tests lässt sich ein Zwischenstand der Testfigur merken. Mit Labor verlassen kehrt der ursprüngliche Held zurück. Die temporäre Kopie überlebt keinen Neustart.

# Weiterentwicklung und Abnahme
## Verbindliche Richtung
Die sechs Regionen tragen vorläufig die Namen Morgenlande, Jadestufen, Aschensteppe, Tal der tausend Glocken, Frostreich und Gebrochene Krone. Nur ein Teil der Morgenlande ist spielbar. Die zweite Region soll das Motiv der zu frühen Glocke aufgreifen. Die Verbindung mit Wiederkehr und Zeit bleibt eine offene Erzählentscheidung.

## Vorgeschlagene Produktion
Holzfällen und Bergbau versorgen den Ausbau. Angeln und Landwirtschaft liefern Zutaten für Kochen und Alchemie. Schmiedekunst und Runenkunde verbessern Ausrüstung. Bestiarium, Erkundung und Tierkunde dokumentieren die Welt. Die Werkstatt verarbeitet Aufträge parallel, ohne eine weitere spielbare Figur zu verlangen.

## Technische Abnahme
Godot 4.8 erzeugte eine signierte ARM64-Debug-APK. Die automatisierten Prüfungen umfassen Modell, Kampf, Navigation und Testlabor. Der Fensterwechsel wurde unter Linux simuliert. Die physische Installation, Faltwechsel, Android-Tastatur, Wärme und Akkulast bleiben offen. Dieser Stand ist eine Testfassung.

## Reihenfolge der nächsten Arbeiten
Zuerst auf dem Fold7 beide Displays und die Rückkehr aus dem Hintergrund prüfen. Danach Gold und Materialverbrauch auswerten, alle vier Klassen bis Kō spielen und weitere Routen mit unterschiedlichen Höhen bauen. Anschließend Ausrüstungsplätze trennen, Werkstattwarteschlangen ergänzen und die zweite Region freigeben. Für fortlaufende Updates ist ein dauerhaft gesicherter privater Signierschlüssel erforderlich.

Die Dateien Balance-und-Labor.md, Kampf.md und Android.md erläutern die konkreten Regeln. Testprotokoll.md trennt die ausgeführten Prüfungen von offenen Aufgaben.

# Immersion und Bedienung
## Verbindliche Regeln
Ein neuer Ort muss über einen Weg in der Spielwelt erreichbar sein. Am Gebietsrand führt die Figur den Übergang beim Hineinlaufen aus. Weder ein NPC-Gespräch noch die Karte darf dafür nötig sein. Ein Tor zeigt die Richtung und den Zielort. Die Ankunft liegt abseits des Auslösers.

Ausrüstung verändert die sichtbare Figur. Symbole, Gegenstandsraster und aktuelle Werte tragen die Hauptinformation. Aktionstöne unterscheiden Handlung und Ergebnis. Insbesondere Schmiedeerfolg, Fehlschlag mit Materialverbrauch und fehlende Voraussetzungen müssen verschieden klingen.

## Umsetzung im Testbuild
Die Sternmine liegt westlich von Aprikosenhain. Im Osten folgen Bambuspfad, Nebelsteg und Glockenschrein. Jeder der drei Kristallfunde liefert beim ersten Abbau einen Sternsplitter. Weitere Splitter gibt es bei jedem dritten Abbau. Bei Bao kosten Jadewaffen drei Erz und drei Splitter. Sonnenwaffen erfordern den Sieg über Kō sowie je sechs Erz und Splitter. Das Schmieden legt die neue Waffe an. Die Familien geben null, drei oder sechs Punkte Angriff. Verbesserungsstufe und Runen bleiben beim Wechsel erhalten.

## Grenzen und Entscheidungen
Die konkreten Materialpreise und die Lage der Mine sind Testentscheidungen. Die optischen Schwellen +3, +6 und +9, drei Waffenfamilien sowie kosmetischer Helm und Umhang sind die erste Ausbaustufe. Das Labor schaltet unter Vorrat + Waffen alle Varianten der aktuellen Klasse frei. Weitergehende Komfortfunktionen werden erst nach Prüfung durch Marcel eingeplant.
