# MacroKit

## 0.41.1

- **Missing Buff shows at a glance whether you need it.** With nothing missing, its button is a gray placeholder. With a buff missing, it shows that buff with a glowing outline. Before, it looked ready all the time.
  - Pressing it while it's gray still casts the buff that runs out first, in case one drops in a fight.
  - The tick for it in Options is "Gray idle buttons, glow on Missing Buff".

## 0.41.0

- **Every class's macros are now listed by when you press them,** like the rogue's: Every fight, Before a fight, When in trouble, Healing and helping, More damage. Hunters and warlocks have a group for their pet, warriors one for attacks that light up. Mages and druids have no rotation macro, so their list starts with Main attacks.
- **Extras you can skip, for every class with a rotation macro:** a single-spell macro is listed there while your rotation really casts that spell, at your level and with your talents. If you remove the rotation, those macros go back to their normal place. **Remove extras** takes out the ones you have. Nothing is removed unless you press it twice.
- MacroKit no longer adds those extras by itself.
- **Clearer names for the controller macros:** for example Seal 2 is now Crusader Seal, Strike 2 is Cleave, Conjure 2 is Conjure Food and Totems 2 is Totem Set 2. The ones you have are renamed and keep their place on your bars.

## 0.40.0

- **A rogue's macros are listed by when you press them:** Every fight, Before a fight, When in trouble and More damage. Rogue Rotation is first.
- **Extras you can skip** has the ones a rogue can do without, and why: Opener (until you learn Ambush), Finisher, Slice and Dice, Hemorrhage and Missing Buff. MacroKit no longer adds Finisher by itself.
- **Remove extras** at the bottom takes out the ones you have. The first press says which, the second removes them. Extras you changed yourself stay.
- **Clearer names for the rogue's controller macros:** Finisher 2 is now Slice and Dice, and Sap 2 is now Pick Pocket. The ones you have are renamed and keep their place on your bars.

## 0.39.1

- **Fixed: Rogue Rotation got stuck on a second enemy.** Combo points stay on the enemy you built them on, but the macro carried on where it was, often at Eviscerate with no points to spend. It now starts over with Sinister Strike on each new enemy.
- With no enemy targeted, the first press of Rogue Rotation picks the nearest one and the next press strikes.
- **Rogue Rotation uses Eviscerate after three Sinister Strikes instead of four.** Most fights while leveling were over before the fourth, so Eviscerate never came. It hits much harder than one more Sinister Strike.
- Rogue Rotation shows the next attack's picture without a target too, instead of a red question mark.
- **Fixed: a new rogue's buttons did nothing in Stealth.** Opener waited for Ambush (level 18) and Rogue Rotation for Cheap Shot, and showed a red question mark until then. Now both open with Sinister Strike from Stealth until you learn the better attack, and MacroKit puts that one in when you do.
  - The macros on your bars change by themselves. If you changed the text yourself, it is left alone.

## 0.39.0

- **Shaman Rotation puts up Lightning Shield for you.** It goes up right after the first shock, while you wait for the next one, so it costs no time. You no longer need to press it in a fight.
- **Earth Shock stays the first shock until level 18.** Flame Shock's first rank does most of its damage slowly, and a normal fight is over before it's done. From level 18 its second rank is strong enough, and it goes first.
  - For a long fight below 18, add the **Flame Shock** macro from the list and press that instead of the first Earth Shock. The two share a cooldown.
- Elemental and Restoration keep their own rotation.
- MacroKit changes the macro on your bar by itself. If you changed its text yourself, it is left alone.

## 0.38.0

- **Shaman Rotation plays much smoother.** One Lightning Bolt pulls the enemy to you, and then you fight with your weapon while the button uses Earth Shock every time it's ready.
  - Before, it cast four Lightning Bolts between two Earth Shocks. Your weapon stopped for each one, enemies slowed the cast by hitting you, and moving made it fail.
  - Now everything after the pull is instant: you can move, and it costs less mana.
  - **The button shows the spell that comes next, with its cooldown,** so you can see when Earth Shock is ready. Before, it always showed Lightning Bolt.
  - Flame Shock and Stormstrike join in when you learn them.
  - **Elemental and Restoration** keep casting Lightning Bolt between the shocks.
  - MacroKit changes the macro on your bar by itself. If you changed its text yourself, it is left alone.
- **Fixed: the controller's yellow arrow could float outside the window** when the list was scrolled with the mouse wheel or the scroll bar. The cursor now moves along to the nearest macro you can see.

## 0.37.0

- **New: spells light up when their moment comes.** Some spells can only be used at the right time, like Overpower after a dodge or Execute on a nearly dead enemy. Their button now gets a glowing gold ring for as long as you can use them.
  - **Warrior:** Overpower, Revenge, Execute, Victory Rush. **Paladin:** Hammer of Wrath. **Rogue:** Riposte. **Hunter:** Mongoose Bite, Counterattack.
  - On the controller's round buttons and the ordinary bars.
  - In a macro too: a rotation button lights up when the spell it casts next is one of these.
  - Not while the spell is cooling down or you lack the Rage, Energy or mana for it.
  - Where the game lights a button up itself, MacroKit leaves it alone.
- **See it without a fight:** turn **Light up a spell when its moment comes** off and on in Options, and your buttons show it for ten seconds, also after you turn to another page of buttons. Also `/macrokit light`.
- New file: needs a full restart of the game (not just /reload).

## 0.36.0

- **New: Training.** Press **Training** at the top of the window to see what your class trainer can teach you.
  - **Learn now:** the spells, what each costs, and how far your money goes: "Learn now: 3 spells, 9s. You have 6s: enough for the first 2."
  - **What to buy first:** spells on your bars or in your macros are at the top, then spells a MacroKit macro is waiting for. Each says why.
  - **What's coming:** the next ten levels one by one with their cost, and the total for the levels after that.
  - Move onto a spell to read what it does.
  - **Show me the way** puts your trainer on the map.
