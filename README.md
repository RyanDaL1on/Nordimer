# Nordimer | Movement prototype 0.1

Double-click Play.cmd on the development PC. On another PC open Game/project.godot in Godot 4.8 Standard and press F6 with meadow.tscn open or F5 to run the project. The engine and export templates are local tools excluded from Git.

![Meadow preview](Preview.png)

| Control | Action |
| --- | --- |
| WASD | Walk, including diagonals |
| Mouse | Aim independently. The red dot shows the exact heading. |
| Hold Shift | Sprint |
| Space | Dodge along movement or toward the aim point while stationary |
| R | Reset the clearing |

Sprint and dodge share hidden stamina. Exhaustion slows Nordimer and triggers heavy breathing. Rest or walk to recover. The camera follows after leaving a small central rectangle. The grassy boundary is temporary.

Game/hero.gd draws the pixel character. Game/meadow.gd contains the seeded clearing, input and movement. From Game run `godot --headless --script test.gd` with the Godot executable on PATH to check movement.

The photos, character concept and master document are design references. This build has no permanent world layout, combat, or inventory.

## Eight-direction movement

Mouse aim selects one of eight head and torso poses centered 45 degrees apart. The red dot retains the precise angle. While moving, the legs follow travel independently. Try holding D and circling the mouse around Nordimer.

Walk.png shows the aligned walk cycles in 32 x 32 cells. Rows run clockwise from east through southeast, south, southwest, west, northwest, north and northeast. Columns are the eight stride frames. Run Godot with --path Game --script sheet.gd to regenerate the sheet from the live sprite code.

## Sword and Fireball

Walk left to the sword, right to the scroll or north to the iron helmet. Move the helmet from a pocket to Helm to wear it. Press E inside the white glow. I opens or closes inventory. Drag the sword to either hand or click the sword and then a hand. Right-click in the meadow to swing.

The Fireball scroll occupies one pocket and automatically fills a memory slot. Aim with the mouse, press F, then type Fireball. The final letter launches the projectile. A wrong letter immediately ends casting. Smoke fades over 1.45 seconds. Press F to retry. Escape cancels. R resets the entire playground including items.

Run Godot with --headless --path Game --script gear_test.gd to test interactions.

## Live lab

Press Q in the meadow to toggle the side panel. Drag a slider or scroll over its row. WASD remains active. Drag a sword, scroll or helmet onto grass to place another copy. Right-click cancels the drag. I closes the lab and opens inventory.

Move uses pixels per second and seconds. Energy controls stamina costs and exhaustion. World covers pickup range, attacks and camera behavior. Refill resets exhaustion, stamina and dash cooldown. Defaults restores all tuning. Changes last until R or restart. Run Godot with --headless --path Game --script lab_test.gd for lab checks.

## Tar combat lab

Press Q and drag Tar onto the meadow. Tar only spawns through the lab. R resets the entire playground. Right-click with an iron sword in either hand for 2 damage across a 42-pixel swing marked by a fading blade trail. With empty hands, right-click for 1 damage within 21 pixels. Tar has 4 HP. Each attack checks the center of each target once, 35% through the swing.

Watch Tar draw back and sidestep before the spear extends. Smoke marks the tip of the thrust. A hit flashes Nordimer red and pushes him back without costing life in the lab. Tar flashes red and briefly shows remaining health when struck. Run Godot with --headless --path Game --script combat_test.gd to verify.

## Pine grove

Walk northwest to the grove. Trunks block walking, dashing, knockback and enemy movement. Crowns fade as Nordimer passes behind them. Drag Pine from the Q panel to place more trees. Reset with R. Run Godot with --headless --path Game --script forest_test.gd to check collision and canopy behavior.
