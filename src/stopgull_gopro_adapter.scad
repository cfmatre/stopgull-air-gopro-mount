// ===========================================================================
//  StopGull base  ->  GoPro adapter  (the TOP piece that drops onto the base)
// ---------------------------------------------------------------------------
//  Replaces the rotating seagull unit. Drops onto the existing white base,
//  twist-locks via two keys under the lips, and presents a standard GoPro
//  3-prong fork on top. Units: mm.
//
//  WORKFLOW: print `part="coupon"` first (cheap, ~10 min) and check the fit
//  on the base. Tune the clearance knobs below, re-print the coupon if
//  needed, THEN render `part="adapter"` for the real thing.
//
//  Render from the repo root:
//    openscad -D 'part="coupon"'  -o stl/coupon.stl  src/stopgull_gopro_adapter.scad
//    openscad -D 'part="adapter"' -o stl/adapter.stl src/stopgull_gopro_adapter.scad
// ===========================================================================

part = "adapter";          // "adapter" (full) or "coupon" (fit test, no fork)

/* [View] */
// Show one half of the part so the internal lightening pocket is visible.
// Leave false for STL output. With View > Animate the cut rotates ($t).
cutaway = false;

/* ---------- measured base (the female part on the boat) ------------------ */
base_od        = 60.07;    // A  outer rim  (true circle)
post_d         = 13.89;    // E  centre post outer dia (true circle)
post_h         = 16.15;    // centre post height above the base surface
key_outer_dia  = 48.54;    // B  keyway outer arc  (key foot's outer edge)
lip_inner_dia  = 44.51;    // C  lip / step inner edge (lip spans C..B)
key_inner_dia  = 35.51;    // D  keyway inner arc  (key inner edge)
lip_thk        = 3.90;     // z-thickness of the lip (top band of the slot)
cavity_depth   = 8.0;      // approx total slot depth from base top to floor
slot_arc_len   = 14.0;     // measured slot length along the arc

/* ---------- FIT KNOBS  (tune these on the coupon) ------------------------ */
bore_cl        = 0.40;     // dia clearance of centre bore over the post

// L-shaped key: a narrow LEG at the top sits in the D..C gap (clear of the
// lip); a wider FOOT at the bottom extends out to B, sitting in the hollow
// under the lip. The lip roofs the foot -> radial undercut, twist-locks.
key_depth      = 7.0;      // total key height (>= lip_thk + ~3 for grab); cavity is ~8 mm
key_arc        = 6.5;      // key length along the arc (fits the locked half of the slot)
cl_inner       = 0.30;     // radial clearance from D (key inner edge sits inside D)
cl_outer       = 0.30;     // radial clearance from B (foot outer edge sits inside B)
cl_step        = 0.30;     // radial clearance at the step vs lip inner edge (C)
cl_lip_z       = 0.20;     // vertical clearance: foot top sits just below lip bottom
chamfer_lead   = 0.6;      // chamfer on foot bottom corners (eases drop-in)
n_keys         = 2;        // two slots, 180 deg apart

/* ---------- body --------------------------------------------------------- */
cap_floor_t    = 4.0;      // material at the bottom of the cap (where the keys attach)
boss_d         = 22.0;     // central boss OD  (13.89 < 22 < 35.51, clears slots)
roof_t         = 2.5;      // material above the bored-out post pocket

// The cap now extends all the way up to boss top: a Ø60 cylinder full height.
// Looks more solid, gives a finger-grip skirt for twisting in. Hollowed inside
// (closed annular void) so it doesn't print as a brick of plastic.
hollow_cap     = true;     // carve an enclosed lightening pocket inside the cap
hollow_wall_t  = 2.5;      // outer skirt wall thickness (Ø60 outer to void)
hollow_top_t   = 2.5;      // material above the void (= top of cap)

