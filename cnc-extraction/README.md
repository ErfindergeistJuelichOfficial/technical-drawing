# CNC-Absaugung für Sorotec SFM 1000 mit Bosch Click&Clean

Absaughaube für die Sorotec-CNC im Erfindergeist. Sie wird unter den Spindelhalter geschraubt, die Glocke hält per Magnet und lässt sich zum Werkzeugwechsel nach unten abziehen. Der Staubsaugerschlauch (Bosch GAS 35, Click&Clean) wird oben eingesteckt und rastet ein.


## Hardware

| Komponente | Typ |
|---|---|
| CNC | Sorotec (Bausatz) |
| Fräsmotor | Sorotec SFM 1000 PV-ER (ZSP.MA988415), Spannhals Ø43, ER16 |
| Spindelhalter | Spindle Holder 43, Spannhals Ø43 |
| Staubsauger | Bosch GAS 35, Schlauch mit Click&Clean-Muffe |

## Teile

| Teil | Datei | Material | Funktion |
|---|---|---|---|
| A – Montageplatte | `out/absaugung_teilA_mount.stl` | PETG / PLA | wird unter den Spindelhalter geschraubt |
| B – Saugglocke | `out/absaugung_teilB_glocke.stl` | PETG / PLA | Spiralkammer und Click&Clean-Buchse, oben offen (A ist der Deckel), hält magnetisch an A |
| B – Saugglocke V2 | `out/absaugung_teilB_glocke_v2.stl` | PETG / PLA | Alternative ohne Bürste, mit geschlossenem Boden |
| C – Bürste | `out/absaugung_teilC_buerste_15mm.stl` / `_25mm.stl` | TPU 95A | wird in die Nut von B gesteckt |

V2 verwendet dieselbe Montageplatte A und behält den oberen Bereich von B bei. `shroud_height` bestimmt die Höhe ab der Glockenoberkante (Unterseite von A) bis zur Unterseite des Bodens; der aktuelle Wert 25 mm ergibt bei `mount_t = 5` die Bodenhöhe z = −30 mm. Der Boden ist 2 mm dick und hat eine Ø25-mm-Öffnung; bei `nut_d = 22` bleiben 1,5 mm radialer Abstand zur Spannmutter. Acht gekrümmte, gedrehte Leitflächen führen die Luft in die bestehende Spiralkammer und enden immer 1 mm unter der Glockenoberseite. Zum Drucken liegt der geschlossene Boden auf dem Bett; die Leitflächen wachsen daraus nach oben. Der Luftstrom ist konstruktiv geführt, aber die tatsächliche Saugleistung muss im Einsatz geprüft werden.

Zur Kontrolle in OpenSCAD: `part = "ghost"` zeigt nur die Maschinen-Geister. `shroud_opacity` stellt die Deckkraft der Glocke in den Ansichten `assembly`, `shroud` und `section` ein (0 = durchsichtig, 1 = undurchsichtig).

Bürstenlänge: **15 mm** für Fräser mit ca. 10 mm Auskraglänge, **25 mm** für ca. 20 mm.

Vor der ersten Bürste das Teststück `out/absaugung_teilC_buerste_test.stl` drucken (45 mm breit, ca. 5 g). Es passt hinten in die Nut von B und zeigt, ob die Zunge hält und die Lamellen weich genug sind.

## Kaufteile

- **2× M5×12 Senkkopf** (DIN 7991 / ISO 10642). Sie gehen in die zwei hinteren M5-Gewinde an der Unterseite des Halters, Abstand 42 mm.
- **12× Neodym-Magnet 10×2 mm**, je 6 in Teil A und Teil B. In B sitzen sie in Ohren außen an der Wand.
- Kleber für die Magnete, z. B. Sekundenkleber. Die Taschen haben 0,2 mm Spiel.

### Magnete richtig einsetzen

