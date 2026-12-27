local _, ns = ...
local GetItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount
local D = ns.D
local Plan = ns.Plan
local State = {}
ns.State = State

local GOALS = { { 'Friendly', 3000 }, { 'Honored', 9000 }, { 'Revered', 21000 }, { 'Exalted', 42000 } }
State.GOALS = GOALS
local STANDING = { [4] = 'Neutral', [5] = 'Friendly', [6] = 'Honored', [7] = 'Revered', [8] = 'Exalted' }

function State.Rep()
	if C_Reputation and C_Reputation.GetFactionDataByID then
		local f = C_Reputation.GetFactionDataByID(D.faction)
		if f then return f.currentStanding or 0, STANDING[f.reaction] or '', f.name end
	end
	if GetFactionInfoByID then
		local name, _, standingID, _, _, barValue = GetFactionInfoByID(D.faction)
		if name then return barValue or 0, STANDING[standingID] or '', name end
	end
	return 0, 'No standing yet', D.factionName or 'Durotar Supply and Logistics'
end

local function questDone(q)
	if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then return C_QuestLog.IsQuestFlaggedCompleted(q) end
	return IsQuestFlaggedCompleted and IsQuestFlaggedCompleted(q)
end

function State.WritDay()
	local t = (GetServerTime and GetServerTime() or time()) + (GetQuestResetTime and GetQuestResetTime() or 0)
	return math.floor(t / 3600 + 0.5)
end
local function me() return UnitGUID and UnitGUID('player') or (UnitName('player') or '?') end

local writQuest = {}
for _, w in ipairs(D.writs) do writQuest[w[2]] = true end
local function turnedToday(db)
	db.turned = db.turned or {}
	local t = db.turned[me()]
	if not t or t.day ~= State.WritDay() then t = { day = State.WritDay(), q = {} }; db.turned[me()] = t end
	return t.q
end
local tf = CreateFrame('Frame')
tf:RegisterEvent('QUEST_TURNED_IN')
tf:SetScript('OnEvent', function(_, _, quest)
	if ns.db and writQuest[quest] then
		turnedToday(ns.db)[quest] = true
		if ns.Log then ns.Log('handed in writ quest ' .. quest) end
		local ok, at = pcall(State.Learn, ns.db, quest)
		if ok and at and ns.Log then ns.Log(('learnt hand-in of %d: %s %s, %s %s'):format(quest, tostring(at.npc), at.zone, tostring(at.x), tostring(at.y))) end
	end
end)

function State.Char(db)
	db.chars = db.chars or {}
	local g = me()
	db.chars[g] = db.chars[g] or {}
	return db.chars[g]
