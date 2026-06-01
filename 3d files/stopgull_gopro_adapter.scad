// ===========================================================================
//  StopGull base  ->  GoPro adapter  (the TOP piece that drops onto the base)
// ---------------------------------------------------------------------------
//  Replaces the rotating seagull unit. Drops onto the existing white base,
//  twist-locks via two keys under the lips, and presents a standard GoPro
//  3-prong fork on top. Units: mm.
//
//  WORKFLOW: print `part="coupon"` first (cheap, ~10 min) and check the fit
//  on the base. Tune the four clearance knobs below, re-print the coupon if
//  needed, THEN render `part="adapter"` for the real thing.
//
//  Render from a terminal:
//    openscad -D 'part="coupon"'  -o coupon.stl  stopgull_gopro_adapter.scad
//    openscad -D 'part="adapter"' -o adapter.stl stopgull_gopro_adapter.scad
// ===========================================================================

part = "adapter";          // "adapter" (full) or "coupon" (fit test, no fork)

/* ---------- measured base (the female part on the boat) ------------------ */
base_od        = 60.07;    // A  outer rim  (true circle)
post_d         = 13.89;    // E  centre post outer dia (true circle)
post_h         = 16.15;    // centre post height above the base surface
key_outer_dia  = 48.54;    // B  keyway outer arc  (key tucks under here)
lip_inner_dia  = 44.51;    // C  lip / step inner edge (lip spans C..B)
key_inner_dia  = 35.51;    // D  keyway inner arc
slot_depth     = 3.90;     // depth of the slot below the base surface
slot_arc_len   = 14.0;     // measured slot length along the arc

/* ---------- FIT KNOBS  (tune these on the coupon) ------------------------ */
bore_cl        = 0.40;     // dia clearance of centre bore over the post
key_rad_w      = 6.50;     // key radial width   (you said up to ~6.75-7.0)
key_thk        = 3.60;     // key thickness/height (< slot_depth 3.90)
key_arc        = 13.2;     // key length along the arc (< slot_arc_len 14)
key_outer_inset= 0.30;     // pull key outer edge in from B so it can't bind
n_keys         = 2;        // two slots, 180 deg apart

/* ---------- body --------------------------------------------------------- */
cap_t          = 4.0;      // thickness of the disc that caps the base
boss_d         = 22.0;     // central boss OD  (13.89 < 22 < 35.51, clears slots)
roof_t         = 2.5;      // material above the bored-out post pocket

/* ---------- GoPro fork (standard 3-prong male) --------------------------- */
gp_fingers     = 3;        // 3 = standard male; set 2 if your QR needs it
gp_finger_t    = 3.0;      // finger thickness
gp_gap         = 3.10;     // gap between fingers (3 + a hair of clearance)
gp_finger_r    = 7.5;      // rounded-top radius / half width
gp_hole_z      = 8.5;      // thumbscrew hole centre, above fork base
gp_hole_d      = 5.2;      // thumbscrew clearance hole (M5 / GoPro pin)

$fn = 160;

/* ---------- derived ------------------------------------------------------ */
bore_d     = post_d + bore_cl;            // centre bore dia
bore_depth = post_h + 0.6;                // pocket depth to clear the post
boss_top   = bore_depth + roof_t;         // top of central boss (z)
key_out_r  = key_outer_dia/2 - key_outer_inset;
key_mean_r = key_out_r - key_rad_w/2;
key_deg    = key_arc / key_mean_r * 180 / PI;   // key angular span

// ---------------------------------------------------------------------------
//  Z reference: z=0 is the base's top surface (where the cap underside rests).
//  Keys protrude DOWN (0 .. -key_thk). Body goes UP from 0.
// ---------------------------------------------------------------------------

module cap(od)  { cylinder(d = od, h = cap_t); }
module boss()   { cylinder(d = boss_d, h = boss_top); }

module bore() {
    translate([0,0,-0.1]) cylinder(d = bore_d, h = bore_depth + 0.1);
    // small lead-in chamfer at the mouth so it starts on the post easily
    translate([0,0,-0.1]) cylinder(d1 = bore_d + 2.4, d2 = bore_d, h = 1.3);
}

module arc_tab() {
    translate([0,0,-key_thk])
        rotate([0,0,-key_deg/2])
            rotate_extrude(angle = key_deg)
                translate([key_out_r - key_rad_w, 0])
                    square([key_rad_w, key_thk]);
}

module keys() {
    for (i = [0 : n_keys-1])
        rotate([0,0, 90 + i*360/n_keys]) arc_tab();
}

module finger_2d() {
    difference() {
        union() {
            translate([-gp_finger_r, 0]) square([2*gp_finger_r, gp_hole_z]);
            translate([0, gp_hole_z]) circle(r = gp_finger_r);
        }
        translate([0, gp_hole_z]) circle(d = gp_hole_d);
    }
}

module fork() {
    total_w = gp_fingers*gp_finger_t + (gp_fingers-1)*gp_gap;
    translate([0,0,boss_top])
        for (i = [0 : gp_fingers-1])
            translate([0, -total_w/2 + gp_finger_t/2 + i*(gp_finger_t+gp_gap), 0])
                rotate([90,0,0])
                    linear_extrude(height = gp_finger_t, center = true)
                        finger_2d();
}

module adapter() {
    difference() {
        union() {
            cap(base_od);
            boss();
            fork();
            keys();
        }
        bore();
    }
}

module coupon() {                 // fit test: cap + boss + keys, no fork
    difference() {
        union() {
            cap(54);
            boss();
            keys();
        }
        bore();
    }
}

if (part == "adapter") adapter();
else if (part == "coupon") coupon();
