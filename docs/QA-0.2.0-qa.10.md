# ONEBOUND · interne QA 0.2.0-qa.10

17.12.2026 · Keine Gesamtabnahme. Kein Nutzertest erforderlich.

## Spielstand und Verkauf

Der erste Schreibvorgang mit einem v4-Spielstand archiviert dessen gültige Ausgangsdatei unter dem Suffix .v4. Version 5 ergänzt optional autosell an einzelnen Stapeln. Alte Spielstände starten ohne Verkaufsregeln. Ältere Clients dürfen v5 nicht überschreiben. Kein Downgrade empfohlen.

Im Beutel Mehrfachwahl öffnen und Stapel antippen. „Diese Seite“ wählt geeignete Einträge. Ein Tabwechsel oder eine neue Suche löscht die Auswahl. „Verkauf …“ berechnet den Erlös nur für ungeänderte Beutestapel bis Selten. „Verkaufen“ lässt jeweils ein Stück übrig. „Auto an“ verkauft ausschließlich neue identische Duplikate, auch beim Offline-Kampf. AU markiert die Regel. Anlegen, Sperren, Favorisieren oder Einlagern deaktiviert sie. Im Labor unter Schmiede → Vorrat liegen Beispiele.

## Prüfumgebung

Godot 4.8 stable 6b1d9928d, Linux, headless. Import und Tests wie README. Zusätzlich 72 Stunden mit gleicher Zufallsfolge mit und ohne Verkäufe simuliert. Goldunterschied gleich Warenwert, identische Siege und Bestiariumszähler. Der erste 72-Stunden-Lauf im Modelltest brauchte 163 ms, kein Android-Benchmark.

## Internes Android-Paket

Godot --headless --export-pack Android mit dem lokalen ARM64-Testcontainer aus 0.1.2 und dem bisherigen QA-Signierverfahren. Prüfschritte mit Python und OpenSSL. Kein regulärer Android-SDK-Export. Der manuelle GitHub-Workflow erzeugt einen temporären Schlüssel und ist kein Updatepfad.

- com.onebound.arena, Versionscode 13, ARM64, 29 851 531 Bytes
- SHA-256 des internen Builds 83e4bd98bfa738cd02498e4876a4dab64afe7faed6d36ebd2d08e6a7e68c3b68
- Zertifikat SHA-256 21d7f9353820572607ebd1e38b6d79d457ebc013c365e4314682b604256c36fc stimmt mit der lokalen dev.9-QA überein.
- V2-Signatur, APK-Digest, ZIP-CRC, Ausrichtung der unkomprimierten Dateien und ARM64-Bibliothek, Manifestkennung und Versionscode geprüft. Keine INTERNET-Berechtigung im Manifest.
- Installation, tatsächliches Update, Fold7-Displays, GPU, Faltwechsel, Hintergrund, Tastatur, Wärme und Akku auf Hardware offen. Keine Schlüssel oder Binärpakete im Repository.
