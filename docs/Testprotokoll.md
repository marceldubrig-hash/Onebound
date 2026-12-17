# ONEBOUND 0.1.1 Admin · Testprotokoll
17.12.2026 · Godot 4.8 stable · Linux · OpenGL Compatibility mit Mesa llvmpipe und virtuellem X-Display. Der Audioausgang war simuliert.

## Tatsächlich ausgeführt

| Prüfung | Resultat |
| --- | --- |
| tests/model_test.gd | 69/69. Drei Dateien, Sicherung, Migration, erneute Abrechnung, Uhrsprung, Stufengrenzen, Ressourcen und Beute. |
| tests/field_test.gd | 39/39. Leitern, Landung, Treffer, Abbruch, Boss und 4 × 1.200 Zufallseingaben. Nach der Brückenänderung erkannte ein alter Test die neue Breite nicht. Die Grenzprüfung nutzt jetzt die Kartendaten. Zwei Wege wurden separat ergänzt. |
| tests/admin_test.gd | 127/127. Unter anderem direkte Stufen, erzwungene Ergebnisse, Materialmangel, Gegner und Testkopie. |
| tests/fx_test.gd | 12 Zeichenaufrufe ohne Skriptfehler. |
| tests/play.gd | PLAY OK. Figur erstellt, Dorfmenüs geöffnet, +8 auf +9 erzwungen, Original und Datei +0 geprüft, Auto-Kampf, Kartenwechsel, Bossaufruf im Labor und erneutes Laden. |
| tests/lifecycle.gd | FLOW OK. Godot-Zeigerereignisse über den Viewport, drei Figuren, Trankkauf, Hintergrundmeldung, Zeitstempel jeweils 900 Sekunden zurückgesetzt, zweimalige Fortsetzung ohne doppelte Siege. |
| Bildformate | Wechsel 1680 × 756 auf 1400 × 1300 und zurück im laufenden Spiel. Logische Größen 711 × 320 und 640 × 594. Zehn echte Fensteraufnahmen. |
| Android | Lokaler Export, v2/v3-Signatur, 16-KiB-ZIP-Ausrichtung, ARM64, Manifest, Archivintegrität und Ressourcen geprüft. Extrahierte Ressourcen starteten unter Desktop-Godot. Kein Start der APK auf Android. |

Damit sind 235 Einzelprüfungen in den drei gezählten Suiten bestanden. Weitere Durchläufe und Zeichenaufrufe zählen separat. Die Offlineprobe des ausgerüsteten Windläufers über 72 Stunden ergab in Gebiet 1 Level 12, 137.662 Siege und 481.817 Gold. Die EP-Grenze greift, der Ressourcenüberschuss bleibt.

## Paket
ONEBOUND-0.1.1-admin.apk · 29.707.515 Byte · com.onebound.admin · SHA-256

`79ed4ea210df6857f559ebb41784e1a21d36e434af83c61cba76e56bfb57e0fb`

## Bekannte Einschränkungen und Wiederaufnahme

1. P0 · Auf Galaxy Z Fold7 installieren. Im Flugmodus starten, Namen per Bildschirmtastatur eingeben und bei geöffnetem Labor sowie im Bosskampf falten. Safe Areas, Audio, Back-Geste, Temperatur und App-Wiederherstellung nach Prozessende prüfen. Vor einem Update dauerhaftes Signieren und Save-Export klären. Der Debugschlüssel ist nicht im Repository.
2. P1 · Beim erzwungenen Desktop-Abbruch mit laufendem Ton meldete Godot sieben verbleibende Audioobjekte. Nach Stummschalten und kurzem Ausspielen endete der Integrationstest ohne diese Warnung. Auf Hardware erneut messen. Schadenszahlen können Namen überdecken. Kurze Unterbrechungen setzen Begegnungen bei nachträglicher Abrechnung zurück.
3. P1 · Erträge für 1, 8 und 72 Stunden vergleichen. Münz- und Erzverbrauch, Trankkosten, Überleben und Wegzeiten je Klasse kalibrieren. Vier vollständige Solo-Durchläufe ohne Labor bis Kō stehen aus.
4. P2 · Aktuell zwei Ebenen je Karte. Zusätzliche Höhen, Hindernisse und Seitenwege planen. Itemboni werden aggregiert. Separate Einzelteile, Spezialisierungen, vertiefte Berufe, weitere Regionen, Status- und Widerstandssysteme sowie das weltübergreifende Rätsel sind offen. Keine vollständige Slice-Abnahme.
5. CI · Der Workflow liegt im Repo, wurde lokal vorbereitet und noch nicht als GitHub-Actions-Lauf verifiziert.
