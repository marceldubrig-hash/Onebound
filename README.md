# ONEBOUND
Ein deutschsprachiges Offline-Idle-RPG von Marcel Ubrig. Entwicklungsstand dev.9 mit weiteren Änderungen. Kein freigegebener Updatebuild.

[Entwicklungsstand](docs/DEVELOPMENT_STATUS.md) · [Masterplan](docs/MASTERPLAN.md)

## Spielen
In Godot 4.8 die project.godot importieren und F5 drücken. Reise beginnen, einen von drei Plätzen wählen, Namen eintragen und die Klasse auswählen. Auf Yuna tippen oder direkt zum Pfad wechseln. Gegner antippen oder Auto aktivieren. Zum Westtor in die Sternmine oder nach Osten zum Bambuspfad laufen. Die Karte bleibt optional. Ein roter Warnbereich kündigt Kōs Schlag an.

## Neuer Rundgang
Im Aprikosenhain einen Baum antippen oder durch das Westtor in der Sternmine eine Ader wählen. Ein einmal gestarteter Auftrag wiederholt sich. Für einen freiwilligen Bonus auf Figur oder Balken tippen, wenn der Zeiger im goldenen Feld ist. Ein Tipp auf den Boden beendet den Auftrag. Unter Admin → Himmel lassen sich Tageszeit und Wetter mit einer Testfigur ausprobieren. Im Reisemenü zeigen **Berufsbuch** und **Bestiarium** die Fortschritte der aktuellen Figur.

## Admin
Im Editor und im Admin-Export rechts oben **Admin** wählen. Das Labor arbeitet auf einer abgetrennten Kopie. Zurück schließt nur das Fenster. **Labor verlassen** stellt das Original wieder her. Unter Schmiede zuerst Vorrat, dann +8 wählen und Bruch ohne Schutz, mit Siegel und mit Anker testen. Unter Zeit & Tests lässt sich der Zwischenstand sichern. Laborstände sind flüchtig. Unter **Berufe** stehen reproduzierbare Sammel- und Beuteszenarien in derselben Testkopie.

## Architektur
main.gd koordiniert Fenster, Eingaben, Pausen, Dialogaktionen und Szenenstatus. ui.gd zeichnet Oberfläche und Spielfeld. scenery.gd, actors.gd, icons.gd und battle_fx.gd enthalten die Pixelgrafik. music.gd erzeugt Musik und Effekte. Feldzustände und Pfade liegen in field.gd und path.gd. model.gd verwaltet Statistik, Beute und Schmiede. slot_store.gd schreibt SHA-256-geprüfte Dateien per temporärer Datei und Umbenennung. offline.gd berechnet Rückkehrerträge. admin.gd bedient die Testkopie. Die Tabellen in data enthalten Kampf- und Begegnungswerte. Inventar und Aufgaben sind noch Teil der Modell- und UI-Logik.

## Dokumente
[Projektbibel](docs/Projektbibel.md) · [Grafikbibel](docs/Grafikbibel.md) · [Kampf](docs/Kampf.md) · [Balancing und Admin](docs/Balance-und-Labor.md) · [Android](docs/Android.md) · [Testprotokoll und Aufgaben](docs/Testprotokoll-0.1.2.md) · [Assets](docs/Assets.md) · [Roadmap](docs/Roadmap.md)

## Tests
Nach dem Import die nachstehenden Suites ohne Fenster ausführen. Für Screenshots ist eine grafische Sitzung nötig. OB_SHOTS kann auf ein vorhandenes Ausgabeverzeichnis zeigen.

```bash
godot --headless --import
for suite in choir opal salt rain wind atlas ridge travel tin reeds ford gate village skills artisan sky model field admin fx routes save_v3 professions bestiary gather_route gather_hud pond away touch workbench inventory; do godot --headless -s tests/${suite}_test.gd || exit 1; done
godot --headless -s tests/play.gd
godot --headless -s tests/lifecycle.gd
```

## Änderungen nach dem ersten internen QA-10-Paket

