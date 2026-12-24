#!/usr/bin/env python3
"""Fräsplan für Teil A (Rahmen) aus den exportierten DXF-Dateien.

Erzeugt im Ausgabeordner
  A_fraesplan.svg  Zeichnung mit Maßen, Tiefen, Fräsern und Estlcam-Arbeitsgängen
  A_alle_ebenen.dxf alle Konturen von A in einer Datei, ein Layer (und eine Farbe)
                    pro Arbeitsgang, gemeinsamer Nullpunkt

Aufruf (macht export.sh):
  python3 fraesplan.py out frame_t=12 ledge_t=3 gear_pocket=4 bulb_pocket=3 rod_d=4

Nur Standardbibliothek. Liest die LINE-Entities, die OpenSCAD 2021 schreibt.
"""
import glob
import math
import os
import sys

out = sys.argv[1]
P = {k: float(v) for k, v in (a.split("=", 1) for a in sys.argv[2:])}
for k in ("frame_t", "ledge_t", "gear_pocket", "bulb_pocket", "rod_d"):
    if k not in P:
        sys.exit(f"fraesplan.py: Parameter {k}= fehlt")

def fmt(x):
    return f"{x:.1f}".rstrip("0").rstrip(".").replace(".", ",")

T, POCKET = P["frame_t"], P["frame_t"] - P["ledge_t"]
DURCH = T + 0.3   # 0,3 mm in die Opferplatte
RAND = 10         # Rohteil: Zugabe je Seite zum Spannen
# Reihenfolge = Fräsreihenfolge. Farbe = SVG-Farbe, aci = DXF-Farbnummer
OPS = [
    dict(n="A1", f="A1_*.dxf", name="Tasche Zahnräder", tiefe=P["gear_pocket"],
         werkz="6 mm Schaftfräser", est="Tasche", col="#4c9be8", aci=5),
    dict(n="A2", f="A2_*.dxf", name="Taschen Glühbirne", tiefe=P["bulb_pocket"],
         werkz='1/8" Schaftfräser', est="Tasche", col="#f9a800", aci=2),
    dict(n="A3", f="A3_*.dxf", name="Tasche Platten (Ring)", tiefe=POCKET,
         werkz="6 mm Schaftfräser", est="Tasche", col="#a0703c", aci=30),
    dict(n="A4", f="A4_*.dxf", name=f"Bohrungen Ø{fmt(P['rod_d'])}", tiefe=DURCH,
         werkz='1/8" Schaftfräser', est="Innenkontur (Loch)", col="#d62728", aci=1),
    dict(n="A5", f="A5_*.dxf", name="Durchbruch innen", tiefe=DURCH,
         werkz="6 mm Schaftfräser", est="Innenkontur (Loch), Haltestege", col="#2ca02c", aci=3),
    dict(n="A6", f="A6_*.dxf", name="Außenkontur", tiefe=DURCH,
         werkz="6 mm Schaftfräser", est="Außenkontur (Teil), Haltestege", col="#333333", aci=7),
]

# ---------------------------------------------------------------- DXF lesen
def read_lines(path):
    t = [s.strip() for s in open(path, encoding="utf-8", errors="replace")]
    segs, i = [], 0
    while i < len(t) - 1:
        if t[i] == "0" and t[i + 1] == "LINE":
            d, i = {}, i + 2
            while i < len(t) - 1 and t[i] != "0":
                d[t[i]] = t[i + 1]
                i += 2
            segs.append(((float(d["10"]), float(d["20"])), (float(d["11"]), float(d["21"]))))
        else:
            i += 1
    return segs

def chain(segs):
    """Liniensegmente zu geschlossenen Polygonen verketten."""
    key = lambda p: (round(p[0], 3), round(p[1], 3))
    nxt = {}
    for a, b in segs:
        nxt.setdefault(key(a), []).append(b)
    loops, used = [], set()
    for a, b in segs:
        if (key(a), key(b)) in used:
            continue
        loop, cur = [a], a
        while True:
            cand = [q for q in nxt.get(key(cur), []) if (key(cur), key(q)) not in used]
            if not cand:
                break
            q = cand[0]
            used.add((key(cur), key(q)))
            cur = q
            if key(cur) == key(loop[0]):
                break
            loop.append(cur)
        if len(loop) > 2:
            loops.append(loop)
    return loops

def bbox(loops):
    xs = [p[0] for l in loops for p in l]
    ys = [p[1] for l in loops for p in l]
    return min(xs), min(ys), max(xs), max(ys)

