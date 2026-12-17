# Roadmap
1. 0.1.1 liefert die erste zusammenhängende Spielprobe. Die Abnahmekriterien und offenen Punkte stehen im Testprotokoll.
2. 0.1.2 bringt die Sternmine, Ausrüstung und ein neues HUD. 0.1.3 priorisiert Fold7-Hardware, stabile Signaturen, Save-Transfer und vier normale Bossläufe. Ziel ist ein reproduzierbarer Spielverlauf ohne Admin-Eingriffe.
3. 0.2 vertieft Ausrüstung, Produktionsaufträge und alternative Routen. Vor einer zweiten Region die Wirtschaft und die Progressionsgeschwindigkeit prüfen.
4. Die Jadestufen greifen die kleine Glocke wieder auf. Die Deutung wird erst nach weiteren Fundorten möglich. Die übrigen Regionen folgen nach Freigabe der Spielschleife.


# 0.2.0 – Die lebendige Welt: Arbeitsplan
Verbindliche Anforderungen: Projektbibel 0.5. Historische Roadmap oben bleibt als Archiv. Alle folgenden Aufgaben sind offen.
| Paket | Umfang | Abnahmekriterien |
|---|---|---|
| A | Speicher und Datenmodell | Versionierte Migration alter Slots, getrennte Charaktere, Backup/Restore, deterministische Tests |
| B | Bergbau, Holzfällen, Berufe | Sichtbare Animationen und Werkzeuge, Halbautomatik, optionale Timingboni, Berufserfahrung und Talente |
| C | Beute und Bestiarium | Sichtbare Drops, automatische Sammlung ohne Duplikate, Seltenheitseffekte, persistente Forschung und Zähler |
| D | Angeln und Audio | Auto/Reaktion, Köder, Tiefen, Rekorde; Gebiets-, Kampf- und Bossmusik mit Übergängen |
| E | Ausrüstung, Handwerk, Schmiede | Instanzbasierte Items, Sockel/Runen, Qualität, +0–9, Schutzobjekte, keine unbeabsichtigte Änderung alter Items |
| F | Inventar, Attribute, Fähigkeiten | Kategorien, Lager, Vergleich, Sperren, sechs Attribute, Klassenhilfe, sechs aktive Slots, Auto-Regeln |
| G | Dungeons und Welt | Drei Schwierigkeitsgrade, Bossformen, Rätsel, Tag/Nacht, Wetter, NPC-Routinen und optionale Geheimnisse |
| H | Wirtschaft, Pets, Charaktereditor | Offline-Handel, regionale Preise, maximal 30 Tierarten, seltene Varianten, erweiterte Kosmetik und Klassenlore |
| I | Langzeitprogression | Level 100 und Prestige 101–105, Simulation langfristiger Kurven, exklusive Belohnungen |
| J | Release | Regression, Admin-Abdeckung, Fold-Layouts, Android-Export, überprüfbarer Download |
## Technische Leitplanken
- A vor persistierenden neuen Systemen; B/C als erster spielbarer vertikaler Ausschnitt.
- Bestehende Module model.gd, field.gd, ui.gd und main.gd nicht unnötig ersetzen; neue Systeme über klar abgegrenzte Schnittstellen anbinden.
- Admin-Kopie darf nie den Originalslot verändern. Für jedes Paket reproduzierbare Testfälle und Debug-Steuerung vorsehen.
- Offline- und Online-Erträge konsistent halten; keine doppelten Belohnungen bei Neustart.
- Wahrscheinlichkeiten und Langzeitkurven, die noch nicht bestätigt sind, als vorläufige Arbeitswerte kennzeichnen.
- Für APK-Veröffentlichung Build, Signatur, Prüfsumme und Installationshinweise dokumentieren. Physische Fold7-Prüfung nicht mit Desktop-Simulation gleichsetzen.
- Status erst nach nachweislicher Umsetzung und Prüfung auf erledigt setzen.
