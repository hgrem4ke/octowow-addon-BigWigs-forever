# Changelog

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
