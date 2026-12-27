# Writs and Favors

## 0.25.0

Brought up to date with Blizzard's December changes, and cheaper plans for both reputation and Favor.

- **Today's rules from the start.** Writs are one-time quests giving 175, 225 and 300 reputation. 0.24 waited to see that in game and planned with the old daily figures (75, 125, 200) until it did. Writs handed in before the change no longer count as done. `/writs rules daily` still brings the old figures back.
- **"You're Hired!" and "Special Deliveries" are in the plan.** Three more filled crates give 3,000 reputation, then three writs give 4,000. With the Shipping Label that takes a new character from Neutral to Honored with 4 crates and 3 writs, where a plan of writs alone needs about 24. The plan buys the crates, the route goes to the hand-in in the right order, and Guide me and the RestedXP guide say when to take each quest.
- **Hand-ins in the order that counts.** With automatic hand-in on, the Shipping Label goes in first, then "You're Hired!" is taken, and only then the crates, so they count for it. The reward of "Special Deliveries" is left for you to pick.
- **An off switch.** Some players report that "You're Hired!" isn't offered or doesn't finish. Turn the two quests off in `/writs options` and plans go without them. The addon tells you if the hand-in isn't offering it.
- **Cheaper Favor.** Plans used to take crates by the best price per Favor until they passed the goal, often well past it. Now the last crates are chosen by what they cost, and none is bought that the goal doesn't need. The smaller the amount of Favor, the bigger the saving.
- **Make it yourself.** With Mining, Engineering, Leatherworking or Tailoring, plans can buy ore, cloth or leather and have you make the bars, bolts or parts, where that saves at least 5%. The plan says what to make and what to get from a vendor. There is an option to turn it off.
- **40 Linen Cloth fills the Apprentice Textiles crate.** It was left out because a beta guide said it didn't work; tested in game, it does.
- **New crates are noticed.** If a scan finds a Waylaid Crate the addon doesn't know, it says so in chat instead of ignoring it.
- **Favor plans count "You're Hired!"**, 25 Favor, when it makes the plan cheaper.
- **Fixed: Forged Delivery Receipts looked cheaper than they are.** The money crates pay back was taken off their cost twice, so plans could pick receipts where writs cost less.
- Fixed: the Shipping Label's crate cost now counts in what the hand-ins pay back, and the guide has a step to fill it.
- The coin pouches are still estimates from the new maximums (1g, 2g 50s, 6g).

## 0.24.1

- Fixed in 0.24.0: a writ whose hand-in the addon doesn't know yet was counted twice when planning, so a plan could ask for it twice.

## 0.24.0

Ready for Blizzard's change to Craftsman's Writs, which makes them one-time quests. The addon works out for itself which rules the game is on, and changes when the game does.

