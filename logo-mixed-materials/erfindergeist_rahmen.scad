// =====================================================================
//  Erfindergeist Jülich – Schriftzug im Rahmen
//
//  A  Rahmen        Holz frame_t, CNC
//  B  Platte links  Holz plate_t + relief, CNC, "Erfindergeist" erhaben (V-Carve)
//  C  Platte rechts PLA zweifarbig: Platte dunkelbraun, "Jülich" signalgelb
//  E  2 Zahnräder   Druck oder CNC, drehen auf eingeklebten M4-Gewindestangen
//  F  Glühbirne     PLA einfarbig, Einleger in Taschen des Rahmens
//
//  Maße in mm, Vorderseite zeigt nach +Z.
//  Rahmen komplett von oben fräsbar (eine Aufspannung, kein T-Nut-Fräser):
//  Platten liegen von vorn eingelegt auf einem Steg unten.
// =====================================================================

/* [Ansicht / Export] */
part = "assembly"; // [assembly, A_3d, B_3d, C_base, C_text, E1_3d, E2_3d, F_3d, A_outline, A_pocket_plate, A_through, A_pocket_gear, A_pocket_bulb, A_holes, B_outline, B_text, E1_outline, E2_outline, check_overlap]
explode = 0;       // Explosionsabstand der Gesamtansicht
export_rot = 90;   // Drehung aller Exportteile um Z (Grad), Gesamtansicht bleibt liegend

/* [Rahmen – A] */
outer_w   = 500;
outer_h   = 160;
wall      = 10;    // sichtbare Rahmenbreite
frame_t   = 12;    // Plattenstärke (CNC max. 20)
ledge_t   = 3;     // Auflagesteg unten, trägt die Platten
ledge_w   = 8;     // so weit greift der Steg unter die Platten
pocket_r  = 3.2;   // kleinster Innenradius (6-mm-Fräser)
corner_r  = 8;     // Außenecken
organic_r = 6;     // Hohlkehle, wo Zahnrad-/Glühbirnen-Scheibe in den Rahmen übergeht

/* [Platten – B / C] */
relief      = 3;   // Schrift steht vor
text_recess = 2;   // Schrift liegt so weit hinter der Rahmenvorderkante
fit_gap   = 0.4;   // Luft Platte <-> Tasche
split_gap = 0.25;  // Luft je Seite an der Trennfuge

/* [Schriftzug] */
// vereinfachte Kopie von logo_typeface_only_wide.svg (vereinfache_logo.py)
logo_file = "logo_schriftzug_vereinfacht.svg";
logo_bb   = [[0, 0.042], [171.978, 30.435]];  // Import-Bounding-Box
logo_w    = 400;
logo_off  = [0, 0];
// Trennlinie in Logo-Koordinaten: x = split_u + y*tan(split_a),
// verläuft in der Lücke zwischen "Erfindergeist" und "Jülich"
split_u   = 108.24;
split_a   = 16;

/* [Zahnräder – E] */
gear_m      = 3;     // Modul
gear_pa     = 25;    // Eingriffswinkel (weniger Unterschnitt)
gear_z1     = 16;
gear_z2     = 12;
gear_bl     = 0.3;   // Flankenspiel
gear_t      = 8;
gear_pocket = 4;     // Taschentiefe -> Räder stehen 4 mm vor
gear_clr    = 1;     // Luft Zahnkopf <-> Taschenwand
gear_rim    = 3;     // Holzrand um die Tasche
gear_in     = 12;    // Achse großes Rad: Abstand zu beiden Außenkanten oben links
gear_angle  = 10;    // Richtung großes -> kleines Rad (0 = waagerecht)
rod_d       = 4;     // Bohrung Rahmen, M4-Stange wird eingeklebt
gear_hole   = 4.3;   // Bohrung Zahnrad, dreht frei

