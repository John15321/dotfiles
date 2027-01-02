---
name: 3d-work
description: "Front-door skill for mechanical CAD, parametric modeling, FDM design-for-additive-manufacturing, print validation, FreeCAD handoff, Bambu Studio slicing, and releasing printable models. Chooses an agent-native modeling engine, then verifies geometry, assembly, manufacturability, and the actual sliced toolpaths before delivery."
user-invocable: true
---

# 3D work

Design usable physical parts, not just plausible-looking geometry. Treat CAD as an engineering workflow: understand the job, model the constraints, verify the model, verify how it will be manufactured, and hand over artifacts that another person can identify, assemble, inspect, and revise.

## Operating loop

Use this sequence for substantive work:

1. **Inspect** existing CAD, drawings, photos, hardware, project conventions, and prior print evidence before changing anything.
2. **Specify** the purpose, critical dimensions, interfaces, loads, environment, material, manufacturing process, and acceptance checks. Separate measured facts from estimates.
3. **Choose the modeling engine** based on the geometry and required fidelity. Do not force every task through one tool.
4. **Build parametrically** from named dimensions, datums, and reusable features. Preserve the source model; do not make an exported mesh the only source of truth when the part needs engineering edits.
5. **Validate geometry and mechanics** with numerical checks and targeted views. A successful script or attractive render is not proof of fit or strength.
6. **Validate manufacturing** in the actual slicer with the intended machine, process, and filament presets. Inspect the sliced result, not only the unsliced mesh.
7. **Deliver and document** the editable source, requested CAD and print files, revision, assumptions, assembly notes, and what remains unverified.

For a simple visual model, skip checks that genuinely do not apply and say so. For functional parts, do not skip dimensional, fit, orientation, or sliced-toolpath checks merely to save time.

## Skill routing

Load linked skills and references only when the task needs them:

- Mechanical DfAM patterns, warping and bed placement relative to fans, self-documenting parts, skeleton/coupon prototyping, or printable PDF measurement sheets: read [references/dfam-and-prototyping.md](references/dfam-and-prototyping.md).
- Git-tagged single-workspace versioning, interactive multi-revision HTML preview galleries, or multi-part CAD packaging: read [references/versioning-and-reports.md](references/versioning-and-reports.md).
- Substantive multi-part assemblies, enclosures around measured hardware, or autonomous specialist review loops: follow [autonomous-cad-loop](../autonomous-cad-loop/SKILL.md) and its [specialist briefs](../autonomous-cad-loop/references/specialists.md).
- Bambu Studio CLI slicing, MakerWorld `.3mf` validation, OpenSCAD Customizer syntax, or MakerWorld/Printables/GitHub publishing: read [references/slicer-and-publishing.md](references/slicer-and-publishing.md).
- Refactoring or simplifying CAD-as-code repositories: follow [de-slop](../de-slop/SKILL.md).

## Agent-native toolchain

Prefer tools that let the agent create, inspect, measure, validate, and export a model without repeatedly driving a desktop GUI. Keep the final artifacts compatible with the applications the user will inspect and use.

