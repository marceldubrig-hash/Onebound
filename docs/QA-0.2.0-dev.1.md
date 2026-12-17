# ONEBOUND 0.2.0-dev.1 — A + erster spielbarer Teil von B und C
Basis: development/0.2.0, 23d3f122861f30204663f720704a87cfde71d48f. Verbindlich: privater Drive-Master v1.0; die dort bestätigten 1–50 Entscheidungen sind Zielvorgaben, keine Build-Merkmale.

- **A:** V1/V2 bleiben lesbar, V3 prüft Revision und Prüfsumme, erhält ein separates Legacy-Archiv und verhindert unbeabsichtigtes Überschreiben neuerer / beschädigter Slots. Speicherung bis 105 geprüft; XP-Kurve unverändert. Kein Eingriff in Spielstände auf Geräten.
- **B:** Quellen in Sternmine und Aprikosenhain anwählen. Werkzeug wird während der Ernte gezeichnet. Zyklus wiederholt sich automatisch; das goldene Zeitfenster belohnt einen optionalen Tipp. Berufsbuch zeigt getrennte EP, Rang und Punkte für Tempo bzw. Ertrag. Mine behält die bestehende Sternsplitterlogik. Holz ist Material im eigenen Slot. Werkzeugsockel, Runen, Qualitäts- und Aufwertungssystem sind noch offen; keine Aussage über Offline-Sammeln.
- **C:** Beute erscheint im Spielfeld und wird einmalig verbucht. Bestiarium zeigt sieben Gegner, tatsächliche protokollierte Drops, Chancen und Forschungsrang. Frühere Todes-/Dropdetails werden nicht rückwirkend erfunden. Mutationen, Lore, Spezialaufträge und dauerhaft wirksame Forschungsboni sind noch nicht umgesetzt.
- **Admin:** Der neue Tab Berufe öffnet Test-Sammelstellen und Bestiarium, vergibt Talentpunkte oder löst echte Beispielbeute auf der getrennten Kopie aus. Keine Testszenarien überschreiben den eigentlichen Slot.
- **Android:** Diese QA-Linie verwendet eine getrennte App-ID, solange der Signaturschlüssel des Originals nicht nachweislich vorliegt. Die normale 0.1.2-App nicht deinstallieren. Android-Prozesskill und Faltwechsel sind nicht als Hardware-getestet zu werten.
- **Nächster Schritt:** Altbestand sicher kopieren und prüfen, B/C schließen, dann D (Angeln und dynamische Audio-Übergänge). E–J sind weitere Entwicklungsmeilensteine, nicht Feinschliff.

## Gemessen – 17.12.2026
Godot 4.8.stable Linux, isolierte Testspielstände. Import ohne Skriptfehler. Modell 69/69, Spielfeld 39/39, Admin 132/132, Routen 33/33; 12 FX-Callbacks. Save V3 11/11, Berufe 17/17, Bestiarium ohne Fehlschläge, integrierter Sammelpfad 20/20. Der integrierte Test startet die echte Hauptszene, prüft Arbeitsweg, Auszahlungen, Bonus, Unterbrechung, Laden, leeren Zweitslot und die Rückkehr aus dem Admin-Labor. UI-Eingaben im Test über dieselben Aktionen wie der echte Build. Keine eigene grafische Linux-Abnahme dieses Builds und kein echtes Fold7.

## APK
Build-Datum 17.12.2026, 0.2.0-dev.1-qa (Code 4), ARM64, min. API 24, Ziel API 36. APK-V2/V3, 16-KiB-Zip-Ausrichtung, Paket/ABI geprüft. Keine Installation ausgeführt. Spielrelevanter Quellstand: 86f89043001e7efd46bf991f0c61b5df6cbc4d80. Die APK ist neben 0.1.2 installierbar und startet mit eigenen Slots; sie migriert nicht über Paketgrenzen. SHA-256: dced91ce069b9e7e54be1aeb1b4db204e646b16d0842cc412b958bafe189f7ab.
