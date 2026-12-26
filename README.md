<!-- export-addons-octowow -->
# BigWigs — OctoWoW Forever

Boss alerts and timer bars for the OctoWoW raids on the modern Forever client (interface 16001).

## Two versions: install only one

| Folder | What it is | Needs |
| --- | --- | --- |
| **`BigWigs_OctoWoW`** (recommended) | Boss modules for the **official** BigWigs | [BigWigs](https://github.com/BigWigsMods/BigWigs) for Forever, version 433 or later |
| `BigWigs` (older) | The 1.12 BigWigs ported to this client | Nothing else |

Both the official addon and the older port use a folder called `BigWigs`. Never copy the `BigWigs` folder of this repository over the official one: `BigWigs_OctoWoW` does not work with the older port.

## BigWigs_OctoWoW

93 boss modules: Molten Core, Onyxia, Blackwing Lair, Zul'Gurub, AQ20, AQ40, Naxxramas, Karazhan (lower and upper), Emerald Sanctum and Timbermaw Hold, including the bosses OctoWoW added.

### Installation
1. Install the official BigWigs for Forever.
2. On GitHub, use **Code → Download ZIP** and unzip it.
3. Copy **only** `BigWigs_OctoWoW` into `_forever_\Interface\AddOns`, next to `BigWigs`.
4. Restart the game completely.

### How it works
During an encounter the client tells addons when something happens, but hides what it is. The modules therefore:
- let BigWigs display the boss's real spell name, its target, and the text of its yells and emotes;
- recognise casts by their length, and correct the bars from them;
- ask the game to play a sound when a given dangerous effect lands on you;
- warn at health thresholds ("Enrage soon") without knowing the exact health.

Instant boss spells cannot be recognised: their bars are estimates.

### Commands
- `/bw`: BigWigs options. OctoWoW bosses are listed with Molten Core.
- `/bwocto`: state of the module.
- `/bwocto log`: stop or restart the recording of fights, kept in your saved settings and used to correct the timers.

### Not covered
Trash, outdoor bosses, UBRS, Dire Maul, Black Morass, and marking players.

### Optional fixes to the official BigWigs
`patches` holds two small fixes. An update of BigWigs removes them.
- `BigWigs-Loader.patch`: no more "BigWigs_Forever is missing" window when `BigWigs_OctoWoW` is installed.
- `LibSpecialization.patch`: no more "Unknown group ID" Lua error.

---

# The older port (`BigWigs` folder)

This is the 1.12 version of BigWigs (Pepo fork) ported to the modern OctoWoW Forever client.

## How it works

BigWigs has one **module** per boss (148 boss modules load). A module is enabled when its boss is recognised, then listens for the events that describe the fight and reacts with timer bars, on-screen messages, sounds, warning signs, raid icons or proximity information.

Raids and content covered: Molten Core, Onyxia, Blackwing Lair, Zul'Gurub, AQ20, AQ40, Naxxramas, Karazhan (lower and upper), Emerald Sanctum, Black Morass, TMH, UBRS, Dire Maul, world bosses, and the Alterac Valley and Arathi Basin battlegrounds.

### The 1.12 compatibility layer
The original code expects a 1.12 client. Instead of replacing Blizzard's global functions, `Forever/Compat.lua` runs the addon in its own private environment that provides the old functions and event arguments. `Forever/Stubs.lua` neutralises features that are forbidden on this client.

### What can trigger an alert here
The modern client does **not** let addons read the combat log, which is what the 1.12 version used for most abilities. What still works:
- boss **yells and emotes** (roughly half of the modules use at least one);
- **engaging** the boss (opening timers), by targeting it or through raid members' targets;
- **deaths** of a boss, add or player, rebuilt by `Forever/Detect.lua` which watches visible units (target, raid targets, nameplates) four times a second;
- **casts**, when the client lets the spell name be read (often protected in combat);
- **syncs** sent by other raid members running BigWigs, if the server gateway forwards them.

If the client protects the text of a message, it is ignored without an error.

### What no longer works
Alerts based on combat-log lines (debuffs, spell hits, fading effects, resists), clicking a bar to target a player, automatic casting or interrupting, filtering of Blizzard chat (BossBlock), alerts tied to your own casts, and SuperWoW features.

## Commands

- `/bw` (or `/BigWigs`, or the minimap icon): options menu. **Edit Layout** lets you move bars and messages and set their size.
- `/pull <seconds>`: pull timer (default 6). You must be raid leader or assistant.

BigWigs stays inactive outside raids, as in 1.12.

See also `BigWigs/LISEZMOI-Forever.txt` (French).

## Installation

1. On GitHub, use **Code → Download ZIP** and unzip it.
2. Copy `BigWigs` into `_forever_\Interface\AddOns` inside your game folder. Do not do this if you use the official BigWigs.
3. Restart the game completely (a `/reload` is not enough for new files).

## Credits

Relar, Balake, Pepopo, Tekkub, Ammo, Rabbit, Dorann, Hosq and others — base [pepopo978/BigWigs](https://github.com/pepopo978/BigWigs), revision 30139.

`BigWigs_OctoWoW` runs on the official BigWigs by the BigWigsMods team, which is not included here. Its timers and boss lists come from the 1.12 BigWigs of OctoWoW.

## Licence

No global licence file ships with the addon.

See [CHANGELOG.md](CHANGELOG.md) for the history of this repository.
