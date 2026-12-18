# ONEBOUND · QA 18 · 18.12.2026

## Playtest

Windbruch ist das elfte Gebiet und hat ID 10. Das Osttor am Harzkamm führt dorthin. Die Rückkehr bleibt auch nach Verlust des Berufslevels möglich. Drei Leitern, eine bewegte Windmühle, Wimpel, Wetterfund, Musik und eigene Gegner ergänzen den Weg. Der Zapfenkauz hinterlässt mit 5 Prozent, der Sturmwimpel mit 9 Prozent eine Sturmfeder. Sechs Sturmfedern und vier Baumharz ergeben ein Technikbuch im Beutel. Arbeitswerte bis zur langfristigen Balanceprüfung.

Im Spiel öffnet Admin → Welt → Windbruch-Test eine vorbereitete Kopie mit Auto-Kampf. Über Test → Labor verlassen kehrt die Figur zum gespeicherten Stand zurück. Für den normalen Spielstand gilt Format 11. Die Migration archiviert ältere Formate beim Schreiben. Neue Gegner belegen die zusätzlichen Stellen 9 und 10. Frühere Bestiariumswerte und rare Beute bleiben erhalten. Die Archivierung ist kein automatischer Rückweg zu älteren App-Versionen.

## Godot 4.8 stable 6b1d9928d unter Linux headless

27 Testsuiten sowie play und lifecycle erfolgreich. 1920 Prüfungen im neuen Gebiet einschließlich Touchflächen, vorbereiteter Testfigur, Buchrezept, Ressourcenmangel, Laborisolation, Zugang, Rückweg, Offline-Beute, mehrstelligen Kennungen, Bestiarium und Slots. Weitere Ergebnisse umfassen 28 Speicherprüfungen, 356 Offline-, 405 Admin-, 504 Bestiariums-, 744 Reise- und 184 Himmelsprüfungen. Logische Fenster 711×320, 640×577 und 640×594.

Das exportierte Godot-Paket startete mit der Versionskennung 0.2.0-qa.18 und lud im Labor sechs Gegner. Rückkehr zu Gebiet 0 und Level 1 sowie reguläres Beenden über finish() verliefen ohne Warnung. Beim künstlichen Abbruch über --quit-after blieben im Linux-Test sieben Audio-Objekte bis zum Prozessende referenziert. Dies bei der Android-Lebenszyklusprüfung berücksichtigen.

## Android-Paket für den Playtest

ARM64, com.onebound.arena, Code 21, 29 909 484 Bytes. Godot-Android-Pack mit lokalem QA-Container. 82 Einträge im Spielpaket anhand der Größen und Prüfsummen validiert. APK-Signatur V2 mit OpenSSL, Digest, ZIP-CRC, Dateiausrichtung, ARM64-Bibliothek, Manifestkennung, Versionscode und fehlende Internetberechtigung geprüft. Signaturzertifikat und Paketkennung stimmen mit der lokalen dev.9 (Code 12) überein. classes.dex, native Bibliotheken und Startparameter sind bytegleich mit dev.9.

SHA-256 `49566f58d2a0078a0372ccad26ef871f177808c89bc8816916eabe829a88e883`

Die APK ist als Testversion bereitgestellt. Installation, Upgrade, Falten, Ton, GPU, Wärme und Akku auf einem physischen Fold7 sind offen. Keine technische Gesamtabnahme.
