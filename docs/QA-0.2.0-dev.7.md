# ONEBOUND 0.2.0-dev.7 · Android QA

17. Dezember 2026 · com.onebound.pond3 · Versionscode 10

Die signierte Drive-APK über dev.6 installieren. Bei einem Konflikt die bestehende Installation behalten. Der GitHub-Workflow verwendet einen temporären Schlüssel.

## Handwerk bei Bao

Im Beutel ein Teil wählen und Schmiede öffnen. Die Pfeile wechseln angelegte Gegenstände. Unter Waffen bleiben die beiden bisherigen Herstellungswege erhalten. Sperren und Lager schützen Gegenstände vor Bearbeitung. Ein neuer Hammer mit Funken und ein kurzer Klang begleiten erfolgreiche Versuche.

- Veredeln erhöht Kleidung je Stufe um einen Verteidigungspunkt. Es gilt dieselbe Risikotabelle wie für Waffen. Ohne Schutz ist ab +4 eine zweite Bestätigung nötig. Von +8 auf +9 gelten 5 % Erfolg. Ein Bruch betrifft nur ein Exemplar. Ein zerstörter angelegter Panzer wird durch ein einfaches Reisegewand ersetzt.
- Pro zwei getragene Teile gibt es 12 LP für Reise ab +1, 3 DEF für Jade oder 3 ANG für Sonne. Waffen zählen nicht mit. Die grünen und roten Vergleichswerte im Beutel enthalten den Wechsel des Setbonus.
- Kleidung erhält je Rune 4 LP, Waffen wie bisher 2 ANG. Drei Runen schalten ein Wort frei. Für eine Sternenglut lassen sich Glut (+5 ANG), Flut (+4 DEF) oder Wurzel (+24 LP) auswählen. Ersetzen kostet erneut eine Glut.
- Kō und epische oder höherwertige Ausrüstungsfunde bei normalen Gegnern geben Sternenglut. Unter Rezepte gibt es sechs Einzelstücke zum Herstellen. Die letzten zwei benötigen zwölf Schmiedeversuche. Für das geheime Muster zusätzlich nachts draußen mit Glut die Schmiede besuchen. Nach Entdeckung bleibt es für die Figur verfügbar.
- Zum schnellen Testen unter Admin → Schmiede → Vorrat + Waffen und dann Himmel → Nacht wählen. Mit Testfigur spielen und Bao besuchen. Das Original bleibt separat.

Kosten, Effektstärken und Meistergrenze sind vorläufig. Dies ist der erste Meisterrang mit zwei Rezepten. Weitere Spezialisierungen bleiben offen.

## QA

17 Godot-Testsuiten, Lebenszyklus und Spieldurchlauf im Headless-Modus bestanden. Die neue Suite prüfte 647 Bedingungen einschließlich Trefferflächen in 711 × 320, 640 × 577 und 640 × 594, Stapeltrennung, Bruch, Schutz, Freischaltung, Kosten, Setvergleich, Runenwechsel und Speicherung. Ein beim direkten Öffnen fehlendes Schmiedeziel wurde korrigiert und die betroffene Suite erneut ausgeführt.

Drei synthetische dev.6-Spielstände mit den aus der APK extrahierten Ressourcen erstellt, in dev.7 geladen, gespeichert und erneut geladen. Keine physische Installation auf einem Fold7, kein GPU-Sichttest.

Godot 4.8 Android-Exportpaket mit bisheriger ARM64-Vorlage. V2-Signatur, APK-Digest, CRC, 16-KiB-Ausrichtung der nativen Bibliothek, Paketkennung, Versionscode und identisches Zertifikat gegenüber dev.6 geprüft.

SHA-256 der Drive-APK

`5e96ee14ed99640dd5a16f557086b1bb87509d7f2330a9960e697ddefc254856`
