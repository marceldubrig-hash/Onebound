# ONEBOUND auf Android • Admin-Build 0.1.1

## Paket und Speicher

Das Testpaket `com.onebound.admin` mit Versionscode 2 ist für ARM64-Geräte ab Android 7.0 (API 24) vorgesehen. Das Ziel ist API 36. Es hat eine eigene App-ID, damit die M1-App `com.onebound.prototype` mit ihren Daten erhalten bleibt. Beide Apps können gleichzeitig installiert sein. Der Build übernimmt keine M1-Spielstände. Für den Admin-Build ist keine Netzwerkberechtigung vorgesehen.

Ein APK-Update unter derselben App-ID benötigt dieselbe Signatur. Der lokale Testschlüssel ist privat und außerhalb des Projekts. Die CI erstellt pro Lauf einen neuen Debug-Schlüssel. Deshalb sind CI-Builds nicht als direkt installierbare Updates früherer Builds gedacht. Eine Deinstallation löscht den lokalen App-Speicher. Für dauerhafte Tests rechtzeitig einen stabilen privaten Signierschlüssel einrichten.

## Erstellen

1. Godot 4.8 stable mit passenden Android-Exportvorlagen installieren. Unter Linux liegen android_debug.apk und android_release.apk in `~/.local/share/godot/export_templates/4.8.stable/`.
2. JDK 21, Android SDK Platform 36, Build-Tools 36.1.0, Platform-Tools und Command-line Tools latest einrichten. Im Godot-Editor die Pfade zum JDK und SDK sowie den Debug-Keystore setzen. Details zur Linux-Einrichtung stehen im Workflow.
3. Im Projektstamm ausführen. Die Ausgabe liegt eine Ebene über dem Projekt.

```sh
godot --headless --import
godot --headless --export-debug Android ../ONEBOUND-0.1.1-admin.apk
tools="$ANDROID_HOME/build-tools/36.1.0"
"$tools/apksigner" verify --verbose ../ONEBOUND-0.1.1-admin.apk
"$tools/zipalign" -c -P 16 4 ../ONEBOUND-0.1.1-admin.apk
"$tools/aapt" dump badging ../ONEBOUND-0.1.1-admin.apk
```

Der manuell startbare GitHub-Workflow `ONEBOUND Android Admin` importiert Ressourcen, startet das Spiel kurz ohne Grafik, exportiert, prüft und archiviert die APK sieben Tage als Job-Artefakt. Er benötigt keine Release-Schlüssel. Nur für lokale Tests verwenden. Vor einem öffentlichen Release das Admin-Feature und den Zugriff auf die Testfunktionen aus dem Produkt entfernen und einen eigenen Release-Export einrichten.

## Ausstehende Geräteprüfung

- Auf einem Fold7 APK öffnen, Installation bestätigen, anschließend im Flugmodus kalt starten.
- Beide Displays im Spiel, im Editor für Figuren, während eines Kampfes und mit geöffnetem Admin-Panel durch mehrfaches Auf- und Zuklappen prüfen. Touch-Ziele, Safe Areas, Tastatur, Zurück-Geste und den Erhalt des aktiven Slots kontrollieren.
- Während des Speicherns und einer Belohnung in den Hintergrund wechseln. App wiederaufnehmen und erneut starten. Für denselben Zeitraum darf nur eine Gutschrift erscheinen.
- Leistung und Temperatur bei einem längeren automatischen Kampf protokollieren.

Die Prüfung der Signatur und der Manifestdaten ersetzt keinen Installationstest.
