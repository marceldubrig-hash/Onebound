# ONEBOUND
Ein deutschsprachiges Offline-Idle-RPG von Marcel Ubrig. **0.1.2 Admin** ist eine spielbare Testfassung der Morgenlande für Android ARM64. Der öffentliche Git-Verlauf beginnt mit einer Grafikbibel. Die ältere M1-App bleibt eigenständig.

## Spielen
In Godot 4.8 die project.godot importieren und F5 drücken. Reise beginnen, einen von drei Plätzen wählen, Namen eintragen und die Klasse auswählen. Auf Yuna tippen oder direkt zum Pfad wechseln. Gegner antippen oder Auto aktivieren. Zum Westtor in die Sternmine oder nach Osten zum Bambuspfad laufen. Die Karte bleibt optional. Ein roter Warnbereich kündigt Kōs Schlag an.

## Admin
Im Editor und im Admin-Export rechts oben **Admin** wählen. Das Labor arbeitet auf einer abgetrennten Kopie. Zurück schließt nur das Fenster. **Labor verlassen** stellt das Original wieder her. Unter Schmiede zuerst Vorrat + Waffen, dann +8, dreimal Fehler erzwingen und regulär schmieden. Unter Zeit & Tests lässt sich der Zwischenstand sichern. Laborstände sind flüchtig.

## Architektur
main.gd koordiniert Fenster, Eingaben, Pausen, Dialogaktionen und Szenenstatus. ui.gd zeichnet Oberfläche und Spielfeld. scenery.gd, actors.gd, icons.gd und battle_fx.gd enthalten die Pixelgrafik. music.gd erzeugt Musik und Effekte. Feldzustände und Pfade liegen in field.gd und path.gd. model.gd verwaltet Statistik, Beute und Schmiede. slot_store.gd schreibt SHA-256-geprüfte Dateien per temporärer Datei und Umbenennung. offline.gd berechnet Rückkehrerträge. admin.gd bedient die Testkopie. Die Tabellen in data enthalten Kampf- und Begegnungswerte. Inventar und Aufgaben sind noch Teil der Modell- und UI-Logik.

## Dokumente
[Projektbibel](docs/Projektbibel.md) · [Grafikbibel](docs/Grafikbibel.md) · [Kampf](docs/Kampf.md) · [Balancing und Admin](docs/Balance-und-Labor.md) · [Android](docs/Android.md) · [Testprotokoll und Aufgaben](docs/Testprotokoll-0.1.2.md) · [Assets](docs/Assets.md) · [Roadmap](docs/Roadmap.md)

## Tests
Nach dem Import die ersten fünf Tests ohne Fenster ausführen. Die letzten beiden benötigen eine grafische Sitzung. OB_SHOTS kann auf ein vorhandenes Ausgabeverzeichnis zeigen.

```bash
godot --headless --import
for suite in model field admin fx routes; do godot --headless -s tests/${suite}_test.gd || exit 1; done
godot --audio-driver Dummy -s tests/play.gd
godot --audio-driver Dummy -s tests/lifecycle.gd
```
