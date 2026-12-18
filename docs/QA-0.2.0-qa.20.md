# QA 20 · Salzterrassen · 18.12.2026

Gebiet 13 hat vier Leitern, animierte Salzkristalle, eigene Musik, sechs Gegner und zwei neue Bestiariumseinträge. Solemolch und Salzqualle liefern Rosensalz mit 12 bzw. 16 Prozent Chance.

## Technische Prüfung

Godot 4.8 unter Linux, headless. 29 Testsuiten, play.gd und lifecycle.gd bestanden. Nach Ergänzung der Zugangssperre am Ostrand vollständiger zweiter Durchlauf. salt_test.gd mit 1921 Prüfungen einschließlich Laborbedienung bei 711×320, 640×577 und 640×594, Rezept mit und ohne ausreichende Zutaten, automatischem Kampf, Offlinebeute, Bestiarium, Rückweg und erneuter Zugangskontrolle. save_v3_test.gd mit 33 Prüfungen einschließlich v12-Archiv, Glockenstand und Erweiterung des Bestiariums auf 13 Einträge.

## Separates Android-Testpaket

Der bisherige Schlüssel für com.onebound.arena war in der Arbeitsumgebung nicht vorhanden. Das reguläre Exportprofil behält diese Kennung. Für den separaten Test wurde der QA-19-Unterbau mit neuem Godot-Pack, Kennung com.onebound.delta, Anzeigename ONEBOUND Delta, Code 23 und eigenem QA-Schlüssel außerhalb des Repositories verpackt. Die Test-App greift nicht auf QA-19-Slots zu. QA 19 installiert lassen.

ARM64, APK-v2-Signatur, abweichendes Zertifikat, Manifest, CRC und Ausrichtung geprüft. Exportiertes Pack unter Linux gestartet, sechs Gegner in Gebiet 12 (nullbasiert) und Rückkehr zur Ausgangsfigur geprüft. Installation, Bildrate, Ton und Faltwechsel am Fold7 offen.

ONEBOUND-0.2.0-qa.20-QA.apk · 29 919 564 Bytes · privater Drive-Upload bestätigt.

SHA-256 `c54bee42b560296754af9d20a7e7a4730c9547e92c015aacd9727d23218ed688`
