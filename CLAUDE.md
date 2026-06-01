# CLAUDE.md — StopGull base → GoPro adapter

Handoff notes to future-me. We're designing a 3D-printable **top piece** that drops
onto the existing white **StopGull Air** base (the female part already mounted on the
boat) and **twist-locks** the same way the seagull unit does, but presents a standard
**GoPro fork** on top instead of the rotating arms. The base stays on the boat; we only
print the top piece.

There is **no existing model** of any StopGull part anywhere (checked Printables,
MakerWorld, Thangs, Cults3D, Thingiverse, GrabCAD, broad web). This is bespoke.

---

## STATUS — read this first

The current `.scad` / `.stl` are **geometrically close on the top-down footprint but the
keys are WRONG**. What I generated are plain pegs with vertical walls. They drop into the
slots but have **no undercut / radial locking feature**, so they lift straight back out —
they don't actually lock. Everything else (cap OD, centre bore over the post, GoPro fork,
key *footprint* and position) is right.

**The unsolved piece is the radial side-section of the key + lip + hollow.** Next action
is to draw that cross-section, have the user red-line it, then add the radial locking step
to the key in the `.scad`.

---

## Coordinate / convention used in the .scad

- `z = 0` is the **base's top surface** (where the cap underside rests).
- Keys protrude **down** (negative z). Body + boss + fork go **up** (positive z).
- Top-down angles: the two slots are at 90° and 270° (arbitrary — user aligns at mount time).

---

## Confirmed base geometry (top-down) — user verified

Five concentric diameters. **A and E are true full circles. B, C, D exist only as arcs
along the two slots — they are NOT full circles**, just the radii the keyway is built on.

| Letter | Ø (mm) | What it is |
|--------|--------|------------|
| A | 60.07 | Outer rim, true circle. Our cap matches this OD (user wants 60). |
| B | 48.54 | Keyway **outer** arc. The lip spans C→B. Key tucks under here. |
| C | 44.51 | Lip / step inner edge. **Lip = the grey band from C to B.** |
| D | 35.51 | Keyway **inner** arc. |
| E | 13.89 | Centre **post**, true circle, **16.15 mm tall**. Alignment spigot. |

### The keyway / slot (×2, 180° apart)
- Each slot ≈ **14 mm along the arc** (measured down the middle of the slot).
- Widest radial extent ≈ **7.00 mm** (the drop-in zone). Key should be **≤ 6.75 mm** radial.
- The slot has a wide **"big square" drop-in** zone and a narrower **locked** zone.
- **Lip** = the grey band (C→B), **flush with the base top surface**, **3.9 mm thick**.
  It is the roof the key locks under.

### Vertical / locking geometry — user verified, but cross-section still needed
- The **big square is a deep pocket**, **~8 mm down**, opening into a **hollow** inside the base.
- The **lip is only 3.9 mm thick** (the flush top band). Below it is **open hollow space**.
- The key **drops the full depth** into the big square, then you **twist** a (small, unmeasurable)
  angle and the key is captured.
- Engagement is **RADIAL** — "keying out of the disc," **not** a foot running along the arc /
  rotation direction. (User was explicit: it does not key along the rotation direction.)
- The key is a **substantial body, not a thin hook**: ~**6–7 mm deep** (room for up to 8),
  with **chamfered corners for easy entry**. It carries a **3.9 mm cut/step** that corresponds
  to the lip. The base being hollow under the lip is **where the key grabs**.

### STILL OPEN (resolve in the Code session)
1. Exact **radial cross-section** of the key: where is the 3.9 mm step (outer face? inner face?),
   and what on the base does it hook — does the lip roof a shoulder on the key, or does the key's
   step catch a radial step on the base wall?
2. How much **open space below the lip** (hollow depth) for the locking body to sit in.
3. Confirm key vertical depth (6 vs 7 vs 8) and chamfer sizes.
4. **Twist angle** is not measurable — leave parametric; the printed coupon is the gatekeeper.

Plan: draw a **radial slice** (radius left→right, depth top→bottom) through one key + lip +
hollow, user red-lines it exactly like the top-down drawing, then implement.

---

## Derived build dimensions (current .scad)

- Centre bore Ø = post 13.89 + `bore_cl` 0.40 = **14.29**, depth = 16.75 (clears 16.15 post).
- Central boss OD **22** (sits between post 13.89 and slots 35.51 — clears both).
- Boss top z = 19.25; GoPro fork sits on top of that.
- Coupon overall: 54 mm dia, ~22.9 mm tall, ~13 cm³. Adapter: 60 mm dia, ~38.9 mm tall, ~17 cm³.
- Both render watertight, single connected solid (keys fused to body).

---

## Files in this project

- `stopgull_gopro_adapter.scad` — parametric master. Edit this.
- `coupon.stl` — fit-test puck: cap underside + bore + keys, **no fork**. Print FIRST.
- `adapter.stl` — full part incl. GoPro fork.
- (renders: `adapter_preview.png`, `coupon_underside.png` if downloaded)

### Render commands (OpenSCAD CLI; Mac has it via `brew install openscad`)
```
openscad -D 'part="coupon"'  -o coupon.stl  stopgull_gopro_adapter.scad
openscad -D 'part="adapter"' -o adapter.stl stopgull_gopro_adapter.scad
```

### The knobs (top of the .scad)
- `key_rad_w` 6.50 — key radial width (≤ ~6.75)
- `key_thk` 3.60 — **CURRENTLY the whole peg height; must be reworked** into:
  full key depth (~6–7 mm) **plus** a 3.9 mm lip-engagement step.
- `key_arc` 13.2 — key length along the arc (< 14)
- `bore_cl` 0.40 — bore clearance over the post
- `gp_fingers` 3 — GoPro fork prongs (set 2 if the camera/QR needs 2-prong)
- New params to add: `key_depth` (~6–7), `lip_thk` (3.9), `lip_undercut` (radial step size),
  `key_chamfer`, `twist_clearance`.

---

## What to change in the model (next session)

The key must stop being a plain extruded arc. It needs, in **radial** section:
- full depth ~6–7 mm into the pocket,
- a step/shoulder at the 3.9 mm level so that after the twist the **lip roofs the shoulder**
  (or the key's step catches the base) — i.e. a real radial undercut that prevents lift-off,
- chamfered lead-in corners.

Build it as a radial profile (2D in radius×depth) swept through the key's arc angle, rather
than a plain `square` cross-section. Then re-test with the coupon.

---

## Print notes
- Material: **ASA** (UV + salt air). PETG acceptable but worse UV.
- Coupon: flat (cap on bed), no supports.
- Adapter: fork up / cap on bed; supports only under the fork's rounded heads.
- High infill on keys + fork (structural, loaded in shear by wind gusts); cap can be light.

## GoPro fork
- Standard interface: 3 mm finger thickness, ~3 mm gaps, Ø5 thumbscrew hole.
- Default = 3-prong male (mates a 2-prong quick-release). `gp_fingers = 2` for the other case.
