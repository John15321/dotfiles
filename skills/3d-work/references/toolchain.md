# CAD toolchain

Read this when choosing a modeling engine, setting up an agent-native CAD workflow, or deciding which interchange and handoff formats to deliver.

## Choose the engine

Prefer tools that let the agent build, inspect, measure, validate, and export without repeated desktop-GUI interaction. Keep the final artifacts usable in FreeCAD and Bambu Studio.

| Tool | Best fit | Boundary |
|---|---|---|
| **build123d** | Default source for new, dimensioned mechanical parts and assemblies. Python parameters and OpenCascade B-rep geometry support repeatable edits and STEP interchange. | A successful build does not prove the shape meets its requirements. Measure the resulting solids. |
| **AgentCAD** | Optional CLI/MCP around build123d. Provides execution, structured results, previews, geometry metrics, validation, and diffs. | Keep source scripts and the CAD environment reproducible. |
| **CadQuery** | Alternative Python B-rep authoring for existing projects or workflows already built around CadQuery. It uses OpenCascade and supports STEP export. | Keep one canonical authoring engine per project. Do not mix build123d and CadQuery models without a clear interchange boundary. |
| **Sculta** | Fast headless concept modeling, mesh-first parts, boolean experiments, linting, inspection, previews, and dimensioned SVG drawings. | It is a polygon-mesh engine, not the canonical parametric B-rep source for precision design. STEP output may be faceted. Rebuild fit-critical geometry in build123d or FreeCAD. |
| **FreeCAD** | Engineering review and native editable handoff. Use a meaningful feature tree when users need to edit design intent in FreeCAD. | Imported STL is mesh geometry. Imported STEP can preserve solid geometry but does not restore the original feature history. |
| **Bambu Studio** | Final FDM slicing, presets, plate layout, supports, toolpath inspection, and printer-project 3MF handoff. | A geometry-only 3MF is not necessarily a configured or sliced Bambu Studio project. |
| **OpenSCAD** | Compact configurable constructive-solid-geometry models where a code-defined mesh is sufficient. | Use a B-rep CAD tool when analytic faces, stable mating references, or native feature history matter. |

For new dimensioned mechanical parts, prefer build123d as the source model, then export STEP for CAD review and STL/3MF for Bambu Studio. Keep existing CadQuery and FreeCAD projects in their native authoring tools. Use Sculta for quick mesh-first concepts and OpenSCAD when its simpler CSG model is sufficient.

## Toolchain rules

- Maintain one canonical source model. Generate STEP, STL, and 3MF from the same revision.
- Pin the CAD runtime and Python dependencies in a project environment, such as a `uv` project with a lockfile. Record tool versions used for exports and slicing.
- Use millimetres unless the source specifies otherwise. Declare units at imports and exports. Sculta defaults to metres, so set `units("mm")` or `--unit mm` for millimetre models.
- Declare the coordinate frame, origin, and up axis. Do not silently rotate or rescale measured vendor geometry.
- Keep generated files separate from authored source and tests. Parse machine-readable stdout separately from diagnostic stderr when the tool documents that contract.
- Confine CAD tools' file access to the project directory when supported, such as Sculta MCP's `--root`.
- Use official project distributions and current installation instructions. Sculta's maintainers specifically warn about unaffiliated lookalike sites.
- Use a headless FreeCAD process for geometry operations when practical. GUI view-provider checks need an isolated GUI/offscreen process.

## Community references

These projects informed the toolchain and workflow. Use their current documentation for installation and supported formats. Treat their benchmark results as project-specific claims.

- [Sculta](https://github.com/wrong-nebula/sculta) and its [agent skill](https://github.com/wrong-nebula/sculta/blob/main/skills/sculta/SKILL.md): mesh-first modeling, semantic selectors, CLI/MCP, inspection, linting, previews, and drawings.
- [AgentCAD](https://github.com/jdilla1277/agentcad): local CAD CLI/MCP around build123d with structured output, previews, measurements, validation, and diffs.
- [text-to-cad](https://github.com/earthtojake/text-to-cad): build123d guidance for named features, parameterization, geometry inspection, interference, assembly poses, and validation.
- [print3d-designer](https://github.com/gjaloyan/print3d-designer): reference measurement, silhouette comparison, real slicer presets, layer inspection, and print-cost reporting.
- [vibecad](https://github.com/JoeMattie/vibecad): a live preview/edit loop with surface selection, so a change can refer to a specific face.
- [awesome-cad-agent](https://github.com/mlightcad/awesome-cad-agent): a directory of CAD-agent tools, skills, kernels, and MCP servers.
- [FreeCAD startup and configuration](https://github.com/FreeCAD/FreeCAD-documentation/wiki/Start_up_and_Configuration) and the [Bambu Studio command-line guide](https://github.com/bambulab/BambuStudio/wiki/Command-Line-Usage): use the current application documentation for version-specific commands.
