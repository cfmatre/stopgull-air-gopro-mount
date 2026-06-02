# CLAUDE.md — repo context for Claude Code sessions

This is a parametric **OpenSCAD** project: a 3D-printable top piece that
twist-locks onto the existing StopGull Air seagull-deterrent base and presents
a GoPro 3-prong fork. The base stays mounted to the boat; we only print the
top. Geometry was hand-measured off the physical base — no upstream model
exists.

## Layout

```
src/   — parametric OpenSCAD source (one file)
stl/   — rendered STLs (regenerate; treat as build artefacts)
images/— renderings, cross-section drawings, reference photos of the base
README.md — public-facing; what it is, how to print, license
LICENSE   — CC BY-SA 4.0
```

## Rendering

OpenSCAD CLI on macOS lives inside the .app bundle:

```sh
SCAD=/Applications/OpenSCAD-2021.01.app/Contents/MacOS/OpenSCAD
$SCAD -D 'part="coupon"'  -o stl/coupon.stl  src/stopgull_gopro_adapter.scad
$SCAD -D 'part="adapter"' -o stl/adapter.stl src/stopgull_gopro_adapter.scad
```

A watertight render reports `Simple: yes`. The adapter has `Volumes: 3` (outer
shell + enclosed lightening void inside the cap); the coupon has `Volumes: 2`.
Anything else means the model broke.

To render a preview/cutaway PNG, use the GUI's screenshot OR:

```sh
$SCAD -D 'part="adapter"' -D 'cutaway=true' \
  --imgsize=1100,900 --camera=0,0,10,65,0,30,160 --colorscheme=Tomorrow \
  -o images/adapter_cutaway.png src/stopgull_gopro_adapter.scad
```

## Coordinate convention in the model

- `z = 0` is the base's top surface = the cap's underside (where the cap rests
  on the base in real use).
- **Keys protrude DOWN** (negative z, `0..-key_depth`). They hang into the
  base's bayonet slots.
- **Body goes UP** (positive z). Cap floor at `0..cap_floor_t`, lightening
  pocket above that, top of cap at `cap_t = boss_top = bore_depth + roof_t`.
- The GoPro fork sits on top of the cap at `z = boss_top`.

Do **not** rotate the model in source for print orientation — that's the
slicer's job. Source stays in functional orientation so anyone reading the
model can reason about how it fits the base.

## Measured base (don't change unless a different revision)

Five letters used throughout the source and the top-view diagram:

| Letter | Ø (mm) | What |
|--------|--------|------|
| A | 60.07 | Outer rim, true circle |
| B | 48.54 | Keyway outer arc (key foot reaches here) |
| C | 44.51 | Lip inner edge (key STEP sits here) |
| D | 35.51 | Keyway inner arc |
| E | 13.89 | Centre post (h=16.15) |

The lip spans the band C..B at the top of the slot, is 3.9 mm thick in z, and
roofs an ~8 mm deep hollow under it. The slot arc is ~14 mm long; half is the
drop-in pocket (full radial width D..B at the top), half is the locked zone
where the lip overhangs. Cap orientation at mount time is by eye — twist angle
is not modelled.

## Key design (the L-profile)

The keys are `rotate_extrude`s of an L-shaped polygon (`arc_tab()`):

- **Leg** (top, near the cap underside): D..C radial — fits through the gap
  above the slot in the locked zone where the lip leaves D..C open.
- **Foot** (bottom, deeper into the cavity): D..B radial — wider, sits in the
  hollow under the lip. The lip roofs the foot → radial undercut → locked.
- **Step** at radius C is the locking shoulder. With `cl_lip_z = 0.2`, the
  step sits 0.2 mm below the lip's underside.

`top_edge_style` (chamfer/fillet/none) on the outer top edge of the cap is
mirrored on the lightening pocket's outer-top corner, so the wall thickness
stays uniform under the chamfer instead of pinching thinner.

## Customizer groups (top of the .scad)

- **View** — `cutaway` toggle (animate with `$t` via View → Animate).
- **Measured base** — letter dimensions, plus `lip_thk`, `cavity_depth`,
  `slot_arc_len`.
- **Fit knobs** — clearances. Tune on the coupon: `bore_cl`, `cl_inner`,
  `cl_outer`, `cl_step`, `cl_lip_z`, `chamfer_lead`.
- **Body / hollow cap** — `cap_floor_t`, `boss_d`, `roof_t`, `hollow_*`.
- **Top edge** — `top_edge_style`, `top_edge_size`. Practical max ~2.5 mm
  before it shrinks the lightening pocket meaningfully.
- **Bore** — `bore_depth_set` (currently 18; gives 1.85 mm air over the post).
- **GoPro fork** — finger count, thicknesses, hole size.

## House rules

- Don't auto-commit. Each `git commit` needs explicit user OK in the same
  conversation (also enforced at the harness via `permissions.ask`).
- Don't rotate the model for print orientation in the .scad source.
- When changing geometry that affects wall thickness, check the cutaway
  PNG (`-D cutaway=true`). Volumes should be 3 (outer + enclosed void).
- STL files are artefacts — fine to commit a refresh, but also fine to leave
  the user to re-render. Always re-render after a geometry change.
