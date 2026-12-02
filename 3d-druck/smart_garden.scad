// ============================================================================
//  Open Source Smart Garden - 3D-Druck-Teile
//  Gehaeuse (Rahmen) um einen Edelstahl-GN-Behaelter, Pflanzdeckel,
//  zwei Seitenmodule (Technik) und Lampenbogen.
//
//  Alle Masse in mm. Vorlage ueber  gn = "1/6"  oder  "1/2"  waehlen.
//  Teil waehlen ueber  part = "...";  (Liste ganz unten)
//  Export:  openscad -D 'gn="1/6"' -D 'part="frame"' -o frame.stl smart_garden.scad
//
//  Lizenz-Vorschlag: CERN-OHL-S-2.0
// ============================================================================

gn   = "1/6";        // "1/6" (HENDI GN 1/6, 100 mm)  oder  "1/2" (150 mm)
part = "assembly";
bed  = 220;          // nutzbare Druckbettkante; groessere Teile werden geteilt
post_pos = 1;        // Raststufe Lampenhoehe fuer die Vorschau (0..2)

big = (gn == "1/2");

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
fill_port  = big ? [-75,   0, 30]  : [-42, -40, 25];
float_port = big ? [ 75, -60, 10.5] : [ 52, -38, 10.5];
temp_port  = big ? [140, -20, 7]   : [ 60, -10, 7];

/* ---------- Seitenmodule ---------- */
mod_d    = 60;
mod_w    = big ? 140 : 84;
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
prof_t    = big ? 24 : 16;    // Profil in Bogenebene
prof_w    = big ? 36 : 24;    // Profil quer zur Bogenebene
prof_wall = big ? 2.4 : 2;
prof_r    = 3;
bend_R    = big ? 60 : 40;    // Mittellinien-Radius Bogenecke
bend_stub = big ? 25 : 20;    // gerade Enden an der Bogenecke
post_len  = big ? 240 : 220;
ext_len   = 100;              // optionale Pfostenverlaengerung
plug_len  = big ? 40 : 30;
plug_clr  = 0.2;
collar_h  = big ? 40 : 30;    // Steckhuelse ueber dem Modul
sleeve_d  = big ? 60 : 50;    // Huelse im Modul
pin_d     = big ? 4.4 : 3.4;  // Arretierschraube M4 / M3
pin_holes = big ? [80, 55, 30] : [60, 40, 20];
led_len   = 150;              // LED-Leiste im Alu-Profil 17 x 8
led_prof_w = 17.4;
led_prof_h = 8;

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
sock_bot = mod_h - sleeve_d;
pin_z    = mod_h + collar_h/2;
post_bot = pin_z - pin_holes[post_pos];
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

echo(str("GN ", gn, " | Rahmen aussen ", fout_len, " x ", fout_wid, " x ", frame_h, " | geteilt: ", split));
echo(str("Gesamt: Breite ", 2*(post_x + mod_d/2), "  Hoehe ", bar_z + prof_t/2));
echo(str("LED ueber Deckel: ", led_z - frame_h, " mm (Stufe ", post_pos, "), Stufen ", [for (h=pin_holes) pin_z-h+post_len+bend_stub+bend_R-prof_t/2-3-led_prof_h-frame_h]));

