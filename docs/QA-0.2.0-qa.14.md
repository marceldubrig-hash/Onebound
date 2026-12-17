# ONEBOUND · QA 14 · 17.12.2026

## Schilfbogen

Die achte Karte liegt östlich der Weidenfurt. Sie nutzt die Wasserpalette mit drei bewachsenen Steinbögen, Schilf im Wind, Lichtpunkten, einem erhöhten Weg, drei Leitern und einem eigenen Musikmotiv. Der Weg zurück zur Furt ist auch bei gesunkener Fischereistufe offen. Für die Abzweigung vom Bambuspfad gilt weiterhin Fischerei 2.

Kō behält ID 6. Halmhüpfer und Dochtmotte belegen 7 und 8. Das EP-Limit beider Arten liegt bei 16. Der aktive und der Offline-Kampf buchen Schilfseide über dieselbe Beutelogik. Nach der Fischzählung kann Frau Rei aus 24 Schilfseide ein Siegel weben. Die bestehenden Schmiederegeln bleiben erhalten. Im Labor gibt es Direktreise, beide Spawns und eine vorbereitete Webprobe.

## Messung und vorläufige Balance

Linux headless, Godot 4.8 stable 6b1d9928d. Frischer Windläufer auf Stufe 100, Auto an, normale Priorität, 259200 Sekunden Abwesenheit, Zufallsstartwerte 341 bis 343. Die Zeiten messen nur den Modellaufruf auf dem Entwicklungsrechner. Der Vergleich dient der Prüfung großer Mengen und bildet keine normale Figur bei der ersten Ankunft ab.

| Ort | Siege je Lauf | Seide | Dauer in ms |
|---|---:|---|---|
| Nebelsteg | 115957 | 0 / 0 / 0 | 79,1 / 88,7 / 85,4 |
| Schilfbogen | 122400 | 254 / 235 / 223 | 81,6 / 88,8 / 95,3 |

Mit zunächst 8 und 16 Prozent Fundchance entstanden bei Startwert 341 insgesamt 14728 Seidenfäden für 613 Siegel. Mit 0,1 Prozent beim Halmhüpfer und 0,3 Prozent bei der Dochtmotte reichen die drei Fänge für 10, 9 und 9 Siegel. Die endgültige Abstimmung mit der Schmiede bleibt offen.

## Sicherung und Regression

Format 8 archiviert v7 vor dem Schreiben. Der Test übernimmt sieben alte Zähler inklusive 77 Kō-Siegen, ergänzt zwei Nullen, speichert im Schilfbogen und vergleicht das Archiv bytegenau. Es gibt keine nachträgliche Beutegutschrift.

22 Testsuiten sowie play und lifecycle. Schilfbogen 469 Prüfungen inklusive beider Laufrichtungen, Auto-Kampf, 72-Stunden-Ertrag, Beutestatistik, Kosten, Laborkopie und Slot-Isolation. Karten- und Bestiariumsflächen in 711×320, 640×577 und 640×594. Offline 269, Migration 21, Himmel 148. Die Tests prüfen Logik und Geometrie. Sichtprüfung auf dem Gerät bleibt offen.

## Internes Android-Paket

ARM64, com.onebound.arena, Code 17, 29 888 858 Bytes. Godot-Android-Pack mit lokalem QA-Container. OpenSSL-V2-Signatur, Digest, ZIP-CRC, Dateiausrichtung, ARM64-Bibliothek, Manifestkennung, Versionscode, fehlende Internetberechtigung und passendes Zertifikat zur lokalen dev.9 geprüft.

SHA-256 `ebdd697275e6269763721f07af717139c5aa672b75b9adacc136aca9948b6b20`

Keine Installation oder Freigabe. Displaywechsel, Update auf dem Fold7, GPU, Ton, Wärme und Akku ausstehend.
