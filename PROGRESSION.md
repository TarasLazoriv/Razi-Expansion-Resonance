# Progression checks for Resonance 0.1.3

**Result.** All three copied saves reached Convergence ignition in an accelerated research run. The dependency analysis found a production path for the laboratory inputs, the five shipments and the nine Nexus summons. This establishes a route under the resource and script assumptions below. A player has yet to complete the campaign in this test.

Tested with Factorio 2.1.28, Razi Protocol 3.8.3, Exotic Space Industries 1.1.12 and the packaged Resonance ZIP with SHA-256 `ae94f474602acd0e08273542c0fab37996b4e17271ad1d5b9a86b2deb75929ec`. The test profile used the default lab-slot setting. The original saves stayed outside the temporary game directories.

## Evidence

| Save before migration | Techs already known | Target technologies | Queued in Factorio | Simulated triggers | Blocked | Recipes in one viable route |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Razi 3.6.1, no Expansion or Resonance, tested without the translation pack | 76 | 777 | 437 | 282 | 0 | 786 |
| Razi 3.8.3, standalone Expansion 0.1.12 | 221 | 770 | 354 | 263 | 0 | 790 |
| Razi 3.8.3, Resonance 0.1.2 | 221 | 777 | 356 | 266 | 0 | 790 |

The ignition tree contains 716 prerequisites plus ignition itself. The set grows to 741 when including expedition and Nexus research. The last two test configurations added 29 or 36 supporting technologies to check manufacturing options. Some targets were already researched. Others completed automatically through mod scripts. The run from standalone Expansion used the earlier 770-target probe. For its graph check, the planetary settings and two trigger records were filled from the later run after matching the recipe, machine, item, planet, shipment and non-trigger technology data.

The probe traced 2,891 technologies, 12,973 recipe records, 3,510 entity records and 54 planets. Each full route covers 82 distinct laboratory inputs, 33 distinct cargo types, nine summons and 11 expedition destinations. The recipe counts refer to one route selected by the solver. Other alternatives can work. Both complete profiles also passed the separate static check for all 16 visible Resonance recipes including the optional data center and black hole branches.

## Places where progress can appear stuck

- **Athos.** Mine the compressed carbon rock, work through diamond crushing and make a big crusher. This opens particulate science. Fifteen technologies in the tested route use it, even though the ignition tree does not directly require its unlock.
- **Linox.** The host cancels landing-site research without a stationary platform and hub at Linox. Two runs without the platform stopped here, leaving 11 targets open including the cancelled technology. After placing a test platform at Linox, the queue accepted the research.
- **Rabbasca Underground.** The stabilizer creates the first collector pylon. The fourth power spike unlocks manufacturing more pylons. Requiring the crafting recipe for the first anomaly would produce a false cycle.
- **Gaia.** Collect knowledge and use an alien terminal to unlock the bio-chamber. The recovery route can provide an alien seed and a resonance data sample. Keep one sample in the synthesizer loop.
- **Certification.** A singularity lab in zero gravity accepts Q, H and Beetlejuice cards together. The standard cost is 40 of each. Construction of the EI black hole is optional. The black hole destination on the deep-space chart is a separate requirement.

## From ignition to victory

Razi 3.8.3 checks five shipments. The final delivery checks ignition, the witness technology, all nine actual Nexus victories, a powered radar on a planet in each of seven systems, visits to every chart target and a constructed Dyson receiver. These checks come from the host's Convergence stage logic, manifest, expedition tracker and Nexus trial state. Research alone does not satisfy them.

The tested chart included Solar System Edge, Nexus, Shattered Planet, Black Hole Approach, Black Hole, the Skewer shattered planet, the Calidus–Bellicos stargate, both Aegis edges, Aegis Warden and Bellicos Orbit. Use the active campaign chart for the current list.

## What the tests do

The smoke test copies the active mod profile, settings and map. It queues ordinary research using the force API, accelerates progress and checks that each parent is complete. No ordinary research needed the fallback. The probe simulates trigger completions, creates a platform in Linox orbit and records recipe availability during the run. The probe never enables a disabled technology or recipe itself.

The independent solver starts from previously researched technologies and enabled recipes. It adds a product only after satisfying a recipe’s ingredients, unlock and machine category on a compatible surface. It also checks lab input sets, unlocks for locations, mining fluids, ore categories, selected trigger items, natural resources and scripted sources. A technology reached by the accelerated run still needs its production chain in the model. The model accepts a recipe observed at some point in the run, so temporary recipes can contribute to early steps.

Natural deposits, salvage, drops and script-provided structures are assumed available after access to the appropriate location. Travel routes, spoilage, power, machine fluid port layouts, quantities in the player's inventory, random generation, scripted purchases, real combat, deliveries and the final transmission were not played through. The two checks can use different valid orders. An old save with depleted resources or broken scripts may still need attention.

**Negative controls.** Removing the matrix recipe in a copy of the data left 28 goals unreachable, including ignition. Removing H from all laboratory input lists blocked exactly certification and ignition. Neither control changed a mod or a save.

## Repeat on a copy

Run these commands from the repository in PowerShell. Set `$game` to the Factorio installation directory, `$save` to a save ZIP and `$zip` to the packaged mod. Use the matching full profile. All probe scripts live outside the mod package.

```powershell
python -B tools/smoke.py --game $game --save $save --zip $zip --route dist/route.json.gz
python -B tools/reachability.py dist/route.json.gz
python -B tools/reachability.py dist/route.json.gz --optional
python -B tools/reachability.py dist/route.json.gz --explain t:rxr-certification
```

The default solver requires observed unlocks. The optional run allows static unlocks outside the simulated route. Use `--no-uk` with the smoke test to exclude the Ukrainian translation in the disposable copy. The compressed trace is local diagnostic data. Keep it out of release archives.