// ---------------------------------------------------------------- Helfer
module rrect(l, w, r) { offset(r=r) square([l-2*r, w-2*r], center=true); }
module rbox(l, w, h, r) { linear_extrude(h) rrect(l, w, r); }
module profile2d() {
    difference() {
        offset(r=prof_r) square([prof_t-2*prof_r, prof_w-2*prof_r], center=true);
        offset(r=1) square([prof_t-2*prof_wall-2, prof_w-2*prof_wall-2], center=true);
    }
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
mod_hy    = mod_w/2 - (big ? 25 : 14);
mod_holes = [[-mod_hy, big?25:40], [mod_hy, big?25:40], [-mod_hy, mod_h-(big?50:30)], [mod_hy, mod_h-(big?50:30)]];

module frame_full() {
    difference() {
        union() {
            difference() {
                rbox(fout_len, fout_wid, frame_h, outer_r);
                translate([0,0,-1]) rbox(fin_len, fin_wid, frame_h+2, in_r);
            }
            ledge();
            difference() {
                rbox(fout_len-1, fout_wid-1, 2.4, outer_r);
                translate([0,0,-1]) rbox(fin_len-2*bottom_lip, fin_wid-2*bottom_lip, 5, max(2, in_r-bottom_lip));
            }
            if (split) seam_flanges();
        }
        if (split) seam_holes();
        for (s=[-1,1], h=mod_holes) translate([s*fout_len/2, h[0], h[1]]) xcyl(big ? 4.4 : 3.4, 3*wall);
        for (s=[-1,1]) translate([s*fout_len/2 - wall*1.5, cy(s), frame_h-cable_dz]) cube([wall*3, cable_w, cable_dz+1]);
        // Griffmulden an den langen Seiten
        for (s=[-1,1]) translate([0, s*fout_wid/2, frame_h]) scale([1, 0.5, 1]) xcyl(18, big ? 60 : 40);
    }
}
function qs(q) = q==1?[1,1]: q==2?[-1,1]: q==3?[-1,-1]:[1,-1];
module quadrant(q) {
    s = qs(q);
    translate([s[0]<0 ? -500 : 0, s[1]<0 ? -500 : 0, -100]) cube([500, 500, 600]);
}
module frame_quarter(q) intersection() { frame_full(); quadrant(q); }

// ============================================================ DECKEL
lid_l = fin_len - 1;
lid_w = fin_wid - 1;
rib_h = 12; rib_t = 3; rib_end = 20;
module lid_full() {
    difference() {
        union() {
            rbox(lid_l, lid_w, lid_t, in_r-0.5);
            if (split) {   // Kreuzrippen unter den Fugen, verschraubt
                translate([-rib_t, -(lid_w/2-rib_end), -rib_h]) cube([2*rib_t, lid_w-2*rib_end, rib_h+eps]);
                translate([-(lid_l/2-rib_end), -rib_t, -rib_h]) cube([lid_l-2*rib_end, 2*rib_t, rib_h+eps]);
            }
        }
        for (p=pots) translate([p[0], p[1], -50]) cylinder(d=pot_hole_d, h=100);
        for (p=[fill_port, float_port, temp_port]) translate([p[0], p[1], -50]) cylinder(d=p[2], h=100);
        // Kabelkerben (beide Enden)
        for (s=[-1,1]) translate([s*lid_l/2 - 12, cy(s), -rib_h-1]) cube([24, cable_w, lid_t+rib_h+2]);
        if (split) {
            for (x=[-120,-40,40,120]) translate([x, 0, -rib_h/2]) ycyl(3.3, 20);
            for (y=[-90,-25,25,90])   translate([0, y, -rib_h/2]) xcyl(3.3, 20);
        }
        // Fingerloecher zum Abheben
        for (s=[-1,1]) translate([s*(lid_l/2 - 11), s>0 ? -cable_y0-5 : cable_y0+5, -1]) cylinder(d=12, h=lid_t+2);
    }
}
module lid_quarter(q) intersection() { lid_full(); quadrant(q); }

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
    for (s=[-1,1]) translate([mod_d-6, s*(mod_w/2-6)]) circle(r=6);
}
// Platine -> Modul: x_m = board_x1 - y_b, y_m = board_y0 + x_b (Drehung, keine Spiegelung)
board_x1 = mod_d - dc_over - 1;                 // Unterkante
board_y0 = -mod_w/2 + mod_wall + 2.5;           // linke Kante (Luft fuer USB-C-Ueberstand)
board_z  = mod_wall + board_so;                 // Platinenunterseite
function bpos(xb, yb) = [board_x1 - yb, board_y0 + xb];
board_holes_m = [for (xb=[board_hole_in, board_l-board_hole_in], yb=[board_hole_in, board_w-board_hole_in]) bpos(xb, yb)];
dc_m  = bpos(dc_pos[0], 0);
usb_m = bpos(0, usb_pos[0]);
module side_module() {
    difference() {
        union() {
            difference() {
                linear_extrude(mod_h) mod_outline2d();
                translate([mod_wall, -mod_w/2+mod_wall, mod_wall]) cube([mod_d, mod_w-2*mod_wall, mod_h-2*mod_wall]);
            }
            translate([mod_d/2, 0, sock_bot]) linear_extrude(mod_h - sock_bot + collar_h) rrect(sock_o_t, sock_o_w, 3);
            for (b=boss_pos) hull() {   // Schraubdome, in die Ecke angebunden
                translate([mod_d-12, b[0], b[1]]) rotate([0,90,0]) cylinder(d=big?9:7, h=12);
                translate([mod_d-12, b[0] + (b[0]>0 ? 1 : -1)*boss_in - (b[0]>0 ? 1 : 0), b[1] + (b[1]>mod_h/2 ? 1 : -1)*boss_in - (b[1]>mod_h/2 ? 1 : 0)]) cube([12, 1, 1]);
            }
            // Abstandshalter fuer die Steuerplatine (liegend am Boden)
            for (h=board_holes_m) translate([h[0], h[1], mod_wall-eps]) cylinder(d=6.5, h=board_so+eps);
        }
        translate([mod_d/2, 0, sock_bot+3]) linear_extrude(400) rrect(prof_t+0.6, prof_w+0.6, prof_r);
        translate([mod_d/2, 0, sock_bot-1]) linear_extrude(10) rrect(prof_t-6, prof_w-6, 2);
        translate([mod_d/2, 0, pin_z]) ycyl(pin_d, 200);
        for (b=boss_pos) translate([mod_d-13, b[0], b[1]]) rotate([0,90,0]) cylinder(d=2.6, h=20);
        for (h=mod_holes) translate([0, h[0], h[1]]) xcyl(big ? 4.4 : 3.4, 3*mod_wall);
        translate([-1, cable_y0, mod_h-cable_dz]) cube([mod_wall+2, cable_w, cable_dz-mod_wall+eps]);
        for (h=board_holes_m) translate([h[0], h[1], 1]) cylinder(d=2.6, h=board_so+mod_wall);
        // Fenster fuer DC-Buchse und USB-C an der kurzen Platinenkante
        // Fenster fuer USB-C (XIAO) in der vorderen Modulwand
        translate([usb_m[0] - usb_win[0]/2, -mod_w/2 - 1, board_z + 1.6 + usb_pos[1] - usb_win[1]/2]) cube([usb_win[0], mod_wall + 2, usb_win[1]]);
    }
}
module board_dummy() {   // grobe Vorschau der Platine im Modul
    color("#1f5f3a") translate([board_x1 - board_w, board_y0, board_z]) cube([board_w, board_l, 1.6]);
    color("#333") translate([dc_m[0] - 14 + dc_over, dc_m[1] - 4.5, board_z + 1.6]) cube([14, 9, 11]);            // DC-Buchse
    color("#5a5a5a") translate([board_x1 - 33, board_y0 + 1, board_z + 1.6]) cube([21, 17.5, 10]);             // XIAO auf Leisten
    color("silver") translate([usb_m[0] - 4.5, board_y0 - 1.5, board_z + 1.6 + usb_pos[1] - 1.6]) cube([9, 7, 3.2]); // USB-C
    color("#2a6fd0") translate([board_x1 - 8, board_y0 + 16, board_z + 1.6]) cube([8, 42, 10]);              // Klemmen + Qwiic
    color("#2a6fd0") translate([board_x1 - 20, board_y0 + board_l - 8, board_z + 1.6]) cube([12, 8, 10]);   // DS18B20
}
module module_cover() {   // Aussendeckel in YZ
    vents = floor((mod_h-50)/10);
    difference() {
        translate([0, -mod_w/2+0.5, 0.5]) cube([2.4, mod_w-1, mod_h-1]);
        for (b=boss_pos) translate([0, b[0], b[1]]) xcyl(3.3, 10);
        for (i=[0:vents-1]) translate([-1, -mod_w/2+15, 35+i*10]) cube([5, mod_w-30, 4]);
        translate([0, dc_m[1], board_z + 1.6 + dc_pos[1]]) xcyl(dc_hole, 10);   // DC-Buchse
    }
}

