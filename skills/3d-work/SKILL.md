---
name: 3d-work
description: "Front-door skill for 3D modeling, mechanical and parametric CAD (build123d, CadQuery, FreeCAD, OpenSCAD), FDM 3D printing and design for additive manufacturing, print validation, Blender rendering, Bambu Studio slicing, visual evolution reports, and 3D-platform publishing (MakerWorld, Printables). Checks geometry, assembly, and the actual sliced toolpaths, and routes to autonomous-cad-loop for multi-specialist review loops."
user-invocable: true
---

# 3D work

Design usable physical parts. Understand the requirements, preserve measured geometry, validate the model, check the manufacturing process, and deliver files that another person can identify, assemble, inspect, and revise.

## Workflow

For functional parts, use this sequence:

1. **Inspect:** read existing CAD, drawings, photos, hardware data, project conventions, and previous print evidence.
2. **Specify:** record purpose, critical dimensions, interfaces, loads, environment, material, process, and acceptance checks. Separate measured facts from estimates.
3. **Choose:** select the modeling engine with the [toolchain reference](references/toolchain.md#choose-the-engine).
4. **Build:** create a parameterized source model with named dimensions, datums, and features.
5. **Validate:** check dimensions, geometry, clearances, assembly states, and visual details.
6. **Slice:** use the intended machine, process, and filament presets. Inspect the sliced toolpaths.
7. **Hand off:** provide the editable source, requested CAD and print files, revision, assumptions, assembly notes, and outstanding checks.

Skip checks that do not apply to a visual-only model. Do not skip fit, orientation, or toolpath checks for a functional part.

## Skill routing

Load linked material only when the task needs it:

- FDM design patterns, warping, self-documenting parts, skeletons, fit coupons, and printable measurement sheets: [references/dfam-and-prototyping.md](references/dfam-and-prototyping.md).
- Git-based revision history, preview galleries, and multi-part packaging: [references/versioning-and-reports.md](references/versioning-and-reports.md).
- Substantive assemblies, enclosures around measured hardware, or multi-reviewer design loops: [autonomous-cad-loop](../autonomous-cad-loop/SKILL.md) and its [specialist briefs](../autonomous-cad-loop/references/specialists.md).
- Modeling engine selection, agent-native CAD tools, units, and file formats: [references/toolchain.md](references/toolchain.md).
- Bambu Studio CLI, 3MF validation, OpenSCAD Customizer, and publishing: [references/slicer-and-publishing.md](references/slicer-and-publishing.md).
- CAD source refactoring: [de-slop](../de-slop/SKILL.md).

## Engineering brief

### Purpose, loads, and environment

Identify what the part connects to, what it must do, and how it can fail. Record supports and load directions, including tension, compression, bending, torsion, clamp force, impact, vibration, and cyclic loading.

Record operating temperature, UV exposure, moisture, chemicals, abrasion, cleaning, and service life. Account for creep and heat softening under sustained load. Separate cosmetic, fit-critical, load-bearing, hot, electrical, and safety-related features.

State the process and constraints. FDM, resin printing, machining, and laser cutting impose different design limits.

### Measurements and uncertainty

Read available models, drawings, photos, hardware, and previous measurements before asking the user to repeat work.

Track critical values as measured, specified, inferred, or provisional. Trust dimensions the user identifies as accurate. Do not scale a perspective photo as if it were an orthographic drawing. A known reference dimension helps establish scale, but perspective distortion can still make other features unreliable.

Before printing a full part that mates with real hardware, measure every dimension the fit depends on, or print only a coupon. List each provisional interface and unanswered hardware question in the handoff's physical gates. Passing tests and reviews do not validate an assumed dimension, because they check the model against its own assumptions.

For unmeasured hardware, request the dimensions that govern the interface: physical edge-to-edge sizes, hole centres, diameters, thicknesses, connector keep-outs, and protrusion heights. Use a printable measurement sheet when a diagram and coded callouts are clearer than chat questions.

Record units, coordinate frames, source provenance, and measurement uncertainty. Keep raw readings verbatim, separate from their interpretation, and record both contact points of each reading. Do not present an inferred connector, PCB, or internal feature as an exact replica.

### Hardware and interfaces

Identify real screws, nuts, washers, inserts, magnets, bearings, springs, cables, and purchased components. Use part numbers or measured dimensions where fit matters.

A thread designation does not define a heat-set insert's knurled outside diameter, length, flange, or recommended hole. Obtain the manufacturer's drawing or measure the insert before fixing its pocket.

For each mating interface, state the intended fit: clearance, transition, press, sliding, snap, or deliberate interference. Name the locating datums and assembly direction.

Check the complete fastener stack: head and washer, clearance hole, insert engagement, blind-hole floor, screw-tip travel, tool access, and nearby component clearance. Keep purchased hardware as separate reference geometry so it cannot accidentally enter the printable mesh.

## Mechanical design

Use these as design prompts. Their suitability depends on geometry, material, loads, and process.

### Loads and structure

- Trace the load path before optimizing support use or appearance. FDM is anisotropic: inter-layer bonds are usually weaker than material within a layer. Where practical, orient the part so principal tensile and bending stresses lie within layer planes, then check bead direction and local geometry around loaded features.
- Place ribs and gussets where they carry load. Tie thin walls and ribs into a perimeter or neighbouring structure. Avoid isolated slender fingers and long cantilevers in handling, clamping, or impact paths.
- Use fillets and gradual section changes to reduce stress concentrations where they do not compromise mating datums or printability.
- Check buckling and creep as well as immediate breakage. For sustained clamp or bending loads, spread bearing area and consider metal hardware or compression limiters.
- Keep screw and clamp loads out of PCBs, thin covers, pipes, fins, and other delicate components. Use shoulders, washers, spacers, and hard stops to define the compression path.
- A clean intersection check does not prove strength or thermal safety. Use calculations, material data, and physical tests when the failure consequence warrants them.

### Location and assembly

- Use datums to constrain parts predictably. A 3-2-1 scheme uses a primary plane, secondary edge or axis, and tertiary stop. A round pin plus a relieved or slotted pin can locate rotation without over-constraining shrinkage.
- Use asymmetric pins, bosses, slots, or keys to prevent incorrect assembly orientation when misassembly matters.
- Check screwdriver approach, finger clearance, connector insertion, cable bend radius, assembly order, and removal access. A fastener that cannot be reached is not a usable fastener.
- Design for service with accessible fasteners, replaceable wear parts, removable covers, and clear cable paths.
- Limit screw lengths and head types where possible. Map fastener IDs to their physical locations.
- Check moving assemblies at relevant end stops and intermediate poses. Calculate tolerance stacks where several mating features can accumulate variation.

### Heat, airflow, and electronics

Preserve existing cooling hardware, spring preload, seals, and intended airflow unless their redesign is in scope. Trace intake, exhaust, recirculation, grille restriction, fan clearance, and hot-air paths. Opening-area arithmetic is a restriction indicator, not CFD or a thermal-performance prediction.

Keep plastic clear of hot surfaces based on the actual material and measured operating conditions. Give cables strain relief, bend-radius allowance, connector access, and protection from sharp edges or moving parts. Verify component heights, ports, switches, and keep-outs against measurements or authoritative board data.

## FDM design

FDM design trades strength, accuracy, surface finish, support removal, bed adhesion, print time, and material use. Inspect the actual slice for the chosen nozzle, layer height, material, and presets. See the DfAM reference for specific geometry patterns and prototyping procedures.

### Orientation and support

Choose orientation using load path, critical dimensions, visible surfaces, first-layer contact, and support access together. Prefer self-supporting slopes, chamfers, teardrops, or split geometry over support trapped in inaccessible cavities.

Check bridge spans, unsupported starts, horizontal holes, and thin islands in the slicer. A watertight mesh can still contain geometry that cannot be printed as intended.

### Fits, holes, and walls

- Do not assume a universal FDM clearance. It depends on the machine, calibration, filament, orientation, feature size, cooling, and slicer compensation. Make critical clearances parameters and validate them with coupons printed using the final settings.
- Test actual screws, inserts, bearings, magnets, and mating parts. Printed holes may be undersized or non-circular. For precision, consider drilling/reaming or a post-machining allowance.
- Match wall thickness to nozzle line width and perimeter count. Inspect thin features in the slice preview.
- Check snap-fit strain, flexure length, root radius, layer direction, and material fatigue. Do not reuse generic snap-fit dimensions without testing the actual filament and orientation.
- Add a bottom chamfer where elephant's foot would interfere with a mating edge. Preserve a flat first-layer footprint.

### Bed use and warping

Validate the oriented export against usable bed limits, including purge, brim/skirt, and printer exclusion zones. Check tessellated minimum Z and first-layer contact after export.

For large or warp-prone parts, account for chamber temperature, cooling, fan direction, sharp corners, bed edges, brim geometry, and removal temperature. Read actual slicer fan commands when start G-code can override filament settings. Diagnose failed prints from the part and change controlled variables; see the DfAM reference for the detailed procedure.

### Multi-material and fine details

Check that text, holes, inlays, and narrow gaps survive the selected nozzle and layer height. If a feature has no toolpath, it will not appear in the print.

Estimate colour changes, purge waste, print time, filament use, support, and post-processing before choosing a multicolour design. Rendered colour is not proof that the sliced layers cover the underlying material.

## Self-documenting parts

Consider the information a person will need when assembling or servicing the part. Printed labels, arrows, and IDs often add little print cost and can prevent repeated mistakes.

Mark a hole's purpose (for example, `M3 INSERT` or `M3 THRU`), cable or airflow direction, part orientation, revision, and fastener location. Use one ID scheme across the part, CAD model, drawing, BOM, and assembly notes. Put markings on hidden faces when the exterior should stay clean.

Check text and arrows against wall thickness, fit faces, seals, insert pockets, and the selected print resolution. Make labels parametric to the host face and confirm they survive geometry validation and produce a toolpath. Use a keyed interface as well as a label when incorrect assembly could cause damage. The DfAM reference has the detailed ID and text-placement conventions.

## Parametric modeling and iteration

- Put user-adjustable dimensions in a parameter block or configuration object. Derive related dimensions instead of repeating literals.
- Give parts, features, datums, holes, joints, and assembly states semantic names. Avoid relying on raw face and edge indices across topology edits.
- Preserve source sketches, measured hole centres, reference geometry, and component coordinate systems. Test placements in the global frame after local changes.
- Define output names in one manifest used by exporters, renderers, bundlers, and tests. Record units, coordinate frame, revision, tool versions, material, process, and measured-versus-estimated status.
- Freeze a revision once it is printed or physically tested. Use commits and tags for history; keep compact renders, validation reports, and per-part changelogs as review artifacts.
- Exclude helper geometry, sketches, scale figures, and purchased hardware from print exports.

## Cheap physical iteration

Use the smallest print that can answer the next physical question. A registration skeleton checks component locations; an envelope skeleton checks clearances and assembly space; a fit coupon checks one interface such as an insert, hole, snap-fit, seam, gasket, or port stack.

Keep each test tied to the exact CAD revision and state what it validates. A coupon does not prove that a large part will resist warping or that a loaded or heated assembly is safe. Follow the DfAM reference for staged skeleton/coupon workflows and measurement sheets.

## Verification

A check that did not run, timed out, or measured the wrong revision is not a pass. A screenshot demonstrates appearance, not dimensional correctness.

### Geometry and dimensions

- Assert critical dimensions from the source model or a check that rebuilds the exact revision. Check bounding boxes, hole centres and diameters, wall thicknesses, volume, solid count, and units.
- Check solid validity, closed shells, free edges, disconnected islands, self-intersections, reversed solids, and zero-thickness features where the engine exposes them.
- Measure positive clearance where a gap is required. Zero overlap does not prove positive clearance.
- Name intentional interference pairs and explain the fit. Do not blanket-exempt collisions.
- Check moving assemblies at the relevant poses and end stops. State which poses or paths were not tested.
- Reopen exports and compare units, bounds, part count, orientation, and geometry against the source.

### Visual and reference checks

Render top, front, side, and isometric views when shape or placement matters. Inspect them after substantive edits.

For image-based reconstruction, establish scale from a known reference and compare orthographic silhouettes view by view. Inspect each part, moving groups, joint limits, and the assembled model from multiple directions. Use CAD measurements for dimensions that the kernel can measure.

When FreeCAD appearance or visibility matters, reopen the saved document and inspect the actual view providers. A pre-save viewport or XML metadata alone is insufficient.

### Slicer and toolpath checks

- Slice the final export with the intended machine, process, and filament presets.
- Review every plate for orientation, bed exclusions, first-layer contact, brim fit, supports, unsupported starts, bridges, thin walls, small holes, and missing features.
- Inspect layer previews or generated G-code to confirm critical features have toolpaths. Look for unexplained gaps, trapped support, and flow demand above the nozzle/material capability.
- Reopen the Bambu Studio 3MF and verify objects, per-object settings, plate layout, filament assignments, and slicing result.
- Keep slicer output in a build directory. When packaging 3MFs programmatically, verify metadata and referenced thumbnails.
- Prefer correcting avoidable unsupported geometry in CAD over adding a vague instruction to use supports.
- Static G-code inspection is permitted for validation. Do not upload, start, pause, or control a physical print unless the user explicitly requests it.

### Evidence and physical gates

Test critical validators against a deliberately defective example when practical. Report failed, timed-out, or inconclusive checks as blocked, not passed.

Separate CAD validation, slicer validation, and physical validation. State the revision, material assumptions, machine profile, poses, and tests covered. Do not infer strength, thermal safety, fatigue life, or long-term reliability from geometry checks alone.

## Specialist review

For substantive functional parts or multi-part assemblies, use the independent FDM, CAD, and mechanical/thermal reviews defined in [autonomous-cad-loop](../autonomous-cad-loop/SKILL.md). Give reviewers the same frozen revision, source and parameter paths, measured/estimated boundary, intended test milestone, and evidence. Keep reviews read-only; reproduce findings before changing the model.

Do not claim independent review when only one reviewer was available. For small cosmetic edits, run targeted checks instead of a full review loop.

## Deliverables

For functional FDM designs, make the handoff usable in both FreeCAD and Bambu Studio:

- **Editable source:** the original CAD project or build123d/CadQuery source with named parameters and build instructions.
- **FreeCAD handoff:** provide an `.FCStd` document with a native feature tree when feasible. Otherwise provide STEP that opens in FreeCAD. A saved `.FCStd` containing an imported STEP is a review document, not a restored parametric history; label it accurately and verify it reopens.
- **CAD interchange:** STEP for solid geometry.
- **Bambu Studio handoff:** provide a 3MF project with the intended parts and plate layout. When slicing is in scope, apply the actual machine, process, and filament presets, inspect the toolpaths, and deliver the verified sliced project. Label every 3MF as geometry-only (meshes without print settings), configured but unsliced (presets and plates, no toolpaths), or sliced.
- **Mesh interchange:** STL when useful for downstream mesh tools or as an intermediate to the slicer.
- **Review:** fresh renders, dimensioned drawing, and concise assembly notes or a measurement worksheet where useful.
- **Engineering record:** one manifest/BOM/ID table linking parts, fasteners, materials, revision, dimensions, and filenames, with validation results and outstanding physical gates.

State the candidate revision, units, coordinate frame, assumptions, material, print orientation, files produced, checks passed, physical tests performed, and work remaining.

Name the milestone when saying a design is ready. Readiness for a registration skeleton, an unpowered cold-fit, and supervised functional testing are different claims. CAD review is not certification for unattended operation.

## Publishing and release hygiene

- Use generic, descriptive public filenames (for example, `<part>_4x_plate.3mf`, `<part>.step`, or `<part>.FCStd`). Avoid internal codenames, platform names, or printer-specific tags unless the artifact is genuinely hardware-specific.
- When promoting a redesign, remove superseded generated files from the working tree. Remove old public releases or tags only when the user has authorized that cleanup.
- Keep MakerWorld, Printables, and store copy user-focused: explain what the part solves, the core mechanical idea, and the critical print, usage, and safety constraints, such as print orientation and filament choice. Follow the platform limits and licensing guidance in [references/slicer-and-publishing.md](references/slicer-and-publishing.md).
- Before publishing, run applicable deliverable checks: watertightness, print orientation and bounds, sliced 3MF integrity, OpenSCAD Customizer syntax, generated/download links, and image EXIF/GPS metadata.