/* [Glühbirne – F] */
bulb_file   = "monochrom_logo.svg";
bulb_bb     = [[0, 0], [210, 254.45]];
bulb_h      = 80;    // kleiner -> Strahlen schmaler als 1/8"-Fräser
bulb_pos    = [-24, -32];  // Mitte relativ zur Außenecke oben rechts
bulb_pocket = 3;
bulb_grow   = 0.15;  // Taschen etwas fetter als das Logo
bulb_merge  = 1.2;   // Lücken < 2*merge (Sockelringe) -> eine Tasche
bulb_clr    = 0.1;   // Luft je Seite Einleger <-> Tasche
bulb_proud  = 2;     // Einleger steht vor
bulb_halo   = 4;     // Holzrand um die Taschen

bed = [250, 220];    // Prusa Core One

// adaptive Kreisauflösung: große Radien fein, kleine Offsets mit wenig Punkten
$fa = 3;
$fs = 0.4;

// ---------------------------------------------------------------------
// abgeleitete Maße
// ---------------------------------------------------------------------
W2 = outer_w/2;  H2 = outer_h/2;
open_w  = outer_w - 2*wall;
open_h  = outer_h - 2*wall;
plate_t = frame_t - ledge_t - relief - text_recess;  // Grundplatte B/C
plate_w = open_w - 2*fit_gap;
plate_h = open_h - 2*fit_gap;

logo_s  = logo_w / (logo_bb[1][0] - logo_bb[0][0]);
logo_c  = (logo_bb[0] + logo_bb[1]) / 2;
split_p = logo_s * ([split_u, 0] - logo_c) + logo_off;
c_w_max = plate_w/2 - (split_p[0] + (-plate_h/2 - split_p[1]) * tan(split_a)) + split_gap;

function g_rp(z) = z*gear_m/2;
function g_ra(z) = g_rp(z) + gear_m;
function g_rf(z) = g_rp(z) - 1.25*gear_m;
gear_cd = g_rp(gear_z1) + g_rp(gear_z2);
gb1     = g_ra(gear_z1) + gear_clr + gear_rim;   // Radius Holzscheibe
gb2     = g_ra(gear_z2) + gear_clr + gear_rim;
g1      = [-W2 + gear_in, H2 - gear_in];
g2      = g1 + gear_cd * [cos(gear_angle), sin(gear_angle)];

bulb_s  = bulb_h / (bulb_bb[1][1] - bulb_bb[0][1]);
bulb_c  = [W2, H2] + bulb_pos;

echo(str("Rahmen ", outer_w, " x ", outer_h, " x ", frame_t,
         " | Platten ", plate_t, " + Schrift ", relief, " | Teil C ", c_w_max, " x ", plate_h));
// von export.sh für die Dateinamen gelesen
echo(str("EXPORT pocket=", frame_t - ledge_t, " stock_b=", plate_t + relief, " plate=", plate_t,
         " frame_t=", frame_t, " ledge_t=", ledge_t, " gear_pocket=", gear_pocket,
         " bulb_pocket=", bulb_pocket, " rod_d=", rod_d, " relief=", relief));
assert(plate_t >= 4, "Platten zu dünn: frame_t vergrößern oder ledge_t/relief/text_recess verkleinern");
assert(export_rot % 90 == 0, "export_rot muss ein Vielfaches von 90 sein");
c_quer = (export_rot / 90) % 2 != 0;   // C liegt gedreht auf dem Bett
assert((c_quer ? plate_h : c_w_max) <= bed[0] && (c_quer ? c_w_max : plate_h) <= bed[1], "Teil C passt nicht aufs Druckbett");

// ---------------------------------------------------------------------
// Hilfen
// ---------------------------------------------------------------------
module rrect(w, h, r) { offset(r = r) square([w - 2*r, h - 2*r], center = true); }

// offset-Paar schließt winzige Lücken des SVG-Imports, sonst ist das Mesh
// für die Vereinigung nicht geschlossen (Formänderung < 0,1 mm)
module logo2d() {
    offset(r = -0.05) offset(r = 0.05)
        translate(logo_off) scale(logo_s) translate(-logo_c) import(logo_file);
}

module half(side) {  // Halbebene links (-1) / rechts (+1) der Trennlinie
    translate(split_p) rotate(-split_a)
        translate([side < 0 ? -2000 - split_gap : split_gap, -2000]) square([2000, 4000]);
}

