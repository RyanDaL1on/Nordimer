# Nordimer

**Playable Windows prototype | Godot 4.8 Standard | GDScript | 18 December 2026**

Nordimer is a top-down pixel-art vampire-hunting adventure with roguelite design goals. The current build lets you explore the homestead and Candleville, fight patrolling Tar, hunt deer, test equipment and spells, and save a campaign. Explore the skull crypt north of home to claim Frostbrand. The story, wider economy and endgame are still in design.

[Quick handoff for another chat](HANDOFF.md) | [Playable branch](https://github.com/RyanDaL1on/Nordimer/tree/nordimer-prototype) | [Master document](https://docs.google.com/document/d/1NXr9b1nVzY0Jk_psBLPXyt1VmnCaoPXWalsMmv-pTkQ/edit) | [Earlier playtest notes](Playtest.md)

![The cottage and the first stretch of forest trail](Images/Homes/CottageRoof.png)

## Valley chapter playtest

[Full valley map with spoilers](Images/World/Tillia.png) · [Scalable map](Images/World/Tillia.svg) · [Balance and acquisition table](ValleyBalance.csv) · [QA and remaining work](DEVELOPMENT.md)

- **E** speaks to Enid east of the cottage or Venn on the north village road. Follow each six-stop trail and rotate its vane with E. **J** opens the journal. Bread and coins land at the sites even with full pockets.
- Candleville residents stay behind their counters. Press **E** for stock and **1** or **2** to buy within five seconds. Visit the furnisher for home upgrades, Oren for arms and armor, Iva for herbs and salve, Linn for food, [Eda](Images/World/Eda.png) for potions and the mayor for rare equipment. **B** sells to Iva or opens [Eda’s exchange](Images/World/Exchange.png). Eda pays one coin per three matching common goods and eight per ruby. Choose by number or cancel with Escape.
- **E** gathers yarrow and iris. **B** in Morwen’s hut grants the rod. At pools or the river press B to cast and again near center. At the kitchenette B prepares a recipe. When multiple recipes or sale items are available, choose by number or cancel with Escape. Morwen can mix medicines. Use food from inventory with E.
- Blue skull stones lead to [Frost Crypt](Images/World/FrostRoad.png), amber to [Horned Vault](Images/World/AmberRoad.png). North of town enter the hollow from the south. Strike the silk or burn it. Dodge Veyra’s rush and leave venom pools quickly. Ice interrupts attacks. Victory grants 15 stamina capacity and the flute. Press E at the [bridge](Images/World/Span.png) to reach the checkpoint.

### Pockets and interaction

Matching coins, gems, food, medicine, fish, herbs, fangs and bones stack automatically. Drag a stack to move all of it. Right-click to drop one. Purchases and crafting consume only what they need. Weapons, keys and armor stay separate. Dim white highlights indicate nearby interactions. Use E for the highlighted object or B for cooking, fishing and trade.

On the blue road, two Tar spear fighters and one archer rush out of cover once per campaign. The [sealed funeral cart](Images/Interface/BellSeal.png) is part of Enid’s bell quest.

Drag ready-to-eat food, a salve, tonic or elixir into either hand. Close inventory and click the corresponding mouse button to use one serving. A full hunter keeps the serving if it would have no effect. Raw venison and ingredients still need preparation. Matching pickups refill the equipped stack.

Three roaming Tar bands patrol the western woods, northern forest and southeast. West watch and North watch each have four spear guards, two archers and a chest. Press E beside the chest to transfer loot. Sleep brings the guards back. Each chest retains the items you left in it.

### Field notes

The northwest monastery grants Ward and 10 additional stamina capacity when its braziers are lit in order. The drowned shrine teaches Lantern. Learn each at the home tome and choose three spells to remember. Type Ward after F to spend 20 stamina for six seconds of protection against one damage point. Lantern lights the way for 45 seconds. Watch for grey wolves flanking in the woods and bog leeches lunging at close range.

[Village](Images/World/SurveyVillage.png) · [Marsh](Images/World/SurveyMarsh.png) · [Monastery](Images/World/Vigil.png) · [Ice gallery](Images/Dungeons/Reliquary7.png) · [Fireball passage](Images/Dungeons/Reliquary8.png)

## Start here

1. On Ryan's PC, open `C:\Users\ryanm\Downloads\Nordimer` and double-click [Play.cmd](Play.cmd). The launcher resolves both the engine and project relative to its own folder. It reports a missing engine or project before starting.
2. On another computer, check out the **nordimer-prototype** branch. With Godot 4.8 Standard already available, import [Game/project.godot](Game/project.godot) and press **F5**. The portable engine is local only. Ask Ryan before downloading software, assets or dependencies.
3. Choose **Flat World** for experiments that can be discarded. Choose **Continue** to resume the campaign, or **New Game** to create one. Replacing a save requires confirmation with No selected by default.
4. Use the mouse or arrow keys and Enter in the menu. Escape closes the active overlay or returns to the menu. Running [meadow.tscn](Game/meadow.tscn) directly bypasses the menu.

**First five minutes.** In Flat World, walk left to the sword, right to the scroll and north to the helmet. Press E near an item to pick it up. Open I, move the sword to a hand, equip the helmet and try that hand's mouse button. Use E at the tome south of spawn, learn Fireball and select a memory slot. Press Q and drag a Tar onto the grass. Close Q, aim, press F and type Fireball. Press R to reset the experiment.

In the campaign, approach the door on the right side of the cottage. Press E near the door, then walk left through the opening. Pick up the bread near the bed. Walk south through the gap to leave. Follow the dirt trail east and then north to reach Candleville. The lab can supply test equipment here too. **Campaign lab edits are saved.**

### The expanded valley

[Valley overview](Images/World/Overview.png) and [webbed hollow](Images/World/Hollow.png)

The main road runs 6,052 pixels from the cottage through the village clearing to the bridge. At 67 pixels per second, following the centerline takes about 90 seconds. The western and northern ridges wind along the land boundary. The river bends around the east and south. North of town at (2370, −3470), enter the ring of boulders from the south. Walk north into the cave mouth to enter Veyra’s den.

The first load of an older valley regenerates the woodland and relocates the two distant camp patrols. Room IDs, quest completion, dungeon loot, inventory and equipment remain in the save. Custom props after the original cottage markers are retained where the new terrain permits. Older world coordinates can lead to different surroundings.

Nordimer wears a linen shirt, belt, dark trousers and leather boots. His legs use separate hip, knee, heel and toe positions for eight travel directions. Mouse aim controls the upper body. The [Tar archer](Images/Characters/Longbow.png) uses the same arrow artwork while aiming and in flight.

## Design direction

**Nordimer is a dark Gothic fantasy game.** Carry that mood through character art, architecture, lighting, equipment, menus and future edits. Favor grounded proportions, angular silhouettes, worn iron, aged bone, frayed cloth and damp stone. Use cool shadows and restrained highlights from moonlight, fire or magic. Preserve enough contrast to read faces, weapons, attacks and paths at gameplay size.

Avoid cartoon proportions, oversized heads and eyes, toy-like weapons, candy colors and glossy surfaces. Review character changes as actual pixel sprites at gameplay size and enlarged. Keep the current in-game designs until Ryan approves replacements.

Nordimer inherits his late father's property in Tillia. Three Rulers of the Night have cast the land into endless night. The intended journey is to protect the nearby village, explore dangerous places for equipment and magic, defeat the rulers and restore the family home. The house supports healing, storage and upgrades. This premise guides the work. The current New Game goes directly to the cottage without an introduction.

The [menu](Images/Interface/ScriptMenu.png), panels and dialogue share the Gabriola script face with local serif fallbacks. The [village](Images/World/VillagePlan.png) has individual roof profiles and shop fronts. The [stilt hut](Images/World/Fen.png) sits in a larger fen that reaches the southern riverbank. Older saves retain collected lily indices as the remaining flowers move to their new pools.

### Campaign activity and movement

Nordimer activates a rectangle twice the normal view width and height, about 835 by 470 world pixels centered on him. Lab zoom and camera detachment do not enlarge it. Distant scenery retains its position and collision data. Tree and prop graphics are created on approach and released on departure. Enemies retain their state but stop moving, attacking and drawing outside the rectangle. The terrain remains visible, so zoomed-out views show the road and foundations of the landscape without distant actors. Flat World keeps its lab behavior.

The [southern marsh](Images/World/MarshBank.png) meets the river. Older outdoor saves remove generated shore trees and relocate conflicting custom scenery to the northern margin of the fen. Village interiors keep their previous room IDs.

Check the [walk](Images/Characters/Walk.png) and [punch](Images/Characters/Punch.png) sheets for boot direction, arm placement and a single attacking hand.

### Principles to preserve

- **Keep the screen quiet.** Highlight the aimed interaction with a subtle glow, aim with the red dot, fatigue through breathing, wounds on the sprite and armor damage on the armor. Avoid enemy health bars, repeated instructions, pickup banners and success or failure messages.
- **Show attacks through movement.** Use a moving weapon, brief blade trails, impact flashes and spear smoke. Keep the actual hit cone and collision shapes invisible. Empty hands animate from the shoulder.
- **Separate aim from travel.** The head and torso select eight 45-degree sectors around the mouse. Feet follow WASD independently. Exact aim drives the dot and attacks. Keep sleeves attached, boots under the hips and grips tied to animated hands. Draw far-side props before the actor so blades do not cross his back.
- **Maintain the pixel scale.** Use a 480 x 270 logical canvas with integer scaling, nearest filtering and the compatibility renderer. The default window is 1440 x 810. The 64 x 64 sprite cells occupy 32 world units. Check the [face](Images/Characters/Idle.png), [helmet](Images/Characters/Helmet.png) and [walk cycle](Images/Characters/Walk.png) at normal zoom and enlarged.
- **Make the terrain readable.** Keep the forest dense around a clear route. Use trampled dirt, joined crossroads, brown muddy banks, moving water and silhouettes that separate the player from scenery. Block trunks at foot level, allow passage behind the crown and fade obstructions. Keep Nordimer visible along the front and east walls of buildings.
- **Keep experiments separate.** Shared systems belong in both modes when appropriate. Flat World is disposable and grants infinite health. Story mode has consequences. Preserve older saves and keep unrelated player changes intact.

## Controls

| Input | Behavior |
| --- | --- |
| WASD | Walk in eight directions. Opposing inputs cancel. |
| Mouse | Aim independently of walking. |
| Shift | Sprint using stamina. |
| Space | Dodge along movement, or toward aim when stationary. |
| Left / right mouse | Use the matching inventory hand. An empty hand punches. The two hands share attack recovery. |
| E | Use nearby loot, doors, furniture, merchants, chests, the broken bridge and puzzle stones. The red dot helps choose among nearby targets. Opening and walking through are separate actions. |
| I | Open or close inventory. Hover over gear, pockets or spell memory to read the name. Drag items or select an item and then a compatible slot. Right-click a carried or equipped item to drop it. Hover over pocketed bread or roast and press E to eat. |
| F | Begin a memorized spell. Press F once, then type the full word Fireball or Ice, including the initial letter. Type the name without pressing Enter. Backspace edits, Escape cancels. A wrong prefix fizzles and releases movement immediately. |
| Q | Toggle the live lab. Attached movement continues while it is open. |
| R | Reset Flat World, including its lab changes. |
| Escape | Cancel a spell or close an overlay first. From gameplay, return to the menu. |

## What works today

### Survival and equipment

Story mode starts with **two health**. The first unprotected hit changes Nordimer's posture and shirt. The second causes a collapse and respawn beside the cottage bed. Health and stamina refill. Inventory and helmet wear survive. A bread slice heals one injury and is kept if already healthy. Exhaustion is separate and recovers through rest or walking.

A fresh iron helmet absorbs two hits. It dents after one and fractures after two. It stays visible and equipped when broken and provides no more protection. Moving it between slots or reloading does not repair it. Flat World still demonstrates helmet wear and knockback.

![Injured Nordimer with a fractured helmet](Images/Characters/Injured.png)


The inventory has helmet, chest, legs, boots, two hands, three pockets and three spell-memory slots. The iron helmet, [bronze faceplate](Images/Characters/Armor.png) and steel-toed boots absorb two hits each in that order. Worn and broken pieces keep their condition through storage, drops and saves. Hover over gear to check its tier. Only armor wears down. Leg armor is still pending. Ruby, key, elixir and fang are collectible test items without active effects. Raw deer meat can be cooked at home.

### Home and Candleville

![Furnished cottage](Images/Homes/Home.png)
![Furniture store](Images/Homes/Furnisher.png)

Stand near a furnishing and press E. Mouse buttons only operate the panel once it opens. Escape closes the panel. The book on the right opens the [spell tome](Images/Interface/Tome.png).

- Drag damaged armor from the bottom row onto the mending bench, or raw deer meat onto the kitchenette. The five-second bar completes automatically and returns the result to the same slot. Closing early or reloading leaves the original item intact. Hover over pocketed roast venison and press E to heal one wound.
- Drag items between the ten chest slots and your gear or pockets. Transfers are immediate. Three starter coins share one [stack](Images/Interface/StackChest.png) in the chest, including when loading a pre-furniture save.
- Choose Sleep at the bed to heal and refill stamina. This replaces all outdoor creatures, including lab additions, with eight spear Tar, three archers and six deer. Loot, equipment and scenery remain. Death and sleep both restore both dungeon garrisons. Death leaves outdoor spawns alone.
- The first west-side building in Candleville has a table sign. Open the east door with E and walk left. Press E near the shopkeeper or counter. Each purchase costs one pocketed coin. The [mending bench](Images/Interface/MenderRanks.png) starts at level 1 and takes five seconds per repair at every level. Buy levels 2 and 3 separately. The bronze chest plate requires level 2. Widow mail dropped by Veyra requires level 3 and absorbs four points. Other current equipment is level 1. A previously upgraded bench starts at level 2. The kitchenette upgrade shortens cooking to three seconds. The chest upgrade adds five slots. Buy up to three bed upgrades for +15 maximum stamina each (90, 105, 120 at base settings). Sleeping refills the increased capacity. Display furniture is decorative.
- The forge faces west. Enter the apothecary, timber cottage, mossy stone house and twin-towered hall from the south. Each curved branch ends at a door. The sword and flask shops each have a wandering resident. The northeast house with a crown belongs to the mayor. Press E inside to speak. Walk south through the floor opening to leave any interior.

### Morwen and the southern fen

Explore south of the cottage and follow [scattered planks](Images/World/Planks.png) southwest to the [crescent-marked hut](Images/World/Fen.png). Approach the east door, press E and walk left. Inside, stand near [Morwen](Images/Homes/Morwen.png) or her cauldron and press E. Click to accept a quest or claim a reward. Escape leaves the conversation.

1. **[Pale as the moon](Images/Interface/Lilies.png)** gives a Foil. Collect one white moon lily from each of the pools far west, far east and southeast of the hut by the river.
2. **Ashes of the hunt** gives an Axe. Speak to Morwen again after collecting the Foil. Gather ash at the Tar campfires southeast of home, northwest of the crypt and southeast of Candleville.

Press E beside each flower or fire. Three dots briefly show progress. Return to Morwen for directions to remaining sites. Each reward needs one free pocket. The optional fen save field tracks the quest stage, collected sites and hut door. Older campaigns get the boardwalk and hut automatically. Custom scenery in the new clearing moves to its edges.

[Watchman, Nordimer and Tar in game](Images/Characters/FenParty.png) use simpler silhouettes and larger color blocks within the existing sprite cells.

### Weapons and spells

The following are default balance values. Reach is in world pixels. Melee resolves once at 35% of the animation against targets within range and angle. The lab's sword time changes armed attack timing. Punches cost 2 stamina, axes 10 and every sword swing 15, including saber, rapier, foil and Frostbrand. A miss still costs energy. See the [spell combat trial plan](CombatTrials.md). Attacks require enough stamina and pause regeneration.

| Attack | Damage | Reach | Animation or behavior |
| --- | ---: | ---: | --- |
| Empty hand | 1 | 21 | Attached punch |
| Iron sword | 2 | 42 | Standard sweep |
| Axe | 3 | 34 | Heavy wind-up and chop, blade oriented down |
| Saber | 2 | 42 | Faster, wider reverse cut |
| Frostbrand | 2 | 46 | Longer sweep with ice crystals. The crystals are visual. |
| Rapier or Foil | 2 | 52 | Narrow forward thrust |
| Fireball | 2 | Projectile | Dissipates in sparks at the camera edge |
| Ice | 1 | Projectile | Freezes a surviving target for two seconds |

Press E at the guarded chest in the Frost Crypt west gallery for Ice. Take the west passage off the Horned Vault trap corridor for Fireball. Each chest stays at one of three locations for the campaign. A [notice](Images/Interface/Discovery.png) confirms discovery even with full pockets. Scrolls go straight to the tome at level 0. At home open the book, click Learn to reach level 1 for free, which fills the first vacant memory slot. Select a slot to move the spell. Only learned, slotted spells can be cast. Return to the book to change slots. Duplicate scrolls grant no extra levels. Older saves keep memorized spells and transfer stored scrolls to the tome. Spell input is case-insensitive. Press F again after a failed cast.

### Skull crypt

![The skull gate](Images/Dungeons/SkullGate.png)

Take the road toward Candleville. At the [faint turnoff](Images/World/Turnoff.png) near (1008, −684), head west and follow the blue flames toward (−617, −2730) through the pines and into the skull’s open mouth. The entrance hall forks west and east. Both paths cross a guard chamber and lead to a pillared hall. Take the north passage to the altar. With a free pocket, aim at the sword and press E to claim Frostbrand. Leave by the south stairs or walk north up the [stairs to the right of the altar](Images/Dungeons/CryptExit.png). Re-entry starts at the beginning. Three one-time coins are split between the side chambers and the central hall.

![Watchman in the entrance hall](Images/Dungeons/CryptHall.png)
![Frostbrand on its altar](Images/Dungeons/FrostAltar.png)

Eight Watchmen guard the crypt including two in the west gallery. Each has four health and winds up before a sword sweep. The shield blocks frontal melee within 60 degrees of the facing direction. Strike from the side or behind, cast through the shield, or attack between 0.50 and 0.86 seconds into the swing. Watchmen deal two points of damage and each Tar deals one. Each point consumes one armor hit before reaching health. Death or sleep restores guards and leaves claimed items collected. Death returns you to the cottage. The campaign saves your location inside the crypt.

[Approved Watchman A and alternate sprites](Images/Concepts/Skeletons.png) · [Inventory hover example](Images/Interface/InventoryNames.png)

### Horned vault and valley landmarks

![Horned skull entrance](Images/Dungeons/VaultGate.png)

Head east from the cottage, then slightly south to the copper skull at (1890, 310). Walk up through the mouth. The first passage leads west. The second bends east. Twelve defenders include Watchmen, spear Tar and bow Tar. Nine [spike pits](Images/Dungeons/SpikeHall.png) vary from 70 to 110 pixels across and 30 to 50 deep. Red slots warn of rising spikes. Wait for them to retract or dodge through.

Use E near each puzzle stone. At the [first gate](Images/Dungeons/Runes.png), match the gold marks. Each turn advances the next rune twice, wrapping around. At the [second gate](Images/Dungeons/Lamps.png), light all six stones. Each press flips nearby lights too. Previously solved gates stay open and unfinished legacy puzzles restart. Each solved gate stays open through saves, sleep and death. Take the [bronze chest plate](Images/Dungeons/VaultAltar.png) from the altar and leave through the [northeast arch](Images/Dungeons/VaultExit.png). Sleep and death restore enemies without duplicating loot.

- Three [Tar camps](Images/World/Watchfire.png) lie southeast of the cottage, northwest of the first crypt and southeast of Candleville. A spearman and an archer patrol each fire. Archers need a clear shot within 202 pixels and must be at least 22 screen pixels inside the viewport to fire.
- Continue east past the vault to the [ruined castle](Images/World/Ruins.png) at (1260, −73). Its east-side [chest](Images/Interface/Cache.png) has steel-toed boots, two coins and a bone. Drag items to take or return them. The bone is a collectible.
- Follow the road through Candleville and around the bend to the [broken bridge](Images/World/Bridge.png) at y = −1060. Walk along the planks to the central break. E inspects the damage and the missing span stops travel. Repairs are not available yet.

### Region and wildlife

- Fallen logs and stone clusters break up the forest away from the trail. The starting valley has a cottage clearing, over a thousand pines, oaks, logs, stumps, crags and smaller stones. Mountains bound the north and west. A river flows south along the east and bends west across the bottom. Some stretches hide the far bank.
- A 6,052-pixel trail connects the house to Candleville and the bridge. Torches mark the road through moonlit trees and drifting fog. The three shops and mayor’s house have interiors. Both private homes have residents.
- Five Tar spear guards patrol randomized routes in designated outlying areas. Nearby players draw pursuit. Guards use local eight-way pathfinding around obstacles and return toward patrol after losing interest. Tar has four health. A spear can hit during its forward thrust.
- Six deer wander at 20 px/s and flee at 56 px/s, with a 0.28 s burst at 88 px/s every 3.5 to 5 seconds while fleeing. Each has two health and drops one raw deer meat on death. Defeated creatures stay gone until sleep. Flat World starts without creatures.

![A deer beside the rough trail](Images/Characters/Deer.png)
![Candleville crossroads and shops](Images/World/Candleville.png)

### Live lab

Press Q. Drag a slider or scroll over its row. Click **Items** to cycle shelves, drag an icon into the world and release on valid ground. Right-click cancels placement. Refill restores stamina and clears exhaustion and dash cooldown. Defaults resets tuning. The capacity slider shows base stamina, and the meter includes bed upgrades. Older saves adopt new defaults only for settings matching the previous defaults. Neither repairs a helmet.

| Tab | Adjustable settings and starting values |
| --- | --- |
| Move | Walk 67, sprint 110, tired 25 and dash 200 px/s. Dash lasts 0.25 s with 0.35 s cooldown. |
| Energy | Base capacity 75, sprint drain 25/s, dash cost 25, recovery 15/s, delay 1 s, exhaustion clears at 40%. |
| World | Pickup radius 29 px, projectile speed 235 px/s, sword time 0.32 s, follow speed 9, camera dead zone 27 x 17 px. |
| View | Zoom 0.1x to 2x in 0.05 steps, default 1.15x. Detach camera to pan with WASD while Nordimer stays put. Follow Nordimer or close the lab to return. |

While detached, drag loose loot or grab scenery at its base to relocate it. Creatures can be placed. They cannot be dragged after spawning. The free camera is an editing view and does not provide remote combat or pickup. Some simulation pauses while detached.

| Shelf | Contents |
| --- | --- |
| 1 | Iron sword, Fireball scroll, iron helmet, Tar, pine |
| 2 | Axe, saber, Frostbrand, Ice scroll, oak |
| 3 | Log, crag, stones, stump, rapier |
| 4 | Ruby, key, coin, elixir, fang |
| 5 | Bread slice, deer, raw deer meat, bronze chest plate, steel-toed boots |
| 6 | Bone |

[Camera preview](Images/Interface/LabView.png) and [wide view](Images/World/Overview.png) show the lab. Screenshots are snapshots of particular builds and may show earlier settings.


## Where everything lives

The **Nordimer folder is the repository root**. The **Game folder is the Godot project root**. In Godot, `res://hero.gd` means `Game/hero.gd` on disk. The local folder holds playable files and reference material. Git records selected changes locally. Pushing publishes those commits to the GitHub branch.

| Location | Purpose |
| --- | --- |
| [Game/](Game/) | Runtime scenes, GDScript, tests, project settings and tracked Godot resource metadata. Keep matching .gd.uid and .import files with their sources. |
| [Play.cmd](Play.cmd) | Windows launcher. Looks for Tools/Godot_v4.8-stable_win64.exe and Game/project.godot. |
| [References/](References/) | IMG_0919 through IMG_0921 cover the original world, house and story. IMG_0148 is the inventory sketch. IMG_0149 shows the expanded starting region. |
| [Images/Concepts/](Images/Concepts/) | Eight dog-soldier studies. [Tar](Images/Concepts/8-Tar.png) was selected. Images/Concepts/tar_sheet.png remains an unused experiment. |
| [Character reference](Images/Concepts/Nordimer%20Junior_%20Moonlit%20Pixel%20Adventurer.png) and [original master PDF](Nordimer%20Master%20Document%201.0.pdf) | Local source art and an earlier design snapshot. The [editable Google Doc](https://docs.google.com/document/d/1NXr9b1nVzY0Jk_psBLPXyt1VmnCaoPXWalsMmv-pTkQ/edit) and its [playtest tab](https://docs.google.com/document/d/1NXr9b1nVzY0Jk_psBLPXyt1VmnCaoPXWalsMmv-pTkQ/edit?tab=t.xlvmvckbpt9x) are separate from Git. |
| [Images/](Images/) | Visual checkpoints including [walk cycles](Images/Characters/Walk.png), [inventory](Images/Interface/Inventory.png), [door perspective](Images/Homes/Perspective.png), [trail](Images/World/Trail.png), [wide river](Images/World/River.png) and [narrows](Images/World/Narrows.png). Runtime art is largely drawn in code. Editing screenshots does not change the game. |
| [Playtest.md](Playtest.md), README.md, [HANDOFF.md](HANDOFF.md) | Earlier notes, current project guide and short context for a new chat. Use the latest user direction for intended behavior and the code and tests for actual behavior. |
| Tools/, Game/.godot/, Builds/ | Local engine, generated Godot cache and build outputs. Excluded by [.gitignore](.gitignore). A fresh clone requires an available engine. |
| .git/ | Local branches, commits and remote configuration. Use Git commands to inspect or change history. |

### Runtime map for developers

| File | Responsibility |
| --- | --- |
| [main.tscn](Game/main.tscn), [main.gd](Game/main.gd), [title.gd](Game/title.gd) | Boot, title menu, mode selection, overwrite confirmation, save validation, disk writes and exit handling. |
| [meadow.tscn](Game/meadow.tscn), [meadow.gd](Game/meadow.gd) | Flat World and shared systems. Owns hero, gear, camera, lab, stamina, combatants, damage, spatial index, movement and draw order. |
| [campaign.gd](Game/campaign.gd) | Extends meadow.gd. Builds the region, places patrols and wildlife, checks doors and collision, switches rooms, respawns Nordimer and serializes state. |
| [furnishings.gd](Game/furnishings.gd), [house_panel.gd](Game/house_panel.gd) | Indoor props, NPC animation, interaction distances, storage, timers and purchases. |
| [vault.gd](Game/vault.gd), [landmarks.gd](Game/landmarks.gd), [archer.gd](Game/archer.gd) | Room 8, gates, traps, campfires, bridge, ruined keep and Tar bow combat. |
| [crypt.gd](Game/crypt.gd), [skull_gate.gd](Game/skull_gate.gd) | Room 7 floor, pillars, altar, soldier posts and mountain entrance. |
| [watchman.gd](Game/watchman.gd), [skeleton_art.gd](Game/skeleton_art.gd) | Watchman combat and sprite. Run skeleton_preview.gd with rendering enabled to regenerate the comparison sheet. |
| [night.gd](Game/night.gd) | Campaign lighting, torch shadows, window spill and drifting fog. |
| [valley.gd](Game/valley.gd), [current.gd](Game/current.gd) | Region geometry, river banks, road curves, terrain textures, mountains and moving water streaks. |
| [cottage.gd](Game/cottage.gd), [pine.gd](Game/pine.gd) | Projected buildings, doors, room and bed. Pine also draws other scenery, culls distant props and handles fading. |
| [hero.gd](Game/hero.gd), [sheet.gd](Game/sheet.gd) | Pixel rows, stride poses, arm anchors, injury, helmet variants and sprite-sheet generation. |
| [gear.gd](Game/gear.gd), [inventory.gd](Game/inventory.gd) | Pickup IDs, slot compatibility, transfers, consumables, helmet wear, hand-specific attacks, spells, effects and inventory input. |
| [gothic.gd](Game/gothic.gd), [stonework.gd](Game/stonework.gd) | Layered character sprites and torchlit [dungeon](Images/Dungeons/Undercroft.png) stonework |
| [tar.gd](Game/tar.gd), [deer.gd](Game/deer.gd) | Tar patrol, line checks, detours, spear timing and animation. Deer extends Tar with fleeing, different art and a meat drop. The shared dogs array includes both species. |
| [lab.gd](Game/lab.gd) | Panel, tuning defaults, camera mode, placement, item shelves and drag operations. |

**When extending the game**

- For a new item, connect its name, icon, pickup, slot rules and use behavior in gear.gd. Add the corresponding lab entry, name and preview. Test duplicates, both hands where applicable, and save/reload. Loot keys may include a unique suffix after a vertical bar.
- For scenery, keep the drawing, placement restrictions, collision footprint, spatial index and enemy navigation consistent. Movement tests the feet, 13 pixels below the actor origin. Reindex moved props. Verify draw order from both sides and keep doorways clear.
- For creatures, update spawning, combat, navigation, rendering and room serialization together. Test both fresh and continued games. A new default spawn must not reappear every time a defeated creature's save loads.
- For UI, check inventory, casting and lab input priority before sending mouse events to combat. Check attached and detached cameras, including 0.1x zoom. Keep lab tools out of the regular HUD.
- When changing controls or persistent state, update tests and this guide. Regenerate the relevant previews deliberately. Preserve original sketches and concepts.

## Campaign saves and recovery

The campaign uses one local binary Godot save, `user://campaign.save`. On a normal Windows launch this is usually `%APPDATA%\Godot\app_userdata\Nordimer\campaign.save`. A shell that redirects APPDATA uses a different directory. Two launches can therefore show different Continue states.

The campaign autosaves about every two seconds, on focus loss, on return to the menu and on normal window close. The writer checks a temporary file before renaming it. A confirmed replacement copies the old save to `campaign.save.bak`. This is a single overwrite backup. Regular autosaves do not create an archive.

- **Restore progress** by closing the game, copying the current save somewhere safe, then copying the desired backup into the same folder as `campaign.save`. Preserve the backup itself.
- **Restore code** using Git history. Changing commits does not rewind player data. Test historical builds with separate save data to prevent an older build from overwriting progress.
- **Current schema** uses save version 1 and campaign region revision 5. main.gd checks the outer format. campaign.gd handles older region data in resume_game. Review both before changing keys.
- **Persistent data** includes the active room, door state, position, aim, health, stamina, equipment and wear, pockets, spell memory, lab tuning, loot IDs, scenery, surviving creatures, patrol routes and waypoints. Indoor and outdoor contents are stored separately. Optional ruin_chest, runes and lamps store the independent cache and puzzle progress. The optional crypt_valley flag records the one-time forest update. Optional room_id, rooms, chest and upgrades fields preserve village visits and furniture progress. Temporary attacks, projectile flight, pursuit timers and detached camera state reset.

## Test and inspect a build

From the repository root in PowerShell, run the twenty-seven suites with the local console executable. Substitute the full path to an existing compatible executable on another machine. Tests run in separate processes. The menu suite uses its own uniquely named save. This block temporarily routes logs and test saves to the ignored Tools folder, then restores the shell's normal APPDATA setting.

```powershell
$godot = '.\Tools\Godot_v4.8-stable_win64_console.exe'
$suites = 'test','gear_test','lab_test','combat_test','forest_test','menu_test','valley_test','survival_test','wildlife_test','house_test','crypt_test','balance_test','expansion_test','gothic_test','fen_test','activities_test','brood_test','crossing_test','parish_test','trade_test','wayfarers_test','beast_test','charms_test','reliquaries_test','night_test','wilds_test','polish_test','frontier_test'
$originalAppData = $env:APPDATA
try {
    $env:APPDATA = Join-Path $PWD 'Tools'
    foreach ($suite in $suites) {
        & $godot --headless --path Game --script "$suite.gd" --quit-after 60
    }
} finally {
    $env:APPDATA = $originalAppData
}
```

Look for a pass message from **each** suite. Godot can print a script error or failed assertion even if the process exits successfully. A timeout without a pass needs investigation.

| Script | Main coverage |
| --- | --- |
| expansion_test.gd | Nearby interactions, village and wilderness interactions, archers, traps, puzzle traversal, rewards and saves |
| fen_test.gd | Fen approach, hut entry, quests, reloads, full pockets and weapon rewards |
| gothic_test.gd | Full pockets, tome learning and memory, mending tiers and old saves |
| balance_test.gd | Deer bursts, stamina costs, armor drops, screen limits, bed tiers and older tuning |
| crypt_test.gd | Inventory names, legacy terrain, both routes, Watchman combat, altar, sleep, death and saves |
| house_test.gd | Older save defaults, stations, storage, sleep, purchases and village room reloads |
| test.gd | Movement and all 64 aim/travel combinations |
| gear_test.gd | Pickup, slot rules, helmet, casting, weapon behavior and axe orientation |
| lab_test.gd | Live tuning, reset, placement, zoom, free camera and relocation |
| combat_test.gd | Attack reach, single-hit timing, punch, dodge and spear |
| forest_test.gd | Trunk collision, canopy clearance, fading and punches |
| menu_test.gd | Continue, isolated Flat World, replacement cancellation and backup |
| valley_test.gd | Clear route, boundaries, building depth, door and saved interior |
| survival_test.gd | Helmet persistence, injury, bread, indoor and outdoor death, pursuit |
| wildlife_test.gd | Patrols, aggression, hand input, deer drops and persistence |

For a visual check, run a supported suite with a rendering window and the preview argument. These commands write categorized PNGs under Images/ using Game/preview_path.gd. Review the diff before committing.

```powershell
& $godot --path Game --script valley_test.gd --quit-after 120 -- --preview
& $godot --path Game --script sheet.gd
```

Walk.png contains eight stride frames per row, starting east and proceeding clockwise. Manually check the feel of movement, attack readability, tree occlusion, zoom, frame rate and transitions. The automated suites cannot judge those qualities.

## GitHub and project history

**Remote** [RyanDaL1on/Nordimer](https://github.com/RyanDaL1on/Nordimer) named `origin`. **Working branch** [nordimer-prototype](https://github.com/RyanDaL1on/Nordimer/tree/nordimer-prototype), tracking `origin/nordimer-prototype`. Open that branch directly on GitHub. The original survival milestone was [7991625](https://github.com/RyanDaL1on/Nordimer/commit/7991625).

Before editing, inspect the checkout and any existing work.

```powershell
git status -sb
git remote -v
git branch -vv
git log -10 --oneline
```

If the active branch or remote differs, establish why before publishing. Preserve unrelated local changes. Review and stage the specific files that belong to the update. The following example publishes a documentation update.

```powershell
git diff
git add -- README.md HANDOFF.md
git diff --cached --check
git diff --cached
git commit -m "Refresh the Nordimer project guide and chat handoff"
git push origin nordimer-prototype
git rev-parse HEAD
git ls-remote origin refs/heads/nordimer-prototype
git status -sb
```

The two hashes should match after a successful push. If the remote has diverged, inspect the differences before integrating. Avoid force pushes or destructive resets. A GitHub push records committed source, references and selected previews. Local saves, ignored files and live Google Docs edits travel separately.

### Useful checkpoints

| Commit | What changed |
| --- | --- |
| 86648c4 and 304a6af | Independent eight-way movement, leather legs and sleeve alignment |
| bfcf1f2 through 0515980 | Inventory, pickup glow, Fireball, hand anchors and iron helmet |
| cb0dd50 through d0495eb | Lab, dog concepts, Tar, melee and collidable pines |
| 228d914 | Menu, protected campaign save and Flat World separation |
| fdcc798 and bb52adf | Cottage, interior, Candleville, forest and flowing river |
| 929064d and abce108 | Expanded lab, weapons, scenery, Ice, free camera, zoom and axe facing |
| 7991625 | Two-hit survival, bread, helmet wear, hand controls, deer, patrols and worn trails |

Use `git show --stat 7991625` to inspect a milestone or `git diff bb52adf..7991625 -- Game/campaign.gd` to compare one file without changing the working copy.

## Work still open

These are directions and known gaps, not a task queue for the next chat. Confirm the next feature with Ryan.

- **Survival loop.** More armor types, recipes and a renewable coin supply remain open. Death retains items.
- **World atmosphere.** Spell lighting and audio remain open. Audio was explicitly deferred.
- **Settlement and progression.** More dialogue, wider trade, further quests, village defense, the rulers, dungeons and story sequences remain open.
- **Balance and production.** Playtest patrol placement, combat feedback, resource scarcity and performance on larger maps. No release build is included in Git.
