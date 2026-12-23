# Nordimer handoff

Read the [design philosophy](README.md#design-philosophy) before planning changes. Protect the exploration, discovery, combat, treasure and magic loop. Keep furniture progression and Veyra as the sole starting boss. Preserve quiet space.

**Art direction is dark Gothic fantasy.** Read the visual guidance in README.md. The simplified Watchman, Tar and Nordimer with clearer faces are live in Game/gothic.gd. Preserve their proportions and compare future changes at gameplay size. Morwen lives in the southern fen (room 9). Review fen_test.gd and the tome and mending migration tests before changing saves.

Read [README.md](README.md) first. Work in `C:\Users\ryanm\Downloads\Nordimer` on `RyanDaL1on/Nordimer`, branch `nordimer-prototype`. Check `git status -sb` before editing. Launch with `Play.cmd` or Godot 4.8 Standard and `Game/project.godot`.

This is a playable pixel-art prototype with story saves, Flat World, a Q lab, hand-specific combat, survival, deer and Tar patrols. Preserve the quiet HUD, eight-way mouse aim, independent WASD movement and existing saves. Ask before downloading anything. Follow Ryan's latest request. The roadmap is optional.

Run the README checks, review the diff, commit and push relevant files to the prototype branch, then report the tests, commit and any limitations.

## Valley integration
See [development checklist](DEVELOPMENT.md), [route map](Images/World/ValleyRoads.svg) and [balance table](ValleyBalance.csv). Optional save fields include foraging, wayfarers, mayor, brood and restored. Room 10 is the web hollow. The flute is implicit in brood.slain. Test fixtures use a separate campaign instance. Run survey.gd with rendering and --disable-vsync for 120 frames at spawn, or append -- --preview for staged route, bridge and forge captures. Use the README APPDATA redirection for testing.

## Night and wilderness update
Use the [world atlas](Images/World/Tillia.svg) for the complete valley layout. From repository root run Godot with --headless --path Game --script res://atlas.gd then node Cartography/atlas.cjs with the existing local Sharp installation. Game geometry supplies the roads, river, boundary samples and wayfarer stops. Check hand-placed labels when moving landmarks. Run field_survey.gd with --disable-vsync to regenerate stationary captures.

Campaign keys now include wilds, beasts, silk_reward and reliquaries. Beast records append species and home position to the original eight fields. Spell chests use the tome as their claim record. Avoid assuming the outdoor enemy count is 17. There are now 46 before kills and the once-only ambush. Preserve the restored checkpoint boundary.

The two Tar watch chests use tar_caches and stack dictionaries 3 and 4. Stackable consumables share inventory counts across hands and pockets. Mountain edges derive from the same seeded peak generation as the drawing code. Run frontier_test.gd with -- --preview for hand, ridge and watch renders.

The adventure flag marks converted supplies and new quest guards. Quest stages 0, 1, 2 and 6 represent unknown, accepted, recovered and returned. The amber field persists awakening and the remaining reprieve. Older finished quests remain complete. Incomplete errands restart as accepted quests.

The deep_fen save flag tracks the first Tar patrol relocation. Keep the fen door and fire coordinates in fen.gd and landmarks.gd aligned with the generated atlas. Trade prices live in parish.gd and activities.gd. Run trade_test.gd for patrol migration and Candleville purchases and exchanges.