- **It learns from the trainer.** The game doesn't tell addons what is left to learn, so talk to your class trainer once. MacroKit then remembers the list for that character, and the place for all your characters of the class. If you have Bizzal's Forever Toolkit, a list it has already seen is used straight away.
- **A line in chat at a level up** when that level brings new spells, with the cost and where to go. Nothing is said when there are none.
- **Controller:** opening Training, My bars, Options or the Spec menu now puts the cursor straight onto it. Pressing Down too soon could drop the cursor onto the macros hidden behind the page.
- Nothing is ever bought for you.
- Your spec is no longer written twice at the top: it's on the Spec button.
- `/macrokit training` opens the page.
- New file: needs a full restart of the game (not just /reload).

## 0.35.0

- **New: My bars.** MacroKit keeps a copy of your action bars by itself, once a day when you play. If your bars get messed up, press **My bars** at the top of the window, then **Put back** next to the copy you want.
  - Each copy says what would change: which spells, macros and items come back, and which go away.
  - Every page, stance and controller bar is in it. Flyouts, the pet's bar and a shaman's totem choices are left as they are.
  - Your bars are copied once more just before, so you can always go back.
  - **Save my bars now** keeps a copy of your own, for example before you change your talents.
  - Something that can't come back is named, with why: a macro you deleted, a spell you don't know now, an item you no longer have.
  - A spell you had at its highest rank comes back at the highest rank you know now.
  - It keeps the last three days, two copies of your own, and the one from just before. Each character has its own. It can't be used in a fight.
- With a controller, B now closes an open page (My bars, Options) first, then the window.
- `/macrokit bars` opens the page.
- New file: needs a full restart of the game (not just /reload).

## 0.34.1

- **With a controller, the cursor starts on your macros,** on the one you looked at last, not on Options.
- **Fixed: the cursor could hang in empty space** after you closed a page. It now goes back to the button that opened it.
- How to use has a solid background: nothing shows through it.
- **Easier to find in the game's addon list:** it now sits under one heading with the other addons, Bizzal's Forever Toolkit.

## 0.34.0

- **New: How to use.** One short page with pictures: adding macros, putting them on your bars, your class's rotation button when you can use one, and missing buffs. New players see it once, the first time they open the window. Everyone can open it with **How to use** at the top of the window, or `/macrokit how`.
- **Your controller's own button names everywhere:** PlayStation and Nintendo controllers get their own button names in MacroKit's texts.
- American spelling throughout.
- New file: needs a full restart of the game (not just /reload).

## 0.33.0

- **With a controller, a line under the window says what each button does right now,** and changes as you move. The pictures match your controller: Cross and Circle on PlayStation, A and B on Xbox, Nintendo's own letters. They only show while the game's controller cursor is on the window.
- New file: needs a full restart of the game (not just /reload).

## 0.32.9

Fixed: a rotation macro could get stuck on an older version of itself. The game sometimes puts back an earlier copy of a macro when you log in, and MacroKit took that for a change of yours and stopped updating it. It now knows its own earlier text and brings the macro up to date. Macros you changed yourself are still left alone. Shaman Rotation shows the Lightning Bolt icon instead of a red question mark when you have no target.

## 0.32.8

Protection Warrior Rotation is back to the 0.32.4 loop that played best: Shield Block, Revenge, Sunder Armor, with Bloodrage after. Tank Group stays.

## 0.32.7

Fixed the Protection Warrior Rotation: in Forever a spell cooling down stops the rest of a macro, so 0.32.5 and 0.32.6 stopped at Shield Block and never used Sunder Armor or Slam. Now Revenge has its own line (passed over until it lights up) and the rest is one loop of Shield Block and Sunder Armor. Slam is back on its own button. New: Tank Group (Protection), Thunder Clap and Demoralizing Shout for two or more enemies; the plain Thunder Clap macro is now offered only.

## 0.32.6

Warrior Rotation (Protection) uses Slam (Forever: 15 rage, 1.5 s cast, 15 s cooldown) after Shield Block and before Sunder Armor. Shield Slam takes its place at 40.

## 0.32.5

Warrior Rotation (Protection) now picks the best spell each press: Revenge when lit, Shield Block, else Sunder Armor, so it never waits on Revenge. It waits for Defensive Stance first, so no more "Must be in Defensive Stance" after Charge.

## 0.32.4

Rotation audit. Shaman Rotation: one round (Flame Shock, Stormstrike, two Lightning Bolts, Earth Shock, two more) with no dead stop or red question mark. Warrior Rotation (Arms and Fury): Battle Stance only before a pull, so Fury keeps Berserker Stance; Overpower and Victory Rush back on their own buttons (Victory Rush is added by itself again). Rogue Rotation: no more Ghostly Strike or Mutilate as the spam spell. Paladin Prot Rotation: Judgement before Holy Shield. Chat: says which rotation it rewrote, and tells you once when you changed one yourself. README: a Rotation macros section, every rotation in the class lists, /macrokit quiet, log and errors.

## 0.32.3

Warrior Rotation fixed for Forever: a spell that fails (Revenge not lit up or cooling down) stopped the rest of the macro, so Sunder Armor never went off. Protection now goes round Shield Block, Revenge and Sunder Armor (Shield Slam at 40), one spell a press, with Bloodrage after; the button shows the next spell. Arms and Fury: Rend and Heroic Strike first, Overpower, Mortal Strike or Bloodthirst and Victory Rush after.

## 0.32.2

Warrior Rotation rewritten. Protection: Battle Stance and Charge to pull, then Defensive Stance, Bloodrage, Revenge, Shield Slam, Thunder Clap and Sunder Armor; the button shows Revenge. Arms, Fury and before talents: Battle Stance, Charge, Victory Rush, Bloodrage, Overpower, Mortal Strike or Bloodthirst, then Rend and Heroic Strike over and over. No more red question mark or one Rend and then nothing.

## 0.32.1

