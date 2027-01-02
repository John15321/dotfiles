---
name: 3d-work
description: "Front-door skill for mechanical CAD, parametric modeling, FDM design-for-additive-manufacturing, print validation, FreeCAD handoff, and Bambu Studio slicing. Selects an agent-native modeling tool, then checks geometry, assembly, and the actual sliced toolpaths."
user-invocable: true
---

# 3D work

Design usable physical parts. Understand the requirements, preserve measured geometry, validate the model, check the manufacturing process, and deliver files that another person can identify, assemble, inspect, and revise.

## Workflow

For functional parts, use this sequence:

1. **Inspect:** read existing CAD, drawings, photos, hardware data, project conventions, and previous print evidence.
2. **Specify:** record purpose, critical dimensions, interfaces, loads, environment, material, process, and acceptance checks. Separate measured facts from estimates.
3. **Choose:** select the modeling engine based on required geometry and editability.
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
- Bambu Studio CLI, 3MF validation, OpenSCAD Customizer, and publishing: [references/slicer-and-publishing.md](references/slicer-and-publishing.md).
- CAD source refactoring: [de-slop](../de-slop/SKILL.md).

## Agent-native toolchain

Prefer tools that let the agent build, inspect, measure, validate, and export without repeated desktop-GUI interaction. Keep the final artifacts usable in FreeCAD and Bambu Studio.

| Tool | Best fit | Boundary |
|---|---|---|
| **build123d** | Default source for dimensioned mechanical parts and assemblies. Python parameters and OpenCascade B-rep geometry support repeatable edits and STEP interchange. | A successful build does not prove the shape meets its requirements. Measure the resulting solids. |
| **AgentCAD** | Optional CLI/MCP around build123d. Provides execution, structured results, previews, geometry metrics, validation, and diffs. | Keep the source scripts and CAD environment reproducible. |
| **CadQuery** | Alternative Python B-rep authoring for existing projects or workflows already built around CadQuery. It uses OpenCascade and supports STEP export. | Keep one canonical authoring engine per project. Do not mix build123d and CadQuery models without a clear interchange boundary. |
| **Sculta** | Fast headless concept modeling, mesh-first parts, boolean experiments, linting, inspection, previews, and dimensioned SVG drawings. | It is a polygon-mesh engine, not the canonical parametric B-rep source for precision design. STEP output may be faceted. Rebuild fit-critical geometry in build123d or FreeCAD. |
| **FreeCAD** | Engineering review and native editable handoff. Use a meaningful feature tree when users need to edit design intent in FreeCAD. | Imported STL is mesh geometry. Imported STEP can preserve solid geometry but does not restore the original feature history. |
| **Bambu Studio** | Final FDM slicing, presets, plate layout, supports, toolpath inspection, and printer-project 3MF handoff. | A geometry-only 3MF is not necessarily a configured or sliced Bambu Studio project. |
| **OpenSCAD** | Compact configurable constructive-solid-geometry models where a code-defined mesh is sufficient. | Use a B-rep CAD tool when analytic faces, stable mating references, or native feature history matter. |

For new dimensioned mechanical parts, prefer build123d as the source model, then export STEP for CAD review and STL/3MF for Bambu Studio. Keep existing CadQuery and FreeCAD projects in their native authoring tools. Use Sculta for quick mesh-first concepts and OpenSCAD when its simpler CSG model is sufficient.

### Toolchain rules

- Maintain one canonical source model. Generate STEP, STL, and 3MF from the same revision.
- Pin the CAD runtime and Python dependencies in a project environment, such as a `uv` project with a lockfile. Record tool versions used for exports and slicing.
- Use millimetres unless the source specifies otherwise. Declare units at imports and exports. Sculta defaults to metres, so set `units("mm")` or `--unit mm` for millimetre models.
- Declare the coordinate frame, origin, and up axis. Do not silently rotate or rescale measured vendor geometry.
- Keep generated files separate from authored source and tests. Parse machine-readable stdout separately from diagnostic stderr when the tool documents that contract.
- Confine CAD tools' file access to the project directory when supported, such as Sculta MCP's `--root`.
- Use official project distributions and current installation instructions. Sculta's maintainers specifically warn about unaffiliated lookalike sites.
- Use a headless FreeCAD process for geometry operations when practical. GUI view-provider checks need an isolated GUI/offscreen process.

