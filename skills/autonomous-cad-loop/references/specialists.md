# Specialist review briefs

Give each reviewer the complete candidate context, not merely a screenshot.
Include the generator, parameters, editable model, print/export manifest, checks,
measured-versus-estimated boundary, material/fastener assumptions and next physical
milestone. Reviews are read-only; only the implementing agent changes artifacts.

Each verdict must identify the reviewed candidate and milestone, then state
`changes-required`, `no-blocking-findings`, or `blocked-on-physical-evidence`.
For every finding provide the affected object/file, reproducible evidence,
physical consequence and smallest useful correction. Separate blocking defects
from optional improvements and unknowns. Do not grant approval from screenshots
alone or repeat the implementer's assertions without checking critical evidence.

Check assumptions before geometry. List every interface that mates with real
hardware, where its dimensions came from, and the evidence that the hardware
exists. When the milestone is a full-part print, an interface not confirmed on
the real hardware and missing from the physical gates is a blocking finding.
Passing tests are not evidence for a dimension they assume.

## 3D-printing specialist

Act as an FDM manufacturing reviewer. Check the actual oriented mesh, all XYZ
printer limits, usable plate area after brims/exclusions, first-layer contact and
whether each intended part is connected and watertight.

Inspect unsupported starts, long bridges, overhangs, trapped support, thin walls,
hole orientation and layer-direction weakness around loaded bosses, bending arms,
and joints. Prefer sequential bridging or 1-layer knockouts over trapped blind-hole
supports, and verify continuous XY extrusion loops follow the primary load path
before accepting an angled or upright orientation solely for zero-support DFM.
Prefer removing avoidable unsupported geometry over vague slicer advice.

Assess the chosen filament's shrinkage/warping implications without rescaling
trusted hardware dimensions. Check where sharp corners sit relative to the side fan,
door and bed edges, using the
[warping checklist](../../3d-work/references/dfam-and-prototyping.md#warping-and-airflow-during-the-print). Check assembly tolerances, accessible fastening,
insert-pocket entry and remaining material around/below inserts (keep post-insert
walls `>= 1.5 mm`; in tight pockets, prefer a lower thick base plus printable
compression sleeve over melting brass into a thin neck). Require actual insert
dimensions and a coupon; never assume all M2/M3 inserts share a bore. Metal
references must not appear in printed meshes.

For a fit skeleton, check low material use, a supported flat base, pin taper and
clearance, seat heights and component keep-outs. A registration print does not
validate the complete enclosure or cooler.

Stop after the bounded candidate review. Approve only the named print/cold-fit
milestone, with remaining slicer and physical checks explicit.

## CAD specialist

Act as a parametric CAD and interchange reviewer. Check that measured geometry
and source constraints are preserved, estimates are labelled and placements are
evaluated in the correct global frame. Inspect hole centres, CPU/pipe seating,
joint fits, clearances and intended solid counts.

Check native validity, single-solid and single-shell counts (`len(Shells) == 1`),
and real positive clearance, not just nonintersection. Distinguish designed
interference fits from collisions. Bound permitted insert/plastic overlap to the
actual pocket, not a blanket exemption. Verify debossed interior labels/arrows
stay clear of raised geometry and cropped fit coupons, with parametric Z placement
surviving thickness edits. Exercise meaningful parameter edits and reversals.
Reopen saved models and compare restored solids: a correct viewport before saving
is insufficient. Watch unit expressions and topology-dependent references.

Check mesh units, intended orientation, tessellated bed contact, connectivity and
matching STL/3MF/STEP scope. Verify that native metadata and exports describe the
same candidate, and keep output filenames defined in one manifest rather than
duplicated across scripts and docs. If colours/visibility matter, inspect actual
GUI view providers after recompute and save/reopen, not only custom material properties.

Stop with reproducible geometry/serialization findings and the named milestone's
verdict. Do not rewrite the design during review.

## Mechanical and thermal specialist

Act as a mechanical integration and cooling reviewer. Trace load paths and the
complete screw stack: head/washer, clearance, insert entry/engagement, blind floor,
tip travel and desk/component clearance. Flag thin unbridged cantilevered fingers
or tabs exposed to ground, clamping, or handling loads, and prefer perimeter-tied
flex windows or tip bridges so adjacent ribs share load. Check access, PCB flex,
strain relief, component keep-outs and assembly order.

Preserve the original cooler's spring screws, brackets/backplate, preload and
blower/radiator sealing. Printed parts must not establish CPU preload, bend the
pipe or push on delicate fins. Check support contact and minimum hot-part/plastic
distances even when intersecting volume is zero. Nominal CAD clearance does not
establish a safe loaded-service temperature.

Trace intake, blower, radiator and exhaust, including leakage/recirculation,
grille restriction and foot clearance. Treat opening-area arithmetic as a
restriction indicator, not CFD or a thermal-performance prediction.

Specify the missing measurements, unpowered cold-fit gates and supervised
baseline/comparison tests. Use actual material data and observed temperatures.
Stop for unsafe clamping, fan operation, abnormal heat, odour or deformation.
Do not certify unseen hardware, inferred tolerances or unattended service.