- Rotation macros no longer go dead mid-fight: with a wand on, the wand can start again many times (it used to stop for good after three, showing a question mark). MacroKit looks at your ranged slot and writes the macro again when you put a wand on or take it off.
- Missing Buff no longer says "no buffs missing" in a fight: with nothing missing it casts the buff that runs out first, so a buff that drops mid-fight is one press away (a macro can't be changed in a fight).

## 0.32.0

- One button for your whole rotation, for more classes: Priest, Lock, Shaman, Warrior and Rogue Rotation join Ret, Prot and Hunter Rotation. Each is written with only the spells you know, for your spec, with your wand as the finisher when you wear one, and written again by itself as you level, train or respec.
- SW: Pain, Mind Blast, Flame Shock, Corruption, Victory Rush, Rend and the rogue Opener are now offered rather than added by themselves (the rotations cast them, and each spec has to fit in 18 macros). Ones you already have stay.
- Not-ready messages are hidden for every rotation macro.

## 0.31.1

- Hunter Rotation no longer casts Hunter's Mark twice. Its first press picks your target, and that reset the sequence straight after the Mark; it now only starts over when a fight ends.

## 0.31.0

- MacroKit looks after its macros by itself. Macros it made whose record was lost (an older save, another PC) are known by their text and brought up to date again; macros you wrote are never touched. Its own old macros it no longer offers are removed when they are on none of your bars or keys (one still on a bar gets a chat line).
- Hunters: Hunter Rotation, the whole leveling rotation on one button: sends the pet in, then Hunter's Mark, Serpent Sting and Arcane Shot whenever it is ready, Auto Shot once the fight has begun (so the pet gets there first) and Raptor Strike up close. Mark, Sting and Arcane Shot are now only added when you ask, which keeps slots free.
- Controller versions have plain names: Pet Back and Pet Stay (Pet Back only calls the pet back), Wing Clip, Cheetah, Monkey, Frost Trap and Explosive Trap, instead of Pet Attack 2 and so on. Ones you already have are renamed in place on your bars.

## 0.30.1

- A macro you remove stays removed: the window lists it apart under "You removed", no longer counts it as ready to add, and Add all ready leaves it out. Its own Add button still brings it back.
- When your 18 character macro slots are full, the notice names the MacroKit macros that are not on your bars, the first ones to remove to make room.

## 0.30.0

- Less bloat: Shot or Stab (new in 0.29.0) is gone, because Melee already did the same. Melee now also sends your pet in, and works at any distance: Auto Shot at range, your swing and Raptor Strike up close. A Melee macro MacroKit added is brought up to date by itself, unless you changed it. Delete Shot or Stab in the macro window (/macro) if you added it.
- SecondOpinion 0.16.0 can now see what MacroKit offers you, for its new macro check.

## 0.29.0

- New hunter macro, Shot or Stab: one button for any distance. It shoots at range, swings and uses Raptor Strike once an enemy reaches you, and Mongoose Bite after you dodge. A hunter's 18 macro slots are full, so add it from the MacroKit window (Ready to add) and put it in place of Shoot or Melee.

## 0.28.3

- **The counts along the top no longer run into the macro meter with bigger fonts (seen on a handheld).** It used to read "7 not learned yetCharacter macros 11 / 18". The counts move closer together, and if that's still not enough, the meter just says "Macros 11 / 18".
- The window is fully solid. Chat behind it used to show through faintly under the counts.

## 0.28.2

- **Charge Rage and Charge Revenge now show Revenge during a fight.** Charge Rage's icon showed Bloodrage the whole fight, so it never lit up when Revenge was ready. Both buttons now show Battle Stance or Charge before a fight, then Revenge all fight long, so the button can show you when Revenge is ready. Buttons you already added are updated by themselves.

## 0.28.1

- **Tank Fill now always uses Sunder Armor.** In Forever, pressing Revenge before it lights up uses up the whole button press, so 0.28.0's "Revenge, else Sunder Armor" never got to Sunder Armor. Tank Fill is now the button for the gaps; press Revenge (or Charge Rage) when it lights up. A Tank Fill you already added is updated by itself.

## 0.28.0

- **New for Protection warriors: Tank Fill.** One button for the gaps in a fight: it uses Revenge when it's lit, and Sunder Armor when it isn't, with your auto-attack kept on. Outside Defensive Stance it switches you there first. It is only added when you ask, from the window. A "not ready" message for Revenge is normal: the button moved on to Sunder Armor.

## 0.27.2

- Spell details brought up to date with Forever's December hotfixes: Riptide has an 8 second cooldown (was 12) and makes Chain Heal on that friend 50% stronger; Lightning Mastery's cooldown is 2 minutes (was 3); Spearing Strike now gives 15 Rage, with a 15 second cooldown; Strider Kick shares its cooldown with Aimed Shot and Multi-Shot.

## 0.27.1

- **Druids are no longer asked to cast Omen of Clarity.** It is a passive in Forever, so its icon in the missing-buffs row could never be cleared, and the Missing Buff macro tried to cast it once Mark of the Wild and Thorns were up. Thanks to Pug_Dad6242 for the report.

## 0.27.0

- **New for Protection warriors: Charge Rage.** The Charge Revenge button with Bloodrage added: once you're in Defensive Stance, it also uses Bloodrage whenever it's ready, so you have the Rage for Revenge. It is only added when you ask, from the window. Use it in place of Charge Revenge.

## 0.26.1

- **B, A, X and Y no longer stop working after you close a window by touching the screen.** Back on the controller, the closed window still held them.

## 0.26.0

- **New for Protection warriors: Charge Revenge.** One button for the stance dance: Battle Stance and Charge before a fight, then Defensive Stance and Revenge in it, one step per press. It is only added when you ask, from the window.

## 0.25.5

- "On your bars" now sees every button of the controller layout. Macros on its second and third pages, or on a stance's own buttons, still said "To bar", and could be put on twice.

## 0.25.4

- Less lag on a handheld: switching between the trackpad or screen and the controller no longer looks through every frame of the game's interface each time (a short stall, twice, on every switch). It now looks once for controller on and once for off.

## 0.25.3

- Macros left from another class are spotted, with a button to clear them. Make a new character with a deleted one's name and the game gives it the old one's macros: a new warrior had fourteen paladin macros filling its slots. Only macros named like MacroKit's, casting only another class's spells, are offered.
- When your character macro slots are full, the window says so and Add is grayed out.

## 0.25.2

- The details show the whole explanation when it fits: the last line or two was cut off with "..." even with room to spare.
- Long conditions in a macro wrap instead of being cut off.
- Read all: when something still doesn't fit, a button opens the whole explanation and macro on a page of its own.
- The hint at the bottom fits its lines.
- The minimap button's tooltip goes away when you press the button, so it no longer covers the window it opens (seen with a controller).

## 0.25.1

- With a controller, B closes the loot window again while one of MacroKit's windows is open (it used to close MacroKit's window and leave the loot up).
- With the D-pad, the cursor no longer gets stuck on the Options page or the Spec menu: Up from its top row reaches the title bar (Options, close), and Down from the title bar goes into it.
- Seal check works in any game language: `/macrokit seals` now knows Judgement and every seal by its spell ID (all ranks, from Wowhead's WoW Forever pages), and reads the game's red messages by their built-in names, so it is no longer tied to English spell names or messages.
- Under the hood: the shared controller files (PadClose.lua, DPad.lua) are now the same in every addon of the suite.
- Under the hood: README refreshed: GamepadMacros is back in "More from this author", the seal check's chat line is noted as an Options switch, and handhelds like the Legion Go are named.
- Under the hood: tests for the seal check on a German game client (tests/test_seals_lang.lua). README "Other languages" says which parts work in any language.
- Under the hood: when something inside the addon goes wrong, the error log keeps every answer the code was giving back (a function returning a gap, like 1, nil, 3, lost the 3).

## 0.25.0

- **Two new switches in Options:** "Gray out buttons with nothing to cast" (was only `/macrokit dim`) and, for paladins, "Chat line when the Crusader wasn't judged" (was only `/macrokit seals chat`). Both take effect as soon as you tick them. The short switches now sit two to a line.
- **Grayed-out buttons on the controller layout:** turning your controller on or off now finds its round buttons again, so Missing Buff grays there too without a reload.
- **Smoother on a handheld:** graying out now reads your macros once each time they change instead of on every button redraw, and no longer searches every frame at each loading screen.
- **With GamepadMacros too:** each addon only lights up the buttons it grayed, so one no longer undoes the other's gray.

## 0.24.1

- **The seal check no longer fills chat after every fight.** A fight with no Seal of the Crusader in it isn't counted as a miss any more (Protection, a plain Seal macro, or a level without the Crusader), and the after-fight chat line only comes with MacroKit's Ret Rotation macro, whose opener it checks.
- **The chat line is short now,** for example "Crusader not judged: Judgement on cooldown (used 8.0s before). /macrokit seals for more". The full reason is still in `/macrokit seals`.
- **A Crusader you put up just before the pull now counts:** cast out of combat, then a fight within 30 seconds with no other seal in between, and the Judgement that opens the fight is seen as judging it.

## 0.24.0

- **New Wand macro for priests, mages and warlocks:** shoots your wand at your target, targeting the nearest enemy first if you have none. Pressing it again doesn't stop the wand (`!Shoot`), and it only fires at a living enemy. The attack macros still don't start the wand, since that cuts short a spell being cast (0.10.2); this is the button for it. Add it from the `/macrokit` window (one click): it isn't added by itself, since Discipline, Arcane and Destruction already fill all 18 macro slots.

## 0.23.0

- **Buttons with nothing to cast are grayed out.** Missing Buff's button goes gray and faded while you have every buff up, and lights up again when one is missing. Works on the standard bars and the controller layout's buttons. `/macrokit dim` turns it off or on.

## 0.22.1

- **Fix: Ret Rotation never judged Seal of the Crusader.** The Judgement in the Crusader's own press reached the game a moment before the seal was on you and was refused, so the next press put up Righteousness and judged that instead (the seal check found it in 5 of 5 fights). Judgement is now the sequence's step after the Crusader: Righteousness waits until the Crusader has been judged, even when Judgement is still cooling down from the last fight. Your Ret Rotation is updated by itself.
- The seal check now names the right reason for this case ("a moment before the seal was on you").

## 0.22.0

- **Seal check for paladins.** After each fight MacroKit works out whether Seal of the Crusader was judged and, if not, why: Judgement still cooling down (often from the fight before), Judgement pressed a moment before the seal was on you, Righteousness replacing it before a Judgement landed, or no Crusader at all. A chat line says so when it was missed; `/macrokit seals` shows the last fights and the reasons added up; `/macrokit seals chat` turns the chat line off or on.

## 0.21.2

- **Fix: Ret Rotation sometimes opened with no Seal of the Crusader.** Pressing it while running in to a mob used up the Crusader before the fight began, so the fight opened on Righteousness or Holy Strike. Its seals now only move on once the fight has begun. Prot Rotation (Seal of Fury) gets the same fix. Macros MacroKit added are brought up to date by themselves.

## 0.21.1

- **No more question-mark buttons.** A macro whose first spell you haven't learned yet (Bubble's Divine Shield before level 34, Dispel's Cleanse before 42) now shows the spell it will really cast, such as Divine Protection or Purify. It switches by itself when you learn the better one.
- **Missing Buff** shows a Fortitude icon while nothing is missing, and the buff it will cast when something is.

## 0.21.0

- **The missing-buffs row moved to CooldownMate.** With CooldownMate 0.2.0+ installed and its missing buffs on, MacroKit's own row stays hidden, so you never see two. Without CooldownMate (or with its row off) MacroKit's row works as before. The Missing Buff macro keeps working either way.

## 0.20.9

- **Its page in the game's Options > AddOns is back:** the game refused to place the page's button (an error at every login), so the page wasn't listed. Fixed.

## 0.20.8

- **The controller cursor does less in the background:** it only looks the window over while a controller is in use, and once a second (not four times) while it stays on one button.

## 0.20.7

- **Hiding "not ready" messages no longer hides the others.** Other messages on screen at that moment, such as "Out of range" or "Kobolds slain: 5/8", are put back.
- **Smoother at the start of fights and at login.** MacroKit no longer re-reads your whole spellbook when a fight starts or a macro is saved. The minimap count is worked out once after a burst of changes (100+ action bar changes at login, every macro saved again after a level-up), not once per change.
- **The missing-buffs row does half the work.** It works out what's missing once per update instead of twice. It and the pet-food and rotation-log helpers now ignore other players' buffs, casts and pets' power, which in a group or a crowd came in all the time.
- Errors from other addons cost less.

## 0.20.6

- **The button on the game's Settings page closes that window cleanly.** It now presses the Settings window's own Close button, as you would, instead of closing it from the addon. Closing it from an addon could leave the controller stuck afterwards.

## 0.20.5

- **"Spell is not ready yet" is really gone now.** 0.20.4 missed it: in Forever a macro button doesn't say which macro it holds the way MacroKit asked, so the rotation buttons were never recognized. It now goes by the button's name, and the message is hidden from every button, not only the rotation ones.
- **New option: Hide "Spell is not ready yet" messages** (in MacroKit's Options, or `/macrokit quiet`). On by default. Untick it to see them again; they then stay hidden only for Ret Rotation and Prot Rotation. Other errors, like out of range, always show.

## 0.20.4

- **Ret Rotation's button shows Judgement**, with its cooldown swirl, so you can see when Judgement is ready again. Before, it showed whichever seal came next, and the icon kept flipping between seals. Yours updates by itself, unless you changed its text.
- **No more "Spell is not ready yet" from the rotation buttons.** Ret Rotation and Prot Rotation try Judgement on every press, so the game said it almost every time. That text is now cleared when it comes from one of them. Other errors still show.
- The rotation test log (`/macrokit log`, off unless you turn it on) now also records spell ranks, the macro's text, and spells learned.

## 0.20.3

- **New ranks work straight away.** After you learn a spell or a new rank of one (Seal of the Crusader rank 2, say), MacroKit saves its macros again so the game uses the new rank at once. Before, a /castsequence macro like Ret Rotation kept the old rank and stalled until a /reload. Learned in a fight: done as soon as the fight ends.

## 0.20.2

Every class checked against Forever's spellbooks and class guides:
- **New:** Warrior **Bloodrage** (Rage, and Charge in the same press) and **Sunder** (Protection); Rogue **Bleed** (Garrote in stealth, else Rupture) and **Feint**; Warlock **Hellfire**.
- **Stances:** Recklessness, Sweeping Strikes and Spearing Strike switch you to the stance they need on the first press.
- **Drain** no longer restarts its channel when pressed again.
- **Corrections:** Devouring Plague and Fear Ward are racial priest spells in Forever (Dwarf, Human, Night Elf, Troll, Undead), not every priest's as 0.20.0 said. Prayer of Mending is a Holy talent. Holy Shield is a talent from level 30 and needs a shield; Seal of Command is a Retribution talent. Feral Charge is bear form only. Lightning Mastery takes Elemental Mastery's place. Primal Bite takes Mangle's place. Wrack, Shadowburn, Gouge, Shank, Ice Lance, Ice Barrier, Riptide, Rebirth and a few cooldowns now say what Forever really does.

## 0.20.1

Hunter, checked against Forever's spellbook:
- **Melee** also uses **Mongoose Bite** (level 16) whenever it lights up just after you dodge. A Melee you already added is updated by itself, unless you changed it.
- **Lacerate is right:** every Forever hunter trains it at level 30. Its explanation now says it is a 21-second bleed that needs a melee weapon.
- **Disengage** says that in Forever it turns off your auto-attack (press Shoot after), and **Feign Death** that staying down 6 minutes kills you.

## 0.20.0

- **A new window.** Every macro in one scrolling list under three headings (Ready to add, In your macros, Not learned yet), with the macro you choose shown in full beside it: what it does, its text, what it still needs, and its buttons. No hovering needed, so it reads the same with a mouse, a finger or a controller. Counts along the top show what is ready and how full your 18 macro slots are.
- **Remove one macro** from its details (press twice). Adding by itself won't bring it back.
- **Options page** for adding by itself, the missing-buffs row and its place, button tooltips and the minimap button.
- **Ret Rotation and Prot Rotation:** a paladin's whole rotation on one button you keep pressing. Ret: Seal of the Crusader, judged straight away, then Seal of Righteousness (Seal of Command once learned) with Holy Strike and Judgement whenever ready, both seals put up again before they run out. Prot (from level 20): Seal of Fury, Holy Strike and Consecration in turn, with Holy Shield and Judgement (which taunts with Fury) whenever ready. Both start over after each fight. Prot's Swift Judge macro made way for it.
- **Controller versions:** in Forever a controller can't hold Shift or Ctrl for a macro (the game's controller layout takes the stick presses first: L3 is auto-run), so every macro with a Shift or Ctrl choice now also comes as a macro of its own: **Seal 2** is Seal with Shift held, **Totems 3** is Totems with Ctrl held, and so on. Put it on the button next to the first one. They're listed under *Controller versions* when a controller is on (or tick it in Options), only added when you press Add, and only once their spell is learned.
- **A first attack button from level 1 for every class.** The paladin's Holy Strike macro now starts attacking from level 1 and adds Holy Strike at level 6. The warrior's Strike, the rogue's Opener and the hunter's Melee pick the nearest enemy when nothing is targeted, like the caster ones already did.
- **Sap:** hold Shift for Pick Pocket (in Forever, Sap no longer breaks stealth).
- **More of Forever's spells, from community class guides:** Rogue: Evasion, Vanish, Sprint, Gouge. Warrior: Berserker Rage; Slam (Arms), Recklessness (Fury), Thunder Clap (Protection). Mage: Frost Nova, Blink, Evocation; Arcane Wrath (Arcane), Flamestrike (Fire), Cold Snap (Frost). Warlock: Life Tap, Howl of Terror; Rain of Fire (Destruction). Hunter: Feign Death, Disengage. Shaman: Fire Nova; Earthbind (Elemental), Mana Tide (Restoration). Druid: Hurricane (Balance). Paladin: Consecration (Protection). Each is offered once you know the spell, and every spec still fits in 18 macros.
- **`/macrokit log`** records a rotation test log (what was cast, what failed and why, each rotation's next step), saved at /reload, for bug reports.
- **Priest:** Devouring Plague (every priest has it in Forever) takes Shackle Undead's place. **Paladin:** Exorcism moves to Holy and Retribution, to make room for Consecration in Protection.

## 0.19.1

- **The controller's Y:** a grayed-out button no longer takes the Y (pressing it did nothing, and the game took the press for its own), and the game's yellow pointer is put away if it stays on screen after a window closes (it held the stick and D-pad until the screen was tapped).

## 0.19.0

- **Y presses Add all missing,** with a controller; the button shows a Y.
- **The controller's D-pad moves through the window:** A presses, B closes, and the cursor goes where you look: Up and Down keep to the same column, Left and Right to the same row, and back the way you came returns you.

## 0.18.0

- **New paladin macro, Judgement:** turns on your auto-attack and casts Judgement on the enemy under your mouse, else your target, in one press, so you keep swinging while you judge. Offered for every paladin spec.

## 0.17.0

- **Spell names corrected for you, behind the scenes:** if your spellbook has one of MacroKit's spells under a different name (Forever renamed it, or it differs only in capitals, punctuation or a rank), MacroKit now recognizes it, offers the macro, and writes the macro with your spellbook's name so it casts. It matches by the spell's ID first, then by name, and guesses from a near spelling only when the game has never heard of the original name and exactly one spell in your spellbook is that close (never one of MacroKit's other spells). Macros MacroKit added that you haven't changed are corrected quietly; ones you've edited are left alone. `/macrokit spells` lists any names it matched, should you ever want to report one.

## 0.16.2

- **Spells you've learned are seen more reliably:** on an Enhancement shaman, MacroKit didn't see Ghost Wolf or Rage of the Farseer as learned, so it never offered their macros (thanks, Turnpulse). Forever can give a spell's name a different ID from the one in your spellbook, and MacroKit asked the game only one way. Now it asks every way the game offers, and if those all say no, it looks the spell up in your spellbook by name (learned spells only, not the grayed-out ones still to come or another spec's). This can help any class whose spells were missed the same way.

