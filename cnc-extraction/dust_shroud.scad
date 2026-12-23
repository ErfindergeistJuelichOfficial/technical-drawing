// =====================================================================
//  CNC-Absaugung für Sorotec SFM 1000 PV-ER im Spindle Holder Ø43
//  Anschluss: Bosch GAS 35 Schlauch mit Click&Clean-Muffe (Click-Ring)
//
//  Teile:
//    Teil A  "mount"  – flache Platte, von unten an die M5-Gewinde des
//                       Spindelhalters geschraubt (Senkkopf, bündig)
//    Teil B  "shroud" – Saugglocke mit senkrechter Click&Clean-Buchse
//                       vorne, Bürstennut unten; hält per Magneten
//                       (10x2) an Teil A, zum Werkzeugwechsel abziehen
//    Bürste           – eigene Datei: dust_brush.scad (TPU 95A)
//
//  Koordinatensystem:
//    Ursprung  = Spindelachse, z = 0 = Unterseite Spindelhalter
//    -z        = Richtung Werkstück
//    -y        = Rückseite Halter (Z-Platte / U-Teil)
//    +y        = vorne (Rundung des Halters, einzelne M5 auf R26)
//
//  Alle Maße in mm. "Schätzwert" = bitte nachmessen.
// =====================================================================

/* [Ansicht] */
// assembly = Zusammenbau mit Geistern, mount = Teil A, shroud = Teil B, print = A+B druckfertig, section = Schnitt durch die Buchse
part                 = "assembly"; // [assembly, mount, shroud, print, section, none]
show_ghosts          = true;
$fn = 96;

/* [Spindelhalter] */
holder_w             = 80;
holder_t             = 20;
// Bohrungsmitte über Rückseite
holder_bore_y        = 45;
// Rundung vorne (82 - 45)
holder_top_r         = 37;
// M5-Gewinde Unterseite: Lochkreis R26 (90°/210°/330°)
m5_holes_r26         = [[0, 26], [-22.517, -13], [22.517, -13]];
// M5-Gewinde Unterseite: 2x Abstand 42, 15 über Rückseite
m5_holes_back        = [[-21, -30], [21, -30]];
use_holes_back       = true;
// R26-Löcher werden automatisch ausgelassen, wenn der Senkkopf in den Spindeldurchgang ragt
use_holes_r26        = true;

/* [U-Teil / Z-Platte (nur Anzeige)] */
// lichte Weite zwischen den U-Seiten
u_w                  = 102;
// Dicke einer U-Seite (Schätzwert)
u_side_t             = 10;
// Seiten ragen von der Rückseite nach vorne
u_side_len           = 20;
// Unterkante der U-Seiten relativ zur Halter-Unterseite (0 = bündig, Schätzwert)
u_side_bottom_z      = 0;
// Z-Platte (Träger von Halter und U-Teil): Höhe gesamt
zplate_h             = 140;
// Z-Platte: Tiefe nach hinten (weg vom Halter)
zplate_depth         = 50;
// Z-Platte: ragt so weit unter die Halter-Unterseite
zplate_below         = 10;

/* [Fräsmotor-Knopf vorne (nur Anzeige + Prüfung)] */
// Knopf ragt so weit vor die Halter-Rundung
button_proj          = 12;
button_w             = 25;
// Unterkante Knopf über Halter-Unterseite
button_z             = 20;
button_h             = 20;

/* [Spindel] */
// Ø des schwarzen Motor-Rings unter dem Halter (Schätzwert, bitte messen!)
nose_d               = 47;
// Spiel um den Ring
nose_clear           = 1.5;
// Halterunterseite bis Unterkante Spannmutter (gemessen)
head_clearance       = 36;
// Sicherheitsabstand Glocke über Unterkante Spannmutter
bottom_margin        = 1;
// Ø Spannmutter ER16 (nur Anzeige)
nut_d                = 32;

