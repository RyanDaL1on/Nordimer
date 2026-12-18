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
