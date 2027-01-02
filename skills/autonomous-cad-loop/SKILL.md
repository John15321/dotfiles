---
name: autonomous-cad-loop
description: "Autonomously design and iterate editable CAD and 3D-printable assemblies, using printability, CAD and mechanical/thermal specialist reviews. Use for FreeCAD/Blender work, enclosures around measured hardware, low-filament fit fixtures, and review-fix-recheck loops with physical validation gates."
user-invocable: true
---

# Autonomous CAD and 3D loop

Execute the modelling and verification, not just a proposal. Adapt the
[autonomous PR loop](../autonomous-pr-loop/SKILL.md) to physical design: preserve
the source, implement a coherent candidate, independently review it, fix real
findings and verify the delivered artifacts. This does not automatically request
Git publication, GitHub reviews or a multi-agent orchestration workflow.

Use the full specialist loop for substantive printable/mechanical design work or
an explicitly requested review loop. For visualization-only work, use relevant
CAD/3D checks and mark print/thermal gates inapplicable. A colour change or small
lookup needs targeted checks, not three reviewers and a scheduler.

## 1. Establish the dimensional contract

Read the native CAD, photos, generator, parameters, existing exports and project
instructions. Preserve unrelated work. Record units, coordinate frames,
placements, measured features, estimated envelopes and unknowns. Trust dimensions
the user identifies as accurate; do not retrace or rescale them from photographs.
Never describe estimated components or connectors as an exact replica.

For physical builds, record the printer's actual XYZ limits, material, fastener
stock, assembly method and next milestone. Thread size does not establish a heat-set
insert's knurled diameter, length or required bore. Make unmeasured assumptions
editable and label them provisional. Proceed with safe, labelled estimates;
block only the milestone that genuinely requires a missing measurement.

Freeze any revision already being printed or physically tested, including its
generator/parameters and export fingerprints. Iterate in a new revision so
physical feedback still refers to an identifiable artifact.

## 2. Model without disrupting the desktop

Choose the modelling engine with the
[toolchain reference](../3d-work/references/toolchain.md#choose-the-engine).
In FreeCAD projects, prefer native features, parameters and reusable build/export
helpers.
Preserve measured sketches, hole centres and shapes. Apply corrections in the
right coordinate frame and test the resulting global placement. Retain original
cooler geometry and routing rather than bending a heat pipe to fit the enclosure.
Blender is optional for visual inspection, not the dimensional source of truth.

Use headless FreeCAD and background Blender where possible. Do not repeatedly
open, focus or close desktop windows, touch the user's open documents, or change
their preferences. Actual GUI checks belong in a separate process with a private
profile and offscreen/virtual display. Use only owned processes and clean them up.
Do not invoke a GUI executable on the real desktop merely to inspect its flags.

Keep boards, metal, cooling hardware and plastic visually distinct. A lighter
inspection colour need not match the actual filament. Save a useful lid-off view
and make hidden components easy to locate. Read the
[FreeCAD and enclosure lessons](references/3d-printing-lessons.md) when working on these
paths, especially native appearance persistence.

## 3. Prove fit cheaply before printing the case

Create a low-filament outline/mounting skeleton when registration is uncertain:
open rails, small seats and tapered clearance-fit pins at measured hole centres.
Make it printable flat, connected and gentle on an unpowered board. It checks
registration, not port alignment, insert bosses or complete assembly fit.

Split oversized shells into printable parts with accessible joints. Keep joiners
away from cooling hardware. Check every oriented exported mesh against all three
printer axes, including its tessellated minimum Z; native bounds alone are not
enough. Account for brims and slicer exclusion areas, not just nominal bed size.

Use small material/fastener coupons before committing filament to the enclosure.
Keep purchased screws and metal insert references out of plastic print exports.

## 4. Review, fix and recheck

Read the [three specialist briefs](references/specialists.md). For a substantive
candidate, launch one independent reviewer per persona:

| Persona | Primary responsibility |
|---|---|
| 3D-printing specialist | Print orientation, supports, material behaviour, tolerances and usable bed space |
| CAD specialist | Source fidelity, coordinate frames, parametric stability, saved files and export correctness |
| Mechanical/thermal specialist | Load paths, fastener stacks, cooler preload, clearances, airflow and physical test gates |

Use available native/custom agents, or general-purpose reviewers with the
corresponding read-only brief. Give each the requirement, candidate artifact
hashes, source/parameter paths, assumptions, intended milestone and test evidence.
Freeze the reviewed candidate while they inspect it. If independent agents are
unavailable, report the missing gate instead of impersonating three reviewers.

Read every result. Reproduce valid findings, fix the root geometry or generator,
and rerun the relevant checks. Do not patch over broken geometry with mesh repair
or blindly implement speculative suggestions. Record evidence-backed rejections.
Recheck with the same specialists while their context remains useful.

Tie verdicts to the exact candidate and named milestone, usually an unpowered
fit print. Design or assumption changes invalidate affected approvals;
cross-domain changes require all three again. A new fastening system does not
inherit an older design's thermal/mechanical approval. Cosmetic changes require
appearance checks, not a claim of renewed physical approval.

Continue until all three have no blocking findings for that milestone, or only
measurement/physical evidence can resolve the remainder. CAD review is never
certification for unattended operation.

## 5. Verify the actual deliverables

Run the smallest relevant existing checks, then the required project gates.
Verify measured-source preservation, valid intended solids, global interference
and minimum distances. Zero intersecting volume does not prove positive clearance.
Exercise parameter edit/recompute/revert and saved-file round trips, comparing
restored geometry rather than only scalar parameter values.

Round-trip the requested print formats. Check units, orientation, dimensions,
watertightness and intended connectivity; compare matching STL/3MF geometry.
Prefer the user's requested format. Clearly distinguish geometry-only 3MF from
a printer-profile project or pre-sliced file.

For appearance or visibility, inspect actual FreeCAD view providers after opening,
recomputing and saving/reopening. Native colour properties, XML metadata and
Blender renders are not proof that the FreeCAD viewer restored them correctly.
Capture a genuine native viewport when useful. Verify frozen revisions and
unchanged print files with hashes when claiming they were preserved.

## 6. Monitor and hand off honestly

For an explicitly requested scheduled loop, keep one roughly 10-minute monitor
while actionable autonomous review work remains. Prefer completion notifications
over polling. Each tick checks recorded state before launching work, preventing
duplicate fixes or reviewers. Stop the schedule when the milestone is reached,
the task is blocked/cancelled, or only a physical print/test remains.

Track candidate hashes, assumptions, reviewer IDs/verdicts, findings, actual test
results, physical gates and schedule ID in session SQL. If unavailable, use
`.local/autonomous-cad-loop.json` only after ensuring `.local/` is ignored.
Reconstruct state from artifacts and review records on resume; do not invent
approvals or manufacture changes to keep a loop running.

Deliver the editable model, requested print files, parameters, verification
evidence and concise assembly notes. Keep a living status/decision log that
separates implemented geometry, estimates and unperformed physical checks.
State which revision is safe to print for the named milestone.

Require unpowered cold-fit before supervised powered testing. Preserve OEM cooler
mounting/preload and seals; compare real thermal performance against a suitable
baseline. Never turn nominal clearance or reviewer approval into an unattended-use
claim. If the file changed while open, tell the user to save edits separately and
reopen it rather than closing their window yourself.

Follow active authorization and signing rules for any separately requested Git
work. Distinguish an instruction restriction from an authentication failure, and
local artifacts from verified publication. Report a genuine blocker once.
