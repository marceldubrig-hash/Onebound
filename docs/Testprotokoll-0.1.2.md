# ONEBOUND 0.1.2 Admin
17.12.2026 • Linux, Godot 4.8, OpenGL Compatibility, Mesa llvmpipe und virtueller Bildschirm.

## Prüfung und Ergebnis
| Suite | Ergebnis |
| --- | --- |
| Modell | 69/69 |
| Plattformen und Kampf | 39/39 |
| Admin mit fünfter Zone | 128/128 |
| Tore, Erze, Ausrüstung, ältere Saves | 33/33 |
| Effekte | 12 Zeichenaufrufe ohne Skriptfehler |

269 gezählte Prüfungen bestanden. Zusätzlich wurde die vollständige Route Sternmine → Dorf → Bambuspfad → Nebelsteg → Schrein und zurück innerhalb der Wegeprüfung mit unverwundbarer Testfigur durchlaufen. Alle acht Übergänge speicherten das Ziel und blieben stabil. Der Migrationstest benutzt synthetische ältere Heldendaten.

Im gerenderten Spiel funktionierten Figurenerstellung, Minenbesuch, Abbau aller drei Vorkommen, Rückweg, Herstellung und Anlegen der Jadewaffe, Helm und Umhang, Admin-Schmiede und Rückkehr zum unveränderten Original. Auto-Kampf, Bossaufruf und Speichern liefen auch beim Fensterwechsel 1680 × 756 auf 1400 × 1300 und zurück. Zwölf Screenshots dokumentieren die Ansicht. Eine Verschiebung des HUD nach Inventaraufruf wurde im Bildvergleich entdeckt und behoben. Die Prüfung kontrolliert jetzt auch den zurückgesetzten Zeichenursprung. Der zweite Lauf mit drei Plätzen prüfte Pausieren und zweimalige Rückkehr ohne doppelte Gutschrift.

Separat geprüft wurden 41 Audioereignisse und sechs Musiksituationen mit Dummy-Treiber sowie 48 Ausrüstungskombinationen über 99 Frames. Klangqualität, Lautstärke, Touch-Flächen und native Faltvorgänge bleiben für das Galaxy Z Fold7 offen. Kein echter Gerätetest. Das erzwungene sofortige Desktop-Ende kann weiterhin eine Audio-Restobjektwarnung erzeugen. Das reguläre Beenden wartet kurz auf den Mixer.

## Android
Paket com.onebound.admin, Versionscode 3, 29.752.847 Byte, ARM64. Lokaler Export, Ressourcen, Archiv, Ausrichtung und Signatur geprüft. Das Zertifikat der hier gebauten 0.1.1 und 0.1.2 ist gleich. Die CI erstellt eigene Schlüssel. Das tatsächliche Update auf einem Gerät ist offen.

SHA-256 `d9130a040aa9c522b934bb15134bc57d711d98904c55d469857fba5d4e6e0399`

## Zur Gegenprüfung, noch nicht implementiert
- Ausrüstungsvergleich vor dem Anlegen. Beim Wechsel ist der aktuelle Gesamtwert sichtbar, der direkte Unterschied zur gewählten Waffe fehlt.
- Getrennte Lautstärke für Musik, Kampf und Menüs. Für längere Auto-Kämpfe ist bisher nur der globale Tonschalter vorhanden.
- Einstellbare Größe und Seite der Aktionstasten. Die große Innenansicht bietet viel freien Raum, die Reichweite der Daumen lässt sich am Gerät besser beurteilen.
