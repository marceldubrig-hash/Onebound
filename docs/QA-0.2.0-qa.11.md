# Kupferklamm · interner Prüfstand 0.2.0-qa.11

17.12.2026 · Technische Zwischenprüfung ohne Freigabe zur Gesamtabnahme.

## Änderungen gegenüber dem ersten QA-10-Paket

Filtertaschen, Technikrotation, Morgenkupfer und Kupferklamm. Routen über src/routes.gd mit stabilen IDs 0–5. Die bisherige Reihenfolge dient weiterhin der Übersichtskarte. Das obere Tor in der Sternmine ist durch Hineinlaufen erreichbar. Vor dem ersten Besuch kann die Karte die Sperre nicht umgehen. Die Kupferklamm nutzt die Höhlenbeleuchtung der Sternmine mit eigenem Vordergrund, drei Leitern, zwei reicheren Kupferadern und eigener Musik. Sie ist als ruhiger Berufsbereich ohne Kampf angelegt. Eine eigenständige Begegnung und erzählerische Details sind noch offen.

## Daten und Tests

Format 6 erweitert die zulässigen Gebiets-IDs. Ein bestehender v5-Stand wird vor dem ersten Schreiben unter .v5 archiviert. v4 und v3 erhalten eigene Archive. Die Prüfung umfasst synthetische Spielstände, beschädigte Kopien, Slottrennung, Lese- und Schreibpfad, fremde Adern und getrennte Admin-Kopien. Kein automatischer Transfer zwischen unterschiedlichen Android-Paketen.

Reproduktion mit Godot 4.8 stable 6b1d9928d unter Linux nach README. routes prüft unter anderem die Berufsgrenze, das obere Tor, den Rückweg, das Speichern, den Kartenaufruf und die lokale Offline-Ausbeute. sky durchläuft die registrierten Gebiete und vier Wettervorgaben. Logische Fenstergrößen im Gesamtbestand 711 × 320, 640 × 577 und 640 × 594. Keine Aufnahmen einer physischen GPU.

## Android

Godot --headless --export-pack Android und lokales QA-Packverfahren wie in QA-0.2.0-qa.10.md. Paket com.onebound.arena, ARM64, Versionscode 14, 29 862 649 Bytes. V2-Signatur mit OpenSSL und APK-Digest, ZIP-CRC, Dateiausrichtung, ARM64-Bibliothek, Manifestkennung, Versionscode und Übereinstimmung des Zertifikats mit der lokalen dev.9-QA geprüft.

SHA-256 des internen Prüfpakets `9acbee7decc6d9bd8b067a448f8319555d4d6919e0c05cbcfd8e6d17b90ffb91`

Kein Installations- oder Updateversuch auf Hardware. Der lokale Schlüssel liegt außerhalb von GitHub. Kein Nachweis seiner dauerhaften Verfügbarkeit. Der manuelle GitHub-Workflow verwendet einen temporären Schlüssel und einen historischen Dateinamen. Das Paket ist kein Release.
