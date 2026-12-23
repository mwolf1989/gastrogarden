// ============================================================================
//  Open Source Smart Garden - 3D-Druck-Teile
//  Gehaeuse (Rahmen) um einen Edelstahl-GN-Behaelter, Pflanzdeckel,
//  zwei Seitenmodule (Technik) und Lampenbogen.
//
//  ACHTUNG: gn = "1/6" ergibt hier noch das ALTE kleine Gehaeuse mit zwei Seitenmodulen. Das aktuelle (STL in
//  stl_gn1_6*) liegt als STEP und Partdown in quelle_gn1_6/. Aus dieser Datei kommen fuer GN 1/6 nur noch
//  net_pot, plug_pot, float_stalk und gauge_ring.
//
//  Alle Masse in mm. Vorlage ueber  gn = "1/6"  oder  "1/2"  waehlen.
//  Teil waehlen ueber  part = "...";  (Liste ganz unten)
//  Export:  openscad -D 'gn="1/6"' -D 'part="frame"' -o frame.stl smart_garden.scad
//
//  Lizenz-Vorschlag: CERN-OHL-S-2.0
// ============================================================================

gn   = "1/6";        // "1/6" (HENDI GN 1/6, 100 mm)  oder  "1/2" (150 mm)
part = "assembly";
look = "apple";      // "apple", "braun", "riffel" (oder "glatt"), Erklaerung unten bei "Riffel-Aussenhaut"
bed  = 220;          // nutzbare Druckbettkante; groessere Teile werden geteilt
post_pos = 1;        // Raststufe Lampenhoehe fuer die Vorschau (0..2)
// Lite-Variante (fertiges Relaisboard, keine Sensoren, docs/lite.md): Deckel ohne Fuehlerloch und linke
// Kabelkerbe, Module ohne USB-Fenster, Aussendeckel mit Halter fuer die DC-Buchse mit Schraubklemme.
lite = false;
tray_t   = 2;
tray_rail = 3;            // Leistenhoehe -> Board 5 mm ueber der Trayplatte
relay_max = [90, 45, 24]; // groesstes Board: Laenge (entlang der Wand), Breite (zum Deckel), Hoehe
relay_dy  = 8;            // Abstand zur vorderen (USB-)Ecke

big = (gn == "1/2");
// Werkzeuglos gesteckt (GN 1/2): Rahmenviertel mit Schwalbenschwanz, Deckelviertel als Puzzle,
// Seitenmodule auf Schwalbenschwanz-Schienen, Aussendeckel mit Rastzungen, Bogen mit Rastnasen,
// Hoehenraste mit gedrucktem Steckstift, LED-Traeger mit Klammern. Keine Schraube, kein Werkzeug.
tl  = big;
pump = big;          // Pumpe mit Tropfverteiler (nur GN 1/2)

/* ---------- GN-Behaelter: VOR DEM DRUCK AM ECHTEN BEHAELTER NACHMESSEN ---- */
gn_len      = big ? 325 : 176;   // Flansch aussen, lange Seite
gn_wid      = big ? 265 : 162;   // Flansch aussen, kurze Seite
gn_depth    = big ? 150 : 100;   // Gesamthoehe inkl. Flansch
gn_flange_h = 6;                 // Hoehe Rollrand
gn_body_len = big ? 300 : 154;   // Korpus aussen unter dem Flansch (Annahme)
gn_body_wid = big ? 240 : 140;
gn_bot_len  = big ? 280 : 142;   // Korpus aussen am Boden (Annahme)
gn_bot_wid  = big ? 220 : 128;
gn_r        = big ? 18 : 12;

/* ---------- Rahmen ---------- */
clear      = 1.5;    // Spiel um den Flansch
wall       = big ? 4 : 3;
floor_gap  = 10;     // Luft unter dem Behaelterboden
ledge_w    = big ? 8 : 6;
ledge_t    = 3;
outer_r    = big ? 20 : 14;
bottom_lip = 6;

/* ---------- Deckel / Pflanzplatte ---------- */
lid_t      = 6;
pot_hole_d = 47;     // Netztopf 50 mm (2"), Rand liegt auf
// Gedruckter Pflanzkorb fuer Kokos-Quelltoepfe (trocken 34 mm, gequollen ca. 36-40 mm)
basket_h     = 50;    // Tiefe unter dem Rand
basket_od_t  = 46;    // aussen oben (passt in pot_hole_d)
basket_od_b  = 43;    // aussen unten
basket_wall  = 1.6;
pots  = big ? [for (i=[0:3], j=[0:1]) [(i-1.5)*75, (j-0.5)*120]]
            : [[-37, 22], [37, 22]];
// Ports: [x, y, d]  -> Nachfuellen, Schwimmer M10, DS18B20
// GN 1/6 ("calm"): Pflanzen vorn, Technik hinten unter einer Blende (lid_cover), Lampenhaube statt offener
// Rinne, schmalerer Deckel mit sichtbarem Edelstahlrand. calm = false ergibt den Stand davor.
calm = !big && (look == "apple" || look == "braun" || look == "riffel");
fill_port  = big ? [-75,   0, 30]  : calm ? [-38, -36, 30] : [-42, -40, 25];
// Schwimmer haengt bei beiden Groessen am Halter float_stalk tief im Behaelter (Loch 25 mm). Direkt im Deckel
// wuerde er schon bei ca. 5 cm Wasser "leer" melden, also in den Kratky-Phasen mit Luftspalt dauernd.
// calm: weiter innen, weil der echte HENDI-Behaelter sehr runde Ecken hat (ca. R50 am Rand)
float_port = big ? [ 75,   0, 25] : calm ? [ 36, -30.5, 25] : [ 52, -38, 25];
pump_port  = [0, 0, 22];         // Schlauch 8/12 mm + Verteiler, nur GN 1/2
temp_port  = big ? [140, -20, 7]   : calm ? [ 0, -50, 7] : [ 60, -10, 7];

/* ---------- Riffel-Aussenhaut (Optik) ---------- */
// Senkrechte Riffeln aussen an Rahmen, Seitenmodulen und Aussendeckeln. Die Haut wird nur aussen
// aufgesetzt (flute_d dick); Rillengrund = alte Aussenflaeche, alle Innenmasse bleiben gleich.
// Rillenflanken 45 Grad -> stuetzenfrei, auch bei liegend gedruckten Modulen und Deckeln.
// Aussehen: "apple" (grosse Radien, gerundete Oberkante, runder Bogen ohne Huelsen, Deckel geclipst),
// "braun" (gleiche Technik wie apple, aber klare Quader mit kleinen Radien, Rechteckbogen, Lochraster),
// "riffel" (senkrechte Riffeln, PR #22) oder "glatt" (urspruenglicher Kasten)
// look: siehe oben bei gn
braun     = (look == "braun");
apple     = (look == "apple") || braun;   // apple = neue Technik (Rastdeckel, Distanzringe, Rastnoppen)
flutes    = (look == "riffel");
flute_d   = 2;       // Tiefe der Rillen = Dicke der Haut
flute_p   = 7.75;    // Soll-Teilung, wird je Flaeche so angepasst, dass Fugen in einer Rille liegen
flute_b   = 1.4;     // Breite am Rillengrund
band_bot  = 8;       // glatter Sockel unten
band_top  = 14;      // glattes Band oben
vent_w    = 1.2;     // Lueftungsschlitze im Rillengrund der Aussendeckel

/* ---------- Seitenmodule ---------- */
mod_d    = 60;
// GN 1/6: Module so breit wie der Rahmen -> ein buendiger Block. GN 1/2: 140 mm (Druckbett).
mod_full = !big && (!apple || braun);   // Apple: abgesetzte Module wie GN 1/2. Braun/Riffel GN 1/6: ein buendiger Block
// Apple: aussen 5 mm dickere Laengswaende (Platz fuer die Rundung der Oberkante)
skin_a   = apple ? 5 : 0;  // zusaetzliche Wandstaerke aussen an den Laengsseiten
r_top    = braun ? 1.5 : 6;            // Rundung der Oberkante (Apple)
foot     = braun ? 3 : 2;            // 45-Grad-Fase unten (Apple)
mod_R    = braun ? 4 : 12;            // Eckradius der Module in der Draufsicht (Apple). Groesser geht nicht: Platine mit DC/USB sitzt in der Ecke
mod_w    = !mod_full ? 140 : 162 + 2*1.5 + 2*3 + 2*skin_a;   // buendiger Block: so breit wie der Rahmen
mod_wall = big ? 3 : 2.4;
// Steuerplatine (fertig bestueckt, Zielmasse aus dem Hardware-Thread)
// Platine mit aufgestecktem Seeed XIAO ESP32C3 (hardware/, PR #11): 66 x 40 mm,
// M3 je 3,5 mm vom Rand. Platinenkoordinaten (KiCad): x 0..66 von links, y 0..40 von unten.
// Einbau: Unterkante (DC-Buchse, Klemmen) zum Aussendeckel, linke Kante (USB-C am XIAO)
// zur vorderen Modulwand (-y), rechte Kante (DS18B20) nach +y.
board_l  = 66;
board_w  = 40;
board_hole_in = 3.5;
board_h  = 16;       // Bauhoehe ueber Platine
board_so = 5;        // Abstandshalter
dc_pos   = [12, 6.5];     // DC-Buchse: x auf der Platine, Mitte ueber Platine
dc_over  = 2;             // Ueberstand ueber die Unterkante
dc_hole  = 11;            // Loch im Aussendeckel
usb_pos  = [24, 12];      // USB-C am XIAO: y auf der Platine, Mitte ueber Platine (Seeed-Angabe, nicht gemessen)
usb_win  = [16, 12];      // Fenster in der Modulwand (Breite, Hoehe)

/* ---------- Lampenbogen ---------- */
prof_t    = braun ? (big ? 20 : 13) : big ? 24 : 16;    // Profil in Bogenebene (Braun schlanker)
prof_w    = braun ? (big ? 32 : 22) : big ? 36 : 24;    // Profil quer zur Bogenebene
prof_wall = big ? 2.4 : 2;
prof_r    = 3;
// Apple: grosse Bogenradien (Pfostenlaenge gleicht aus, LED-Hoehen bleiben)
bend_R    = braun ? (big ? 20 : 14) : apple ? (big ? 65 : 55) : (big ? 60 : 40);    // Mittellinien-Radius Bogenecke
bend_stub = braun ? (big ? 45 : 35) : apple ? (big ? 20 : 15) : (big ? 25 : 20);   // Braun: lange Enden, damit der Pfosten aufs 220er-Bett passt    // gerade Enden an der Bogenecke (Steckverbinder)
post_len0 = big ? 240 : 220;
ext_len   = 100;              // optionale Pfostenverlaengerung
plug_len  = big ? 40 : 30;
plug_clr  = 0.2;
plug_hz   = [plug_len/2 - 10, plug_len/2 + 10];   // Loecher/Rastnasen: je 10 mm hinter der Fuge wie in den Profilen
collar_h  = big ? 40 : 30;    // Steckhuelse ueber dem Modul
sleeve_d  = big ? 60 : 50;    // Huelse im Modul
pin_d     = tl ? 6.4 : 3.4;   // GN 1/2: gedruckter Steckstift 6 mm, GN 1/6: Schraube M3
pin_holes = big ? [80, 55, 30] : [60, 40, 20];
// Apple: keine Huelse ueber dem Modul. Der Pfosten steckt 70/80 mm tief im Modul und steht auf
// 0, 1 oder 2 gedruckten Distanzringen (post_spacer) -> gleiche drei Hoehenstufen wie vorher, ohne Stift.
sleeve_depth = big ? 80 : 70;
spacer_h  = big ? 25 : 20;
// Laenge so, dass die LED-Hoehen gleich bleiben (tiefere Aufnahme, anderer Bogenradius)
post_len  = apple ? post_len0 + sleeve_depth + collar_h/2 - pin_holes[0] + ((big ? 60+25 : 40+20) - bend_R - bend_stub) : post_len0;
led_len   = 150;              // LED-Leiste im Alu-Profil 17 x 8
led_prof_w = 17.4;
led_prof_h = 8;
led_rows  = big ? [-32, 32] : [0];   // GN 1/2: zwei gleiche Leisten nebeneinander