Die Magnete in A und B müssen sich **anziehen**:
1. Alle 6 Magnete in **Teil A** mit **derselben Polseite nach außen** einkleben, also zur Seite, die später auf B liegt.
2. Für **Teil B** jeden Magneten vor dem Einkleben an den gegenüberliegenden Magneten in A halten. Dann mit der Seite nach außen einkleben, die zu A zeigt.
3. Erst trocken zusammenstecken und testen, dann den Kleber aushärten lassen.

Eine Feder oben auf B greift in eine Nut in A. Sie zentriert die Glocke und dichtet den Spalt ab. An den beiden Schrauben ist sie unterbrochen, damit sie nicht gegen die Senkköpfe stößt.

## Drucken

| Teil | Lage | Hinweise |
|---|---|---|
| A | Seite zum Halter auf dem Bett | Magnettaschen und Dichtnut zeigen nach oben, stützenfrei |
| B | Bürstenrand auf dem Bett, Buchse oben | stützenfrei, alle Unterseiten 45°; 3–4 Wände, 15–20 % Infill. Meldet der Slicer Überhänge am Nutdach (45°-Treppe) oder an den Rastfenstern: ignorieren |
| C | Zunge auf dem Bett, Lamellen wachsen nach oben | TPU 95A (vorher trocknen), 0,2 mm Schicht, 20–25 mm/s, wenig Retract |

## Montage

1. Teil A mit den 2 Senkkopfschrauben von unten an den Spindelhalter schrauben. Die gerade Kante zeigt zur Maschine (Z-Platte).
2. Bürste C in die Nut von B drücken.
3. B von unten an A setzen. Feder und Magnete richten die Glocke aus.
4. Schlauch von oben in die Buchse stecken, bis der Click-Ring hörbar einrastet. Den Schlauch zusätzlich mit Kabelbinder am Motor fixieren.

**Werkzeugwechsel:** B nach unten abziehen, A bleibt montiert.

## STL erzeugen

