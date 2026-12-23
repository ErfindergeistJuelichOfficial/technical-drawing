# CLAUDE.md

Parametrische CNC-Absaughaube (OpenSCAD) für eine Sorotec-CNC mit Fräsmotor SFM 1000 PV-ER und Bosch GAS 35 (Click&Clean). Bedienung, Druck und Montage stehen in `README.md`. Hier steht, was man zum Weiterentwickeln wissen muss.

## Zusammenarbeit

- Antworten, Kommentare im Code und README auf Deutsch. README übersichtlich und kurz halten.
- Beim Optimieren keine vorhandenen Features verwerfen.
- Alles bleibt parametrisch, keine festen Maße in den Modulen.
- Die festen Anschlussmaße des Spindelhalters sind keine Schätzwerte; nur für einen anderen Halter ändern.
- Commits nur auf Nachfrage.

## Dateien

- `dust_shroud.scad`: Teil A `mount()` und Teil B `shroud()`
- `dust-shroud-v2.scad`: V2 mit unverändertem Teil A, geschlossener Boden und bis zu 8 gekrümmten Leitflächen
- `dust_brush.scad`: Teil C, Bürste aus TPU 95A, Längen 15 und 25 mm
- `out/absaugung_teil*.stl`: exportierte Druckteile, nach Geometrieänderungen neu erzeugen
- `export.sh`: erzeugt alle sechs STL-Dateien in `out/`

## Feste Anschlussmaße

Maße des Spindle Holder 43, die die Passung zu Teil A bestimmen:
- Halter: 80 mm breit, 20 mm dick; Spindelachse 45 mm von der Rückseite.
- Vorderer Halterradius: 37 mm.
- Zwei hintere M5-Gewinde: 42 mm Abstand, 15 mm von der Rückseite.
- Drei M5-Gewinde auf Lochkreis R26: bei 90°, 210° und 330°.

Diese Anschlussmaße nicht als Schätzwerte behandeln. Die U-Seitenstärke, ihre Unterkante, der Motor-Ring und die Schlauchmuffe sind dagegen Schätz- bzw. Anzeigemaße.

## Koordinaten

Ursprung = Spindelachse, z = 0 = Unterseite Spindelhalter, −z = Werkstück, −y = Maschine (Z-Platte), +y = vorne (Buchse).

## Parameternamen

| Präfix | gehört zu |
|---|---|
| `mount_*` | Teil A |
| `shroud_*` | Teil B |
| `socket_*` | Click&Clean-Buchse an Teil B |
| `magnet_*` | Magnete in A und B |
| `brush_*` | Bürstennut und Bürste |
| `holder_*`, `m5_holes_*`, `nose_*`, `u_*`, `zplate_*`, `button_*`, `cuff_*` | Maschine, Motor, Schlauch |

Neue Parameter nach diesem Schema benennen, kommentieren und in den passenden Customizer-Abschnitt setzen.

## Maße und Randbedingungen

**Gemessen, aus der Zeichnung oder vom Nutzer angegeben**
- Halterunterseite bis Unterkante Spannmutter: 36 mm, Dicke von Teil A eingerechnet. Mit 1 mm Reserve liegt die Glockenunterkante bei z = −35.
- M5-Gewinde in der Halterunterseite: 2× hinten (Abstand 42 mm), 3× auf R26. Genutzt werden nur die 2 hinteren, die anderen liegen zu nah am Motor-Ring.
- U-Teil: 102 mm zwischen den Seiten, sie ragen 20 mm nach vorne.
- Z-Platte: ragt 10 mm unter den Halter, im Modell 140 mm hoch und 50 mm tief.
- Knopf vorne am Motor: steht ca. 12 mm vor. Deshalb `socket_dist = 78`.

**Geschätzt, noch nachzumessen**
- `nose_d` 47 (schwarzer Motor-Ring), `cuff_d` 56 (Schlauchmuffe), `u_side_t`, `u_side_bottom_z`
- Drehrichtung im Uhrzeigersinn (`spin_cw`) ist angenommen, an der Maschine nicht geprüft.

## Konstruktionsentscheidungen