- Im Beutel öffnen **Taschen** die Filter für Mindestseltenheit, Typ und Duplikate. Die erste gespeicherte Ansicht ist frei. Drei weitere kosten nacheinander 10, 20 und 30 Holz. Das bisherige Inventar bleibt unbegrenzt. **Mehrfach** öffnet Stapeltransfer und Verkauf. [Speicherformat und Verkaufsregeln](docs/QA-0.2.0-qa.10.md).
- Im Reisemenü unter **Automatisierung** lässt sich die Rotation einschalten. Gleichrangige, einsatzbereite Techniken wechseln in der Reihenfolge der Leiste. Manuelle Eingaben verschieben die Rotation nicht. Der Offline-Kampf bleibt vereinfacht.
- Die orange Ader in der Sternmine liefert Morgenkupfer. Erforderlich sind Bergbau 3 und Abbaukraft 3. Die Abbaukraft ergibt sich aus 1 + Werkzeugqualität + Werkzeugstufe + Mehrertrag-Talentrang + Rüstungsfamilie. Im Berufsbuch unter Bergbau lassen sich zwei Morgenkupfer zu zehn Erz verarbeiten. Alle Schwellen und Umrechnungspreise sind Arbeitswerte.
- Im Adminlabor unter Berufe gibt es getrennte Szenarien für die Taschen, die Rotation und den Kupferabbau. Der Laborstand wird beim Verlassen verworfen.
- **Kupferklamm** ab Bergbau 5 über das obere Tor der Sternmine. Die tiefen Adern verlangen Abbaukraft 4 und liefern doppelt so viel Kupfer. Das Osttor führt zurück. Ab dem ersten Besuch kann die Klamm auch über die Karte erreicht werden. Gebiet 5 setzt das neue Speicherformat 6 voraus. Alte v5-Spielstände werden beim ersten Schreiben als .v5 archiviert.

## QA 12 · Die letzte Schicht und Kōs Tor

Auf der oberen Brücke der Kupferklamm hat Lampenwart Puk ein kleines Problem mit seinem Schloss. Im Glockenschrein das Tor rechts antippen, eine Stufe wählen und bestätigen. Der Auto-Kampf kann danach übernehmen. Wer das Gebiet verlässt oder die Partie unterbricht, beendet den Versuch. Das Labor bietet unter Welt die Szenarien Puk und Boss-Tor.

[Technische Prüfung und Klassenvergleich](docs/QA-0.2.0-qa.12.md)

## QA 13 · Weidenfurt
Mit Fischerei 2 am Bambuspfad die obere Abzweigung nehmen. In der Weidenfurt am Ufer die Glanzfliege ausprobieren. Frau Rei interessiert sich für drei Weidensilber im Fangbuch. Über das Westtor geht es zurück. Im Testlabor unter Welt ist der Ort direkt erreichbar.

Am Tor von Kō kann die Trankschwelle für einen einzelnen Versuch angepasst werden. [Vergleichskämpfe](docs/QA-Windlaeufer.md) · [Prüfbericht Weidenfurt](docs/QA-0.2.0-qa.13.md)

## QA 14 · Schilfbogen
Am Ostufer der Weidenfurt führt der Weg unter die drei Steinbögen. Halmhüpfer und Dochtmotten hinterlassen gelegentlich Schilfseide. Nach der Fischzählung webt Frau Rei in der Furt aus 24 Einheiten ein Schutzsiegel für die Schmiede. Das Bestiarium zeigt die Fundchancen und die bisherige Ausbeute. Im Labor unter Welt öffnet **Weben** die Testkopie direkt bei Frau Rei.

[Migration, Tests und Ertragsmessung](docs/QA-0.2.0-qa.14.md)

## QA 15 · Zinngewölbe

Ab Bergbau 8 öffnet sich der Westweg der Kupferklamm. Die linke Mondzinnader erfordert Abbaukraft 5. Rechts gibt es ab Kraft 7 die doppelte Menge. Am Ofen in der Mitte kann jede Figur aus Morgenkupfer und Mondzinn eine Bronzefassung in drei Rängen gießen. Jeder Rang erhöht die Abbaukraft um eins. Material aus dem Lager muss zuvor in den Beutel. Im Labor führt Welt → zweite Ortsseite → Zinngewölbe zu einer Kopie mit Material für alle drei Ränge.

[Prüfergebnisse und Grenzen](docs/QA-0.2.0-qa.15.md)

## QA 16 · Harzkamm

