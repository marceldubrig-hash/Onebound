# ONEBOUND 0.2.0-dev.6 · Android QA

17. Dezember 2026 · Paket com.onebound.pond3 · Versionscode 9

Die signierte QA-APK direkt über dev.5 installieren. Die App auf dem Gerät belassen. Wenn Android die Aktualisierung ablehnt, die Installation abbrechen und die vorhandene App behalten. Der CI-Workflow erzeugt einen separaten temporären Schlüssel.

## Spieltest

- Beutel und Bestiarium öffnen. Symbole und Eingabeflächen verwenden dieselbe Fensterposition. Große Stapelzahlen sind abgekürzt.
- Bei Holz, Erz oder Fisch auf Figur oder Balken tippen, wenn der weiße Zeiger im goldenen Bereich liegt. Ein Treffer färbt den Balken mintgrün. Ein Tipp auf freien Boden beendet die Arbeit. Ohne Eingabe läuft sie mit normalem Ertrag weiter.
- Ein Tag dauert zwölf Minuten aktiver Spielzeit pro Figur. 09 Uhr ist der Ausgangspunkt für neue Figuren. Die Uhr verwendet den vorhandenen Spielzeitzähler. Menüs und Offline-Zeit verschieben den Sonnenstand nicht.
- Alle 90 Sekunden folgt eine regionale Wetterphase mit zwölf Sekunden Übergang. Wolken, Wind, Regen, Bodenspritzer, Nebel, Sterne, Fenster und Laternen reagieren auf Tageszeit oder Wetter. Die Sternmine behält ihre eigene Beleuchtung. Die Effekte verändern keine Erträge oder NPC-Zeitpläne.
- Admin → Himmel → Nacht → Regen → Mit Testfigur spielen. Für einen Zeitraffer „60 Sekunden“ wählen. Beim Verlassen der Testfigur gelten wieder die normalen Bedingungen.

## Prüfung

Godot 4.8 headless. 16 Testsuiten, Lebenszyklus und Spieldurchlauf bestanden. Darunter 112 Prüfungen für Himmel und Vorschau, 146 für Touch und 237 für das Inventar. In einer instrumentierten Projektkopie lagen die Zeichenrechtecke von 63 Inventarsymbolen innerhalb ihrer Zellen. Geprüfte logische Größen waren 711 × 320, 640 × 577 und 640 × 594. Keine GPU-Bildprüfung oder Installation auf einem echten Fold7.

Aus dem Godot-Exportpaket und der vorhandenen Android-Vorlage gebaut. APK-v2-Signatur, CRC, Ausrichtung, Paketkennung, Versionscode und identisches Zertifikat gegenüber dev.5 geprüft. Mit extrahierten APK-Spieldaten drei synthetische dev.5-Spielstände in dev.6 geladen, gespeichert und erneut geladen.

SHA-256 der ausgelieferten APK

`bb5d5ebd179c3605db0844fe50e2fca48fa1a8013be51041ee53bcf713b6b844`
