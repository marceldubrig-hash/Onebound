# QA 19 · Regengrotte · 18.12.2026

Gebiet 12 von mindestens 32. Für den regulären Einstieg am Nebelsteg mit Fischerei 5 den oberen Abzweig nehmen. Der Westweg bleibt frei. Für den Laboreinstieg unter Admin → Welt die Ortszeile auf 3/3 blättern und Regengrotte wählen. Drei Glasgrundeln fangen, bei Regen läuten, im Testlabor unter Himmel Nebel wählen und erneut läuten. Die drei Runen gibt es je Figur einmal. Die Glocke verbraucht keine Fische.

## Geprüft mit Godot 4.8 unter Linux

- Alle 28 Testsuiten aus dem README sowie play.gd und lifecycle.gd bestanden. Im ersten Durchlauf scheiterte die Titelnavigation am vorzeitigen Gebietszugriff. Nach Korrektur kompletter Neulauf ohne Skriptfehler.
- rain_test.gd mit 64 Prüfungen für Zugang, Rückweg, Persistenz, Wetterfolge, Belohnung, Testkopie, Fänge und Zufallszustand bei gleicher effektiver Angelzeit. Fangbuch-Schaltflächen bei 711×320, 640×577 und 640×594 auf Grenzen und Überlappungen geprüft.
- save_v3_test.gd mit 30 Prüfungen einschließlich v11-Archiv und Übernahme der bisherigen Fangrekorde nach v12.
- Offline-Stichprobe für alle drei Köder, Fischerei 5, Seed 451. 72 und 96 Stunden führten pro Köder zum gleichen gedeckelten Spielstand. Die 72-Stunden-Berechnung dauerte 177 bis 204 ms auf dem Testhost.

## Android

Godot-Pack neu exportiert und mit dem Android-Unterbau von QA 18 verpackt. ARM64, com.onebound.arena, Code 22. APK-v2-Signatur, Zertifikat wie dev.9, ZIP-Integrität und Ausrichtung geprüft. Exportiertes Pack unter Linux gestartet, Testkopie in Gebiet 11 und Rückkehr ins Dorf geprüft. Installation, Bildrate, Ton und Displaywechsel auf einem echten Fold7 bleiben offen.

ONEBOUND-0.2.0-qa.19-QA.apk · 29 914 986 Bytes · privater Drive-Upload anhand von Größe und SHA-256 bestätigt.

SHA-256 `09a5b9c41a13141ef5c4c7aca4a96704b884289e151700a9f584a9a13badcd7f`
