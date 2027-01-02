---
name: 3d-work
description: "Front door for agent-assisted mechanical CAD and FDM design. Routes to the right modeling tools, design references, verification, and handoff requirements."
user-invocable: true
---

# 3D work

Design and deliver usable physical parts. Load detailed guidance only when the task needs it.

## Workflow

1. **Inspect** existing CAD, drawings, photos, hardware data, and project conventions.
2. **Specify** interfaces, critical dimensions, loads, environment, material, process, and acceptance checks. Mark measured, specified, inferred, and provisional values.
3. **Model** with one canonical source and a suitable authoring tool.
4. **Verify** dimensions, solid validity, clearances, assembly states, and exported geometry.
5. **Slice** functional FDM parts with the intended machine, process, and filament presets. Inspect the actual toolpaths.
6. **Hand off** source files, requested exports, revision, assumptions, checks, and outstanding physical tests.

Skip inapplicable checks for visual-only work. Do not skip fit or toolpath checks for functional parts.

## Read on demand

- Modeling tools and file formats: [references/toolchain.md](references/toolchain.md).
- FDM design patterns, self-documenting parts, measurement sheets, skeletons, and fit coupons: [references/dfam-and-prototyping.md](references/dfam-and-prototyping.md).
- Bambu Studio CLI, 3MF validation, OpenSCAD Customizer, and publishing: [references/slicer-and-publishing.md](references/slicer-and-publishing.md).
- Git revision history, previews, and multi-part packaging: [references/versioning-and-reports.md](references/versioning-and-reports.md).
- Substantive assemblies or independent CAD, FDM, and mechanical/thermal reviews: [autonomous-cad-loop](../autonomous-cad-loop/SKILL.md) and its [specialist briefs](../autonomous-cad-loop/references/specialists.md).
- CAD source cleanup: [de-slop](../de-slop/SKILL.md).

## Rules

- Preserve measured geometry. Do not treat perspective photos or inferred dimensions as exact. Record units, coordinate frames, sources, and uncertainty.
- Keep one canonical authoring model per project. Generate exports from the same identified revision.
- Validate the exact revision being handed off. Check positive clearance where required; no intersection is not proof of clearance.
- Keep CAD validation, slicer validation, and physical testing distinct. Geometry checks do not prove strength, thermal safety, fatigue life, or long-term reliability.
- Use small skeletons or fit coupons to resolve uncertain interfaces before committing to a full print. A coupon does not prove full-part strength or resistance to warping.
- Static G-code inspection is allowed. Do not upload, start, pause, or control a physical print unless explicitly requested.

## Handoff

For functional FDM work, provide the editable source and STEP where applicable, plus a Bambu Studio 3MF project. Prefer a native FreeCAD feature tree when feasible; label imported STEP documents honestly. Call a 3MF "sliced" only after checking the actual toolpaths.

State the candidate revision, units, assumptions, files produced, checks passed, physical tests performed, and remaining gates. Name the milestone when describing readiness, such as a fit check or supervised functional test.