/* ---------- Steckverbindungen (werkzeuglos) ---------- */
fit       = 0.2;     // Spiel je Seite; bei strammem Drucker 0.25
dt_neck   = 6;       // Schwalbenschwanz: Breite am Ansatz
dt_head   = 9.5;     //   Breite am Kopf
dt_len    = 5;       //   Tiefe
jb_d      = 12;      // Verbindungsblock innen an der Rahmenwand (GN-Korpus hat 14 mm Luft)
jb_w      = 14;      // halbe Blockbreite je Seite der Fuge
rail_neck = 7; rail_head = 11; rail_h = 4;   // Schiene Seitenmodul

$fn = 48;
eps = 0.01;

// ---------------------------------------------------------------- abgeleitet
fin_len  = gn_len + 2*clear;
fin_wid  = gn_wid + 2*clear;
fout_len = fin_len + 2*wall;
fout_wid = fin_wid + 2*wall;
in_r     = outer_r - wall;
split    = fout_len > bed || fout_wid > bed;
ledge_z  = floor_gap + gn_depth - gn_flange_h;   // Unterkante Flansch
frame_h  = ledge_z + gn_flange_h + lid_t;        // Oberkante buendig mit Deckel
mod_h    = frame_h;
mod_x0   = fout_len/2;
post_x   = mod_x0 + mod_d/2;
sock_bot = apple ? mod_h - sleeve_depth - 3 : mod_h - sleeve_d;
pin_z    = mod_h + collar_h/2;
post_bot = apple ? mod_h - sleeve_depth + post_pos*spacer_h : pin_z - pin_holes[post_pos];
post_top = post_bot + post_len;
bar_z    = post_top + bend_stub + bend_R;
bar_half = post_x - bend_R - bend_stub;
bar_split= 2*bar_half > bed;
cable_w  = big ? 24 : 20;
cable_y0 = -cable_w - (big ? 12 : 13);           // Durchfuehrung bei den Sensoren
cable_dz = big ? 24 : 18;
// Kabeldurchfuehrung rechts bei cable_y0, links punktsymmetrisch -> beide Module gleich
function cy(s) = s>0 ? cable_y0 : -cable_y0-cable_w;
led_z    = bar_z - prof_t/2 - 3 - led_prof_h;     // ca. LED-Unterkante

echo(str("GN ", gn, " | Rahmen aussen ", fout_len, " x ", fout_wid + 2*skin_a, " x ", frame_h, " | geteilt: ", split));
echo(str("Gesamt: Breite ", 2*(post_x + mod_d/2), "  Hoehe ", bar_z + prof_t/2));
echo(str("LED ueber Deckel: ", led_z - frame_h, " mm (Stufe ", post_pos, "), Stufen ",
    apple ? [for (k=[0:2]) mod_h-sleeve_depth+k*spacer_h+post_len+bend_stub+bend_R-prof_t/2-3-led_prof_h-frame_h]
          : [for (h=pin_holes) pin_z-h+post_len+bend_stub+bend_R-prof_t/2-3-led_prof_h-frame_h]));

// ---------------------------------------------------------------- Helfer
module rrect(l, w, r) { offset(r=r) square([l-2*r, w-2*r], center=true); }
module rbox(l, w, h, r) { linear_extrude(h) rrect(l, w, r); }
// Apple-Profil: vorne (-y) halbrund wie ein Rohr, hinten zwei 45-Grad-Fasen -> liegend mit der Rundung
// nach oben stuetzenfrei druckbar. flip spiegelt vorne/hinten (fuer die Bogenecke).
prof_ch = prof_t/4;
module prof_outer2d(flip=false) mirror([0, flip ? 1 : 0]) {
    if (braun) offset(r=1.5) square([prof_t-3, prof_w-3], center=true);   // Braun: Rechteckprofil
    else if (apple) hull() {
        translate([0, -prof_w/2 + prof_t/2]) circle(d=prof_t, $fn=64);
        polygon([[-prof_t/2, -prof_w/2 + prof_t/2], [prof_t/2, -prof_w/2 + prof_t/2], [prof_t/2, prof_w/2 - prof_ch],
                 [prof_t/2 - prof_ch, prof_w/2], [-prof_t/2 + prof_ch, prof_w/2], [-prof_t/2, prof_w/2 - prof_ch]]);
    } else offset(r=prof_r) square([prof_t-2*prof_r, prof_w-2*prof_r], center=true);
}
module prof_inner2d(flip=false) {
    // Kanal: vorne 45-Grad-Dach statt Halbkreis -> beim liegenden Druck keine Bruecke
    ri = prof_t/2 - prof_wall; cy = -prof_w/2 + prof_t/2;
    if (apple) mirror([0, flip ? 1 : 0]) intersection() {
        offset(delta=-prof_wall) prof_outer2d(false);
        polygon([[-ri, cy], [0, cy - ri], [ri, cy], [ri, prof_w], [-ri, prof_w]]);
    }
    else offset(r=1) square([prof_t-2*prof_wall-2, prof_w-2*prof_wall-2], center=true);
}
// Verdrehschutz: V-Rippe (45-Grad-Flanken, stuetzenfrei) an der Innenwand zur Bogenmitte (2D -x).
// Steckhuelse hat die passende Nut -> Pfosten, Ecke und Quertraeger gehen nur richtig herum zusammen.
key_h  = 1.2;
key_y  = apple ? (-prof_w/2 + prof_t/2 + prof_w/2 - prof_wall)/2 - 1 : 0;   // Hoehe der Rippe an der Wand
module key2d() let(x0 = -(prof_t/2 - prof_wall))
    polygon([[x0 - 1, key_y - key_h - 1], [x0, key_y - key_h], [x0 + key_h, key_y], [x0, key_y + key_h], [x0 - 1, key_y + key_h + 1]]);
module profile2d(flip=false, key=true) difference() {
    prof_outer2d(flip);
    difference() { prof_inner2d(flip); if (key) mirror([0, flip ? 1 : 0]) key2d(); }
}
// Markierung wie bei Zeltstangen: kurze Rille hinten, auf der Seite der Rippe, an jedem Steckende.
// Richtig gesteckt laufen die Rillen ueber die Fuge durch und zeigen beide zur Bogenmitte.
mark_x = -(prof_t/2 - (braun ? 1.5 : apple ? prof_ch : prof_r))/2 - 0.8;
mark_l = 14;   // laeuft seitlich am Rastloch vorbei
// Riffel: Profil vorne/hinten gleich -> Rille auf beiden Seiten
module end_marks(len, ends=[0, 1], flip=false) mirror([0, flip ? 1 : 0, 0])
    for (e=ends, sy=apple ? [1] : [1, -1]) mirror([0, sy < 0 ? 1 : 0, 0])
        translate([mark_x - 0.8, prof_w/2 - 0.8, e ? len - mark_l : -1]) cube([1.6, 2, mark_l + 1]);
// Steckprofil mit Rippe und Markierungen an den angegebenen Enden
module prof_extrude(len, flip=false, ends=[0, 1]) difference() { linear_extrude(len) profile2d(flip); end_marks(len, ends, flip); }
// Loch fuer die Rastnase: nur durch die Rueckwand (+y), vorne bleibt glatt. Sonst quer durch.
module snap_hole(flip=false) if (apple) mirror([0, flip ? 1 : 0, 0]) rotate([-90,0,0]) cylinder(d=3.3, h=prof_w/2 + 1); else ycyl(3.3, 60);
// Weicher Koerper: Oberkante mit Radius rt gerundet, unten 45-Grad-Fase ft. children() = konvexe 2D-Kontur
module soft_prism(h, rt, ft) hull() {
    if (ft > 0) linear_extrude(eps) offset(delta=-ft) children();
    translate([0,0,ft]) linear_extrude(h - rt - ft) children();
    for (a=[0:10:90]) translate([0,0,h - rt + rt*sin(a)]) linear_extrude(eps) offset(delta=-rt*(1-cos(a))) children();
}
module xcyl(d, h) rotate([0,90,0]) cylinder(d=d, h=h, center=true);
module ycyl(d, h) rotate([90,0,0]) cylinder(d=d, h=h, center=true);

// ============================================================ RAHMEN
module ledge() {
    li_l = fin_len - 2*ledge_w; li_w = fin_wid - 2*ledge_w;
    zt = ledge_z; zb = ledge_z - ledge_t - ledge_w;
    difference() {
        translate([0,0,zb]) rbox(fin_len+1, fin_wid+1, zt-zb, in_r);
        translate([0,0,zb-1]) rbox(li_l, li_w, zt-zb+2, max(2, in_r-ledge_w));
        hull() {   // 45-Grad-Fase -> stuetzenfrei
            translate([0,0,zb-eps]) rbox(fin_len, fin_wid, eps, in_r);
            translate([0,0,zt-ledge_t]) rbox(li_l, li_w, eps, max(2, in_r-ledge_w));
        }
    }
}
seam_fl_w = 12; seam_fl_t = 4;
seam_top  = ledge_z - ledge_t - ledge_w - 2;
seam_z    = [25, seam_top/2 + 12, seam_top-12];
module seam_flanges() for (s=[-1,1]) {
    translate([-seam_fl_t, s*(fin_wid/2 - seam_fl_w/2) - seam_fl_w/2, 0]) cube([2*seam_fl_t, seam_fl_w, seam_top]);
    translate([s*(fin_len/2 - seam_fl_w/2) - seam_fl_w/2, -seam_fl_t, 0]) cube([seam_fl_w, 2*seam_fl_t, seam_top]);
}
module seam_holes() for (s=[-1,1], z=seam_z) {
    translate([0, s*(fin_wid/2 - seam_fl_w + 5), z]) xcyl(4.4, 40);
    translate([s*(fin_len/2 - seam_fl_w + 5), 0, z]) ycyl(4.4, 40);
}
mod_hy    = big ? 45 : 28;   // Schrauben/Schienen Modul-Rahmen (unabhaengig von der Modulbreite)
mod_holes = [[-mod_hy, big?25:40], [mod_hy, big?25:40], [-mod_hy, mod_h-(big?50:30)], [mod_hy, mod_h-(big?50:30)]];

// Apple: Aussenhuelle des Rahmens mit gerundeter Oberkante. Wo die Module ansetzen, bleibt die Wand eben.
module frame_shell() {
    ex = r_top + foot + 2;
    if (mod_full) intersection() {
        soft_prism(frame_h, r_top, foot) square([fout_len + 2*ex, fout_wid + 2*skin_a], center=true);
        translate([-fout_len/2, -500, -1]) cube([fout_len, 1000, frame_h + 2]);
    } else difference() {
        soft_prism(frame_h, r_top, foot) rrect(fout_len + 2*skin_a, fout_wid + 2*skin_a, braun ? 6 : outer_r + skin_a);
        for (s=[-1,1]) translate([s*(fout_len/2 + 50), 0, frame_h/2]) cube([100, mod_w + 2*(fit + 0.1), frame_h + 20], center=true);   // Spiel zum Modul
    }
}
module frame_full() {
    difference() {
        union() {
            difference() {
                if (apple) frame_shell(); else rbox(fout_len, fout_wid, frame_h, mod_full ? 0.8 : outer_r);
                translate([0,0,-1]) rbox(fin_len, fin_wid, frame_h+2, in_r);
            }
            if (flutes) frame_skin();
            ledge();
            if (tl) joint_blocks();
            if (tl) for (s=[-1,1]) rotate([0,0,s>0?0:180]) translate([fout_len/2, 0, 0]) rails();
            difference() {
                rbox(fout_len-1, fout_wid-1, 2.4, outer_r);
                translate([0,0,-1]) rbox(fin_len-2*bottom_lip, fin_wid-2*bottom_lip, 5, max(2, in_r-bottom_lip));
            }
            if (split && !tl) seam_flanges();
        }
        if (split && !tl) seam_holes();
        if (!tl) for (s=[-1,1], h=mod_holes) translate([s*fout_len/2, h[0], h[1]]) xcyl(big ? 4.4 : 3.4, 3*wall);
        // Braun GN 1/6: V-Fuge an der Kante zum Modul -> Rahmen und Module lesen sich als drei Bloecke
        if (braun && mod_full) for (s=[-1,1], u=[-1,1]) translate([s*fout_len/2, u*(fout_wid/2 + skin_a), -1]) rotate([0,0,45]) cube([2.2, 2.2, 2*frame_h + 4], center=true);
        for (s=[-1,1]) translate([s*fout_len/2 - wall*1.5, calm ? cable_y0 : cy(s), frame_h-cable_dz]) cube([wall*3, cable_w, cable_dz+1]);
        // Griffmulden an den langen Seiten
        for (s=[-1,1]) translate([0, s*fout_wid/2, frame_h]) scale([1, 0.5, 1]) xcyl(18, big ? 60 : 40);
    }
}
function qs(q) = q==1?[1,1]: q==2?[-1,1]: q==3?[-1,-1]:[1,-1];
module quadrant(q) {
    s = qs(q);
    translate([s[0]<0 ? -500 : 0, s[1]<0 ? -500 : 0, -100]) cube([500, 500, 600]);
}
module frame_quarter(q) {
    if (!tl) intersection() { frame_full(); quadrant(q); }
    else difference() {
        union() {
            intersection() { frame_full(); quadrant(q); }
            for (k=[1:4]) if (dt_owner(k)==q) dt_at(k) translate([0,0,1.5]) linear_extrude(seam_top-1.5) dovetail2d(0);   // eigene Federn
        }
        for (k=[1:4]) if (dt_owner(k)!=q) dt_at(k) translate([0,0,-1]) linear_extrude(seam_top + 2.2) dovetail2d(fit);  // Nuten, unten offen
    }
}
// Reihenfolge q1, q2, q3, q4, jedes Viertel wird von oben aufgeschoben: Nuten (unten offen) gleiten ueber die
// Federn der schon stehenden Viertel. Darum hat q1 beide Federn (Fuge 1 und 4) und q4 beide Nuten.
function dt_owner(k) = k==4 ? 1 : k;
module dt_at(k) seam_at(k) mirror([k==4 ? 1 : 0, 0, 0]) children();

