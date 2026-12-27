# Changelog

## 2026-12-27 — No more missing-addon messages in dungeons and battlegrounds

### Fixed
- "The Capping addon is missing!" in battlegrounds and "The LittleWigs addon is missing!" in dungeons no longer appear while `BigWigs_OctoWoW` is installed. Both addons are optional. Checked in simulation, not yet in game.

## 2026-12-26 — BigWigs_OctoWoW 0.3.1

### Added
- `BigWigs_OctoWoW`: 93 boss modules for the official BigWigs, covering the OctoWoW raids.
- Boss spells, yells and emotes displayed by BigWigs although the client hides them from addons.
- Casts recognised by their length, sounds on dangerous effects, health threshold warnings.
- Recording of fights (`/bwocto log`) to correct the timers.
- The official BigWigs v433 (`BigWigs`, `BigWigs_Core`, `BigWigs_Options`, `BigWigs_Plugins`), with two changes: no missing-addon message for `BigWigs_Forever`, and no "Unknown group ID" error.

### Changed
- The repository now holds the addon actually used in game. The 1.12 port that was in the `BigWigs` folder is removed; it stays in the history (commit 3b907a3).

### Checked
- Used in game on 2026-12-26 in Molten Core and Blackwing Lair. Recognised casts include Vaelastrasz's breath and Razorgore's volley.
- In simulation only: the other raids, and Ezzel Darkbrewer in Blackwing Lair. Nefarian's phases and class calls are deduced from the order of his yells.

## 2026-12-26 — Raid marks, loot and tooltip fixes

### Fixed
- "BigWigs has been blocked from an action" popup: the client refuses `SetRaidTarget` to addons, so BigWigs no longer places or removes raid marks. Mark targets by hand.
- Error caused by the missing `LootSlotIsItem` function.
- Error from the scanning tooltip of Gratuity-2.0, which cannot own itself on this client.

## 2026-12-25 — Diagnostic code removed

- Removed the `/bwforever` command (status report and `test` bar) that was added during the port.
- Removed the internal counters for received syncs, unreadable messages and missing events.
- Protected messages are still ignored silently, and missing 1.12 events still do not raise errors.

## 2026-12-25 — Port to OctoWoW Forever

### Added
- Private 1.12 compatibility environment (`Forever/Compat.lua`, `Forever/Stubs.lua`).
- Detection of deaths and cast starts by watching visible units (`Forever/Detect.lua`), since the combat log is closed to addons.
- `/pull` available even while BigWigs is not yet active.

### Changed
- Sounds converted to `.ogg`.

### Fixed
- Errors in the timer bar library caused by file paths.
- The **Edit** buttons on the anchors now open the element's settings.
- Minimap icon (still to be confirmed in game).

### Known limits
- Most automatic alerts from 1.12 cannot fire because addons cannot read the combat log.