/* [Teil A – Montageplatte] */
// Dicke der Platte (= Deckel der Glocke)
mount_t              = 5;
// M5 Durchgang
mount_m5_d           = 5.5;
// Senkkopf M5 (DIN 7991 / ISO 10642) Kopf-Ø
mount_m5_head_d      = 10.4;
// Teil A endet vorne so weit vor der Buchse
mount_front_gap      = 1;
// Breite der geraden Rückseite von Teil A (Stabilität an den Schrauben)
mount_back_w         = 80;
// Teil A überlappt das vordere Deckelstück um
mount_overlap        = 3;
// Spiel der Dichtnut in Teil A je Seite
mount_seal_clear     = 0.25;
// Abstand der Dichtfeder zum Senkkopf (Feder ist an den Schrauben unterbrochen)
mount_seal_gap       = 1.5;

/* [Magnete & Dichtung] */
magnet_d             = 10;
magnet_h             = 2;
// Spiel Magnet-Tasche
magnet_tol           = 0.2;
// Lage der Magnet-Ohren: Winkel um die Spindel (0 = rechts, 90 = vorne); das Ohr sitzt außen an der Glockenwand
magnet_angles        = [120, 62, 10, -35, -145, 180];
// Material um die Magnettasche
shroud_ear_wall      = 1.5;
// Boden unter der Magnettasche
shroud_ear_floor     = 1.5;
// Dichtfeder oben auf der Glockenwand (greift in eine Nut in Teil A): Höhe / Breite
shroud_seal_h        = 1.5;
shroud_seal_w        = 1.2;

/* [Teil B – Saugglocke] */
// Drehrichtung der Spindel von oben gesehen (Fräsmotoren: praktisch immer im Uhrzeigersinn)
spin_cw              = true;
// Spiral-Innenraum: Radius an der Zunge (Start)
shroud_volute_r0     = 30;
// Spiral-Innenraum: Radius am Ende (Übergang in den Kanal zur Buchse)
shroud_volute_r1     = 45;
// Winkel der Zunge neben der Buchsenrichtung (Kanalbreite = 2x)
shroud_tongue_angle  = 35;
// Rückseite Glocke: gerade Außenfläche bei dieser y-Position (Freiraum zur Z-Platte)
shroud_back_y        = -44;
// Wandstärke der Glocke
shroud_wall          = 2.4;
// Deckelstück vorne unter der Buchse (Teil A deckt den Rest ab)
shroud_lid_t         = 4;
// 45°-Dach unter dem vorderen Deckelstück: so weit von den Kanalwänden nach innen
shroud_lid_roof      = 12;
// Stufenhöhe für die (nach oben offenen) 45°-Fasen am Bürstenrand
shroud_step_h        = 1;
// Stufenhöhe im spitzen Dach der Bürstennut (klein halten, liegt über Luft)
shroud_groove_step   = 0.4;

/* [Bürstennut] */
brush_w              = 6;
brush_tol            = 0.3;
brush_depth          = 8;
// Materialstärke um die Nut
shroud_rim_wall      = 2;
// Fase außen vom Bürstenrand zur Glockenwand (Winkel zur Waagerechten)
shroud_rim_chamfer_a = 45;

/* [Click&Clean-Buchse] */
// Richtung der Buchse um die Spindel (90 = vorne)
socket_dir           = 90;
// Abstand Buchsenachse zur Spindelachse
socket_dist          = 78;
// Spalt zwischen Buchse und Kammerwand
socket_gap           = 1.5;
// Innen-Ø Buchse (Schlauchmuffe steckt hier hinein)
socket_id            = 45.5;
// Außen-Ø Buchse
socket_od            = 49.5;
// Gesamthöhe Buchse (Boden bis Oberkante)
socket_h             = 30;
// Anschlag-Schulter: Oberkante über Buchsenboden
socket_shoulder_h    = 4;
// Öffnung in der Schulter
socket_shoulder_d    = 32;
// Fase oben innen
socket_chamfer       = 1;
// Buchse so weit in die Kammer versenkt (0 = sitzt auf dem Deckel, stützenfrei)
socket_sink          = 0;
// Rastfenster: Unterkante über Buchsenboden
socket_win_z0        = 8;
// Rastfenster: Ende der schrägen Flanken
socket_win_z1        = 16.3;
// Rastfenster: Scheitel der gewölbten Oberkante
socket_win_ztop      = 19;
// Rastfenster: Winkel-Halbbreite unten
socket_win_a0        = 8;
// Rastfenster: Winkel-Halbbreite oben
socket_win_a1        = 13.7;
// Lage der beiden Fenster (0 = seitlich links/rechts)
socket_win_angle     = 0;
// Außen-Ø Schlauchmuffe (nur Anzeige / Kollisionsprüfung, Schätzwert)
cuff_d               = 56;
cuff_len             = 45;