// ---------- werkzeuglose Fugen (GN 1/2) ----------
// Fuge k liegt zwischen Viertel k und dem naechsten gegen den Uhrzeigersinn (Besitzer siehe dt_owner/knob_owner):
// 1: x=0,y>0 -> Viertel 2   2: y=0,x<0 -> 3   3: x=0,y<0 -> 4   4: y=0,x>0 -> 1
// Lokal: +X = Richtung Nachbar, +Y = zur Rahmenmitte, z = hoch. Alles wird senkrecht von oben gesteckt.
jb_t = jb_d + wall;                                   // Dicke Wand + Block
function seam_c(k) = k==1 ? [0,  fin_wid/2+wall-jb_t/2] : k==2 ? [-(fin_len/2+wall-jb_t/2), 0]
                   : k==3 ? [0, -(fin_wid/2+wall-jb_t/2)] : [fin_len/2+wall-jb_t/2, 0];
function seam_r(k) = k==1 ? 180 : k==2 ? -90 : k==3 ? 0 : 90;
module seam_at(k, c=undef) { cc = c==undef ? seam_c(k) : c; translate([cc[0], cc[1], 0]) rotate([0,0,seam_r(k)]) children(); }
module dovetail2d(c) polygon([[-eps, -dt_neck/2-c], [dt_len+c, -dt_head/2-c], [dt_len+c, dt_head/2+c], [-eps, dt_neck/2+c]]);
module joint_blocks() for (k=[1:4]) seam_at(k) translate([-jb_w, -jb_t/2 + 0.5, 0]) cube([2*jb_w, jb_t - 0.5, seam_top]);
// Schiene fuer das Seitenmodul, aussen an der kurzen Rahmenseite (lokal: x = nach aussen)
rail_z0 = 6;
rail_z1 = frame_h - 24;
module rail2d(c=0) polygon([[-1, -rail_neck/2-c], [rail_h+c, -rail_head/2-c], [rail_h+c, rail_head/2+c], [-1, rail_neck/2+c]]);
module rails() for (y=[-mod_hy, mod_hy]) translate([0, y, rail_z0]) linear_extrude(rail_z1 - rail_z0) rail2d(0);


// ---------- Riffel-Aussenhaut ----------
// Rille: lokal u = entlang der Flaeche, v = nach aussen (v=0 alte Aussenflaeche), oben und unten 45-Grad-Auslauf
fl_e = flute_d + 0.6;
module flute2d() polygon([[-flute_b/2, -0.02], [flute_b/2, -0.02], [flute_b/2 + fl_e, fl_e], [-flute_b/2 - fl_e, fl_e]]);
module flute(p, a, z0, z1) translate([p[0], p[1], 0]) rotate([0,0,a-90]) hull() {
    translate([0,0,z0+fl_e]) linear_extrude(z1-z0-2*fl_e) flute2d();
    for (z=[z0, z1-eps]) translate([-flute_b/2 - fl_e, fl_e - eps, z]) cube([flute_b + 2*fl_e, eps, eps]);
}
// n gleiche Teile zwischen a und b; mit/ohne Endpunkte
function steps(a, b, n, ends=true) = ends ? [for (k=[0:n]) a + (b-a)*k/n] : [for (k=[0:n-1]) a + (b-a)*(k+0.5)/n];
function nfl(len) = max(1, round(len/flute_p));
fl_z0 = band_bot; 
// Haut-Ring: Huelle um die 2D-Kontur, nur aussen
module skin_ring(h) linear_extrude(h) difference() { offset(r=flute_d) children(); children(); }

module frame_skin() {
    z1 = frame_h - band_top;
    difference() {
        if (mod_full) {
            // nur die langen Seiten, die kurzen verdecken die Module
            for (s=[-1,1]) translate([-fout_len/2, s>0 ? fout_wid/2 - eps : -fout_wid/2 - flute_d + eps, 0]) cube([fout_len, flute_d, frame_h]);
        } else difference() {
            skin_ring(frame_h) rrect(fout_len, fout_wid, outer_r);
            for (s=[-1,1]) translate([s*(fout_len/2 + flute_d/2 + 0.5), 0, frame_h/2]) cube([flute_d + 1 + 2*eps, mod_w + 2*flute_d, frame_h + 2], center=true);
        }
        for (p=frame_flutes()) flute([p[0], p[1]], p[2], fl_z0, z1);
    }
}
// [x, y, Winkel der Aussennormalen]
function frame_flutes() = mod_full
    ? [for (x=steps(-fout_len/2, fout_len/2, nfl(fout_len)), s=[-1,1]) [x, s*fout_wid/2, s*90]]
    : let(r=outer_r, lx=fout_len/2 - r, ly=fout_wid/2 - r, ys=mod_w/2 + flute_d + 3, na=nfl(r*PI/2))
      concat(
        [for (x=steps(-lx, lx, 2*nfl(lx)), s=[-1,1]) [x, s*fout_wid/2, s*90]],                    // lange Seiten, Rille auf x=0
        [for (sx=[-1,1], sy=[-1,1], t=steps(0, 90, na, false))                                     // Ecken
            let(a0 = sx>0 ? (sy>0 ? 0 : 270) : (sy>0 ? 90 : 180), aa = a0 + t)
            [sx*lx + r*cos(aa), sy*ly + r*sin(aa), aa]],
        [for (y=steps(ys, ly, nfl(ly-ys), false), sx=[-1,1], sy=[-1,1]) [sx*fout_len/2, sy*y, sx>0 ? 0 : 180]]);

// Seitenmodul (lokale Koordinaten): Haut um Modul + Aussendeckel; Fuge Modul/Deckel bei x = mod_d liegt in einer Rille
cov_t = 2.4;
module mod_skin_shape() translate([0, -mod_w/2]) square([mod_d + cov_t, mod_w]);
function mod_flutes() = concat(
    [for (x=steps(0, mod_d, round(mod_d/flute_p)), s=[-1,1]) [x, s*mod_w/2, s*90]],
    [for (y=steps(-mod_w/2, mod_w/2, nfl(mod_w), false)) [mod_d + cov_t, y, 0]]);
module mod_skin(which) {   // which: "box" (x < mod_d) oder "cover" (x >= mod_d)
    difference() {
        intersection() {
            skin_ring(mod_h) mod_skin_shape();
            translate(which=="box" ? [0, -500, -1] : [mod_d, -500, -1]) cube([which=="box" ? mod_d : 50, 1000, mod_h + 2]);
        }
        for (p=mod_flutes()) flute([p[0], p[1]], p[2], fl_z0, mod_h - band_top);
    }
}

// ============================================================ DECKEL
lid_l = fin_len - 1;
lid_w = fin_wid - 1;
rib_h = 12; rib_t = 3; rib_end = 20;
module lid_full() { if (calm) lid_calm(); else lid_classic(); }
module lid_classic() {
    difference() {
        union() {
            rbox(lid_l, lid_w, lid_t, in_r-0.5);
            if (split) {   // Kreuzrippen unter den Fugen, verschraubt
                translate([-rib_t, -(lid_w/2-rib_end), -rib_h]) cube([2*rib_t, lid_w-2*rib_end, rib_h+eps]);
                translate([-(lid_l/2-rib_end), -rib_t, -rib_h]) cube([lid_l-2*rib_end, 2*rib_t, rib_h+eps]);
            }
        }
        for (p=pots) translate([p[0], p[1], -50]) cylinder(d=pot_hole_d, h=100);
        // 45-Grad-Senkung: nimmt die Fase unter dem Korbrand auf, sonst steht der Korb 4,5 mm hoch
        for (p=pots) translate([p[0], p[1], lid_t - 4]) cylinder(d1=pot_hole_d, d2=pot_hole_d + 8 + eps, h=4 + eps);
        for (p=concat([fill_port, float_port], lite ? [] : [temp_port], pump ? [pump_port] : [])) translate([p[0], p[1], -50]) cylinder(d=p[2], h=100);
        // Kabelkerben (beide Enden). Lite: nur rechts (Pumpe bzw. optionaler Schwimmer zum Relaisboard)
        for (s=lite ? [1] : [-1,1]) translate([s*lid_l/2 - 12, cy(s), -rib_h-1]) cube([24, cable_w, lid_t+rib_h+2]);
        if (split && !tl) {
            for (x=[-120,-40,40,120]) translate([x, 0, -rib_h/2]) ycyl(3.3, 20);
            for (y=[-90,-25,25,90])   translate([0, y, -rib_h/2]) xcyl(3.3, 20);
        }
        // Fingerloecher zum Abheben
        for (s=[-1,1]) translate([s*(lid_l/2 - 11), s>0 ? -cable_y0-5 : cable_y0+5, -1]) cylinder(d=12, h=lid_t+2);
    }
}
// ---- calm: Deckel, Blende, Stopfen (GN 1/6) ----
// Vorn = +y (Pflanzen). Der Deckel liegt auf dem Flansch und laesst rundum steel_gap vom Edelstahlrand frei.
// Vier kurze Stege unten zentrieren ihn in der Behaelteroeffnung; sie sitzen in den Seitenmitten, weil die Ecken sehr rund sind.
steel_gap = 4.5;
clid_l = gn_len - 2*steel_gap;  clid_w = gn_wid - 2*steel_gap;  clid_r = apple && !braun ? 16 : 12;
ctr_clr = 2;  ctr_h = 5;  ctr_l = 30;              // Zentrierstege: Luft zur Behaelterwand, Hoehe, Laenge
dk_h = 13;  dk_t = 2;  dk_c = apple && !braun ? 2.5 : 1.2;   // Fase oben
                                                    // Blende: Hoehe ueber dem Deckel, Wandstaerke
