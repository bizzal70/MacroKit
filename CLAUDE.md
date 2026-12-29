# MacroKit

Adds ready-made class and spec macros to the character's macro list. One addon, one repository: `bizzal70/MacroKit`.

## Workflow

- **No local `.git`.** GitHub holds all history. Publish with `tools\Publish.ps1 -Message "..."`, which uses a throwaway temp clone and runs the tests first.
- **Layout:** the addon's own files (`MacroKit.toc`, `Data.lua`, `Core.lua`) sit at the top of the project, because that is what the release packager expects. `tests/`, `tools/`, `media/` and `.github/` are left out of the released zip by `.pkgmeta`.
- **Testing in game:** `tools\Link-Addon.ps1` junctions this folder into the client's `Interface\AddOns` as `MacroKit`. Edits are live after `/reload`; a new file or a TOC change needs a full client restart.
- **Client install:** `C:\Program Files (x86)\World of Warcraft\_forever_\` (`Wow.exe`, product `wowf`), the live client.
- **Tests:** `python tests/run.py` runs every `tests/test_*.lua` in real Lua 5.1 (the `lupa` pip package) against a fake WoW API in `tests/wow_stub.lua`. They prove the addon's own logic only.
- **Releases:** a tag starting with `v` runs `.github/workflows/release.yml` (BigWigs packager). The CurseForge token secret may be saved as `CF_API_KEY` or `CF_KEY`; the workflow accepts either.

## How it works

- `Data.lua` holds the macros by class file name (`PALADIN`) and specialization ID (Holy 65, Protection 66, Retribution 70). Each has a name (16 characters at most), the spells it needs, and a body (255 characters at most). The tests enforce all three.
- `ns.CheckSpells` looks again (after a short wait) on login, level, training, talents and spec changes: new macros are added when "Add new macros by themselves" is on (off for new installs), else announced once. `/macrokit add` adds missing ones at any time. (`MacroKitCharDB.done` is from before 0.8 and no longer used.)
- Macros are created per character (`CreateMacro(name, 134400, body, true)`), never under a name already in use, only when every listed spell is known (`C_Spell.GetSpellInfo` by name, then `IsPlayerSpell`), and never past `MAX_CHARACTER_MACROS` (18 if the global is missing). In combat it defers to `PLAYER_REGEN_ENABLED`.
- `MacroKitCharDB.made` records which macros it added; `/macrokit remove` deletes only those.
- If `GetSpecialization` gives nothing, every spec's macros are offered and the spell check filters them.
- In use in game since 2026-11-07 (built 2026-11-05); the window, macros, pet feeding, `/startattack`, the missing-buffs row, Position button and cooldown sweep have all been confirmed by the user. Spell names of classes the user has not played are still unverified. `/macrokit list` shows which spell each held-back macro is waiting on; ask the user for it.

## Gamepad macros (moved out)

- 0.6.0-0.6.2 (2026-11-08) had a controller pack in a Controller tab. At the user's request it became its own addon, GamepadMacros (`bizzal70/GamepadMacros`), and 0.7.0 removed it from MacroKit (Core, Window and ActionTooltip are back to 0.5.4). GamepadMacros takes over the names in `MacroKitDB.generalMade`.

## Client facts


Everything below, unless marked verified, comes from community sources during the beta (Warcraft Wiki, GitHub ports, fan guides), not from Blizzard docs. Builds change. Verify in game before relying on any of it.

- Local client was 1.60.1.70338 on 2026-10-11 (beta, `WowB.exe`); the live client is 1.60.1.70707 (2026-10-30, `_forever_\Wow.exe`). The TOC interface number for live is not yet confirmed; check `select(4, GetBuildInfo())` in game.
- TOC: `## Interface: 16001` (verified in game on build 70338).
- TOC flavor suffix is `_Forever.toc` or `_Camelot.toc`. The TOC `[Game]` variable expands to `Camelot`. Game type for `AllowLoadGameType` is `forever` / `camelot`.
- The client is Retail-based: Midnight 12.x API and UI architecture, not the Classic API. Port from Retail code.
- `WOW_PROJECT_ID` is `18` on build 70338 (verified in game 2026-10-11, along with interface 16001, by a starter addon since removed). Community guides written against earlier builds say it is 1 (`WOW_PROJECT_MAINLINE`); that is out of date, so Retail code gated on `WOW_PROJECT_ID == WOW_PROJECT_MAINLINE` will not run here. The name of the constant for 18 is not yet known. Prefer testing for the specific API you need over branching on either number.
- Lua 5.1: no `goto`, no `//`, no bitwise operators (use `bit.band` etc.), no `require`. The TOC is the module loader. Start files with `local addonName, ns = ...`.
- Removed globals: `GetItemInfo`, `GetSpellInfo`, `UnitAura`/`UnitBuff`/`UnitDebuff`, `GetTalentInfo`, `GetNumTalentTabs`, `CombatLogGetCurrentEventInfo`, `InterfaceOptionsFrame_OpenToCategory`. Use `C_Item`, `C_Spell`, `C_UnitAuras`, `C_Traits`, and the `Settings` API.
- `C_Spell.GetSpellInfo` returns a table. Item and spell data can be nil until cached.
- Registering an event that does not exist throws and aborts the file. Wrap speculative `RegisterEvent` calls in `pcall`.
- Secret values (Midnight combat restrictions) are active. In combat, `UnitHealth`, aura data, and some names and booleans can be secret: arithmetic, comparison, and printing fail. Guard with `issecretvalue`, and pass values straight to widgets (`StatusBar:SetValue`, `Cooldown:SetCooldownFromDurationObject`) instead of doing Lua math. Combat-log parsing is not available.
- Check `InCombatLockdown()` before touching protected frames and defer to `PLAYER_REGEN_ENABLED`.
- SavedVariables: initialise in `ADDON_LOADED`. Early beta builds reportedly wrote them but did not read them back; on build 70338 they are read back (confirmed in game 2026-10-11).
- Window.lua (0.2.0): rows are built from `ns.Wanted()` for the current class and spec, with `ns.Status(macro)` = have/ready/needs. Rows pick a macro up with `PickupMacro(name)` on drag or click. The window refreshes on UPDATE_MACROS, SPELLS_CHANGED, spec change and combat start/end; its buttons are greyed in combat because CreateMacro/DeleteMacro are refused then. MinimapButton.lua is AltGlance's, at angle 5.4 (AltGlance 2.6, GatherLog 3.6, SessionRecap 4.4). Account-wide `MacroKitDB` holds only the minimap button settings.
- 0.3.0: the window had tabs (now three headings in one list: Ready to add, In your macros, Not learned yet) (ready = have/ready, later = needs) and a custom Spec menu (`ns.SpecChoices()`, `ns.WindowList(view)` with view "shared" or a spec ID). Blizzard's dropdown APIs were avoided because they changed in recent clients. The view resets to the character's own spec when the spec changes.
- 0.4.0 (2026-11-07): Forever's Paladin uses classic-style spells plus new ones, and classic talent trees (points from level 10); GetNumSpecializations returned 1 and GetSpecialization nothing on a level 6 paladin. So the spec comes from `ns.ClassAndSpec()`: a game-reported spec only if the class has macros for it, else the first tree whose `treeSpells` entry is learned (`ns.Learned`, strict). `ns.ActiveSpec()` falls back to `ns.char.view` (picked in the menu, per character). `ns.CheckSpells` runs on spell, level, trainer and talent events (debounced 1 s by `ns.ScheduleCheck`) and on arrival: auto on adds ready macros, auto off announces each newly ready macro once (`ns.char.seen`). The minimap button shows the ready-to-add count (`ns.UpdateBadge`). Spell names for levels above 6 come from Forever spell sites, not yet from the game.
- 0.5.0 (2026-11-07): all nine classes, from research on live-build spell sites (foreverchanges.pro, wowforevertalents.com, talentsforever.com). Talent points come from the trait system exactly as Blizzard's Camelot talent frame reads them (C_ClassTalents.GetActiveConfigID -> C_Traits.GetConfigInfo(...).treeIDs[1] -> C_Traits.GetGroupDisplayInfoByTreeID -> C_Traits.GetGroupCurrencyInfo, currencyInfos[1].spent; checked in Gethe/wow-ui-source branch forever, build 70862). GetNumTalentTabs/GetTalentTabInfo are gone in Forever but kept as a fallback, then talent spells. Trees are matched to specs by display name, else by position. Dual spec: C_SpecializationInfo.GetActiveSpecGroup, GetNumSpecGroups, event ACTIVE_TALENT_GROUP_CHANGED. Not yet seen in game: the group display names, and which talent events fire.

