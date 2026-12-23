#!/usr/bin/env python3
"""Fügt mehrere STL-Dateien zu EINEM Objekt in einer PrusaSlicer-3MF zusammen.

Jede STL wird ein Teil (Volume) des Objekts mit eigenem Extruder, die Lage
zueinander bleibt erhalten. In PrusaSlicer lässt sich danach jedes Teil
einzeln einfärben bzw. einem anderen Werkzeug zuweisen.

Aufruf:  python3 stl_zu_3mf.py AUS.3mf OBJEKTNAME  NAME:EXTRUDER:DATEI.stl ...
Beispiel: python3 stl_zu_3mf.py C.3mf Juelich Platte:1:base.stl Schrift:2:text.stl
"""
import sys
import zipfile
from xml.sax.saxutils import quoteattr

BED_CENTER = (125.0, 110.0)  # Prusa Core One


def read_ascii_stl(path):
    """Liefert die Dreiecke als Listen von Koordinaten-Tupeln."""
    tris, cur = [], []
    with open(path) as f:
        for line in f:
            parts = line.split()
            if parts and parts[0] == "vertex":
                cur.append(tuple(float(v) for v in parts[1:4]))
                if len(cur) == 3:
                    tris.append(cur)
                    cur = []
    if not tris:
        sys.exit(f"{path}: keine Dreiecke gefunden (nur ASCII-STL wird unterstützt)")
    return tris


def main():
    out, obj_name, specs = sys.argv[1], sys.argv[2], sys.argv[3:]
    parts = []
    for spec in specs:
        name, extruder, path = spec.split(":", 2)
        parts.append((name, int(extruder), read_ascii_stl(path)))

    # gemeinsam verschieben: Mitte aufs Druckbett, Unterseite auf z = 0
    allp = [p for _, _, tris in parts for t in tris for p in t]
    dx = BED_CENTER[0] - (min(p[0] for p in allp) + max(p[0] for p in allp)) / 2
    dy = BED_CENTER[1] - (min(p[1] for p in allp) + max(p[1] for p in allp)) / 2
    dz = -min(p[2] for p in allp)

    # ein Mesh für das ganze Objekt; jedes Teil bekommt einen Dreiecksbereich
    vertices, index, triangles, volumes = [], {}, [], []
    for name, extruder, tris in parts:
        first = len(triangles)
        for t in tris:
            ids = []
            for x, y, z in t:
                key = (round(x + dx, 5), round(y + dy, 5), round(z + dz, 5))
                if key not in index:
                    index[key] = len(vertices)
                    vertices.append(key)
                ids.append(index[key])
            if len(set(ids)) == 3:  # entartete Dreiecke weglassen
                triangles.append(ids)
        volumes.append((name, extruder, first, len(triangles) - 1))

    model = ['<?xml version="1.0" encoding="UTF-8"?>',
             '<model unit="millimeter" xml:lang="en-US" '
             'xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" '
             'xmlns:slic3rpe="http://schemas.slic3r.org/3mf/2017/06">',
             '<metadata name="slic3rpe:Version3mf">1</metadata>',
             '<resources><object id="1" type="model"><mesh><vertices>']
    model += [f'<vertex x="{x}" y="{y}" z="{z}"/>' for x, y, z in vertices]
    model.append('</vertices><triangles>')
    model += [f'<triangle v1="{a}" v2="{b}" v3="{c}"/>' for a, b, c in triangles]
    model.append('</triangles></mesh></object></resources>'
                 '<build><item objectid="1"/></build></model>')

    config = ['<?xml version="1.0" encoding="UTF-8"?>', '<config>',
              '<object id="1" instances_count="1">',
              f'<metadata type="object" key="name" value={quoteattr(obj_name)}/>']
    for name, extruder, first, last in volumes:
        config += [f'<volume firstid="{first}" lastid="{last}">',
                   f'<metadata type="volume" key="name" value={quoteattr(name)}/>',
                   '<metadata type="volume" key="volume_type" value="ModelPart"/>',
                   f'<metadata type="volume" key="extruder" value="{extruder}"/>',
                   '</volume>']
    config += ['</object>', '</config>']

    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml",
                   '<?xml version="1.0" encoding="UTF-8"?>'
                   '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
                   '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
                   '<Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>'
                   '</Types>')
        z.writestr("_rels/.rels",
                   '<?xml version="1.0" encoding="UTF-8"?>'
                   '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
                   '<Relationship Target="/3D/3dmodel.model" Id="rel0" '
                   'Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>'
                   '</Relationships>')
        z.writestr("3D/3dmodel.model", "\n".join(model))
        z.writestr("Metadata/Slic3r_PE_model.config", "\n".join(config))

    for name, extruder, first, last in volumes:
        print(f"  {name}: Extruder {extruder}, {last - first + 1} Dreiecke")
    print(f"-> {out}")


if __name__ == "__main__":
    main()
