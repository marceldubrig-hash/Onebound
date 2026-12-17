# Windläufer · Kō und automatische Heiltränke

Godot 4.8 headless. Reproduktion mit `godot --headless -s tests/gate_balance.gd -- --compare`. Pro Variante 20 identische Startseeds für einen Vergleich mit jeweils einer geänderten Größe. Jadewaffe +3, Jaderüstung, Rang 1, normale Auto-Regeln, fünf Tränke, unverteilte Werte, Schwelle 35 %. Die Attributvarianten verteilen alle freien Punkte. Simulationen, kein Kampagnendurchlauf.

| Änderung | Stufe 12 Hardcore · Siege | Tränke gesamt | Stufe 18 Albtraum · Siege | Tränke gesamt |
|---|---:|---:|---:|---:|
| Ausgangslage | 0 | 1 | 0 | 0 |
| Sonnenrüstung | 19 | 49 | 17 | 67 |
| Vitalität | 19 | 32 | 20 | 51 |
| Geschick | 0 | 1 | 0 | 0 |
| Versuch mit 50 % | 20 | 54 | 20 | 81 |
| Versuch mit 75 % | 20 | 95 | 20 | 100 |

In der ersten Albtraumprobe fielen die LP von 238 auf 119. Eine Technik heilte auf 167. Nach einem Echo blieben 112, der nächste Volltreffer mit 119 Schaden war tödlich. Die 35-Prozent-Schwelle greift erst bei 83 LP. In der ersten Hardcore-Probe blieben 85 von 184 LP vor 93 Schaden. Kein Schild schützte bei diesen Treffern.

Der Boss bleibt unverändert. Am Tor zeigt die Vorschau bei gefährlicher Schwelle den ungeschützten Volltreffer nach Verteidigung und den Auslösewert. Die Schwelle lässt sich für den Versuch wechseln. Automatik aus oder kein Vorrat führt zu einem Hinweis. Verlassen, Abbruch, Niederlage und Sieg verwerfen die lokale Wahl. Kein neues Speicherfeld. Der Laborzugang Welt → Boss-Tor nutzt denselben Dialog. Die Vergleichsprobe umfasst begrenzte Konfigurationen und ist keine Langzeitabnahme.