## Controller B closes windows (2026-11-22)

- `ns.CloseWithPadB(window, name)` in PadClose.lua (first in the TOC): every window listed in `UISpecialFrames` also calls it. While the window is shown, `SetOverrideBinding(window, true, "PAD2", "CLICK <name>PadClose:LeftButton")` points the controller's B at an invisible, mouse-disabled button that hides it; `ClearOverrideBindings(window)` on hide. On PLAYER_REGEN_DISABLED (still allowed then) every override is cleared, so B is never borrowed in a fight; PLAYER_REGEN_ENABLED borrows it again for open windows. Any new window: add it to UISpecialFrames and call `ns.CloseWithPadB` right after. Not yet confirmed in game.

## Gathering tracking (0.12.0)

- `ns.TRACKING` (Find Herbs, Find Minerals, Find Fish, Find Treasure) is appended to `ns.MissingBuffs()` for any class when learned and `TrackingOn(spell) == false`: `C_Minimap.GetNumTrackingTypes/GetTrackingInfo` (table with name/active, or the older name, texture, active returns), else the tracking buff via FindBuff. Clicking casts the spell like any buff icon. `ns.db.trackingReminder = false` turns only this part off (no UI for it yet). Whether Forever tracks one or several at once, and its tracking names, are unverified.

## Self-maintenance (0.31.0, 2026-12-26)

