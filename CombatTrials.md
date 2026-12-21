# Spell combat trials

Start with the current build. Five sword swings consume the starting 75 stamina before recovery. Two iron sword hits kill a four-health guard. Test whether spending 30 on that guard leaves enough energy to escape the next attack.

## Baseline

Use a disposable campaign with 75 stamina, full health, no armor, an iron sword and both spells learned and slotted. Keep zoom, aim distance and movement at defaults. Sleep to reset enemies between runs. Approach from the same direction at walking speed and start timing at first aggro. Include typing, failed casts and retreats. End at death or the last kill.

| Encounter | Question |
| --- | --- |
| First isolated crypt Watchman | Can a player still win with melee and a timed dodge? |
| Southeast Tar camp, spear and bow | Can Ice hold the spear Tar while the player closes on the archer? |
| Vault first puzzle room, two defenders | Can Fireball save a risky crossing or catch clustered enemies? |

Run five rounds per encounter. Rotate the order of sword only, Ice plus sword, and Fireball plus sword each round. Keep the same player for matched runs. Repeat with a slower typist before committing to balance changes.

Record one row per attempt.

| Build | Encounter | Round | Style | Win | Seconds | Wounds | Swings | Casts / fizzles | Stamina after first kill | Dodges denied |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |

## Experiments in order

1. If melee clears all five mixed fights without damage, try a Watchman shield that absorbs one frontal sword hit per encounter. Let flanking and magic bypass it. Keep the same health and telegraph the block.
2. Separately try Fireball splash for one damage to other enemies within 32 pixels of impact, with walls blocking splash. Check for offscreen damage and repeat hits.
3. Separately try Ice interrupting a windup with a fresh windup required after thaw. Check that repeated freezes cannot permanently lock a guard. If typing causes most failures, first compare a shorter cast word in a test build.

Reset to baseline between variants. Repeat only the relevant encounters, then retest all three for a promising variant. Compare wins first, then median wounds and time among wins. Aim for at least one fewer wound or a 20% faster median clear in one mixed fight for each spell without making either the fastest safe option everywhere. Keep at least four melee wins in five against the lone guard. Confirm with ten additional matched rounds before shipping. These are proposed thresholds and experiments, not measured results.
