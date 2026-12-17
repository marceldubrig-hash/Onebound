# ONEBOUND 0.2.0-dev.3 · Aprikosenteich
17.12.2026 · Basis development/0.2.0 (23d3f12), gespeicherter Stand dev.2 (ae73e13), Designentscheidungen aus main (2a776c1), Drive-Master v1.0.

## Android
ONEBOUND-0.2.0-dev.3-QA.apk • 29 764 486 Bytes • ARM64 • Code 6 • com.onebound.pond3 • ONEBOUND Teich

SHA-256 `36dd5f19df3ecc22b7293f409da5f8b2cc40eeb341d42206c8344468c25920f6`

Als separate Test-App installieren. Frühere Apps behalten. Alte Slots bleiben in ihrer jeweiligen App. Der frühere private Schlüssel liegt nicht vor. Kein automatischer Transfer, kein zugesichertes Update mit späteren CI-Schlüsseln.

Godot 4.8 stable, Android-Ressourcen über --export-pack. Ohne komplettes Android-SDK wurde der ARM64-Laufzeitteil aus dem bestehenden ONEBOUND-0.1.2-admin.apk mit neuem Manifest-Paket, Versionscode, Namen und vollständig ersetzten Projektressourcen verwendet. Die Startargumente blieben erhalten. Neuer privater QA-Schlüssel außerhalb von Git. V2-Signatur (RSA/SHA-256) mit OpenSSL und neu berechnetem APK-Inhaltsdigest geprüft. ZIP-CRC, 16-KiB-Ausrichtung der unkomprimierten nativen Bibliotheken, Ressourcen und Start der extrahierten Hauptszene unter Linux geprüft. Kein Android-apksigner, kein Emulator und kein physischer Installationstest. Beim erzwungenen Linux-Prozessende mit --quit-after meldet Godot noch aktive Audioreferenzen. Reguläre Tests mit gestopptem Mixer liefen sauber durch.

## Spielprobe
- Im Aprikosenhain links von Bao auf Angeln tippen. Ab dem ersten automatischen Wurf bringt ein Treffer im Balken über dem Helden einen Bonus. Menü → Berufsbuch → Angeln → Fangbuch für drei Köder, drei Tiefen und vier Arten. Die Glanzfliege erhöht die Schatzchance. Mondwurm am Grund erhöht die Chance auf einen Sternwal. Persönliche Rekorde für Länge und Gewicht werden unabhängig gespeichert.
- Letzte aktive Quelle beim Speichern bestimmt die Offline-Arbeit. Nur vollständige Zyklen, keine Timingtreffer und kein paralleler Auto-Kampf. Vorläufig 85 % und 72 Stunden. Weggehen beendet den Auftrag. Nach der Rückkehr die Quelle neu anwählen.
- Ab Stufe 2 über Beutel → Attribute die Vorschau prüfen und dauerhaft verteilen. Pro regulärem Aufstieg ein Punkt, auch für alte Figuren aus ihrem Level berechnet. Technikpunkte bleiben unabhängig. Normale Obergrenze 100. Bis 105 nur im Labor, kein reguläres Prestige.
- Bestiarium gewährt je Forschungsrang 2 % Schaden gegen die Art. Zusätzliche Gebietsmotive und rhythmische Kampf- und Bossstimmen folgen dem aktuellen Ziel. Keine akustische Abnahme auf Hardware.
- Die Schmiede behält die Waffenform. Bis +3 sicher, bei +3 nur Erfolg oder Stillstand. Ab +4 sind Abstufung und Bruch möglich. Die angelegte Waffe geht bei Bruch verloren und die Figur erhält die Grundwaffe +0. Siegel reduziert Bruch auf eine Stufe Verlust. Anker verhindert beides. Schutz aus Angelschätzen wird nur beim Eingriff verbraucht. +8 auf +9 bleibt bei 5 %. Andere Werte sind vorläufig. Das alte pity-Feld bleibt als Zähler ohne Garantie erhalten.
- Admin → Schmiede → Vorrat + Waffen → +8. Erfolg, Fehler, Abstieg oder Bruch erzwingen. Für den Schutztest vor dem Bruch Siegel oder Anker anwählen. Labor verlassen lädt die ursprüngliche Figur.

## Daten und Tests
Die Hülle bleibt V3. Optionale Felder order, attributes, catches, bait, depth, fish, treasure, guard, anchor und ward erweitern die Figur. Fehlende Werte werden als leer bzw. null gelesen. Keine Änderungen an alten Dateien im Gerät. V1/V2-Migration, Archiv, Prüfsummen, Reservekopie, neuere Version und Slot-Trennung mit synthetischen Daten geprüft.

14 Godot-Läufe ohne Fenster bestanden. Modell 69, Feld 39, Admin 136, Routen 33, FX 12 Zeichenaufrufe, V3 11, Berufe 17, Sammelweg 20, HUD 24, Teich 252, Offline und Attribute 26, Bestiarium, Lebenszyklus und vollständiger Menü-/Reiseablauf. Simulierte logische Größen 711×320 und 640×594. 534 Erfolge bei 10 000 reproduzierbaren Versuchen auf +9. Keine Screenshots, echte Faltbewegungen, Android-Tastatur, Wärme-, Akku- oder Langzeittests.

## Noch offen
D ist spielbar. E und F sind teilweise umgesetzt. Werkzeuginstanzen, vollständige Sockel- und Runensysteme, Meisterhandwerk, Lager, erweiterte Skills, Dungeons, dynamische Welt, Wirtschaft, Begleiter, Editor, Langzeitbalance, Prestige und die übrigen Langzeitentscheidungen sind nicht fertig. Die bisherigen Handbücher beschreiben ältere Versionen.