- `OldBodies.lua` holds a djb2 fingerprint of every body any version gave each macro (from `python tools/old_bodies.py`, which reads Data.lua and its git history). `ns.IsOldBody` lets `UpgradeMacros` adopt MacroKit macros whose `made` record was lost, and `ns.TidyRetired` delete old MacroKit macros no longer offered when on no bar (500 slots) or key. A test fails until the tool is re-run after a body changes.
- Rotation macros from a recipe (0.32.0): `Rot(name, desc, how, spells, recipe)` in Data.lua; `ns.RotationBody(recipe, learned, specID)` writes only learned spells (opener steps, filler repeated to fit 255, `finish`, `stall` → trailing `null` so the sequence stops, `wand` → with a wand in slot 18 (`ns.WandEquipped`, rewritten on PLAYER_EQUIPMENT_CHANGED slot 18) up to 12 `!Shoot` steps and no `null` (each wand restart uses a step; 0.32.0's 3 steps + null went dead mid-fight), else the filler; `after` lines with `spec`/`notspec`). `BodyFor` uses it, so `UpgradeMacros` rewrites them on level/train/respec. The wand is always a sequence step: a `/cast !Shoot` line after a cast would cut the cast short. QuietRotation hides not-ready errors for any `* Rotation` macro. SecondOpinion 0.18.0 reads `rotation = true` from `MacroKit_Offers`.
- Missing Buff with nothing missing casts `ns.SoonestBuff()` (0.32.1), since the macro is frozen in combat.
- Controller versions can have own names/text via `Pad(M(...), { shift = { name, desc, how, body }, ctrl = ... })`; `oldName` (the numbered name) is renamed in place by `UpgradeMacros`.

## Forever's macro rules for rotations (verified in game, 26 Dec 2026)

- A `/cast` that fails with an error ("Ability is not ready yet", "You can't do that yet": a cooldown, or a reactive spell such as Revenge or Overpower that isn't lit up) stops the rest of the macro. A warrior's 0.32.2 Warrior Rotation (Bloodrage and Revenge before Thunder Clap and Sunder Armor) never cast Sunder or Thunder Clap. Before it, a line costs nothing only when its conditions don't match (`[nocombat]`, `[stealth]`, a stance).
- A `/castsequence` moves on only when its step casts; a step that fails waits (Revenge waits for a block, dodge or parry). Only a spell that isn't usable yet (Revenge before a block, dodge or parry) is passed over quietly; one cooling down stops the macro at that line, `/cast` or `/castsequence` alike. 0.32.5/0.32.6 gave Shield Block and Slam one-step castsequence lines of their own: every press stopped at Shield Block's 5 s cooldown, Sunder Armor was never tried and Slam never cast (a warrior, 26 Dec 2026, 23:19-23:27). 0.32.7's Revenge line plus a Shield Block/Sunder loop also played worse, so 0.32.8 went back to 0.32.4's one loop (Shield Block, Revenge, Sunder Armor; Bloodrage after), the version that played best (idle 37% to 24%). Don't change the Protection loop again without fight data that shows the new one is better. `gate`, `pre` and `reset = false` stay in RotationBody, unused.
- A step named `null` (0.32.0's stop) shows a red question mark and leaves the button dead: no recipe uses it now, and a test forbids it.
- So a recipe puts the round in one sequence (one spell a press) and only pull/stance lines before it (test: "may fail, so it can't come before the sequence"). After it, at most a line or two: they run only when the step before them didn't start the global cooldown (Heroic Strike queued) and stop at the first failure.
- Spells that only light up now and then (Overpower, Victory Rush) and situational ones (Thunder Clap) stay on their own buttons.

## Recipe fields (Core.lua `ns.RotationBody`)

- `head` (lines before the sequence; `{ line, optional = true }` is dropped first when too long), `opener` (steps; a list means the first learned), `filler` + `repeats`, `finish`, `tail` (fillers after the finisher, so a shared cooldown has time: the shaman's shocks), `after` (lines after the sequence; `{ line, spec = id }` / `notspec`; dropped last-first when too long), `cond` (the sequence's conditions), `wand` (with a wand on, `!Shoot` x12 is the filler), `stall` (old, unused), `tooltip` (spell the button shows, else it shows the next step), `bySpec = { [specID] = recipe }` (a spec's own recipe: Protection warriors), `gate = { spell, line }` (a `/stopmacro` line after the head once the spell is known, else `gateElse`), `pre` (reactive spells only: a one-step `/castsequence X` line each, before the loop), `reset = false` (no reset=combat, room for one more filler).
- Bodies are fitted to 255 by fewer fillers, then optional head lines, then after-lines. `UpgradeMacros` rewrites an untouched rotation and prints "Rewrote X for the spells you know now."; one the player edited is left and they're told once (`MacroKitCharDB.editedNoted`).
- The game can put back an older copy of a macro at login (seen 27 Dec 2026). `MacroKitCharDB.past` keeps the texts MacroKit gave before; `ns.IsEarlierRotation` recognises older ones from the recipe, once per macro (`pastLooked`), so a spell the player takes out stays out (tests/test_restored.lua).
