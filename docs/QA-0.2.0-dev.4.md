# ONEBOUND 0.2.0-dev.4 · Aprikosenhain und Werkbank

17.12.2026 · Aufbau auf d6848d0 (dev.3). Android ARM64, com.onebound.pond3, Code 7, ONEBOUND Teich. Die APK ist als Update für die hier ausgegebene dev.3 signiert. Bei Konflikten die alte App behalten, da Deinstallation ihre lokalen Spielstände löscht.

## Rundgang
Im Aprikosenhain eine Aprikosenkrone oder den Stamm antippen. Die Figur geht links neben den Baum und schlägt nach rechts. Die drei Bäume haben versetzte Standorte und behalten ihre bisherigen Kennungen. Krone, Blätter, Holzsplitter und Axt werden in GDScript mit Pixelgrafik gezeichnet.

Sobald das Feld über dem Kopf „HIER TIPPEN“ zeigt, irgendwo auf dieses Feld oder auf „TIPPEN!“ unten rechts drücken. Der bewegliche Strich dient nur als Zeitanzeige. Eine grüne Bestätigung und ein Doppelton melden den Treffer. Ein Bonus pro Durchlauf. Frühes Tippen lässt einen erneuten Versuch zu. Ohne Treffer läuft die normale Ernte weiter. „Beenden“ bricht den Auftrag ab. Dieselbe Eingabe gilt für Bergbau und Angeln.

Im Berufsbuch einen Beruf und Werkbank auswählen. Für 5 Holz und 4 Erz entsteht das automatisch verwendete Werkzeug dieses Berufs. Qualität und Tempo werden ausgewürfelt. Eine Rune wahlweise als Wind (+10 Prozentpunkte Tempo) oder Ernte (+1 je Runde) dauerhaft einsetzen. Ab +6 ein weiteres Material. Kein Verschleiß. Beim Aufwerten gelten die Waffenrisiken, Bruch entfernt das gefertigte Werkzeug samt Rune. Das einfache Reisewerkzeug bleibt erhalten. Werkzeuge haben eine eigene Schutzwahl, der Vorrat an Schutzmitteln ist gemeinsam. Die Wahrscheinlichkeiten und Preise sind Testwerte. Admin → Berufe stellt Material und Direktzugriff auf alle drei Werkbänke bereit.

## Technik und Prüfung
V3 bleibt unverändert. professions[job].tool enthält die Werkzeugdaten einschließlich Instanzkennung, Stufe, Qualität, Tempo und Sockel. tool_serial und tool_guard sind optionale Felder der Figur. Ein gefertigtes Werkzeug pro Beruf. Ein umfassendes Gegenstandslager und Runenwörter bleiben offen.

16 Godot-4.8-Testläufe ohne Fenster bestanden, darunter 152 Eingabe- und Geometrieprüfungen, 35 Werkbankprüfungen, kompletter Menüpfad, Pause und Rückkehr. Simulierte logische Größen 711×320 und 640×594. Der Sammeltest wartet nun bis zum tatsächlichen Zyklusende, da sich das Eingabefenster bei höherem Tempo früher öffnet. Drei synthetische Slots mit den extrahierten dev.3-Ressourcen geschrieben, mit extrahierten dev.4-Ressourcen geladen und erneut gespeichert. Keine Tests an echten Nutzerdaten.

Android-Ressourcen mit Godot --export-pack erstellt, ARM64-Laufzeit aus dem eigenen Build 0.1.2 wie bei dev.3 wiederverwendet. APK-V2-Signatur mit OpenSSL und Inhaltsdigest, CRC, 16-KiB-ZIP-Ausrichtung, Paket-ID, Versionscode und identisches Zertifikat gegenüber dev.3 geprüft. Kein Android-SDK-Installationstest oder physischer Fold7-Test. Die grafische Darstellung und der Ton auf dem Gerät bleiben ungeprüft.

ONEBOUND-0.2.0-dev.4-QA.apk · 29 777 327 Bytes

SHA-256 `e42a5828d41ad5a4e9f6d865f254ee441f6787370091278f5e51782cc9957c01`
