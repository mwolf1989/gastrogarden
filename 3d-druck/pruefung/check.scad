include <../smart_garden.scad>
cpart = "none";
pp = 1;
pb = apple ? mod_h - sleeve_depth + pp*spacer_h : pin_z - pin_holes[pp];
module arch() rotate([0,0,calm ? 180 : 0]) children();   // calm: Bogenrueckseite zeigt nach -y
module side(s) rotate([0,0,s>0?0:180]) translate([mod_x0,0,0]) children();
if (cpart=="frame") frame_full();
if (cpart=="lid") translate([0,0,frame_h-lid_t]) lid_full();
if (cpart=="gn") gn_dummy();
if (cpart=="modR") side(1) side_module();
if (cpart=="modL") side(-1) side_module();
if (cpart=="covR") side(1) translate([mod_d,0,0]) module_cover(true);
if (cpart=="covL") side(-1) translate([mod_d,0,0]) module_cover(!lite && !calm);
if (cpart=="board") side(1) { if (lite) relay_dummy(); else board_dummy(); }
if (cpart=="postR") arch() translate([post_x,0,pb]) post();
if (cpart=="postL") arch() mirror([1,0,0]) translate([post_x,0,pb]) post();
if (cpart=="spacerR" && apple) for (k=[0:pp-1]) translate([post_x,0,mod_h - sleeve_depth + k*spacer_h]) post_spacer();
if (cpart=="bendR") arch() translate([post_x-bend_R, 0, pb + post_len + bend_stub]) rotate([90,0,0]) bend();
if (cpart=="bendL") arch() mirror([1,0,0]) translate([post_x-bend_R, 0, pb + post_len + bend_stub]) rotate([90,0,0]) bend();
if (cpart=="bar") arch() translate([0,0,pb + post_len + bend_stub + bend_R]) bar_full();
if (cpart=="ledc") translate([0,0,pb + post_len + bend_stub + bend_R - prof_t/2]) led_carrier();
if (cpart=="ledprof") for (r=led_rows) translate([-led_len/2, r-8.5, pb + post_len + bend_stub + bend_R-prof_t/2-3-led_prof_h]) cube([led_len, 17, led_prof_h]);
if (cpart=="sensor") { if (!lite) translate([float_port[0], float_port[1], frame_h + 2]) mirror([0,0,1]) float_stalk(); else translate([float_port[0], float_port[1], frame_h + 2]) mirror([0,0,1]) gauge_ring(); }
if (cpart=="deck" && calm) translate([0,0,frame_h]) lid_cover();
if (cpart=="cap" && calm) translate([fill_port[0], fill_port[1], frame_h + dk_h]) lid_plug();
if (cpart=="pots") for (p=pots) translate([p[0], p[1], frame_h + 2 - basket_h]) net_pot();
