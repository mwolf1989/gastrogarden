// Steckhuelsen am Lampenbogen: Huelse in Einbaulage gegen Pfosten, Ecke und Quertraeger (bogen.sh)
include <../smart_garden.scad>
what = "none";
module plugA(m=false) translate([post_x,0,post_top - plug_len/2]) mirror([m?1:0,0,0]) plug();       // Pfosten-Ecke
module plugB(m=false) translate([bar_half + plug_len/2, 0, bar_z]) rotate([0,-90,0]) mirror([m?1:0,0,0]) plug();   // Ecke-Quertraeger
module postP() translate([post_x, 0, post_bot]) post();
module bendP() translate([post_x-bend_R, 0, post_top+bend_stub]) rotate([90,0,0]) bend();
module barP(flip=false) translate([0,0,bar_z]) rotate([0, flip?180:0, 0]) bar_full();
if (what=="A_post")      intersection(){ plugA(); postP(); }
if (what=="A_bend")      intersection(){ plugA(); bendP(); }
if (what=="B_bend")      intersection(){ plugB(); bendP(); }
if (what=="B_bar")       intersection(){ plugB(); barP(); }
if (what=="B_barflip")   intersection(){ plugB(); barP(true); }        // Quertraeger verdreht (LED-Loecher oben)
if (what=="A_postWrong") intersection(){ plugA(true); postP(); }       // Huelse verdreht
// links = gespiegelt: Ecke muss diagonal-symmetrisch sein, Pfosten (Apple/Braun) oben/unten, Riffel vorne/hinten
if (what=="bendsym")     difference(){ bend(); mirror([1,-1,0]) bend(); }
if (what=="postsym")     difference(){ post(); if (apple) translate([0,0,post_len]) mirror([0,0,1]) post(); else mirror([0,1,0]) post(); }
// Kabelloch der LED in der Bogenecke darf nicht vom Steckverbinder verdeckt sein
if (what=="cable" && led_cable_x > bar_half) intersection(){ plugB(); translate([led_cable_x, 0, bar_z - prof_t/2 - 1]) cylinder(d=7.9, h=prof_t/2 + 1); }