## 0.16.1

- **Every failure goes in the error log:** when a part of MacroKit runs into trouble and carries on (the ones it used to catch quietly), that's now noted in the error log too, with which part it was, as well as Lua errors. `/macrokit errors` shows them; with your saved data shared, they can be read from either device.

## 0.16.0

- **Found a bug? Copy it:** when MacroKit hits a Lua error it now notes it (the last 25, repeats counted rather than repeated) and says so in chat once. `/macrokit errors` lists them, `/macrokit errors copy` opens them ready to copy into a comment on CurseForge or an issue on GitHub, and `/macrokit errors clear` empties the log. The game's own error handling is unchanged.

## 0.15.2

- **Pet Attack for warlocks too:** press it to send your demon in, again while it fights to call it back (Shift: back, Ctrl: stay). Unlike the hunter's, it never summons: with no demon out it does nothing, as summoning is a long cast that can cost a Soul Shard. Offered for every warlock spec; added only when you ask (or by itself if you have that on).

## 0.15.1

- **Pet Attack is one button both ways:** press it to send your pet in, press it again while your pet is fighting to call it back. Shift (back) and Ctrl (stay) still work. A Pet Attack you already added is updated by itself, unless you changed it. To move your pet to a new enemy straight away, use Shoot, which always sends it at your target.