dk_y1 = -10.5;                                     // Vorderkante der Blende
dk_x  = fout_len/2 + 1.5;                          // Kabelbruecken reichen ueber den Stahlrand bis auf das Modul
dk_yb = cable_y0 - dk_t - 0.5;                     // Hinterkante der Kabelbruecken
tube_o = fill_port[2] - 0.6;  tube_i = tube_o - 3.4;   // Einfuellrohr der Blende, steckt im Deckelloch
cap_d = tube_i + 6;                                // Stopfenteller oben (Kegel 45 Grad)
dk_peg = [66, -46];                                // Zapfen gegen Verdrehen
module lid_calm() difference() {
    union() {
        rbox(clid_l, clid_w, lid_t, clid_r);
        for (s=[-1,1]) {
            translate([s*(gn_body_len/2 - 1 - ctr_clr) - (s>0 ? 2.4 : 0), -ctr_l/2, -ctr_h]) cube([2.4, ctr_l, ctr_h + eps]);
            translate([-ctr_l/2, s*(gn_body_wid/2 - 1 - ctr_clr) - (s>0 ? 2.4 : 0), -ctr_h]) cube([ctr_l, 2.4, ctr_h + eps]);
        }
    }
    for (p=pots) translate([p[0], p[1], -50]) cylinder(d=pot_hole_d, h=100);
    for (p=pots) translate([p[0], p[1], lid_t - 4]) cylinder(d1=pot_hole_d, d2=pot_hole_d + 8 + eps, h=4 + eps);
    for (p=concat([fill_port, float_port], lite ? [] : [temp_port])) translate([p[0], p[1], -50]) cylinder(d=p[2], h=100);
    translate([dk_peg[0], dk_peg[1], lid_t - 3]) cylinder(d=5.3, h=5);
    // Der HENDI-Rand hat in den Ecken Praegungen: unten 1,2 mm Luft, aussen bleibt ein Steg gegen Licht stehen
    for (sx=[-1,1], sy=[-1,1]) translate([sx*(clid_l/2 - 1.6 - 15), sy*(clid_w/2 - 1.6 - 14), -eps]) rbox(30, 28, 1.2, clid_r - 1.6);
}
module dk_strip(d=0) intersection() {              // Grundriss Blende ohne Bruecken, d = nach innen
    offset(delta=-d) rrect(clid_l, clid_w, clid_r);
    translate([-200, -200]) square([400, 200 + dk_y1 - d]);
}
module dk_solid(d=0) {                             // d = 0: aussen, d = dk_t: Hohlraum
    c = d > 0 ? max(0.8, dk_c - 1.17) : dk_c;
    hull() { linear_extrude(dk_h - d - c) dk_strip(d);  linear_extrude(dk_h - d) dk_strip(d + c); }
    // Kabelbruecken: Rampen mit 45 Grad, damit sie kopfueber ohne Stuetzen drucken
    xe = dk_x - d;  zt = d > 0 ? dk_h - dk_c - 1.41*d : dk_h - c;  ze = max(0.6, zt - (xe - clid_l/2));
    translate([0, dk_y1 - d, 0]) rotate([90,0,0]) linear_extrude(dk_y1 - dk_yb - 2*d)
        polygon([[-xe, 0], [xe, 0], [xe, ze], [clid_l/2, zt], [-clid_l/2, zt], [-xe, ze]]);
}
module lid_cover() difference() {   // Einbaulage: Unterkante z=0 = Deckeloberseite. Druck: Oberseite aufs Bett
    union() {
        difference() { dk_solid(); dk_solid(dk_t); translate([0,0,-1]) linear_extrude(1.1) { dk_strip(dk_t); translate([-dk_x + dk_t, dk_yb + dk_t]) square([2*(dk_x - dk_t), dk_y1 - dk_yb - 2*dk_t]); } }
        translate([fill_port[0], fill_port[1], -lid_t]) cylinder(d=tube_o, h=lid_t + dk_h - 1);
        translate([fill_port[0], fill_port[1], dk_h - 6]) cylinder(d1=tube_o, d2=cap_d + 4, h=5);   // um den Stopfenkegel
        translate([dk_peg[0], dk_peg[1], -2.6]) cylinder(d=5, h=dk_h);
        translate([dk_peg[0], dk_peg[1], 0]) cylinder(d=8, h=dk_h - 1);
    }
    translate([fill_port[0], fill_port[1], -20]) cylinder(d=tube_i, h=60);
    translate([fill_port[0], fill_port[1], dk_h - 3]) cylinder(d1=tube_i, d2=cap_d + 0.02, h=3 + eps);
    if (lite) translate([float_port[0], float_port[1], 0]) cylinder(d=gauge_d + 6, h=50);   // Wasserstandsanzeiger
}
module lid_plug() {    // Stopfen, buendig in der Blende. z=0 = Oberseite Blende. Druck: Boden aufs Bett, ohne Stuetzen
    c = 0.35; dp = 11;
    difference() {
        union() {
            translate([0,0,-dp]) cylinder(d=tube_i - 2*c, h=dp);
            translate([0,0,-3]) cylinder(d1=tube_i - 2*c, d2=cap_d - 2*c, h=3);
        }
        translate([0,0,-dp + 1.6]) cylinder(d=tube_i - 2*c - 3.2, h=dp);
    }
    translate([-1.8, -(tube_i/2 - c - 1), -dp]) cube([3.6, tube_i - 2*c - 2, dp - 0.4]);   // Griffsteg
}
module lid_quarter(q) {
    if (!tl) intersection() { lid_full(); quadrant(q); }
    else difference() {
        union() {
            intersection() { lid_full(); quadrant(q); }
            for (k=[1:4]) if (knob_owner(k)==q) for (c=knob_pos(k)) knob_at(k, c) translate([0,0,knob_z]) linear_extrude(lid_t-knob_z) knob2d(0);
        }
        for (k=[1:4]) if (knob_owner(k)!=q) for (c=knob_pos(k)) knob_at(k, c) translate([0,0,knob_z-fit]) linear_extrude(lid_t) knob2d(fit);
    }
}
// Puzzle-Nasen im Deckel: Nase liegt oben, darunter traegt ein 1,5-mm-Boden des Nachbarn.
// Nasen werden von oben auf den Boden gelegt, darum nicht reihum (das liesse sich nicht schliessen):
// q1 hat nur Boeden, q3 nur Nasen. Reihenfolge beim Einlegen: q1, q2, q4, q3.
function knob_flip(k)  = (k==1 || k==2);                 // Fuge 1 und 2: Nase gehoert dem Nachbarn
function knob_owner(k) = knob_flip(k) ? (k % 4) + 1 : k;
module knob_at(k, c) seam_at(k, c) mirror([knob_flip(k) ? 1 : 0, 0, 0]) children();
knob_z = 1.5 + fit;
function knob_pos(k) = k==1 ? [[0, 30], [0, 100]] : k==2 ? [[-30, 0], [-135, 0]]
                     : k==3 ? [[0, -30], [0, -100]] : [[30, 0], [135, 0]];
module knob2d(c) offset(delta=c) union() {
    translate([-eps, -3]) square([7, 6]);
    translate([7, 0]) circle(d=10);
}

module net_pot() {   // Pflanzkorb, Boden auf dem Bett, Rand oben mit 45-Grad-Fase (stuetzenfrei)
    slots = 8; rim_d = pot_hole_d + 9;
    difference() {
        union() {
            cylinder(d1=basket_od_b, d2=basket_od_t, h=basket_h);
            translate([0,0,basket_h-(rim_d-basket_od_t)/2-2]) cylinder(d1=basket_od_t, d2=rim_d, h=(rim_d-basket_od_t)/2);
            translate([0,0,basket_h-2]) cylinder(d=rim_d, h=2);
        }
        translate([0,0,basket_wall]) cylinder(d1=basket_od_b-2*basket_wall, d2=basket_od_t-2*basket_wall, h=basket_h);
        // Laengsschlitze fuer Wurzeln und Wasser
        for (i=[0:slots-1]) rotate([0,0,i*360/slots])
            translate([0, 0, 6]) rotate([90,0,0]) linear_extrude(30) translate([-2.5, 0]) square([5, basket_h-16]);
        // Bodenloecher
        for (a=[0:60:300]) rotate([0,0,a]) translate([12, 0, -1]) cylinder(d=7, h=basket_wall+2);
        translate([0, 0, -1]) cylinder(d=9, h=basket_wall+2);
        // GN 1/2: Kerbe im Rand, haelt den Tropfschlauch 4/6 mm
        if (pump) translate([basket_od_t/2 - 3, -2.9, basket_h - 5]) cube([20, 5.8, 10]);
    }
}
module plug_pot() {   // Blindstopfen fuer leere Pflanzloecher
    cylinder(d=pot_hole_d+8, h=2);
    difference() { cylinder(d=pot_hole_d-0.6, h=2+lid_t); translate([0,0,2]) cylinder(d=pot_hole_d-4.6, h=lid_t+1); }
}
module plug_fill() {  // Deckel fuer den Nachfuellport
    cylinder(d=fill_port[2]+8, h=2);
    difference() { cylinder(d=fill_port[2]-0.6, h=2+lid_t); translate([0,0,2]) cylinder(d=fill_port[2]-4.6, h=lid_t+1); }
    translate([-8, -2, 2]) cube([16, 4, lid_t+6]);   // Griffsteg
}

// ============================================================ SEITENMODUL
// lokal: x=0 Innenflaeche (am Rahmen), x=mod_d aussen (offen, Deckel)
sock_o_t = prof_t + 0.6 + 2*(big ? 4 : 3);
sock_o_w = prof_w + 0.6 + 2*(big ? 4 : 3);
boss_in  = big ? 8 : 6;
boss_low = mod_wall + board_so + board_h + 6;   // untere Deckelschrauben ueber der Platine (Antennenfreiraum)
boss_pos = [[-(mod_w/2-boss_in), boss_low], [mod_w/2-boss_in, boss_low],
            [-(mod_w/2-boss_in), mod_h-boss_in], [mod_w/2-boss_in, mod_h-boss_in]];