// ---------------------------------------------------------------------
// E – Evolventen-Zahnräder
// ---------------------------------------------------------------------
function inv(a) = tan(a) - a*PI/180;  // a in Grad, Ergebnis in rad

module gear_profile(z) {
    rp = g_rp(z); ra = g_ra(z); rf = g_rf(z);
    rb = rp * cos(gear_pa);
    hw = ((PI*gear_m/2 - gear_bl) / rp) / 2 + inv(gear_pa);  // halbe Zahnbreite am Grundkreis
    function fl(r) = (hw - (r > rb ? inv(acos(rb/r)) : 0)) * 180/PI;
    r0   = max(rb, rf);
    side = [for (i = [0:10]) let(r = r0 + (ra - r0)*i/10) [r*cos(fl(r)), r*sin(fl(r))]];
    base = (rf - 0.5) * [cos(fl(r0)), sin(fl(r0))];
    tooth = concat([[base[0], -base[1]]], [for (p = side) [p[0], -p[1]]],
                   [for (i = [10:-1:0]) side[i]], [base]);
    assert(fl(ra) > 0, "Zahnkopf spitz");
    circle(r = rf);
    for (i = [0:z-1]) rotate(i*360/z) polygon(tooth);
}

module gear2d(z, n_win) {
    rf = g_rf(z);
    difference() {
        gear_profile(z);
        // Speichenfenster, Innenecken r 1,7 für den 1/8"-Fräser
        offset(r = 1.7) offset(delta = -1.7) difference() {
            circle(r = rf - 3.5);
            circle(r = 7);
            for (k = [0:n_win-1]) rotate(k*360/n_win) translate([0, -2.25]) square([rf, 4.5]);
        }
        circle(d = gear_hole);
    }
}
module E1_2d() { gear2d(gear_z1, 5); }
module E2_2d() { gear2d(gear_z2, 4); }
// Drehlage, in der die Zähne ineinandergreifen
module place_g1() { translate(g1) rotate(gear_angle) children(); }
module place_g2() { translate(g2) rotate(gear_angle + 180 + 180/gear_z2) children(); }

// ---------------------------------------------------------------------
// F – Glühbirne
// ---------------------------------------------------------------------
module bulb_raw() {
    translate(bulb_c) scale(bulb_s) translate(-(bulb_bb[0] + bulb_bb[1])/2) import(bulb_file);
}
module bulb_pocket2d() { offset(r = -bulb_merge) offset(r = bulb_merge + bulb_grow) bulb_raw(); }
module F_2d()          { offset(delta = -bulb_clr) bulb_pocket2d(); }
// unten Taschenform, oben das echte Logo (Sockelringe wieder getrennt)
module F3d() {
    linear_extrude(bulb_pocket) F_2d();
    translate([0, 0, bulb_pocket - 0.01]) linear_extrude(bulb_proud + 0.01)
        intersection() { F_2d(); offset(delta = bulb_grow - bulb_clr) bulb_raw(); }
}

// ---------------------------------------------------------------------
// A – Rahmen
// ---------------------------------------------------------------------
module gear_pocket2d() {
    translate(g1) circle(r = g_ra(gear_z1) + gear_clr);
    translate(g2) circle(r = g_ra(gear_z2) + gear_clr);
}
module gear_block2d() {  // Holzscheiben, volle Höhe bis unten
    translate(g1) circle(r = gb1);
    translate(g2) circle(r = gb2);
}
module bulb_halo2d() { offset(r = -10) offset(r = 10 + bulb_halo) bulb_pocket2d(); }
module features2d()  { gear_block2d(); bulb_halo2d(); }

