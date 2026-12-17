# ONEBOUND Kampf · 0.2.0-dev.8 QA

17. Dezember 2026 · com.onebound.arena · Versionscode 11

**Dev.7 installiert lassen.** Der bisherige Schlüssel stand nach dem Umgebungswechsel nicht zur Verfügung. Die neue Test-App verwendet ein eigenes Paket und Zertifikat. Sie startet mit leeren Plätzen und kann den privaten Speicher der alten App nicht lesen. Es gibt keinen automatischen Transfer zwischen beiden Installationen.

## Spielen

Im Beutel unter Fähigkeiten oben eine Technik und unten ihren Platz wählen. Ist die Technik bereits aktiv, tauschen die beiden Plätze. Die sechs Symbole unten im Kampf zeigen MP oder verbleibende Sekunden. Der grüne Punkt kennzeichnet die automatische Nutzung. Gold und Erz sind während des Kampfes im Beutel zu sehen.

Alle vier Klassen können für den Test sofort zwölf Techniken einschließlich einer Ultimate verwenden. Die Varianten teilen sich Grundmechaniken. Eisenwacht verstärkt Schutz, Windläufer Einzelschaden, Siegelweber Flächenmagie und Laternenhüter Heilung. Die Techniken verwenden eigene Symbole, gemeinsame Effektfamilien und die bestehenden Klassenanimationen.

Technikbücher liefern Punkte für den gemeinsamen Rang. Ab Rang 1 wirkt eine Klassenpassive. Treffer mit Fähigkeiten zählen pro Technik und Klasse. Nach 25, 120, 500 und 2000 erfolgreichen Einsätzen steigt der Rang bis zum perfekten Meister. Jeder Aufstieg erhöht die Stärke um 7 Prozentpunkte. Alle Balancewerte sind vorläufig.

Unter Menü → Automatisierung beide Schalter aktivieren. Pro Technik gibt es manuelle Nutzung, intelligente Auswahl, immer, nur Boss, unter 45 % LP und Gruppe. Gleichrangige Aktionen folgen der Reihenfolge von links nach rechts. Offline wird höchstens eine Technik pro gewöhnlichem Gegner simuliert. Offline gibt es keine Bosskämpfe und keine Meisterschaftspunkte.

## Tests

18 Testsuiten sowie Lebenszyklus und Spieldurchlauf bestanden unter Godot 4.8 headless. 2503 Prüfungen in der neuen Suite umfassen alle 48 Klassenvarianten, Kosten, Abklingzeiten, Heilung, Schutz, Flächentreffer, Regeln, Tausch, Speichern und Trefferflächen bei 711 × 320, 640 × 577 und 640 × 594 mit zwei Randabständen. Zwei anfangs fehlgeschlagene Tests für Titelmenü und tödlichen ersten Kontakt im Offline-Kampf nach Korrektur erfolgreich wiederholt.

Drei synthetische dev.7-Spielstände im gemeinsamen Testverzeichnis mit den extrahierten APK-Spieldaten von dev.8 geladen, gespeichert und erneut geladen. Geprüft wurden unter anderem Bücher, Technikpunkte, Technikrang, Ausrüstung und Berufswerkzeuge. Das prüft das Dateiformat. Ein Android-Transfer zwischen den Apps wurde damit nicht durchgeführt.

Godot-Android-Pack mit vorhandener ARM64-Vorlage. V2-Signatur, APK-Digest, CRC, Ausrichtung, neuer Paketname und eigenes Zertifikat geprüft. Kein physischer Fold7-Test oder GPU-Sichttest.

SHA-256

`a7815567a1c5c5c7602be7fed8c30bd6d6d3780cf11450abc57a4f4d0941e87d`
