# CAD toolchain

Read this when choosing a modeling engine, setting up an agent-native CAD workflow, or deciding which interchange and handoff formats to deliver.

## Choose the engine

Prefer tools that let the agent build, inspect, measure, validate, and export without repeated desktop-GUI interaction. Keep the final artifacts usable in FreeCAD and Bambu Studio.

Keep an existing project in its native authoring tool. For new dimensioned mechanical parts, use native FreeCAD when the user will edit the model there, because geometry exported from another engine arrives without its feature history. Otherwise use build123d. Ask when it is unclear who will edit the model.

| Tool | Best fit | Boundary |
|---|---|---|
| **build123d** | Dimensioned mechanical parts and assemblies authored as code. Python parameters and OpenCascade B-rep geometry support repeatable edits and STEP interchange. | A successful build does not prove the shape meets its requirements. Measure the resulting solids. |
| **AgentCAD** | Optional CLI/MCP around build123d. Provides execution, structured results, previews, geometry metrics, validation, and diffs. | Keep source scripts and the CAD environment reproducible. |
| **CadQuery** | Alternative Python B-rep authoring for existing projects or workflows already built around CadQuery. It uses OpenCascade and supports STEP export. | Keep one canonical authoring engine per project. Do not mix build123d and CadQuery models without a clear interchange boundary. |
| **Sculta** | Fast headless concept modeling, mesh-first parts, boolean experiments, linting, inspection, previews, and dimensioned SVG drawings. | It is a polygon-mesh engine, not the canonical parametric B-rep source for precision design. STEP output may be faceted. Rebuild fit-critical geometry in build123d or FreeCAD. |
| **FreeCAD** | Parts the user will edit in FreeCAD, built with a meaningful native feature tree. Also engineering review of models from other engines. | Imported STL is mesh geometry. Imported STEP can preserve solid geometry but does not restore the original feature history. |
| **Bambu Studio** | Final FDM slicing, presets, plate layout, supports, toolpath inspection, and printer-project 3MF handoff. | A geometry-only 3MF is not necessarily a configured or sliced Bambu Studio project. |
| **OpenSCAD** | Compact configurable constructive-solid-geometry models where a code-defined mesh is sufficient. | Use a B-rep CAD tool when analytic faces, stable mating references, or native feature history matter. |

## Toolchain rules

- Maintain one canonical source model. Generate STEP, STL, and 3MF from the same revision.
- Pin the CAD runtime and Python dependencies in a project environment, such as a `uv` project with a lockfile. Record tool versions used for exports and slicing.
- Use millimetres unless the source specifies otherwise. Declare units at imports and exports. Sculta defaults to metres, so set `units("mm")` or `--unit mm` for millimetre models.
- Declare the coordinate frame, origin, and up axis. Do not silently rotate or rescale measured vendor geometry.
- Keep generated files separate from authored source and tests. Parse machine-readable stdout separately from diagnostic stderr when the tool documents that contract.
- Confine CAD tools' file access to the project directory when supported, such as Sculta MCP's `--root`.
- Use official project distributions and current installation instructions. Sculta's maintainers specifically warn about unaffiliated lookalike sites.
- Use a headless FreeCAD process for geometry operations when practical. Viewport and appearance checks need a real FreeCAD GUI process on a private Xvfb display, because Qt's offscreen platform may not provide an OpenGL viewport.

## Community references

These projects informed the toolchain and workflow. Use their current documentation for installation and supported formats. Treat their benchmark results as project-specific claims.

- [Sculta](https://github.com/wrong-nebula/sculta) and its [agent skill](https://github.com/wrong-nebula/sculta/blob/main/skills/sculta/SKILL.md): mesh-first modeling, semantic selectors, CLI/MCP, inspection, linting, previews, and drawings.
- [AgentCAD](https://github.com/jdilla1277/agentcad): local CAD CLI/MCP around build123d with structured output, previews, measurements, validation, and diffs.
- [text-to-cad](https://github.com/earthtojake/text-to-cad): build123d guidance for named features, parameterization, geometry inspection, interference, assembly poses, and validation.
- [awesome-cad-agent](https://github.com/mlightcad/awesome-cad-agent): a directory of CAD-agent tools, skills, kernels, and MCP servers.
- [FreeCAD startup and configuration](https://wiki.freecad.org/Start_up_and_Configuration) and the [Bambu Studio command-line guide](https://github.com/bambulab/BambuStudio/wiki/Command-Line-Usage): use the current application documentation for version-specific commands.
