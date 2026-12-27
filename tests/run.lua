-- Writs and Favors end-to-end tests: luajit test/e2e/run.lua [filter] here (luajit tests/run.lua in the release repository)
-- Each test builds a fresh game world (tests/wow.lua), loads the addon as the game does, and plays
-- a player's way through it: scan, plan, buy every line, take the mail, follow the guide or fill and
-- hand in the crates, and checks what came out against what the addon promised.
package.path = (arg[0]:match('^(.*)[/\\]') or '.') .. '/?.lua;' .. package.path
local W = require('wow')
local FILTER = arg[1]
local VERBOSE = os.getenv('VERBOSE')

local failures, ran = 0, 0
local function rng(seed)
	local s = seed or 1
	return function(a, b) s = (s * 1103515245 + 12345) % 2147483648; return a + math.floor(s / 65536) % (b - a + 1) end
end

-- the game's own numbers, kept apart from the addon's data so a wrong value there is caught
local TRUE = {
	favor = { gathered = { apprentice = 5, journeyman = 10, expert = 15, artisan = 20 }, crafted = { apprentice = 10, journeyman = 20, expert = 30, artisan = 40 } },
	moneyPerFavor = 50,
	rep = { journeyman = 175, expert = 225, artisan = 300 },
	-- the quests after the Shipping Label (Blizzard's notes of 2026-12-08)
	hired = { Horde = 100361, Alliance = 100360, crates = 3, rep = 3000, favor = 25 },
	deliveries = { Horde = 100363, Alliance = 100362, writs = 3, rep = 4000, favor = 30 },
}

-- the market ------------------------------------------------------------------------------------------
local function stock(world, seed, o)
	o = o or {}
	local D, AH, r = world.ns.D, world.AH, rng(seed or 7)
	for _, w in ipairs(D.writs) do
		local writ, _, item, n, tier, _, _, _, stack = unpack(w)
		if not o.noWrits then
			local base = ({ journeyman = 300, expert = 1500, artisan = 6000 })[tier] or 500
			AH.List(writ, base + r(0, base), o.thin and r(1, 3) or r(5, 14), 'item')
			if (stack or 1) > 1 then AH.List(item, r(20, 400), o.thin and r(1, n) or r(n * 6, n * 20), 'commodity')
			else for _ = 1, o.thin and r(1, 2) or r(6, 12) do AH.List(item, r(500, 9000), 1, 'item') end end
		end
	end
	if not o.noCrates then
		for _, c in ipairs(D.waylaid.crates) do
			AH.List(c[1], r(50, 300), r(20, 120), 'commodity')
			for _, opt in ipairs(c[5]) do
				if not AH.listings[opt[1]] then
					local hi = (opt[2] <= 2) and 30000 or (opt[2] <= 6 and 8000 or 400)
					AH.List(opt[1], r(5, hi), r(opt[2] * 3, opt[2] * 60), 'commodity')
				end
			end
		end
	end
end

local function prepare(world)
	local D = world.ns.D
	for _, w in ipairs(D.writs) do world.names[w[1]] = w[7]; world.names[w[3]] = w[8] end
	for id, n in pairs(D.waylaid.names) do if not n:match('^Item %d') then world.names[id] = n end end
	for kind, tiers in pairs(D.waylaid.sealed) do for tier, id in pairs(tiers) do world.names[id] = 'Sealed ' .. tier .. ' Crate (' .. kind .. ')' end end
	world.names[D.label.item] = 'Shipping Label'
	world.names[262902] = 'Forged Delivery Receipt'
	for _, id in ipairs(world.ns.Guide and world.ns.Guide.POUCHES or {}) do world.names[id] = 'Coin Pouch' end
	world.herb = {}
	for _, id in ipairs(D.waylaid.herbs) do world.herb[id] = true end
	local lv = { apprentice = 10, journeyman = 10, expert = 20, artisan = 35 }
	for _, c in ipairs(D.waylaid.crates) do world.minLevel[c[1]] = lv[c[2]] end
	for _, p in ipairs(D.places) do world.mapNames[p[3]] = p[2] end
	world.factionName = D.factionName
end

local function at(world, map, x, y) world.P.map, world.P.x, world.P.y = map, x / 100, y / 100 end
local function atNode(world, node) local n = world.ns.D.nodes[node]; at(world, n[2], n[3], n[4]) end

local function newWorld(cfg)
	local world = W.New(cfg)
	world.expected = { 'RegisterEvent' }
	if not world.Load(cfg.saved) then return world end
	prepare(world)
	if cfg.node then atNode(world, cfg.node) end
	if cfg.label == 'done' then world.P.quests[world.ns.D.label.quest] = true end
	world.Login()
	return world
end

local function ui(world) return world.ns.UI and world.ns.UI.parts() end
local function planOf(world) return world.ns.UI and world.ns.UI.plan() end
local function strip(s) return ((s or ''):gsub('|c%x%x%x%x%x%x%x%x', ''):gsub('|r', ''):gsub('\194\160', ' ')) end
local function settings(world) return world.env.WritsAndFavorsDB.settings end
local function money(c) return world_Money and world_Money(c) or tostring(c) end

-- checks ----------------------------------------------------------------------------------------------
local function report(name, world, extra)
	ran = ran + 1
	local rep = {}
	for _, x in ipairs(world and world.Report() or {}) do
		-- /writs debug prints raw values on purpose
		if not (x:find('TEXT chat', 1, true) and (x:find('Writs:|r start ', 1, true) or x:find('Writs:|r scan: stage', 1, true))) then rep[#rep + 1] = x end
	end
	for _, x in ipairs(extra or {}) do rep[#rep + 1] = x end
	if #rep > 0 then failures = failures + 1 end
	io.write(('%s %s\n'):format(#rep == 0 and 'ok  ' or 'FAIL', name))
	for i, p in ipairs(rep) do if i <= 14 then io.write('     ', (p:gsub('\n', ' <- ')):sub(1, 1200), '\n') end end
	if #rep > 14 then io.write('     ... and ', #rep - 14, ' more\n') end
	if VERBOSE and world and world.env.WritsAndFavorsDB and world.env.WritsAndFavorsDB.log then
		local log = world.env.WritsAndFavorsDB.log
		for i = math.max(1, #log - 30), #log do io.write('     LOG ', log[i], '\n') end
	end
end

-- player actions ----------------------------------------------------------------------------------------
local function openMailAndBank(world) world.OpenMail(); world.Run(1); world.CloseMail(); world.OpenBank(); world.Run(1); world.env.BankFrame._shown = false; world.Fire('BANKFRAME_CLOSED') end

-- clicks Buy until the list is done; returns lines done, lines, clicks, red clicks
local function buyAll(world)
	local u, Buy = ui(world), world.ns.Buy
	local clicks, red, idle = 0, 0, 0
	for _ = 1, 3000 do
		world.Run(1.5)
		local list, cur = Buy.List()
		if not list or cur > #list then break end
		local st = Buy.Step()
		if st == 'ready' and u.buy:IsEnabled() and u.buy:IsShown() then
			if u.buy.warn then red = red + 1 end
			u.buy:Click()
			clicks, idle = clicks + 1, 0
		elseif st == 'idle' then
			idle = idle + 1
			if idle > 3 then u.skip:Click(); idle = 0 end
		end
	end
	local list = Buy.List()
	local done = 0
	for _, e in ipairs(list or {}) do if e.bought >= e.need then done = done + 1 end end
	return done, list and #list or 0, clicks, red
end

local function takeMail(world)
	for id, n in pairs(world.P.mail) do world.P.bags[id] = (world.P.bags[id] or 0) + n end
	world.P.mail = {}
	world.OpenMail(); world.Run(1); world.CloseMail()
	world.Fire('BAG_UPDATE_DELAYED'); world.Run(2)
end

-- An NPC who takes Sealed crates; answers the addon's quest clicks as the game does. "You're Hired!" is offered once the
-- Shipping Label is in and counts the crates handed in from then; "Special Deliveries" once that's done, and counts the
-- writs done already. world.noChain: neither is offered (players have reported it).
local function talkTo(world, npcId, offers)
	local P, D = world.P, world.ns.D
	local H, S = TRUE.hired[D.side], TRUE.deliveries[D.side]
	world.npc = 'Hand-in NPC'
	local guid = 'Creature-0-1-2-3-' .. npcId .. '-0000'
	local oldGUID = world.env.UnitGUID
	world.env.UnitGUID = function(u) if u == 'npc' or u == 'target' then return guid end return oldGUID(u) end
	local questItem = {}
	for kind, tiers in pairs(D.waylaid.quests) do for tier, q in pairs(tiers) do questItem[q] = { item = D.waylaid.sealed[kind][tier], kind = kind, tier = tier } end end
	local got = { favor = 0, money = 0, n = 0 }
	-- the player uses the label in the bags: its quest is taken
	if (P.bags[D.label.item] or 0) > 0 and not P.quests[D.label.quest] then P.bags[D.label.item] = nil; P.onQuest[D.label.quest] = true end
	local function writsDone() local n = 0; for _, w in ipairs(D.writs) do if P.quests[w[2]] then n = n + 1 end end return n end
	local function complete(q)
		if q == H then return (P.hiredCrates or 0) >= TRUE.hired.crates end
		if q == S then return writsDone() >= TRUE.deliveries.writs end
		return true
	end
	P.objectives = setmetatable({}, { __index = function(_, q)
		if q == H then local n = math.min(TRUE.hired.crates, P.hiredCrates or 0); return { { numFulfilled = n, numRequired = TRUE.hired.crates, finished = n >= TRUE.hired.crates } } end
		if q == S then local n = math.min(TRUE.deliveries.writs, writsDone()); return { { numFulfilled = n, numRequired = TRUE.deliveries.writs, finished = n >= TRUE.deliveries.writs } } end
	end })
	world.env.C_GossipInfo.GetActiveQuests = function()
		local out = {}
		for _, q in ipairs({ D.label.quest, H, S }) do if P.onQuest[q] then out[#out + 1] = { questID = q, isComplete = complete(q) } end end
		return out
	end
	world.env.C_GossipInfo.GetAvailableQuests = function()
		local out = {}
		for q, x in pairs(questItem) do if (P.bags[x.item] or 0) > 0 then out[#out + 1] = { questID = q } end end
		table.sort(out, function(a, b) return a.questID < b.questID end)
		if not world.noChain then
			if P.quests[D.label.quest] and not P.quests[H] and not P.onQuest[H] then out[#out + 1] = { questID = H } end
			if P.quests[H] and not P.quests[S] and not P.onQuest[S] then out[#out + 1] = { questID = S } end
		end
		return out
	end
	local function pick(event) return function(q) world.questID = q; world.env.GossipFrame._shown = false; world.env.C_Timer.After(0.1, function() world.Fire(event) end) end end
	world.env.C_GossipInfo.SelectAvailableQuest = pick('QUEST_DETAIL')
	world.env.C_GossipInfo.SelectActiveQuest = pick('QUEST_PROGRESS')
	world.env.AcceptQuest = function()
		local q = world.questID
		if q == H or q == S then
			P.onQuest[q] = true; P.taken = P.taken or {}; P.taken[q] = P.cratesIn or 0
			return world.env.C_Timer.After(0.1, function() world.Fire('QUEST_ACCEPTED', q) end)
		end
		world.env.C_Timer.After(0.1, function() world.Fire('QUEST_PROGRESS') end)
	end
	world.env.IsQuestCompletable = function() return complete(world.questID) end
	world.env.CompleteQuest = function() world.env.C_Timer.After(0.1, function() world.Fire('QUEST_COMPLETE') end) end
	world.env.GetNumQuestChoices = function() return world.questID == S and 3 or 0 end
	local function reward(q, rep, favor)
		P.onQuest[q], P.quests[q] = nil, true
		P.rep, P.favor = P.rep + rep, P.favor + favor
		world.env.C_Timer.After(0.05, function() world.Fire('QUEST_TURNED_IN', q, 0, 0); world.Fire('CURRENCY_DISPLAY_UPDATE') end)
	end
	world.env.GetQuestReward = function()
		local q = world.questID
		if P.onQuest[q] and complete(q) then
			if q == D.label.quest then return reward(q, 2000, 50) end
			if q == H then return reward(q, TRUE.hired.rep, TRUE.hired.favor) end
			if q == S then world.choseForPlayer = true; return end
		end
		local x = questItem[q]
		if x and (P.bags[x.item] or 0) > 0 then
			P.bags[x.item] = P.bags[x.item] - 1
			P.cratesIn = (P.cratesIn or 0) + 1
			if P.onQuest[H] then P.hiredCrates = (P.hiredCrates or 0) + 1 end
			local f = TRUE.favor[x.kind][x.tier]
			local m = f * TRUE.moneyPerFavor
			P.favor, P.money = P.favor + f, P.money + m
			got.favor, got.money, got.n = got.favor + f, got.money + m, got.n + 1
			world.env.C_Timer.After(0.05, function() world.Fire('QUEST_TURNED_IN', q, 0, m); world.Fire('CURRENCY_DISPLAY_UPDATE'); world.Fire('BAG_UPDATE_DELAYED') end)
		end
	end
	for _ = 1, (offers or 500) do
		local todo = #world.env.C_GossipInfo.GetAvailableQuests()
		for _, a in ipairs(world.env.C_GossipInfo.GetActiveQuests()) do if a.isComplete then todo = todo + 1 end end
		if todo == 0 then break end
		world.env.GossipFrame._shown = true
		local mark = P.rep + P.favor * 1e6 + (P.onQuest[H] and 1 or 0) * 0.5 + (P.onQuest[S] and 1 or 0) * 0.25
		world.Fire('GOSSIP_SHOW')
		world.Run(3)
		-- the player picks the Special Deliveries' writ: a choice is never made for them
		if world.questID == S and P.onQuest[S] and complete(S) then reward(S, TRUE.deliveries.rep, TRUE.deliveries.favor); world.Run(1) end
		if mark == P.rep + P.favor * 1e6 + (P.onQuest[H] and 1 or 0) * 0.5 + (P.onQuest[S] and 1 or 0) * 0.25 then
			-- (nothing came of it: once more would be the same)
			got.stuck = true
			break
		end
	end
	world.env.C_GossipInfo.GetActiveQuests = function() return {} end
	world.env.C_GossipInfo.GetAvailableQuests = function() return {} end
	world.env.GossipFrame._shown = false
	world.Fire('GOSSIP_CLOSED')
	world.env.UnitGUID = oldGUID
	world.npc = nil
	return got
end

-- what the Fill button does: run its macro, as the game would
local function fillAll(world)
	local u, D, P = ui(world), world.ns.D, world.P
	local sealedOf, crate = {}, {}
	for _, c in ipairs(D.waylaid.crates) do crate[c[1]] = c; sealedOf[c[1]] = D.waylaid.sealed[c[3]][c[2]] end
	local n = 0
	for _ = 1, 2000 do
		u.fill.update()
		world.fireScript(u.fill, 'PreClick', 'LeftButton')
		local body = u.fill:GetAttribute('macrotext') or ''
		local c, item = body:match('/use item:(%d+)\n/use item:(%d+)')
		if not c then break end
		c, item = tonumber(c), tonumber(item)
		local need
		for _, o in ipairs(crate[c][5]) do if o[1] == item then need = o[2] end end
		if (P.bags[c] or 0) < 1 or (P.bags[item] or 0) < need then return n, 'Fill picked ' .. c .. ' with ' .. item .. ' but the bags lack them' end
		P.bags[c] = P.bags[c] - 1
		P.bags[item] = P.bags[item] - need
		P.bags[sealedOf[c]] = (P.bags[sealedOf[c]] or 0) + 1
		-- the game hands over the Shipping Label with the first crate you ever fill
		if not P.quests[D.label.quest] and not P.labelGiven then P.labelGiven = true; P.bags[D.label.item] = 1 end
		n = n + 1
		world.Fire('BAG_UPDATE_DELAYED'); world.Run(1)
	end
	return n
end

-- plays the guide: goes to each step, does what it says, checks it could be done
local function walkGuide(world, problems)
	local Nav, D, P = world.ns.Nav, world.ns.D, world.P
	local _, _, total = Nav.Step()
	local steps, handed, guard = 0, 0, 0
	while true do
		guard = guard + 1
		if guard > 400 then problems[#problems + 1] = 'guide: did not end after 400 moves'; break end
		local s, i, n = Nav.Step()
		if not s then break end
		steps = steps + 1
		local before = i
		if s.kind == 'port' or s.kind == 'fly' then
			if s.arrive then at(world, s.arrive.map, s.arrive.x, s.arrive.y) else s.flew = true end
			world.Fire('ZONE_CHANGED_NEW_AREA')
		elseif s.kind == 'ride' then
			at(world, s.toMap or s.map, 50, 50); world.Fire('ZONE_CHANGED_NEW_AREA')
		elseif s.kind == 'mail' then
			if s.map then at(world, s.map, s.x, s.y) end
			takeMail(world)
			for _, need in ipairs(s.need or {}) do
				if (P.bags[need[1]] or 0) < need[2] then problems[#problems + 1] = ('guide step %d (%s): needs %d x %s, only %d after the mail'):format(i, s.text, need[2], world.names[need[1]] or need[1], P.bags[need[1]] or 0) end
			end
		elseif s.kind == 'writ' then
			at(world, s.map, s.x, s.y)
			if (P.bags[s.writ] or 0) < 1 then problems[#problems + 1] = ('guide step %d: hand in %s, but the writ is not in the bags'):format(i, world.names[s.writ] or s.writ)
			elseif (P.bags[s.item] or 0) < s.n then problems[#problems + 1] = ('guide step %d: hand in %s, but only %d of %d %s in the bags'):format(i, world.names[s.writ] or s.writ, P.bags[s.item] or 0, s.n, world.names[s.item] or s.item)
			else
				P.bags[s.writ] = P.bags[s.writ] - 1
				P.bags[s.item] = P.bags[s.item] - s.n
				P.quests[s.quest] = true
				for _, w in ipairs(D.writs) do if w[2] == s.quest then P.rep = P.rep + TRUE.rep[w[5]] end end
				handed = handed + 1
				world.Fire('QUEST_TURNED_IN', s.quest, 0, 0); world.Fire('BAG_UPDATE_DELAYED')
			end
		elseif s.kind == 'label' then
			at(world, s.map, s.x, s.y)
			if (P.bags[D.label.item] or 0) < 1 and not P.labelGiven then fillAll(world) end
			if (P.bags[D.label.item] or 0) < 1 and not P.onQuest[D.label.quest] then problems[#problems + 1] = ('guide step %d: the Shipping Label is not in the bags'):format(i) end
			talkTo(world, D.waylaid.handIn.id)
			if not P.quests[D.label.quest] then problems[#problems + 1] = ('guide step %d: the Shipping Label was not handed in'):format(i) end
		elseif s.kind == 'fill' then
			at(world, s.map, s.x, s.y); fillAll(world)
		elseif s.kind == 'crates' then
			at(world, s.map, s.x, s.y); talkTo(world, D.waylaid.handIn.id)
		elseif s.kind == 'chain' then
			at(world, s.map, s.x, s.y); talkTo(world, D.waylaid.handIn.id)
			if not world.noChain and not P.quests[s.quest] and not (s.take and P.onQuest[s.quest]) then problems[#problems + 1] = ('guide step %d: %s, and it was not'):format(i, s.text) end
		elseif s.kind == 'receipts' then
			at(world, s.map, s.x, s.y); s.turned = s.n
			for _, c in ipairs(D.waylaid.crates) do P.bags[c[1]] = nil end
		end
		world.Run(1)
		Nav.Check()
		world.Run(0.5)
		local _, after = Nav.Step()
		if after == before then Nav.Go(before + 1); world.Run(0.2) end
	end
	return steps, handed, total
end

-- plan checks ----------------------------------------------------------------------------------------------
local function checkRoute(world, route, writs, problems, where)
	local D = world.ns.D
	local seen = {}
	for _, l in ipairs(route.legs) do
		if not l.mail then for _, w in ipairs(l.writs or {}) do seen[w.writ] = (seen[w.writ] or 0) + 1 end end
		if not (l.sec and l.sec >= 0 and l.sec < 1e6) then problems[#problems + 1] = where .. ': a leg takes ' .. tostring(l.sec) .. ' s' end
		local prevTo, prevFly
		for _, h in ipairs(l.hops or {}) do
			local hop = D.hops[h]
			if not hop then problems[#problems + 1] = where .. ': hop ' .. h .. ' does not exist'
			else
				-- boats and zeppelins carry their own map pin to the dock, which can be a short walk from the last flight
				if prevTo and prevFly and hop[1] == 'fly' and hop[2] ~= prevTo then problems[#problems + 1] = ('%s: hops do not join: %s then %s to %s'):format(where, prevTo, hop[2], hop[3]) end
				prevTo, prevFly = hop[3], hop[1] == 'fly'
			end
		end
	end
	for _, w in ipairs(writs) do
		if (seen[w.writ] or 0) ~= 1 then problems[#problems + 1] = ('%s: %s is on the route %d times'):format(where, w.name, seen[w.writ] or 0) end
	end
	if not (route.total and route.total >= 0 and route.total < 1e6) then problems[#problems + 1] = where .. ': route total ' .. tostring(route.total) end
end

local function levelRules(world, writs, level, all, problems, where)
	local Plan, D = world.ns.Plan, world.ns.D
	if level <= 0 or all then return end
	for _, w in ipairs(writs) do
		local gated = Plan.GATED[w.quest]
		if gated and gated > level then problems[#problems + 1] = ('%s: %s needs level %d (you are %d)'):format(where, w.name, gated, level) end
		local zl = w.place and Plan.ZONE_LEVEL[D.places[w.place][3]]
		if level >= Plan.LOW_LEVEL and zl and zl > level + 3 then problems[#problems + 1] = ('%s: %s is in a level %d zone (you are %d)'):format(where, w.name, zl, level) end
		if level < Plan.LOW_LEVEL and zl and zl > level + Plan.NEXT_OVER and not w.ready then
			local first = false
			for _, f in ipairs((Plan.LOW[D.side] or Plan.LOW.Horde).first) do if f(D.places[w.place]) then first = true end end
			if not first then problems[#problems + 1] = ('%s: %s is in a level %d zone (you are %d)'):format(where, w.name, zl, level) end
		end
	end
end

local function textCheck(world, s, where, problems)
	for line in (s or ''):gmatch('[^\n]+') do
		local bad = W.badText(line)
		if bad then problems[#problems + 1] = where .. ': "' .. strip(line):sub(1, 200) .. '"' end
	end
end

---------------------------------------------------------------------------------------------------
local tests = {}
local function test(name, fn) tests[#tests + 1] = { name = name, fn = fn } end
local SIDES = { 'Horde', 'Alliance' }
local CAPITAL = { Horde = 23, Alliance = 2 }

-- 1. the data the addon ships ---------------------------------------------------------------------------
for _, side in ipairs(SIDES) do
	test('data: ' .. side, function()
		local world = newWorld({ faction = side, level = 60, node = CAPITAL[side] })
		local D, Plan, p = world.ns.D, world.ns.Plan, {}
		if D.side ~= side then p[#p + 1] = 'loaded the ' .. tostring(D.side) .. ' data for a ' .. side .. ' player' end
		local writIds, quests = {}, {}
		for i, w in ipairs(D.writs) do
			local writ, quest, item, n, tier, place = unpack(w)
			if writIds[writ] then p[#p + 1] = 'writ ' .. writ .. ' twice' end
			if quests[quest] then p[#p + 1] = 'quest ' .. quest .. ' twice' end
			writIds[writ], quests[quest] = true, true
			if not D.rep[tier] then p[#p + 1] = 'writ ' .. writ .. ': tier ' .. tostring(tier) end
			if not (n and n >= 1) then p[#p + 1] = 'writ ' .. writ .. ': count ' .. tostring(n) end
			if place then
				local pl = D.places[place]
				if not pl then p[#p + 1] = 'writ ' .. writ .. ': place ' .. place .. ' missing'
				elseif not Plan.ZONE_LEVEL[pl[3]] then p[#p + 1] = ('writ %s hands in at %s, %s (map %d): no zone level, so low levels get it'):format(w[7], pl[1], pl[2], pl[3]) end
			end
		end
		for i, pl in ipairs(D.places) do
			if not (pl[3] and pl[4] and pl[5]) then p[#p + 1] = 'place ' .. i .. ' has no map position' end
		end
		local h = D.waylaid.handIn
		local dk = D.places[D.dokimi]
		if not dk or dk[3] ~= h.map or math.abs(dk[4] - h.x) > 1 or math.abs(dk[5] - h.y) > 1 then p[#p + 1] = ('crate hand-in place %s is not where %s is (%s)'):format(tostring(D.dokimi), h.npc, dk and (dk[1] .. ', ' .. dk[2]) or 'none') end
		for id, n in pairs(D.nodes) do
			if not D.S[id] then p[#p + 1] = 'flight point ' .. n[1] .. ': no travel table to start from' end
		end
		for _, id in ipairs(D.inns) do if not D.nodes[id] then p[#p + 1] = 'inn ' .. id .. ' is not a flight point' end end
		for _, m in ipairs(D.mage or {}) do if not D.nodes[m[1]] then p[#p + 1] = 'mage teleport to ' .. m[2] .. ' has no flight point' end end
		if not D.nodes[D.home] then p[#p + 1] = 'home ' .. tostring(D.home) .. ' is not a flight point' end
		if not D.nodes[D.moonglade] then p[#p + 1] = 'Moonglade ' .. tostring(D.moonglade) .. ' is not a flight point' end
		for node, place in pairs(D.mailAt) do if not D.places[place] then p[#p + 1] = 'mailbox of ' .. node .. ' is place ' .. place .. ', missing' end end
		-- every routed hand-in reachable from every flight point
		local unreachable = {}
		for start in pairs(D.nodes) do
			local sec = Plan.Travel(start)
			for _, w in ipairs(D.writs) do
				if w[6] and sec(0, w[6]) == math.huge then unreachable[#unreachable + 1] = D.nodes[start][1] .. ' -> ' .. D.places[w[6]][1] end
			end
		end
		if #unreachable > 0 then p[#p + 1] = #unreachable .. ' hand-ins cannot be reached from a flight point, e.g. ' .. unreachable[1] end
		for _, c in ipairs(D.waylaid.crates) do
			if not D.waylaid.names[c[1]] then p[#p + 1] = 'crate ' .. c[1] .. ' has no name' end
			if not (D.waylaid.favor[c[3]] and D.waylaid.favor[c[3]][c[2]]) then p[#p + 1] = 'crate ' .. c[1] .. ': no Favor for ' .. c[3] .. ' ' .. c[2] end
			if D.waylaid.favor[c[3]][c[2]] ~= TRUE.favor[c[3]][c[2]] then p[#p + 1] = 'crate ' .. c[1] .. ': Favor ' .. D.waylaid.favor[c[3]][c[2]] .. ', the game gives ' .. TRUE.favor[c[3]][c[2]] end
			if D.waylaid.money[c[3]][c[2]] ~= TRUE.favor[c[3]][c[2]] * TRUE.moneyPerFavor then p[#p + 1] = 'crate ' .. c[1] .. ': money back ' .. D.waylaid.money[c[3]][c[2]] .. ', the game pays ' .. TRUE.favor[c[3]][c[2]] * TRUE.moneyPerFavor end
			for _, o in ipairs(c[5]) do
				if not D.waylaid.names[o[1]] then p[#p + 1] = 'bundle item ' .. o[1] .. ' has no name' end
				if not D.waylaid.stack[o[1]] then p[#p + 1] = 'bundle item ' .. o[1] .. ' has no stack size' end
			end
		end
		for tier, r in pairs(TRUE.rep) do if D.rep[tier] ~= r then p[#p + 1] = 'rep for ' .. tier .. ': ' .. tostring(D.rep[tier]) end end
		report('data: ' .. side, world, p)
	end)
end

-- 2. the planner on its own, from every flight point, at many levels ------------------------------------
for _, side in ipairs(SIDES) do
	test('planner: ' .. side .. ', every flight point, levels 10-60', function()
		local world = newWorld({ faction = side, level = 60, node = CAPITAL[side] })
		local D, Plan, Guide, p = world.ns.D, world.ns.Plan, world.ns.Guide, {}
		local r = rng(11)
		local prices = {}
		for _, w in ipairs(D.writs) do prices[w[1]] = { each = 400 + r(0, 3000), up = 9 }; prices[w[3]] = { each = 50 + r(0, 900), up = 40 } end
		local state = { held = {}, done = {}, items = {} }
		local rows = Plan.Rows(prices, state, 5)
		local nodes = {}
		for id in pairs(D.nodes) do nodes[#nodes + 1] = id end
		table.sort(nodes)
		local count, maxRoute = 0, 0
		for _, start in ipairs(nodes) do
			for _, level in ipairs({ 10, 15, 22, 30, 38, 44, 45, 50, 55, 60 }) do
				for _, goal in ipairs({ 3000, 9000 }) do
					local where = ('%s from %s, level %d, need %d'):format(side, D.nodes[start][1], level, goal)
					local ok, e = pcall(function()
						local use, out = Plan.ForWrits({ rows = rows, level = level, start = start, toFriendly = goal == 3000 and goal or 0, target = goal, days = 1 })
						local g = Plan.Goal({ rows = use, need = goal, days = 1, perSec = 1000 / 60, start = start })
						local day = g.days[1]
						if not day then if g.usable > 0 then p[#p + 1] = where .. ': no day planned with ' .. g.usable .. ' usable writs' end return end
						levelRules(world, day.writs, level, false, p, where)
						local route = Plan.Route({ writs = day.writs, level = level, start = start, bags = 30, hearth = D.inns[1], mage = level >= 20 and start % 2 == 0, druid = start % 3 == 0 })
						checkRoute(world, route, day.writs, p, where)
						maxRoute = math.max(maxRoute, route.total)
						for _, s in ipairs(Plan.RouteSteps(route)) do textCheck(world, s.text, where .. ' step', p) end
						textCheck(world, Guide.Text(route, 'test'), where .. ' RestedXP guide', p)
						for _, s in ipairs(Guide.Steps(route)) do textCheck(world, s.text, where .. ' guide step', p) end
						count = count + 1
					end)
					if not ok then p[#p + 1] = where .. ': ' .. tostring(e) end
					if #p > 40 then break end
				end
			end
		end
		print(('     %d plans from %d flight points, longest route %d min'):format(count, #nodes, math.floor(maxRoute / 60)))
		report('planner: ' .. side, world, p)
	end)
end

-- 3. a player's whole writs run ------------------------------------------------------------------------
local function writsRun(cfg)
	local name = cfg.name
	test(name, function()
		local world = newWorld(cfg)
		world_Money = world.ns.Plan.Money
		local D, Plan, P, p = world.ns.D, world.ns.Plan, world.P, {}
		P.rep = cfg.rep or 0
		stock(world, cfg.seed or 3, cfg.market)
		if cfg.held then cfg.held(world) end
		if not cfg.noMailCheck then openMailAndBank(world) end
		world.OpenAH()
		world.Slash('/writs')
		local u = ui(world)
		if not (u and u.frame:IsShown()) then p[#p + 1] = 'the panel did not open'; return report(name, world, p) end
		local s = settings(world)
		s.goal, s.days = cfg.goal or 2, cfg.days or 1
		if cfg.speed then u.slider:SetValue(cfg.speed) end
		if cfg.receipts then s.receipts = cfg.receipts end
		if cfg.favorWant then u.favorBox:SetText(tostring(cfg.favorWant)); world.fireScript(u.favorBox, 'OnEditFocusLost') end
		if cfg.stockSetting then s.stock = cfg.stockSetting end
		if cfg.allZones then s.allZones = true end
		if cfg.chain == false then s.chain = false end
		world.noChain = cfg.noChain
		u.scan:Click()
		world.Run(240)
		local plan = planOf(world)
		local summary = strip(u.summary:GetText())
		textCheck(world, u.summary:GetText(), 'summary', p)
		if cfg.expectNoPlan then
			if plan and plan.route and not plan.reason then p[#p + 1] = 'expected no plan, got one: ' .. summary:gsub('\n', ' / ') end
			if cfg.expectText and not summary:find(cfg.expectText, 1, true) then p[#p + 1] = 'expected "' .. cfg.expectText .. '" in: ' .. summary:gsub('\n', ' / ') end
			print('     ' .. summary:gsub('\n', ' / '):sub(1, 260))
			return report(name, world, p)
		end
		if not (plan and plan.route) then p[#p + 1] = 'no plan: ' .. summary:gsub('\n', ' / '); return report(name, world, p) end
		if cfg.expectText and not summary:find(cfg.expectText, 1, true) then p[#p + 1] = 'expected "' .. cfg.expectText .. '" in: ' .. summary:gsub('\n', ' / ') end
		local day = plan.days[1]
		local level = P.level
		levelRules(world, day.writs, level, cfg.allZones, p, 'plan')
		checkRoute(world, plan.route, day.writs, p, 'route')
		if cfg.expectReach and plan.got < plan.need then p[#p + 1] = ('short: +%d of %d'):format(plan.got, plan.need) end
		local planned = 0
		for _, e in ipairs(plan.shopping) do planned = planned + (e.cost or 0) end
		print(('     %s'):format(summary:gsub('\n', ' / '):sub(1, 300)))
		local done, total, clicks, red = buyAll(world)
		local spent = world.AH.spent or 0
		print(('     bought %d of %d lines in %d clicks (%d red), spent %s, planned %s'):format(done, total, clicks, red, Plan.Money(spent), Plan.Money(planned)))
		if done < total then p[#p + 1] = ('only %d of %d lines bought'):format(done, total) end
		if planned > 0 and spent > planned * 1.3 + 2000 then p[#p + 1] = ('spent %s, planned %s'):format(Plan.Money(spent), Plan.Money(planned)) end
		-- RestedXP: the same route as a guide, sent before the walk empties the plan
		world.env.RXPGuides = { RegisterGuide = function(text) world.rxp = text end }
		u.rxp:Click(); world.Run(1)
		if plan.route and #plan.route.legs > 0 then
			if not world.rxp then p[#p + 1] = 'Send to RestedXP made no guide: ' .. strip(u.status and u.status:GetText() or '') else textCheck(world, world.rxp, 'RestedXP guide', p) end
		end
		if plan.route and #plan.route.legs > 0 then
			u.guide:Click()
			world.Run(1)
			local repBefore = P.rep
			local steps, handed, n = walkGuide(world, p)
			print(('     guide: %d steps walked, %d writs handed in, rep %d -> %d'):format(steps, handed, repBefore, P.rep))
			-- what the plan promised is what the character ends with (no receipts: their hand-ins aren't played)
			if not world.noChain and not plan.receipts and plan.got >= plan.need and P.rep < world.ns.State.GOALS[s.goal][2] then p[#p + 1] = ('the plan reaches %d, the guide ended at %d'):format(world.ns.State.GOALS[s.goal][2], P.rep) end
			if handed ~= #day.writs then p[#p + 1] = ('handed in %d of %d writs'):format(handed, #day.writs) end
		end
		if cfg.after then cfg.after(world, plan, p) end
		report(name, world, p)
	end)
end

for _, side in ipairs(SIDES) do
	local cap = CAPITAL[side]
	writsRun({ name = side .. ' 60: Honored today from the capital', faction = side, level = 60, node = cap, goal = 2, expectReach = false })
	writsRun({ name = side .. ' 60: Friendly today, cheapest', faction = side, level = 60, node = cap, goal = 1, speed = 0 })
	writsRun({ name = side .. ' 60: Friendly today, quickest', faction = side, level = 60, node = cap, goal = 1, speed = 100, seed = 5 })
	writsRun({ name = side .. ' 60: Revered over 7 days', faction = side, level = 60, node = cap, goal = 3, days = 7, rep = 9500 })
	writsRun({ name = side .. ' 60: Exalted in 14 days, Honored now', faction = side, level = 60, node = cap, goal = 4, days = 14, rep = 12000 })
	writsRun({ name = side .. ' 12: Friendly, low level', faction = side, level = 12, node = cap, goal = 1 })
	writsRun({ name = side .. ' 25: Friendly', faction = side, level = 25, node = cap, goal = 1, seed = 9 })
	writsRun({ name = side .. ' 44: Honored', faction = side, level = 44, node = cap, goal = 2 })
	writsRun({ name = side .. ' 45: Honored', faction = side, level = 45, node = cap, goal = 2, seed = 13 })
	writsRun({ name = side .. ' 52: Honored', faction = side, level = 52, node = cap, goal = 2 })
	writsRun({ name = side .. ' 30: every zone allowed', faction = side, level = 30, node = cap, goal = 1, allZones = true })
	writsRun({ name = side .. ' 60 mage: Honored', faction = side, level = 60, class = 'MAGE', node = cap, goal = 2 })
	writsRun({ name = side .. ' 60 druid: Honored', faction = side, level = 60, class = 'DRUID', node = cap, goal = 2, seed = 21 })
	writsRun({ name = side .. ' 60: 8 free bag slots', faction = side, level = 60, node = cap, goal = 2, freeSlots = 8 })
	writsRun({ name = side .. ' 60: receipts on', faction = side, level = 60, node = cap, goal = 2, receipts = 50 })
	writsRun({ name = side .. ' 60: receipts only', faction = side, level = 60, node = cap, goal = 2, receipts = 100, rep = 3500 })
	writsRun({ name = side .. ' 60: Honored with 300 Favor too', faction = side, level = 60, node = cap, goal = 2, favorWant = 300 })
	writsRun({ name = side .. ' 60: thin market, stock 5', faction = side, level = 60, node = cap, goal = 2, market = { thin = true }, chain = false, label = 'done', expectNoPlan = true, expectText = '5+ up' })
	writsRun({ name = side .. ' 60: thin market, the label only', faction = side, level = 60, node = cap, goal = 2, market = { thin = true }, chain = false, expectText = '5+ up' })
	writsRun({ name = side .. ' 60: thin market, the quests only', faction = side, level = 60, node = cap, goal = 2, market = { thin = true }, expectText = '5+ up' })
	writsRun({ name = side .. ' 60: thin market, stock 0', faction = side, level = 60, node = cap, goal = 2, market = { thin = true }, stockSetting = 0 })
	writsRun({ name = side .. ' 60: the quests off, every rep from writs', faction = side, level = 60, node = cap, goal = 2, chain = false, expectReach = true })
	writsRun({ name = side .. ' 60: Exalted, label done', faction = side, level = 60, node = cap, goal = 4, label = 'done', expectReach = false })
	-- part of the way through the quests already
	writsRun({ name = side .. ' 60: the label in the bags', faction = side, level = 60, node = cap, goal = 2, expectText = "You're Hired! +3,000 (take it, then hand in 3 crates)",
		held = function(world) world.P.bags[world.ns.D.label.item] = 1; world.P.labelGiven = true end })
	writsRun({ name = side .. " 60: on You're Hired!, one crate in", faction = side, level = 60, node = cap, goal = 2, rep = 2000, label = 'done', expectText = 'hand in 2 crates',
		held = function(world)
			local q = TRUE.hired[side]
			world.P.onQuest[q], world.P.hiredCrates = true, 1
			world.P.objectives = { [q] = { { numFulfilled = 1, numRequired = 3, finished = false } } }
		end })
	writsRun({ name = side .. ' 60: Special Deliveries ready to hand in', faction = side, level = 60, node = cap, goal = 2, rep = 5900, label = 'done', expectNoPlan = true, expectText = 'hand in Special Deliveries',
		held = function(world)
			world.P.quests[TRUE.hired[side]], world.P.onQuest[TRUE.deliveries[side]] = true, true
			world.P.objectives = { [TRUE.deliveries[side]] = { { numFulfilled = 3, numRequired = 3, finished = true } } }
		end })
	writsRun({ name = side .. ' 60: the quests never offered', faction = side, level = 60, node = cap, goal = 2, noChain = true })
	writsRun({ name = side .. ' 60: German client', faction = side, level = 60, node = cap, goal = 1, locale = 'deDE' })
	writsRun({ name = side .. ' 60: label done', faction = side, level = 60, node = cap, goal = 2, label = 'done' })
	writsRun({ name = side .. ' 5: too low', faction = side, level = 5, node = cap, goal = 1, expectNoPlan = true, expectText = 'level' })
	writsRun({ name = side .. ' 60: already Exalted', faction = side, level = 60, node = cap, goal = 4, rep = 42000, expectNoPlan = true, expectText = 'already' })
	writsRun({ name = side .. ' 60: no writs up', faction = side, level = 60, node = cap, goal = 2, market = { noWrits = true }, chain = false, expectNoPlan = true })
end
-- one-time writs (0.24.0): every third writ already done for good; never planned again, no Expert below 20 or
-- Artisan below 35, one day whatever the days setting, the new reputation
local function oneTime(world)
	local D, db = world.ns.D, world.env.WritsAndFavorsDB
	db.rules = { seen = 'onetime', why = 'test', since = 0 }
	world.ns.State.Rules(db)
	for i, w in ipairs(D.writs) do if i % 3 == 0 then world.P.quests[w[2]] = true end end
end
local function oneTimeChecks(world, plan, p)
	local D, Plan = world.ns.D, world.ns.Plan
	if not Plan.OneTime() then p[#p + 1] = 'not on the one-time rules' end
	if D.rep.journeyman ~= 175 or D.rep.expert ~= 225 or D.rep.artisan ~= 300 then p[#p + 1] = 'old reputation under one-time rules' end
	if #plan.days ~= 1 then p[#p + 1] = ('%d days planned under one-time rules'):format(#plan.days) end
	local done = {}
	for i, w in ipairs(D.writs) do if i % 3 == 0 then done[w[2]] = true end end
	for _, pk in ipairs(plan.picks) do
		if done[pk.quest] then p[#p + 1] = 'a done writ was planned: ' .. pk.name end
		if pk.rep ~= D.rep[pk.tier] then p[#p + 1] = pk.name .. ' planned at ' .. pk.rep .. ' rep' end
		if Plan.WritLevel(pk.tier) > world.P.level then p[#p + 1] = ('%s (%s) planned at level %d'):format(pk.name, pk.tier, world.P.level) end
	end
end
for _, side in ipairs(SIDES) do
	local cap = CAPITAL[side]
	writsRun({ name = side .. ' 60 one-time: Honored, days set to 7', faction = side, level = 60, node = cap, goal = 2, days = 7, held = oneTime, after = oneTimeChecks })
	writsRun({ name = side .. ' 30 one-time: Friendly, no Artisan', faction = side, level = 30, node = cap, goal = 1, allZones = true, held = oneTime, after = oneTimeChecks, seed = 7 })
	writsRun({ name = side .. ' 15 one-time: Friendly, Journeyman only', faction = side, level = 15, node = cap, goal = 1, allZones = true, held = oneTime, after = oneTimeChecks, seed = 8 })
end
-- starting from other places
do
	local starts = { Horde = { 25, 18, 22, 11, 48, 69 }, Alliance = { 6, 27, 39, 5, 12, 49, 80 } }
	for _, side in ipairs(SIDES) do
		for _, node in ipairs(starts[side]) do
			writsRun({ name = side .. ' 60: Friendly from flight point ' .. node, faction = side, level = 60, node = node, goal = 1, seed = node })
		end
	end
end

-- 4. a player's whole Merchant's Favor run -------------------------------------------------------------------
local function favorRun(cfg)
	test(cfg.name, function()
		local world = newWorld(cfg)
		world_Money = world.ns.Plan.Money
		local D, Plan, P, p = world.ns.D, world.ns.Plan, world.P, {}
		stock(world, cfg.seed or 4, cfg.market)
		if cfg.held then cfg.held(world) end
		world.noChain = cfg.noChain
		openMailAndBank(world)
		world.OpenAH()
		world.Slash('/favor')
		local u = ui(world)
		if not (u and u.frame:IsShown()) then p[#p + 1] = 'the panel did not open'; return report(cfg.name, world, p) end
		u.favorBox:SetText(tostring(cfg.want)); world.fireScript(u.favorBox, 'OnEditFocusLost')
		u.scan:Click()
		world.Run(240)
		local plan = planOf(world)
		local summary = strip(u.summary:GetText())
		textCheck(world, u.summary:GetText(), 'summary', p)
		print('     ' .. summary:gsub('\n', ' / '):sub(1, 400))
		if cfg.expectNoPlan then
			if plan and plan.favor and not plan.reason then p[#p + 1] = 'expected no plan' end
			return report(cfg.name, world, p)
		end
		if cfg.expectUnknown then
			u.scan:Click(); world.Run(240) -- (again: said once all the same)
			local said = 0
			for _, l in ipairs(world.printed) do if l:find("doesn't know it", 1, true) then said = said + 1; if not l:find(tostring(cfg.expectUnknown), 1, true) then p[#p + 1] = 'wrong crate said to be unknown: ' .. l end end end
			if said ~= 1 then p[#p + 1] = ('an unknown crate was said %d times, not once'):format(said) end
			plan, summary = planOf(world), strip(u.summary:GetText())
		end
		if not (plan and plan.favor) then p[#p + 1] = 'no Favor plan: ' .. summary:gsub('\n', ' / '); return report(cfg.name, world, p) end
		local fp = plan.favor
		local favorBefore, moneyBefore = P.favor, P.money
		-- what the plan says it gives back
		local promisedBack = fp.back
		local crates, mine = 0, 0
		for _, c in ipairs(fp.crates) do crates = crates + c.count; mine = mine + (c.mine or 0) end
		local buyCrates = 0
		local isCrate = {}
		for _, c in ipairs(D.waylaid.crates) do isCrate[c[1]] = true end
		for _, b in ipairs(fp.buy) do if isCrate[b.item] then buyCrates = buyCrates + b.units end end
		if buyCrates + mine ~= crates then p[#p + 1] = ('plan has %d crates, buys %d and uses %d of yours'):format(crates, buyCrates, mine) end
		if mine > 0 and not summary:find('of your own crates', 1, true) then p[#p + 1] = 'plan uses your crates but does not say so' end
		local done, total, clicks, red = buyAll(world)
		print(('     bought %d of %d lines in %d clicks (%d red), spent %s; plan net cost %s'):format(done, total, clicks, red, Plan.Money(world.AH.spent or 0), Plan.Money(fp.cost)))
		if done < total then p[#p + 1] = ('only %d of %d lines bought'):format(done, total) end
		takeMail(world)
		-- what the plan has you make: the vendor's things bought, then each made from what's in the bags
		for _, v in ipairs(fp.vendor or {}) do P.bags[v.item] = (P.bags[v.item] or 0) + v.units end
		local makes = Plan.Makeable(world.ns.State.Crafts()) or {}
		for _, m in ipairs(fp.make or {}) do
			local left = m.n
			for _, r in ipairs(makes[m.item] or {}) do
				while left > 0 do
					local can = true
					for _, x in ipairs(r[5]) do if (P.bags[x[1]] or 0) < x[2] then can = false end end
					if not can then break end
					for _, x in ipairs(r[5]) do P.bags[x[1]] = P.bags[x[1]] - x[2] end
					P.bags[m.item], left = (P.bags[m.item] or 0) + r[4], left - r[4]
				end
			end
			if left > 0 then p[#p + 1] = ('not enough bought to make %d x %s'):format(m.n, D.waylaid.names[m.item]) end
		end
		if cfg.expectMake and #(fp.make or {}) == 0 then p[#p + 1] = 'nothing made, though it would be cheaper' end
		if #(fp.make or {}) > 0 and not summary:find('Make before you fill', 1, true) then p[#p + 1] = 'the plan has things made but does not say so' end
		local filled, why = fillAll(world)
		if why then p[#p + 1] = why end
		if filled ~= crates then p[#p + 1] = ('filled %d crates, the plan has %d'):format(filled, crates) end
		local got = talkTo(world, D.waylaid.handIn.id)
		local sealedLeft = 0
		for _, t in pairs(D.waylaid.sealed) do for _, id in pairs(t) do sealedLeft = sealedLeft + (P.bags[id] or 0) end end
		if sealedLeft > 0 then p[#p + 1] = sealedLeft .. ' Sealed crates left: auto hand-in stopped' end
		print(('     filled %d, handed in %d: +%d Favor (plan +%d), back %s (plan %s); Favor %d -> %d, wanted %d'):format(filled, got.n, got.favor, fp.got, Plan.Money(got.money), Plan.Money(promisedBack), favorBefore, P.favor, cfg.want))
		if got.money ~= promisedBack then p[#p + 1] = ('hand-ins paid %s, the plan said %s'):format(Plan.Money(got.money), Plan.Money(promisedBack)) end
		local labelFavor = (not P.quests[D.label.quest]) and 50 or 0
		if labelFavor > 0 then p[#p + 1] = 'the Shipping Label was not handed in' end
		if P.favor + (cfg.shortBy or 0) < cfg.want and not fp.short then p[#p + 1] = ('ended with %d Favor, wanted %d'):format(P.favor, cfg.want) end
		local tl = world.ns.UI and u.frame:IsShown() and strip(world.env.WritsAndFavorsDB and '' or '')
		if cfg.after then cfg.after(world, fp, p) end
		report(cfg.name, world, p)
	end)
end

for _, side in ipairs(SIDES) do
	local cap = CAPITAL[side]
	favorRun({ name = side .. ' favor: 400 from nothing, label done', faction = side, level = 60, node = cap, want = 400, label = 'done' })
	favorRun({ name = side .. ' favor: 400 from nothing, label not done', faction = side, level = 60, node = cap, want = 400 })
	favorRun({ name = side .. ' favor: 2,000 from 250 held', faction = side, level = 60, node = cap, want = 2000, favor = 250, label = 'done', seed = 8 })
	favorRun({ name = side .. ' favor: 100 at level 15 (crates gated)', faction = side, level = 15, node = cap, want = 100, label = 'done' })
	favorRun({ name = side .. ' favor: 400, expensive things of yours held', faction = side, level = 60, node = cap, want = 400, label = 'done',
		held = function(world) world.P.mail[248694] = 4; world.P.bags[11178] = 8; world.P.bank[248687] = 3 end })
	favorRun({ name = side .. ' favor: 400, cheap crate and fill of yours held', faction = side, level = 60, node = cap, want = 400, label = 'done',
		held = function(world) world.P.bags[248686] = 3; world.P.bags[2453] = 30 end })
	favorRun({ name = side .. ' favor: 300, Sealed crates already held', faction = side, level = 60, node = cap, want = 300, label = 'done',
		held = function(world) world.P.bags[248766] = 4; world.P.bags[248772] = 2 end })
	favorRun({ name = side .. ' favor: 600 with four professions', faction = side, level = 60, node = cap, want = 600, label = 'done', expectMake = true,
		skills = { { 'Mining', 300 }, { 'Engineering', 300 }, { 'Leatherworking', 300 }, { 'Tailoring', 300 } },
		held = function(world)
			-- (what's made from is cheap here, what's made is not)
			local W, made = world.ns.D.waylaid, {}
			for _, r in ipairs(W.recipes) do made[r[1]] = true end
			for _, r in ipairs(W.recipes) do for _, x in ipairs(r[5]) do if not W.vendor[x[1]] and not made[x[1]] and not world.AH.listings[x[1]] then world.AH.List(x[1], 6, 2000, 'commodity') end end end
			for id in pairs(made) do for _, l in ipairs(world.AH.listings[id] or {}) do l.price = (l.price or 100) * 20 end end
		end })
	favorRun({ name = side .. ' favor: 100, the quests never offered', faction = side, level = 60, node = cap, want = 100, noChain = true, shortBy = 25 })
	-- a crate a patch brings (its id free in today's client) is said, once; the plain unread Waylaid Crate is not
	favorRun({ name = side .. ' favor: 200, a crate the addon does not know', faction = side, level = 60, node = cap, want = 200, label = 'done', expectUnknown = 248700,
		held = function(world)
			world.names[248700], world.names[248549] = 'Waylaid Crate: Elite Herbs', 'Waylaid Crate'
			world.AH.List(248700, 100, 5, 'commodity'); world.AH.List(248549, 100, 5, 'commodity')
		end })
	favorRun({ name = side .. ' favor: German client', faction = side, level = 60, node = cap, want = 200, label = 'done', locale = 'deDE' })
	favorRun({ name = side .. ' favor: no crates up', faction = side, level = 60, node = cap, want = 200, label = 'done', market = { noCrates = true }, expectNoPlan = true })
end

-- 5. buying when prices move ------------------------------------------------------------------------------------
for _, side in ipairs(SIDES) do
	test(side .. ' buying: price jumps 60% after the scan', function()
		local world = newWorld({ faction = side, level = 60, node = CAPITAL[side], label = 'done' })
		local D, p = world.ns.D, {}
		stock(world, 6)
		openMailAndBank(world)
		world.OpenAH(); world.Slash('/favor')
		local u = ui(world)
		u.favorBox:SetText('200'); world.fireScript(u.favorBox, 'OnEditFocusLost')
		u.scan:Click(); world.Run(240)
		local plan = planOf(world)
		if not (plan and plan.favor) then p[#p + 1] = 'no plan'; return report(side .. ' buying', world, p) end
		for _, b in ipairs(plan.favor.buy) do world.AH.bumps[b.item] = 1.6 end
		local red, sawText = 0, nil
		for _ = 1, 400 do
			world.Run(1.5)
			local list, cur = world.ns.Buy.List()
			if not list or cur > #list then break end
			if world.ns.Buy.Step() == 'ready' and u.buy:IsEnabled() then
				if u.buy.warn then red = red + 1; sawText = sawText or strip(u.buy:GetText()) end
				u.buy:Click()
			end
		end
		print(('     %d red buy clicks; e.g. "%s"'):format(red, tostring(sawText)))
		if red == 0 then p[#p + 1] = 'no red button for prices 60% up' end
		if sawText and not sawText:find('Price up', 1, true) then p[#p + 1] = 'red button text: ' .. sawText end
		if u.anyway:IsShown() then p[#p + 1] = 'the Anyway button is still shown' end
		local list = world.ns.Buy.List()
		local done = 0
		for _, e in ipairs(list or {}) do if e.bought >= e.need then done = done + 1 end end
		if done < #(list or {}) then p[#p + 1] = ('only %d of %d bought'):format(done, #list) end
		report(side .. ' buying: price jumps 60% after the scan', world, p)
	end)
	test(side .. ' buying: not enough gold', function()
		local world = newWorld({ faction = side, level = 60, node = CAPITAL[side], label = 'done', money = 500 })
		local p = {}
		stock(world, 6)
		openMailAndBank(world)
		world.OpenAH(); world.Slash('/writs')
		local u = ui(world)
		u.scan:Click(); world.Run(240)
		buyAll(world)
		if world.P.money < 0 then p[#p + 1] = 'money went below zero' end
		report(side .. ' buying: not enough gold', world, p)
	end)
	test(side .. ' scan: Auction House closed mid-scan', function()
		local world = newWorld({ faction = side, level = 60, node = CAPITAL[side] })
		local p = {}
		stock(world, 6)
		openMailAndBank(world)
		world.OpenAH(); world.Slash('/writs')
		local u = ui(world)
		u.scan:Click(); world.Run(1.0); world.CloseAH(); world.Run(30)
		if world.ns.Scan.Busy() then p[#p + 1] = 'still scanning after the AH closed' end
		world.OpenAH(); u.scan:Click(); world.Run(240)
		if not (planOf(world) and planOf(world).route) then p[#p + 1] = 'no plan after scanning again' end
		report(side .. ' scan: Auction House closed mid-scan', world, p)
	end)
	test(side .. ' buying: mailbox reminder', function()
		local world = newWorld({ faction = side, level = 60, node = CAPITAL[side] })
		local p = {}
		stock(world, 6)
		world.OpenAH(); world.Slash('/writs')
		local u = ui(world)
		u.scan:Click(); world.Run(240)
		world.Run(2)
		u.buy:Click(); world.Run(1)
		local shown
		for _, f in ipairs(world.frames) do if f.go and f:IsShown() then shown = f end end
		if not shown then p[#p + 1] = 'no reminder before buying with the mailbox and bank unread'
		else shown.go:Click(); world.Run(2) end
		report(side .. ' buying: mailbox reminder', world, p)
	end)
end

-- 6. everything else a player can open ------------------------------------------------------------------------
for _, side in ipairs(SIDES) do
	test(side .. ' commands, browse, tooltips, options, recipes, tour, macro', function()
		local world = newWorld({ faction = side, level = 60, node = CAPITAL[side] })
		local D, p = world.ns.D, {}
		stock(world, 2)
		openMailAndBank(world)
		world.OpenAH()
		for _, c in ipairs({ '/writs', '/writs', '/wf', '/favor', '/favor', '/writs browse', '/writs guide', '/writs macro', '/writs tour', '/writs options',
			'/writs held', '/writs held forget', '/writs scale 1.2', '/writs reset', '/writs minimap', '/writs minimap', '/writs tooltip', '/writs tooltip on',
			'/writs tooltip off', '/writs tooltip on', '/writs places', '/writs debug', '/writs plan', '/writs nonsense' }) do
			world.Slash(c); world.Run(1)
		end
		local u = ui(world)
		u.scan:Click(); world.Run(240)
		-- the browse table, every column sorted both ways
		if world.ns.Browse then
			for _, mode in ipairs({ 'writs', 'crates' }) do
				local ok, rows = pcall(world.ns.BrowseRows, mode)
				if not ok then p[#p + 1] = 'browse ' .. mode .. ': ' .. tostring(rows)
				else
					for _, key in ipairs({ 'name', 'tier', 'zone', 'cost', 'per', 'rep', 'gives', 'total', 'first', 'second', 'needs' }) do
						for _, desc in ipairs({ true, false }) do local ok2, e = pcall(world.ns.BrowseSort, rows, key, desc); if not ok2 then p[#p + 1] = 'sort ' .. key .. ': ' .. tostring(e) end end
					end
				end
			end
		end
		-- a tooltip for every id the addon knows
		local ids = {}
		for _, w in ipairs(D.writs) do ids[#ids + 1] = w[1]; ids[#ids + 1] = w[3] end
		for id in pairs(D.waylaid.names) do ids[#ids + 1] = id end
		for _, id in ipairs(ids) do
			local ok, lines = pcall(world.ns.TipLines, id)
			if not ok then p[#p + 1] = 'tooltip for ' .. id .. ': ' .. tostring(lines)
			else for _, l in ipairs(lines or {}) do textCheck(world, type(l) == 'table' and (tostring(l[1]) .. (l[2] ~= nil and (' ' .. tostring(l[2])) or '')) or tostring(l), 'tooltip ' .. id, p) end end
		end
		for _, fn in ipairs(world.tipHooks or {}) do
			local tip = world.newObj('GameTooltip', world.env.UIParent)
			local ok, e = pcall(fn, tip, { id = D.writs[1][1] }); if not ok then p[#p + 1] = 'tooltip hook: ' .. tostring(e) end
		end
		-- every button on the panel, in both modes
		for _, mode in ipairs({ 'writs', 'favor' }) do
			u.switchMode(mode); world.Run(1)
			for k, b in pairs(u) do
				if type(b) == 'table' and b.Click and b ~= u.buy and b ~= u.anyway and b ~= u.frame and k ~= 'scan' then
					local ok, e = pcall(b.Click, b); world.Run(0.5)
					if not ok then p[#p + 1] = 'button ' .. k .. ': ' .. tostring(e) end
					for _, h in ipairs({ 'OnEnter', 'OnLeave' }) do world.fireScript(b, h) end
				end
			end
		end
		if world.ns.Recipes then world.ns.Recipes.Toggle(true); world.Run(1); world.ns.Recipes.Toggle(false) end
		if world.ns.Options then world.ns.Options.Open(); world.Run(1) end
		if world.ns.Macro then local ok, e = pcall(world.ns.Macro.Update, true); if not ok then p[#p + 1] = 'macro: ' .. tostring(e) end end
		report(side .. ' commands, browse, tooltips, options, recipes, tour, macro', world, p)
	end)
	test(side .. ' What I have: route held writs, nothing to buy', function()
		local world = newWorld({ faction = side, level = 60, node = CAPITAL[side] })
		local D, P, p = world.ns.D, world.P, {}
		local k = 0
		for _, w in ipairs(D.writs) do
			if w[6] and k < 5 and (world.ns.Plan.ZONE_LEVEL[D.places[w[6]][3]] or 0) <= 60 then P.bags[w[1]] = 1; P.bags[w[3]] = w[4]; k = k + 1 end
		end
		stock(world, 2)
		openMailAndBank(world)
		world.OpenAH(); world.Slash('/writs')
		local u = ui(world)
		if u.routeHeld then u.routeHeld(true) end
		world.Run(2)
		local plan = planOf(world)
		textCheck(world, u.summary:GetText(), 'summary', p)
		print('     ' .. strip(u.summary:GetText()):gsub('\n', ' / '):sub(1, 260))
		u.guide:Click(); world.Run(1)
		local steps, handed = walkGuide(world, p)
		print(('     guide: %d steps, %d of %d held writs handed in'):format(steps, handed, k))
		if handed ~= k then p[#p + 1] = ('handed in %d of %d held writs'):format(handed, k) end
		report(side .. ' What I have', world, p)
	end)
end

---------------------------------------------------------------------------------------------------
local t0 = os.clock()
for _, t in ipairs(tests) do
	if not FILTER or t.name:find(FILTER, 1, true) then
		local ok, e = xpcall(t.fn, debug.traceback)
		if not ok then failures = failures + 1; ran = ran + 1; io.write('CRASH ', t.name, '\n', e, '\n') end
	end
end
io.write(('\n%d tests, %d with problems (%.0f s)\n'):format(ran, failures, os.clock() - t0))
os.exit(failures == 0 and 0 or 1)
