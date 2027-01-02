# 3D printing and CAD enclosure lessons

This is the originating example, not a dimension template for other hardware.
Reverify application-specific behaviour against the installed version.

## What we built and preserved

The measured v4 FreeCAD motherboard was the dimensional authority. Photographs
informed estimated fans, connectors, daughterboards and other internals, not an
exact component replica. The original PCB features and five mounting centres
were retained. The existing pipe was translated onto the CPU contact face while
preserving its shape and XY route, then the hardware was oriented CPU-side up.

The Bambu Lab P2S constraint was 256 x 256 x 256 mm. The enclosure base and lid
were split, joiners moved away from the pipe, and eleven printable parts/coupons
were delivered as matching geometry-only 3MF and STL. Screws and heat-set inserts
were purchased-metal references, never printed parts.

A 216.1 x 141 x 8.6 mm open alignment skeleton used five tapered pins and roughly
4.2 g solid PLA before slicer overhead. Once its v5 print started, v5 was frozen;
later case revisions retained the same registration geometry. The user reported
near-correct fit, with small adjustments deferred. That did not validate full
case assembly or thermal performance.

V7 adapted the case for black ABS and provisional M2/M3 heat-set inserts, adding
an insert-fit coupon and revising bosses and screw stacks. Actual insert stock
still had to be measured. CAD shell colours were later lightened to grey for
inspection, without changing black ABS, native shape payloads or print geometry.

## Findings worth turning into regression checks

| Observed problem | Durable lesson |
|---|---|
| Duct floor started above the build surface | Check supported growth from the base, not only solid validity |
| I/O opening left a long unsupported header | Open the notch to the top and let the separate panel/lid close it |
| Radiator support touched the pipe with zero overlap volume | Measure minimum distance; zero volume is not clearance |
| Joiner bolt could project below the feet | Check the complete fastener/insert/head/desk stack |
| A reversible lid edit changed saved grille geometry | Test dimensional expressions through save/recompute/revert |
| Enlarged insert post met a neighbouring shape tangentially | Fix native contact/clearance geometry instead of repairing the mesh |
| Tests and reviews passed a holder for a placeholder connector, a seat height taken from socket specs, and mounts for a board that did not exist | Record where every mating dimension came from, and gate full prints on those not confirmed on the real hardware |
| Insert knurls intentionally overlapped plastic | Allow only the pocket's annular melt band; an off-axis insert must still fail |
| Colours existed in metadata but the GUI stayed grey | Test the application viewer, not a serialization proxy |
| Print-thickened feature drifted from CAD source | Derive thickening from live source geometry and assert exported mesh-to-CAD relative bounding-box alignment |
| Headless FreeCAD edit caused grey Z-fighting or lost external textures | Verify `GuiDocument.xml` container `ViewProvider` proxies and on-disk external texture paths after headless edits or directory moves |
| Non-printable reference or helper object leaked into print export | Exclude reference, scale, and helper prefixes explicitly and assert their absence in exported 3MF/STL |

Three specialists reviewed and rechecked v6 for a first supervised physical-test
milestone. Those approvals did not transfer to v7's different fastening system.
The later verification comprised 21 headless geometry/export tests and two real
GUI integration tests. These are historical results, not a required test count
or a claim that physical thermal gates passed.

## Headless FreeCAD and actual GUI appearance

Use the installed application's Python/native modules rather than assuming a
host Python can import FreeCAD. In this workflow importing FreeCAD before Mesh
was necessary. Keep background render/build resource use modest.

In the tested FreeCAD 1.1.4 workflow, `setupWithoutGUI()` left `App.GuiUp == 0`
and no usable view provider. An offscreen Qt platform allowed some GUI inspection
but could not supply the required OpenGL viewport. A separate native FreeCAD
process on private Xvfb, with isolated profile/configuration and software rendering,
provided genuine view-provider and viewport evidence without desktop disruption.
Do not assume embedded-Python GUI shutdown behaves like the native application.

Use floating-point RGB inputs: integer components may be interpreted on a
different scale. Save real `ShapeAppearance` materials, including per-face PCB
and CPU colours where appropriate. Expect 8-bit colour quantization on save.
Blender colours and custom `NativeAppearance` properties alone prove nothing
about the loaded FreeCAD view.

Prefer the application's own serialization. If preserving GUI state headlessly,
keep these tested FreeCAD streaming requirements intact:

- Count ordinary `Property` and transient `_Property` elements separately.
- Use separate embedded file IDs for native and GUI material properties.
- Preserve native payload order, then GUI XML, then GUI payloads in their XML
  registration order. A set of files in an arbitrary ZIP order is insufficient.
- Do not overwrite freshly serialized colours with stale saved GUI payloads.

The grey-display failure was reproduced in an actual GUI before repairing these
paths. Regression tests then checked actual colours and visibility after open,
recompute, GUI save/reopen and metadata rewrite. The pipe was present throughout;
failed visibility restoration and a closed lid can hide existing geometry.

A small source model's camera/clipping range can also cut off a larger assembly.
Process pending GUI events and use a deliberate inspection camera for captures.
Keep true native viewport captures distinct from Blender illustrations. Cosmetic
repairs should preserve geometry/export hashes, not trigger an unnecessary rebuild.

## How we kept the iteration useful

Keep a living prototype-status/decision log and clearly mark estimated geometry,
provisional inserts and pending cold-fit/thermal checks. Bind review findings to
one frozen candidate, fix concrete defects, recheck with the relevant specialists,
and stop the scheduler when only printing or physical feedback remains.

Do not repeatedly open/close the user's FreeCAD windows. Do not modify a revision
already on the printer. Do not equate specialist approval, nominal clearances or
an attractive render with real fit, thermal certification or unattended readiness.
