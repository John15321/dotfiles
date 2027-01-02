# CAD toolchain

Read this when choosing a modeling engine or export format.

## Choose the engine

| Tool | Use it for | Important limit |
|---|---|---|
| **build123d** | Default for new, dimensioned mechanical parts. Python parameters and OpenCascade B-rep geometry support repeatable edits and STEP export. | Validate the resulting solids; a successful build does not prove the design is correct. |
| **AgentCAD** | Optional CLI/MCP wrapper around build123d for execution, previews, measurements, and validation. | Keep the source scripts and runtime reproducible. |
| **CadQuery** | Existing projects or workflows already based on CadQuery. | Keep one canonical authoring engine per project. |
| **Sculta** | Fast mesh-first concepts, inspection, linting, and previews through CLI/MCP. | Not a canonical parametric B-rep source. STEP output may be faceted; rebuild fit-critical geometry in a B-rep tool. |
| **FreeCAD** | Engineering review and native editable handoff. | Imported STEP preserves solid geometry, not the original feature history. STL is mesh geometry. |
| **Bambu Studio** | Final FDM slicing, plate layout, presets, toolpath inspection, and printer-project 3MF. | A geometry-only 3MF is not necessarily a configured or sliced project. |
| **OpenSCAD** | Simple configurable constructive-solid-geometry models. | Use B-rep CAD when analytic faces or stable mating references matter. |

## Defaults

- For a new dimensioned mechanical part, use build123d unless the project already has a suitable native source.
- Keep one canonical source model. Generate STEP and print meshes from the same revision.
- Keep the runtime and dependencies reproducible. Record tool versions for generated deliverables.
- Use millimetres unless the source specifies otherwise. Sculta defaults to metres; set `units("mm")` or `--unit mm` for millimetre models.
- Declare units, coordinate frame, origin, and up axis at import/export boundaries. Do not silently rotate or rescale measured geometry.
- Use STEP for solid interchange. Provide a native FreeCAD feature tree when editability in FreeCAD is required and feasible. Do not describe an imported STEP as restored parametric history.
- Slice in Bambu Studio with the intended machine, process, and filament presets. Call a file a sliced project only after inspecting its toolpaths.
- Prefer official project distributions and current installation instructions.

## Project references

- [Sculta](https://github.com/wrong-nebula/sculta): mesh-first CLI/MCP modeling and inspection.
- [AgentCAD](https://github.com/jdilla1277/agentcad): build123d CLI/MCP workflow.
- [text-to-cad](https://github.com/earthtojake/text-to-cad): build123d modeling and validation patterns.
- [print3d-designer](https://github.com/gjaloyan/print3d-designer): print-focused CAD and slicer workflow.
- [vibecad](https://github.com/JoeMattie/vibecad): interactive code and surface-selection preview.
- [awesome-cad-agent](https://github.com/mlightcad/awesome-cad-agent): directory of CAD-agent tools.
- [FreeCAD documentation](https://github.com/FreeCAD/FreeCAD-documentation/wiki/Start_up_and_Configuration) and [Bambu Studio CLI guide](https://github.com/bambulab/BambuStudio/wiki/Command-Line-Usage): check current version-specific usage.