// Außenkontur: Scheiben ragen über den Rand, offset-Paar rundet die Übergänge
module outline2d() {
    offset(r = -organic_r) offset(r = organic_r) union() {
        rrect(outer_w, outer_h, corner_r);
        features2d();
    }
}
// Platten-Tasche: Öffnung ohne Scheiben; Ecken zu den Scheiben mit organic_r
// gerundet (= Hohlkehle), alle anderen mindestens pocket_r
module plate_pocket2d() {
    offset(r = pocket_r) offset(delta = -pocket_r)
    offset(r = organic_r) offset(delta = -organic_r)
        difference() { square([open_w, open_h], center = true); features2d(); }
}
// Durchbruch innerhalb des Auflagestegs
module through2d() {
    offset(r = pocket_r) offset(delta = -pocket_r) offset(delta = -ledge_w) plate_pocket2d();
}
module holes2d() { for (p = [g1, g2]) translate(p) circle(d = rod_d); }

module frame3d() {
    difference() {
        linear_extrude(frame_t) outline2d();
        translate([0, 0, ledge_t])               linear_extrude(frame_t) plate_pocket2d();
        translate([0, 0, -1])                    linear_extrude(frame_t + 2) { through2d(); holes2d(); }
        translate([0, 0, frame_t - gear_pocket]) linear_extrude(gear_pocket + 1) gear_pocket2d();
        translate([0, 0, frame_t - bulb_pocket]) linear_extrude(bulb_pocket + 1) bulb_pocket2d();
    }
}

// ---------------------------------------------------------------------
// B / C – Platten, an Zahnrad-Scheiben und Glühbirne ausgespart
// ---------------------------------------------------------------------
module plate2d() { offset(delta = -fit_gap) plate_pocket2d(); }
module B2d()     { intersection() { plate2d(); half(-1); } }
module C2d()     { intersection() { plate2d(); half(+1); } }
module Btext2d() { intersection() { logo2d(); half(-1); } }
module Ctext2d() { intersection() { logo2d(); half(+1); } }

module B3d() {
    linear_extrude(plate_t) B2d();
    translate([0, 0, plate_t - 0.01]) linear_extrude(relief + 0.01) Btext2d();
}
module Cbase3d() { linear_extrude(plate_t) C2d(); }
module Ctext3d() { translate([0, 0, plate_t]) linear_extrude(relief) Ctext2d(); }

// ---------------------------------------------------------------------
// Ausgabe
// ---------------------------------------------------------------------
col_yell = "#F9A800";  // RAL 1003 Signalgelb

module assembly() {
    color("BurlyWood") frame3d();
    translate([0, 0, ledge_t + explode]) {
        color("Tan")     B3d();
        color("#4A2C1A") Cbase3d();
        color(col_yell)  Ctext3d();
    }
    translate([0, 0, frame_t - gear_pocket + explode]) color("Peru") {
        place_g1() linear_extrude(gear_t) E1_2d();
        place_g2() linear_extrude(gear_t) E2_2d();
    }
    translate([0, 0, frame_t - bulb_pocket + explode]) color(col_yell) F3d();
}

if (part == "assembly")      assembly();
// Exportteile: alle gemeinsam um export_rot gedreht, damit die DXFs zueinander passen
rotate([0, 0, export_rot]) {
if (part == "A_3d")          frame3d();
if (part == "B_3d")          B3d();
if (part == "C_base")        Cbase3d();
if (part == "C_text")        Ctext3d();
if (part == "E1_3d")         linear_extrude(gear_t) E1_2d();
if (part == "E2_3d")         linear_extrude(gear_t) E2_2d();
if (part == "F_3d")          F3d();
// 2D für CAM, alles von oben gefräst
if (part == "A_outline")     outline2d();
// nur der Ring über dem Steg: die Mitte fällt mit A_through ohnehin heraus
if (part == "A_pocket_plate") difference() { plate_pocket2d(); through2d(); }
if (part == "A_through")     through2d();
if (part == "A_pocket_gear") gear_pocket2d();
if (part == "A_pocket_bulb") bulb_pocket2d();
if (part == "A_holes")       holes2d();
if (part == "B_outline")     B2d();
if (part == "B_text")        Btext2d();
if (part == "E1_outline")    E1_2d();
if (part == "E2_outline")    E2_2d();
}
// muss leer sein: Schriftzug berührt weder Zahnrad- noch Glühbirnen-Bereich
if (part == "check_overlap") intersection() { logo2d(); offset(delta = fit_gap) features2d(); }