/* [Hidden] */
eps                  = 0.01;
big                  = 500;
holder_back_y        = -holder_bore_y;
shroud_top_z         = -mount_t;
shroud_lid_bot_z     = shroud_top_z - shroud_lid_t;
shroud_bot_z         = -head_clearance + bottom_margin;
socket_vec           = [cos(socket_dir), sin(socket_dir)];
lobe_r               = socket_od/2 + socket_gap;
socket_bot_z         = shroud_top_z - socket_sink;
socket_top_z         = socket_bot_z + socket_h;
socket_xy            = socket_dist * socket_vec;
nose_hole_r          = nose_d/2 + nose_clear;
groove_hw            = brush_w/2 + brush_tol;                        // halbe Nutbreite
shroud_rim_h         = brush_depth + groove_hw + 1.2;                // Nut + spitzes 45°-Dach + Material
step_xy              = shroud_step_h / tan(shroud_rim_chamfer_a);                  // waagerechter Versatz je Stufe der Außenfase
rim_in_o             = shroud_wall/2 - brush_w/2 - brush_tol - shroud_rim_wall;   // Innenkante Bürstenrand
rim_out_o            = shroud_wall/2 + brush_w/2 + brush_tol + shroud_rim_wall;   // Außenkante Bürstenrand
back_in_y            = shroud_back_y + rim_out_o;                       // gerade Rückseite der Innenkontur
spin_s               = spin_cw ? 1 : -1;
mount_front_y        = socket_dist - socket_od/2 - mount_front_gap;      // Vorderkante Teil A
shroud_lid_front_y   = mount_front_y - mount_overlap;                // ab hier hat B einen eigenen Deckel
shroud_ear_r         = magnet_d/2 + magnet_tol/2 + shroud_ear_wall;         // Radius Magnet-Ohr
shroud_ear_h         = magnet_h + magnet_tol + shroud_ear_floor;            // Höhe des Ohr-Kopfes

// Innenkontur als Punktliste: Spirale (Zunge -> in Drehrichtung um den
// Fräser -> wachsender Radius) + vorderer Bogen der Buchsenkammer.
// Hinten auf back_in_y begrenzt.
function volute_pts(n_sp = 120, n_arc = 36) =
    let(phi_max = 360 - 2 * shroud_tongue_angle,
        th_t    = socket_dir - spin_s * shroud_tongue_angle)
    [for (p = concat(
        [for (i = [0 : n_sp]) let(f = i / n_sp, th = th_t - spin_s * phi_max * f,
                                   r = shroud_volute_r0 + (shroud_volute_r1 - shroud_volute_r0) * f)
            r * [cos(th), sin(th)]],
        [for (i = [0 : n_arc]) let(a = socket_dir + spin_s * (90 - 180 * i / n_arc))
            socket_xy + lobe_r * [cos(a), sin(a)]]))
     [p[0], max(p[1], back_in_y)]];

// Kanal + Buchsenkammer als konvexes Teilstück der Innenkontur
function chan_pts() = let(v = volute_pts()) concat([for (i = [len(v) - 38 : len(v) - 1]) v[i]], [v[0]]);

// Schnittpunkt Strahl (Winkel a, vom Ursprung) mit der Innenkontur -> [Punkt, Außennormale]
function ray_hit(a) =
    let(v = volute_pts(), n = len(v), d = [cos(a), sin(a)],
        hits = [for (i = [0 : n - 1])
                let(p = v[i], q = v[(i + 1) % n], e = q - p,
                    den = d[0] * (-e[1]) - d[1] * (-e[0]))
                if (abs(den) > 1e-9)
                let(t = (p[0] * (-e[1]) - p[1] * (-e[0])) / den,
                    u = (d[0] * p[1] - d[1] * p[0]) / den)
                if (t > 0 && u >= 0 && u <= 1) [t, e]],
        best = hits[search(max([for (h = hits) h[0]]), [for (h = hits) h[0]])[0]],
        e = best[1], nn = [e[1], -e[0]] / norm(e),
        no = nn * d > 0 ? nn : -nn)
    [best[0] * d, no];
