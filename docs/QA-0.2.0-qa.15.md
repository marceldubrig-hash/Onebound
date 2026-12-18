# ONEBOUND · QA 15 · 18.12.2026

## Zinngewölbe

Karte 9 hat die ID 8. Westlich der Kupferklamm liegen vier Leitern, zwei Mondzinnadern und ein Ofen mit animiertem Feuer und Funken. Das Gewölbe hat ein eigenes Musikmotiv. Bergbau 8 öffnet den Zugang. Der Rückweg bleibt auch nach Verlust der Voraussetzung frei. Kraft 5 reicht für die einfache Ader, Kraft 7 für die doppelte. Die Bronzefassung erhöht die Abbaukraft je Rang um eins. Die drei Ränge kosten jeweils 8/4, 24/12 und 60/30 Einheiten Morgenkupfer/Mondzinn. Die Vorratsansicht und das Lager berücksichtigen jetzt auch Schilfseide.

## Prüfungen

Godot 4.8 stable 6b1d9928d unter Linux headless. 232 Prüfungen im neuen Gebiet. Die Matrix kombiniert Bergbaustufen 7 und 8, Kraft 4 bis 7, eine gebietsfremde Ader und beide Zinnadern. Aktiver und passiver Ertrag wurden bei gleich langer effektiver Arbeit verglichen. Sperren verhindern Material und EP. Geprüft wurden außerdem Rückweg, Wiederladen, Abbruch, alle drei Gussränge, fehlende Materialien, Lager und Laborkopie. Format 9 sichert v8 bytegenau.

Der zusätzliche Test der Ofentaste fand vier Kollisionen mit dem Osttor. Nach Begrenzung der rechten Position sind die Flächen bei 711×320, 640×577 und 640×594 an drei Kamerapositionen mit 8 und 50 Einheiten Rand getrennt.

Bei Bergbau 8, Werkzeugstufe 2 und +4 lieferten 72 und 96 Stunden Abwesenheit identische Spielstände. Die beiden 72-Stunden-Modellaufrufe lagen bei 122 und 53 Mikrosekunden auf dem Entwicklungsrechner. 176256 bzw. 352512 Mondzinn bei voller Dauer sind technische Messwerte. Für Überschüsse nach Rang 3 fehlen noch langfristige Verwendungszwecke und Wirtschaftsbalance.

## Internes Android-Paket

ARM64, com.onebound.arena, Code 18, 29 894 693 Bytes. Godot-Android-Pack mit lokalem QA-Container. Signatur V2 mit OpenSSL, Paketdigest, ZIP-CRC, Dateiausrichtung, ARM64-Bibliothek, Manifestkennung, Versionscode, fehlende Internetberechtigung und passendes Zertifikat zur lokalen dev.9 geprüft.

SHA-256 `068feb2e57fe8a9ba3e2906e1b9ee1ce21e81e09ca3590b1bbcac30a14eaa5b0`

Keine Geräteinstallation. Update, beide Fold7-Displays, Faltwechsel, Audio, Bildrate, Wärme und Akku bleiben offen.