for op in OPS:
    files = glob.glob(os.path.join(out, op["f"]))
    if len(files) != 1:
        sys.exit(f"fraesplan.py: {op['f']} nicht eindeutig in {out}")
    op["file"] = os.path.basename(files[0])
    op["segs"] = read_lines(files[0])
    op["loops"] = chain(op["segs"])
    op["bb"] = bbox(op["loops"])

x0, y0, x1, y1 = OPS[-1]["bb"]           # Außenkontur
W, H = x1 - x0, y1 - y0
holes = [((min(p[0] for p in l) + max(p[0] for p in l)) / 2,
          (min(p[1] for p in l) + max(p[1] for p in l)) / 2) for l in OPS[3]["loops"]]

# ---------------------------------------------------------------- DXF mit Layern
with open(os.path.join(out, "A_alle_ebenen.dxf"), "w") as f:
    w = lambda *a: f.write("\n".join(str(x) for x in a) + "\n")
    w(0, "SECTION", 2, "TABLES", 0, "TABLE", 2, "LAYER", 70, len(OPS))
    for op in OPS:
        op["layer"] = f"{op['n']}_{op['name']}_{fmt(op['tiefe'])}mm".replace(" ", "_").replace("Ø", "D")
        w(0, "LAYER", 2, op["layer"], 70, 0, 62, op["aci"], 6, "CONTINUOUS")
    w(0, "ENDTAB", 0, "ENDSEC", 0, "SECTION", 2, "ENTITIES")
    for op in OPS:
        segs = op["segs"]
        if op["n"] == "A3":   # Innenkante von A3 = A5: nur einmal (als A5) schreiben
            l = max(op["loops"], key=lambda l: (lambda b: (b[2] - b[0]) * (b[3] - b[1]))(bbox([l])))
            segs = list(zip(l, l[1:] + l[:1]))
        for (a, b) in segs:
            w(0, "LINE", 8, op["layer"], 62, op["aci"], 10, a[0], 20, a[1], 11, b[0], 21, b[1])
    w(0, "ENDSEC", 0, "EOF")

# ---------------------------------------------------------------- SVG
PW, PH = 420, 297                       # A3 quer, Einheit mm
S = min(150 / W, 250 / H)               # Maßstab der Zeichnung
S = max(s for s in (1, 1 / 2, 1 / 2.5, 1 / 3, 1 / 4, 1 / 5) if s <= S)
OX, OY = 30 - x0 * S + 15, 25 + y1 * S  # Lage des Nullpunkts auf dem Blatt
X = lambda x: OX + x * S
Y = lambda y: OY - y * S

svg = []
a = svg.append
a(f'<svg xmlns="http://www.w3.org/2000/svg" width="{PW}mm" height="{PH}mm" viewBox="0 0 {PW} {PH}" '
  'font-family="DejaVu Sans, sans-serif">')
a('<defs><marker id="ar" viewBox="0 0 10 10" refX="10" refY="5" markerWidth="4" markerHeight="4" '
  'orient="auto-start-reverse"><path d="M0,0L10,5L0,10z" fill="#000"/></marker></defs>')
a(f'<rect width="{PW}" height="{PH}" fill="#fff"/>')
a(f'<rect x="5" y="5" width="{PW-10}" height="{PH-10}" fill="none" stroke="#000" stroke-width="0.5"/>')

def path(loops):
    return " ".join("M" + "L".join(f"{X(x):.2f},{Y(y):.2f}" for x, y in l) + "Z" for l in loops)

fills = {"A6": "#ead7b7", "A3": "#c9a67a", "A5": "#ffffff", "A4": "#ffffff"}
for n in ("A6", "A3", "A5", "A1", "A2", "A4"):
    op = next(o for o in OPS if o["n"] == n)
    a(f'<path d="{path(op["loops"])}" fill="{fills.get(n, op["col"])}" fill-rule="evenodd" '
      f'stroke="{op["col"]}" stroke-width="0.3"/>')