// Magnetmitte: außen an der Wand, Tasche beginnt shroud_ear_wall hinter der Innenfläche
magnet_pts = [for (a = magnet_angles) let(h = ray_hit(a)) h[0] + h[1] * shroud_ear_r];
magnet_nrm = [for (a = magnet_angles) ray_hit(a)[1]];

// genutzte M5-Löcher (R26 nur, wenn der Senkkopf neben dem Durchgang Platz hat)
function hole_ok(p) = norm(p) - mount_m5_head_d/2 >= nose_hole_r + 0.8
    && min([for (m = magnet_pts) norm(p - m)]) >= mount_m5_head_d/2 + magnet_d/2 + 1;
mount_holes = concat(
    use_holes_back ? m5_holes_back : [],
    use_holes_r26  ? [for (p = m5_holes_r26) if (hole_ok(p)) p] : []);
echo(str("Teil A nutzt ", len(mount_holes), " M5-Löcher: ", mount_holes));
echo(str("Glocke: Unterkante z=", shroud_bot_z, ", Buchse oben z=", socket_top_z));

assert(shroud_bot_z < shroud_lid_bot_z - shroud_lid_roof - 3, "Glocke zu niedrig");
for (i = [0 : len(magnet_pts) - 1])
    if (magnet_pts[i][1] + magnet_d/2 > mount_front_y - 1)
        echo(str("WARNUNG: Magnet ", i, " liegt vor Teil A – Winkel ändern"));
for (p = mount_holes) for (m = magnet_pts)
    if (norm(p - m) < mount_m5_head_d/2 + magnet_d/2 + 1)
        echo("WARNUNG: Magnet kollidiert mit einer M5-Senkung");
assert(socket_bot_z > shroud_bot_z + 3, "Buchse zu tief versenkt");
if (socket_dist - cuff_d/2 < holder_top_r + button_proj + 1)
    echo("WARNUNG: Schlauchmuffe kollidiert mit dem Knopf – socket_dist vergrößern");
assert(socket_bot_z + socket_win_z0 >= shroud_top_z - 0.01,
       "Rastfenster liegen unter dem Deckel – socket_sink verkleinern");

// Parameter für die Bürsten-Datei (per use<> abrufbar)
function shroud_params() = [shroud_wall, brush_w, brush_tol, brush_depth, shroud_bot_z];

// ---------------------------------------------------------------------
//  2D-Grundformen
// ---------------------------------------------------------------------
module back_keep2d() { translate([-big/2, shroud_back_y]) square([big, big]); }

// Innenkontur der Glocke (Spirale + Kanal zur Buchse, nicht konvex).
// Alle Offsets (Wand, Nut, Rand, Bürste) folgen dieser Kontur.
module bell_shape2d(o = 0) {
    offset(r = o) polygon(volute_pts());
}

// Außenkontur der Glocke: Wand folgt überall der Spirale (spart Material),
// hinten gerade durch die abgeflachte Innenkontur (back_in_y).
module body2d() { bell_shape2d(shroud_wall); }

module band2d(o1, o2) { difference() { bell_shape2d(o2); bell_shape2d(o1); } }

// konvexe Kontur für Teil A: deckt die Glocke oben ab (Teil A ist der Deckel),
// inkl. Magnet-Ohren, hinten gerade und breit für die Schrauben
module mount_body2d() {
    hull() {
        bell_shape2d(shroud_wall);
        translate([-mount_back_w/2, shroud_back_y]) square([mount_back_w, eps]);
        for (m = magnet_pts) translate(m) circle(r = shroud_ear_r + 1);
    }
}

module holder2d() {
    hull() {
        translate([-holder_w/2, holder_back_y]) square([holder_w, holder_bore_y + 10]);
        intersection() { circle(r = holder_top_r); translate([-big/2, 0]) square(big); }
    }
}

module mount2d() {
    intersection() {
        mount_body2d();
        translate([-big/2, -big/2]) square([big, big/2 + mount_front_y]);
    }
}