| Tool | Use it for | Do not assume |
|---|---|---|
| **build123d** | Default authoring engine for dimensioned mechanical parts and assemblies. Python source, named parameters, and OpenCascade B-rep geometry make it suitable for repeatable edits and STEP interchange. | A script that runs successfully has not necessarily produced the intended geometry. Measure and validate the resulting solids. |
| **AgentCAD** | Optional CLI/MCP wrapper around build123d. Useful when structured command output, execution, rendering, geometry metrics, validation, diffs, and browser previews make the agent loop easier. | It is an adapter, not a reason to make the CAD runtime unpinned or opaque. Keep the source scripts and environment reproducible. |
| **Sculta** | Fast headless concept modeling, mesh-native parts, quick boolean experiments, linting, inspection, dimensioned SVG drawings, and zero-GPU previews. Its CLI/MCP and agent skill are designed for agent use. | Sculta is a polygon-mesh modeling engine, not the canonical parametric B-rep source for precision mechanical design. A STEP export can be faceted or derived from mesh topology. For critical fits, threads, mating faces, and later feature edits, rebuild or author the final part in build123d or FreeCAD and validate the STEP. |
| **FreeCAD** | Human-facing engineering review and native editable handoff. Use a real feature tree/PartDesign model when users need to change design intent in FreeCAD. Use Python macros or FreeCADCmd for repeatable automation where available. | An imported STL is a mesh, not a parametric CAD model. An imported STEP may preserve solid geometry but does not recreate the original feature history. Do not call either a native parametric model. |
| **Bambu Studio** | Final FDM slicing, machine/process/filament preset application, plate arrangement, support review, toolpath inspection, and printer-project `.3mf` handoff. Use its CLI for repeatable slicing where supported, then inspect the resulting project. | A geometry-only `.3mf` is not automatically a configured, sliced Bambu Studio project. Do not infer the final toolpath from the CAD viewport or the STL. |
| **OpenSCAD** | Compact constructive-solid-geometry models, configurable parts, and workflows where a code-defined mesh is sufficient. | It is not a substitute for an exact B-rep workflow when the task needs analytic faces, stable mating references, or native FreeCAD feature history. |
| **Blender** | Optional visualization, presentation, or mesh cleanup when those tasks are explicitly useful. | It is not the dimensional source of truth for mechanical CAD. |

### Recommended routing

- **Dimensioned functional part, bracket, fixture, enclosure, or assembly:** build123d as the source model; use AgentCAD if its CLI/MCP workflow is already available and useful. Export STEP for CAD interchange and STL/3MF for printing.
- **Quick concept, mesh-first shape, or fast alternative geometry:** Sculta can create and inspect the first candidate. If the concept becomes a dimensionally critical mechanical design, author the canonical version in build123d or FreeCAD rather than trusting a mesh-to-STEP conversion.
- **Existing FreeCAD project:** preserve and edit its native model unless there is a clear reason to migrate. Do not casually round-trip it through a mesh engine.
- **Simple configurable geometry:** OpenSCAD may be the shortest and clearest implementation. Keep the source and verify the exported mesh.
- **Final print preparation:** use Bambu Studio with the actual machine, process, and filament profiles. If CLI slicing is unavailable or inconclusive, use the GUI and report that manual gate.

### Toolchain discipline

