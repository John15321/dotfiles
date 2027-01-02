---
name: 3d-work
description: "Front-door skill for 3D modeling, parametric CAD (Build123d, CadQuery, FreeCAD, OpenSCAD), FDM 3D printing, DfAM prototyping, Blender rendering, Bambu Studio slicing, visual evolution reports, and 3D-platform publishing. Routes to references/ for DfAM/prototyping, versioning/reports, and slicer/publishing contracts, and to autonomous-cad-loop for multi-specialist review loops."
user-invocable: true
---

# 3D work

Single entry point for 3D modeling, CAD, 3D printing, rendering, and releasing printable models.

## Skill routing

Load linked skills and references only when the task needs them:

- Mechanical DfAM patterns, warping and bed placement relative to fans, self-documenting parts, skeleton/coupon prototyping, or printable PDF measurement sheets: read [references/dfam-and-prototyping.md](references/dfam-and-prototyping.md).
- Git-tagged single-workspace versioning, interactive multi-revision HTML preview galleries, or multi-part CAD packaging: read [references/versioning-and-reports.md](references/versioning-and-reports.md).
- Substantive multi-part assemblies, enclosures around measured hardware, or autonomous specialist review loops: follow [autonomous-cad-loop](../autonomous-cad-loop/SKILL.md) and its [specialist briefs](../autonomous-cad-loop/references/specialists.md).
- Bambu Studio CLI slicing, MakerWorld `.3mf` validation, OpenSCAD Customizer syntax, or MakerWorld/Printables/GitHub publishing: read [references/slicer-and-publishing.md](references/slicer-and-publishing.md).
- Refactoring or simplifying CAD-as-code repositories: follow [de-slop](../de-slop/SKILL.md).

## Core mechanical and printability standards

1. **Align print orientation with load paths first:** check how bending, cantilever, and impact forces flow through the part before optimizing for zero supports or aesthetics. Orient the part so continuous XY extrusion loops follow the primary load path; angled or upright orientations that put layer seams across bending arms snap in cold or impact use even when overhang DFM passes.
2. **Reinforce thin cantilevers:** avoid narrow, unbridged cantilevered fingers or tabs exposed to ground, clamping, or handling loads. Tie slender strips together with a continuous outer rim, gusset, or closed flex window so adjacent ribs share load instead of breaking individually.
3. **Validate real bed constraints, not nominal bed size:** check every exported mesh against actual printer exclusion zones (purge lines, wrapping detection zones, brim/skirt margins) and tessellated `Z_min == 0` bed contact across all three axes.
4. **Own filenames in one manifest:** define deliverable filenames once in a shared manifest or config module imported by exporters, renderers, bundlers, and tests instead of duplicating path strings across scripts and docs.
5. **Use generic public filenames and clean promotions:** name user-facing downloads by what they are (`<part>_4x_plate.3mf`, `<part>.step`, `<part>.FCStd`) rather than internal codenames, platform names, or single-printer tags unless the file is strictly hardware-locked. When promoting a redesign or replacing an older release, remove superseded generated files on disk and (once authorized) old public releases/tags so users only see the current design.
6. **Verify visually and mechanically:** never claim a render, thumbnail, or geometry edit is aligned without inspecting a fresh render (`read_file` or native viewer) and running automated deliverable tests (watertightness, expected print orientation/bounds, sliced `.3mf` integrity, OpenSCAD customizer syntax, and link/EXIF checks).
7. **Prototype cheaply before printing full bodies:** validate registration, clearances, and hardware fits with open mounting or hollowed frame skeletons and isolated fit coupons cropped from the live CAD before committing filament to a full shell.
8. **Make prints self-documenting:** when parts need assembly or repeated iteration, deboss revision codes, unique part/fastener/feature IDs, and directional arrows on hidden/interior surfaces backed by one ID table, keeping visible exteriors clean.
9. **Ask for real measurements with a visual sheet:** when unmeasured hardware or spaces block design, emit a clean printable PDF diagram with coded edge-to-edge callouts and a fill-in table instead of prose questions in chat.
10. **Keep 3D-platform copy user-focused:** apply the global end-user copy rule to MakerWorld, Printables, and store descriptions, covering only what the part solves, the core mechanical idea, and critical print/usage/safety constraints (like print orientation and filament choice).