// ============================================================ LAMPENBOGEN
module post(len=post_len, pin=true) {   // stehend, Fuss bei z=0
    difference() {
        linear_extrude(len) profile2d();
        if (pin) for (h=pin_holes) translate([0,0,h]) ycyl(pin_d, 60);
        for (z=pin ? [len-10] : [10, len-10]) translate([0,0,z]) ycyl(3.3, 60);
    }
}
module bend() {   // lokal in XY, Hoehe z = prof_w
    difference() {
        union() {
            rotate_extrude(angle=90) translate([bend_R, 0]) profile2d();
            translate([bend_R, 0, 0]) rotate([90,0,0]) linear_extrude(bend_stub) profile2d();
            translate([0, bend_R, 0]) rotate([0,-90,0]) rotate([0,0,90]) linear_extrude(bend_stub) profile2d();
        }
        translate([bend_R, -bend_stub+10, 0]) cylinder(d=3.3, h=60, center=true);
        translate([-bend_stub+10, bend_R, 0]) cylinder(d=3.3, h=60, center=true);
    }
}
led_hole_x = led_len/2 - 15;
module bar_full() {   // Quertraeger, Mittellinie z=0, x = -bar_half..bar_half
    difference() {
        translate([-bar_half, 0, 0]) rotate([0,90,0]) linear_extrude(2*bar_half) profile2d();
        for (x=concat([-bar_half+10, bar_half-10], bar_split ? [-10, 10] : [])) translate([x,0,0]) ycyl(3.3, 60);
        translate([led_len/2 + 6, 0, -prof_t]) cylinder(d=8, h=prof_t);            // Kabel LED
        for (x=[-led_hole_x, led_hole_x]) translate([x, 0, -prof_t]) cylinder(d=2.6, h=prof_t);
    }
}
module bar_part(side) intersection() {   // side: 0=ganz, 1=rechts, -1=links
    bar_full();
    if (side != 0) translate([side>0 ? 0 : -500, -250, -250]) cube(500);
}
module plug() {   // Steckverbinder, hohl fuer Kabel
    ot = prof_t - 2*prof_wall - 2*plug_clr;
    ow = prof_w - 2*prof_wall - 2*plug_clr;
    difference() {
        linear_extrude(plug_len) offset(r=0.8) square([ot-1.6, ow-1.6], center=true);
        translate([0,0,-1]) linear_extrude(plug_len+2) square([ot-3.2, ow-3.2], center=true);
        for (z=[10, plug_len-10]) translate([0,0,z]) ycyl(2.6, 60);
    }
}
// LED-Traeger: Rinne fuer Alu-Profil 17 x 8, wird unter den Quertraeger geschraubt
lc_len = led_len + 26;
module led_carrier() {   // Oberseite (am Traeger) bei z=0, Rinne nach unten
    rw = led_prof_w + 2*2;
    difference() {
        union() {
            translate([-lc_len/2, -rw/2, -3]) cube([lc_len, rw, 3]);
            for (s=[-1,1]) translate([-led_len/2-1, s*(led_prof_w/2+1)-1, -3-led_prof_h]) cube([led_len+2, 2, led_prof_h+eps]);
            // Rastnasen
            for (s=[-1,1], x=[-led_len/3, led_len/3]) translate([x-5, s*(led_prof_w/2-0.4)-0.6, -3-led_prof_h]) cube([10, 1.2, 1.2]);
            translate([-led_len/2-3, -rw/2, -3-led_prof_h]) cube([2.5, rw, led_prof_h+0.5]);  // Anschlag
        }
        for (x=[-led_hole_x, led_hole_x]) translate([x, 0, -10]) cylinder(d=3.3, h=20);
        translate([led_len/2 + 6, 0, -10]) cylinder(d=8, h=20);
    }
}