## 0.15.0

- **New hunter macro, Pet Attack:** sends your pet at the enemy under your mouse, else your target, else the nearest enemy, without you pulling or shooting, so your pet can open the fight and hold it. If your pet isn't out, the first press calls it. Hold Shift to bring your pet back, Ctrl to make it stay. It has the pet bar's Attack paw as its icon. Offered for every hunter spec; added only when you ask (or by itself if you have that on).

## 0.14.1

- The window's Position button for the missing-buffs row now sits on its own line under its tick box, so the tick box's words no longer run under it.

## 0.14.0

- **Keeps room for your own macros:** adding macros by itself now always leaves 3 of your 18 character macro slots free, for macros you make and other addons' (GamepadMacros' Heal Me, Heal Nearest and Buff Nearest). It says once which macros it held back; add them from the window if you want them.
- **To bar:** a macro in your list but not on your bars has a To bar button that puts it on the first empty action button on screen. No dragging, which is the hard part with a controller. Rows say "On your bars" once it's there.
- **New macro, Missing Buff:** casts whatever the missing-buffs row would cast first; press it again for the next. Put it on one controller button and buffing is one button. It's offered in every class's list and only added when you ask.
- **New installs start with adding by itself off,** so nothing lands in a new player's macro list unasked; existing players keep their setting. A one-time welcome line says what MacroKit does.
- **Remove asks you to press it twice,** so a slip can't delete your macros.
- The window remembers where you put it, and shrinks to fit a small screen.
- MacroKit is listed in Options > AddOns, and has a key binding to open its window.
- `/macrokit debug` prints the version and key facts for a bug report.

