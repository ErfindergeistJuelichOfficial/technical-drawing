# CLAUDE.md

Parametrisches OpenSCAD-Modell eines Wandschilds „Erfindergeist Jülich“: Holzrahmen (CNC), zwei Schriftplatten (CNC bzw. Zweifarbdruck), Zahnräder und Glühbirnen-Einleger (Druck). Die Nutzung ist in README.md beschrieben.

## Bei jeder Änderung mitpflegen

Das Modell, die Skripte und die Doku hängen zusammen. Prüfe nach jeder Änderung, ob Folgendes angepasst werden muss:

- **`export.sh`**: wenn in der `.scad` ein `part` dazukommt, umbenannt wird oder wegfällt. Tiefen und Stärken in Dateinamen (`pocket`, `stock_b`) liest `export.sh` aus der `EXPORT`-Echo-Zeile der `.scad`. Neue maßabhängige Namen dort ergänzen, nicht fest in `export.sh` eintragen. Dieselbe Zeile liefert die Tiefen für `fraesplan.py`. Ändern sich Arbeitsgänge oder Fräser von Teil A, die Liste `OPS` in `fraesplan.py` anpassen.
- **`README.md`**: die Tabellen für Teile, Ausgabedateien (Fräsreihenfolge), Montage und Parameter, außerdem Maße im Text (z. B. Außenmaß, Steg, Einleger-Anzahl).
- **Die `part`-Liste** in der Customizer-Zeile der `.scad` muss zu den `if (part == …)`-Zweigen am Dateiende passen.
- **`CLAUDE.md`**: diese Datei, wenn sich Randbedingungen oder Abläufe ändern.
- **Skripte** (`stl_zu_3mf.py`, `vereinfache_logo.py`, `fraesplan.py`): Docstring und Aufrufbeispiel aktuell halten. Ändert sich ein Aufruf, auch README und `export.sh` anpassen.

## Prüfen

- Nach Änderungen `./export.sh` ausführen. Das Skript muss ohne `WARNING`/`ERROR` durchlaufen, die Überschneidungsprüfung (`check_overlap`) muss bestehen.
- Teil C kann zusätzlich mit `prusa-slicer --info out/C_juelich_2farbig.3mf` geprüft werden: ein Objekt, `manifold = yes`.
- Ergebnisse optisch kontrollieren. Dazu PNG-Renderings mit `openscad -o x.png --camera=… --render` erzeugen und ansehen. Die Vorschau-Bilder `vorschau*.png` sind per `.gitignore` ausgeschlossen.

## Randbedingungen der Fertigung

- **CNC:** max. 20 mm Frästiefe. Teil A wird **nur von oben** in **einer Aufspannung** gefräst: kein Umdrehen, kein T-Nut-Fräser, keine Hinterschneidungen. Die Platten liegen deshalb von vorn eingelegt auf einem Steg unten.
- **Fräser:** V-Bit 30° (6 mm), Schaftfräser 1/8" (3,175 mm) und 6 mm. Innenradien ≥ 1,6 mm (1/8") bzw. `pocket_r` = 3,2 mm (6 mm). Taschenbreiten müssen größer als der Fräser sein, deshalb ist die Glühbirne mindestens 80 mm hoch.
- **Drucker:** Prusa Core One, Bett 250 × 220 mm, INDX mit 8 Köpfen. Teil C muss aufs Bett passen (`assert` in der `.scad`).
- **Farben:** Dunkelbraun und Signalgelb RAL 1003 (`#F9A800`, CI-Gelb).

## Technische Fallstricke

- **Abgeleitete Stärken:** `plate_t = frame_t − ledge_t − relief − text_recess`. Die Plattenstärke von B und C nie fest setzen, sonst passt sie nicht mehr zu `frame_t`. Ein `assert` verlangt `plate_t ≥ 4`.
- **OpenSCAD 2021.01** (lokal installiert): kein Manifold-Backend, CGAL ist langsam. 3MF-Export kennt keine Teile und keine Farben, deshalb gibt es `stl_zu_3mf.py`.
- **Schriftzug:** Das Modell nutzt `logo_schriftzug_vereinfacht.svg`, nicht das Original. `logo_bb` (Bounding-Box) und `split_u`/`split_a` (Trennlinie B/C) beziehen sich auf diese Koordinaten. Ändert sich das SVG, müssen sie neu bestimmt werden.
- **Offset-Paar:** `logo2d()` enthält `offset(r=-0.05) offset(r=0.05)`. Ohne das ist das Mesh nicht geschlossen und die Vereinigung in B3d schlägt fehl.
- **Kreisauflösung:** global `$fa`/`$fs` statt `$fn`. Ein großes `$fn` vervielfacht die Punkte bei kleinen `offset(r=…)` und macht das Rendern sehr langsam.
- **Zahnräder:** Evolventen-Profil, `place_g1`/`place_g2` drehen sie so, dass die Zähne ineinandergreifen. Wenn sich `gear_z2` oder `gear_angle` ändert, das Ineinandergreifen optisch prüfen.

## Arbeitsweise

- Commits nur auf Nachfrage.
- Der Ordner `out/` wird generiert und nicht eingecheckt.
