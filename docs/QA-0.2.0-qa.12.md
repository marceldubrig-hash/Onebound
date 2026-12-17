# ONEBOUND · QA 12 · 17.12.2026

## Spielregeln und Speicherung

Puk vergibt einmal je Figur ein Schutzsiegel. Fehlversuche kosten nichts. Nur der Erfolg wird als optionales Feld puk_saved gespeichert. Vorhandene v6-Spielstände bleiben lesbar. Das Labor kann das Rätsel in einer abgetrennten Kopie zurücksetzen.

Kō erscheint im normalen Spiel ausschließlich nach ausdrücklicher Bestätigung am Tor. Der alte Questwert boss bleibt erhalten. Das optionale Wörterbuch ko_wins zählt neue Siege je Schwierigkeit. Die Markierung at_gate verhindert eine Offline-Abrechnung des laufenden Versuchs. Bei Rückkehr endet der Versuch. Sieg und Belohnung werden zusammen gespeichert. Das Labor erlaubt weiterhin direkte Testspawns.

| Stufe | LP | ANG | Gold | Glut | Wechsel |
|---|---:|---:|---:|---:|---|
| Leicht | 365 | 18 | 55 | 1 | Ab 50 % LP längeres Ausholen |
| Normal | 610 | 29 | 95 | 1 | Ab 50 % LP kürzeres Ausholen |
| Schwer | 945 | 39 | 160 | 2 | Ab 60 % LP Doppelschlag |
| Hardcore | 1420 | 50 | 245 | 3 | Ab 70 % LP Echo am früheren Standort |
| Albtraum | 2060 | 64 | 380 | 5 | Ab 75 % LP Echo, ab 35 % LP dritter Flächenschlag |

## Automatisierte Prüfungen

Godot 4.8 stable 6b1d9928d, Linux headless, Aufrufe laut README. 20 Suites sowie play und lifecycle erfolgreich. Darunter gate 153, village 606, field 40, admin 145, Save 16, inventory 1662 und skills 2561. Der Tortest prüft drei logische Fenstergrößen, Abbruch, Auto- und Offline-Schutz, Phasen, Belohnung, doppelte Abrechnung, Niederlage, Laborkopie sowie alle vier Klassen auf Stufe 100 gegen alle fünf Varianten.

## 1.200 Vergleichskämpfe

Reproduktion mit `godot --headless -s tests/gate_balance.gd`. Pro Kombination 20 deterministisch gestartete Kämpfe, maximal 90 Simulationssekunden. Jadewaffe +3, Jaderüstung, Technikrang 1, normale Auto-Regeln, fünf Tränke, keine verteilten Attributpunkte. Synthetische Ausgangslagen ohne vollständigen Kampagnenverlauf. Angegeben sind Siege von 20.

| Stufe | Klasse | Leicht | Normal | Schwer | Hardcore | Albtraum |
|---|---|---:|---:|---:|---:|---:|
| 12 | Eisenwacht | 20 | 20 | 20 | 20 | 1 |
| 12 | Windläufer | 20 | 20 | 20 | 0 | 0 |
| 12 | Siegelweber | 20 | 20 | 20 | 19 | 0 |
| 12 | Laternenhüter | 20 | 20 | 20 | 20 | 0 |
| 18 | Eisenwacht | 20 | 20 | 20 | 20 | 14 |
| 18 | Windläufer | 20 | 20 | 20 | 20 | 0 |
| 18 | Siegelweber | 20 | 20 | 20 | 20 | 9 |
| 18 | Laternenhüter | 20 | 20 | 20 | 20 | 20 |
| 25 | Eisenwacht | 20 | 20 | 20 | 20 | 20 |
| 25 | Windläufer | 20 | 20 | 20 | 20 | 20 |
| 25 | Siegelweber | 20 | 20 | 20 | 20 | 20 |
| 25 | Laternenhüter | 20 | 20 | 20 | 20 | 20 |

Auffällig ist die schwache Überlebensrate des Windläufers bei Hardcore auf Stufe 12 und Albtraum auf Stufe 18. Bei letzterem blieb der Trankverbrauch über alle 20 Versuche bei null. Vor Balanceänderungen Trefferfolgen, LP-Schwelle und Ausrüstung vergleichen. Die Zahlen sind Arbeitswerte.

## Internes Android-Paket

ARM64, com.onebound.arena, Code 15, 29 873 229 Bytes. Godot-Android-Pack mit lokalem QA-Container wie QA 11. V2-Signatur mit OpenSSL, Paketdigest, ZIP-CRC, Dateiausrichtung, ARM64-Bibliothek, Manifestkennung, Versionscode und Zertifikatsgleichheit zur lokalen dev.9 geprüft.

SHA-256 `8ed0af8c41faf8598ddda4cb6109e6391238197f7a0cf6cbe772707dcb48c6fc`

Kein Installations- oder Updateversuch auf Hardware. Fold7, Akku, Wärme und GPU bleiben offen. Kein Release. Keine Schlüssel oder Binärpakete im Repository.
