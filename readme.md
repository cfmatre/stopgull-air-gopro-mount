# Stopgull Air Måkejager GoPro Mount

The StopGull Air is a commercial seagull-deterrent base sold by Maritim
that mounts permanently on a boat and carries a rotating seagull unit on
top. This project replaces the rotating unit with a 3D-printable top piece
that drops onto the same base, twist-locks the same way, and presents a
standard GoPro 3-prong fork instead. The base stays mounted to the boat;
you print only the top. No existing 3D model of any StopGull part exists
anywhere we could find — the geometry here was measured off the physical
base by hand.

Mechanically, the underside of the cap has two L-shaped keys that match
the two slots in the base. Each slot has a drop-in half (a full square
opening down into a hollow) and a locked half where a lip overhangs the
outer edge of the slot. You orient the cap so the keys line up with the
drop-in halves, push it down, give it a small twist, and the wider foot
of each key swings under the lip and is captured — a radial undercut, not
a screw thread. The cap itself is a Ø60 mm cylinder running all the way
up to the GoPro fork, hollowed inside with a closed annular void so it
prints in reasonable time but still has a solid look and a finger-grip
skirt for the twist.

The source of truth is [`stopgull_gopro_adapter.scad`](3d%20files/stopgull_gopro_adapter.scad) —
a parametric OpenSCAD model. Print [`coupon.stl`](3d%20files/coupon.stl)
first (a short fit-test puck with the keys and bore but no fork, ~10 min
print) and check that it drops onto your base and locks; if anything
binds, tune the clearance knobs at the top of the .scad and re-render.
Once the coupon fits, render [`adapter.stl`](3d%20files/adapter.stl) for
the real part. ASA is the recommended material for UV and salt-air
durability; PETG works but weathers worse outdoors. The
[`renderings/`](renderings/) folder has cross-section drawings and 3D
previews if you want to see the geometry before printing.

## Print orientation

Two reasonable orientations, picked in your slicer (the .scad stays in
its functional orientation; don't rotate the model itself):

- **Fork up, cap floor on the bed.** The straightforward first print.
  Supports only under the rounded fork heads; the keys hang down below
  the cap floor and print with no overhang. Cleanest mating surface
  against the base.
- **Cap on its side, resting on the chamfered OD and the fork tips.**
  Nicer-looking grip (layer lines wrap *around* the cylinder instead of
  stacking up it), the thumbscrew hole through the fork fingers prints
  as a true circle on every layer, and the pocket ceiling becomes a
  side wall (no bridging). Costs you supports under the two keys, which
  are now horizontal cantilevers, and the cap underside picks up vertical
  layer texture. Worth trying once the coupon confirms the fit.