// Soften the sharp top OD edge of the cap. Chamfer = 45° bevel; fillet =
// quarter-round radius; none = leave it sharp. Size = chamfer width OR fillet
// radius, in mm. Drop-in (no need to bother for the coupon).
top_edge_style = "chamfer"; // [chamfer, fillet, none]
top_edge_size  = 1.5;       // [0:0.1:5]

// Bore pocket depth: 18 mm gives ~1.85 mm air above the post top, so the cap
// underside + keys carry all the seating force (post doesn't bottom out).
bore_depth_set = 18.0;     // was post_h + 0.6 (=16.75); now generous clearance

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
bore_depth = bore_depth_set;              // pocket depth (knob above)
boss_top   = bore_depth + roof_t;         // top of central boss (z)
cap_t      = boss_top;                    // cap goes up to boss top (full grip)
hollow_inner_r = boss_d/2;                // inner wall of void touches the boss column

// Radial profile of the key (L-shape). Leg = inner band D..C, full key_depth
// at top. Foot = inner band D..B, only bottom (key_depth - lip_thk - cl_lip_z).
r_in   = key_inner_dia/2 + cl_inner;      // inner edge of both leg and foot
r_mid  = lip_inner_dia/2 - cl_step;       // step radius (leg outer / foot inner-overhang)
r_out  = key_outer_dia/2 - cl_outer;      // outer edge of foot
foot_h = key_depth - lip_thk - cl_lip_z;  // foot z-height (below the lip)
leg_h  = lip_thk + cl_lip_z;              // leg z-height (passes through lip-zone gap)

key_mean_r = (r_in + r_out) / 2;
key_deg    = key_arc / key_mean_r * 180 / PI;   // key angular span

// ---------------------------------------------------------------------------
//  Z reference: z=0 is the base's top surface (where the cap underside rests).
//  Keys protrude DOWN (0 .. -key_depth). Body goes UP from 0.
// ---------------------------------------------------------------------------

// Cap is now parametric in height. Default = cap_t (= boss_top, full grip).
// Coupon explicitly overrides to a short fit-test height.
module cap(od, h = cap_t) {
    difference() {
        cylinder(d = od, h = h);
        if (hollow_cap && h > cap_floor_t + hollow_top_t + 0.5)
            lightening_pocket(od, h);
        if (top_edge_style != "none" && h > top_edge_size + 0.5)
            top_edge_cut(od, h);
    }
}

// Subtraction shape for the top OD edge. Chamfer = wedge ring; fillet = wedge
// ring minus a quarter-circle (leaves a rounded corner instead of a flat
// bevel). Generated by rotate_extrude around Z.
module top_edge_cut(od, h) {
    s = top_edge_size;
    if (top_edge_style == "chamfer") {
        rotate_extrude()
            polygon([
                [od/2 - s,    h + 0.1],
                [od/2 + 0.1,  h + 0.1],
                [od/2 + 0.1,  h - s  ]
            ]);
    } else if (top_edge_style == "fillet") {
        rotate_extrude()
            difference() {
                polygon([
                    [od/2 - s,    h + 0.1],
                    [od/2 + 0.1,  h + 0.1],
                    [od/2 + 0.1,  h - s  ]
                ]);
                translate([od/2 - s, h - s]) circle(r = s);
            }
    }
}

// Enclosed annular void inside the cap: inner wall sits against the boss
// column, outer wall is hollow_wall_t inside the cap OD, with cap_floor_t
// of material below and hollow_top_t above. Closed on all sides.
//
// When the outer cap edge is chamfered/filleted, the pocket's outer-top
// corner gets the SAME treatment so the wall stays a constant thickness
// instead of thinning under the chamfer. Built as rotate_extrude of a 2D
// profile so the corner can be a polygon vertex (chamfer) or an arc (fillet).
module lightening_pocket(od, h) {
    pocket_h = h - cap_floor_t - hollow_top_t;
    r_in     = hollow_inner_r;
    r_out    = od/2 - hollow_wall_t;
    s        = (top_edge_style == "none") ? 0 : top_edge_size;