## 0.13.0

- **Starting attacks for every class:** new macros for the first attack each class learns: **Lightning Bolt** (shaman), **Fireball**, **Frostbolt** and **Missiles** (mage), **Shadow Bolt** (warlock, also sends your demon in), **Wrath** (druid) and **Shoot** (hunter: Auto Shot plus your pet). Like the others, they cast on the enemy under your mouse, else your target, and start your auto-attack. If you have no enemy targeted, they target the nearest one first, so one button starts a fight; handy on a controller. Warriors, rogues and paladins already had theirs (Strike, Opener, Holy Strike).
- **Priests:** Smite targets the nearest enemy in the same way, and **Big Heal** now works from level 1: Lesser Heal until you learn Heal (16), then Heal until Greater Heal (40). Macros you already have are brought up to date unless you changed them.

## 0.12.1

- **Controller:** when a fight starts, B goes straight back to its usual job, even with a MacroKit window open (it used to stay on closing the window until the fight ended). It closes the window again once the fight is over.

## 0.12.0

- **Gathering tracking in the missing-buffs row:** Find Herbs, Find Minerals, Find Fish and Find Treasure, whichever you have learned, show in the row whenever their minimap tracking is switched off. Click (or tap) one to switch it back on. Any class.

## 0.11.9

- **Controller:** the B button now closes MacroKit's window, like the X and Escape. While one is open, B closes it; once it is closed, B does whatever you have it set to again.

