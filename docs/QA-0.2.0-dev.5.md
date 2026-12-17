# ONEBOUND 0.2.0-dev.5 · Beutel und Ausrüstung

17.12.2026 · Basis a24681f · APK ONEBOUND-0.2.0-dev.5-QA.apk · 29 795 103 Bytes · ARM64 · com.onebound.pond3 · Versionscode 8

SHA-256 `bfe0c771af36ba465a2a6ded51bc1562ab8f93779db418392949e7e85fdbaa00`

## Update
Die hier ausgegebene dev.4 kann direkt aktualisiert werden. Anwendung „ONEBOUND Teich“ behalten. Bei einer Signaturwarnung die alte App nicht deinstallieren. Android kann durch Deinstallation die lokalen Spielstände löschen. Andere Paket-IDs haben separate Daten. Kein getesteter Rückweg zu dev.4.

## Was aus dem alten Spielstand wird
- Vor dem ersten erfolgreichen Wechsel von Speicherformat 3 auf 4 wird die jüngste gültige Kopie des jeweiligen Slots separat als onebound_N.sav.v3 archiviert. Das Archiv bleibt beim erneuten Speichern erhalten. Die bestehenden .legacy- und .bak-Dateien behalten ihre bisherigen Funktionen.
- Die bisher gemeinsame Verbesserungsstufe und die eingesetzten Runen wechseln einmalig zur zuletzt ausgerüsteten Waffe. Andere freigeschaltete Waffen starten bei +0 mit freien Sockeln. Der frühere höchste Bonus bleibt als bestehender Bonus der Figur erhalten. Neue Ausrüstungsboni gelten beim Tragen.
- gear speichert Objekte mit laufender Nummer, worn verweist auf angelegte Stücke. Die Felder weapon, armor, rune und plus bleiben für die Kampf- und Grafikmodule erhalten. Identische unveränderte Beutestücke werden je Ort und Wertesatz gestapelt. Das Lager gehört nur dem aktuellen Slot.

## Spielprobe
1. Im Beutel nach Name, Seltenheit oder Platz suchen. Oben zwischen Sortierung nach Art, Seltenheit und neuesten Einträgen wechseln. Der Stern markiert Favoriten. Unter dem Raster stehen Gold und Gesamtwerte.
2. Waffen, Rüstung, Helm, Schuhe, Handschuhe, Amulett und Umhang können getragen werden. Die Vorschau zeigt den Unterschied zum ausgerüsteten Teil, in Grün und Rot sowie mit Vorzeichen. Kernplätze für Waffe und Rüstung bleiben immer besetzt.
3. Über Vorräte Runen einsetzen, Tränke trinken oder Bücher lesen. Weiterhin benötigt die Technik Punkte. Lagern verschiebt einen ganzen Stapel. Material im Lager zählt erst nach dem Entnehmen wieder als verfügbar. Angelegte oder gesperrte Teile lassen sich nicht einlagern. Sperren schützt die Waffe vor Schmieden und Sockeln. Favoriten sind eine Markierung ohne Sperre.
4. Über Admin → Schmiede → Vorrat + Waffen alle sechs Seltenheiten in der Testkopie freischalten. Mit Testfigur spielen und den Beutel öffnen. Im Labor bleibt der Originalslot unangetastet.

## Balance und Grenzen
Gegner vergeben über ihren bisherigen Ausrüstungswurf Rüstung, Helme, Schuhe, Handschuhe und Schmuck. Die erste fehlende Rüstungsfamilie hat Vorrang. Die Verteilung je Ausrüstungswurf ist vorläufig. Mythisch liegt bei 2 von 10 000, legendär bei 40 von 10 000. Kō gibt mindestens selten. Die drei Waffenfamilien je Klasse bleiben einzeln herstellbar bzw. verfügbar. Es gibt keine beliebige Zahl gleicher Waffen. Die neuen Werte für hergestellte Waffen und Beute sind Testwerte. Aufwertung und Sockel betreffen Waffen und die getrennte Werkbank. Eine eigene Aufwertung der Kleidung, Setboni, Runenwörter und Meisterhandwerk sind offen.

## Prüfung
17 Godot-4.8-Läufe ohne Fenster bestanden, davon 237 Einzelprüfungen in tests/inventory_test.gd. Enthalten sind Slot- und Laborschutz, Archiv, Wechsel, Bruch und Ersatz, Werkzeuge, 20 000 simulierte Ausrüstungsfunde, Stapel, Sperren, Suche, Favoriten, Lager, Klickziele und Überlappungen bei 711×320 und 640×594 logischen Einheiten. Menüpfad und Lebenszyklus erfolgreich. Zusätzlich drei synthetische Figuren mit den extrahierten dev.4-Ressourcen geschrieben und mit den extrahierten dev.5-Ressourcen zweimal geladen und gesichert. Archivbytes, Waffenwerte, Runen, Inventar, Werkzeuge, Attribute, Fangbuch und Bestiarium geprüft.

Godot Android-Ressourcen mit --export-pack erstellt. ARM64-Laufzeit wie in dev.4 aus eigener 0.1.2-APK wiederverwendet. V2-Signatur mit OpenSSL und APK-Inhaltsdigest geprüft. CRC, 16-KiB-ZIP-Ausrichtung, Paket-ID, Versionscode 7 → 8 und exakt gleiches Signaturzertifikat wie dev.4 geprüft. Kein physischer Android-Installationstest, keine visuelle Abnahme, keine Prüfung der Bildschirmtastatur oder realer Faltwechsel.
