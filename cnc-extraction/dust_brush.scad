// =====================================================================
//  Bürstenkranz für die CNC-Absaugung (Teil C) – Druck in TPU 95A
//
//  Wird in die Bürstennut von Teil B (dust_shroud.scad) gesteckt.
//  Kontur und Nutmaße werden direkt aus dust_shroud.scad übernommen
//  (use <dust_shroud.scad>) – dort geänderte Standardwerte gelten hier
//  automatisch mit.
//
//  Aufbau (von oben nach unten):
//    Zunge   – steckt in der Nut, mit zwei kleinen Rastrippen
//    Steg    – geschlossener Ring direkt unter der Glocke
//    Lamellen – n versetzte Reihen schmaler Finger (biegen sich weg,
//               wenn sie an Spannpratzen oder Werkstückkanten stoßen)
//
//  Drucktipps TPU 95A: 0.4er Düse, 0.2 mm Schicht, langsam (20–25 mm/s),
//  Retract minimal, Zunge liegt auf dem Bett, Lamellen wachsen nach oben.
// =====================================================================

use <dust_shroud.scad>

/* [Ansicht] */
// assembly = Einbaulage (Zunge oben), print = druckfertig (Zunge auf dem Bett), test = kurzes Teststück, druckfertig
part = "print"; // [assembly, print, test]
$fn = 96;

/* [Länge] */
// Überstand unter der Glocke (für 10 mm Fräser ~15, für 20 mm Fräser ~25)
brush_len   = 15; // [10:1:40]

/* [Zunge] */
// Spiel Zunge in der Nut (negativ = Klemmung)
tongue_clear = 0.05;
// Zunge kürzer als Nuttiefe
tongue_short = 0.5;
// Rastrippen: Überstand je Seite
barb         = 0.25;
barb_h       = 0.8;
barb_z       = [2, 5];   // Abstand der Rippen von der Zungenoberkante

/* [Lamellen] */
// geschlossener Steg unter der Glocke
base_h       = 2;
// Anzahl Lamellenreihen (versetzt)
rows         = 2;
// Dicke einer Lamelle (radial); Steifigkeit ~ Dicke^3, 0.8 = 2 Linien mit 0.4er Düse
row_t        = 0.8;
// Abstand Finger-Mitte zu Finger-Mitte entlang der Kontur
pitch        = 4;
// Schlitzbreite zwischen den Fingern
slit         = 0.7;

/* [Teststück] */
// Breite des Ausschnitts aus der Rückseite (Passung in der Nut, Härte der Lamellen)
test_w       = 45;

/* [Hidden] */
P           = shroud_params();
shroud_wall = P[0];
brush_w     = P[1];
brush_tol   = P[2];
brush_depth = P[3];
shroud_bot_z = P[4];
// Innenkontur der Glocke (Punktliste aus dust_shroud.scad)
contour     = volute_pts();

eps       = 0.01;
c         = shroud_wall / 2;                         // Nutmitte (Offset zur Innenkontur)
groove_w  = brush_w + 2 * brush_tol;
tongue_w  = groove_w - 2 * tongue_clear;
tongue_h  = brush_depth - tongue_short;
finger_h  = brush_len - base_h;

assert(finger_h > 2, "brush_len zu kurz");
assert(rows * row_t + (rows - 1) * 0.4 <= tongue_w,
       "zu viele/dicke Reihen für die Nutbreite");

// Reihen gleichmäßig über die Zungenbreite verteilen
row_gap  = rows > 1 ? (tongue_w - rows * row_t) / (rows - 1) : 0;
function row_off(k) = rows > 1
    ? c - tongue_w/2 + row_t/2 + k * (row_t + row_gap)
    : c;

// --- Schlitze gleichmäßig entlang der (um o versetzten) Kontur verteilen
n_c = len(contour);
function nrm(v) = v / norm(v);
// Umlaufsinn der Kontur (Vorzeichen der Fläche) -> Außennormale
c_area = 0.5 * sum_list([for (i = [0 : n_c - 1])
             let(p = contour[i], q = contour[(i + 1) % n_c]) p[0] * q[1] - q[0] * p[1]]);
function sum_list(l, i = 0) = i >= len(l) ? 0 : l[i] + sum_list(l, i + 1);
function out_n(i) = let(d = contour[(i + 1) % n_c] - contour[(i - 1 + n_c) % n_c],
                        n = c_area > 0 ? [d[1], -d[0]] : [-d[1], d[0]]) nrm(n);
// Konturpunkte (ohne Doppelpunkte) um o nach außen versetzt
function path(o) = [for (i = [0 : n_c - 1])
                    if (norm(contour[(i + 1) % n_c] - contour[i]) > 0.05) contour[i] + o * out_n(i)];
function cum_len(pts) = [for (i = 0, acc = 0; i <= len(pts); acc = acc + norm(pts[(i + 1) % len(pts)] - pts[i % len(pts)]), i = i + 1) acc];
// Position + Richtung bei Bogenlänge d
function at_len(pts, cl, d) =
    let(i = max([for (j = [0 : len(pts) - 1]) if (cl[j] <= d) j]),
        p = pts[i], q = pts[(i + 1) % len(pts)], L = max(norm(q - p), 1e-6))
    [p + (q - p) * (d - cl[i]) / L, nrm(q - p)];

// --- Zunge mit Rastrippen
module tongue() {
    linear_extrude(tongue_h) band2d(c - tongue_w/2, c + tongue_w/2);
    for (z = barb_z)
        translate([0, 0, tongue_h - z - barb_h/2])
            linear_extrude(barb_h) band2d(c - tongue_w/2 - barb, c + tongue_w/2 + barb);
}

// --- eine Lamellenreihe
module finger_row(k) {
    o   = row_off(k);
    pts = path(o);
    cl  = cum_len(pts);
    tot = cl[len(pts)];
    n   = max(3, round(tot / pitch));
    st  = tot / n;
    // jede zweite Reihe um eine halbe Teilung versetzt
    d0  = (k % 2) * st / 2;
    difference() {
        linear_extrude(finger_h + eps) band2d(o - row_t/2, o + row_t/2);
        for (i = [0 : n - 1]) let(pd = at_len(pts, cl, d0 + i * st))
            translate([pd[0][0], pd[0][1], -1])
                rotate([0, 0, atan2(pd[1][1], pd[1][0])])
                    translate([-slit/2, -4 * row_t, 0]) cube([slit, 8 * row_t, finger_h + 2]);
    }
}

// Bürste in Einbaulage: Oberkante Zunge = Nutgrund, z = 0 = Unterkante Glocke
module brush() {
    tongue();                                              // z 0 .. tongue_h
    translate([0, 0, -base_h])
        linear_extrude(base_h + eps) band2d(c - tongue_w/2, c + tongue_w/2);
    translate([0, 0, -base_h - finger_h])
        for (k = [0 : rows - 1]) finger_row(k);
}

if (part == "assembly") {
    translate([0, 0, shroud_bot_z]) color("DimGray") brush();
    %shroud();
} else if (part == "test") {
    // Ausschnitt hinten (Maschinenseite), Zunge auf dem Bett
    translate([0, 0, tongue_h]) rotate([180, 0, 0]) intersection() {
        brush();
        translate([-test_w/2, -200, -100]) cube([test_w, 200 - 15, 200]);
    }
} else {
    // Zunge auf dem Bett
    translate([0, 0, tongue_h]) rotate([180, 0, 0]) brush();
}