end
local IDS = {}
for _, w in ipairs(D.writs) do IDS[#IDS + 1] = w[1]; IDS[#IDS + 1] = w[3] end
for id in pairs(D.waylaid.names) do IDS[#IDS + 1] = id end
State.IDS = IDS

function State.Read(db)
	local me_ = State.Char(db)
	local held, items, done = {}, {}, {}
	local from = { bags = {}, mail = me_.mail or {}, bank = me_.bank or {}, bought = me_.bought or {} }
	for _, id in ipairs(IDS) do
		local b = GetItemCount(id) or 0
		if b > 0 then from.bags[id] = b end
	end
	local isWrit = {}
	for _, w in ipairs(D.writs) do isWrit[w[1]] = true end
	for _, src in pairs(from) do
		for id, n in pairs(src) do
			if isWrit[id] then held[id] = (held[id] or 0) + n else items[id] = (items[id] or 0) + n end
		end
	end
	local seen = turnedToday(db)
	local ever = Plan.OneTime() and State.Ever(db) or {}
	local since = State.Since(db)
	local flag, ours = 0, 0
	for _, w in ipairs(D.writs) do
		local quest = w[2]
		if questDone(quest) then done[quest] = true; flag = flag + 1
		elseif seen[quest] or (ever[quest] or -1) >= since then done[quest] = true; ours = ours + 1 end
	end
	return { held = held, items = items, from = from, seen = { mail = me_.mailAt, bank = me_.bankAt }, done = done, doneBy = { flag = flag, ours = ours } }
end

function State.Bought(db, id, qty)
	local c = State.Char(db)
	c.bought = c.bought or {}
	c.bought[id] = (c.bought[id] or 0) + (qty or 1)
end

function State.ReadBank(db)
	local bank = {}
	for _, id in ipairs(IDS) do
		local all, bags = GetItemCount(id, true) or 0, GetItemCount(id) or 0
		if all > bags then bank[id] = all - bags end
	end
	local c = State.Char(db)
	c.bank, c.bankAt = bank, GetServerTime and GetServerTime() or time()
end

State.LABEL = { Horde = { item = 280180, quest = 98248 }, Alliance = { item = 280179, quest = 98247 } }
function State.Label()
	local l = D.label or State.LABEL[UnitFactionGroup and UnitFactionGroup('player') or 'Horde'] or State.LABEL.Horde
	local onQuest = C_QuestLog and C_QuestLog.IsOnQuest and C_QuestLog.IsOnQuest(l.quest) or false
	local bags = GetItemCount(l.item) or 0
	return { item = l.item, quest = l.quest, rep = 2000, favor = 50, done = questDone(l.quest) and true or false, held = bags > 0, banked = (GetItemCount(l.item, true) or 0) > bags, onQuest = onQuest }
end

function State.ReadMail(db)
	local mail = {}
	for i = 1, (GetInboxNumItems() or 0) do
		for a = 1, (ATTACHMENTS_MAX_RECEIVE or 16) do
			local link = GetInboxItemLink(i, a)
			local id = link and tonumber(link:match('item:(%d+)'))
			if id then
				local _, _, _, count = GetInboxItem(i, a)
				mail[id] = (mail[id] or 0) + (count or 1)
			end
		end
	end
	local c = State.Char(db)
	c.mail, c.mailAt = mail, GetServerTime and GetServerTime() or time()
	if not MailFrame or MailFrame:IsShown() then c.bought = nil end
end

function State.FreeSlots()
	local free = (C_Container and C_Container.GetContainerNumFreeSlots) or GetContainerNumFreeSlots
	if not free then return nil end
	local n = 0
	for bag = 0, NUM_BAG_SLOTS or 4 do
		local ok, slots, family = pcall(free, bag)
		if ok and slots and (not family or family == 0) then n = n + slots end
	end
	return n
end

local noPlace = {}
for _, w in ipairs(D.writs) do if not w[6] then noPlace[w[2]] = w end end
function State.Learn(db, quest)
	local w = noPlace[quest]
	if not (db and w) then return nil end
	local map = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit('player')
	local pos = map and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(map, 'player')
	local x, y
	if pos then if pos.GetXY then x, y = pos:GetXY() else x, y = pos.x, pos.y end end
	local info = map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
	local zone = (info and info.name) or (GetRealZoneText and GetRealZoneText()) or nil
	if not zone then return nil end
	local npc = UnitName and (UnitName('npc') or UnitName('target')) or nil
	db.learned = db.learned or {}
	db.learned[quest] = { zone = zone, map = map, x = x and math.floor(x * 1000 + 0.5) / 10 or nil, y = y and math.floor(y * 1000 + 0.5) / 10 or nil, npc = npc }
	return db.learned[quest]
end
function State.Learned(db, quest) return db and db.learned and db.learned[quest] or nil end
local told = {}
function State.LearnFromLog(db)
	if not (db and C_QuestLog and C_QuestLog.IsOnQuest) then return 0 end
	local n = 0
	for quest, w in pairs(noPlace) do
		local had = db.learned and db.learned[quest]
		if not (had and had.x) and C_QuestLog.IsOnQuest(quest) then
			local map, x, y
			if C_QuestLog.GetNextWaypoint then
				local ok, m, wx, wy = pcall(C_QuestLog.GetNextWaypoint, quest)
				if ok and m and wx then map, x, y = m, wx, wy end
			end
			if not map and C_QuestLog.GetQuestsOnMap and C_Map and C_Map.GetBestMapForUnit then
				local here = C_Map.GetBestMapForUnit('player')
				local info = here and C_Map.GetMapInfo and C_Map.GetMapInfo(here)
				for _, m in ipairs({ here, info and info.parentMapID }) do
					local ok, list = pcall(C_QuestLog.GetQuestsOnMap, m)
					if ok and type(list) == 'table' then
						for _, q in ipairs(list) do if q.questID == quest and q.x then map, x, y = m, q.x, q.y end end
					end
					if map then break end
				end
			end
			if map and x then
				local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
				db.learned = db.learned or {}
				db.learned[quest] = { zone = (info and info.name) or ('map ' .. map), map = map, x = math.floor(x * 1000 + 0.5) / 10, y = math.floor(y * 1000 + 0.5) / 10, from = 'map' }
				n = n + 1
				if not told[quest] then
					told[quest] = true
					print(('|cffffc840Writs and Favors|r: learnt where %s is handed in: %s %.1f, %.1f (/writs places lists them all)'):format(w[7], db.learned[quest].zone, db.learned[quest].x, db.learned[quest].y))
				end
			end
		end
	end
	return n
end
local lf = CreateFrame('Frame')
for _, e in ipairs({ 'PLAYER_ENTERING_WORLD', 'QUEST_ACCEPTED', 'QUEST_POI_UPDATE', 'QUEST_LOG_UPDATE' }) do pcall(lf.RegisterEvent, lf, e) end
local lastLook = 0
lf:SetScript('OnEvent', function()
	local t = GetTime and GetTime() or 0
	if t - lastLook < 2 then return end
	lastLook = t
	pcall(State.LearnFromLog, ns.db)
end)

function State.Rules(db)
	local r = db and db.rules or {}
	return Plan.SetRules(r.force or 'onetime'), r.force and 'set by hand' or 'since the December 2026 patch'
end
function State.Since(db)
	local s = db.rules and db.rules.since
	return s and math.min(s, Plan.PATCH_DAY) or Plan.PATCH_DAY
end
local function sawRules(mode, why)
	local db = ns.db
	if not db then return end
	db.rules = db.rules or {}
	if db.rules.seen == mode or db.rules.seen == 'onetime' then return end
	db.rules.seen, db.rules.why = mode, why
	if ns.Log then ns.Log('writ rules seen: ' .. mode .. ' (' .. why .. ')') end
end

local chainByTitle = {}
for _, c in ipairs(Plan.CHAIN) do chainByTitle[c.title:lower()] = c end
local function learnChain(title, quest)
	local c = title and chainByTitle[title:lower()]
	if not (c and quest and quest > 0 and ns.db) then return end
	ns.db.chain = ns.db.chain or {}
	local t = ns.db.chain[ns.Side or 'Horde'] or {}
	ns.db.chain[ns.Side or 'Horde'] = t
	if t[c.key] ~= quest then
		t[c.key] = quest
		if ns.Log then ns.Log(('learnt quest %d: %s'):format(quest, c.title)) end
	end
	sawRules('onetime', '"' .. c.title .. '" is in the game')
end
local function leftOf(id)
	if not (C_QuestLog and C_QuestLog.GetQuestObjectives) then return nil end
	local ok, list = pcall(C_QuestLog.GetQuestObjectives, id)
	if not ok or type(list) ~= 'table' or #list == 0 then return nil end
	local left = 0
	for _, x in ipairs(list) do
		if not (x and x.numRequired) then return nil end
		if not x.finished then left = left + math.max(0, x.numRequired - (x.numFulfilled or 0)) end
	end
	return left
end
function State.Chain(db)
	local ids = db and db.chain and db.chain[ns.Side or 'Horde'] or {}
	local out, nextStep = {}, nil
	for i, c in ipairs(Plan.CHAIN) do
		local id = ids[c.key] or c.quest[ns.Side or 'Horde']
		local s = setmetatable({ id = id, done = id and questDone(id) and true or false,
			onQuest = id and C_QuestLog and C_QuestLog.IsOnQuest and C_QuestLog.IsOnQuest(id) or false }, { __index = c })
		if s.onQuest then
			local left = leftOf(id)
			s.left = left and math.min(left, c.crates or c.writs) or nil
		end
		out[i] = s
	end
	if out[2] and (out[2].done or out[2].onQuest) then out[1].done = true end
	for _, s in ipairs(out) do if not s.done then nextStep = s; break end end
	out.next = nextStep
	return out
end

local CRAFTS = { Mining = 2575, Engineering = 4036, Leatherworking = 2108, Tailoring = 3908 }
function State.Crafts()
	local have = {}
	pcall(function()
		if GetNumSkillLines and GetSkillLineInfo then
			for i = 1, GetNumSkillLines() or 0 do
				local name, isHeader, _, rank = GetSkillLineInfo(i)
				if name and not isHeader then have[name] = rank or 0 end
			end
		elseif GetProfessions and GetProfessionInfo then
			for _, idx in pairs({ GetProfessions() }) do
				local name, _, rank = GetProfessionInfo(idx)
				if name then have[name] = rank or 0 end
			end
		end
	end)
	local out = {}
	for en, spell in pairs(CRAFTS) do
		local name
		pcall(function()
			if GetSpellInfo then name = GetSpellInfo(spell)
			elseif C_Spell and C_Spell.GetSpellInfo then local i = C_Spell.GetSpellInfo(spell); name = i and i.name end
		end)
		out[en] = (name and have[name]) or have[en]
	end
	return out
end
function State.Makeable(db)
	if db and db.settings and db.settings.craft == false then return nil end
	return Plan.Makeable(State.Crafts())
end

function State.Ever(db)
	db.ever = db.ever or {}
	local g = me()
	db.ever[g] = db.ever[g] or {}
	return db.ever[g]
end
local rf = CreateFrame('Frame')
for _, e in ipairs({ 'QUEST_DETAIL', 'QUEST_PROGRESS', 'QUEST_COMPLETE', 'QUEST_TURNED_IN', 'QUEST_LOG_UPDATE', 'PLAYER_ENTERING_WORLD' }) do pcall(rf.RegisterEvent, rf, e) end
local lastLog = 0
rf:SetScript('OnEvent', function(_, event, quest)
	if not ns.db then return end
	if event == 'QUEST_TURNED_IN' then
		if writQuest[quest] then State.Ever(ns.db)[quest] = State.WritDay() end
		return
	end
	if event == 'QUEST_LOG_UPDATE' or event == 'PLAYER_ENTERING_WORLD' then
		local t = GetTime and GetTime() or 0
		if t - lastLog < 5 then return end
		lastLog = t
		if GetNumQuestLogEntries and GetQuestLogTitle then
			for i = 1, (GetNumQuestLogEntries() or 0) do
				local ok, title, _, _, header, _, _, _, id = pcall(GetQuestLogTitle, i)
				if ok and title and not header then learnChain(title, id) end
			end
		end
		local today = State.WritDay()
		for q, day in pairs(State.Ever(ns.db)) do
			if day < today and questDone(q) then sawRules('onetime', 'a writ handed in on an earlier day is still done'); break end
		end
		return
	end
	local q = GetQuestID and GetQuestID()
	if q and writQuest[q] and QuestIsDaily then
		local ok, daily = pcall(QuestIsDaily)
		if ok then sawRules(daily and 'daily' or 'onetime', daily and 'a writ\'s quest is daily' or 'a writ\'s quest is not daily') end
	end
	if q and GetTitleText then learnChain(GetTitleText(), q) end
end)

function State.Hearth()
	local bind = GetBindLocation and GetBindLocation()
	if not bind then return nil end
	local function plain(s) return (s:gsub('^The ', ''):gsub(' Base Camp$', ''):gsub(' City$', ''):gsub(' Isle$', ''):gsub(' Stronghold$', '')) end
	bind = plain(bind)
	if D.innAlias and D.innAlias[bind] then return D.innAlias[bind] end
	for _, id in ipairs(D.inns) do
		if plain(D.nodes[id][1]) == bind then return id end
	end
	return nil
end

function State.Class()
	local _, class = UnitClass('player')
	return class
end

function State.Start()
	local map = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit('player')
	local pos = map and C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(map, 'player')
	local px, py
	if pos and pos.GetXY then px, py = pos:GetXY() end
	local best, bestD
	for id, n in pairs(D.nodes) do
		if n[2] == map then
			local d = (px and n[3]) and ((n[3] - px * 100) ^ 2 + (n[4] - py * 100) ^ 2) or 0
			if not best or d < bestD or (d == bestD and id < best) then best, bestD = id, d end
		end
	end
	if best then return best end
	local zone = GetMinimapZoneText and GetMinimapZoneText() or ''
	for id, n in pairs(D.nodes) do if n[1] == zone then return id end end
	return D.home or 23
end

function State.Flights(db)
	local level = UnitLevel and UnitLevel('player') or 0
	local c = db and State.Char(db)
	if level <= 0 or not c then return nil, 0 end
	local known, unread = {}, {}
	for id, n in pairs(D.nodes) do
		local cont = n[6] or 0
		if c.taxiSeen and c.taxiSeen[cont] then
			if c.taxi and c.taxi[id] then known[id] = true end
		else
			unread[cont] = true
			if level >= ((ns.Plan and ns.Plan.ZONE_LEVEL or {})[n[2]] or 0) then known[id] = true end
		end
	end
	local k = 0
	for _ in pairs(unread) do k = k + 1 end
	return known, k
end
function State.ReadTaxi(db)
	local c = db and State.Char(db)
	if not c then return end
	local got, names = {}, {}
	for id, n in pairs(D.nodes) do names[n[1]] = id end
	if C_TaxiMap and C_TaxiMap.GetAllTaxiNodes and GetTaxiMapID then
		local E = Enum and Enum.FlightPathState
		local cur, reach = E and E.Current or 0, E and E.Reachable or 1
		local ok, list = pcall(function() return C_TaxiMap.GetAllTaxiNodes(GetTaxiMapID()) end)
		for _, t in ipairs(ok and type(list) == 'table' and list or {}) do
			if (t.state == cur or t.state == reach) and D.nodes[t.nodeID] then got[t.nodeID] = true end
		end
	end
	if not next(got) and NumTaxiNodes and TaxiNodeName and TaxiNodeGetType then
		for i = 1, NumTaxiNodes() do
			local kind = TaxiNodeGetType(i)
			local id = names[(TaxiNodeName(i) or ''):match('^([^,]+)') or '']
			if id and (kind == 'CURRENT' or kind == 'REACHABLE') then got[id] = true end
		end
	end
	local id = next(got)
	if not id then return end
	local cont = D.nodes[id][6] or 0
	c.taxi, c.taxiSeen = c.taxi or {}, c.taxiSeen or {}
	for nid, n in pairs(D.nodes) do if (n[6] or 0) == cont then c.taxi[nid] = got[nid] or nil end end
	c.taxiSeen[cont] = true
	local k = 0
	for _ in pairs(got) do k = k + 1 end
	if ns.Log then ns.Log(('flight points: %d known on continent %d'):format(k, cont)) end
end
if D.nodes then
	local xf = CreateFrame('Frame')
	xf:RegisterEvent('TAXIMAP_OPENED')
	xf:RegisterEvent('UI_INFO_MESSAGE')
	xf:SetScript('OnEvent', function(_, event, _, msg)
		if not ns.db then return end
		if event == 'TAXIMAP_OPENED' then pcall(State.ReadTaxi, ns.db)
		elseif msg and msg == rawget(_G, 'ERR_NEWTAXIPATH') then
			local c = State.Char(ns.db)
			local id = State.Start()
			if c and id and c.taxiSeen and c.taxiSeen[D.nodes[id][6] or 0] then c.taxi[id] = true end
		end
	end)
end

local FAVOR_NAME = "merchant's favor"
local FAVOR_ID = 3402
local favorLooked
function State.Favor(db)
	if not (C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo) then return nil end
	local id = db and db.favorCurrency
	if not id then
		local ok, info = pcall(C_CurrencyInfo.GetCurrencyInfo, FAVOR_ID)
		if ok and info and info.name and info.name ~= '' then id = FAVOR_ID; if db then db.favorCurrency = id end end
	end
	if not id then
		local now = GetTime and GetTime() or 0
		if favorLooked and now - favorLooked < 60 then return nil end
		favorLooked = now
		if C_CurrencyInfo.GetCurrencyListSize and C_CurrencyInfo.GetCurrencyListInfo then
			for i = 1, C_CurrencyInfo.GetCurrencyListSize() do
				local info = C_CurrencyInfo.GetCurrencyListInfo(i)
				if info and info.isHeader and not info.isHeaderExpanded and C_CurrencyInfo.ExpandCurrencyList then C_CurrencyInfo.ExpandCurrencyList(i, true) end
			end
			for i = 1, C_CurrencyInfo.GetCurrencyListSize() do
				local info = C_CurrencyInfo.GetCurrencyListInfo(i)
				if info and info.name and info.name:lower() == FAVOR_NAME then
					local link = C_CurrencyInfo.GetCurrencyListLink and C_CurrencyInfo.GetCurrencyListLink(i)
					id = link and tonumber(link:match('currency:(%d+)'))
					if id then break end
				end
			end
		end
		if not id then
			for k = 1, 5000 do
				local ok, info = pcall(C_CurrencyInfo.GetCurrencyInfo, k)
				if ok and info and info.name and info.name:lower() == FAVOR_NAME then id = k; break end
			end
		end
		if not id then return nil end
		if db then db.favorCurrency = id end
	end
	local info = C_CurrencyInfo.GetCurrencyInfo(id)
	return info and info.quantity, id
end
