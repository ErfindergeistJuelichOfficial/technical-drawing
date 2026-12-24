#!/usr/bin/env python3
"""Reduziert die Punktzahl eines SVG-Logos für schnelleres Rendern in OpenSCAD.

OpenSCAD zerlegt die Bézierkurven beim Import in sehr viele Punkte (beim
Schriftzug rund 22 000), was das Zusammenfügen von Platte und Schrift stark
verlangsamt. Dieses Skript
  1. lässt Inkscape den Pfad vereinigen ("Vereinigung"). Bei einer Schreibschrift
     überlappen sich die Buchstaben. Die Füllregel des Originals ist nonzero,
     die Überlappungen sind also gefüllt. Ohne die Vereinigung würden sie beim
     Einlesen (even-odd) zu Löchern im Text.
  2. lässt OpenSCAD das Ergebnis einlesen,
  3. vereinfacht die Umrisse mit shapely (Douglas-Peucker) und schreibt ein neues SVG.

Braucht inkscape (ab 1.0) und openscad im PATH.

Aufruf:  python3 vereinfache_logo.py EIN.svg AUS.svg [Toleranz_mm]
Toleranz in SVG-Einheiten (mm), Standard 0,01 (beim Schriftzug 0,023 mm
Abweichung nach der Skalierung auf 400 mm Breite).
"""
import re
import subprocess
import sys
import tempfile
from pathlib import Path

from shapely.geometry import Polygon
from shapely.geometry.polygon import orient


def lies_openscad_polygone(svg_in: Path):
    with tempfile.TemporaryDirectory() as tmp:
        scad = Path(tmp) / "i.scad"
        union = Path(tmp) / "union.svg"
        flat = Path(tmp) / "flat.svg"
        # Überlappungen nach der Füllregel des Originals auflösen (siehe oben)
        subprocess.run(["inkscape", str(svg_in.resolve()), "--actions=select-all;path-union",
                        "--export-plain-svg", f"--export-filename={union}"],
                       check=True, capture_output=True)
        scad.write_text(f'import("{union}");\n')
        subprocess.run(["openscad", "-o", str(flat), str(scad)],
                       check=True, capture_output=True)
        d = re.search(r' d="([^"]*)"', flat.read_text()).group(1)
    geom = None
    for sub in re.split(r"[zZ]", d):
        pts = re.findall(r"(-?[\d.e+-]+),(-?[\d.e+-]+)", sub)
        if len(pts) > 2:
            # OpenSCAD-Export hat y nach unten; zurück in OpenSCAD-Koordinaten
            p = Polygon([(float(x), -float(y)) for x, y in pts]).buffer(0)
            geom = p if geom is None else geom.symmetric_difference(p)  # even-odd
    return geom


def schreibe_svg(geom, svg_out: Path):
    # OpenSCAD rechnet y_scad = Höhe - y_svg; Ursprung bei 0,0 lassen,
    # dann bleiben die Koordinaten beim Wieder-Import exakt erhalten.
    w, h = geom.bounds[2], geom.bounds[3]
    def ring(coords):
        return "M " + " L ".join(f"{x:.4f},{h - y:.4f}" for x, y in coords[:-1]) + " Z"
    teile = []
    for p in getattr(geom, "geoms", [geom]):
        p = orient(p)
        teile.append(ring(p.exterior.coords))
        teile += [ring(i.coords) for i in p.interiors]
    svg_out.write_text(
        '<?xml version="1.0" standalone="no"?>\n'
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w:.4f}mm" height="{h:.4f}mm" '
        f'viewBox="0 0 {w:.4f} {h:.4f}">\n'
        f'<path fill-rule="evenodd" d="{" ".join(teile)}"/>\n</svg>\n')


def main():
    svg_in, svg_out = Path(sys.argv[1]), Path(sys.argv[2])
    tol = float(sys.argv[3]) if len(sys.argv) > 3 else 0.01
    geom = lies_openscad_polygone(svg_in)
    einfach = geom.simplify(tol)
    n = lambda g: sum(len(p.exterior.coords) + sum(len(i.coords) for i in p.interiors)
                      for p in getattr(g, "geoms", [g]))
    schreibe_svg(einfach, svg_out)
    print(f"{n(geom)} -> {n(einfach)} Punkte, Bounding-Box {[round(v, 3) for v in geom.bounds]}")


if __name__ == "__main__":
    main()