- **Buchse:** Der Click-Ring sitzt am Schlauch, Teil B braucht das Gegenstück mit zwei Rastfenstern. Sie steht senkrecht, vorne mittig.
- **Teil A (5 mm) ist der Deckel von B.** B ist oben offen und hat nur unter der Buchse ein eigenes Deckelstück (`front_lid()`). Das spart Stützen und Material.
- **A ist hinten gerade und breit** (`mount_back_w`), für Stabilität an den Schrauben.
- **Spirale (Volute):** Der Innenraum führt Luft und Späne in Drehrichtung zum Kanal. Gefräst wird hauptsächlich Holz, fein und grob.
- **Wand von B folgt überall der Spirale.** Der massive Block an der Rückseite wurde auf Wunsch entfernt, nicht wieder einbauen. Die Glocke bleibt vor `shroud_back_y` (Freiraum Z-Platte).
- **Bürstenrand:** außen 45°-Fase, kein 90°-Absatz.
- **6 Magnetpaare 10×2 mm:** in B in Ohren außen an der Wand, Lage über `magnet_angles`.
- **Feder auf B, Nut in A** (`seal2d()`) zentrieren und dichten, Zentrierstifte gibt es nicht mehr. An den Senkköpfen sind beide unterbrochen (`mount_seal_gap`), sonst stößt die Feder gegen die Schrauben.
- **Bürste:** Lamellen 0,8 mm dick (`row_t`, 2 Linien mit 0,4er Düse), damit TPU 95A weich genug ist (Steifigkeit ~ Dicke³), noch nicht erprobt. Der Nutzer hat nur TPU 95A. Teststück über `part="test"`.
- **Druck ohne Stützen:** B mit dem Bürstenrand auf dem Bett, Unterseiten höchstens 45°. Ausnahmen: Nutdach als 45°-Treppe (0,4-mm-Stufen) und die Bögen der Rastfenster.

## Fallstricke im Code

- Die Innenkontur `volute_pts()` ist **nicht konvex**. `hull()` über die ganze Kontur oder über ein Ringband füllt sie auf. Für glatte 45°-Flächen nur konvexe Stücke nehmen (`chan_pts()`), sonst Stufen mit `bell_shape2d(offset)`.
- In `shroud()` zählt die Reihenfolge: Deckelstück und innerer Bürstenrand kommen erst **nach** dem Abzug des Innenraums dazu, sonst verschwinden sie.
- `chan_pts()` greift auf die letzten 38 Punkte von `volute_pts()` zu. Bei Änderungen an `n_arc` mit anpassen.
- `use <dust_shroud.scad>` übernimmt Module und Funktionen, keine Variablen. Die Bürste holt ihre Maße über `shroud_params()` (Reihenfolge beibehalten), `volute_pts()` und `band2d()`.
- Magnettaschen und Feder/Nut werden für A und B aus denselben Quellen erzeugt (`magnet_pts`, `seal2d()`). Nie nur auf einer Seite ändern, danach immer A **und** B exportieren.

## Rendern und prüfen

OpenSCAD 2021.01, Teil B braucht etwa 40 s.

```bash
./export.sh
```

`part="mount"` exportiert A in Einbaulage. Zum Drucken im Slicer um 180° drehen, damit die Seite zum Halter auf dem Bett liegt.

Nach Geometrieänderungen:
1. Die Ausgabe zeigt `Simple: yes`, keine `WARNUNG` und `Teil A nutzt 2 M5-Löcher`.
2. `intersection() { mount(); shroud(); }` hat kein Volumen (Berührung bei z = −`mount_t` ist normal).
3. Schraubenköpfe, Magnete und Feder kommen sich nicht in die Quere.
4. Bei B auf neue waagerechte Unterseiten achten, z. B. im Schnitt (`part="section"`).
5. Haben sich Kontur, Wandstärke oder Nut geändert, auch die Bürste neu exportieren.
6. `README.md` und diese Datei nachziehen.

Vergleichswert Teil B: ca. 80 cm³ massiv, vor der Optimierung 133 cm³.

## Offen

- Teil B ist gedruckt (Stand 06.12.2026) und sieht gut aus. Änderungen an Nut, Kontur, Feder oder Magnetlage machen den Druck unbrauchbar, vorher darauf hinweisen. Als Nächstes: Bürste.
- Im Modell geprüft, Praxistest steht aus: Sitz von Feder und Magneten, Click-Rastung, Saugwirkung, Bürste.
- Schätzwerte nachmessen (siehe oben).
