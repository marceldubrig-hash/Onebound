# ONEBOUND · Grafikbibel 0.3
## Morgenlande – Aprikosenlicht
Interner Produktionsstandard, externe Freigabe offen. Orthogonale Seitenansicht. Warmes Licht von links oben. Indigo #232039 für Konturen, Schiefer #38415b für Schatten, Jade #36b9a2, Gold #ffcb71 und Zinnober #ef6656 als Akzente, Reisweiß #fff0cc für Glanz. Fernes Gebirge blaugrau, nähere Dächer petrol, rote Laternen. Klare Silhouetten vor entsättigter Ferne. Pro Material drei Helligkeitsstufen, keine geglätteten Spritekanten.
## Raster und Bewegung
32 px Baumodule und Icons, Held etwa 32 × 40 inklusive Haar, Kopf ca. 40 %, Fußpunkt (0,0), logische Zelle 96 × 96 mit Ursprung (48,80). Horizontale Sequenzen bei Rasterexport, ansonsten direkt animierte Pixelmodule in lokalen Ganzzahlkoordinaten, 8–12 Posen/s, Idle 2 px Hub. Transparenz außerhalb der Silhouette, Teilalpha nur Licht, Wasser und Effekte. Nearest, ganzzahlige Vergrößerung bevorzugt. Umhang hinten, Beine und Schuhe, Körper, Gesicht und Haar, Helm, Schild und Waffe am Handanker, Effekt über Trefferpunkt. Ausrüstung folgt derselben Pose.

## Umgesetzte Abweichungen
Die Vorlage art/dawn.png bildet den Titelhintergrund. Im laufenden Spiel bauen GDScript-Zeichenroutinen Landschaften aus Pixeln auf und halten Himmel, Gebirge und nahes Dorf als getrennte Texturen vor. Der Maßstab der Inventarzeichen ist 8 × 8 bei zweifacher Ausgabe, damit fünf Bestände in eine Zeile passen. Die Figuren besitzen keine vorgerenderten Sheets. Die Pose steuert den Anker aller Bestandteile.

Beim Bildvergleich bleiben Staffelung, Jadeziegel, Laternen, Rotahorn und warmes Gegenlicht erkennbar. Die Spielfläche hat weniger Zwischentöne und deutlich kleinere Figuren als das Titelmotiv. Das ist die aktuelle interne Referenz. Eine Freigabe durch Marcel steht aus. An schmalen Stellen können sich Schadenszahlen und Namensschilder überlagern.