// Dichtfeder-Verlauf (nur dort, wo Teil A darüber liegt)
// An den Senkkopfschrauben unterbrochen: dort sitzt der Schraubenkopf bündig
// in der Unterseite von Teil A, Nut und Feder würden mit ihm kollidieren.
module seal2d(extra = 0) {
    difference() {
        intersection() {
            band2d(shroud_wall/2 - shroud_seal_w/2 - extra, shroud_wall/2 + shroud_seal_w/2 + extra);
            translate([-big/2, -big/2]) square([big, big/2 + mount_front_y - 1.5]);
        }
        for (p = mount_holes) translate(p) circle(d = mount_m5_head_d + 2 * mount_seal_gap - 2 * extra);
    }
}

// ---------------------------------------------------------------------
//  Teil A – Montageplatte
// ---------------------------------------------------------------------
module mount() {
    difference() {
        translate([0, 0, -mount_t]) linear_extrude(mount_t) mount2d();
        // Spindeldurchgang
        translate([0, 0, -mount_t - 1]) cylinder(r = nose_hole_r, h = mount_t + 2);
        // M5 mit Senkung von unten
        for (p = mount_holes) translate([p[0], p[1], -mount_t - eps]) {
            cylinder(d = mount_m5_d, h = mount_t + 1, $fn = 32);
            cylinder(d1 = mount_m5_head_d + 0.4, d2 = 0, h = (mount_m5_head_d + 0.4) / 2, $fn = 32);
        }
        // Magnettaschen (von unten)
        for (m = magnet_pts)
            translate([m[0], m[1], -mount_t - eps])
                cylinder(d = magnet_d + magnet_tol, h = magnet_h + magnet_tol, $fn = 48);
        // Nut für die Dichtfeder von Teil B
        translate([0, 0, -mount_t - eps]) linear_extrude(shroud_seal_h + 0.3) seal2d(mount_seal_clear);
    }
}


// ---------------------------------------------------------------------
//  Click&Clean-Buchse (lokal: Boden bei z=0, Achse +z)
// ---------------------------------------------------------------------
module window2d() {
    // Fensterkontur in (Umfangsrichtung, z), gemessen am Außenradius
    s0 = socket_od/2 * tan(socket_win_a0);
    s1 = socket_od/2 * tan(socket_win_a1);
    dz = socket_win_ztop - socket_win_z1;
    R  = (s1*s1 + dz*dz) / (2*dz);       // Bogen durch (±s1, z1) und (0, ztop)
    union() {
        polygon([[-s0, socket_win_z0], [s0, socket_win_z0], [s1, socket_win_z1], [-s1, socket_win_z1]]);
        intersection() {
            translate([0, socket_win_ztop - R]) circle(r = R);
            translate([-s1, socket_win_z1 - eps]) square([2*s1, dz + 1]);
        }
    }
}

module socket_cut() {
    // Bohrung für die Muffe
    translate([0, 0, socket_shoulder_h]) cylinder(d = socket_id, h = socket_h);
    // Fase oben innen
    translate([0, 0, socket_h - socket_chamfer])
        cylinder(d1 = socket_id, d2 = socket_id + 2*socket_chamfer + eps, h = socket_chamfer + eps);
    // Luftöffnung in der Schulter
    translate([0, 0, -1]) cylinder(d = socket_shoulder_d, h = socket_shoulder_h + 2);
    // zwei gegenüberliegende Rastfenster
    for (a = [0, 180])
        rotate([0, 0, socket_dir + 90 + socket_win_angle + a])
            rotate([90, 0, 90]) linear_extrude(socket_od/2 + 2) window2d();
}

module at_socket() { translate([socket_xy[0], socket_xy[1], socket_bot_z]) children(); }

// ---------------------------------------------------------------------
//  Teil B – Saugglocke
// ---------------------------------------------------------------------
// Magnet-Ohr außen an der Wand: Kopf mit Tasche, darunter 45° auslaufend
module ear(i) {
    m = magnet_pts[i]; n = magnet_nrm[i];
    w = m - n * (shroud_ear_r - shroud_wall/2);                     // Punkt auf der Wandmitte
    hull() {
        translate([m[0], m[1], shroud_top_z - shroud_ear_h]) cylinder(r = shroud_ear_r, h = shroud_ear_h, $fn = 48);
        translate([w[0], w[1], shroud_top_z - shroud_ear_h - 2 * shroud_ear_r]) cylinder(r = shroud_wall/2, h = eps, $fn = 16);
    }
}

