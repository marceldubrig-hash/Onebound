# QA 22 · Aschenchor · 18.12.2026

Gebiet 15 westlich des Glutstollens. Rußwidder und Chorlicht lassen mit 13 bzw. 18 Prozent Chance Echoasche fallen. Die Kammer nutzt das unterirdische Licht und das Kampfmenü. Die sichtbaren Tore folgen den tatsächlichen Ausgängen. 12 Echoasche und 40 Feueropale ergeben eine Rune. Die Werte sind vorläufig.

## Prüfung unter Godot 4.8 auf Linux

31 Testsuiten sowie play.gd und lifecycle.gd bestanden. Der Beuteltest deckte eine ungültige Ausrüstungsfamilie des Rußwidders auf. Korrigiert und alle Familien gegen die Setliste geprüft. Der Admin-Test verwendet jetzt die erste ungültige Gegnernummer des aktuellen Katalogs.

- choir_test.gd mit 1940 Prüfungen einschließlich Kampf, Portalrichtung, Bestiarium über Seitengrenze, Rezept, Beute, Rückweg und Testkopie. Admin-UI in 711×320, 640×577 und 640×594.
- save_v3_test.gd mit 39 Prüfungen inklusive Archiv für v14, Bestiariumserweiterung von 13 auf 15 Einträge und Feueropalbestand.
- Auto-Kampf Stufe 32, Seed 451. 72 und 96 Stunden ergaben identische gedeckelte Spielstände mit 46938 Siegen je Art und 14704 Echoasche. 72 Stunden benötigten im Einzelversuch 2,803 Sekunden auf dem Testhost bei parallel laufenden Tests. Ladezeit und Wirtschaft weiter prüfen.

## Android

Delta-Testpaket aus neuem Godot-Pack und bisherigem Android-Unterbau. Reguläres Exportprofil weiterhin Arena. Ausgeliefert wird com.onebound.delta, Code 25. ARM64, Manifest, CRC, Ausrichtung, APK-v2-Signatur und Zertifikatsgleichheit mit QA 21 geprüft. Im exportierten Pack auf Linux wurde ein Gegner im Aschenchor besiegt und die ursprüngliche Figur wiederhergestellt. Installation, Ton, Bildrate und Faltwechsel auf dem Fold7 offen.

ONEBOUND-0.2.0-qa.22-QA.apk · 29 927 952 Bytes · privater Drive-Upload mit übereinstimmender Größe und SHA-256.

SHA-256 `3d5fb6d33e23fbaa9de1bc32a82802a1eceb89a264cf39fed38343004cc66e8d`