## 0.11.8

- MacroKit now remembers the exact text it gave each macro it added, so any later improvement to a macro reaches yours: when you log in (and after leveling, training or a respec), each one still exactly as MacroKit last wrote it is brought up to date, and chat says which. A macro you have changed yourself is still left alone. Before, only the 0.8.0 auto-attack change could be carried over this way.

## 0.11.7

- The missing-buffs icons now show the cooldown sweep in combat too. In combat the game hides cooldowns from addons, so MacroKit hands them straight to the sweep, which can still draw them. Graying out and ignoring taps stay out of combat only: the game does not allow either in combat.

## 0.11.6

- Fixed: the missing-buffs icons did not gray out or show the cooldown sweep. Forever does not report the global cooldown on its own (spell 61304 does not exist there), so each icon now reads its own buff spell's cooldown, which includes the global cooldown. A buff with a cooldown of its own also stays grayed until it is ready.

## 0.11.5

- The missing-buffs icons show the global cooldown sweep, and out of combat they are grayed and ignore taps while it runs, so a tap too soon no longer makes an icon vanish with "Spell is not ready yet". In combat the game does not let addons switch them off, so only the sweep shows; wait for it before tapping. They are always switched back on as combat starts.

## 0.11.4

- A tapped buff icon whose cast fails ("Spell is not ready yet", out of mana, interrupted) now comes straight back out of combat, instead of a few seconds later. In combat the game does not let addons show it again, so it comes back when the fight ends.

## 0.11.3

- An icon in the missing-buffs row now disappears as soon as you click (or tap) it, in combat too, so you can see what is left to cast. If the cast did not work (out of mana, too soon), the icon comes back after combat, or within a few seconds out of combat.

## 0.11.2

- Fixed: clicking an icon in the missing-buffs row did nothing. The game's "cast on key down" setting (on by default) makes click-to-cast buttons ignore a release on its own; the icons now take the press too.

## 0.11.1

- The missing-buffs row can be moved with a gamepad: the new **Position** button in the MacroKit window (or `/macrokit buffs move`) steps it through set spots on screen: above the middle, below the middle, the top, the bottom above the bars, left and right of the middle. After each step the row shows for a few seconds, even with no buff missing, so you can see where it is. Shift-drag still places it anywhere with a mouse.

## 0.11.0

- New: **missing buffs**. A row of glowing icons near the middle of the screen shows the self-buffs your class should have up but does not (for example Inner Fire and Power Word: Fortitude, Arcane Intellect and an armor, an aspect, Battle Shout, a shaman's shield and weapon imbue), or that have under 2 minutes left (30 seconds for short buffs). Click an icon to cast it on yourself. Only learned spells are asked for, any version of a buff counts (any armor, the group Fortitude), and it stays quiet while mounted, dead or on a flight. In combat it waits, as the game allows no changes then. Shift-drag to move it; turn it off with the new tick box in the window or `/macrokit buffs`.

## 0.10.2

- The wand lines from 0.10.0 and 0.10.1 are gone again: they got in the way of a caster's rotation. Caster attack macros are back to a plain `/startattack`; put your wand (Shoot) on a key of its own. Macros already in your list go back the next time you log in, unless you changed them.

## 0.10.1

- Fixed: the wand line canceled spells with a cast time or a channel (Mind Blast, Smite, Holy Fire, Mind Flay, Penance, Frostfire Bolt, Arcane Blast, Pyroblast, Corruption, Immolate, Drain, Wrack, Incinerate), because starting Shoot interrupts a spell still being cast. Only instant attack macros start the wand now; the others still swing in melee when no wand is equipped. Macros already in your list are updated the next time you log in, unless you changed them.

## 0.10.0

- Mages, priests and warlocks: attack macros now shoot your **wand** (Shoot) when one is equipped, and swing your melee weapon only when none is. In Forever, `/startattack` swings the melee weapon even with a wand equipped. The warlock's Curse macro only shoots the wand, since both lines would take it past the game's 255 characters. Caster macros already in your list are updated the next time you log in, unless you changed them.

## 0.9.2

- Priests get **Mind Blast** (every spec) and **Holy Fire** (Discipline and Holy; Shadow priests rarely use it, and it would take a Shadow priest past 18 macros). Both cast on the enemy under your mouse, else your target, and start your auto-attack.

## 0.9.1

- Priests get a **Smite** macro: Smite on the enemy under your mouse, else your target, starting your auto-attack like the other attack macros.

## 0.9.0

- The hunter's **Pet** macro now feeds your pet when it is not happy. MacroKit switches the macro to Feed Pet with the best food in your bags (hold Shift to Mend Pet instead), and back to call, revive or mend once the pet is happy. A food your pet refuses is remembered for that pet and skipped. The macro is only changed outside combat, and only while it is still as MacroKit added it.

## 0.8.1

- Hunters' shots now use `/startattack` like every other class: in World of Warcraft: Forever, as in the current game, it starts Auto Shot at range. The `!Auto Shot` line from 0.8.0 is gone, and hunter macros already updated by 0.8.0 are switched over the next time you log in (unless you changed them).

## 0.8.0

- Every attack macro now also starts your auto-attack (`/startattack`), so a press still starts you swinging when you are out of rage, energy or mana. Hunters' shots start Auto Shot instead. Stealth openers only start attacking once you are out of stealth, so a swing never breaks stealth first. Crowd control that breaks on damage (Sap, Blind, Polymorph, Repentance, Hibernate, Entangling Roots, Fear, Banish, Shackle Undead, Scatter Shot) is left alone, as are heals and buffs.
- Macros MacroKit already added are updated the next time you log in, unless you changed them yourself.

## 0.7.0

- The controller pack has moved to its own addon, **GamepadMacros**, with its own Gamepad macros window. MacroKit is back to class and spec macros only. Gamepad macros MacroKit 0.6 added stay in your macro list, and GamepadMacros takes them over.

## 0.6.2

- The Controller tab now shows once you actually use a controller (a button or a stick), not merely when one is connected: some PCs report controllers that are not being used.

## 0.6.1

- The window's Controller tab only shows while a controller is connected (a Steam Deck's own controls count). `/macrokit controller` still adds the pack either way, and macros already added stay.

