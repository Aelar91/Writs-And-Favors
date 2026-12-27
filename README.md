<img src="media/logo.png" width="96" alt="Writs and Favors">

# Writs and Favors

A World of Warcraft: Forever addon. **Writs and Favors** works out your Craftsman's Writs and Merchant's Favor for you, in game. Tell it the standing you want. It scans the Auction House, picks the writs that get you there for the least gold (or the least time), buys them with a click each, and gives you the route to hand them in.

**Horde and Alliance.** Each side has its own routes, reputation and crate hand-in: Durotar Supply and Logistics and Dokimi in the Crossroads for the Horde; the Azeroth Commerce Authority and Marcy Baker at Three Corners in Redridge Mountains for the Alliance. The Alliance side is new and hasn't been played yet, so please report anything odd.

## Craftsman's Writs

- **Plans to your goal.** Pick the standing to reach. The plan shows how many writs, the reputation, the gold and the minutes. It uses the rules since December 2026: each writ once, for 175, 225 or 300 reputation.
- **The big quests first.** The Shipping Label, "You're Hired!" and "Special Deliveries" give 9,000 reputation for 4 filled crates and 3 writs. The plan buys for them, and does them in the order that counts.
- **Forged Delivery Receipts.** Turn them on in the cog's menu and the plan uses empty Waylaid Crates (50 reputation each, 15 Favor a receipt) in place of writs where that costs less, in two steps: first the Favor, then the crates. New and off by default.
- **For your level.** Below 45 it takes you to Friendly by the quickest hand-ins near home, and says so when one is in a zone well above your level. The Shipping Label's crate, its 2,000 reputation and its 50 Favor are part of the plan.
- **Cheapest or quickest.** One slider goes from the cheapest writs wherever they hand in, to writs close together for a shorter run.
- **Quick scans.** It searches only for the writs and their items. Scanning again within 15 minutes refreshes only what has gone stale.
- **One click a purchase.** The buy list goes line by line. If a price has gone up more than 25% since the scan, it asks before buying.
- **Counts what you have.** Writs and items in your bags, mailbox and bank come off the list first. It reminds you before buying if you haven't opened your mailbox or bank.
- **Guide me.** The route step by step with no other addon: a waypoint for each place, the writ and the coin pouch as icons to click, a Next step button, and the hand-in done for you. At a mailbox it takes out what the step needs.
- **A Writs macro.** One button that does what is next: open a coin pouch, use the writ, fill a crate. `/writs macro` puts it on your cursor for an action bar.
- **What I have.** Already holding writs? Pick What I have and it routes those, with nothing to buy.
- **The hand-in route.** The quickest order by flight, boat, zeppelin or tram, Hearthstone and class teleports. It uses only the flight points you have (open a flight master's map once on each continent), counts your free bag slots and stops at mailboxes where they are least out of the way.

## Merchant's Favor

- Finds the cheapest Waylaid Crates to fill for the Favor you want, without buying past it, and shows what the hand-ins pay back.
- **Make it yourself.** With Mining, Engineering, Leatherworking or Tailoring, it buys ore, cloth or leather instead of the finished goods where that is cheaper, and says what to make.
- Buys the crates and what goes in them, then fills a crate each click.
- Hands in your Sealed crates when you talk to Dokimi (Horde) or Marcy Baker (Alliance). Hold Shift to talk normally.
- **Recipes and rewards.** Tick the recipes you want (your professions, less the ones you know) and the Favor you need is worked out for you.
- Shows how much Favor you hold.

## Tooltips, table and minimap button

- **Item tooltips.** Hover a writ, a writ's item, a Waylaid Crate or a bundle item anywhere. The tooltip shows what it still costs you, what it gives, and the cost per reputation or per Favor.
- **Browse all.** Every writ and every crate in one table. Click a column to sort; the best value is marked.
- **Buy from the table.** Click a row, then Buy: a writ with its items, or a crate with its cheapest fill. The same button buys another, so the cheapest crate can be bought again and again.
- **Minimap button.** Left-click for the panel, right-click for the table.
- **Options.** A page in the game's options (Esc, Options, AddOns): have the panel open with the Auction House, turn the lines on item tooltips off (also a tick box under the panel's cog), the minimap button or the mailbox and bank reminder, and set the panel's size.
- **Any game language.** Auction House searches use your game's own item names. The panel's text is English.

## Better with (all optional)

- **RestedXP Guides:** the hand-in route as a RestedXP guide, if you prefer it to the built-in one.
- **Auctionator or TradeSkillMaster:** a first plan from their last prices, before you scan yourself.

## Getting started

1. Open the Auction House and click **Writs and Favors** at its top left. The panel opens beside it (`/writs` opens it anywhere).
2. Pick the standing to reach, then click **Scan**.
3. Click the buy button once for each line of the buy list.
4. Click **Guide me** to be taken round the hand-ins, or **Send to RestedXP** for the same route as a RestedXP guide.

For Merchant's Favor, type the Favor you want in the **Favor** box. Pick **No reputation** (or type `/favor`) to plan Favor alone.

## Commands

| Command | What it does |
|---|---|
| `/writs` | Opens the panel on the writs |
| `/wf` | Opens or closes the panel |
| `/favor` | Opens the panel on Merchant's Favor |
| `/writs browse` | Opens the table of every writ and crate |
| `/writs guide` | Stops Guide me |
| `/writs macro` | Puts the Writs macro on your cursor, for an action bar |
| `/writs tour` | Shows the short tour of the panel again |
| `/writs options` | Opens the addon's page in the game's options (Esc, Options, AddOns) |
| `/writs held` | Shows what it counts as held |
| `/writs scale 1.2` | Sets the panel's size |
| `/writs rules` | Shows the writ rules in use; `/writs rules daily` plans with the old daily ones |
| `/writs reset` | Puts the panel back beside the Auction House |
| `/writs minimap` | Shows or hides the minimap button |
| `/writs tooltip` | Turns the addon's lines on item tooltips off or on (`/writs tooltip on`, `/writs tooltip off`) |
| `/writs places` | Lists the hand-ins the addon has learnt in game |
| `/writs debug` | Prints details to send with a problem report |

## Good to know

- Every purchase is your own click. The game doesn't let addons buy by themselves.
- Prices are from the moment you scan. The buy button always shows the live price.
- Prices are kept for each realm and faction.
- Open your mailbox and bank once so the addon can see what's in them.
- 14 of the Artisan and Expert writs have no known hand-in yet, so they are not routed. Buy one, use it, and the addon keeps where the game marks it; `/writs places` lists them to send in.

## Credits and licence

Free software under the GPL version 3. Source: [github.com/Aelar91/Writs-And-Favors](https://github.com/Aelar91/Writs-And-Favors). The travel data is made from [Polestar](https://github.com/fitzforge/polestar)'s reference data (GPL-3.0). The writ and crate facts were looked up on Wowhead, and flight prices and item details come from Blizzard's client data by way of wago.tools. The full list is in CREDITS.txt inside the addon. No libraries are bundled.

World of Warcraft is a trademark of Blizzard Entertainment. This addon is not made or endorsed by Blizzard.

## Install

From CurseForge, or by hand: download the latest release's zip and unzip it so the folder sits at
`World of Warcraft\_forever_\Interface\AddOns\WritsAndFavors`. A new addon needs the game restarted, not just /reload.

## This repository

The addon as it is released, written by a script from its source elsewhere: changes made here by hand are not
kept (see CLAUDE.md). A version tag is packaged and uploaded to CurseForge by the GitHub Action in
`.github/workflows`. Licence: GPL-3.0 (LICENSE.txt); the data's sources are in CREDITS.txt.