// vorderes Deckelstück unter der Buchse: 45° von den Kanalwänden nach innen
// und 45° zur offenen Hinterkante (stützenfrei)
module front_lid() {
    difference() {
        intersection() {
            translate([0, 0, shroud_lid_bot_z - shroud_lid_roof]) linear_extrude(shroud_lid_t + shroud_lid_roof) bell_shape2d(0.01);
            translate([-big/2, shroud_lid_front_y, -big/2]) cube(big);
        }
        // frei bleibt nur, was weder über dem 45°-Dach von den Kanalwänden
        // noch über der 45°-Rampe von der offenen Hinterkante liegt
        intersection() {
            hull() {
                translate([0, 0, shroud_lid_bot_z - shroud_lid_roof - eps]) linear_extrude(eps) polygon(chan_pts());
                translate([0, 0, shroud_lid_bot_z]) linear_extrude(eps) offset(r = -shroud_lid_roof) polygon(chan_pts());
            }
            translate([0, shroud_lid_front_y, shroud_lid_bot_z]) rotate([45, 0, 0])
                translate([-big/2, -big, -big/2]) cube(big);
        }
    }
}

module shroud() {
    n_out = ceil((rim_out_o - shroud_wall) / step_xy);
    difference() {
        union() {
            difference() {
                union() {
                    // Bürstenrand
                    translate([0, 0, shroud_bot_z]) linear_extrude(shroud_rim_h) bell_shape2d(rim_out_o);
                    // gestufte Fase außen: Rand -> Wand (Stufen zeigen nach oben)
                    for (i = [1 : n_out])
                        translate([0, 0, shroud_bot_z + shroud_rim_h + (i - 1) * shroud_step_h - eps])
                            linear_extrude(shroud_step_h + eps)
                                bell_shape2d(max(shroud_wall, rim_out_o - i * step_xy));
                    // Glockenwand bis unter Teil A
                    translate([0, 0, shroud_bot_z]) linear_extrude(shroud_top_z - shroud_bot_z) body2d();
                }
                // Innenraum: oben offen, Teil A ist der Deckel
                translate([0, 0, shroud_bot_z - 1]) linear_extrude(shroud_top_z - shroud_bot_z + 2) bell_shape2d(0);
            }
            front_lid();
            for (i = [0 : len(magnet_pts) - 1]) ear(i);
            // Dichtfeder oben
            translate([0, 0, shroud_top_z - eps]) linear_extrude(shroud_seal_h + eps) seal2d();
            // Buchse
            at_socket() cylinder(d = socket_od, h = socket_h);
            // Bürstenrand innen
            translate([0, 0, shroud_bot_z]) linear_extrude(shroud_rim_h) band2d(rim_in_o, 0.01);
            // gestufter Übergang Rand -> Wand innen (Stufen zeigen nach oben)
            for (i = [0 : ceil(-rim_in_o / shroud_step_h) - 1])
                translate([0, 0, shroud_bot_z + shroud_rim_h + i * shroud_step_h - eps])
                    linear_extrude(shroud_step_h + eps)
                        band2d(rim_in_o + (i + 1) * shroud_step_h, 0.01);
        }
        at_socket() socket_cut();
        // Luftweg in die Buchse: Schulteröffnung durch den Deckel, darunter 45°-Trichter
        translate([socket_xy[0], socket_xy[1], shroud_lid_bot_z - eps])
            cylinder(d = socket_shoulder_d, h = socket_bot_z - shroud_lid_bot_z + 1);
        intersection() {
            translate([socket_xy[0], socket_xy[1], shroud_lid_bot_z - shroud_lid_roof - 1])
                cylinder(r1 = socket_shoulder_d/2 + shroud_lid_roof + 1, r2 = socket_shoulder_d/2, h = shroud_lid_roof + 1 + eps);
            translate([0, 0, shroud_bot_z]) linear_extrude(big) bell_shape2d(0);
        }
        // Bürstennut mit spitzem 45°-Dach
        translate([0, 0, shroud_bot_z - eps])
            linear_extrude(brush_depth + eps) band2d(shroud_wall/2 - groove_hw, shroud_wall/2 + groove_hw);
        for (i = [1 : ceil(groove_hw / shroud_groove_step) - 1])
            translate([0, 0, shroud_bot_z + brush_depth + (i - 1) * shroud_groove_step - eps])
                linear_extrude(shroud_groove_step + 2 * eps)
                    band2d(shroud_wall/2 - groove_hw + i * shroud_groove_step, shroud_wall/2 + groove_hw - i * shroud_groove_step);
        // Magnettaschen (von oben)
        for (m = magnet_pts)
            translate([m[0], m[1], shroud_top_z - magnet_h - magnet_tol])
                cylinder(d = magnet_d + magnet_tol, h = magnet_h + magnet_tol + eps, $fn = 48);
        // Freiraum Z-Platte
        translate([-big/2, shroud_back_y - big, -big/2]) cube(big);
    }
}