module mod_outline2d() hull() {
    translate([0, -mod_w/2]) square([1, mod_w]);
    r = flutes ? 0.8 : 6;   // mit Riffelhaut eckig, die Haut rundet die Kante
    for (s=[-1,1]) translate([mod_d-r, s*(mod_w/2-r)]) circle(r=r);
}
// Platine -> Modul: x_m = board_x1 - y_b, y_m = board_y0 + x_b (Drehung, keine Spiegelung)
// Apple: Aussendeckel sitzt im Falz der Stirnwand (cov_t tief), dahinter ein Steg -> Platine 3,4 mm weiter innen,
// und 4 mm von der Vorderwand weg, damit sie in die runde Modulecke passt und die DC-Buchse im Deckel liegt.
board_x1 = apple ? mod_d - 2.4 - 1 - dc_over : mod_d - dc_over - 1;   // Unterkante
board_y0 = -mod_w/2 + mod_wall + 2.5 + (apple ? 4 : 0);              // linke Kante (Luft fuer USB-C-Ueberstand)
board_z  = mod_wall + board_so;                 // Platinenunterseite
function bpos(xb, yb) = [board_x1 - yb, board_y0 + xb];
board_holes_m = [for (xb=[board_hole_in, board_l-board_hole_in], yb=[board_hole_in, board_w-board_hole_in]) bpos(xb, yb)];
dc_m  = bpos(dc_pos[0], 0);
usb_m = bpos(0, usb_pos[0]);
module side_module() { if (apple) side_module_apple(); else side_module_classic(); }
module side_module_classic() {
    difference() {
        union() {
            difference() {
                linear_extrude(mod_h) mod_outline2d();
                translate([mod_wall, -mod_w/2+mod_wall, mod_wall]) cube([mod_d, mod_w-2*mod_wall, mod_h-2*mod_wall]);
            }
            translate([mod_d/2, 0, sock_bot]) linear_extrude(mod_h - sock_bot + collar_h) rrect(sock_o_t, sock_o_w, 3);
            if (flutes) mod_skin("box");
            // calm: glatter Rahmen um das USB-Fenster, sonst fransen die Rillen am Ausschnitt aus
            if (flutes && calm && !lite) translate([usb_m[0] - usb_win[0]/2 - 4, -mod_w/2 - flute_d, board_z + 1.6 + usb_pos[1] - usb_win[1]/2 - 4]) cube([usb_win[0] + 8, flute_d + 0.5, usb_win[1] + 8]);
            if (!tl) for (b=boss_pos) hull() {   // Schraubdome, in die Ecke angebunden
                translate([mod_d-12, b[0], b[1]]) rotate([0,90,0]) cylinder(d=big?9:7, h=12);
                translate([mod_d-12, b[0] + (b[0]>0 ? 1 : -1)*boss_in - (b[0]>0 ? 1 : 0), b[1] + (b[1]>mod_h/2 ? 1 : -1)*boss_in - (b[1]>mod_h/2 ? 1 : 0)]) cube([12, 1, 1]);
            }
            // Abstandshalter fuer die Steuerplatine (liegend am Boden)
            for (h=board_holes_m) translate([h[0], h[1], mod_wall-eps]) cylinder(d=6.5, h=board_so+eps);
            if (tl) {
                // Zapfen statt Schrauben: Platine wird aufgelegt, Schwerkraft und Kabel halten sie
                for (h=board_holes_m) translate([h[0], h[1], board_z-eps]) {
                    cylinder(d=3.0, h=1.6+1.5);
                    translate([0,0,1.6+1.5]) cylinder(d1=3.0, d2=2.0, h=0.8);
                }
                // Verstaerkung fuer die Schienennuten an der Innenwand
                for (y=[-mod_hy, mod_hy]) translate([0, y-10, 0]) cube([mod_wall+5, 20, mod_h-mod_wall]);
            }
        }
        translate([mod_d/2, 0, sock_bot+3]) linear_extrude(400) rrect(prof_t+0.6, prof_w+0.6, prof_r);
        translate([mod_d/2, 0, sock_bot-1]) linear_extrude(10) rrect(prof_t-6, prof_w-6, 2);
        translate([mod_d/2, 0, pin_z]) ycyl(pin_d, 200);
        if (!tl) for (b=boss_pos) translate([mod_d-13, b[0], b[1]]) rotate([0,90,0]) cylinder(d=2.6, h=20);
        if (!tl) for (h=mod_holes) translate([0, h[0], h[1]]) xcyl(big ? 4.4 : 3.4, 3*mod_wall);
        if (tl) {
            // Nuten fuer die Rahmenschienen: von oben auf den Rahmen schieben, unten offen
            for (y=[-mod_hy, mod_hy]) translate([0, y, -1]) linear_extrude(rail_z1 + 1.5) rail2d(fit + 0.05);
            // Rastmulden fuer die Zungen des Aussendeckels
            for (t=cover_tabs) cover_tab_notch(t);
        }
        for (y=calm ? [cable_y0, -cable_y0-cable_w] : [cable_y0]) translate([-1, y, mod_h-cable_dz]) cube([mod_wall+2, cable_w, cable_dz-mod_wall+eps]);
        if (!tl) for (h=board_holes_m) translate([h[0], h[1], 1]) cylinder(d=2.6, h=board_so+mod_wall);
        // Fenster fuer DC-Buchse und USB-C an der kurzen Platinenkante
        // Fenster fuer USB-C (XIAO) in der vorderen Modulwand
        if (!lite) translate([usb_m[0] - usb_win[0]/2, -mod_w/2 - flute_d - 1, board_z + 1.6 + usb_pos[1] - usb_win[1]/2]) cube([usb_win[0], mod_wall + flute_d + 2, usb_win[1]]);
    }
}
module board_dummy() {   // grobe Vorschau der Platine im Modul
    color("#1f5f3a") translate([board_x1 - board_w, board_y0, board_z]) cube([board_w, board_l, 1.6]);
    color("#333") translate([dc_m[0] - 14 + dc_over, dc_m[1] - 4.5, board_z + 1.6]) cube([14, 9, 11]);            // DC-Buchse
    color("#5a5a5a") translate([board_x1 - 32.5, board_y0, board_z + 1.6]) cube([17.5, 21, 15]);             // XIAO auf Leisten
    color("silver") translate([usb_m[0] - 4.5, board_y0 - 1.5, board_z + 1.6 + usb_pos[1] - 1.6]) cube([9, 7, 3.2]); // USB-C
    color("#2a6fd0") translate([board_x1 - 8, board_y0 + 16, board_z + 1.6]) cube([8, 42, 10]);              // Klemmen + Qwiic
    color("#2a6fd0") translate([board_x1 - 20, board_y0 + board_l - 8, board_z + 1.6]) cube([12, 8, 10]);   // DS18B20
}
// Rastzungen des Aussendeckels (GN 1/2): [Wand, Mitte entlang der Wand]
// Wand: 0 = oben, 1 = unten, 2 = vorne (-y), 3 = hinten (+y). Unten neben den Platinen-Abstandshaltern.
cover_tabs = [[0, 0], [1, 22], [2, mod_h*0.6], [3, mod_h*0.6]];
tab_d = 10; tab_t = 1.6; tab_w = 14; bump = 0.6;
// lokales Koordinatensystem einer Zunge: u = Breite, v = nach aussen zur Wand, w = in den Deckel hinein (-x)
module tab_frame(t) {
    wall_side = t[0];
    inner = wall_side==0 ? mod_h - mod_wall - fit : wall_side==1 ? mod_wall + fit : mod_w/2 - mod_wall - fit;
    if (wall_side==0)      translate([mod_d, t[1], inner]) children();
    else if (wall_side==1) translate([mod_d, t[1], inner]) mirror([0,0,1]) children();
    else if (wall_side==2) translate([mod_d, -inner, t[1]]) rotate([90,0,0]) children();
    else                   translate([mod_d, inner, t[1]]) rotate([-90,0,0]) children();
}
module cover_tab_notch(t) tab_frame(t) translate([-tab_d + 1, -tab_w/2 - 0.5, -fit - 0.1]) cube([3, tab_w + 1, bump + fit + 0.3]);
module cover_tab(t) tab_frame(t) {
    translate([-tab_d, -tab_w/2, -tab_t]) cube([tab_d + eps, tab_w, tab_t]);
    translate([-tab_d + 2.5, -tab_w/2, 0]) rotate([-90,0,0]) cylinder(r=bump, h=tab_w, $fn=16);  // Rastnase
}
dc_z = board_z + 1.6 + dc_pos[1];
// Lite: DC-Buchse mit Schraubklemme (ca. 35 x 13 x 11 mm, je nach Haendler) steckt in einer Huelse innen am
// Aussendeckel, ueber dem Relaisboard und neben der Pfostenaufnahme. Stecker kommt von aussen durchs Loch.
dcl_in  = [13.8, 11.8];   // Huelse innen (quer, hoch); Schlitz oben laesst sie federn
dcl_len = 14;
dcl_y   = 0;
dcl_z   = board_z + tray_t + tray_rail + relay_max[2] + 3 + dcl_in[1]/2 + 2;
function dcY() = lite ? dcl_y : dc_m[1];
function dcZ() = lite ? dcl_z : dc_z;
module dc_cradle() translate([0, dcl_y, dcl_z]) difference() {   // ab x = 0 nach innen (-x)
    translate([-dcl_len, -dcl_in[0]/2 - 2, -dcl_in[1]/2 - 2]) cube([dcl_len + eps, dcl_in[0] + 4, dcl_in[1] + 4]);
    translate([-dcl_len - 1, -dcl_in[0]/2, -dcl_in[1]/2]) cube([dcl_len + 2, dcl_in[0], dcl_in[1]]);
    translate([-dcl_len - 1, -1.5, 0]) cube([dcl_len - 3 + 1, 3, dcl_in[1]]);   // Federschlitz oben
}
// dc = false: Deckel ohne Buchse (Lite: linkes Modul)
module module_cover(dc=true) { if (apple) module_cover_apple(dc); else module_cover_classic(dc); }
module module_cover_classic(dc=true) {   // Aussendeckel in YZ
    vents = floor((mod_h-50)/10);
    if (tl) translate([-mod_d, 0, 0]) for (t=cover_tabs) cover_tab(t);
    difference() {
        union() {
            translate([0, -mod_w/2 + (flutes ? 0 : 0.5), 0.5]) cube([cov_t, mod_w - (flutes ? 0 : 1), mod_h-1]);
            if (flutes) translate([-mod_d, 0, 0]) mod_skin("cover");
            if (flutes && calm && dc && !lite) intersection() {   // glatter Ring um die DC-Buchse
                translate([cov_t - 0.5, dcY(), dcZ()]) rotate([0,90,0]) cylinder(d=dc_hole + 16, h=flute_d + 0.5);
                translate([0, -mod_w/2, 0.5]) cube([20, mod_w, mod_h]);
            }
        }
        if (!tl) for (b=boss_pos) translate([0, b[0], b[1]]) xcyl(3.3, 20);
        if (!flutes) for (i=[0:vents-1]) translate([-1, -mod_w/2+15, 35+i*10]) cube([5, mod_w-30, 4]);
        // Lueftung: Schlitze im Rillengrund, ausser an Schrauben, Rastzungen und DC-Buchse
        if (flutes) for (p=mod_flutes()) if (p[2]==0 && abs(p[1]) < mod_w/2 - 15 && (!dc || abs(p[1] - dcY()) > 13))
            translate([-1, p[1] - vent_w/2, 30]) cube([cov_t + 2, vent_w, mod_h - band_top - 12 - 30]);
        if (dc) translate([0, dcY(), dcZ()]) xcyl(dc_hole, 20);                   // DC-Buchse
        if (dc && flutes) translate([cov_t, dcY(), dcZ()]) xcyl(dc_hole + 8, 2*flute_d + 1);   // Mulde in der Haut, Stecker sitzt wie ohne Haut
    }
    if (lite && dc) difference() { dc_cradle(); translate([0, dcY(), dcZ()]) xcyl(dc_hole, 20); }
}

// ============================================================ SEITENMODUL (Apple)
// Draufsicht mit runden Aussenecken (mod_R), Oberkante gerundet. Der Aussendeckel sitzt buendig in einem
// Falz der Stirnwand und rastet mit vier Zungen hinter dem Steg ein (werkzeuglos, beide Groessen).
end_t  = 4.8;                                   // Stirnwand: Falz (2,4) + Steg (2,4)
a_ledge = 3.5;                                  // Stegbreite um die Oeffnung
reb_h  = mod_w/2 - mod_R - 2.5;                 // Falz: halbe Breite
reb_z0 = mod_wall + 0.6;
reb_z1 = mod_h - r_top - 3;
win_h  = reb_h - a_ledge;                       // Oeffnung: halbe Breite
win_z0 = reb_z0 + a_ledge;
win_z1 = reb_z1 - a_ledge;
module mod_plan2d(ext=0) hull() {
    translate([-ext, -mod_w/2]) square([1 + ext, mod_w]);
    for (s=[-1,1]) translate([mod_d - mod_R, s*(mod_w/2 - mod_R)]) circle(r=mod_R, $fn=48);
}
module yz_rbox(y0, y1, z0, z1, x0, x1, r=3) hull()
    for (y=[y0 + r, y1 - r], z=[z0 + r, z1 - r]) translate([x0, y, z]) rotate([0,90,0]) cylinder(r=r, h=x1 - x0, $fn=24);
