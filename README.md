# MacroKit

Adds ready-made macros for your class and talent spec to your macro list, and keeps them up to date as you level, train and respec. An addon for World of Warcraft: Forever (client 1.60.x), with macros for all nine classes.

## What it does

MacroKit adds macros to your character's own macro list (`/macro`, the character tab) as soon as your character knows the spells they use.

- **It leaves room for your own macros.** Adding by itself always keeps 3 of your 18 character macro slots free, for macros you make and other addons' (such as GamepadMacros' heal macros), and says once which macros it held back. Add those from the window if you want them.
- **One button for your whole rotation** (see [Rotation macros](#rotation-macros) below): press it again and again through a fight.
- **One button for all your buffs:** the **Missing Buff** macro casts whatever the missing-buffs row would cast first; press it again for the next. With nothing missing (in a fight, say), it casts the buff that runs out first. Its button is **gray while nothing is missing and glows while a buff is**. Offered in every class's list, added only when you ask.

- **It keeps up as you level.** When you level up, train at a trainer or learn a talent, it looks again straight away: macros you can now use are added (or, with automatic adding off, announced once in chat), the window updates, and a red badge on the minimap button counts what is new since you last opened the window. New macros are marked New in the window.
- **It knows your spec from your talents.** Forever has talent trees rather than a specialization choice, so MacroKit reads how many points you have in each tree (the same way the game's own talent window does) and takes the tree with the most. Before your first talent point, pick your spec in the window's menu; MacroKit remembers it for that character.
- **It follows a respec, a reset and a dual-spec switch.** It switches to the new spec's macros and says so in chat. The macros it added for your old spec are not deleted by themselves: the window offers a **Clear them** button (or type `/macrokit clear`).
- **Shows your missing buffs:** a row of glowing icons for the self-buffs your class should have up but does not, or that are about to run out, and for gathering tracking (Find Herbs, Find Minerals and the like) that is switched off. Click (or tap) one to cast it on yourself; it disappears straight away, in combat too. Move it with the **Position** button in the window (it steps through set spots on screen, easy with a gamepad) or Shift-drag it; turn it off in the window or with `/macrokit buffs`. With CooldownMate installed, the row shows above CooldownMate's cooldown bar instead, and MacroKit's stays hidden.
- **The hunter's Pet macro feeds your pet when it is not happy** (Feed Pet with the best food in your bags; Shift to Mend Pet), and remembers foods your pet refuses.
- **A starting attack for every class from level 1** (Lightning Bolt, Fireball, Frostbolt, Missiles, Shadow Bolt, Wrath, Smite, Shoot, alongside Strike, Opener and Holy Strike): with no enemy targeted, it targets the nearest one first, so one button starts a fight; handy on a controller.
- **Attack macros also start your auto-attack**, so a press still starts you swinging when you are out of rage, energy or mana. For hunters at range it starts Auto Shot. Crowd control that breaks on damage, such as Sap or Polymorph, does not.
- It never overwrites a macro: if you already have one with the same name, yours stays. (The one exception: a macro MacroKit itself added, still exactly as it added it, is brought up to date when MacroKit improves it.)
- It stops when your character's macro slots are full, and tells you which macros did not fit.
- In combat it waits until the fight is over, because the game does not allow creating macros in combat.

## The MacroKit window

Click the MacroKit button on the minimap, or type `/macrokit`.

New here? **How to use**, at the top of the window (or `/macrokit how`), is one short page with the few things to know. It shows by itself the first time a new player opens the window.

- **Top:** your class, in its color, and a **Spec** menu: Every spec (the macros all specs share), Holy, Protection or Retribution. It follows your talents; before you have any, pick your spec there. You can also pick another spec to look at its macros.
- **Counts** along the top: how many macros are ready to add, in your macros, on your bars and not learned yet, and how full your 18 character macro slots are.
- **The list,** by when you press each macro, with **Not learned yet** at the end (each says which spell it waits on, and moves up by itself once you learn it, even with the window open). A macro you can add has an **Add** button; one in your macros has **To bar**, which puts it on the first empty button of your action bars; *On your bars* once it's there.
  - **The list goes by when you press each one:** for most classes Every fight, Before a fight, When in trouble, Healing and helping, More damage. Under **Extras you can skip** are the ones you can do without, each with why; MacroKit never adds those by itself. **Remove extras** at the bottom takes out the ones you have: the first press says which, the second removes them. Extras you changed yourself stay.
- **The details,** beside the list: the macro you chose, or the one under your mouse or controller cursor. What it does, its text, what it still needs, and its buttons (Add, To bar, Pick up, and **Remove** for one MacroKit added: press it twice). Nothing has to be hovered, so it reads the same with a mouse, a finger or a controller.
- **At the bottom:** **Add all ready** (the controller's **Y**) and **Remove MacroKit's macros** (press it twice). **Options** (top right) has adding new macros by themselves, the missing-buffs row and where it sits, button tooltips, the minimap button, **Controller versions**, graying out buttons with nothing to cast, and (paladins) the chat line when the Crusader wasn't judged. The buttons are grayed out in combat, when the game does not allow changing macros.

Classes without macros yet are told so. The window remembers where you drag it and shrinks to fit a small screen. Drag the minimap button round the edge of the minimap to move it. MacroKit is also in Esc > Options > AddOns, and has a key binding to open the window (Options > Keybindings > AddOns).

## Getting a macro onto your action bar

1. Click the MacroKit button on the minimap (or type `/macrokit`).
2. Find the macro in the list. If it has an **Add** button, click it: the macro goes into your macro list and then says *In your macros*.
3. Click **To bar**: it goes on the first empty button of your action bars. Or drag the line from the MacroKit window onto any action bar slot (or click it once to pick it up, then click the slot).
4. You can also open the game's own macro window with `/macro`: MacroKit's macros are on the **character** tab, and you drag them from there the same way.

With "Add new macros by themselves" ticked, step 2 is done for you. It starts off for a new install, so nothing goes in your macro list until you choose; tick it in the window to have MacroKit add macros as you learn their spells.

### Shift and Ctrl on a controller

Some macros do a second thing while Shift or Ctrl is held (Seal, Strike, Sap, Trap and more). In Forever a controller can't hold Shift or Ctrl for a macro: the game's controller layout uses the stick presses itself (L3 is auto-run). So each of these macros also comes as a **controller version**: **Crusader Seal** always does what Seal does with Shift held, **Frost Trap** and **Explosive Trap** what Trap does with Shift or Ctrl held. With a controller on they're listed beside the first one (or tick **Controller versions** in **Options**); add the ones you want and put each on a button next to the first.

Once a macro is on your bar, hovering its button shows the spell's tooltip as usual, with MacroKit's explanation of what the macro does underneath. Turn that off with `/macrokit tooltips`.

Playing with a controller, or on a handheld like the Legion Go or Steam Deck? The gamepad macros (heal yourself, use a quest item, save and wear gear, leave a group, emotes) are in their own addon, [GamepadMacros](https://www.curseforge.com/wow/addons/gamepadmacros).

## My bars: put your action bars back

MacroKit keeps a copy of your action bars by itself, once a day when you play. If they get messed up, press **My bars** at the top of the window and **Put back** next to a copy. Each copy says what would come back and what would go away. Your bars are copied once more just before, so you can always go back, and **Save my bars now** keeps a copy of your own (say, before changing talents).

Spells, macros and items are put back on every page, stance and controller bar. Flyouts, the pet's bar and a shaman's totem choices are left as they are. It keeps the last three days, two of your own copies and the one from just before, for each character. It can't be used in a fight.

## Training: what to learn next

Press **Training** at the top of the window. It lists what your class trainer can teach you now, what it costs and how far your money goes, with the spells on your bars and in your macros first. Under that are the next ten levels. Move onto a spell to read what it does, and press **Show me the way** for a pin on the map.

The game doesn't tell addons what is left to learn, so talk to your class trainer once: MacroKit remembers their list for that character, and where they stand for all your characters of the class. Prices are the ones from your last visit. Nothing is ever bought for you.

## Spells that light up when their moment comes

Some spells can only be used at the right time. Their button gets a glowing gold ring for as long as you can use them, on the controller's round buttons and the ordinary bars, and also when a macro casts one of them next:

- **Warrior:** Overpower, Revenge, Execute, Victory Rush
- **Paladin:** Hammer of Wrath
- **Rogue:** Riposte
- **Hunter:** Mongoose Bite, Counterattack

Whether a spell can be used is the game's own answer. Turn it off or on in **Options** (**Light up a spell when its moment comes**); turning it on shows for ten seconds what it looks like.

## Rotation macros

One button per class that you press again and again through a fight: **Priest**, **Lock** (Warlock), **Shaman**, **Warrior** and **Rogue Rotation**, plus **Ret** and **Prot Rotation** (paladin) and **Hunter Rotation**.

- **Each press uses one spell of a round**, the way a rotation goes: for example Shadow Word: Pain, Mind Blast, then your wand; or Shield Block, Revenge, Sunder Armor for a Protection warrior. The round starts over after each fight. The button shows the spell it will use next.
- **Only the spells you know, for your spec.** The Priest, Lock, Shaman, Warrior and Rogue Rotation are written for your level, spec and gear: Protection warriors get Defensive Stance and Revenge, shamans pull with Lightning Bolt and then fight with their weapon, shocks and Lightning Shield (Elemental and Restoration keep casting), Enhancement shamans get Stormstrike once their talents give it, and priests and warlocks wearing a wand finish with it (Smite or Shadow Bolt without one). MacroKit writes them again by itself when you level, train, respec or change your wand, and says so in chat. Ret, Prot and Hunter Rotation have a fixed text; spells you don't know yet are skipped.
- **Changed one yourself?** Then MacroKit leaves it alone and tells you once that it no longer follows your level. To get the updates again, delete it in `/macro` and add it again in the MacroKit window.
- **Spells that only light up now and then stay on their own buttons:** Overpower and Victory Rush (warrior), Thunder Clap for groups. In Forever a spell in a macro that fails (one that isn't lit up, or is cooling down) stops the rest of the macro, so these would hold up the whole button.
- **"Not ready yet" messages are hidden** while the option is on (it starts on, and covers every button, not only MacroKit's). Turn it off in **Options** or with `/macrokit quiet`.

## Macros for every class

Each class has macros for every spec, plus a few for each talent tree. Choose a macro in the window to read exactly how it works. Most use the same pattern: a heal or buff goes on the friend under your mouse, else your friendly target, else you; an attack goes on the enemy under your mouse, else your target.

**Warrior**

- Every spec: Warrior Rotation, Charge, Victory Rush, Strike, Hamstring, Interrupt, Overpower, Execute, Taunt, Shout. Offered, added only when you ask: Rend.
- Arms: Mortal Strike, Sweeping, Spearing.
- Fury: Bloodthirst, Death Wish, Whirlwind.
- Protection: Shield Slam, Thunder Clap (offered only), Tank Group (Thunder Clap and Demoralizing Shout for two or more enemies), Revenge, Charge Revenge (Charge, then Defensive Stance and Revenge, on one button), Charge Rage (the same with Bloodrage), Tank Fill (Sunder Armor for the gaps between Revenges), Shield Block, Last Stand.

**Paladin**

- Every spec: Holy Strike, Seal, Heal, Quick Heal, Might, Stun, Protect Ally, Freedom, Lay on Hands, Bubble, Dispel, Rez, Exorcism.
- Holy: Holy Shock, Big Heal, Oath, Vigil.
- Protection: Prot Rotation, Tank Up, Taunt, Swift Judge, Bulwark.
- Retribution: Ret Rotation, Command, Repent, Execute.

**Hunter**

- Every spec: Hunter Rotation, Shoot, Mark, Sting, Arcane Shot, Aimed Shot, Multi-Shot, Concussive, Pet, Pet Attack, Trap, Melee, Aspect, Lacerate.
- Beast Mastery: Bestial Wrath, Intimidation, Hawk.
- Marksmanship: Scatter Shot, Sniper Shot.
- Survival: Deterrence, Counterattack, Strider Kick.

**Rogue**

- Every spec: Rogue Rotation, Stealth, Sap, Gouge, Evasion, Interrupt, Stun, Sprint, Blind, Vanish, Feint, Shank, Bleed. Extras, added only when you ask: Opener, Finisher (and for a controller, Slice and Dice and Pick Pocket).
- Assassination: Mutilate, Cold Eviscerate.
- Combat: Burst, Riposte.
- Subtlety: Hemorrhage, Ghostly Strike, Premeditation, Death Mark.

**Priest**

- Every spec: Priest Rotation, Shield, Renew, Flash Heal, Big Heal, Fortitude, Dispel, Cure, Smite, Mind Blast, SW: Pain, SW: Death, Fear Ward, Shackle, Rez, Wand. Smite targets the nearest enemy if you have none; Big Heal is Lesser Heal from level 1, then Heal, then Greater Heal.
- Discipline: Penance, Power Infusion, Focus Heal, Holy Fire.
- Holy: Mending, Group Heal, Holy Fire.
- Shadow: Shadowform, Silence, Vamp Embrace, Mind Flay.

**Shaman**

- Every spec: Shaman Rotation, Lightning Bolt, Heal, Quick Heal, Chain Heal, Interrupt, Flame Shock, Frost Shock, Purge, Cure, Totems, Recall, Shield, Ghost Wolf, Rez.
- Elemental: Mastery Bolt, Chain Lightning.
- Enhancement: Stormstrike, Farseer.
- Restoration: Riptide, Swift Heal.

**Mage**

- Every spec: Fireball, Frostbolt, Missiles, Sheep, Counterspell, Decurse, Intellect, Conjure, Fire Blast, Slow Fall, Frostfire, Wand.
- Arcane: Arcane Blast, Burst, Quick Blast.
- Fire: Pyroblast, Combustion, Blast Wave.
- Frost: Ice Lance, Ice Block, Ice Barrier.

**Warlock**

- Every spec: Lock Rotation, Shadow Bolt, Pet Attack, Corruption, Agony, Curse, Immolate, Fear, Banish, Drain, Death Coil, Wand.
- Affliction: Siphon Life, Exhaustion, Big Agony, Wrack.
- Demonology: Quick Demon, Sacrifice, Soul Link.
- Destruction: Conflagrate, Shadowburn, Havoc, Incinerate.

**Druid**

- Every spec: Wrath, Heal, Rejuv, Regrowth, Mark, Thorns, Decurse, Cure Poison, Innervate, Battle Rez, Rez, Roots, Hibernate, Faerie Fire, Moonfire.
- Balance: Moonkin, Insect Swarm.
- Feral Combat: Feral Charge, Lacerate, Primal Bite.
- Restoration: Swiftmend, Wild Growth, Swift Heal.

## Commands

| What | How |
|---|---|
| Open the MacroKit window | `/macrokit`, the minimap button, or MacroKit's entry in the minimap's addon list |
| Add the macros you are missing | `/macrokit add` |
| Show or hide your missing buffs | `/macrokit buffs` |
| Move the missing-buffs row to the next spot on screen | `/macrokit buffs move` (`/macrokit buffs reset`: back to the first) |
| See the macros and whether you have them, in chat | `/macrokit list` |
| Light up a spell when its moment comes, on or off. Also in **Options** | `/macrokit light` |
| Gray out buttons whose macro has nothing to cast, on or off. Also in **Options** | `/macrokit dim` |
| Hide "Spell is not ready yet" messages (on to start with; covers every button), on or off. Also in **Options** | `/macrokit quiet` |
| Record a rotation test log, to report a rotation that misbehaves (saved when you /reload); `/macrokit log clear` empties it | `/macrokit log` |
| Paladins: was Seal of the Crusader judged in your last fights, and if not, why | `/macrokit seals` (`/macrokit seals chat`: the after-fight line off or on; the line comes only with the Ret Rotation macro). The after-fight line is also in **Options** |
| Show or hide the minimap button | `/macrokit button` |
| Explain MacroKit's macros in action button tooltips, on or off | `/macrokit tooltips` |
| List your spec and spellbook, to report a spell name | `/macrokit spells` |
| See what the game reports about your talents | `/macrokit talents` |
| Delete the macros MacroKit added for a spec you are no longer | `/macrokit clear` |
| Delete the macros MacroKit added | `/macrokit remove` (macros you made yourself stay) |
| Add new macros by themselves, or stop (they are announced instead) | `/macrokit auto on`, `/macrokit auto off` (`/macrokit auto` switches) |
| See the Lua errors MacroKit noted, for a bug report | `/macrokit errors` (`/macrokit errors copy`: ready to copy) |
| Version and key facts, for a bug report | `/macrokit debug`, then paste it in an [issue](https://github.com/bizzal70/MacroKit/issues) |

## Good to know

- Macros are saved on Blizzard's servers, so once added they follow your character to any computer, even without the addon.
- The spell names are Forever's, from spell lists built from the live game and checked against each other. Only the paladin's early spells have been checked in game so far. If a macro says it needs a spell you know you have, type `/macrokit spells` and please report what it lists.

## Controller

With the game's controller menus on, a line under the window says what each button does right now, with pictures that match your controller (Xbox, PlayStation or Nintendo). This page uses the Xbox names: on a PlayStation controller A is Cross, B is Circle, X is Square and Y is Triangle, and on a Nintendo one A and B, and X and Y, are the other way around.

With a game controller, the **B** button closes the MacroKit window, like the X and Escape do. While a window is open, B closes it; once it is closed, B goes back to whatever you have it set to. When a fight starts, B goes straight back to its usual job, even with the window open.

## Other languages

MacroKit works on English game clients only for now: its macros are written with English spell names, which the game does not recognize in other languages. Support for other languages is planned. The paladin seal check (`/macrokit seals`) already works in any language: it knows the seals by their spell IDs, not their names. The missing-buffs row is English only (CooldownMate's row works in any language).

## Found a bug?

If something goes wrong, MacroKit notes the Lua error and says so in chat once. Type `/macrokit errors` to see what it noted, or `/macrokit errors copy` to open it ready to copy (Ctrl+C), then paste it into a comment on the addon's CurseForge page or an [issue on GitHub](https://github.com/bizzal70/MacroKit/issues). Read it first: it can name items or characters. `/macrokit errors clear` empties the log.

## More from this author

Other small addons for World of Warcraft: Forever, all free:

- **[Bizzal's Forever Toolkit](https://www.curseforge.com/wow/addons/bizzals-forever-toolkit)** installs all of these at once with the CurseForge app, and shows in one window which you have, what each adds to the others, and when one needs updating.
- **[MailMate Forever](https://www.curseforge.com/wow/addons/mailmate-forever)** gives you a clean mail window: take everything in a press, and send to your own characters in a press.
- **[BagMate](https://www.curseforge.com/wow/addons/bagmate)** gives you a clean bank window and clean bags: move things in a press, put materials in all at once, and see what each of your characters keeps. Gear your SecondOpinion plan wants gets its own group.
- **[GatherLog](https://www.curseforge.com/wow/addons/gatherlog)** remembers ore, herbs, fishing pools, skinning spots, chests and rares across all your characters, and guides you back to the best spots.
- **[MouseTip](https://www.curseforge.com/wow/addons/mousetip)** shows tooltips at your mouse cursor, or in a corner of the screen when you use a controller.
- **[JunkMate](https://www.curseforge.com/wow/addons/junkmate)** sells junk and repairs at vendors, makes room for loot when your bags are full, and tidies your bank.
- **[AltGlance](https://www.curseforge.com/wow/addons/altglance)** shows all your characters at a glance: level, gold, rested and where you left them, with a profession planner that says what to send to whom.
- **[SwiftQuest](https://www.curseforge.com/wow/addons/swiftquest)** accepts quests and hands them in as soon as you talk to the quest giver, without ever choosing a reward for you, and points out which reward is an upgrade.
- **[SessionRecap](https://www.curseforge.com/wow/addons/sessionrecap)** keeps a running tally of your play session: gold, experience per hour, quests, gathering and loot.
- **[ZoomPad](https://www.curseforge.com/wow/addons/zoompad)** puts big + and - buttons on screen that zoom the camera, made for handheld touchscreens like the Legion Go and Steam Deck.
- **[GamepadMacros](https://www.curseforge.com/wow/addons/gamepadmacros)** adds ready-made macros for controller players, on a PC or a handheld like the Legion Go or Steam Deck: heal yourself, use a quest item, eat and drink, save and wear gear, leave a group, emotes.
- **[FDR - Flight Data Recorder](https://www.curseforge.com/wow/addons/fdr-flight-data-recorder)** times every flight-master flight and counts your next one down to landing.
- **[AuctionMate](https://www.curseforge.com/wow/addons/auctionmate)** gives you a clean auction house window: what to price things at, shopping lists, and which of your auctions are undercut. With SecondOpinion, its Upgrades tab shows the gear for sale that your AI picked.
- **[TalentMate](https://www.curseforge.com/wow/addons/talentmate)** picks a leveling talent build for your class and the tree you want, from Forever community guides, and says which talent to take with each new point, and why.
- **[SecondOpinion](https://www.curseforge.com/wow/addons/secondopinion)** records your fights, shows what to fix first with the evidence, and writes a report your own AI (Claude, ChatGPT, any chat) can coach you from. Its plan picks your gear: first at the auction house with AuctionMate, and grouped first in your bags with BagMate.
- **[RangeShade](https://www.curseforge.com/wow/addons/rangeshade)** shades action buttons red when your target is out of range, and flashes them when they're ready again.
- **[CooldownMate](https://www.curseforge.com/wow/addons/cooldownmate)** shows only your abilities on cooldown, in one bar you can drag anywhere, with a countdown, and your missing buffs above it. It works with macros and in fights.

## Installing

Copy this folder into `World of Warcraft\_forever_\Interface\AddOns\` as `MacroKit`, restart the game, and enable MacroKit on the character select screen.

## Developing

- `tools\Link-Addon.ps1` links this folder into the game's AddOns folder, so edits are live after `/reload`.
- `python tests/run.py` runs the tests (`pip install lupa` once). They run the addon in real Lua 5.1 against a fake of the game's API.
- `tools\Publish.ps1 -Message "..."` runs the tests and pushes to GitHub. GitHub runs the tests again on every push.
- Macros live in `Data.lua`, by class and specialization ID. Adding another class means adding its table there; the tests check every macro's length, name and spells.

## Releasing

`tools\Publish.ps1 -Message "Release x.y.z" -Tag vx.y.z` publishes and tags. The tag makes GitHub package the addon and attach the zip to a GitHub release, and upload it to CurseForge once `## X-Curse-Project-ID:` is in `MacroKit.toc` and the CurseForge token is in this repository's secrets.

Before each release: raise `## Version:` in `MacroKit.toc` and add the version to `CHANGELOG.md`.

## License

MIT. See `LICENSE`.