## 0.6.0

- New: the **controller pack**, for playing with a gamepad or on a Steam Deck. In the window's new Controller tab, or with `/macrokit controller`: Heal Me (heals yourself whatever you have targeted), Quest Item (uses the quest item in your bags, and follows your bags as they change), Save Gear and Wear Gear (a gear set), Leave Group, and the Hello, Thanks, Follow Me and Need Help emotes. All but Heal Me are account-wide General macros, so they cost none of a character's macro slots. The pack is only added when you ask.

## 0.5.4

- Fixed: the minimap button could keep following the mouse after a drag, and then move together with another addon's button sitting on top of it. It now stops the moment you let go.

## 0.5.3

- Hovering an action button that holds one of MacroKit's macros now shows what the macro does under the spell's own tooltip. Macros you made yourself are left alone. `/macrokit tooltips` turns this off or on.

## 0.5.2

- The window explains how to put a macro on your action bar (click Add if needed, then drag its line onto a slot), in the panel under the list until you hover a macro. The README has the same steps.

## 0.5.1

- First release on CurseForge. No changes to how the addon works.

## 0.5.0

- Macros for all nine classes (Warrior, Paladin, Hunter, Rogue, Priest, Shaman, Mage, Warlock, Druid), each with shared macros and a set for every talent tree, written for Forever's spells (for example Bane of Agony, Penance, Riptide, Wild Growth, Victory Rush, Shank, Summon Hawk, Frostfire Bolt).
- The spec now comes from your talent points, read the way Forever's own talent window reads them. A respec, a talent reset or a switch between dual-spec talent sets is noticed at once: MacroKit switches to the new spec's macros and says so.
- Macros MacroKit added for your old spec are pointed out, with a Clear them button in the window and `/macrokit clear`. They are never deleted without you asking.
- `/macrokit talents` shows what the game reports about your talents.

## 0.4.2

- The minimap button now has a red badge with a count, on its top edge, whenever there are macros new since you last opened the window: ones MacroKit added by itself as you leveled, and ones ready to add. Before, it only counted macros waiting to be added, so with automatic adding on (the default) leveling up showed nothing, and the small number could hide under the button's ring.
- New macros are marked New in the window; opening it clears the badge. The button's tooltip says what the number means.

## 0.4.1

- Every macro explains how it works: who it targets and in what order, what Shift does, and the game rules behind it. Hover a macro to read it in the new How it works panel under the list, or in its tooltip.

## 0.4.0

- Paladin macros rebuilt for Forever's Paladin: its spells are mostly the classic ones plus new ones (Holy Strike, Seal of Fury, Templar's Bulwark, Swift Judgement, Oath of Light, Light's Vigil), not the modern game's. The old macros used spells Forever does not have, so they never became ready.
- Your spec is worked out from your talents (Forever has talent trees, not a specialization the game reports). Before your first talent spell, pick your spec in the window's menu; it is remembered for that character.
- MacroKit looks again whenever you level up, train or learn a talent: new macros are added by themselves (or announced once, with automatic adding off), the window updates while open, and the minimap button shows how many macros are ready to add.

## 0.3.0

- The window has two tabs: **Ready to use** (macros whose spells you know, in your macros or ready to add) and **Not learned yet** (macros waiting on a spell), each with a count. An empty tab says where to look instead.
- A **Spec** menu at the top: your own spec, Every spec (the shared macros), or any other spec to preview its macros, for example before choosing one at level 10.

## 0.2.1

- Before you choose a specialization, the window lists only the macros every spec shares, with a line saying the spec macros will appear once you choose one. It listed every spec's macros, which made a very tall window.
- The status ("Ready", "Needs ...") now sits on the macro's name line, so it no longer runs into the description.
- `/macrokit spells` lists your spec and the spells in your spellbook, to check MacroKit's spell names against the game.

## 0.2.0

- A MacroKit window, opened from a new minimap button, `/macrokit` or the minimap's addon list. It shows your class and spec and each of their macros: in your macros (drag it onto your bars, or click to pick it up), ready (with an Add button) or waiting on a spell. Hover a line to see the macro. Add all missing, Remove MacroKit's macros and the automatic-adding switch are at the bottom.
- `/macrokit` now opens the window; `/macrokit add` adds the missing macros. `/macrokit button` hides or shows the minimap button.
- Each macro has a one-line description.

## 0.1.0

- First version: Paladin macros for every spec, added to your character's macro list the first time you play each spec. `/macrokit` adds any you are missing, `/macrokit list` shows them, `/macrokit remove` deletes the ones it added.
