include <../smart_garden.scad>
cpart = "none";
pp = 1;
pb = apple ? mod_h - sleeve_depth + pp*spacer_h : pin_z - pin_holes[pp];
module side(s) rotate([0,0,s>0?0:180]) translate([mod_x0,0,0]) children();
if (cpart=="frame") frame_full();
if (cpart=="lid") translate([0,0,frame_h-lid_t]) lid_full();
if (cpart=="gn") gn_dummy();
if (cpart=="modR") side(1) side_module();
if (cpart=="modL") side(-1) side_module();
if (cpart=="covR") side(1) translate([mod_d,0,0]) module_cover(true);
if (cpart=="covL") side(-1) translate([mod_d,0,0]) module_cover(!lite);
if (cpart=="board") side(1) { if (lite) relay_dummy(); else board_dummy(); }
if (cpart=="postR") translate([post_x,0,pb]) post();
if (cpart=="postL") mirror([1,0,0]) translate([post_x,0,pb]) post();
if (cpart=="spacerR" && apple) for (k=[0:pp-1]) translate([post_x,0,mod_h - sleeve_depth + k*spacer_h]) post_spacer();
if (cpart=="bendR") translate([post_x-bend_R, 0, pb + post_len + bend_stub]) rotate([90,0,0]) bend();
if (cpart=="bendL") mirror([1,0,0]) translate([post_x-bend_R, 0, pb + post_len + bend_stub]) rotate([90,0,0]) bend();
if (cpart=="bar") translate([0,0,pb + post_len + bend_stub + bend_R]) bar_full();
if (cpart=="ledc") translate([0,0,pb + post_len + bend_stub + bend_R - prof_t/2]) led_carrier();
if (cpart=="ledprof") for (r=led_rows) translate([-led_len/2, r-8.5, pb + post_len + bend_stub + bend_R-prof_t/2-3-led_prof_h]) cube([led_len, 17, led_prof_h]);
if (cpart=="sensor") { if (!lite) translate([float_port[0], float_port[1], frame_h + 2]) mirror([0,0,1]) float_stalk(); else translate([float_port[0], float_port[1], frame_h + 2]) mirror([0,0,1]) gauge_ring(); }
