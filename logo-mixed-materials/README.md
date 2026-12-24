# Erfindergeist Jülich – Schriftzug im Rahmen

Ein Wandschild mit dem Schriftzug **„Erfindergeist Jülich“** in einem organisch geformten Holzrahmen. Oben links sitzen zwei Zahnräder, die sich drehen lassen, oben rechts die Glühbirne aus unserem Logo. Das ganze Modell ist parametrisch in [OpenSCAD](https://openscad.org) aufgebaut. Ein Skript erzeugt daraus alle Dateien für CNC-Fräse und 3D-Drucker.

| Teil | Was | Material / Fertigung |
|---|---|---|
| **A** | Rahmen | Holz 12 mm (`frame_t`), CNC, nur von oben in einer Aufspannung |
| **B** | Platte links „Erfindergeist“, Schrift 3 mm erhaben | Holz 7 mm, CNC (V-Carve) |
| **C** | Platte rechts „Jülich“ | PLA zweifarbig: Platte dunkelbraun, Schrift signalgelb (RAL 1003) |
| **E** | 2 Zahnräder (16 und 12 Zähne, Evolventen-Profil) | 3D-Druck oder CNC, 8 mm |
| **F** | Glühbirne als Einleger | PLA einfarbig |

Außenmaß ohne die überstehenden Zahnräder und die Glühbirne: 500 × 160 × 12 mm.

Die Plattenstärke von B und C ergibt sich aus der Rahmenstärke, so dass die Schrift immer `text_recess` = 2 mm hinter der Rahmenvorderkante liegt:

```
plate_t = frame_t − ledge_t − relief − text_recess  →  12 − 3 − 3 − 2 = 4 mm
```

Platte B wird also aus `plate_t + relief` = 7 mm Material gefräst, Platte C ist 7 mm hoch.

## Voraussetzungen

| Werkzeug | Wofür |
|---|---|
| [OpenSCAD](https://openscad.org) ab 2021.01 | Modell und Export |
| Python 3 | `stl_zu_3mf.py` und `fraesplan.py` (nur Standardbibliothek) |
| `rsvg-convert` (Paket librsvg) | Fräsplan als PDF in `export.sh` |
| [shapely](https://pypi.org/project/shapely/) und [Inkscape](https://inkscape.org) ab 1.0 | nur für `vereinfache_logo.py` (`pip install shapely`) |
| PrusaSlicer | zum Drucken (optional zum Prüfen) |

Die Skripte sind für Linux und macOS geschrieben. Unter Windows funktionieren sie mit WSL oder Git Bash.

## Schnellstart

```bash
git clone <repo-url>
cd logo
./export.sh
```

Danach liegen alle Fertigungsdateien im Ordner `out/`.

Zum Anschauen und Anpassen öffnest du `erfindergeist_rahmen.scad` in OpenSCAD:
- **F5** zeigt die Gesamtansicht.
- Über den **Customizer** (Fenster → Customizer) lassen sich alle Parameter ändern.
- Mit `part` wählst du ein einzelnes Teil aus.

> Für die Gesamtansicht reicht F5 (dauert unter einer Sekunde). Das vollständige Rendern mit F6 dauert in OpenSCAD 2021 mehrere Minuten, weil alle Teile zu einem Körper vereinigt werden. Einzelne Teile rendern schnell.

## Die Skripte

### `export.sh` – alle Fertigungsdateien erzeugen

```bash
./export.sh
```

- Löscht `out/` und erzeugt alle Dateien neu (dauert etwa 25 s).
- Liest Tiefen und Materialstärken aus dem Modell und schreibt sie in die Dateinamen, z. B. `A3_tasche_platten_9mm.dxf`. Nach einer Änderung von `frame_t` stimmen die Namen deshalb automatisch.
- **Prüft vorher**, ob der Schriftzug die Zahnrad- oder Glühbirnen-Bereiche berührt. Ist das der Fall, bricht das Skript mit einer Fehlermeldung ab. Dann `logo_w` oder `logo_off` verkleinern bzw. verschieben.
- Fügt die beiden Teile von Platte C automatisch zu einer zweifarbigen 3MF-Datei zusammen (siehe unten).

Die Extruder für Platte C stehen in `export.sh` beim Aufruf von `stl_zu_3mf.py` (`:1:` und `:2:`). Passe sie an deine INDX-Kopfbelegung an, dann stimmen sie bei jedem neuen Export gleich.

### `stl_zu_3mf.py` – mehrfarbiges Druckteil für PrusaSlicer

OpenSCAD 2021 kann keine 3MF-Dateien mit mehreren Teilen schreiben. Dieses Skript fügt mehrere STL-Dateien zu **einem Objekt** in einer PrusaSlicer-3MF zusammen:
- Jede STL wird ein eigenes Teil mit eigenem Extruder.
- Die Lage der Teile zueinander bleibt erhalten.
- Das Objekt wird mittig auf das Druckbett gelegt.

```bash
python3 stl_zu_3mf.py AUS.3mf OBJEKTNAME NAME:EXTRUDER:DATEI.stl [NAME:EXTRUDER:DATEI.stl ...]

# Beispiel (so ruft export.sh es auf):
python3 stl_zu_3mf.py out/C_juelich_2farbig.3mf "C Juelich" \
    "Grundplatte dunkelbraun:1:out/C_grundplatte.stl" \
    "Schrift signalgelb:2:out/C_schrift.stl"
```

Funktioniert nur mit ASCII-STL, wie OpenSCAD sie schreibt. Die Bettmitte ist im Skript auf den Prusa Core One eingestellt (`BED_CENTER`).

### `vereinfache_logo.py` – Logo für schnelles Rendern verkleinern

OpenSCAD zerlegt die Kurven des Schriftzug-SVG in rund 19 000 Punkte, was das Rendern stark bremst. Das Skript reduziert die Punktzahl auf etwa 2 600. Die Abweichung liegt bei 0,02 mm, das ist nicht sichtbar. Vorher vereinigt es den Pfad mit Inkscape: In der Schreibschrift überlappen sich die Buchstaben, ohne diesen Schritt entstünden dort Löcher im Text.

```bash
python3 vereinfache_logo.py logo_typeface_only_wide.svg logo_schriftzug_vereinfacht.svg 0.01
```

Das musst du nur ausführen, wenn sich das Original-Logo ändert. Gib danach die neue Bounding-Box, die das Skript ausgibt, in `logo_bb` in der `.scad`-Datei ein. Liegt die Lücke zwischen „Erfindergeist“ und „Jülich“ anders, musst du auch `split_u` und `split_a` anpassen.

## Ausgabedateien (`out/`)

### Teil A – Rahmen (CNC)

Alles wird von oben gefräst, in einer Aufspannung. Reihenfolge von flach nach tief, die Außenkontur zum Schluss:

| Datei | Arbeitsgang |
|---|---|
| `A1_tasche_zahnraeder_4mm.dxf` | Tasche 4 mm |
| `A2_tasche_gluehbirne_3mm.dxf` | Taschen 3 mm (1/8"-Fräser) |
| `A3_tasche_platten_9mm.dxf` | Tasche 9 mm (`frame_t − ledge_t`), nur der Ring über dem Steg (A5 ist eine Insel). Darunter bleibt ein 3 mm Auflagesteg. |
| `A4_bohrung_M4_durch.dxf` | Bohrungen 4 mm, durch |
| `A5_durchbruch_innen_durch.dxf` | Durchbruch innerhalb des Stegs |
| `A6_aussenkontur_durch.dxf` | Außenkontur, durch |
| `A_rahmen.stl` | 3D-Modell zur Kontrolle oder für 3D-CAM |
| `A_fraesplan.pdf` / `.svg` | Fräsplan zum Ausdrucken: Außenmaße, Nullpunkt, Tiefe, Fräser und Estlcam-Werkzeug je Arbeitsgang, Koordinaten der Bohrungen |
| `A_alle_ebenen.dxf` | alle Konturen A1–A6 in einer Datei, ein Layer pro Arbeitsgang (Name enthält die Tiefe) |

### Teil B – Platte „Erfindergeist“ (CNC, 7-mm-Platte)

| Datei | Arbeitsgang |
|---|---|
| `B2_schrift_vcarve_3mm.dxf` | V-Carve mit flachem Boden in 3 mm Tiefe. Hintergrund mit 6-mm- oder 1/8"-Fräser ausräumen, Kanten mit dem 30°-V-Bit. |
| `B1_kontur_durchfraesen_7mm.dxf` | Kontur, durch |

### Teil C – Platte „Jülich“ (3D-Druck)

`C_juelich_2farbig.3mf` öffnest du in PrusaSlicer:
- Es ist **ein Objekt mit zwei Teilen**, Grundplatte (Extruder 1) und Schrift (Extruder 2).
- Die Lage stimmt schon, ausrichten ist nicht nötig.
- Ein anderer Kopf lässt sich in der Objektliste pro Teil in der Spalte „Extruder“ wählen.
- Die Schrift oben drucken. Gewechselt wird nur einmal, ab 4 mm Höhe (`plate_t`).

### Teil E – Zahnräder

`E1_…` und `E2_…` gibt es als STL zum Drucken und als DXF zum Fräsen. Drucken ist besser: Am Zahnfuß ist die Lücke nur etwa 3 mm breit, ein 1/8"-Fräser kommt dort nicht ganz hinein.

### Teil F – Glühbirne

`F_gluehbirne_einleger.stl` enthält 10 Einleger. Einfarbig drucken und in die Taschen des Rahmens kleben. Sie stehen 2 mm vor.

## Montage

1. Die M4-Gewindestangen (2 Stück, etwa 30 mm) von vorn in die Bohrungen einkleben.
2. Die Zahnräder aufstecken und mit Unterlegscheibe und Hutmutter locker sichern. Sie drehen frei, weil die Bohrung 4,3 mm groß ist.
3. Die Glühbirnen-Einleger in ihre Taschen kleben.
4. Platten B und C von vorn einlegen. Sie liegen auf dem Steg.
5. Die Platten mit dem Steg verkleben oder von hinten mit kurzen Schrauben durch den Steg befestigen. Sie dürfen höchstens Steg + Platte − 1 mm lang sein (3 + 4 − 1 = 6 mm, z. B. 3 × 6 mm), sonst kommen sie vorn heraus. Sonst fallen sie an der Wand nach vorn heraus.

## Wichtige Parameter

Alle Parameter stehen oben in `erfindergeist_rahmen.scad`, gruppiert für den OpenSCAD-Customizer.

| Parameter | Bedeutung |
|---|---|
| `outer_w`, `outer_h`, `wall`, `frame_t` | Rahmengröße, sichtbare Wandbreite, Rahmenstärke (die CNC fräst max. 20 mm tief). `frame_t` bestimmt auch die Stärke der Platten B und C. |
| `relief`, `text_recess` | Wie hoch die Schrift ist und wie weit sie hinter der Rahmenvorderkante liegt |
| `ledge_t`, `ledge_w` | Auflagesteg unten: Stärke und Breite |
| `logo_w`, `logo_off` | Breite und Position des Schriftzugs |
| `gear_in`, `gear_angle` | Lage der Zahnräder: wie weit sie über den Rand ragen und in welche Richtung |
| `bulb_h`, `bulb_pos` | Größe und Lage der Glühbirne (kleiner als 80 mm wird für den 1/8"-Fräser zu fein) |
| `organic_r` | Radius der Hohlkehlen an den Übergängen |
| `fit_gap`, `bulb_clr` | Passungsluft |
| `bed` | Druckbett. Die Datei prüft, ob Teil C darauf passt. |
| `export_rot` | Drehung aller exportierten Teile um Z (Standard 90°, nur Vielfache von 90). Alle DXF und STL werden gleich gedreht und passen deshalb zueinander. Die Gesamtansicht bleibt liegend. |

## Dateien im Repository

| Datei | Inhalt |
|---|---|
| `erfindergeist_rahmen.scad` | das parametrische Modell |
| `fraesplan.py` | erzeugt aus den A-DXF-Dateien den Fräsplan und die DXF mit allen Ebenen (wird von `export.sh` aufgerufen) |
| `export.sh` | erzeugt alle Fertigungsdateien in `out/` |
| `stl_zu_3mf.py` | STL-Dateien zu einer mehrfarbigen PrusaSlicer-3MF zusammenfügen |
| `vereinfache_logo.py` | Punktzahl des Schriftzug-SVG reduzieren |
| `logo_typeface_only_wide.svg` | Original-Schriftzug |
| `logo_schriftzug_vereinfacht.svg` | vereinfachte Kopie, wird vom Modell verwendet |
| `monochrom_logo.svg` | Glühbirnen-Logo |