- Keep one canonical source model and derive all exports from the same revision. Do not independently edit the STEP, STL, and 3MF until they drift.
- Pin the CAD runtime and Python dependencies in a project environment (for example, `uv` with a lockfile). Record tool versions used for the final export and slice.
- Use millimetres for mechanical parts unless the source contract says otherwise. Declare units explicitly at imports and exports. Sculta defaults to metres, so set `units("mm")` or `--unit mm` before modeling millimetre dimensions.
- Declare the coordinate frame: which axis is up, where the origin is, and what faces/directions define the part. Do not silently rotate or rescale vendor geometry.
- Keep generated files in a build/output directory, separate from authored source and tests. Parse machine-readable stdout separately from human-readable stderr when a tool documents that contract.
- Treat external tool output as untrusted until validated. Confine tool file access to the project directory when supported (for example, Sculta MCP's `--root`).
- Install Sculta only from its official GitHub repository or npm package, as its maintainers warn about unaffiliated lookalike sites. Read its current installation instructions instead of copying an old command blindly.
- Use the Bambu Studio CLI for slicing, not as a substitute for opening and inspecting the resulting project. Its official command-line guide documents slicing existing 3MF projects and meshes with explicit machine/process/filament settings.
- A FreeCAD headless run may lack GUI-only modules. Decide whether a check needs the Part/geometry API or the GUI/view-provider API, and use an isolated GUI/offscreen process for the latter.

## Establish the engineering brief

Before modeling a functional part, identify the facts that change the design. Ask a small, grouped set of questions only when needed; otherwise proceed with clearly labelled assumptions.

### Purpose, loads, and environment

- What must the part do, what must it connect to, and what would failure look like?
- Identify load directions and types: tension, compression, bending, torsion, clamp force, impact, vibration, cyclic loading, or a combination. Record where the part is supported and where forces enter and leave.
- Identify operating temperature, sunlight/UV, moisture, chemicals, abrasion, cleaning, and expected service life. Material choice must account for creep and heat softening under sustained load, not only a catalogue tensile-strength number.
- Distinguish cosmetic, non-critical, fit-critical, load-bearing, hot, electrical, and safety-related features. Do not treat all dimensions as equally important.
- State the process and constraints: FDM, resin, machining, laser cutting, or a combination. A design optimized for one process may be unsuitable for another.

### Measurements and uncertainty

- Read the available native model, drawing, photograph, hardware, and previous measurements before asking the user to repeat work.
- Maintain a compact table of **measured**, **specified**, **inferred**, and **provisional** values. Label assumptions in the model and make them easy to change.
- Trust dimensions the user identifies as accurate. Never scale a perspective photo as though it were an orthographic drawing. A photo needs a known reference dimension in the same plane, and perspective distortion may still make some features unreliable.
- For unmeasured hardware, request the dimensions that govern the interface: physical edge-to-edge sizes, hole centres, diameters, thicknesses, connector keep-outs, and protrusion heights. A printable measurement sheet is often better than a long chat questionnaire; see the DfAM reference.
- Record units, coordinate frames, source provenance, and measurement uncertainty. Do not describe an inferred connector, PCB, or internal feature as an exact replica.

### Hardware and interfaces

- Identify real screws, nuts, washers, inserts, magnets, bearings, springs, cables, and purchased components. Use their actual part numbers or measured dimensions where fit matters.
- A thread designation does not determine a heat-set insert's knurled outside diameter, length, flange, or recommended hole. Measure or obtain the exact manufacturer's drawing before freezing the pocket.
- For every mating interface, write down the intended fit: clearance, transition, press, sliding, snap, or deliberate interference. Record the surfaces/datums that locate it and the direction in which it assembles.
- Check the complete fastener stack: head and washer, clearance hole, insert entry and engagement, blind-hole floor, screw-tip travel, tool access, and clearance to adjacent components.
- Keep purchased hardware out of the printable mesh unless the user explicitly wants a combined visualization. Model metal hardware as separate reference components so it cannot accidentally be sliced as plastic.

## Mechanical design patterns worth considering

These are prompts for engineering judgement, not universal rules. Apply them when the geometry, material, load, and process support them.

### Load paths and structural geometry

1. **Orient for strength before support minimization.** FDM parts are anisotropic. Layers and inter-layer bonds make strength direction-dependent. Trace the load path and orient continuous XY extrusion loops along the primary tensile/bending path where practical. Do not accept an upright or angled part solely because it needs fewer supports if the layer seams then cross a loaded arm, hook, tab, or boss.
2. **Use ribs and gussets before making everything solid.** Place material where it carries load. Tie thin walls and ribs into a perimeter or neighbouring structure; avoid isolated slender fingers and long unbridged cantilevers in handling, clamping, or impact paths. A continuous rim, gusset, or closed flex window can share load across features.
3. **Soften stress concentrations deliberately.** Sharp internal corners, abrupt section changes, and thin-to-thick transitions can concentrate stress. Use fillets or gradual transitions where they fit the print orientation and do not damage a mating datum or make the feature unprintable.
4. **Check buckling and creep, not only immediate breakage.** Tall thin columns can buckle; plastic under sustained clamp or bending load can creep and relax. For long-term loads, design a conservative load path, spread bearing area, use metal hardware or compression limiters where appropriate, and require a physical test when failure matters.
5. **Keep the screw load out of fragile neighbours.** Do not let a screw, insert, or clamp distort a PCB, thin cover, pipe, fin, or other delicate component. Use shoulders, washers, spacers, and hard stops to define the compression path.
6. **Do not infer safety from a clean CAD intersection check.** A design with zero overlap may still have too little clearance, inadequate wall thickness, a dangerous stress concentration, or unsafe temperature. Check the actual load, material, assembly, and test evidence.

### Locating, mating, and assembly

1. **Use datums rather than eyeballing alignment.** A practical 3-2-1 location scheme uses a primary plane, a secondary edge/axis, and a tertiary stop to constrain the part predictably. For board or lid registration, a round pin plus a slotted/relieved pin can locate rotation without over-constraining shrinkage.
2. **Make assembly orientation unambiguous (poka-yoke).** Break symmetry with an offset pin, unequal boss, D-shaped feature, keyed slot, or different connector geometry so the wrong orientation is physically difficult or impossible. Do not rely only on a warning in the instructions.
3. **Design for tool access and real hands.** Check screwdriver approach, finger clearance, connector insertion, cable bend radius, and the order in which parts can be assembled and removed. A screw that exists in CAD but cannot be reached is not a usable fastener.
4. **Design for service.** Prefer accessible fasteners, replaceable wear parts, removable covers, and clear cable paths. Avoid trapping a serviceable component behind a permanently bonded shell unless that is an intentional requirement.
5. **Limit fastener variety.** Reuse a small number of screw lengths and head types where possible. Label fasteners and their locations in CAD and the assembly documentation.
6. **Check interfaces at more than one state.** Mechanisms and moving assemblies need clearance/interference checks at the relevant end stops and intermediate poses, not only in the default assembled position.
7. **Treat tolerances as a stack.** Check how manufacturing variation in each mating feature adds up across the assembly. A nominally correct pin, hole, lid, gasket, and insert can still bind when their worst-case variations accumulate.

### Heat, airflow, cables, and electronics

- Preserve existing cooling hardware, spring preload, seals, and intended airflow unless redesigning those systems is explicitly in scope.
- Trace intake, exhaust, recirculation, grille restriction, fan clearance, and the path of hot air. Do not call an opening-area calculation CFD or a thermal-performance prediction.
- Keep plastic clear of hot surfaces by a margin appropriate to the actual material and measured operating conditions. Nominal CAD clearance alone does not establish a safe loaded-service temperature.
- Give cables and connectors a route with strain relief, bend-radius allowance, insertion/removal access, and protection from sharp edges or moving parts.
- Keep electronics visually and geometrically distinct from printable plastic. Verify real component heights, ports, switches, and keep-out zones against measurements or authoritative board data.

## FDM design-for-additive-manufacturing

FDM design is a compromise between strength, dimensional accuracy, surface quality, support removal, bed adhesion, print time, and material use. Inspect the actual sliced result for the chosen nozzle, layer height, material, and presets; avoid turning a rule of thumb into a universal numeric constant.

### Orientation, overhangs, and support

- Choose orientation from the load path, critical dimensions, visible surfaces, first-layer contact, and support accessibility together.
- Prefer self-supporting slopes, chamfers, teardrops, or split geometry over supports trapped inside inaccessible cavities. Check the actual bridge spans and unsupported starts in the sliced toolpath.
- Orient holes and slots for the required accuracy and support removal. Vertical holes are often more dimensionally predictable than horizontal holes; horizontal holes may need a roof/teardrop, a designed bridge, or post-processing.
- Avoid long unsupported ceilings and thin islands that begin in mid-air. A mesh can be watertight and still contain unprintable starts.
- Where appropriate, use sequential bridge steps in downward-facing counterbores, or sacrificial one-layer membranes for optional openings, rather than leaving support trapped in a blind feature.
- When a split shell improves print orientation or access, add positive alignment features and a seam that can be assembled, sealed, and fastened reliably.

### Fit, holes, walls, and fasteners

- Do not assume a universal FDM clearance. Fit depends on the machine, calibration, filament, orientation, feature size, cooling, and slicer compensation. Make critical clearances named parameters and print a small fit/tolerance coupon using the same settings as the final part.
- Add a hole/shaft tolerance ladder when several fits are unknown. Test the actual screw, insert, bearing, magnet, or mating part rather than relying on nominal catalogue dimensions alone.
- Printed holes can come out undersized or non-circular. For precision holes, consider a smaller pilot plus drilling/reaming, a nut/insert, or an orientation that improves circularity. Keep any post-machining allowance explicit.
- Make wall thickness compatible with the nozzle line width and intended perimeter count. Very thin walls may vanish, merge, or be reduced to a single weak line; inspect the slice preview.
- Avoid thin bosses with a large insert bore. Maintain enough material around and below the insert, and verify the real insert size. A separate compression sleeve or thicker base may be better than a fragile neck.
- Crush ribs can help accommodate press-fit variation in a bore, but they must be sized and oriented so they deform locally instead of splitting the surrounding wall.
- Add a small bottom chamfer where elephant's foot would interfere with a mating edge. Do not put a fillet on a bed-contact face if it removes the required flat first-layer footprint.
- Check snap-fit strain, flexure length, root radius, layer direction, and material fatigue. Do not apply a generic snap-fit dimension without testing the actual filament and print orientation.

### Warping, adhesion, and bed use

- Validate the oriented export against the usable bed, not only the nominal plate dimensions. Include purge, brim/skirt, wrapping-detection, and other printer exclusion zones.
- Check tessellated minimum Z and first-layer contact after export and orientation; native CAD bounds alone are not enough.
- For large or warp-prone parts, account for chamber temperature, cooling, fan direction, sharp corners, bed edges, brim geometry, and when the part is removed from the plate. Read actual slicer fan commands if start G-code can override filament settings.
- Round sharp outside corners where possible, avoid abrupt thick sections near corners, and consider local mouse ears where a full brim would foul a slot or interface.
- Diagnose failed prints from the part itself. Compare wall heights at lifted and non-lifted corners to distinguish lift during printing from later deformation, then change one controlled set of variables and record the result.

### Multi-material and fine details

- Check that small text, holes, thin colour inlays, and narrow gaps survive the selected nozzle and layer height. If a detail has no toolpath, it does not exist in the print.
- Count colour changes and purge waste before choosing a multicolour design. Put colour transitions on broad, accessible layers when possible.
- For contrasting inlays, check minimum skin thickness and whether the lighter colour fully covers the darker body. Rendered colour alone is not proof of layer coverage.
- Keep material changes and their consequences visible in the estimate: print time, filament use, purge, support, and post-processing.

## Self-documenting parts and poka-yoke

Treat physical labels as part of the design, not as documentation added after the model is finished. A few lines of text or a small arrow can save repeated assembly mistakes, measurement work, and support questions at almost no additional print cost.

Useful markings include:

- **Feature purpose:** `M3 INSERT`, `M3 THRU`, `USB-C`, `RESET`, `CABLE OUT`, or a short phrase identifying what a hole, recess, slot, or opening is for.
- **Part and hardware IDs:** unique part IDs, fastener IDs, insert/nut locations, and connector/holder IDs that map to one assembly table or BOM.
- **Orientation:** `TOP`, `FRONT`, `L/R`, flow arrows, insertion direction, cable direction, and datum marks.
- **Revision and material:** a revision code and, where useful, a material/process note on an interior or hidden face.
- **Service information:** screw length, tool size, assembly order, or a warning not to use a feature as a lifting/clamping point.

Rules:

1. Put labels on interior/hidden faces when the visible exterior should stay clean. Make them visible to the person assembling or servicing the part.
2. Use a stable naming scheme and a single lookup table. For example, `P##` for parts, `S##` for screws/inserts, and `H##` for holes, holders, clips, and openings. The ID in the printed part must match the CAD feature, BOM, drawing, and assembly notes.
3. Use raised or debossed text according to the face and process. For FDM, a deboss of roughly two layers can be a useful starting point, not a universal minimum; verify legibility with the real nozzle, layer height, font, and slicer.
4. Add arrows that point to the exact feature, not merely into its general vicinity. Distinguish direction-of-insertion arrows from airflow or cable-route arrows.
5. Keep text, arrows, and revision stamps away from bearing surfaces, seals, fit faces, thin walls, and heat-set insert pockets. Bind their Z position to the host face so thickness changes do not leave trapped internal voids.
6. Run the same geometry validity and single-solid/single-shell checks after adding text and arrows. Check that the labels survive fit-coupon cropping and produce a toolpath.
7. If the exterior is user-visible, use discreet marks or a separate printed legend rather than cluttering the functional surface.

A printed instruction should reduce the number of decisions a person has to make at assembly time. Prefer a keyed interface plus a short label over a label alone when misassembly would cause damage.

## Parametric CAD and project hygiene

- Put all user-adjustable dimensions in a clearly named parameter block or configuration object. Derive related dimensions from those parameters instead of repeating numeric literals throughout the model.
- Give parts, features, datums, holes, joints, and assembly states meaningful names. Stable semantic names are easier to inspect and review than raw face/edge indices, which can change after topology edits.
- Preserve source sketches, measured hole centres, reference geometry, and component coordinate systems. Apply corrections in the correct local/global frame and test the resulting placement.
- Keep one canonical generator per part. Exported meshes and STEP files are products of that source, not a second hand-maintained model.
- Own deliverable filenames in one manifest/config imported by exporters, renderers, bundlers, and tests. Do not scatter filename literals across scripts and docs.
- Store units, coordinate frame, model revision, tool versions, material, target process, and assumptions in a small machine-readable manifest. Include measured-versus-estimated status for critical dimensions.
- Freeze a revision once it is printed or physically tested. Iterate in a new revision so feedback maps to an identifiable source and export.
- Prefer Git commits and tags for revision history over copying the full CAD and mesh tree into `v1/`, `v2/`, and `v3/` folders. Keep compact renders, validation reports, and per-part changelogs as review artifacts.
- When a design is multi-part, preserve part identity in the assembly and exports. Check that non-printable helpers, sketches, scale figures, and purchased hardware do not leak into print files.

## Cheap physical iteration

Do not print a full enclosure or large part just to discover that two holes are misaligned.

1. **Registration skeleton:** print connected rails, datum pads, tapered pins, and the minimum mounting points needed to establish component position. This validates registration, not the complete enclosure or every port.
2. **Envelope skeleton:** use a hollow/open frame that retains the relevant bosses, joints, port windows, keep-out posts, and outer envelope. This checks clearances and assembly space with less material.
3. **Fit coupons:** crop a small section from the live CAD to test insert pockets, holes, snap-fits, seams, gasket compression, port stacks, or clearance ladders. Keep the coupon tied to the exact source revision.
4. **Material/fastener coupons:** test the actual filament, insert, screw, and print settings before committing to a large body or long-term loaded design.
5. **Full print:** print only after the fit-critical skeletons and coupons pass the intended milestone.

A coupon does not prove a large part will resist warping, a loaded assembly will survive, or a hot enclosure will remain safe. Label exactly what each physical test validates.

## Verification and evidence

A check that did not run, could not decide, or measured the wrong revision is not a pass. A screenshot is evidence of appearance, not a substitute for geometry measurements.

### Geometry and dimensions

- Assert critical dimensions inside the model or in a check script that rebuilds the exact source revision. Verify bounding boxes, hole centres/diameters, wall thicknesses, volume, intended solid count, and units.
- Check that every intended solid is valid and closed. Inspect shell counts and free edges where the engine exposes them. Confirm the final mesh is watertight and contains only printable bodies.
- Check for unintended overlaps, gaps, disconnected islands, reversed solids, self-intersections, and zero-thickness features. Do not use mesh repair to conceal a broken parametric source.
- Measure positive clearance where a gap is required. Zero intersecting volume only proves there is no measured overlap; it does not prove a positive gap.
- For deliberate fits/interference, name the pair and state why the overlap is intended. Do not blanket-exempt every collision in an assembly.
- Check assemblies at every relevant pose and end stop. If only selected poses or samples were checked, state which states and paths were not checked.
- Verify exports by reopening them and comparing units, bounds, solid/part count, orientation, and geometry against the canonical source.

### Visual and reference checks

- Render top, front, side, and isometric views for models where shape or placement matters. Inspect them after every substantive edit.
- For image-based reconstruction, compare the model's orthographic silhouettes against the reference view by view, after establishing a real scale reference. A perspective render that looks close can hide a wrong width, depth, or mirrored side.
- Inspect assemblies from the inside out: each part alone, moving groups together, joints at both travel limits, then the whole assembly from multiple directions.
- Use screenshots to find visual defects; use geometric facts and measurements to decide dimensional questions. Do not infer a dimension from pixels when the CAD kernel can measure it.
- Inspect the actual saved/reopened FreeCAD document when native appearance, visibility, labels, or view-provider state matters. A pre-save viewport or XML metadata alone is not proof that the GUI will restore correctly.

### Slicer and toolpath checks

- Slice the actual final export with the intended machine, process, and filament presets. Do not rely on defaults or a different printer profile.
- Review every plate and part for orientation, bed exclusion zones, first-layer contact, brim fit, supports, unsupported starts, bridges, thin walls, small holes, and missing features.
- Inspect layer previews or generated G-code to confirm every critical feature has a toolpath. Look for unexplained gaps, overhangs, bridges, support trapped in cavities, and flow demand above the nozzle/material capability.
- Confirm the exported Bambu Studio `.3mf` opens and retains the intended objects, per-object settings, plate layout, filament assignments, and slicing result. Distinguish a project file from a geometry-only 3MF.
- Keep slicer output in a temporary/build directory, not the project root. Validate that expected metadata and referenced thumbnails exist when packaging 3MFs programmatically.
- A slicer warning may be a real design problem. Prefer correcting avoidable unsupported geometry in CAD over adding a vague note to “use supports.”
- Static G-code inspection is allowed for validation. Never upload, start, pause, or otherwise control a physical print job unless the user explicitly requests that action. A completed slice is not authorization to print.

### Test the checks themselves

- For critical automated checks, verify the check catches a deliberately introduced defect of the class it is meant to detect. A validator that has only passed good models has not demonstrated that it can catch the relevant failure.
- If a check fails, times out, or cannot measure a pair, report it as inconclusive or blocked rather than passing it.
- State the scope of each gate: the exact revision, geometry, material assumptions, machine profile, poses, and tests run.
- Separate CAD validation, slicer validation, and physical validation. Passing one does not imply the others passed.
- Do not claim strength, thermal safety, fatigue life, or long-term reliability from geometry checks alone. Require appropriate calculations, material data, and supervised physical testing where those properties matter.

## Specialist review

For substantive functional parts or multi-part assemblies, use independent review perspectives when the agent environment supports them:

| Reviewer | Check |
|---|---|
| FDM/manufacturing | Orientation, material behaviour, supports, bridging, bed limits, tolerances, inserts, and slicer output |
| CAD | Source fidelity, coordinate frames, parametric stability, solid validity, saved-file round trips, and export correctness |
| Mechanical/thermal | Load paths, fastener stacks, assembly order, service access, heat, airflow, and physical test gates |

Give reviewers the same frozen candidate revision, source and parameter paths, artifact hashes, measured/estimated boundary, intended physical milestone, and existing test evidence. Reviews should be read-only; the implementing agent reproduces findings, fixes valid defects, and reruns the affected checks. Do not pretend to have three independent reviewers if only one agent or context is available. Record disagreements and evidence-backed rejections.

For small cosmetic edits, use targeted checks instead of running an expensive multi-review process. A review verdict applies only to the exact candidate and milestone it inspected; geometry or assumptions that affect a domain invalidate that domain's approval.

## Deliverables and handoff

For a functional design, deliver the formats that serve distinct purposes:

- **Native editable source:** build123d Python project or the original CAD source, with named parameters and build instructions.
- **FreeCAD handoff:** a genuine `.FCStd` document when requested or useful. Build a meaningful native feature tree when editability matters; otherwise clearly label an imported STEP review document as such.
- **CAD interchange:** STEP for solid geometry and downstream CAD tools.
- **Printing:** STL for mesh geometry, plus a Bambu Studio project/sliced `.3mf` when requested and verified.
- **Review:** fresh orthographic/isometric renders, dimensioned SVG or drawing, and a concise assembly sheet or printable PDF measurement worksheet where useful.
- **Engineering record:** one manifest/BOM/ID table linking part IDs, fastener IDs, materials, revision, dimensions, and output filenames; include validation results and unresolved physical gates.

The handoff must state:

- what revision is the candidate;
- units and coordinate frame;
- measured dimensions versus assumptions;
- selected material and print orientation;
- which native CAD, interchange, and print files were produced;
- which geometry, assembly, and slicer checks actually passed;
- which coupons or physical tests were performed and what they validate;
- what still needs measurement, assembly, or supervised testing.

Do not state “ready” without naming the milestone. “Ready for a registration skeleton,” “ready for an unpowered cold-fit,” and “ready for supervised functional testing” are different claims. CAD review is not certification for unattended operation.

## Core mechanical and printability standards

1. **Align print orientation with load paths first:** check how bending, cantilever, and impact forces flow through the part before optimizing for zero supports or aesthetics. Orient the part so continuous XY extrusion loops follow the primary load path; angled or upright orientations that put layer seams across bending arms snap in cold or impact use even when overhang DFM passes.
2. **Reinforce thin cantilevers:** avoid narrow, unbridged cantilevered fingers or tabs exposed to ground, clamping, or handling loads. Tie slender strips together with a continuous outer rim, gusset, or closed flex window so adjacent ribs share load instead of breaking individually.
3. **Validate real bed constraints, not nominal bed size:** check every exported mesh against actual printer exclusion zones (purge lines, wrapping detection zones, brim/skirt margins) and tessellated `Z_min == 0` bed contact across all three axes.
4. **Own filenames in one manifest:** define deliverable filenames once in a shared manifest or config module imported by exporters, renderers, bundlers, and tests instead of duplicating path strings across scripts and docs.
5. **Use generic public filenames and clean promotions:** name user-facing downloads by what they are (`<part>_4x_plate.3mf`, `<part>.step`, `<part>.FCStd`) rather than internal codenames, platform names, or single-printer tags unless the file is strictly hardware-locked. When promoting a redesign or replacing an older release, remove superseded generated files on disk and (once authorized) old public releases/tags so users only see the current design.
6. **Verify visually and mechanically:** never claim a render, thumbnail, or geometry edit is aligned without inspecting a fresh render and running automated deliverable tests (watertightness, expected print orientation/bounds, sliced `.3mf` integrity, OpenSCAD customizer syntax, and link/EXIF checks).
7. **Prototype cheaply before printing full bodies:** validate registration, clearances, and hardware fits with open mounting or hollowed frame skeletons and isolated fit coupons cropped from the live CAD before committing filament to a full shell.
8. **Make prints self-documenting:** when parts need assembly or repeated iteration, deboss revision codes, unique part/fastener/feature IDs, and directional arrows on hidden/interior surfaces backed by one ID table, keeping visible exteriors clean.
9. **Ask for real measurements with a visual sheet:** when unmeasured hardware or spaces block design, emit a clean printable PDF diagram with coded edge-to-edge callouts and a fill-in table instead of prose questions in chat.
10. **Keep 3D-platform copy user-focused:** apply the global end-user copy rule to MakerWorld, Printables, and store descriptions, covering only what the part solves, the core mechanical idea, and critical print/usage/safety constraints (like print orientation and filament choice).

## Community references and implementation patterns

These projects informed the workflows above. Treat their current documentation as the source of truth for installation commands and supported formats; do not assume a project's benchmark claims apply to your task.

- [Sculta](https://github.com/wrong-nebula/sculta) and its [agent skill](https://github.com/wrong-nebula/sculta/blob/main/skills/sculta/SKILL.md): fast mesh-first modeling, semantic selectors, CLI/MCP, linting, inspection, render and drawing output. The project warns that lookalike sites are unaffiliated; use its official GitHub/npm distribution.
- [AgentCAD](https://github.com/jdilla1277/agentcad): local CAD CLI/MCP around build123d, structured output, previews, measurements, validation, and diffs.
- [text-to-cad](https://github.com/earthtojake/text-to-cad): a detailed build123d workflow for named parts, parameterized models, exact geometry inspection, interference/pose checks, dimensional assertions, DFM checks, and explicit limits of each validation.
- [print3d-designer](https://github.com/gjaloyan/print3d-designer): useful print-first workflow ideas including measuring reference views, silhouette comparisons, real slicer presets, layer-by-layer toolpath inspection, and reporting filament/time trade-offs. Treat its version-specific thresholds as project choices, not universal standards.
- [vibecad](https://github.com/JoeMattie/vibecad): a live preview/edit loop where a user can select a surface and send a grounded change request rather than describing the face from memory.
- [awesome-cad-agent](https://github.com/mlightcad/awesome-cad-agent): a broader directory of CAD-agent tools, skills, MCP servers, kernels, and evaluation projects.
- [FreeCAD headless and macro documentation](https://github.com/FreeCAD/FreeCAD-documentation/wiki/Start_up_and_Configuration) and the [Bambu Studio command-line guide](https://github.com/bambulab/BambuStudio/wiki/Command-Line-Usage): use official application docs for the exact invocation available in the installed version.