Benötigt [OpenSCAD](https://openscad.org) (getestet mit 2021.01). Die Modellmaße stehen in `dust_shroud.scad` und lassen sich im Customizer oder direkt im Code anpassen.

```bash
./export.sh
```

Das Skript schreibt alle STL-Dateien nach `out/`. Weitere Ansichten über `part`:
- `assembly`: Zusammenbau, mit Halter, Motor, U-Teil, Z-Platte, Knopf und Schlauchmuffe als Geister
- `section`: Schnitt
- `print`: A und B druckfertig nebeneinander

`dust_brush.scad` übernimmt Kontur und Nutmaße per `use <dust_shroud.scad>`. Änderungen an den **Standardwerten** in `dust_shroud.scad` gelten automatisch auch für die Bürste. Presets aus dem Customizer werden nicht übernommen.

## Feste Anschlussmaße

Die folgenden Werte bilden die Schnittstelle zum Spindle Holder 43 und sind keine Schätzwerte. Nur für einen anderen Halter ändern:

| Maß | Wert | Bedeutung |
|---|---:|---|
| `holder_w` | 80 mm | Halterbreite |
| `holder_t` | 20 mm | Halterdicke |
| `holder_bore_y` | 45 mm | Spindelachse von der geraden Rückseite |
| `holder_top_r` | 37 mm | vorderer Radius (82 mm Außenmaß minus 45 mm Achsabstand) |
| `m5_holes_back` | ±21 mm x, −30 mm y | zwei hintere Gewinde, 42 mm Abstand und 15 mm von der Rückseite |
| `m5_holes_r26` | R26, 90° / 210° / 330° | drei weitere Gewinde an der Unterseite |

Die übrigen Werte sind Modellentscheidungen, Einstellwerte oder Schätzungen. Insbesondere `u_side_t`, `u_side_bottom_z`, `nose_d` und `cuff_d` sind nicht als feste Haltermaße zu verstehen.

## Wichtige Parameter (`dust_shroud.scad`)

Die Namen zeigen, wozu ein Parameter gehört: `mount_*` = Teil A, `shroud_*` = Teil B, `socket_*` = Click&Clean-Buchse, `magnet_*` / `brush_*` = Kaufteile bzw. Bürste. Die übrigen beschreiben Maschine und Motor.

| Parameter | Wert | Bedeutung |
|---|---|---|
| `head_clearance` | 36 | Halterunterseite bis Unterkante Spannmutter (gemessen), daraus ergibt sich die Höhe der Glocke |
| `nose_d` | 47 | Ø des schwarzen Motor-Rings unter dem Halter (**geschätzt**) |
| `socket_dist` | 78 | Abstand Buchse zur Spindelachse (Platz für den Knopf am Motor) |
| `cuff_d` | 56 | Außen-Ø der Schlauchmuffe (**geschätzt**, nur für die Kollisionsprüfung) |
| `spin_cw` | true | Drehrichtung der Spindel von oben gesehen, bestimmt die Richtung der Spirale |
| `shroud_volute_r0` / `_r1` | 30 / 45 | Spiralradius an der Zunge / am Kanal |
| `magnet_d` / `magnet_h` | 10 / 2 | Magnetgröße |
| `magnet_angles` | 120, 62, 10, −35, −145, 180 | Lage der 6 Magnet-Ohren (Grad, 90 = vorne zur Buchse) |
| `mount_t` | 5 | Dicke von Teil A (zugleich Deckel der Glocke) |
| `mount_back_w` | 80 | Breite der geraden Rückseite von Teil A |
| `mount_seal_clear` | 0,25 | Spiel der Dichtfeder in der Nut, falls B zu stramm oder zu locker sitzt |

In V2 (`dust-shroud-v2.scad`) bestimmt dagegen `shroud_height` die Glockenhöhe. `head_clearance` positioniert dort die dargestellte Spannmutter und legt die Glockenhöhe nicht fest.
| `shroud_wall` | 2,4 | Wandstärke der Glocke |
| `socket_*` | – | Maße und Geometrie der Click&Clean-Buchse |

## Funktionsweise

Der Fräser dreht im Uhrzeigersinn und schleudert die Späne tangential nach außen. Der Innenraum der Glocke ist deshalb als **Spirale** geformt, wie ein Lüftergehäuse. Die Luft kreist in Drehrichtung um den Fräser und nimmt die Späne zum Kanal und zur Buchse mit. Die Wand folgt der Spirale, deshalb gibt es keine toten Zwickel. Hinten zur Maschine ist die Glocke nur so weit abgeflacht, wie die Z-Platte es verlangt, ohne Rand und ohne massiven Block.

B hat oben keinen eigenen Deckel, Teil A schließt die Kammer ab. Nur unter der Buchse, wo A nicht hinreicht, hat B ein eigenes Deckelstück mit 45°-Unterseite. Dadurch braucht B keine Stützen und rund 40 % weniger Material als die Vorversion.

## Offene Punkte

- **`nose_d` nachmessen.** Die drei M5-Gewinde auf dem Lochkreis R26 nutzt Teil A derzeit nicht: Der Motor-Ring und die Magnete liegen zu nah daran. Das Modell nimmt ein Loch nur dann automatisch dazu, wenn es frei liegt. Dafür müsste `nose_d` kleiner als ca. 37 mm sein.
- **Außen-Ø der Schlauchmuffe nachmessen.** Ist sie kleiner, kann die Buchse näher an die Spindel (`socket_dist`).
- **Click-Rastung testen.** Am besten zuerst nur die Buchse drucken.
- **Bürste:** Mit dem Teststück prüfen. Lamellen zu hart oder zu weich: `row_t` (0,8 mm). Zunge zu stramm oder zu locker: `tongue_clear` und `barb`.

## Dateien in diesem Ordner

| Datei | Inhalt |
|---|---|
| `dust_shroud.scad` | Teil A und B (Hauptdatei) |
| `dust-shroud-v2.scad` | alternative, bürstenlose Saugglocke |
| `dust_brush.scad` | Teil C (Bürste) |
| `export.sh` | erzeugt alle STL-Dateien in `out/` |