module mod_inner3d() intersection() {   // Innenraum, folgt der Aussenform
    translate([0, 0, mod_wall]) soft_prism(mod_h - 2*mod_wall, r_top - mod_wall, 0) offset(delta=-mod_wall) mod_plan2d(r_top + foot + 2);
    translate([mod_wall, -500, 0]) cube([mod_d - end_t - mod_wall, 1000, mod_h]);
}
module side_module_apple() {
    ex = r_top + foot + 2;
    difference() {
        union() {
            difference() {
                intersection() {
                    soft_prism(mod_h, r_top, foot) mod_plan2d(ex);
                    translate([0, -500, -1]) cube([500, 1000, mod_h + 2]);
                }
                mod_inner3d();
            }
            // Innen hinter dem Steg: 1,5 mm Rastkante, dann 45 Grad schraeg zu den Waenden -> liegend gedruckt
            // gibt es keine freie Decke. Platz fuer Platine und DC-Buchse bleibt frei.
            difference() {
                intersection() {
                    mod_inner3d();
                    translate([mod_d - end_t - 45, -500, 0]) cube([45, 1000, mod_h]);
                }
                hull() {
                    yz_rbox(-win_h - 1.5, win_h + 1.5, win_z0 - 1.5, win_z1 + 1.5, mod_d - end_t - eps, mod_d - end_t + eps, 2);
                    yz_rbox(-win_h - 46.5, win_h + 46.5, win_z0 - 46.5, win_z1 + 46.5, mod_d - end_t - 45 - eps, mod_d - end_t - 45 + eps, 2);
                }
                // Schlitz fuer die Platinenecke (Platine wird durch die Oeffnung gesteckt und nach vorn geschoben)
                translate([board_x1 - board_w - 2, board_y0 - 2, board_z - 1]) cube([board_w + 10, board_l + 4, 1.6 + 2]);
                for (h=board_holes_m) translate([h[0], h[1], board_z]) cylinder(d=8, h=mod_h);   // Schraubendreher von oben
            }
            // Pfostenaufnahme: Block bis zur Innenwand durchgezogen -> druckt liegend ohne Stuetzen
            hull() {
                translate([mod_d/2, 0, sock_bot]) linear_extrude(mod_h - sock_bot - eps) rrect(sock_o_t, sock_o_w, 3);
                translate([mod_wall - eps, -sock_o_w/2, sock_bot]) cube([1, sock_o_w, mod_h - sock_bot - eps]);
            }
            for (h=board_holes_m) translate([h[0], h[1], mod_wall-eps]) cylinder(d=6.5, h=board_so+eps);
            if (tl) {
                for (h=board_holes_m) translate([h[0], h[1], board_z-eps]) {
                    cylinder(d=3.0, h=1.6+1.5);
                    translate([0,0,1.6+1.5]) cylinder(d1=3.0, d2=2.0, h=0.8);
                }
                for (y=[-mod_hy, mod_hy]) translate([0, y-10, 0]) cube([mod_wall+5, 20, mod_h-mod_wall]);
            }
        }
        // Pfostenaufnahme: passt fuer beide Module (links ist das Modul gedreht, vorne/hinten getauscht)
        translate([mod_d/2, 0, sock_bot+3]) linear_extrude(400) offset(delta=0.3) union() { prof_outer2d(false); prof_outer2d(true); }
        translate([mod_d/2, 0, sock_bot-1]) linear_extrude(10) rrect(prof_t-6, prof_w-6, 2);
        if (!tl) for (h=mod_holes) translate([0, h[0], h[1]]) xcyl(big ? 4.4 : 3.4, 3*mod_wall);
        if (tl) for (y=[-mod_hy, mod_hy]) translate([0, y, -1]) linear_extrude(rail_z1 + 1.5) rail2d(fit + 0.05);
        // calm: Kerbe auch gespiegelt, damit sie links wie rechts hinten liegt
        for (y=calm ? [cable_y0, -cable_y0-cable_w] : [cable_y0]) translate([-1, y, mod_h-cable_dz]) cube([mod_wall+2, cable_w, cable_dz-mod_wall+eps]);
        if (!tl) for (h=board_holes_m) translate([h[0], h[1], 1]) cylinder(d=2.6, h=board_so+mod_wall);
        if (!lite) translate([usb_m[0] - usb_win[0]/2, -mod_w/2 - 1, board_z + 1.6 + usb_pos[1] - usb_win[1]/2]) cube([usb_win[0], mod_wall + 2, usb_win[1]]);
        // Falz fuer den Aussendeckel, Oeffnung dahinter, Tasche fuer die DC-Buchse
        yz_rbox(-reb_h, reb_h, reb_z0, reb_z1, mod_d - cov_t, mod_d + 1);
        yz_rbox(-win_h, win_h, win_z0, win_z1, mod_d - end_t - 1, mod_d, 2);
        if (!lite) translate([mod_d - end_t - 1, dc_m[1] - 6, dc_z - 7]) cube([end_t - cov_t + 1 + eps, 12, 14]);
        if (braun && mod_full) for (u=[-1,1]) translate([0, u*mod_w/2, -1]) rotate([0,0,45]) cube([2.2, 2.2, 2*mod_h + 4], center=true);   // V-Fuge zum Rahmen
        // Fingermulde unten am Falz zum Abnehmen des Deckels
        translate([mod_d, -10, reb_z0]) rotate([0,90,0]) cylinder(d=14, h=2*cov_t, center=true);
        // Braun: Lochraster vorne und hinten (Sackloecher, 3 mm tief), oberhalb des USB-Fensters
        if (braun) for (s=[-1,1], i=[0:5], z=[18 : 7 : mod_h - 32])
            let(x = mod_d/2 - 17.5 + i*7, uz = board_z + 1.6 + usb_pos[1])
            if (s > 0 || lite || abs(x - usb_m[0]) > usb_win[0]/2 + 4 || abs(z - uz) > usb_win[1]/2 + 4)
                translate([x, s*(mod_w/2 - 1), z]) ycyl(3.4, 4);
        // Braun: Mulde fuer den orangen Farbpunkt (dot.stl, eingedrueckt), vorne oben
        if (braun) translate([mod_d/2 + 14, -(mod_w/2 + 1), mod_h - 20]) ycyl(dot_d + 0.3, 2*(1.2 + 1));   // nur vorne am rechten Modul sichtbar
    }
}
// Rastzunge: 2D in (w = Tiefe ins Modul ab Aussenflaeche, u = nach aussen zur Oeffnungskante), Breite v
tabA_t = 1.6; tabA_w = 14; tabA_bump = 0.6;
module tabA2d() {
    translate([cov_t - eps, -fit - tabA_t]) square([end_t - cov_t + 3.2, tabA_t]);
    polygon([[end_t + 0.15, -fit], [end_t + 0.15, -fit + tabA_bump], [end_t + 0.15 + 1.6, -fit]]);   // Nase hakt hinter dem Steg
}
module tabA(m) multmatrix(m) linear_extrude(tabA_w, center=true) tabA2d();
function tabA_mats() = let(zm = (win_z0 + win_z1)/2) [
    [[-1,0,0,0], [0,0,1,0], [0,1,0,win_z1], [0,0,0,1]],      // oben
    [[-1,0,0,0], [0,0,1,25], [0,-1,0,win_z0], [0,0,0,1]],    // unten, seitlich neben der Platine
    [[-1,0,0,0], [0,-1,0,-win_h], [0,0,1,zm], [0,0,0,1]],    // vorne
    [[-1,0,0,0], [0,1,0,win_h], [0,0,1,zm], [0,0,0,1]]];     // hinten
module module_cover_apple(dc=true) {   // lokal: x = 0 Aussenflaeche (= mod_d), Deckel liegt bei x = -cov_t..0
    difference() {
        yz_rbox(-reb_h + fit, reb_h - fit, reb_z0 + fit, reb_z1 - fit, -cov_t, 0, 3 - fit);
        if (dc) translate([0, dcY(), dcZ()]) xcyl(dc_hole, 20);                       // DC-Buchse
        // Lueftung: feines Lochraster oben (Sensor sitzt im linken Modul dahinter)
        if (!braun) for (i=[-4:4], j=[0:3]) translate([0, i*6, reb_z1 - 16 - j*6]) xcyl(3, 20);
        // Braun: Lochraster ueber die ganze Flaeche (Lautsprecher-Optik), frei um DC-Buchse und Fingermulde
        if (braun) for (i=[-4:4], j=[0:5]) let(y = i*7, z = reb_z1 - 12 - j*7)
            if (!(lite && dc) || abs(y - dcY()) > dcl_in[0]/2 + 4 || abs(z - dcZ()) > dcl_in[1]/2 + 4)
                translate([0, y, z]) xcyl(3.4, 20);
    }
    if (lite && dc) difference() { translate([-cov_t, 0, 0]) dc_cradle(); translate([0, dcY(), dcZ()]) xcyl(dc_hole, 20); }
    for (m=tabA_mats()) tabA(m);
}

// ============================================================ LAMPENBOGEN
module post(len=post_len, pin=true) {   // stehend, Fuss bei z=0
    difference() {
        prof_extrude(len, ends=(pin && !apple) ? [1] : [0, 1]);
        if (pin && !apple) for (h=pin_holes) translate([0,0,h]) ycyl(pin_d, 60);
        // Apple/Braun: Rastloch an beiden Enden -> Pfosten passt auf beiden Seiten (links = umgedreht)
        for (z=(pin && !apple) ? [len-10] : [10, len-10]) translate([0,0,z]) snap_hole();
    }
}
// Distanzring (Apple): unter den Pfosten in die Aufnahme legen, je Ring eine Stufe hoeher
dot_d = 6;   // Braun: oranger Farbpunkt, separat in Orange drucken und eindruecken
module dot() cylinder(d=dot_d, h=1.2, $fn=48);
module post_spacer() linear_extrude(spacer_h) profile2d(key=false);
module bend() {   // lokal in XY, Hoehe z = prof_w
    difference() {
        union() {
            // Apple: Rundung zeigt nach +z (= vorne im Einbau, oben beim Druck)
            rotate_extrude(angle=90, $fn=apple ? 120 : 48) translate([bend_R, 0]) profile2d(apple);
            translate([bend_R, 0, 0]) rotate([90,0,0]) prof_extrude(bend_stub, apple, [1]);
            translate([0, bend_R, 0]) rotate([0,-90,0]) rotate([0,0,90]) prof_extrude(bend_stub, false, [1]);
        }
        if (apple) {   // Rastloecher nur hinten (-z)
            translate([bend_R, -bend_stub+10, -prof_w/2 - 1]) cylinder(d=3.3, h=prof_w/2 + 1);
            translate([-bend_stub+10, bend_R, -prof_w/2 - 1]) cylinder(d=3.3, h=prof_w/2 + 1);
        } else {
            translate([bend_R, -bend_stub+10, 0]) cylinder(d=3.3, h=60, center=true);
            translate([-bend_stub+10, bend_R, 0]) cylinder(d=3.3, h=60, center=true);
        }
        // Kabelloch LED, wenn der Quertraeger kuerzer als die LED-Leiste ist (GN 1/6)
        lx = led_cable_x - (post_x - bend_R);
        if (led_cable_x > bar_half) {
            if (lx < 0) translate([lx, bend_R - prof_t/2 - 1, 0]) rotate([-90,0,0]) cylinder(d=8, h=prof_t/2);
            else translate([lx, sqrt(pow(bend_R - prof_t/2, 2) - lx*lx) - 10, 0]) rotate([-90,0,0]) cylinder(d=8, h=14);
        }
    }
}
// GN 1/6: Schrauben bei +-40 im freien Hohlraum des Quertraegers (bei +-60 sitzt der Steckverbinder),
// Senkkopf, damit das Alu-Profil flach anliegt. GN 1/2: Klammern bei +-60.
led_hole_x = tl ? led_len/2 - 15 : (apple ? 30 : 40);
led_cable_x = led_len/2 + 6;   // Kabelloch LED; bei GN 1/6 liegt es schon in der Bogenecke
module bar_full() {   // Quertraeger, Mittellinie z=0, x = -bar_half..bar_half
    difference() {
        translate([bar_half, 0, 0]) rotate([0,-90,0]) prof_extrude(2*bar_half);   // 2D -x (Rippe) nach unten
        for (x=concat([-bar_half+10, bar_half-10], bar_split ? [-10, 10] : [])) translate([x,0,0]) snap_hole();
        translate([led_cable_x, 0, -prof_t]) cylinder(d=8, h=prof_t);             // Kabel LED
        if (!tl) for (x=[-led_hole_x, led_hole_x]) translate([x, 0, -prof_t]) cylinder(d=2.6, h=prof_t);
    }
}
module bar_part(side) intersection() {   // side: 0=ganz, 1=rechts, -1=links
    bar_full();
    if (side != 0) translate([side>0 ? 0 : -500, -250, -250]) cube(500);
}
module plug() { if (apple) plug_apple(); else plug_classic(); }
// Apple/Braun: Querschnitt = Kanal des Profils mit Nut fuer die Rippe (nur eine Lage moeglich).
// Halt: Grundspiel 0,3 mm, dazu Quetschrippen an den Seiten (gleichen Druckmassschwankungen aus) und je Seite
// eine keilfoermige Rastnase auf einer federnden Zunge hinten: flache Auflaufschraege, steile Haltekante.
plug_clr_a = 0.3;
plug_mark  = 0;      // Passtest: Anzahl Kennkerben
crush_p    = 0.55;   // Ueberstand Quetschrippe -> ca. 0,25 mm Uebermass
nose_h     = 1.2;    // Ueberstand Rastnase
// Kabelloch der LED unten in der Bogenecke liegt bei manchen Varianten (GN 1/6 Braun, Riffel) ueber dem Steckverbinder:
// dann bekommt der Steckverbinder an der Stelle ein Loch in der Unterseite (Rippenseite), an beiden Haelften.
cab_d = led_cable_x - bar_half;                     // Abstand Kabelloch zur Fuge Quertraeger/Ecke
cab_in_plug = led_cable_x > bar_half && cab_d < plug_len/2 + 4;
module plug_cable_cut() if (cab_in_plug) for (s=[-1,1]) translate([0, 0, plug_len/2 + s*cab_d]) rotate([0,-90,0]) cylinder(d=9, h=prof_t);
module plug_ch2d(d) difference() { offset(delta=-d) prof_inner2d(); offset(delta=d) key2d(); }
module plug_apple() {
    yb = prof_w/2 - prof_wall - plug_clr_a;          // Rueckflaeche des Steckers
    xs = prof_t/2 - prof_wall - plug_clr_a;          // Seitenflaechen
    difference() {
        union() {
            linear_extrude(plug_len) plug_ch2d(plug_clr_a);
            // Keilnase je Haelfte; d = Abstand zur Fuge: Haltekante bei 9, Spitze 9..10, Schraege bis 13
            for (s=[-1,1]) translate([0, 0, plug_len/2]) mirror([0, 0, s<0 ? 1 : 0])
                translate([-1, 0, 0]) rotate([90,0,90]) linear_extrude(2)
                    polygon([[yb - 0.5, 13], [yb, 13], [yb + nose_h, 10], [yb + nose_h, 9], [yb, 8.6], [yb - 0.5, 8.6]]);
            // Quetschrippen: +x zwei, -x eine (hinter der Nut), Enden angeschraegt
            for (r=[[1, key_y], [1, yb - 2.5], [-1, yb - 2.5]]) translate([r[0]*xs, r[1], 0]) {
                translate([0, 0, 1.5]) cylinder(r=crush_p, h=plug_len - 3, $fn=16);
                cylinder(r1=0.05, r2=crush_p, h=1.5, $fn=16);
                translate([0, 0, plug_len - 1.5]) cylinder(r1=crush_p, r2=0.05, h=1.5, $fn=16);
            }
        }
        translate([0,0,-1]) linear_extrude(plug_len+2) plug_ch2d(plug_clr_a + 1.6);
        plug_cable_cut();
        // Kennkerben fuer den Passtest (plug_mark Kerben an der Seitenwand oben, beide Enden)
        for (i=[0:1:plug_mark-1], z=[-1, plug_len - 2]) translate([xs - 0.8, -prof_w/2 + prof_t/2 - 1 + i*2.2, z]) cube([2, 1.2, 3]);
        // Zunge: zwei Schlitze je Nase, offen zur Stirnseite, enden 1 mm vor der Fuge
        for (s=[-1,1], x=[-2.6, 1.8]) translate([x, yb - 3, s<0 ? -1 : plug_len/2 + 1]) cube([0.8, 5, plug_len/2]);
    }
}
module plug_classic() {   // Steckverbinder, hohl fuer Kabel
    ot = prof_t - 2*prof_wall - 2*plug_clr;
    ow = prof_w - 2*prof_wall - 2*plug_clr;
    difference() {
        union() {
            linear_extrude(plug_len) difference() { offset(r=0.8) square([ot-1.6, ow-1.6], center=true); offset(delta=plug_clr) key2d(); }
            // GN 1/2: Rastnasen auf federnden Zungen, rasten in die 3,3-mm-Loecher der Profile
            if (tl) for (z=plug_hz, sy=[-1,1]) translate([0, sy*(ow/2 - 0.6), z]) sphere(d=3.0, $fn=24);
        }
        translate([0,0,-1]) linear_extrude(plug_len+2) difference() { square([ot-3.2, ow-3.2], center=true); offset(delta=plug_clr + 1.6) key2d(); }
        if (!tl) for (z=plug_hz) translate([0,0,z]) ycyl(2.6, 60);
        plug_cable_cut();
        // Kennkerben fuer den Passtest (wie bei plug_apple)
        for (i=[0:1:plug_mark-1], z=[-1, plug_len - 2]) translate([ot/2 - 0.8, -ow/2 + 1 + i*2.2, z]) cube([2, 1.2, 3]);
        // Zwei Schlitze je Nase, offen zur Stirnseite -> die Wand dazwischen federt nach innen
        if (tl) for (z=plug_hz, sy=[-1,1], x=[-4.4, 3.6])
            translate([x, sy*ow/2 - 2.5, z < plug_len/2 ? -1 : z - 4]) cube([0.8, 5, 15]);
    }
}
// Steckstift fuer die Hoehenraste (ersetzt die M4-Schraube): liegend drucken, flache Seite aufs Bett
lp_len = sock_o_w + 3;
module lock_pin() {   // in Druckorientierung: liegt entlang x, abgeflacht, Kopf bei x=0..3
    d = pin_d - 0.4; h = d - 1;
    difference() {
        intersection() {
            translate([0, 0, h/2]) rotate([0,90,0]) union() {
                cylinder(d=14, h=3);
                cylinder(d=d, h=3 + lp_len);
                translate([0,0,3 + sock_o_w + 0.6]) cylinder(d1=d+1.0, d2=d-0.6, h=2.4);   // Rastwulst hinter der Huelse
            }
            translate([-1, -20, 0]) cube([lp_len + 10, 40, h]);
        }
        translate([3 + sock_o_w - 8, -0.75, -1]) cube([20, 1.5, h + 2]);   // Schlitz: Ende federt zusammen
    }
}

