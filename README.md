# Nordimer

The playable game and its history live on [nordimer-prototype](https://github.com/RyanDaL1on/Nordimer/tree/nordimer-prototype). This branch is separate from main. On the development PC double-click Play.cmd. On another machine use Godot 4.8 Standard, import Game/project.godot, and press F5. Tools and export templates are excluded from Git.

![Main menu](Menu.png)

## Start here

- New Game opens the campaign homestead without an intro. Existing progress requires a Yes confirmation. No is preselected.
- Continue loads the local campaign. It is disabled until a valid save exists.
- Flat World launches the experimental meadow with all three pickups and the pine grove. It never updates the campaign.
- Use the mouse or arrow keys and Enter. Esc closes the current overlay or returns to the menu. Q opens the lab in either mode. R only resets Flat World.

## Saves and developer handoff

Game/main.tscn starts main.gd, which owns menu transitions and the single local save. title.gd draws the menu. campaign.gd extends meadow.gd with its own initial layout and version 1 snapshot. Extend the campaign layout there. Running meadow.tscn directly bypasses the menu. gear.gd and inventory.gd handle items, spells and melee. lab.gd controls tuning and placement. tar.gd and pine.gd handle enemies and scenery.

The campaign saves every two seconds, on focus loss, on return to the menu and on normal window close. user://campaign.save normally resolves to %APPDATA%\Godot\app_userdata\Nordimer\campaign.save on Windows. Before confirmed replacement the prior file is copied to campaign.save.bak in the same directory. To restore it, close the game, preserve the current file elsewhere and copy the backup to campaign.save. Saves are local and excluded from source history. Position, aim, stamina, cooldowns, equipment, pockets, memory, pickups, trees, lab settings and living enemies persist. Transient effects and attacks reset.

Run the checks from the repository root with the portable editor or substitute your Godot executable.

```powershell
foreach ($suite in 'test','gear_test','lab_test','combat_test','forest_test','menu_test','valley_test','survival_test','wildlife_test') {
    .\Tools\Godot_v4.8-stable_win64_console.exe --headless --path Game --script "$suite.gd" --quit-after 60
}
```

Check each pass message and look for script errors. menu_test.gd uses an isolated test file. Inspect prior milestones with `git log --oneline nordimer-prototype`. To examine a previous build separately use `git switch -c review-build <commit>` in a clean clone. The original master document, character reference, References and Concepts are design sources.

## Playground

![Meadow preview](Preview.png)

| Control | Action |
| --- | --- |
| WASD | Walk, including diagonals |
| Mouse | Aim independently. The red dot shows the exact heading. |
| Hold Shift | Sprint |
| Space | Dodge along movement or toward the aim point while stationary |
| R | Reset Flat World only |

Sprint and dodge share hidden stamina. Exhaustion slows Nordimer and triggers heavy breathing. Rest or walk to recover. The camera follows after leaving a small central rectangle. The grassy boundary is temporary.

Game/hero.gd draws the pixel character. Game/meadow.gd contains the seeded clearing, input and movement. From Game run `godot --headless --script test.gd` with the Godot executable on PATH to check movement.

The photos, character concept and master document are design references. The campaign starts at the woodland cottage.

## Eight-direction movement

Mouse aim selects one of eight head and torso poses centered 45 degrees apart. The red dot retains the precise angle. While moving, the legs follow travel independently. Try holding D and circling the mouse around Nordimer.

Walk.png shows the aligned walk cycles in 32 x 32 cells. Rows run clockwise from east through southeast, south, southwest, west, northwest, north and northeast. Columns are the eight stride frames. Run Godot with --path Game --script sheet.gd to regenerate the sheet from the live sprite code.

## Sword and Fireball

In Flat World walk left to the sword, right to the scroll or north to the iron helmet. Move the helmet from a pocket to Helm to wear it. Press E inside the white glow. I opens or closes inventory. Drag the sword to either hand or click the sword and then a hand. The left and right inventory slots correspond to the left and right mouse buttons. An empty hand punches.

The Fireball scroll occupies one pocket and automatically fills a memory slot. Aim with the mouse, press F, then type Fireball. The final letter launches the projectile. A wrong letter immediately ends casting. Smoke fades over 1.45 seconds. Press F to retry. Escape cancels. In Flat World R resets the entire playground including items.

Run Godot with --headless --path Game --script gear_test.gd to test interactions.

## Live lab

Press Q in the meadow to toggle the side panel. Drag a slider or scroll over its row. WASD remains active. Drag a sword, scroll or helmet onto grass to place another copy. Right-click cancels the drag. I closes the lab and opens inventory.

Move uses pixels per second and seconds. Energy controls stamina costs and exhaustion. World covers pickup range, attacks and camera behavior. Refill resets exhaustion, stamina and dash cooldown. Defaults restores all tuning. Flat World changes last until R or restart. Campaign changes are saved. Run Godot with --headless --path Game --script lab_test.gd for lab checks.

## Tar combat lab

Press Q and drag Tar onto the meadow. The campaign also starts with five Tar patrols on the forest outskirts. In Flat World R resets the entire playground. Click the button matching the hand holding an iron sword for 2 damage across a 42-pixel swing marked by a fading blade trail. With empty hands, right-click for 1 damage within 21 pixels. Tar has 4 HP. Each attack checks the center of each target once, 35% through the swing.

Watch Tar draw back and sidestep before the spear extends. Smoke marks the tip of the thrust. A hit flashes Nordimer red and pushes him back without costing life in the lab. Tar flashes red when struck. Run Godot with --headless --path Game --script combat_test.gd to verify.

## Pine grove

Walk northwest to the grove. Trunks block walking, dashing, knockback and enemy movement. Crowns fade as Nordimer passes behind them. Drag Pine from the Q panel to place more trees. Reset Flat World with R. Run Godot with --headless --path Game --script forest_test.gd to check collision and canopy behavior.

## Campaign homestead

![Cottage and trail](Homestead.png)

The mountain walls bound the north and west. The winding river bounds the east and south. Walk to the cottage door and press E when it glows white. Walk left from the east side through the open doorway to enter. Walk down through the gap in the south wall to leave. The bed is the story respawn point. Pick up the bread slice with E and right-click it in a pocket to heal one injury. More bread is available on the fifth lab shelf. Continue restores the active room, door, and the separate indoor and outdoor item and enemy states.

Follow the dirt trail east, then north to Candleville. Its four homes and two shops are exterior placeholders. Game/current.gd animates the river from north to south and around the bend to the west.

![Candleville](Candleville.png)

Game/valley.gd draws the landscape and defines the bank, Game/cottage.gd draws both sides of the building, and Game/campaign.gd handles collision, transitions and migration from the placeholder clearing. All carried items should use the two-pass draw_held path in gear.gd so the actor occludes far-side props. Enemy health stays internal. The original pixel Tar is active again with procedural animation. The older experimental tar_sheet.png is retained as unused art.

See the [December 18 playtest notes](Playtest.md) for the new weapons, Ice, scenery, detached camera and lab shelves.

![Camera controls](LabView.png)

## Survival

Story mode gives Nordimer two hits. An equipped iron helmet absorbs two additional hits. Dents and fractures stay on the helmet through transfers and saves. A fractured helmet provides no protection. On death Nordimer wakes beside the bed with full health and stamina and keeps his gear. Flat World grants unlimited health. Helmet wear still applies there.

Tar pursues nearby targets and uses local eight-way pathfinding when blocked. The axe winds up for a heavy chop, the saber cuts in reverse, the rapier thrusts and Frostbrand trails ice crystals. The iron sword retains its standard sweep.

## Forest wildlife

Six deer roam the campaign. A deer has two health and drops one slice of raw deer meat. Press E to pocket it. Cooking is planned for later. Tar guards march between waypoints, pursue nearby players and return to patrol after losing the trail. Surviving animals, routes and dropped meat persist across saves. Flat World still starts without enemies. Lab shelf five includes bread, deer and raw meat.