def dim(xa, ya, xb, yb, text, off, vertical=False):
    """Bemaßung zwischen zwei Blattpunkten, um off versetzt."""
    if vertical:
        xa2 = xb2 = xa + off
        a(f'<line x1="{xa}" y1="{ya}" x2="{xa2 + 1.5*math.copysign(1, off)}" y2="{ya}" stroke="#000" stroke-width="0.15"/>')
        a(f'<line x1="{xb}" y1="{yb}" x2="{xb2 + 1.5*math.copysign(1, off)}" y2="{yb}" stroke="#000" stroke-width="0.15"/>')
        a(f'<line x1="{xa2}" y1="{ya}" x2="{xb2}" y2="{yb}" stroke="#000" stroke-width="0.25" '
          'marker-start="url(#ar)" marker-end="url(#ar)"/>')
        cx, cy = xa2 - 1.5, (ya + yb) / 2
        a(f'<text x="{cx}" y="{cy}" font-size="3.5" text-anchor="middle" '
          f'transform="rotate(-90 {cx} {cy})">{text}</text>')
    else:
        ya2 = yb2 = ya + off
        a(f'<line x1="{xa}" y1="{ya}" x2="{xa}" y2="{ya2 + 1.5*math.copysign(1, off)}" stroke="#000" stroke-width="0.15"/>')
        a(f'<line x1="{xb}" y1="{yb}" x2="{xb}" y2="{yb2 + 1.5*math.copysign(1, off)}" stroke="#000" stroke-width="0.15"/>')
        a(f'<line x1="{xa}" y1="{ya2}" x2="{xb}" y2="{yb2}" stroke="#000" stroke-width="0.25" '
          'marker-start="url(#ar)" marker-end="url(#ar)"/>')
        a(f'<text x="{(xa + xb) / 2}" y="{ya2 - 1.2}" font-size="3.5" text-anchor="middle">{text}</text>')

# Rohteil gestrichelt, Bemaßung außen; Außenkontur innen
R = RAND
a(f'<rect x="{X(x0-R)}" y="{Y(y1+R)}" width="{(W+2*R)*S}" height="{(H+2*R)*S}" fill="none" '
  'stroke="#888" stroke-width="0.3" stroke-dasharray="2,1.2"/>')
a(f'<text x="{X(x1+R)-1}" y="{Y(y1+R)-1.2}" font-size="2.8" fill="#666" text-anchor="end">Rohteil</text>')
dim(X(x0), Y(y0), X(x1), Y(y0), f"{fmt(W)} Außenkontur", 10)
dim(X(x0), Y(y1), X(x0), Y(y0), f"{fmt(H)} Außenkontur", -10, vertical=True)
dim(X(x0-R), Y(y0-R), X(x1+R), Y(y0-R), f"{fmt(W+2*R)} Rohteil min.", 17)
dim(X(x0-R), Y(y1+R), X(x0-R), Y(y0-R), f"{fmt(H+2*R)} Rohteil min.", -12, vertical=True)

# Nullpunkt
a(f'<g stroke="#000" stroke-width="0.3"><line x1="{X(0)-6}" y1="{Y(0)}" x2="{X(0)+6}" y2="{Y(0)}"/>'
  f'<line x1="{X(0)}" y1="{Y(0)-6}" x2="{X(0)}" y2="{Y(0)+6}"/>'
  f'<circle cx="{X(0)}" cy="{Y(0)}" r="2" fill="none"/></g>')
a(f'<text x="{X(0)+2.5}" y="{Y(0)-2.5}" font-size="3">X0 Y0</text>')

# Bezugslinien zu den Arbeitsgängen, rechts neben der Zeichnung
lx = X(x1) + 14
label_y = {}
for op in OPS:
    bx0, by0, bx1, by1 = op["bb"]
    if op["n"] in ("A3", "A5", "A6"):
        px = {"A3": X(bx1) - 1, "A5": X(bx1) - 1, "A6": X(bx1)}[op["n"]]
        py = Y({"A3": by0 + (by1 - by0) * 0.2, "A5": (by0 + by1) / 2, "A6": by0 + (by1 - by0) * 0.08}[op["n"]])
    elif op["n"] == "A4":
        px, py = X(holes[0][0]), Y(holes[0][1])
    else:
        px, py = X((bx0 + bx1) / 2), Y((by0 + by1) / 2)
    label_y[op["n"]] = (px, py)
ys = sorted(OPS, key=lambda o: label_y[o["n"]][1])   # nach Höhe -> keine Kreuzungen
top, bot = Y(y1) + 5, Y(y0) - 5
for k, op in enumerate(ys):
    px, py = label_y[op["n"]]
    ty = top + k * (bot - top) / (len(ys) - 1)
    a(f'<polyline points="{px:.1f},{py:.1f} {lx-2:.1f},{ty:.1f} {lx:.1f},{ty:.1f}" fill="none" '
      f'stroke="{op["col"]}" stroke-width="0.35"/><circle cx="{px:.1f}" cy="{py:.1f}" r="0.8" fill="{op["col"]}"/>')
    a(f'<text x="{lx+1}" y="{ty+1.2}" font-size="3.5" font-weight="bold">{op["n"]}</text>'
      f'<text x="{lx+9}" y="{ty+1.2}" font-size="3.2">{fmt(op["tiefe"])} mm tief</text>')