// LED-Traeger: Rinne(n) fuer Alu-Profil 17 x 8. GN 1/6: unter den Quertraeger geschraubt.
// GN 1/2: zwei Rinnen, mit zwei Klammern (led_clip) ohne Werkzeug am Quertraeger befestigt.
lc_len = led_len + 26;
rw     = led_prof_w + 2*2;
lc_w   = (max(led_rows) - min(led_rows)) + rw;
clip_w = 8; clip_t = 2;
clip_y0 = prof_w/2 + fit;                         // Innenseite der Klammerbeine
module led_carrier() { if (calm) led_hood(); else led_carrier_classic(); }
// calm: geschlossene Haube, genau so breit wie der Bogen. Das Alu-Profil sitzt hood_lip tief versenkt -> blendet weniger.
hood_lip = 2;
module led_hood() {
    hh = 3 + led_prof_h + hood_lip;  e = 1;  hr = braun ? 0.2 : apple ? 6 : 2;
    difference() {
        translate([0, 0, -hh]) hull() {            // unten rundum Fase, bei Apple runde Ecken
            translate([0, 0, e]) linear_extrude(hh - e) rrect(lc_len, prof_w, hr);
            linear_extrude(hh) rrect(lc_len - 2*e, prof_w - 2*e, max(0.1, hr - e));
        }
        translate([-led_len/2 - 0.5, -led_prof_w/2, -hh - 1]) cube([led_len + 1, led_prof_w, hh - 3 + 1]);   // Profil
        translate([-lc_len/2 + 2.4, -5, -hh + 2]) cube([lc_len - 4.8, 10, hh - 3 - 2]);                      // Kabelkammern an den Enden, unten zu
        for (x=[-led_hole_x, led_hole_x]) translate([x, 0, -20]) { cylinder(d=3.3, h=40); translate([0,0,20 - 3 - eps]) cylinder(d1=6.6, d2=3.3, h=1.65); }
        translate([led_cable_x, 0, -5]) cylinder(d=8, h=10);
        // Enden folgen der Innenkante der Bogenecken (Haube ist bei Apple und Riffel laenger als der gerade Quertraeger)
        for (sx=[-1,1]) mirror([sx<0?1:0,0,0]) difference() {
            translate([post_x - bend_R, -50, -40]) cube([60, 100, 50]);
            translate([post_x - bend_R, 0, prof_t/2 - bend_R]) ycyl(2*(bend_R - prof_t/2) - 0.6, 120);
        }
    }
    // Rastnasen halten das Profil auf Hoehe
    for (s=[-1,1], x=[-led_len/3, led_len/3]) translate([x, s*led_prof_w/2, -3 - led_prof_h - 0.1]) rotate([45,0,0]) cube([12, 0.9, 0.9], center=true);
}
module led_carrier_classic() {   // Oberseite (am Traeger) bei z=0, Rinne nach unten
    difference() {
        union() {
            translate([-lc_len/2, -lc_w/2, -3]) cube([lc_len, lc_w, 3]);
            for (r=led_rows) translate([0, r, 0]) {
                for (s=[-1,1]) translate([-led_len/2-1, s*(led_prof_w/2+1)-1, -3-led_prof_h]) cube([led_len+2, 2, led_prof_h+eps]);
                // Rastnasen
                for (s=[-1,1], x=[-led_len/3, led_len/3]) translate([x-5, s*(led_prof_w/2-0.4)-0.6, -3-led_prof_h]) cube([10, 1.2, 1.2]);
                translate([-led_len/2-3, -rw/2, -3-led_prof_h]) cube([2.5, rw, led_prof_h+0.5]);  // Anschlag
            }
        }
        if (!tl) for (x=[-led_hole_x, led_hole_x]) translate([x, 0, -10]) {
            cylinder(d=3.3, h=20);
            translate([0, 0, 10 - 3 - eps]) cylinder(d1=6.6, d2=3.3, h=1.65);   // Senkung fuer M3-Senkkopf
        }
        if (tl)  for (x=[-led_hole_x, led_hole_x], s=[-1,1])   // Schlitze fuer die Klammerbeine
            translate([x - clip_w/2 - 0.3, s>0 ? clip_y0 - 0.2 : -clip_y0 - clip_t - 0.4, -10]) cube([clip_w + 0.6, clip_t + 0.6, 20]);
        translate([led_cable_x, 0, -10]) cylinder(d=8, h=20);   // Kabel (GN 1/2: beide Kabel unter dem Traeger zur Mitte)
        // Enden frei von der Innenkante der Bogenecken (GN 1/6: Traeger ist laenger als der Quertraeger)
        for (sx=[-1,1]) mirror([sx<0?1:0,0,0]) difference() {
            translate([post_x - bend_R, -50, -40]) cube([60, 100, 50]);
            translate([post_x - bend_R, 0, prof_t/2 - bend_R]) ycyl(2*(bend_R - prof_t/2) - 0.6, 120);
        }
    }
}
// Klammer: von oben ueber Quertraeger und Traegerplatte druecken, Haken rasten unter der Platte ein.
// 2D-Profil in der Ebene quer zum Traeger (y, z); z = 0 an der Traeger-Unterseite. Flach drucken.
module led_clip2d() {
    top = prof_t + fit;                          // Oberkante Traeger
    yo  = clip_y0 + clip_t;
    difference() {
        union() {
            translate([-yo, top]) square([2*yo, clip_t]);
            for (s=[-1,1]) translate([s>0 ? clip_y0 : -yo, -3 - fit - 2.5]) square([clip_t, top + clip_t + 3 + fit + 2.5]);
            for (s=[-1,1]) polygon([[s*clip_y0, -3 - fit], [s*(clip_y0 - 1.4), -3 - fit], [s*clip_y0, -3 - fit - 2.5]]);   // Haken mit Schraege
        }
    }
}
module led_clip() linear_extrude(clip_w) led_clip2d();

// ============================================================ PUMPE (GN 1/2)
// Verteiler: sitzt im Pumpenport des Deckels. Unten steckt der Pumpenschlauch (8/12 mm) im Zapfen,
// oben 8 Schlaeuche 4/6 mm, je einer zu jedem Pflanzkorb. Mit dem Zapfen nach unten drucken, ohne Stuetzen.
hub_h = 24; hub_d = 44; hub_r_out = 14; hub_outlets = 8;
module pump_hub() {
    sp = pump_port[2] - 0.6;
    difference() {
        union() {
            translate([0,0,-lid_t-2]) cylinder(d=sp, h=lid_t+2+eps);               // Zapfen durch den Deckel
            cylinder(d1=sp+4, d2=hub_d, h=(hub_d-sp-4)/2);                          // 45-Grad-Schraege, stuetzenfrei
            translate([0,0,(hub_d-sp-4)/2]) cylinder(d=hub_d, h=hub_h-(hub_d-sp-4)/2);
        }
        translate([0,0,-lid_t-3]) cylinder(d=11.8, h=lid_t+3+2);                    // Schlauch 12 mm aussen, stramm
        translate([0,0,2]) cylinder(d1=20, d2=34, h=7);                             // Kammer
        translate([0,0,9]) cylinder(d1=34, d2=10, h=12);
        for (i=[0:hub_outlets-1]) rotate([0,0,i*360/hub_outlets + 360/hub_outlets/2]) translate([hub_r_out, 0, 0]) {
            translate([0,0,hub_h-8]) cylinder(d=5.8, h=9);                           // Schlauch 6 mm aussen, stramm
            translate([0,0,10]) cylinder(d=2.5, h=hub_h);                            // Duese in die Kammer
        }
    }
}
// Schwimmerhalter: haelt den Schwimmerschalter tief im Behaelter, damit "Wasser leer" erst bei ca. 2-3 cm
// Restwasser kommt (GN 1/2: Pumpe laeuft nie trocken; GN 1/6: Kratky-Luftspalt loest keinen Alarm aus). Mutter des Schwimmers liegt unten im Sechskant.
fs_od = float_port[2] - 0.8;
fs_z_end = floor_gap + 1 + 52 + 6;                 // Unterkante Halter ueber Tischplatte
fs_len = frame_h - fs_z_end;
module float_stalk() {   // stehend, Kragen unten (= oben am Deckel)
    difference() {
        union() {
            cylinder(d=fs_od + 10, h=2);
            cylinder(d=fs_od, h=fs_len);
        }
        translate([0,0,-1]) cylinder(d=12, h=fs_len - 10);                            // Kabel
        translate([0,0,fs_len - 8]) cylinder(d=17.3 / cos(30) + 0.6, h=9, $fn=6);     // M10-Mutter (SW 17)
        translate([0,0,fs_len - 12]) cylinder(d=10.5, h=6);
    }
}