// ============================================================ BAUGRUPPE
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
module plants() for (p=pots) translate([p[0], p[1], frame_h]) {
    color("dimgray") translate([0,0,-55]) cylinder(d1=40, d2=50, h=57);
    color("forestgreen") translate([0,0,70]) scale([1,1,0.8]) sphere(d=75);
    color("olivedrab") cylinder(d=5, h=60);
}
module sensors() {
    color("lightgray") translate([float_port[0], float_port[1], frame_h-60]) cylinder(d=20, h=52);
    color("lightgray") translate([float_port[0], float_port[1], frame_h-8]) cylinder(d=10, h=10);
    color("black") translate([temp_port[0], temp_port[1], frame_h-70]) cylinder(d=6, h=80);
}
module arch_side(s) mirror([s<0?1:0, 0, 0]) {
    color("#2e7d6b") translate([post_x, 0, post_bot]) render() post();
    color("#2e7d6b") translate([post_x-bend_R, 0, post_top+bend_stub]) rotate([90,0,0]) render() bend();
}
module assembly() {
    color("#e8e4d8") frame_full();
    gn_dummy();
    color("#2e7d6b") translate([0,0,frame_h-lid_t]) render() lid_full();
    for (s=[-1,1]) rotate([0,0,s>0?0:180]) translate([mod_x0,0,0]) {
        color("#e8e4d8") side_module();
        color("#d8d2c2") translate([mod_d, 0, 0]) module_cover();
        if (s>0) board_dummy();
    }
    arch_side(1); arch_side(-1);
    color("#2e7d6b") translate([0,0,bar_z]) render() bar_full();
    color("#ffd54a") translate([0,0,bar_z-prof_t/2]) led_carrier();
    color("#bbbbbb") translate([-led_len/2, -8.5, bar_z-prof_t/2-3-led_prof_h]) cube([led_len, 17, led_prof_h]);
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
else if (part=="plug_fill")    plug_fill();
else if (part=="side_module")  rotate([0,-90,0]) side_module();
else if (part=="module_cover") rotate([0,90,0]) module_cover();
else if (part=="post")         rotate([90,0,0]) rotate([0,90,0]) post();
else if (part=="post_ext")     rotate([90,0,0]) rotate([0,90,0]) post(ext_len, pin=false);
else if (part=="bend")         bend();
else if (part=="bar")          rotate([90,0,0]) bar_part(0);
else if (part=="bar_r")        rotate([90,0,0]) bar_part(1);
else if (part=="bar_l")        rotate([90,0,0]) bar_part(-1);
else if (part=="plug")         plug();
else if (part=="led_carrier")  rotate([180,0,0]) led_carrier();
else if (part=="module_preview") { color("#e8e4d8") side_module(); board_dummy(); }