# Bohrungen bemaßen
for i, (hx, hy) in enumerate(holes):
    a(f'<text x="{X(hx)-1.5}" y="{Y(hy)-1.5}" font-size="2.8" text-anchor="end">B{i+1}</text>')

# Tabelle
tx, tyy = 205, 22
a(f'<text x="{tx}" y="{tyy}" font-size="7" font-weight="bold">Teil A – Rahmen: Fräsplan Estlcam</text>')
tyy += 8
info = [
    f"Rohteil: Brett {fmt(T)} mm, mindestens {fmt(W + 2*RAND)} × {fmt(H + 2*RAND)} mm (gestrichelt)",
    f"Fertiges Teil (Außenkontur): {fmt(W)} × {fmt(H)} mm, Rohteil = Außenkontur + {fmt(RAND)} mm je Seite.",
    "Nullpunkt X/Y: Mitte der Außenkontur (Kreuz in der Zeichnung). Alle DXF-Dateien teilen ihn.",
    "Nullpunkt Z: Oberseite des Bretts. Alle Tiefen sind von oben gemessen.",
    f"Brett genau {fmt(T)} mm stark: der Auflagesteg ist Brettstärke − {fmt(POCKET)} mm = {fmt(T - POCKET)} mm.",
    f"Durchgehend = {fmt(DURCH)} mm (0,3 mm in die Opferplatte). Bei dickerem Brett anpassen.",
    f"Maßstab Zeichnung 1:{fmt(1/S)} · Maße in mm",
]
for s in info:
    a(f'<text x="{tx}" y="{tyy}" font-size="3.3">{s}</text>')
    tyy += 5.2
tyy += 4
cols = [0, 11, 50, 72, 108]
head = ["Nr.", "Arbeitsgang", "Tiefe", "Fräser", "Estlcam-Werkzeug"]
a(f'<rect x="{tx-1}" y="{tyy-4.2}" width="{PW-tx-9}" height="6" fill="#eee"/>')
for c, h in zip(cols, head):
    a(f'<text x="{tx+c}" y="{tyy}" font-size="3.2" font-weight="bold">{h}</text>')
tyy += 7
for op in OPS:
    a(f'<rect x="{tx-1}" y="{tyy-3.4}" width="1.6" height="4.4" fill="{op["col"]}"/>')
    row = [op["n"], op["name"], f'{fmt(op["tiefe"])} mm', op["werkz"], op["est"]]
    for c, s in zip(cols, row):
        a(f'<text x="{tx+c+1}" y="{tyy}" font-size="3.1">{s}</text>')
    a(f'<text x="{tx+cols[1]+1}" y="{tyy+3.6}" font-size="2.4" fill="#555">{op["file"]}</text>')
    tyy += 10
tyy += 2
notes = [
    "Reihenfolge: von oben nach unten abarbeiten (flach → tief, Außenkontur zuletzt).",
    "Tiefe in Estlcam je Bahn eintragen (Feld „Tiefe“), Zustellung je nach Fräser.",
    f"Bohrungen: {fmt(P['rod_d'])} mm sind größer als der 1/8\"-Fräser → als Innenkontur fräsen.",
    "Haltestege bei A5 und A6, sonst lösen sich Teile beim letzten Durchgang.",
    f"A3 ist ein Ring: A5 ist darin eine Insel. Nur den Ring auf {fmt(POCKET)} mm räumen, die Mitte trennt A5 heraus.",
    "A_alle_ebenen.dxf: alle Konturen in einer Datei, Layer = Arbeitsgang + Tiefe.",
]
a(f'<text x="{tx}" y="{tyy}" font-size="3.6" font-weight="bold">Hinweise</text>')
tyy += 5.5
for s in notes:
    a(f'<text x="{tx}" y="{tyy}" font-size="3.2">• {s}</text>')
    tyy += 5
tyy += 3
a(f'<text x="{tx}" y="{tyy}" font-size="3.6" font-weight="bold">Bohrungen (Mittelpunkte)</text>')
tyy += 5.5
for i, (hx, hy) in enumerate(holes):
    a(f'<text x="{tx}" y="{tyy}" font-size="3.2">B{i+1}: X {fmt(hx)}  Y {fmt(hy)}  Ø {fmt(P["rod_d"])}, durch</text>')
    tyy += 5
a("</svg>")
open(os.path.join(out, "A_fraesplan.svg"), "w", encoding="utf-8").write("\n".join(svg))
print(f"-> {out}/A_fraesplan.svg, {out}/A_alle_ebenen.dxf  (Außenkontur {fmt(W)} x {fmt(H)}, 1:{fmt(1/S)})")
