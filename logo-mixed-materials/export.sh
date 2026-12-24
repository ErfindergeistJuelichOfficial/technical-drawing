#!/usr/bin/env bash
# Exportiert alle Fertigungsdateien nach ./out
set -euo pipefail
cd "$(dirname "$0")"
SCAD=erfindergeist_rahmen.scad
rm -rf out && mkdir -p out

# Maße aus dem Modell für die Dateinamen (z. B. pocket=13 stock_b=10 plate=6)
eval "$(openscad -o out/.maße.svg -D 'part="A_holes"' "$SCAD" 2>&1 | sed -n 's/.*"EXPORT \(.*\)".*/\1/p')"
rm -f out/.maße.svg
: "${pocket:?Maße nicht gelesen}" "${stock_b:?}"
ex() { echo ">> $2"; openscad -o "out/$2" -D "part=\"$1\"" "$SCAD" 2>&1 | grep -E "WARNING|ERROR" || true; }

# Prüfung: Schriftzug darf Zahnrad- und Glühbirnen-Bereich nicht berühren
if openscad -o /dev/null --export-format svg -D 'part="check_overlap"' "$SCAD" >/dev/null 2>&1; then
    echo "FEHLER: Schriftzug überschneidet Zahnrad- oder Glühbirnen-Bereich" >&2; exit 1
fi

# A – Rahmen (Holz, frame_t, CNC, alles von oben, eine Aufspannung)
ex A_3d           A_rahmen.stl
ex A_pocket_gear  A1_tasche_zahnraeder_${gear_pocket}mm.dxf
ex A_pocket_bulb  A2_tasche_gluehbirne_${bulb_pocket}mm.dxf
ex A_pocket_plate A3_tasche_platten_${pocket}mm.dxf
ex A_holes        A4_bohrung_M4_durch.dxf
ex A_through      A5_durchbruch_innen_durch.dxf
ex A_outline      A6_aussenkontur_durch.dxf
# Fräsplan mit Maßen, Tiefen und Estlcam-Arbeitsgängen (+ DXF mit allen Ebenen)
python3 fraesplan.py out frame_t=$frame_t ledge_t=$ledge_t gear_pocket=$gear_pocket \
    bulb_pocket=$bulb_pocket rod_d=$rod_d
rsvg-convert -f pdf -o out/A_fraesplan.pdf out/A_fraesplan.svg
# B – Platte "Erfindergeist" (Holz ${stock_b} mm, CNC)
ex B_3d           B_platte_erfindergeist.stl
ex B_outline      B1_kontur_durchfraesen_${stock_b}mm.dxf
ex B_text         B2_schrift_vcarve_${relief}mm.dxf
# C – Platte "Jülich" (PLA, 2 Farben): ein Objekt, zwei Teile, Extruder 1 + 2
ex C_base         C_grundplatte.stl
ex C_text         C_schrift.stl
python3 stl_zu_3mf.py out/C_juelich_2farbig.3mf "C Juelich" \
    "Grundplatte dunkelbraun:1:out/C_grundplatte.stl" \
    "Schrift signalgelb:2:out/C_schrift.stl"
rm out/C_grundplatte.stl out/C_schrift.stl
# E – Zahnräder (8 mm, Druck oder CNC)
ex E1_3d          E1_zahnrad_gross_z16.stl
ex E2_3d          E2_zahnrad_klein_z12.stl
ex E1_outline     E1_zahnrad_gross_z16.dxf
ex E2_outline     E2_zahnrad_klein_z12.dxf
# F – Glühbirne (PLA einfarbig, Einleger)
ex F_3d           F_gluehbirne_einleger.stl
