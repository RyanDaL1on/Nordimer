# Nordimer handoff

**Art direction is dark Gothic fantasy.** Read the visual guidance in README.md. The simplified Watchman, Tar and Nordimer with clearer faces are live in Game/gothic.gd. Preserve their proportions and compare future changes at gameplay size. Morwen lives in the southern fen (room 9). Review fen_test.gd and the tome and mending migration tests before changing saves.

Read [README.md](README.md) first. Work in `C:\Users\ryanm\Downloads\Nordimer` on `RyanDaL1on/Nordimer`, branch `nordimer-prototype`. Check `git status -sb` before editing. Launch with `Play.cmd` or Godot 4.8 Standard and `Game/project.godot`.

This is a playable pixel-art prototype with story saves, Flat World, a Q lab, hand-specific combat, survival, deer and Tar patrols. Preserve the quiet HUD, eight-way mouse aim, independent WASD movement and existing saves. Ask before downloading anything. Follow Ryan's latest request. The roadmap is optional.

Run the README checks, review the diff, commit and push relevant files to the prototype branch, then report the tests, commit and any limitations.

## Valley integration
See [development checklist](DEVELOPMENT.md), [route map](Images/World/ValleyRoads.svg) and [balance table](ValleyBalance.csv). Optional save fields include foraging, wayfarers, mayor, brood and restored. Room 10 is the web hollow. The flute is implicit in brood.slain. Test fixtures use a separate campaign instance. Run survey.gd with rendering and --disable-vsync for 120 frames at spawn, or append -- --preview for staged route, bridge and forge captures. Use the README APPDATA redirection for testing.
