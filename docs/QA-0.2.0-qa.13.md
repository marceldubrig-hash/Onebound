# ONEBOUND · QA 13 · 17.12.2026

## Weidenfurt

Gebiet 7 hat die stabile ID 6. Am Bambuspfad ist Fischerei 2 nötig. Nach dem ersten Besuch kann die Figur per Karte zurückkehren. Der Westweg bleibt ohne Berufsprüfung offen. Der Ort hat eigene Weiden mit Windanimation, Stege, Musik und Frau Rei. Die Wasserpalette stammt vom Nebelsteg. Das Labor öffnet den Ort auf der Testkopie.

Weidensilber ersetzt in der Furt 42 % der gewöhnlichen Fänge mit Glanzfliege am Ufer, sonst 14 %. Der Sternwal hat Vorrang. Drei Einträge derselben Art im Fangzähler genügen für zwei Runen je Figur. Die Fische bleiben im Besitz. Das optionale Feld rei speichert die Belohnung. Format 7 archiviert v6 vor dem Überschreiben.

## Prüfung

Godot 4.8 stable 6b1d9928d unter Linux headless. 21 Testsuiten sowie play und lifecycle erfolgreich. Darunter 72 Prüfungen zur Furt, 18 zur Speicherung, 96 zum Offline-Fortschritt, 145 zum Labor, 185 zum Tor und 666 zum Dorf. [Vergleich der Trankschwellen](QA-Windlaeufer.md).

- Mit Seed 451 und vier Ertragstalentstufen wurden 400 Sekunden Abwesenheit mit 340 Sekunden aktivem Angeln ohne Reaktion verglichen. Identischer Spielstand und Zufallsgenerator nach den vollständigen Zyklen. Zuvor lagen Bonusfänge am Anfang des Offline-Zeitraums. Jetzt folgen sie der Besuchsfolge. Ortsfremde Aufträge bleiben ohne Ertrag.
- Der erste Dorftest fand eine Überschneidung zwischen Mios Stand und dem neuen Zugang. Nach Versetzen der Schaltfläche sind die Flächen bei 711×320, 640×577 und 640×594 im Marktszenario getrennt. Dialog, Kauf und Rückreise geprüft.
- Migration v6 auf v7 einschließlich bytegenauer Sicherung, erneutes Laden, einmalige Runenbelohnung, Sperren, Laborausstieg und getrennter Slot geprüft.

## Internes Android-Paket

ARM64, com.onebound.arena, Code 16, 29 881 540 Bytes. Godot-Android-Pack im lokalen QA-Container. V2-Signatur mit OpenSSL, Paketdigest, ZIP-CRC, Dateiausrichtung, ARM64-Bibliothek, Manifestkennung, Versionscode, fehlende Internetberechtigung und Zertifikatsgleichheit mit der lokalen dev.9 geprüft.

SHA-256 `c74b6346b3ffb5f6c0d4fe9e5f99fa655266f29ee797e5237808070229c10fa3`

Installation, Update auf dem Gerät, Fold-Wechsel, visuelle Abnahme, Bildrate, Akku und Wärme sind offen. Keine Freigabe.