// ---------------------------------------------------------------------
//  Geister (nur Anzeige)
// ---------------------------------------------------------------------
module ghosts() {
    // Spindelhalter mit M5-Gewinden
    %difference() {
        linear_extrude(holder_t) holder2d();
        translate([0, 0, -1]) cylinder(d = 43, h = holder_t + 2);
        for (p = concat(m5_holes_r26, m5_holes_back))
            translate([p[0], p[1], -1]) cylinder(d = 5, h = 14, $fn = 16);
    }
    // U-Teil Seiten
    %for (s = [-1, 1])
        color("Red")
        translate([s > 0 ? u_w/2 : -u_w/2 - u_side_t, holder_back_y, u_side_bottom_z])
            cube([u_side_t, u_side_len, holder_t - u_side_bottom_z + 40]);
    // Z-Platte (Träger von Halter + U-Teil)
    %color("Red")
        translate([-u_w/2 - u_side_t, holder_back_y - zplate_depth, -zplate_below])
            cube([u_w + 2*u_side_t, zplate_depth, zplate_h]);
    // Knopf am Fräsmotor vorne
    %color("Red")
        translate([-button_w/2, holder_top_r - 5, button_z])
            cube([button_w, button_proj + 5, button_h]);
    // Motor, schwarzer Ring, Spannmutter, Fräser
    %translate([0, 0, holder_t]) cylinder(d = 76, h = 80);
    %translate([0, 0, -4]) cylinder(d = nose_d, h = 4);
    %translate([0, 0, -head_clearance]) cylinder(d = nut_d, h = 20, $fn = 6);
    %translate([0, 0, -head_clearance + 20]) cylinder(d = 18, h = head_clearance - 24);
    %translate([0, 0, -head_clearance - 25]) cylinder(d = 8, h = 25);
    // Schlauchmuffe
    %translate([socket_xy[0], socket_xy[1], socket_bot_z + socket_shoulder_h]) {
        cylinder(d = socket_id - 0.5, h = socket_h - socket_shoulder_h);
        translate([0, 0, socket_h - socket_shoulder_h]) cylinder(d = cuff_d, h = cuff_len);
    }
}

// ---------------------------------------------------------------------
//  Ausgabe
// ---------------------------------------------------------------------
if (part == "assembly") {
    color("SteelBlue") mount();
    color("Orange")    shroud();
    if (show_ghosts) ghosts();
} else if (part == "mount") {
    mount();
} else if (part == "shroud") {
    shroud();
} else if (part == "print") {
    // Teil A: Seite zum Halter auf dem Bett, Senkungen/Taschen oben offen
    translate([0, -110, 0]) rotate([180, 0, 0]) mount();
    // Teil B: Bürstenrand auf dem Bett, Buchse nach oben (stützenfrei)
    translate([0, 0, -shroud_bot_z]) shroud();
} else if (part == "section") {
    difference() {
        union() { color("SteelBlue") mount(); color("Orange") shroud(); }
        translate([0, -big/2, -big/2]) cube(big);
    }
    if (show_ghosts) ghosts();
}
