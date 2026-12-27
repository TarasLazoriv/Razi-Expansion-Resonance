# Razi Expansion - Resonance · Production diagrams

The [English images](en/) are the primary set for the mod page. [Ukrainian images](uk/) follow the same order. Use the 1,800-pixel-wide PNGs for the gallery or a description. The self-contained SVGs can be scaled for a guide.

| Diagram | English | Ukrainian |
| --- | --- | --- |
| 01 · Research and machines | [PNG](en/integration.png) · [SVG](en/integration.svg) | [PNG](uk/integration.png) · [SVG](uk/integration.svg) |
| 02 · Iron and copper | [PNG](en/ore.png) · [SVG](en/ore.svg) | [PNG](uk/ore.png) · [SVG](uk/ore.svg) |
| 03 · Plate yield | [PNG](en/yield.png) · [SVG](en/yield.svg) | [PNG](uk/yield.png) · [SVG](uk/yield.svg) |
| 04 · Early steel | [PNG](en/steel.png) · [SVG](en/steel.svg) | [PNG](uk/steel.png) · [SVG](uk/steel.svg) |
| 05 · Certification | [PNG](en/research.png) · [SVG](en/research.svg) | [PNG](uk/research.png) · [SVG](uk/research.svg) |
| 06 · Reference matrices | [PNG](en/matrix.png) · [SVG](en/matrix.svg) | [PNG](uk/matrix.png) · [SVG](uk/matrix.svg) |

## Reading the diagrams

These figures use Resonance 0.1.5 and Razi Protocol 3.8.3 with standard research costs, normal quality and no modules. The diagrams highlight key materials. For supporting ingredients and equipment, see the [production notes](../../BALANCE.md) and [fluid reference](../../FLUIDS.md).

Ore yields are long-run averages. For instance, 100 ore yields 150 crushed ore on average. Enrichment consumes batches of nine, so a single run can leave a partial batch waiting for the next delivery. Each batch uses 25 water and 3 sulfuric acid. The charts exclude recovered ore and use standard casting. The calcite route includes the foundry’s native 50% bonus twice, once for melting and once for casting.

The four science totals include certification. The 40 Q and 40 H consumed there count toward those totals. The matrix diagram shows costs per recipe batch. Producing supermagnets or energy control units requires matrices in addition to the 310 used for quantum research.

## English previews

### Research and machines

[![Research prerequisites and the 70 recipes that moved to existing equipment.](en/integration.png)](en/integration.svg)

### Iron and copper

[![One hundred ore yields 200 plates in 248k casters or 300 in Space Age foundries after arc melting.](en/ore.png)](en/ore.svg)

### Plate yield

[![Five processing routes compared per 100 ore. The calcite route averages 337.5 plates.](en/yield.png)](en/yield.svg)

### Early steel

[![Two crushers turn 20 iron plates and 4 carbonized coal into the ingredients for 10 steel plates.](en/steel.png)](en/steel.svg)

### Certification

[![The full route to ignition takes 3,140 W, 3,100 G, 2,480 Q and 40 H.](en/research.png)](en/research.svg)

### Reference matrices

[![Return one sample to the synthesizer. Reserve 310 matrices for the quantum packs.](en/matrix.png)](en/matrix.svg)

## Mod Portal gallery

The six diagrams above appear in the long description. Upload these separate 1600 × 900 PNGs to the gallery in order.

| Gallery image | English | Ukrainian |
| --- | --- | --- |
| 01 · Resonance overview | [PNG](gallery/en/01-resonance.png) | [PNG](gallery/uk/01-resonance.png) |
| 02 · Shared 248k equipment | [PNG](gallery/en/02-machines.png) | [PNG](gallery/uk/02-machines.png) |
| 03 · Superconductor production | [PNG](gallery/en/03-superconductors.png) | [PNG](gallery/uk/03-superconductors.png) |

Run `node docs/diagrams/gallery.cjs` to redraw the gallery. Run `python tools/mod_page.py` to export the ready-to-paste descriptions, offline guides and gallery ZIP to `dist/mod-page/`.

## Regeneration

Run `node docs/diagrams/build.cjs` from the repository root with the same `sharp` dependency used by the machine artwork. The generator draws all icons and lettering locally. It writes only the twelve SVGs and their matching PNGs. The reference renders used Sharp 0.35.5 on Windows with Segoe UI and Consolas. Check line lengths if using substitute fonts.