// ============================================================ LITE
// Lite-Variante: fertiges ESP32-Relaisboard (2 Relais) statt Steuerplatine, Wasserstand mechanisch.
// relay_tray: liegt wie die Steuerplatine auf den vier Abstandshaltern (Lochbild 59 x 33 mm). Das Relaisboard
// liegt auf zwei Leisten 5 mm hoeher und wird mit zwei Kabelbindern festgezurrt. Es darf bis zu
// 45 x 90 x 24 mm gross sein und 8 mm hinter der USB-Ecke beginnen; das ist in allen Modulen aller Stile frei
// (OpenSCAD-Schnittprobe in Einbaulage). Masse des Boards selbst nicht gemessen.
// tray_t, tray_rail, relay_max, relay_dy: oben bei den Lite-Parametern
module relay_tray() {     // in Platinenkoordinaten, flach gedruckt
    difference() {
        union() {
            cube([board_l, board_w, tray_t]);
            for (yb=[7, board_w - 10]) translate([relay_dy, yb, 0]) cube([board_l - relay_dy, 3, tray_t + tray_rail]);
        }
        for (xb=[board_hole_in, board_l-board_hole_in], yb=[board_hole_in, board_w-board_hole_in])
            translate([xb, yb, -1]) cylinder(d=3.4, h=tray_t + 2);
        // Kabelbinder (bis 5 mm breit) quer ueber das Board
        for (xb=[24, 54], yb=[3, board_w - 5]) translate([xb - 1.5, yb - 1, -1]) cube([3, 5, tray_t + 2]);
    }
}
function board_mat() = [[0,-1,0,board_x1], [1,0,0,board_y0], [0,0,1,board_z], [0,0,0,1]];   // Platinen- -> Modulkoordinaten
module relay_box() translate([relay_dy, 0, tray_t + tray_rail]) cube(relay_max);   // groesstes Board
module relay_dummy() {   // Vorschau: Traeger + groesstes erlaubtes Board in Einbaulage
    multmatrix(board_mat()) {
        color("#888") relay_tray();
        color("#1f5f9a", 0.8) relay_box();
    }
}
// gauge_ring: haelt einen Hydrokultur-Wasserstandsanzeiger (z. B. Leni Groesse 12 cm, EAN 4004256260115)
// im 25-mm-Loch des Deckels, in dem sonst der Schwimmerhalter steckt. Rohrdurchmesser laut Haendler ca. 18 mm,
// nicht gemessen: gauge_d anpassen, Ring klemmt mit 0,3 mm Spiel.
gauge_d = 18;
module gauge_ring() difference() {
    union() {
        cylinder(d=float_port[2] + 10, h=2);
        cylinder(d=float_port[2] - 0.6, h=8);
    }
    translate([0, 0, -1]) cylinder(d=gauge_d + 0.3, h=20);
    translate([-0.75, -50, 2.01]) cube([1.5, 100, 10]);   // Schlitz: Ring federt beim Einstecken
}

// ============================================================ BAUGRUPPE
// Vorschlagsfarben (nur Vorschau): Terrakotta-Koerper, cremefarbener Deckel und Bogen
c_body = braun ? "#dcdad5" : apple ? "#f3f2ef" : "#c97b5a"; c_lid = braun ? "#353535" : apple ? "#e7e5e0" : "#efe9dd"; c_arch = braun ? "#353535" : apple ? "#c4c8cd" : "#efe9dd";
module gn_dummy() color("silver", 0.6) translate([0,0,ledge_z]) {
    difference() {
        rbox(gn_len, gn_wid, gn_flange_h, gn_r+8);
        translate([0,0,-1]) rbox(gn_body_len-2, gn_body_wid-2, gn_flange_h+2, gn_r);
    }
    difference() {
        hull() { translate([0,0,-(gn_depth-gn_flange_h)]) rbox(gn_bot_len, gn_bot_wid, eps, gn_r); rbox(gn_body_len, gn_body_wid, eps, gn_r); }
        hull() { translate([0,0,-(gn_depth-gn_flange_h)+1]) rbox(gn_bot_len-2, gn_bot_wid-2, eps, gn_r); translate([0,0,eps]) rbox(gn_body_len-2, gn_body_wid-2, eps, gn_r); }
    }
}
module plant_leaf(a, tilt, len, c) color(c) rotate([0,0,a]) rotate([tilt,0,0]) translate([0,0,len/2]) scale([0.42,0.12,1]) sphere(d=len, $fn=20);
module plants() for (i=[0:len(pots)-1]) let(p=pots[i], h=(i%2) ? 0.85 : 1) translate([p[0], p[1], frame_h]) {
    color("dimgray") translate([0,0,-55]) cylinder(d1=40, d2=50, h=57);
    color("#3d5a2a") cylinder(d=4, h=40*h);
    for (k=[0:15]) translate([0,0,8*h + k*3.4*h]) plant_leaf(k*137.5 + i*20, 62 - k*3, 46 - k*1.6, k%2 ? "#5f8f3e" : "#4f7f34");
}
module sensors() {
    if (!lite) {
        color(c_lid) translate([float_port[0], float_port[1], frame_h + 2]) mirror([0,0,1]) float_stalk();
        color("lightgray") translate([float_port[0], float_port[1], fs_z_end - 52]) cylinder(d=20, h=52);
    } else {
        color(c_lid) translate([float_port[0], float_port[1], frame_h + 2]) mirror([0,0,1]) gauge_ring();
        color("#e8742a") translate([float_port[0], float_port[1], floor_gap + 2]) cylinder(d=gauge_d, h=frame_h + 30 - floor_gap);   // Anzeiger
    }
    if (pump) {
        color("#333") translate([-23, -17, floor_gap + 2]) cube([46, 34, 32]);                  // Pumpe am Boden
        color("#cfe8ff", 0.7) translate([0, 0, floor_gap + 30]) cylinder(d=12, h=frame_h - floor_gap - 30);   // Schlauch
        color(c_lid) translate([0, 0, frame_h]) pump_hub();
        for (p=pots) color("#cfe8ff", 0.8) hull() {                                              // Tropfschlaeuche
            translate([hub_r_out * p[0]/norm(p), hub_r_out * p[1]/norm(p), frame_h + hub_h]) sphere(d=6);
            translate([p[0]*0.8, p[1]*0.8, frame_h + 6]) sphere(d=6);
        }
    }
    if (!lite) color("black") translate([temp_port[0], temp_port[1], frame_h-70]) cylinder(d=6, h=80);
}
module arch_side(s) mirror([s<0?1:0, 0, 0]) {
    color(c_arch) translate([post_x, 0, post_bot]) render() post();
    color(c_arch) translate([post_x-bend_R, 0, post_top+bend_stub]) rotate([90,0,0]) render() bend();
}
module assembly() rotate([0,0,calm ? 180 : 0]) {
    color(c_body) render() frame_full();
    gn_dummy();
    color(c_lid) translate([0,0,frame_h-lid_t]) render() lid_full();
    for (s=[-1,1]) rotate([0,0,s>0?0:180]) translate([mod_x0,0,0]) {
        color(c_body) render() side_module();
        if (braun) color("#e8742a") translate([mod_d/2 + 14, -(mod_w/2 - 1.2), mod_h - 20]) rotate([90, 0, 0]) dot();
        color(c_body) translate([mod_d, 0, 0]) render() module_cover(!lite || s>0);
        if (s>0 && !lite) board_dummy();
        if (s>0 && lite) relay_dummy();
    }
    rotate([0,0,calm ? 180 : 0]) {   // calm: vorn ist +y, Rueckseite des Bogens zeigt nach -y
        arch_side(1); arch_side(-1);
        color(c_arch) translate([0,0,bar_z]) render() bar_full();
    }
    if (calm) translate([0,0,frame_h]) color(c_lid) {
        render() lid_cover();
        translate([fill_port[0], fill_port[1], dk_h]) lid_plug();
    }
    color("#ffd54a") translate([0,0,bar_z-prof_t/2]) led_carrier();
    for (r=led_rows) color("#bbbbbb") translate([-led_len/2, r-8.5, bar_z-prof_t/2-3-led_prof_h]) cube([led_len, 17, led_prof_h]);
    if (tl) for (x=[-led_hole_x, led_hole_x]) color(c_arch) translate([x + clip_w/2, 0, bar_z-prof_t/2]) rotate([90,0,-90]) led_clip();
    plants();
    sensors();
}

// ============================================================ TEILE (in Druckorientierung)
if      (part=="assembly")     assembly();
else if (part=="frame")        frame_full();
else if (part=="frame_q1")     frame_quarter(1);
else if (part=="frame_q2")     frame_quarter(2);
else if (part=="frame_q3")     frame_quarter(3);
else if (part=="frame_q4")     frame_quarter(4);
else if (part=="lid")          rotate([180,0,0]) lid_full();
else if (part=="lid_q1")       rotate([180,0,0]) lid_quarter(1);
else if (part=="lid_q2")       rotate([180,0,0]) lid_quarter(2);
else if (part=="lid_q3")       rotate([180,0,0]) lid_quarter(3);
else if (part=="lid_q4")       rotate([180,0,0]) lid_quarter(4);
else if (part=="plug_pot")     plug_pot();
else if (part=="net_pot")      net_pot();
else if (part=="plug_fill")    { if (calm) translate([0,0,11]) lid_plug(); else plug_fill(); }
else if (part=="lid_cover" && calm)    rotate([180,0,0]) lid_cover();
else if (part=="side_module")  rotate([0,-90,0]) side_module();
else if (part=="module_cover") { if (apple || tl || !flutes || lite) rotate([0,90,0]) module_cover(); else rotate([0,-90,0]) module_cover(); }  // Apple: Sichtseite aufs Bett; Lite: Huelse nach oben
else if (part=="module_cover_blind") { if (apple || tl || !flutes || lite) rotate([0,90,0]) module_cover(false); else rotate([0,-90,0]) module_cover(false); }
else if (part=="post")         rotate([apple ? -90 : 90,0,0]) rotate([0,90,0]) post();   // Apple: Rundung oben
else if (part=="dot")          dot();
else if (part=="post_spacer")  post_spacer();
else if (part=="post_ext")     rotate([apple ? -90 : 90,0,0]) rotate([0,90,0]) post(ext_len, pin=false);
else if (part=="bend")         bend();
else if (part=="bar")          rotate([apple ? -90 : 90,0,0]) bar_part(0);
else if (part=="bar_r")        rotate([apple ? -90 : 90,0,0]) bar_part(1);
else if (part=="bar_l")        rotate([apple ? -90 : 90,0,0]) bar_part(-1);
else if (part=="plug")         plug();
// Passtest: zwei 25-mm-Profilstuecke mit Rippe, Rastloechern und Rillen, liegend wie der Pfosten.
// Mit den Huelsen plug_spiel_02/03/04 testen (Export: -D plug_clr_a=0.X -D plug_clr=0.X -D plug_mark=X, X = 2/3/4).
else if (part=="fit_test")     for (i=[0,1]) translate([0, i*(prof_w + 6), 0]) rotate([apple ? -90 : 90,0,0]) rotate([0,90,0]) post(25, pin=false);
else if (part=="led_carrier")  rotate([calm && apple && !braun ? 0 : 180,0,0]) led_carrier();   // Apple GN 1/6: Oberseite folgt dem Bogen -> Oeffnung nach unten drucken
else if (part=="lock_pin")     lock_pin();
else if (part=="led_clip")     led_clip();
else if (part=="pump_hub")     translate([0,0,lid_t+2]) pump_hub();
else if (part=="float_stalk")  float_stalk();
else if (part=="relay_tray")   relay_tray();
else if (part=="gauge_ring")   gauge_ring();
else if (part=="module_preview") { color("#e8e4d8") side_module(); if (lite) { relay_dummy(); translate([mod_d, 0, 0]) module_cover(); } else board_dummy(); }
