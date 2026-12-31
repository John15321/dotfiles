# Versioning, visual evolution reports, and multi-part CAD ops

Read this reference when setting up repository layout, multi-revision HTML preview galleries, or multi-part headless CAD/FreeCAD verification pipelines.

## Single-workspace Git versioning

- For new projects, keep **one live workspace at repository root** (`src/`, `cad/`, `print/`, `tests/`) instead of duplicating full binary CAD and mesh trees (`v1/`, `v2/`, ...).
- Use Git commits, annotated tags (`v1`, `v2`, ...), and GitHub Releases as the frozen archive of past revisions.
- Only preserve per-revision folders when working inside an existing repository that already freezes prior revision directories.

## Lightweight visual evolution gallery

Keep only compact, human-inspectable snapshot artifacts in the repo under `previews/history/<rev>/` so design evolution is browsable without storing redundant heavy binaries:
- Web-sized renders of every printable part plus key open/closed/detail assembly views.
- Structured `summary.json` recording **per-part changelogs** (what changed on each part, why, and open physical gates) alongside `validation.json` and specialist-review JSONs.
- Generate an offline interactive **`previews/index.html`** from `previews/history/*` so a reviewer can pick any part and compare its renders and changelogs side-by-side across revisions (`v1 -> ... -> latest`).
- Gate every revision with a freshness `--check` verifying every current printable part is rendered and matches the live build.

## Multi-part packaging and headless CAD operations

- **Multi-part `print/` layout:** place one clearly named, unsliced all-in-one `.3mf` project at the top of `print/` alongside categorized `print/grouped/` subfolders, and center single-item large shell plates on the bed.
- **Source-to-mesh geometry fidelity and helper exclusion:** derive print-thickened features (thin veneers, walls, trims) strictly from live CAD source geometry rather than hardcoded coordinates; assert each exported architectural/assembly mesh's relative bounding box matches its CAD source bounds within thickening tolerance, and explicitly reject leaked non-printable helpers (scale figures, sketches, glazing inserts) in automated 3MF/STL checks.
- **Headless FreeCAD GUI and external asset integrity:** run actual view-provider syncs and checks inside an isolated offscreen process (`QT_QPA_PLATFORM=offscreen` + `--nosocket=wayland/x11`, or private Xvfb with `QT_QPA_PLATFORM=xcb` and `WAYLAND_DISPLAY=`) so no desktop windows appear; purge stray `*.FCBak` files, verify `GuiDocument.xml` persists native container `ViewProvider` proxies (missing container proxies like `ViewProviderBuildingPart` fall back to grey geometry objects and cause Z-fighting), and verify/rebind any external texture paths (such as `ArchTextures` `TextureConfig`) after moving files or directories.
- **Fast full regression runs:** shard read-only headless CAD `unittest` suites across parallel worker processes (`OMP_NUM_THREADS=1`, `OPENBLAS_NUM_THREADS=1`) so running 100% of checks on every final candidate stays practical.
- **Electronics tap safety:** when designing around real PCBs, cross-check schematics and BoardView data for adjacent high-voltage pads before recommending any solder or ground tap.

## Generated BOMs, budgets, and spreadsheets

- **OOXML formula portability and headless recalculation:** use invariant decimal `.` (never locale `,`, which OOXML parses as a thousands separator) inside Excel `TEXT()` format strings. Validate generated `.xlsx` files by recalculating via headless LibreOffice (`libreoffice --headless --convert-to xlsx`), asserting zero formula error tokens (`#REF!`, `#NAME?`, `#VALUE!`, `#DIV/0!`), checking domain sanity bounds (totals, shelf/load limits, per-unit targets), and visually inspecting rendered sheets via `read_file`.
- **Scope discipline on budgets and physical plans:** include only user-requested items in the main required total; place unrequested optional add-ons, accessories, or paid labor in a separate optional section (or mark reused/DIY items as `0`), and clarify colloquial metaphors instead of building them literally.
