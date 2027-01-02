# DfAM, self-documenting parts, and fast physical iteration

Read this reference when designing functional FDM parts or enclosures, placing large or warp-prone parts on the bed, planning skeleton/coupon test prints, or requesting real-world measurements from the user.

## Self-documenting prints

1. **Interior-only IDs and arrows:** keep visible exteriors clean when aesthetics matter; deboss `~2` layers (`0.4 mm` at `0.20 mm` layers) of unique IDs in separate namespaces (`P##` parts, `S##` fasteners/inserts, `H##` holders/clips/openings), 3D directional arrows pointing straight at each feature, and a revision/material stamp on interior or hidden faces. Pair them with one master lookup table so physical feedback maps 1:1 to CAD features.
2. **Parametric text hygiene:** apply dense B-spline text and arrow cuts as leaf booleans **after** splitting and cropping fit coupons, bind their Z placement parametrically to the host face so thickness edits never trap internal voids, enforce single-solid and single-shell validity (`len(Shells) == 1`) at build time, fail loudly on degenerate arrows, and test zero overlap with raised features and coupon crops.

## Skeleton-first and coupon-first iteration

Validate physical fit in three cheap stages before printing a full body:
1. **Open mounting and frame skeletons:** flat connected rails with tapered clearance pins for board/component registration, and hollowed perimeter/frame skeletons (retaining only bosses, joints, port windows, and keepout posts) to test the full assembly envelope with minimal filament.
2. **Native-cropped fit coupons:** crop small test slices straight from plain native CAD (`*_plain`) for heat-set insert tolerance ladders (`-0.2..+0.2 mm`), seam/gasket fit, port stacks, or snap-fit sections.
3. **Full solid print** only after skeleton and coupon sign-off.

## Printable PDF measurement sheets

When missing physical measurements block CAD, generate a clean printable PDF worksheet instead of prose questions in chat:
- Include a color-coded diagram with short unique codes (`A1`, `L1`, `T1`) and zoomed detail insets for stepped or recessed features.
- Provide a structured `Code | Element | What | From -> To | Value | Notes` table with already-known readings marked done so nothing is re-measured.
- Instruct the user to measure **physical edges** (flat caliper jaws or laser faces), never invisible hole centers (compute `edge + D/2` in CAD), and include 1-2 redundant check dimensions (such as a diagonal or angled segment) to catch skew or transcription errors.

## Warping and airflow during the print

Plan this before the first large print in ABS, ASA, PC or nylon. Warping comes from uneven cooling: upper layers shrink and pull the corners up.

- **Find the airflow:** check which side the printer's side fan, door and vents are on. Read the sliced G-code for the real fan commands, because start code can override the filament's fan setting. Example: the Bambu Lab P2S has its built-in side fan on the right (`fan_direction` in the machine profile), and its start code runs that fan at full speed for ABS even when the filament setting is 0%.
- **Place the part for it:** list the bed position of each sharp, closed or tall-walled corner. Keep those far from the fan, door and bed edges, and choose the rotation that gives the most distance. Then check what now faces the fan, such as a long seam edge that must stay flat.
- **Shape:** round sharp outside corners where the design allows, and avoid sudden thick sections near them.
- **Adhesion and heat:** use a brim with no gap to the part, preheat the chamber, keep the door shut, and let the part cool on the plate before removing it. Check that the brim still fits after rotating the part.
- **Diagnose from the failed part:** compare wall heights at the lifted corner and a good corner. A shorter lifted corner means it came up during printing. Equal heights mean it bent afterwards. Compare bed position, slicer settings and geometry with an earlier print that warped less.
- **Save filament:** small coupons rarely reproduce warping of a large part. Combine the low-risk fixes, apply them to the next print that is needed anyway, and record what changed and what happened.

Fan distance as the cause of one-corner warping is a hypothesis from one P2S enclosure, not yet confirmed by a reprint.

## Mechanical FDM DfAM patterns

Apply these patterns when the geometry and load path call for them:
- **Sequential bridging:** add 1-2 alternating cross-bridge steps inside downward-facing counterbores or blind bores so ceilings print cleanly with zero internal support plugs.
- **Sacrificial 1-layer knockouts:** span optional port holes or recesses with a single-layer bridge skin, punched out only where used.
- **Poka-yoke and 3-2-1 datums:** break symmetry (offset one pin/boss or mix round and square features) so parts cannot assemble backwards; locate boards/lids on planar Z pads plus one round pin and one slotted pin to avoid shrinkage binding.
- **Bed-edge geometry:** use `0.3-0.4 mm` 45-deg bottom chamfers (never bottom fillets on bed faces) to absorb elephant's foot; add 1-2 layer CAD mouse ears on sharp warp-prone corners where a full brim would foul narrow slots.
- **Crush ribs:** line tight press-fit bores with 3-4 small (`0.2-0.4 mm`) axial triangular ribs so the ribs deform cleanly instead of cracking walls across FDM tolerance scatter.
- **Heat-set inserts and fasteners:** measure real knurled OD and length before freezing bores; keep post-insert radial walls `>= 1.5 mm`. Where tight clearance prevents a thick wall, seat the insert lower in a thick base (with positive vertical clearance under adjacent hardware) and bridge height with a separate printable solid compression sleeve and longer screw. Keep 45-deg insert lead-in chamfers tight (`~+0.10 mm` over insert OD) so they do not eat standoff bearing shoulders. Never drive conical countersunk screws directly onto fiberglass PCBs, and check real countersunk head recess against blind thread depth limits.
- **Split-shell seams and horizontal holes:** prefer layer-multiple `90 deg` `L` + inverted-`L` shiplaps (with a 1-layer horizontal clearance/tape gap and build-plate-only support under the inverted-`L` strip) over sloped `/` scarf walls when crisp alignment or tape sealing matters; keep wall half-laps continuously fused to the floor and avoid lid-roof through-slots. Truncate 45-deg horizontal-hole teardrops to a flat bridge inside the hardware bezel/nut radius.
