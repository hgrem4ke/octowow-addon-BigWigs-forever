<!-- export-addons-octowow -->
# BigWigs — OctoWoW Forever

Boss alerts and timer bars for the OctoWoW raids on the modern Forever client (interface 16001): the official BigWigs v433, plus `BigWigs_OctoWoW`, which adds the OctoWoW bosses.

## Contents

| Folder | What it is |
| --- | --- |
| `BigWigs`, `BigWigs_Core`, `BigWigs_Options`, `BigWigs_Plugins` | The official [BigWigs](https://github.com/BigWigsMods/BigWigs) v433, with two changes listed below |
| `BigWigs_OctoWoW` | 93 boss modules for OctoWoW |

Raids covered: Molten Core, Onyxia, Blackwing Lair, Zul'Gurub, AQ20, AQ40, Naxxramas, Karazhan (lower and upper), Emerald Sanctum and Timbermaw Hold, including the bosses OctoWoW added.

Not covered: trash, outdoor bosses, UBRS, Dire Maul, Black Morass, and marking players.

## Installation

1. On GitHub, use **Code → Download ZIP** and unzip it.
2. In `_forever_\Interface\AddOns`, remove any older `BigWigs` folder.
3. Copy the five folders there.
4. Restart the game completely (a `/reload` is not enough for new files).

## How it works

During an encounter the client tells addons when something happens, but hides what it is. The OctoWoW modules therefore:
- let BigWigs display the boss's real spell name, its target, and the text of its yells and emotes;
- recognise casts by their length, and correct the bars from them;
- ask the game to play a sound when a given dangerous effect lands on you;
- warn at health thresholds ("Enrage soon") without knowing the exact health.

Instant boss spells cannot be recognised: their bars are estimates.

## Commands

- `/bw`: BigWigs options. OctoWoW bosses are listed with Molten Core.
- `/bwocto`: state of the OctoWoW modules.
- `/bwocto log`: stop or restart the recording of fights, kept in your saved settings and used to correct the timers.

## Changes to the official BigWigs

- `BigWigs/Loader.lua`: looks for `BigWigs_OctoWoW` instead of `BigWigs_Forever`. While it is installed, no "addon is missing" message appears in raids, dungeons (LittleWigs) or battlegrounds (Capping).
- `BigWigs/Libs/LibSpecialization/LibSpecialization.lua`: no more "Unknown group ID" Lua error.

Updating BigWigs from another source removes both changes.

## Credits

BigWigs by Funkeh, Nebula, Justwait, Delk and the BigWigsMods team. The timers and boss lists of `BigWigs_OctoWoW` come from the 1.12 BigWigs of OctoWoW.

## Licence

BigWigs: All Rights Reserved. Its authors allow forks and changes on GitHub, and ask to be contacted for anything else (see `BigWigs/BigWigs.toc`). Sounds, icons and fonts have their own licence files next to them.

See [CHANGELOG.md](CHANGELOG.md) for the history of this repository.
