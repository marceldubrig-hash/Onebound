# Beute und Bestiarium: Grundlage für 0.2.0

- Gegner-ID ist unabhängig von Anzeigename; die bisherigen sieben Abschusszähler bleiben erhalten. Neu gemessene Drops beginnen beim ersten neuen Kampf. Historische Abschüsse erfassen keine rückwirkend geschätzte Beute.
- Echtgeldfreie Belohnung, Wahrscheinlichkeiten, Bossgarantie und RNG-Reihenfolge bleiben wie in 0.1.2. Die bisherige Rüstungsausbeute als Freischaltbit bleibt; der Zähler zählt erfolgreiche Rüstungswürfe, auch wenn die Rüstung bereits bekannt war.
- Online-Kämpfe erzeugen animierte Kopien der tatsächlich gutgeschriebenen Beute. Die Animation besteht nur aus Anzeigen, niemals einer weiteren Belohnung. Offline-Beute führt dieselben Messzähler beim bestehenden Spielstand-Commit fort, ohne visuelle Kopien zu erzeugen.
- Forschungsränge bei 5 / 20 / 75 Abschüssen. Noch keine neuen Kampfmultiplikatoren, Mutationen, Drop-Rezepte, Eintragsgeschichte oder Geheimaufträge. Die Ränge und Dimensionen sind technische Startwerte.
- Headless-Nachweis: `godot --headless -s tests/bestiary_test.gd`; Fold7-Wirkung und Klang separat prüfen.
