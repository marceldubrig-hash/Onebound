# ONEBOUND · QA 16 · 18.12.2026

## Harzkamm und Berufsverknüpfung

Die zehnte Karte hat ID 9. Die Abzweigung vom erhöhten Steg im Aprikosenhain erfordert Holzfällen 3. Der Westweg zurück bleibt offen. Der Harzkamm hat einen eigenen Nadelwald, geschichtete Holzstapel, drei Leitern, animierte Kiefern, austretendes Harz und ein Musikmotiv. Wetter und Himmelsfarben folgen dem Bambuspfad.

Die alten Baumkennungen 0–2 bleiben beim Dorf. Die äußeren Kiefern 3 und 5 geben je Zyklus ein zusätzliches Holz und bei jedem sechsten Zyklus ein Harz. Baum 4 gibt bei jedem dritten Zyklus Harz. Zählung pro Baum und Figur. Im Berufsbuch werden vier Baumharz und ein Fisch für drei Heiltränke verbraucht. Im Labor unter Welt → Harzkamm gibt es eine Testportion. Format 10 archiviert v9 vor dem ersten Schreiben.

## Prüfung unter Linux, Godot 4.8 headless

Alle 25 Testsuiten sowie play und lifecycle waren im letzten Lauf erfolgreich. Die neue Suite prüft 816 Fälle. Darunter sind die Berufssperre, Rückkehr, Erträge aus verschiedenen Startständen der Besuchszähler, fehlerhafte Aufträge, Lagerbestand, Rezeptkosten, Laborkopie und Speicherslots. Beim Vergleich von 120 Sekunden Offline-Zeit mit 102 effektiven Sekunden aktiver Arbeit stimmen die Spielstände für alle drei Bäume und fünf Startstände überein.

Zwei Regressionen im ersten Gesamtlauf wurden korrigiert. Die Wegtaste im Dorf bleibt bei aktiver Sammelarbeit ausgeblendet, damit ein Tipp ins freie Feld die Arbeit beendet. Die Ankunft bei x=363 gilt nur auf dem Rückweg vom Harzkamm oder von der Weidenfurt zum jeweiligen Ursprungsgebiet. Der Schilfbogen startet weiter bei x=100. Touchprüfung in 711×320, 640×577 und 640×594.

Die Reiseansicht aus W1g.1 zeigt drei entdeckte Nebenwege pro Seite. Die 606 Prüfungen umfassen die Regenfähre, Zugriffssperren, Blättern ohne Speichern, Slotwechsel und eine Layoutprobe mit 32 synthetischen Zielen. Zehn Orte sind spielbar.

## Langzeitprobe

Holzfällen 3 ohne Boni. 72 und 96 Stunden Abwesenheit ergaben wegen der Obergrenze für jeden Baum denselben Spielstand. Außen wurden jeweils 220320 Holz und 18360 Harz gezählt, in der Mitte 110160 Holz und 36720 Harz. Die drei einzelnen Modellaufrufe für 72 Stunden dauerten auf dem Entwicklungsrechner 183, 76 und 73 Mikrosekunden. Die Mengen dienen als Prüfdaten. Die langfristige Wirtschaftsbalance einschließlich Trankverbrauch bleibt offen.

## Internes Android-Paket

ARM64, com.onebound.arena, Code 19, 29 901 157 Bytes. Godot-Android-Pack mit lokalem QA-Container. Signatur V2 mit OpenSSL, Paketdigest, ZIP-CRC, Dateiausrichtung, ARM64-Bibliothek, Manifestkennung, Versionscode, fehlende Internetberechtigung und passendes Zertifikat zur lokalen dev.9 geprüft.

SHA-256 `b6a31153aa3be871aa4779729859045d6541248cda7571aefadd4cb721dfff25`

Installation und Update auf dem Fold7, grafische Abnahme, Displaywechsel, Ton, Bildrate, Wärme und Akku stehen aus. Keine Freigabe.
