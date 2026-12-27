Writs and Favors 0.25.0
=======================

Craftsman's Writs and Merchant's Favor, planned in game. It scans the Auction House, picks the writs that reach your
reputation goal for the least gold (or the least time), buys them a click each, and gives you the hand-in route. It
also finds the cheapest Waylaid Crates for Merchant's Favor, fills them and hands them in.

Horde and Alliance. Each side has its own routes, reputation and crate hand-in: Durotar Supply and Logistics and
Dokimi in the Crossroads for the Horde; the Azeroth Commerce Authority and Marcy Baker at Three Corners in Redridge
Mountains for the Alliance. The Alliance side is new in 0.19.0 and has not been played yet: please report anything
odd (a hand-in NPC who won't talk to you, a Hearthstone it doesn't recognise, a route that makes no sense).

Install
-------
1. Close the game (a new addon needs a restart, not just /reload).
2. Unzip so the folder sits at:  World of Warcraft\_forever_\Interface\AddOns\WritsAndFavors
3. Start the game. On the character screen, AddOns: make sure "Writs and Favors" is ticked.

Works on its own. Better with (all optional):
- RestedXP (RXPGuides): the hand-in route as a guide with the arrow.
- Auctionator or TradeSkillMaster: a first plan from their last scan, before you scan yourself.

Writs
-----
1. Open the Auction House. The panel opens beside it (/writs opens it anywhere).
2. Pick the standing to reach. Each writ is once only; the plan starts with the Shipping Label, "You're Hired!" and
   "Special Deliveries", which give 9,000 reputation for 4 filled crates and 3 writs. The slider: left for the cheapest writs wherever they
   are, right for writs close together (a shorter run that costs a bit more).
3. Click Scan. It searches for the writs, then their items, and plans by itself. "Scan again" within 15 minutes only
   refreshes what has gone stale; Shift-click scans everything.
4. THIS PLAN says how many writs, the reputation, the gold and the minutes. The BUY LIST is what to buy.
5. Buy: click the big button once for each line. Stackable things (potions, cloth) take two clicks, "Check price"
   then "Buy". If a price has gone up more than 25% since the scan it asks for "Anyway"; "Skip" moves on.
   What you buy arrives in your mailbox.
6. Then the way round, starting at a mailbox to collect what you bought. "Guide me" (under the Buy button) takes
   you through it with no other addon: a waypoint for each place, a small window saying what to do, a button that
   targets who takes the writ, stars them and uses it, and the hand-in done for you when you talk to them (hold
   Shift to do it yourself). It moves on by itself as each step is done; < and > go by hand, x or /writs guide
   stops it. "Send to RestedXP" opens the same route as a RestedXP guide instead. "What I have" (by PLAN) makes
   both go round the writs you already hold, with nothing to buy.

Writs and items in your bags, mailbox and bank count first: open your mailbox and bank once so it can see them.
Hover the "You already have" line for what it counted. The cog (title bar): buying for today or every day, and whether to skip
writs with only a few listed. Your free bag slots are counted for you: the route stops at a mailbox for as much as
fits, hands it in, and stops at the next mailbox for more. More free slots means fewer mailbox stops.

Tooltips, the table and the minimap button
------------------------------------------
- Hover a writ, a writ's item, a Waylaid Crate or a bundle item anywhere (bags, mail, Auction House): the tooltip
  says what it still costs you, what it gives, and what that comes to a reputation or a Favor.
- "Browse" (the panel's title bar, or right-click the minimap button): every writ and every crate in a table.
  Click a column to sort by it; the best value is marked. "Cost / rep" and "Cost / Favor" are the gold one
  reputation or one Favor costs.
- Buying from the table (at the Auction House): click a row, then the Buy button at the bottom. One click starts,
  then a click buys each thing (two for stackables: Check price, then Buy). A writ buys the writ and its items; a
  crate buys the crate and its cheapest fill. When it is done the same button buys another, so the cheapest crate
  can be bought again and again. Double-clicking a row starts it too.
- The minimap button: left-click opens the panel, right-click the table, drag moves it.

Merchant's Favor
----------------
1. Type the Favor you want to have in the Favor box. "Recipes" beside it lists the recipes sold for Favor for your
   professions (not the ones you know): tick the ones you want and the box becomes what they cost.
   For Favor alone, pick "No reputation" (or type /favor).
2. Click Scan ("Scan crates" with No reputation).
3. Buy each line, take everything out of the mail, then click "Fill" again and again: each click fills the next crate.
4. The Waypoint button puts a waypoint on who takes your crates (Dokimi, or Marcy Baker for the Alliance). With "Auto hand-in: on", talking to her hands in your Sealed crates,
   one each time. Hold Shift to talk to her normally.

Commands
--------
/writs          the panel on the writs          /favor    the panel on Merchant's Favor
/writs held     what it counts as held          /writs held forget   forget the mail and bank it remembers
/writs scale 1.2   the panel's size (or A- / A+)   /writs reset   back beside the Auction House
/writs browse   the table of every writ and crate   /writs minimap   the minimap button on or off
/writs tooltip  its tooltip lines off or on           /writs places    the hand-ins it has learnt (see below)
/writs options  the addon's page in the game's options (Esc, Options, AddOns)
/writs tour     the short tour of the panel again

Known limits
------------
- Every purchase is a click: the game doesn't let addons buy on their own.
- Prices are the moment you scan; listings can sell before you buy. The buy button always shows the live price.
- A very big goal in 1 day (100 or so writs) makes the plan pause for a moment.
- Fill only works out of combat.
- Prices are kept for each realm and faction: a character on another realm scans its own.
- 27 of the Artisan and Expert writs have no known hand-in yet (the table says "not known yet"), so they are not
  planned or routed. The game marks the place on your map once a writ has been used: buy one of those writs, use
  it, and the addon keeps where it goes. Type /writs places and send the lines in, and the next version routes
  them.
- Auto hand-in (at Dokimi or Marcy Baker) hands in one Sealed crate each time the quest window opens. If she does not offer the next
  one by herself, talk to her again.
- Other languages: the Auction House searches use your game's own item names, so scans and buying work, but the
  panel's words are English, a scan takes more searches, and the Hearthstone may not be recognised.

If something goes wrong
-----------------------
Type /writs debug and copy what it prints in chat. If you have BugSack, copy the error from it too (the file name and
line matter). Say what you clicked just before, and what the status line at the bottom of the panel said.