## Engineering brief

### Purpose, loads, and environment

Identify what the part connects to, what it must do, and how it can fail. Record supports and load directions, including tension, compression, bending, torsion, clamp force, impact, vibration, and cyclic loading.

Record operating temperature, UV exposure, moisture, chemicals, abrasion, cleaning, and service life. Account for creep and heat softening under sustained load. Separate cosmetic, fit-critical, load-bearing, hot, electrical, and safety-related features.

State the process and constraints. FDM, resin printing, machining, and laser cutting impose different design limits.

### Measurements and uncertainty

Read available models, drawings, photos, hardware, and previous measurements before asking the user to repeat work.

Track critical values as measured, specified, inferred, or provisional. Trust dimensions the user identifies as accurate. Do not scale a perspective photo as if it were an orthographic drawing. A known reference dimension helps establish scale, but perspective distortion can still make other features unreliable.

For unmeasured hardware, request the dimensions that govern the interface: physical edge-to-edge sizes, hole centres, diameters, thicknesses, connector keep-outs, and protrusion heights. Use a printable measurement sheet when a diagram and coded callouts are clearer than chat questions.

Record units, coordinate frames, source provenance, and measurement uncertainty. Do not present an inferred connector, PCB, or internal feature as an exact replica.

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
- Reopen the Bambu Studio 3MF and verify objects, per-object settings, plate layout, filament assignments, and slicing result. Distinguish a project 3MF from a geometry-only 3MF.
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
- **Bambu Studio handoff:** provide a 3MF project with the intended parts and plate layout. When slicing is in scope, apply the actual machine, process, and filament presets, inspect the toolpaths, and deliver the verified sliced project. If it has not been sliced, call it a geometry project, not a sliced project.
- **Mesh interchange:** STL when useful for downstream mesh tools or as an intermediate to the slicer.
- **Review:** fresh renders, dimensioned drawing, and concise assembly notes or a measurement worksheet where useful.
- **Engineering record:** one manifest/BOM/ID table linking parts, fasteners, materials, revision, dimensions, and filenames, with validation results and outstanding physical gates.

State the candidate revision, units, coordinate frame, assumptions, material, print orientation, files produced, checks passed, physical tests performed, and work remaining.

Name the milestone when saying a design is ready. Readiness for a registration skeleton, an unpowered cold-fit, and supervised functional testing are different claims. CAD review is not certification for unattended operation.

## Community references

These projects informed the toolchain and workflow. Use their current documentation for installation and supported formats. Treat their benchmark results as project-specific claims.

- [Sculta](https://github.com/wrong-nebula/sculta) and its [agent skill](https://github.com/wrong-nebula/sculta/blob/main/skills/sculta/SKILL.md): mesh-first modeling, semantic selectors, CLI/MCP, inspection, linting, previews, and drawings.
- [AgentCAD](https://github.com/jdilla1277/agentcad): local CAD CLI/MCP around build123d with structured output, previews, measurements, validation, and diffs.
- [text-to-cad](https://github.com/earthtojake/text-to-cad): build123d guidance for named features, parameterization, geometry inspection, interference, assembly poses, and validation.
- [print3d-designer](https://github.com/gjaloyan/print3d-designer): reference measurement, silhouette comparison, real slicer presets, layer inspection, and print-cost reporting.
- [vibecad](https://github.com/JoeMattie/vibecad): a live preview/edit loop with surface selection, so a change can refer to a specific face.
- [awesome-cad-agent](https://github.com/mlightcad/awesome-cad-agent): a directory of CAD-agent tools, skills, kernels, and MCP servers.
- [FreeCAD startup and configuration](https://github.com/FreeCAD/FreeCAD-documentation/wiki/Start_up_and_Configuration) and the [Bambu Studio command-line guide](https://github.com/bambulab/BambuStudio/wiki/Command-Line-Usage): use the current application documentation for version-specific commands.