Im Aprikosenhain erreicht man mit Holzfällen 3 über den oberen Steg den Harzkamm. Die äußeren Kiefern bringen mehr Holz, die mittlere liefert öfter Harz. Im Berufsbuch unter Holzfällen werden aus vier Baumharz und einem Fisch drei Heiltränke. Der Knopf für den Nebenweg erscheint nach Ende der laufenden Sammelarbeit wieder.

Die Karte zeigt entdeckte Nebenwege auf mehreren Seiten. Beim Öffnen ist der aktuelle Ort ausgewählt. [Prüfbericht zu Harzkamm und Reiseansicht](docs/QA-0.2.0-qa.16.md)

## QA 17 · Bestiarium

Die Pfeile blättern durch Seiten mit bis zu sieben Arten. Beim Öffnen ist eine bereits entdeckte Art des aktuellen Gebiets ausgewählt, sofern vorhanden. Fragezeichen verbergen unbekannte Arten. [Prüfbericht](docs/QA-0.2.0-qa.17.md)

## QA 18 · Windbruch

Im Spiel oben rechts **Admin → Welt → Windbruch-Test** wählen. Die Testkopie erhält mindestens Stufe 18, volle LP und MP, Heiltränke, sechs Sturmfedern und vier Harz. Auto-Kampf ist aktiv. Im Beutel unter **Vorräte → Sturmfeder → Buch binden** entsteht ein Technikbuch. Über **Test → Labor verlassen** geht es zurück zur ursprünglichen Figur. Auf dem regulären Weg folgt der Windbruch östlich des Harzkamms.

[Playtest und technische Prüfung](docs/QA-0.2.0-qa.18.md)

## QA 19 · Regengrotte

Ab Fischerei 5 führt der obere Steg am Nebelsteg zur Regengrotte. Im Fangbuch Mondwurm und Mitte wählen. Nach drei Glasgrundeln die Glocke bei Regen und bei Nebel anschlagen, in beliebiger Reihenfolge. Die Fische bleiben im Beutel.

Für einen schnellen Einstieg **Admin → Welt → Ortsseite 3/3 → Regengrotte** wählen. Die Testkopie startet mit passender Fischerei, Köder, Tiefe und Regen. Nebel lässt sich über **Test → Himmel** einstellen.

[Prüfprotokoll QA 19](docs/QA-0.2.0-qa.19.md)

## QA 20 · Salzterrassen

Die ausgelieferte Test-App ONEBOUND Delta hat eigene Slots. QA 19 installiert lassen. Über Admin → Welt → Ortsseite 3/3 → Salzterrassen startet eine Testkopie mit Auto-Kampf. Beutel → Vorräte → Rosensalz → Einlegen verarbeitet vier Salz und zwei Fische zu vier Heiltränken. Der reguläre Zugang liegt östlich der Regengrotte und verlangt Fischerei 5.

[Prüfprotokoll QA 20](docs/QA-0.2.0-qa.20.md)

## QA 21 · Glutstollen

Im Zinngewölbe führt der Westweg ab Bergbau 12 zu zwei Feueropal-Adern. Abbaukraft 8 genügt für die westliche Ader. Die östliche liefert ab Kraft 11 den doppelten Ertrag. Im Beutel unter Vorräte → Feueropal → Siegel formen lassen sich 120 Feueropale und eine Rune zu einem Schmiedesiegel verarbeiten.

**Admin → Welt → Ortsseite 3/3 → Glutstollen** öffnet eine Testkopie mit passender Spitzhacke und Zutaten. Die ausgelieferte APK ist für die Delta-Installation von QA 20 signiert. QA 19 behält ihre eigenen Slots.

[Prüfprotokoll QA 21](docs/QA-0.2.0-qa.21.md)

## QA 22 · Aschenchor

Ab Bergbau 12 durch den Glutstollen nach Westen gehen. In der Kammer stehen Kampf und Heilung zur Verfügung. Rußwidder und Chorlichter lassen Echoasche fallen. Unter Beutel → Vorräte → Echoasche → Rune prägen werden 12 Echoasche und 40 Feueropale zu einer Rune. Der Rückweg führt nach Osten.

**Admin → Welt → Ortsseite 3/3 → Aschenchor** startet eine Testkopie auf mindestens Stufe 26 mit Auto-Kampf und Zutaten. Die Delta-APK ist mit demselben Zertifikat wie QA 21 signiert.

[Prüfprotokoll QA 22](docs/QA-0.2.0-qa.22.md)
