# QA 21 · Glutstollen · 18.12.2026

Gebiet 14 liegt westlich des Zinngewölbes. Der Zugang verlangt Bergbau 12. Zwei Adern mit Kraft 8 und 11 liefern Feueropal im Verhältnis 1 zu 2. Die Testkopie hat eine Spitzhacke auf +4, Bronzefassung und Zutaten für ein Siegel. Rezeptkosten und Ertrag sind vorläufige Balancingwerte.

## Technische Prüfung

Godot 4.8 unter Linux, headless. 30 Testsuiten sowie play.gd und lifecycle.gd bestanden. Die ersten Läufe zeigten eine Rückwegsperre, eine Überschneidung zwischen Westweg und Bronzeguss sowie eine veraltete Annahme zur Seitenzahl im Reisetest. Nach Korrektur kompletter Neulauf.

- opal_test.gd mit 2405 Prüfungen einschließlich Werkzeugwechsel, offline und aktivem Abbau, Lager, Siegel, Rückweg und Testkopie. Admin- und Beutelgrenzen bei 711×320, 640×577 und 640×594.
- tin_test.gd mit 250 und travel_test.gd mit 948 Prüfungen. save_v3_test.gd mit 36 Prüfungen einschließlich v13-Archiv, bestehender Materialien und neuer Aderbits.
- Offline-Stichprobe mit Bergbau 12 und Kraft 11 bei 72 und 96 Stunden ergibt identische gedeckelte Spielstände je Ader. 176256 bzw. 352512 Opale, Berechnung für 72 Stunden in 112 bzw. 50 µs auf dem Testhost.

## Android

Delta-Testpaket aus frisch exportiertem Godot-Pack und demselben Android-Unterbau wie QA 20. Das reguläre Exportprofil behält die ursprüngliche Arena-Kennung. Ausgeliefert wird com.onebound.delta, Code 24. APK-v2-Signatur, Zertifikatsgleichheit mit QA 20, ARM64, Manifest, CRC und Ausrichtung geprüft. Im exportierten Pack auf Linux stieg der Bestand von 120 auf 122 Opale. Die Rückkehr zur Ausgangsfigur gelang. Installation über QA 20, Ton, Bildrate und Faltwechsel am Galaxy Z Fold7 sind offen.

ONEBOUND-0.2.0-qa.21-QA.apk · 29 922 217 Bytes · privater Drive-Upload mit übereinstimmender Größe und SHA-256.

SHA-256 `dbb4b78087ec4068f30f85217c939f70896af78f20033b1543f54c926653d9d8`