    translate([0, 0, cap_floor_t])
        rotate_extrude()
            pocket_profile(r_in, r_out, pocket_h, s, top_edge_style);
}

// 2D cross-section of the pocket. Outer-top corner is sharp / chamfered /
// filleted to mirror the cap's outer-top edge so wall thickness stays uniform.
module pocket_profile(r_in, r_out, pocket_h, s, style) {
    if (style == "fillet" && s > 0) {
        n = 24;
        arc = [for (i = [0:n])
            [r_out - s + s*cos(90*i/n), pocket_h - s + s*sin(90*i/n)]];
        polygon(concat(
            [[r_in, 0], [r_out, 0]],
            arc,
            [[r_in, pocket_h]]
        ));
    } else if (style == "chamfer" && s > 0) {
        polygon([
            [r_in,      0          ],
            [r_out,     0          ],
            [r_out,     pocket_h - s],
            [r_out - s, pocket_h    ],
            [r_in,      pocket_h    ]
        ]);
    } else {
        polygon([
            [r_in,  0       ],
            [r_out, 0       ],
            [r_out, pocket_h],
            [r_in,  pocket_h]
        ]);
    }
}

module boss()   { cylinder(d = boss_d, h = boss_top); }

module bore() {
    translate([0,0,-0.1]) cylinder(d = bore_d, h = bore_depth + 0.1);
    // small lead-in chamfer at the mouth so it starts on the post easily
    translate([0,0,-0.1]) cylinder(d1 = bore_d + 2.4, d2 = bore_d, h = 1.3);
}

// Radial cross-section of one key (rotate_extrude swept through key_deg).
// Polygon coords: x = radius, y = height above the bottom of the foot.
// After rotate_extrude we translate down by key_depth so y=key_depth maps
// to z=0 (cap underside) and y=0 maps to z=-key_depth (deepest point).
//
//   r_in            r_mid        r_out
//   |                |             |
//   +------- leg ----+              y = key_depth      (top, at cap underside)
//   |                |   step
//   |       +--------+--------+    y = foot_h          (lip's bottom plane)
//   |       |                 |
//   |       |     foot        |
//   +-------+------- foot ----+    y = 0               (bottom of key)
//
// Tiny 45deg chamfers on the foot's bottom-inner and bottom-outer corners
// for easy drop-in into the cavity floor.
module arc_tab() {
    c = chamfer_lead;
    profile = [
        [r_in  + c,         0          ],   // foot bottom-inner (chamfered)
        [r_out - c,         0          ],   // foot bottom-outer (chamfered)
        [r_out,             c          ],
        [r_out,             foot_h     ],   // foot top-outer (sits under lip)
        [r_mid,             foot_h     ],   // STEP - this is the locking shoulder
        [r_mid,             foot_h+leg_h],  // leg top-outer (= key_depth)
        [r_in,              foot_h+leg_h],  // leg top-inner
        [r_in,              c          ]
    ];
    translate([0, 0, -key_depth])
        rotate([0, 0, -key_deg/2])
            rotate_extrude(angle = key_deg)
                polygon(profile);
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

module coupon() {
    // Fit-test puck: just the cap floor disc + two L-keys + centre bore.
    // No boss, no fork. Verifies key geometry and bore clearance only.
    // Print time ~5 min.
    difference() {
        union() {
            cap(54, cap_floor_t);
            keys();
        }
        bore();
    }
}

// (cutaway declared at the top so it shows up in the Customizer panel.)
module the_part() {
    if (part == "adapter") adapter();
    else if (part == "coupon") coupon();
}

if (cutaway) {
    difference() {
        the_part();
        rotate([0, 0, 360 * $t])
            translate([-50, -60, -15]) cube([100, 60, 60]);   // remove y<0 half
    }
} else {
    the_part();
}