- **One-time writs.** Once the game shows that writs are no longer daily (a writ's quest window, or "You're Hired!" or "Special Deliveries" appearing), plans use the new reputation: 175 for Journeyman, 225 for Expert and 300 for Artisan. The coin pouches are estimated from the new maximums (1g, 2g 50s, 6g) until pouches are seen in game. A chat line says when the switch happens.
- **Done writs stay done.** A writ this character has handed in since the change is never planned again. Its tooltip says "already done by this character (once only)", and the table marks it as done. The game itself doesn't show this yet.
- **Levels.** Expert writs need level 20 and Artisan writs level 35. Plans leave them out below that, and the tooltip says which level a writ needs.
- **One day.** With one-time writs there is nothing to spread over days, so the By when choice is hidden and plans are for today.
- **The quests after the Shipping Label.** Once the label is handed in, the plan says what's next. For "You're Hired!", that's 3 more stocked crates for +3,000 rep, 25 Favor and a Sealed Journeyman Writ. When you've taken "Special Deliveries" or finished "You're Hired!", its +4,000 counts toward your goal. The plan then includes at least the writs it still needs, counting the writs handed in since the change.
- **By hand.** `/writs rules onetime`, `/writs rules daily`, or `/writs rules auto` to go back to what the game shows. `/writs debug` shows the rules in use and the quests it has learnt.
- Before the change nothing is different: plans are daily, as before.

## 0.23.3

- Merchant's Favor: Fill (and the Writs macro) now fills only the crates the plan chose. Before, it filled any crate it could, so empty crates of yours that the plan had left out on purpose got filled too, with your own costly items (Large Radiant Shards and the like), giving Favor you had not asked for.
- Merchant's Favor: Sealed crates you already hold now count in "Back from hand-ins" and in the hand-in tracker. They always counted toward the Favor, but the money they pay back was missing.
- New end-to-end tests (not in the download). They play both factions at levels 5 to 60 from every flight point: scan, plan, buy every line, take the mail, follow the guide or fill and hand in the crates, then check the result against the plan.

## 0.23.2

- Merchant's Favor: crates and items you already have are no longer counted as free. They are used before buying more of the same, but at what they would sell for on the Auction House, so the plan no longer fills one of your crates with 4g of Large Radiant Shards because the shards were in your bags. Before, those crates were part of the plan's Favor but not on the buy list, so you could hand in everything you bought and still come up short.
- Merchant's Favor: when the plan does use your own crates, it says so ("36 to buy, 4 of your own crates: fill and hand in all 40") and lists what of yours it uses and what that is worth.
- Buying: when a price has gone up more than 25% since the scan, the Buy button turns red and shows the rise ("Price up 32%: Buy 20 for 4g 3s"). Clicking it buys; Skip skips. The separate Anyway button is gone, and the table's Buy button works the same way.

## 0.23.1

- Merchant's Favor: the money back from a Sealed crate hand-in was wrong. It is 50c for each Favor the crate gives, so a crafted crate pays twice what a gathered crate of the same tier pays: gathered 2s 50c, 5s, 7s 50c and 10s, crafted 5s, 10s, 15s and 20s (Apprentice to Artisan). The addon had 5s, 7s 50c, 10s and 12s 50c for both, so it promised too much back for gathered crates and too little for crafted ones. The plan, its "Back from hand-ins", the tooltips, the table and the hand-in tracker all use the right amounts now, and the plan may pick different crates.
- Merchant's Favor: the plan shows how it reaches the Favor you typed, for example "= 400 Favor: 340 from crates + 10 you hold + 50 from the Shipping Label". The box is the Favor you want to have, not the Favor to gain, so what you hold and the Shipping Label come off the crates. `/writs debug` shows the same sum.

## 0.23.0

- The lines the addon adds to item tooltips have a switch that is easy to find: a tick box under the panel's cog (Lines on item tooltips), the first tick box in the options, and `/writs tooltip` (or `/writs tooltip on`, `/writs tooltip off`). They are all the same switch. Off: nothing is added, and item tooltips are as the game has them.
- Turning it off or on takes effect at once, with no reload: a tooltip left on screen by a clicked link is drawn again, with or without the lines.
- Hand-ins and mailboxes brought up to date with today's map data: 14 of the people who take writs stand a few yards from where the addon had them (Murache in Ashenvale the furthest, about 40 yards), and the mailbox by the flight master is a nearer one in Orgrimmar, Undercity and Stormwind.

## 0.22.0

- The panel no longer opens by itself with the Auction House: click **Writs and Favors** at the top left of the Auction House (right-click: every writ and crate in one table). To have it open with the Auction House as before, tick Open the panel with the Auction House in the options.
- Closing the panel stops a scan that is under way.
- After a disconnect, a relog or a /reload, opening the panel anywhere brings the plan back from your last scan, with what you bought counted.

## 0.21.0

### Lower levels
- Below level 45 the plan takes you to Friendly by the quickest hand-ins near home, adding others only when those are not enough. Horde: Ashenvale, the south of Felwood and Stonetalon (Ashenvale and Felwood's south, with the Shipping Label, are exactly Friendly). Alliance: Duskwood, Swamp of Sorrows and Wetlands. From 45 it goes to zones up to 3 levels above yours. Off in the options (Only plan writ hand-ins for my level).
- A hand-in in a zone well above your level says so, on the plan and in the guide.
- The three hand-ins on Archmage Xylem's tower in Azshara are only planned from level 45, which the way up needs.
- Routes use only the flight points you have. Open a flight master's map once on each continent so the addon knows them; until then it goes by your level.
- Crates your level is too low to hand in (Expert from 20, Artisan from 35) are not bought.

### Reputation and Favor
- One page for both: pick the standing to reach (or No reputation), by when, and type the Merchant's Favor you want to hold at the end.
- **Recipes** (beside the Favor box): the recipes sold for Merchant's Favor, for your professions, less the ones you know, and the other rewards. Tick the ones you want and the Favor box becomes what they cost.
- **Forged Delivery Receipts** (the cog's menu, off by default): empty Waylaid Crates handed in for 50 reputation each, in place of writs where that is cheaper or quicker, or for the whole goal (Crates only: no writs at all). Two steps, so crates to fill and crates to leave empty are never bought together: first the Favor, then the empty crates and a receipt on each. They are sold from Friendly, so below it the plan takes writs there first. Crates, receipts and Favor you already have are counted, and the crates are handed in for you.
- Shipping Label: it comes from the first Waylaid Crate you fill, not from a writ. If you do not have it the plan buys and fills one crate for it. Its 50 Favor is counted as well as its 2,000 reputation, and its quest is taken for you when you use it.

### Buying and the route
- Simpler: the panel buys what you need, then **Guide me** or **Send to RestedXP** (under the Buy button) takes you round the hand-ins. The Route window, its map, My picks and the OpenMap drawing are gone.
- The plan reads in a few lines: what it is, whether it reaches your goal, and what you have to do. The rest, with what you pay now and what the hand-ins pay back, is on its tooltip.
- By PLAN on the panel: Auto plan, or What I have (the writs you already hold, with nothing to buy).
- Guide me: the writ and the coin pouch are icons to click, a Next step button, every writ for the same NPC started before you talk to them, and a mailbox step takes what it asks for out of the mail (never mail with money to pay; off in the options).
- A "Writs" macro among your general macros that does what is next: open a coin pouch, use the step's writ, put a receipt on a crate, fill a crate, talk to the crate hand-in. /writs macro picks it up for an action bar. Off in the options.
- 27 more hand-ins: 14 Artisan and Expert writs are still without one (41 before).
- A short tour the first time the panel opens (/writs tour to see it again), and an options page (Esc, Options, AddOns, or /writs options).
- Fill counts only the crates your items will fill, and Fill ignores a click while the last one is still casting.

### Fixed
- Why nothing can be planned is always said on the panel. Below level 10 it says writs and crates need level 10, not that there are no crates.
- Scan prices are kept for the right realm now that the game gives no realm name.
- The plan could ask for far more crates than were on the Auction House: what a scan no longer finds is now dropped.
- The Elixir of Ogre's Strength writ was on the wrong quest, so handing it in was not noticed. Torwa Pathfinder is in Un'Goro Crater, not Tanaris.
- "Script ran too long" on plans that need most of the writs.
- A purchase the Auction House never answers (the auction sold a moment before) is looked up again, not left on "Buying...".
- Writs in the mail keep counting as held away from a mailbox.
- In combat the panel and the guide window wait to be shown, hidden or moved, which the game blocks.
- Starting away from a town: the nearest flight point of the zone, not any of them.
- Clearer buttons on the mailbox and bank reminder, which can be turned off; dropdowns that look like dropdowns; lines that no longer break before a lone word or run over a name.

## 0.20.0
- Guide me: the hand-in route step by step with no other addon. A waypoint for each place, a button that targets who takes the writ, stars them and uses it, and the hand-in done for you. RestedXP is still there if you prefer it.
- Two more hand-ins (Mechanical Dragonling, Potion of Demonslaying) and six hand-in positions corrected.
- A writ with no known hand-in: use it, and the addon reads where the game marks it (/writs places).

## 0.19.1
- Listed under Auctions in the game's AddOns list.
- The route on the world map sits on the map's left; folded, its tab is at the bottom left. The "Every zone" list is gone, so the steps have more room.
- A cog for the options.
- The mailbox and bank reminder is as tall as its text (its buttons sat on the last line).

## 0.19.0
- Alliance: the addon now works for both sides. The Alliance has its own routes, reputation (Azeroth Commerce Authority) and crate hand-in (Marcy Baker at Three Corners in Redridge Mountains). New and not played yet: please report anything odd.

## 0.18.0
- Asks before the first purchase if your mailbox or bank hasn't been opened, so you don't buy what you already have.
- The logo on the panel and the table. No more lines under the headings. Browse all sits on the panel's top edge.

## 0.17.0
- Buy from the table: click a row, then Buy. A writ with its items, or a crate with its cheapest fill; the same button buys another.
- Free bag slots are counted for you. Days read "today", "tomorrow", "in 3 days".
- Routes: mailbox stops where they are least out of the way; a druid's Teleport: Moonglade and a mage's teleports used as often as they help.
- Crate auto hand-in no longer gets stuck on a crate you don't hold.
- Table columns renamed "Cost / rep" and "Cost / Favor"; the Kind column removed.

## 0.16.1
- Fixed button labels being blank the first time the panel opened.

## 0.16.0
- Item tooltips, the Browse all table, a minimap button, game clients that aren't English, prices kept for each realm and faction.
