# Slicer and 3D-platform publishing checklist

Read this reference when slicing `.3mf` print profiles via CLI, shipping OpenSCAD Customizer files, or publishing models to MakerWorld, Printables, or GitHub Releases.

## Bambu Studio CLI and MakerWorld `.3mf` contract

Hand-crafted XML `.3mf` files fail MakerWorld's print-profile validator. Slice with the real Bambu Studio CLI (`bambu-studio` or `flatpak run com.bambulab.BambuStudio`) and enforce these checks in automated tests:

1. **Resolve full preset inheritance:** recursively merge `"inherits"` chains from Bambu Studio's `profiles/BBL/{machine,process,filament}/` JSONs so `printable_area`, `wrapping_exclude_area`, `compatible_printers`, and filament temperatures are complete.
2. **Isolate CLI working output:** always pass `--outputdir <tmp_dir>` so Bambu Studio does not leave an untracked `result.json` in the repository root.
3. **Preserve per-object instances:** passing `--arrange 0` on a single merged STL omits `<model_instance>` from `Metadata/model_settings.config` and `<object>` from `Metadata/slice_info.config`. Feed a multi-instance `.3mf` (referencing `/3D/Objects/object_1.model` with per-item transforms) so all objects appear cleanly in `slice_info.config` and `plate_1.json`.
4. **Patch CLI omissions without breaking G-code MD5:**
   - Fill blank `<metadata key="printer_model_id" value=""/>` in `Metadata/slice_info.config` with the target machine's official `model_id` from `BBL/machine/<Printer>.json`.
   - Populate `different_settings_to_system[0]` in `Metadata/project_settings.config` with the semicolon-separated keys modified from the stock process preset so opening the `.3mf` in Bambu Studio GUI keeps your wall, infill, support, and brim overrides.
   - Leave `Metadata/plate_1.gcode` untouched and assert its MD5 matches `Metadata/plate_1.gcode.md5`.
5. **Fix headless GLFW missing thumbnails:** Bambu Studio CLI on headless Linux can fail GLFW initialization (`Invalid OpenGL version 3.5`) while still writing `<Relationship Target="/Metadata/plate_1.png">` and `plate_1_small.png` in `_rels/.rels`. Render accurate isometric (`plate_1.png`, `plate_1_no_light.png`, `plate_1_small.png`), top-down (`top_1.png`), and pick (`pick_1.png`) PNGs from the bed-space meshes, register them in `Metadata/model_settings.config`, verify every `_rels/.rels` target resolves inside the ZIP, and visually inspect the rendered PNGs via `read_file` to catch inverted depth or normal-culling bugs.
6. **Verify real bed exclusion zones:** check `plate_1.json` `bbox_all` against the printer's actual exclusion zones (for example, Bambu Lab P2S reserves `Y >= 235` on a `256 x 256 mm` plate for wrapping detection).
7. **Round-trip check:** run `bambu-studio --info <file.3mf>` on every final `.3mf` and assert `outside="false"` and expected `support_used` in `slice_info.config`.

## OpenSCAD Customizer syntax

- Never include unquoted commas inside `[val:Label, ...]` Customizer dropdown annotations (for example, write `(Z=64 mm / 0 Supports)` instead of `(Z=64 mm, 0 Supports)`). MakerWorld's Parametric Model Maker splits options on every comma.
- Verify the `.scad` compiles to a watertight STL with `openscad -o <out.stl> <file.scad>` and lint dropdown lines automatically.

## 3D-platform release hygiene (MakerWorld / Printables / GitHub)

- **Real photos and privacy:** strip EXIF and GPS tags from physical print photos before committing or uploading. Match cover aspect ratios to platform expectations (MakerWorld uses 4:3 for Web/App cover, 3:4 for App cover, and requires at least 3 multi-angle real printed photos).
- **Platform field limits:** check exact character and count caps before drafting copy (MakerWorld caps Model Name at 50 characters and Tags at 10).
- **License alignment:** match the 3D-platform license to the GitHub repository's `LICENSE` (for example, `Creative Commons-Attribution-Share Alike` for a `CC BY-SA 4.0` repo instead of MakerWorld's `Standard Digital File License`, which blocks remixes and off-platform redistribution).
- **Moderation filter hygiene:** for passive safety stands or accessories around regulated consumer items, keep titles, descriptions, tags, and filenames focused on passive safety terminology and free of unrelated weapon/explosive filter words.
