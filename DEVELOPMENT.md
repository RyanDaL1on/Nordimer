# Valley development checklist
Baseline 5ea4586. Master pp. 5–6 specifies a skull-backed spider and bridge flute. Use the existing web hollow and stop at a sealed checkpoint. Preserve current death rules and room IDs.
- [x] Inspect rendered cottage and valley generation. 120 uncapped post-draw frames took 17732 ms. Mountain strips share a single world-sized draw list. Both skull gates lack connecting trails.
- [x] Cull ridges, mark dungeon routes and verify old generated trees.
- [x] Integrate field discoveries, activities, journal, boss and bridge.
- [ ] Review settlement, combat variety, equipment and remaining chapter scope.
- [ ] Run regression suites, compare renders, update balance data and verify remote.
- [ ] Ordinary full campaign playthrough and duration validation.

## Results
All 15 original and 5 added Godot suites passed headless. The new suites cover encounter phases, trail rewards, gathering and cooking, merchant and armor behavior, and bridge progression. Scripted checks use direct positioning and state changes. The integrated run produced no script errors or warnings. Moving Venn off the road fixed a traversal assertion. Creating gravel tiles in _ready eliminated 39 leaked canvas objects in the menu test.

On the local RTX 3060 Laptop GPU, uncapped cottage runs measured 17732 ms before and 12543 ms after partitioning for 120 frames including a readback. Sandbox logging and shader-cache writes failed in both timing runs. The later gravel lifecycle fix was tested headless. Profile again with a normal window, measure memory and inspect full-world drawing costs. Stable 60 FPS remains unverified.

## Open
- Complete an ordinary save playthrough, verify retry and progression across deaths and measure first-hour pacing. Review placement around old custom props.
- Expand beyond the two spider types. Add further tactical encounters and interior secrets, improve village yards, vary quest activities, review balance and check animation at enlarged scale.
- Validate the acquisition table and publish to the requested Sheet once authorized. The live spreadsheet was unchanged.
- Original campaign lab edits remain persistent. Keep test work isolated. Audio remains deferred.
