# StopGull Air → GoPro Mount

A 3D-printable top piece that drops onto the **StopGull Air** seagull-deterrent
base sold by Maritim and presents a standard **GoPro 3-prong fork** instead of
the rotating seagull unit. The base stays mounted to the boat; you only print
the top.

![Rendered adapter](images/adapter_preview.png)

The geometry was measured off the physical base by hand — no existing 3D model
of any StopGull part exists anywhere we could find. Parametric source, so
clearances are easy to tune for your printer + filament.

## How it fits

The StopGull Air base has a Ø60 mm cap with two bayonet slots and a Ø13.89 mm
centre post:

![StopGull base, perspective](images/base_perspective.jpg)

Each slot has a wide **drop-in** half and a narrower **locked** half where a
lip overhangs the outer edge of the slot:

![Top-view diagram](images/stopgull_base_top_view_lettered.svg)

The adapter has two L-shaped keys on its underside. You orient the cap so the
keys line up with the drop-in halves, push it down, give it a small twist —
the wider foot of each key swings under the lip and is captured. Radial
undercut, not a screw thread.

![Radial cross-section of the lock](images/key_radial_side_view.svg)

Inside, the cap is a Ø60 mm cylinder running the full height up to the GoPro
fork, hollowed with a closed annular void so it prints in reasonable time but
keeps a solid look and a finger-grip skirt:

![Cap cutaway](images/adapter_cutaway.png)

## Printing

1. **Print the coupon first.** [`stl/coupon.stl`](stl/coupon.stl) is a short
   fit-test puck — just the cap floor, the bore, and the two L-keys, no fork.
   ~10 min print. Drops onto your base; check that it twists into the locked
   position and stays.
2. **Tune if it binds.** Open [`src/stopgull_gopro_adapter.scad`](src/stopgull_gopro_adapter.scad)
   in OpenSCAD, adjust the clearance knobs at the top (`bore_cl`, `cl_inner`,
   `cl_outer`, `cl_step`, `cl_lip_z`), re-render the coupon, re-print.
3. **Print the full adapter.** [`stl/adapter.stl`](stl/adapter.stl) is the
   real part with the GoPro fork on top.

![Coupon underside, showing the L-keys](images/coupon_underside.png)

### Print orientation

The .scad stays in functional orientation (cap on base, fork up); rotate in
your slicer. Two reasonable orientations:

- **Fork up, cap floor on the bed.** Straightforward first print. Supports
  only under the rounded fork heads; the keys hang down with no overhang.
- **Cap on its side, resting on the chamfered OD edge and the fork tips.**
  Nicer-looking grip (layer lines wrap *around* the cylinder), the thumbscrew
  hole through the fork fingers prints as a true circle on every layer, no
  bridging across the pocket ceiling. Costs you supports under the keys (now
  horizontal cantilevers) and adds layer texture to the cap underside.

### Material

**ASA** for UV + salt-air durability. PETG works but weathers worse outdoors.
Don't use PLA — it goes brittle within a season in sun + salt.

## Editing the model

Open `src/stopgull_gopro_adapter.scad` in OpenSCAD. The Customizer panel
(Window → Customizer) groups the knobs:

- **Measured base** — what was found on the physical base. Don't touch unless
  you have a different revision.
- **Fit knobs** — clearances for printer/filament tuning. Tune on the coupon.
- **Body / hollow cap / top edge** — cap height, lightening pocket walls,
  chamfer or fillet on the outer top edge.
- **GoPro fork** — finger count (3 by default, set 2 if your quick-release is
  the other gender), thicknesses, hole size.
- **View → cutaway** — toggle to see the internal lightening pocket. With
  `View → Animate` enabled, the cut rotates around the part.

Render the STLs from the repo root:

```sh
openscad -D 'part="coupon"'  -o stl/coupon.stl  src/stopgull_gopro_adapter.scad
openscad -D 'part="adapter"' -o stl/adapter.stl src/stopgull_gopro_adapter.scad
```

## The base

The StopGull Air base itself isn't 3D-printed — it's a commercial product you
buy and mount once. Two relevant links:

- Manufacturer (English): <https://www.stopgull.com/en/stopgull-eng>
- Norwegian retailer (Maritim): <https://www.maritim.no/stopgull-air-makejager>

## License

Released under [CC BY-SA 4.0](LICENSE). You can share, remix, and use it for
anything including commercially, as long as you credit the original and share
your derivatives under the same license.
