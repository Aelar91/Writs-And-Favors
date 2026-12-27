-- A small World of Warcraft stand-in for testing Writs and Favors outside the game.
-- It loads the addon's files in TOC order into a fresh environment per world, with a virtual clock,
-- frames that remember what they show, an Auction House that answers searches and takes purchases,
-- a mailbox, bags, quests, currencies and reputation. Every pcall the addon makes is watched, so an
-- error it swallows still reaches the test report.
local W = {}

-- The addon's folder: beside tests/ in the release repository, addon/WritsAndFavors from test/e2e in the source.
local HERE = (arg and arg[0] and arg[0]:match('^(.*)[/\\]')) or '.'
local function has(p) local f = io.open(p) if f then f:close() return true end end
local ROOT = '.'
for _, r in ipairs({ HERE .. '/..', HERE .. '/../../addon/WritsAndFavors' }) do
	if has(r .. '/WritsAndFavors.toc') then ROOT = r; break end
end
W.ROOT = ROOT

local function tocFiles()
	local out = {}
	for line in io.lines(ROOT .. '/WritsAndFavors.toc') do
		line = line:gsub('\r', '')
		if line:match('%.lua$') then out[#out + 1] = line end
	end
	return out
end
W.FILES = tocFiles()

-- Lines of text that look broken when shown to a player.
local BAD = { 'nil', '%%[sdf]', 'NaN', 'nan', '%-?inf', '%[string', 'table: 0x', 'function: 0x' }
local function badText(s)
	if type(s) ~= 'string' then return nil end
	local plain = s:gsub('|c%x%x%x%x%x%x%x%x', ''):gsub('|r', '')
	for _, p in ipairs(BAD) do
		local a, b = plain:find(p)
		if a then
			local before, after = plain:sub(a - 1, a - 1), plain:sub(b + 1, b + 1)
			if not (before:match('%a') or after:match('%a')) then return p end
		end
	end
end
W.badText = badText

function W.New(cfg)
	cfg = cfg or {}
	local world = { cfg = cfg, errors = {}, texts = {}, unknown = {}, printed = {}, events = {}, timers = {}, now = 0, server = 1795000000 }
	local env = {}
	world.env = env
	local function err(where, msg)
		local key = where .. ': ' .. tostring(msg)
		if not world.errors[key] then world.errors[key] = 0; world.errors[#world.errors + 1] = key end
		world.errors[key] = world.errors[key] + 1
	end
	world.err = err
	local function seeText(s, where)
		local b = badText(s)
		if b then
			local key = (where or 'text') .. ': ' .. s:gsub('\n', ' / '):sub(1, 220)
			if not world.texts[key] then world.texts[key] = true; world.texts[#world.texts + 1] = key end
		end
	end
	world.seeText = seeText

	-- the player ------------------------------------------------------------------------------------
	local P = {
		faction = cfg.faction or 'Horde', level = cfg.level or 60, class = cfg.class or 'WARRIOR', name = 'Tester',
		guid = 'Player-1-0000' .. (cfg.faction == 'Alliance' and 'A' or 'H'), money = cfg.money or 50000000,
		bags = {}, bank = {}, mail = {}, quests = {}, onQuest = {}, rep = cfg.rep or 0, favor = cfg.favor or 0,
		map = 1454, x = 0.45, y = 0.63, bind = nil, freeSlots = cfg.freeSlots or 60, locale = cfg.locale or 'enUS',
		taxi = nil,
	}
	world.P = P
	for k, v in pairs(cfg.bags or {}) do P.bags[k] = v end
	for k, v in pairs(cfg.bank or {}) do P.bank[k] = v end
	for k, v in pairs(cfg.mail or {}) do P.mail[k] = v end
	for k, v in pairs(cfg.quests or {}) do P.quests[k] = v end

	-- clock and timers ------------------------------------------------------------------------------
	function world.Run(sec)
		local stop = world.now + (sec or 0)
		local guard = 0
		while true do
			table.sort(world.timers, function(a, b) if a.at ~= b.at then return a.at < b.at end return a.n < b.n end)
			local t = world.timers[1]
			if not t or t.at > stop then break end
			table.remove(world.timers, 1)
			world.now = math.max(world.now, t.at)
			local ok, e = xpcall(t.fn, debug.traceback)
			if not ok then err('timer', e) end
			guard = guard + 1
			if guard > 200000 then err('timer', 'runaway timers'); break end
		end
		world.now = math.max(world.now, stop)
	end
	local timerN = 0
	local function after(sec, fn)
		timerN = timerN + 1
		world.timers[#world.timers + 1] = { at = world.now + math.max(0, sec or 0), fn = fn, n = timerN }
	end

	-- frames ----------------------------------------------------------------------------------------
	local registry = {}
	world.frames = {}
	local Frame = {}
	local KNOWN_NIL = { GetName = true, GetAttribute = true, GetScript = true, GetPoint = true, GetParent = true, GetSpellCooldown = true }
	local function newObj(kind, parent, name)
		local o = { _kind = kind, _shown = true, _scripts = {}, _hooks = {}, _events = {}, _w = 0, _h = 0, _enabled = true, _parent = parent, _name = name, _text = nil, _value = 0, _min = 0, _max = 1 }
		setmetatable(o, Frame)
		world.frames[#world.frames + 1] = o
		if name then env[name] = o end
		return o
	end
	world.newObj = newObj
	local function fireScript(o, which, ...)
		local f = o._scripts[which]
		if f then local ok, e = xpcall(f, debug.traceback, o, ...); if not ok then err('script ' .. which, e) end end
		for _, h in ipairs(o._hooks[which] or {}) do local ok, e = xpcall(h, debug.traceback, o, ...); if not ok then err('hook ' .. which, e) end end
	end
	world.fireScript = fireScript
	local M = {}
	function M:SetScript(k, f) self._scripts[k] = f end
	function M:GetScript(k) return self._scripts[k] end
	function M:HookScript(k, f) self._hooks[k] = self._hooks[k] or {}; table.insert(self._hooks[k], f) end
	function M:HasScript() return true end
	function M:RegisterEvent(e) self._events[e] = true; registry[e] = registry[e] or {}; registry[e][self] = true; return true end
	function M:RegisterUnitEvent(e) return M.RegisterEvent(self, e) end
	function M:UnregisterEvent(e) self._events[e] = nil; if registry[e] then registry[e][self] = nil end end
	function M:UnregisterAllEvents() for e in pairs(self._events) do M.UnregisterEvent(self, e) end end
	function M:IsEventRegistered(e) return self._events[e] and true or false end
	function M:Show() local was = self._shown; self._shown = true; if not was then fireScript(self, 'OnShow') end end
	function M:Hide() local was = self._shown; self._shown = false; if was then fireScript(self, 'OnHide') end end
	function M:SetShown(v) if v then self:Show() else self:Hide() end end
	function M:IsShown() return self._shown end
	function M:IsVisible() local o = self; while o do if not o._shown then return false end; o = o._parent end; return true end
	function M:SetText(s)
		if s ~= nil and type(s) ~= 'string' and type(s) ~= 'number' then err('SetText', 'not a string: ' .. type(s)) end
		self._text = s ~= nil and tostring(s) or nil
		if self._text and (self:IsVisible() or self._kind == 'FontString') then seeText(self._text, 'shown text') end
	end
	function M:SetFormattedText(fmt, ...) self:SetText(fmt:format(...)) end
	function M:GetText() return self._text end
	function M:SetSize(w, h) self._w, self._h = w or self._w, h or self._h; fireScript(self, 'OnSizeChanged', self._w, self._h) end
	function M:SetWidth(w) self._w = w; fireScript(self, 'OnSizeChanged', self._w, self._h) end
	function M:SetHeight(h) self._h = h end
	function M:GetWidth() return self._w end
	function M:GetHeight() return self._h end
	function M:GetSize() return self._w, self._h end
	function M:GetStringWidth() return #(self._text or '') * 6 end
	function M:GetUnboundedStringWidth() return #(self._text or '') * 6 end
	function M:GetStringHeight() local n = 1; for _ in (self._text or ''):gmatch('\n') do n = n + 1 end; return n * 13 end
	function M:GetLineHeight() return 13 end
	function M:GetNumLines() local n = 1; for _ in (self._text or ''):gmatch('\n') do n = n + 1 end; return n end
	function M:SetFont() return true end
	function M:GetFont() return 'font', 12, '' end
	function M:Enable() local was = self._enabled; self._enabled = true; if not was then fireScript(self, 'OnEnable') end end
	function M:Disable() local was = self._enabled; self._enabled = false; if was then fireScript(self, 'OnDisable') end end
	function M:SetEnabled(v) if v then self:Enable() else self:Disable() end end
	function M:IsEnabled() return self._enabled end
	function M:SetChecked(v) self._checked = v and true or false end
	function M:GetChecked() return self._checked or false end
	function M:SetMinMaxValues(a, b) self._min, self._max = a, b end
	function M:GetMinMaxValues() return self._min, self._max end
	function M:SetValue(v) local old = self._value; self._value = v; if old ~= v then fireScript(self, 'OnValueChanged', v, true) end end
	function M:GetValue() return self._value end
	function M:SetNumber(n) self._text = tostring(n) end
	function M:GetNumber() return tonumber(self._text) or 0 end
	function M:HasFocus() return self._focus or false end
	function M:SetFocus() self._focus = true end
	function M:ClearFocus() self._focus = false end
	function M:GetParent() return self._parent end
	function M:SetParent(p) self._parent = p end
	function M:GetName() return self._name end
	function M:GetFrameLevel() return self._level or 1 end
	function M:SetFrameLevel(n) self._level = n end
	function M:GetScale() return self._scale or 1 end
	function M:SetScale(s) self._scale = s end
	function M:GetEffectiveScale() return self._scale or 1 end
	function M:GetAlpha() return self._alpha or 1 end
	function M:SetAlpha(a) self._alpha = a end
	function M:GetLeft() return 100 end
	function M:GetRight() return 100 + self._w end
	function M:GetTop() return 700 end
	function M:GetBottom() return 700 - self._h end
	function M:GetCenter() return 100 + self._w / 2, 700 - self._h / 2 end
	function M:GetRect() return 100, 700 - self._h, self._w, self._h end
	function M:GetNumPoints() return self._points or 0 end
	function M:SetPoint(...) self._points = (self._points or 0) + 1 end
	function M:ClearAllPoints() self._points = 0 end
	function M:SetAllPoints() self._points = 1 end
	function M:GetPoint() return 'CENTER', nil, 'CENTER', 0, 0 end
	function M:GetObjectType() return self._kind end
	function M:IsObjectType(t) return self._kind == t end
	function M:IsMouseOver() return false end
	function M:IsForbidden() return false end
	function M:GetVerticalScroll() return self._vs or 0 end
	function M:SetVerticalScroll(v) self._vs = v end
	function M:GetVerticalScrollRange() return 0 end
	function M:SetScrollChild(c) self._child = c end
	function M:GetScrollChild() return self._child end
	function M:GetChildren() return end
	function M:GetRegions() return end
	function M:GetID() return self._id or 0 end
	function M:SetID(n) self._id = n end
	function M:GetTextColor() return 1, 1, 1, 1 end
	function M:GetVertexColor() return 1, 1, 1, 1 end
	function M:GetTexture() return self._tex end
	function M:SetTexture(t) self._tex = t end
	function M:GetCursorPosition() return 0 end
	function M:GetNumLetters() return #(self._text or '') end
	function M:IsMouseEnabled() return true end
	function M:GetAttribute(k) return self._attr and self._attr[k] end
	function M:SetAttribute(k, v) self._attr = self._attr or {}; self._attr[k] = v end
	function M:Click(button) if self._enabled ~= false then fireScript(self, 'PreClick', button or 'LeftButton'); fireScript(self, 'OnClick', button or 'LeftButton', true); fireScript(self, 'PostClick', button or 'LeftButton') end end
	function M:CreateTexture(name) local t = newObj('Texture', self, name); return t end
	function M:CreateFontString(name) local t = newObj('FontString', self, name); return t end
	function M:CreateMaskTexture(name) return newObj('MaskTexture', self, name) end
	function M:CreateLine(name) return newObj('Line', self, name) end
	function M:CreateAnimationGroup() local g = newObj('AnimationGroup', self); return g end
	function M:CreateAnimation() return newObj('Animation', self) end
	function M:GetFontString() self._fs = self._fs or newObj('FontString', self); return self._fs end
	function M:SetFontString(fs) self._fs = fs end
	function M:GetNormalTexture() self._nt = self._nt or newObj('Texture', self); return self._nt end
	function M:GetHighlightTexture() self._ht = self._ht or newObj('Texture', self); return self._ht end
	function M:GetPushedTexture() self._pt = self._pt or newObj('Texture', self); return self._pt end
	function M:GetCheckedTexture() self._ct = self._ct or newObj('Texture', self); return self._ct end
	function M:GetThumbTexture() self._tt = self._tt or newObj('Texture', self); return self._tt end
	function M:GetStatusBarTexture() self._sb = self._sb or newObj('Texture', self); return self._sb end
	function M:NumLines() return #(self._lines or {}) end
	function M:AddLine(s) self._lines = self._lines or {}; self._lines[#self._lines + 1] = s; seeText(s, 'tooltip') end
	function M:AddDoubleLine(a, b) self._lines = self._lines or {}; self._lines[#self._lines + 1] = tostring(a) .. ' | ' .. tostring(b); seeText(a, 'tooltip'); seeText(b, 'tooltip') end
	function M:ClearLines() self._lines = {} end
	function M:SetOwner(o) self._lines = {}; self._owner = o end
	function M:GetOwner() return self._owner end
	Frame.__index = function(o, k)
		if M[k] then return M[k] end
		if type(k) ~= 'string' or not k:match('^%u') then return nil end -- a field the addon set (or not), not a WoW method
		world.unknown[k] = (world.unknown[k] or 0) + 1
		if k:match('^Get') or k:match('^Is') or k:match('^Has') then
			if not KNOWN_NIL[k] then world.unknown['returns nil: ' .. k] = true end
		end
		return function() end
	end
	world.M = M

	local function fire(event, ...)
		world.events[#world.events + 1] = event
		local list = {}
		for f in pairs(registry[event] or {}) do list[#list + 1] = f end
		for _, f in ipairs(list) do fireScript(f, 'OnEvent', event, ...) end
	end
	world.Fire = fire

	-- the environment -------------------------------------------------------------------------------
	for _, k in ipairs({ 'pairs', 'ipairs', 'type', 'tostring', 'tonumber', 'select', 'next', 'unpack', 'setmetatable', 'getmetatable',
		'rawget', 'rawset', 'rawequal', 'math', 'string', 'table', 'error', 'assert', 'xpcall', 'coroutine', 'bit', 'os', 'loadstring', 'setfenv', 'getfenv' }) do env[k] = _G[k] end
	env._G = env
	env.date = function(f, t) return os.date(f, t or world.server + math.floor(world.now)) end
	env.time = function(t) if t then return os.time(t) end return world.server + math.floor(world.now) end
	env.pcall = function(f, ...)
		local r = { xpcall(f, debug.traceback, ...) }
		if not r[1] then
			local m = tostring(r[2])
			world.swallowed = world.swallowed or {}
			world.swallowed[#world.swallowed + 1] = m
			r[2] = m:match('^[^\n]*') -- the addon sees the message alone, as in game
		end
		return unpack(r)
	end
	env.print = function(...) local t = {}; for i = 1, select('#', ...) do t[i] = tostring((select(i, ...))) end; local s = table.concat(t, ' '); world.printed[#world.printed + 1] = s; seeText(s, 'chat') end
	env.wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
	env.tinsert, env.tremove = table.insert, table.remove
	env.strsplit = function(d, s) local out = {}; for p in (s .. d):gmatch('(.-)' .. d:gsub('%p', '%%%0')) do out[#out + 1] = p end; return unpack(out) end
	env.strtrim = function(s) return (s:gsub('^%s+', ''):gsub('%s+$', '')) end
	env.strlower, env.strupper, env.format = string.lower, string.upper, string.format
	env.floor, env.ceil, env.max, env.min, env.abs = math.floor, math.ceil, math.max, math.min, math.abs
	env.hooksecurefunc = function(a, b, c)
		if type(a) == 'table' then local old = a[b]; a[b] = function(...) local r = { old(...) }; c(...); return unpack(r) end
		else local old = env[a]; env[a] = function(...) local r = { old(...) }; b(...); return unpack(r) end end
	end
	env.geterrorhandler = function() return function(e) err('errorhandler', e) end end
	env.debugstack = function() return '' end
	env.securecall = function(f, ...) return f(...) end
	env.issecretvalue = function() return false end
	env.STANDARD_TEXT_FONT = 'Fonts\\FRIZQT__.TTF'
	env.NUM_BAG_SLOTS = 4
	env.ATTACHMENTS_MAX_RECEIVE = 16
	env.MAX_ACCOUNT_MACROS = 120
	env.ITEM_QUALITY_COLORS = setmetatable({}, { __index = function() return { r = 1, g = 1, b = 1, hex = '|cffffffff' } end })
	env.ERR_NEWTAXIPATH = 'New flight path discovered!'
	env.SlashCmdList = {}
	env.UISpecialFrames = {}

	env.CreateFrame = function(kind, name, parent, template)
		local f = newObj(kind or 'Frame', parent, name)
		f._template = template
		if kind == 'GameTooltip' then f._shown = false end
		return f
	end
	env.UIParent = newObj('Frame', nil, 'UIParent')
	env.WorldFrame = newObj('Frame', nil, 'WorldFrame')
	env.Minimap = newObj('Frame', env.UIParent, 'Minimap')
	env.GameTooltip = newObj('GameTooltip', env.UIParent, 'GameTooltip'); env.GameTooltip._shown = false
	env.ItemRefTooltip = newObj('GameTooltip', env.UIParent, 'ItemRefTooltip'); env.ItemRefTooltip._shown = false
	env.DEFAULT_CHAT_FRAME = { AddMessage = function(_, s) world.printed[#world.printed + 1] = s; seeText(s, 'chat') end }
	env.InCombatLockdown = function() return world.combat or false end
	env.GetTime = function() return world.now end
	env.GetServerTime = function() return world.server + math.floor(world.now) end
	env.GetQuestResetTime = function() return 3600 * 5 end
	env.GetLocale = function() return P.locale end
	env.GetRealmName = function() return 'Test Realm' end
	env.GetNormalizedRealmName = function() return 'TestRealm' end
	env.GetCursorPosition = function() return 500, 400 end
	env.GetBindingKey = function() return nil end
	env.SetOverrideBinding = function() end
	env.ClearOverrideBindings = function() end
	env.IsShiftKeyDown = function() return world.shift or false end
	env.HideUIPanel = function(f) if f and f.Hide then f:Hide() end end
	env.C_Timer = { After = after, NewTimer = function(s, f) after(s, f); return { Cancel = function() end } end, NewTicker = function() return { Cancel = function() end } end }
	env.Enum = { AuctionHouseSortOrder = { Price = 0, Name = 1 }, FlightPathState = { Current = 0, Reachable = 1, Unreachable = 2 }, TooltipDataType = { Item = 0 } }

	-- unit ------------------------------------------------------------------------------------------
	env.UnitFactionGroup = function(u) if u == 'player' then return P.faction, P.faction end end
	env.UnitLevel = function(u) if u == 'player' then return P.level end return 0 end
	env.UnitClass = function(u) if u == 'player' then return P.class:sub(1, 1) .. P.class:sub(2):lower(), P.class end end
	env.UnitName = function(u) if u == 'player' then return P.name end if u == 'npc' or u == 'target' then return world.npc end end
	env.UnitGUID = function(u) if u == 'player' then return P.guid end end
	env.UnitExists = function(u) return u == 'player' or ((u == 'npc' or u == 'target') and world.npc ~= nil) end
	env.UnitOnTaxi = function() return false end
	env.UnitCastingInfo = function() end
	env.UnitChannelInfo = function() end
	env.GetMoney = function() return P.money end
	env.GetBindLocation = function() return P.bind end
	env.GetRaidTargetIndex = function() end
	env.SetRaidTarget = function() end

	-- items -----------------------------------------------------------------------------------------
	world.names, world.minLevel = {}, {}
	local function itemName(id)
		local n = world.names[id]
		if not n then return nil end
		if P.locale ~= 'enUS' and P.locale ~= 'enGB' then return 'DE ' .. n end
		return n
	end
	world.itemName = itemName
	local function count(id, bank)
		local n = P.bags[id] or 0
		if bank then n = n + (P.bank[id] or 0) end
		return n
	end
	env.GetItemCount = function(id, bank) return count(id, bank) end
	env.GetItemInfo = function(id)
		id = tonumber(id) or id
		local n = itemName(id)
		if not n then return nil end
		return n, '|cffffffff|Hitem:' .. id .. '::::::::|h[' .. n .. ']|h|r', 1, 10, world.minLevel[id] or 0, 'Trade Goods', 'Misc', 20, '', 134400, 100
	end
	env.GetItemIcon = function() return 134400 end
	env.GetItemInfoInstant = function(id) return id, 'Trade Goods', 'Misc', '', 134400, 7, 0 end
	env.C_Item = {
		GetItemCount = function(id, bank) return count(id, bank) end,
		GetItemInfo = env.GetItemInfo,
		GetItemNameByID = function(id) return itemName(id) end,
		GetItemIconByID = function() return 134400 end,
		GetItemQualityByID = function() return 1 end,
		GetItemInfoInstant = env.GetItemInfoInstant,
		RequestLoadItemDataByID = function(id) after(0.05, function() fire('GET_ITEM_INFO_RECEIVED', id, true) end) end,
	}
	env.C_Container = { GetContainerNumFreeSlots = function(bag) if bag == 0 then return P.freeSlots, 0 end return 0, 0 end }
	env.GetContainerNumFreeSlots = env.C_Container.GetContainerNumFreeSlots

	-- quests, reputation, currency --------------------------------------------------------------------
	env.C_QuestLog = {
		IsQuestFlaggedCompleted = function(q) return P.quests[q] and true or false end,
		IsOnQuest = function(q) return P.onQuest[q] and true or false end,
		GetNextWaypoint = function() return nil end,
		GetQuestsOnMap = function() return {} end,
		GetQuestObjectives = function(q) return P.objectives and P.objectives[q] end,
	}
	env.IsQuestFlaggedCompleted = env.C_QuestLog.IsQuestFlaggedCompleted
	env.GetQuestID = function() return world.questID or 0 end
	env.C_Reputation = { GetFactionDataByID = function(id)
		local s = P.rep
		local reaction = s >= 42000 and 8 or s >= 21000 and 7 or s >= 9000 and 6 or s >= 3000 and 5 or 4
		return { name = world.factionName or 'Faction', reaction = reaction, currentStanding = s, factionID = id }
	end }
	env.GetFactionInfoByID = function() end
	env.C_CurrencyInfo = {
		GetCurrencyInfo = function(id) if id == 3402 then return { name = "Merchant's Favor", quantity = P.favor } end return nil end,
		GetCurrencyListSize = function() return 0 end,
		GetCurrencyListInfo = function() end,
		GetCurrencyListLink = function() end,
		ExpandCurrencyList = function() end,
	}
	env.C_GossipInfo = { GetActiveQuests = function() return world.gossipActive or {} end, GetAvailableQuests = function() return {} end, SelectActiveQuest = function(q) world.selected = q end, SelectAvailableQuest = function() end }
	env.GetNumActiveQuests = function() return 0 end
	env.GetNumAvailableQuests = function() return 0 end
	env.GetActiveQuestID = function() end
	env.GetAvailableQuestInfo = function() end
	env.SelectActiveQuest, env.SelectAvailableQuest = function() end, function() end
	env.IsQuestCompletable = function() return true end
	env.CompleteQuest = function() world.completed = (world.completed or 0) + 1 end
	env.GetQuestReward = function() world.rewarded = (world.rewarded or 0) + 1 end
	env.GetNumQuestChoices = function() return 0 end
	env.AcceptQuest, env.DeclineQuest, env.CloseQuest = function() end, function() end, function() end
	env.GossipFrame = newObj('Frame', env.UIParent, 'GossipFrame'); env.GossipFrame._shown = false

	-- map -------------------------------------------------------------------------------------------
	world.mapNames = {}
	env.C_Map = {
		GetBestMapForUnit = function(u) if u == 'player' then return P.map end end,
		GetPlayerMapPosition = function(map, u) if u == 'player' and map == P.map then return { x = P.x, y = P.y, GetXY = function() return P.x, P.y end } end end,
		GetMapInfo = function(map) return { mapID = map, name = world.mapNames[map] or ('Map ' .. map), parentMapID = 0 } end,
		CanSetUserWaypointOnMap = function() return true end,
		SetUserWaypoint = function(p) world.waypoint = p end,
		ClearUserWaypoint = function() world.waypoint = nil end,
	}
	env.UiMapPoint = { CreateFromCoordinates = function(m, x, y) return { uiMapID = m, x = x, y = y } end }
	env.C_SuperTrack = { SetSuperTrackedUserWaypoint = function() end }
	env.GetRealZoneText = function() return world.mapNames[P.map] or 'Zone' end
	env.GetMinimapZoneText = function() return world.mapNames[P.map] or 'Zone' end
	env.C_TaxiMap = { GetAllTaxiNodes = function() return P.taxi or {} end }
	env.GetTaxiMapID = function() return 1 end
	env.NumTaxiNodes = function() return 0 end
	env.TaxiNodeName = function() end
	env.TaxiNodeGetType = function() end

	-- mail ------------------------------------------------------------------------------------------
	local function inbox()
		local list = {}
		for id, n in pairs(P.mail) do if n > 0 then list[#list + 1] = { id = id, n = n } end end
		table.sort(list, function(a, b) return a.id < b.id end)
		return list
	end
	env.GetInboxNumItems = function() local n = #inbox(); return n, n end
	env.GetInboxHeaderInfo = function(i) local m = inbox()[i]; if m then return nil, nil, 'Auction House', 'Auction won', 0, 0, 30, 1 end end
	env.GetInboxItemLink = function(i, a) local m = inbox()[i]; if m and a == 1 then return '|Hitem:' .. m.id .. '::|h[' .. (itemName(m.id) or '?') .. ']|h' end end
	env.GetInboxItem = function(i, a) local m = inbox()[i]; if m and a == 1 then return itemName(m.id), m.id, 134400, m.n end end
	env.TakeInboxItem = function(i, a)
		local m = inbox()[i]
		if m and a == 1 then P.mail[m.id] = nil; P.bags[m.id] = (P.bags[m.id] or 0) + m.n; after(0.1, function() fire('MAIL_INBOX_UPDATE'); fire('BAG_UPDATE_DELAYED') end) end
	end
	env.MailFrame = newObj('Frame', env.UIParent, 'MailFrame'); env.MailFrame._shown = false
	env.BankFrame = newObj('Frame', env.UIParent, 'BankFrame'); env.BankFrame._shown = false

	-- macros ----------------------------------------------------------------------------------------
	world.macros = {}
	env.GetNumMacros = function() return #world.macros, 0 end
	env.GetMacroIndexByName = function(n) for i, m in ipairs(world.macros) do if m.name == n then return i end end return 0 end
	env.CreateMacro = function(n, icon, body) world.macros[#world.macros + 1] = { name = n, body = body }; return #world.macros end
	env.EditMacro = function(i, n, icon, body) if world.macros[i] then world.macros[i].body = body end return i end
	env.GetMacroBody = function(i) return world.macros[i] and world.macros[i].body end
	env.PickupMacro = function() world.pickedMacro = true end
	env.GetActionInfo = function() end
	env.GetActionText = function() end

	-- merchant, skills ------------------------------------------------------------------------------
	env.GetMerchantNumItems = function() return 0 end
	env.GetMerchantItemInfo, env.GetMerchantItemLink, env.GetMerchantItemID = function() end, function() end, function() end
	env.GetMerchantItemCostInfo, env.GetMerchantItemCostItem = function() return 0 end, function() end
	env.C_MerchantFrame = { GetItemInfo = function() end }
	-- (cfg.skills = { { 'Mining', 300 }, ... })
	env.GetNumSkillLines = function() return #(cfg.skills or {}) end
	env.GetSkillLineInfo = function(i) local s = (cfg.skills or {})[i]; if s then return s[1], false, false, s[2] end end
	env.GetProfessions = function() end
	env.GetProfessionInfo = function() end

	-- addons, settings ------------------------------------------------------------------------------
	env.C_AddOns = { IsAddOnLoaded = function() return false end, GetAddOnMetadata = function(_, k) if k == 'Version' then return 'test' end end }
	env.IsAddOnLoaded = env.C_AddOns.IsAddOnLoaded
	env.GetAddOnMetadata = env.C_AddOns.GetAddOnMetadata
	env.Settings = {
		RegisterCanvasLayoutCategory = function(f, name) return { ID = name, GetID = function() return name end, name = name } end,
		RegisterAddOnCategory = function() end,
		OpenToCategory = function() world.optionsOpened = true end,
	}
	env.SettingsPanel = newObj('Frame', env.UIParent, 'SettingsPanel'); env.SettingsPanel._shown = false
	env.InterfaceOptions_AddCategory = function() end
	env.InterfaceOptionsFrame_OpenToCategory = function() end
	env.TooltipDataProcessor = { AddTooltipPostCall = function(kind, fn) world.tipHooks = world.tipHooks or {}; table.insert(world.tipHooks, fn) end }
	env.C_TooltipInfo = { GetItemByID = function(id) return { id = id, lines = {} } end }

	-- the Auction House -----------------------------------------------------------------------------
	local AH = { listings = {}, open = false, ready = true, nextAuction = 1, browse = {}, bumps = {}, kind = {}, bought = {} }
	world.AH = AH
	function AH.List(id, price, qty, kind)
		AH.kind[id] = kind or AH.kind[id] or 'commodity'
		local l = AH.listings[id] or {}
		AH.listings[id] = l
		if AH.kind[id] == 'item' then
			for _ = 1, qty do l[#l + 1] = { price = price, qty = 1, auction = AH.nextAuction }; AH.nextAuction = AH.nextAuction + 1 end
		else
			l[#l + 1] = { price = price, qty = qty }
		end
		table.sort(l, function(a, b) return a.price < b.price end)
	end
	function AH.Up(id) local n = 0; for _, x in ipairs(AH.listings[id] or {}) do n = n + x.qty end; return n end
	local function lower(s) return (s or ''):lower() end
	local C = {}
	env.C_AuctionHouse = C
	C.IsThrottledMessageSystemReady = function() return AH.ready end
	C.MakeItemKey = function(id) return { itemID = id, itemLevel = 0, itemSuffix = 0, battlePetSpeciesID = 0 } end
	C.SendBrowseQuery = function(q)
		AH.queries = (AH.queries or 0) + 1
		local res = {}
		local term = lower(q.searchString)
		local cls = q.itemClassFilters and q.itemClassFilters[1]
		for id, l in pairs(AH.listings) do
			if #l > 0 then
				local n = itemName(id)
				local match
				if cls then match = world.herb and world.herb[id]
				else match = n and term ~= '' and lower(n):find(term, 1, true) end
				if match then res[#res + 1] = { itemKey = C.MakeItemKey(id), minPrice = l[1].price, totalQuantity = AH.Up(id) } end
			end
		end
		table.sort(res, function(a, b) return a.minPrice < b.minPrice end)
		AH.browse = res
		after(cfg.ahDelay or 0.15, function() fire('AUCTION_HOUSE_BROWSE_RESULTS_UPDATED') end)
	end
	C.GetBrowseResults = function() return AH.browse end
	C.HasFullBrowseResults = function() return true end
	C.RequestMoreBrowseResults = function() end
	C.SendSearchQuery = function(key)
		AH.queries = (AH.queries or 0) + 1
		local id = key.itemID
		local bump = AH.bumps[id]
		if bump then AH.bumps[id] = nil; for _, x in ipairs(AH.listings[id] or {}) do x.price = math.floor(x.price * bump) end end
		if AH.kind[id] == 'item' then after(cfg.ahDelay or 0.15, function() fire('ITEM_SEARCH_RESULTS_UPDATED', key) end)
		else after(cfg.ahDelay or 0.15, function() fire('COMMODITY_SEARCH_RESULTS_UPDATED', id) end) end
	end
	C.GetNumCommoditySearchResults = function(id) return AH.kind[id] ~= 'item' and #(AH.listings[id] or {}) or 0 end
	C.GetCommoditySearchResultsQuantity = function(id) return AH.kind[id] ~= 'item' and AH.Up(id) or 0 end
	C.GetCommoditySearchResultInfo = function(id, i) local x = (AH.listings[id] or {})[i]; if x then return { unitPrice = x.price, quantity = x.qty, itemID = id } end end
	C.GetNumItemSearchResults = function(key) return AH.kind[key.itemID] == 'item' and #(AH.listings[key.itemID] or {}) or 0 end
	C.GetItemSearchResultsQuantity = function(key) return AH.kind[key.itemID] == 'item' and AH.Up(key.itemID) or 0 end
	C.GetItemSearchResultInfo = function(key, i)
		local x = (AH.listings[key.itemID] or {})[i]
		if x then return { auctionID = x.auction, buyoutAmount = x.price, quantity = 1, itemKey = key, itemLink = '|Hitem:' .. key.itemID .. '|h[' .. (itemName(key.itemID) or '?') .. ']|h', containsOwnerItem = false } end
	end
	C.HasFullItemSearchResults = function() return true end
	C.RequestMoreItemSearchResults = function() end
	C.StartCommoditiesPurchase = function(id, qty)
		local l, left, total = AH.listings[id] or {}, qty, 0
		for _, x in ipairs(l) do local k = math.min(left, x.qty); total = total + k * x.price; left = left - k; if left == 0 then break end end
		if left > 0 then after(0.1, function() fire('COMMODITY_PRICE_UNAVAILABLE') end); return end
		AH.quote = { id = id, qty = qty, total = total }
		after(0.1, function() fire('COMMODITY_PRICE_UPDATED', math.ceil(total / qty), total) end)
	end
	C.ConfirmCommoditiesPurchase = function(id, qty)
		local q = AH.quote
		if not q or q.id ~= id or q.qty ~= qty or P.money < q.total then after(0.1, function() fire('COMMODITY_PURCHASE_FAILED') end); return end
		local l, left = AH.listings[id], qty
		while left > 0 and l[1] do local k = math.min(left, l[1].qty); l[1].qty = l[1].qty - k; left = left - k; if l[1].qty == 0 then table.remove(l, 1) end end
		P.money = P.money - q.total
		P.mail[id] = (P.mail[id] or 0) + qty
		AH.bought[id] = (AH.bought[id] or 0) + qty
		AH.spent = (AH.spent or 0) + q.total
		AH.quote = nil
		after(0.2, function() fire('COMMODITY_PURCHASE_SUCCEEDED') end)
	end
	C.CancelCommoditiesPurchase = function() AH.quote = nil end
	C.PlaceBid = function(auction, total)
		for id, l in pairs(AH.listings) do
			for i, x in ipairs(l) do
				if x.auction == auction then
					if x.price ~= total or P.money < total then return end
					table.remove(l, i)
					P.money = P.money - total
					P.mail[id] = (P.mail[id] or 0) + 1
					AH.bought[id] = (AH.bought[id] or 0) + 1
					AH.spent = (AH.spent or 0) + total
					after(0.2, function() fire('AUCTION_HOUSE_PURCHASE_COMPLETED', auction) end)
					return
				end
			end
		end
	end
	env.AuctionHouseFrame = newObj('Frame', env.UIParent, 'AuctionHouseFrame'); env.AuctionHouseFrame._shown = false
	function world.OpenAH() AH.open = true; env.AuctionHouseFrame._shown = true; fire('AUCTION_HOUSE_SHOW') end
	function world.CloseAH() AH.open = false; env.AuctionHouseFrame._shown = false; fire('AUCTION_HOUSE_CLOSED') end
	function world.OpenMail() env.MailFrame._shown = true; fire('MAIL_SHOW'); fire('MAIL_INBOX_UPDATE') end
	function world.CloseMail() env.MailFrame._shown = false; fire('MAIL_CLOSED') end
	function world.OpenBank() env.BankFrame._shown = true; fire('BANKFRAME_OPENED') end

	-- loading ---------------------------------------------------------------------------------------
	world.ns = {}
	function world.Load(saved)
		env.WritsAndFavorsDB = saved
		for _, file in ipairs(W.FILES) do
			local chunk, e = loadfile(ROOT .. '/' .. file)
			if not chunk then err('load ' .. file, e); return false end
			setfenv(chunk, env)
			local ok, e2 = xpcall(chunk, debug.traceback, 'WritsAndFavors', world.ns)
			if not ok then err('run ' .. file, e2); return false end
		end
		return true
	end
	function world.Login()
		fire('ADDON_LOADED', 'WritsAndFavors')
		fire('PLAYER_LOGIN')
		fire('PLAYER_ENTERING_WORLD', true, false)
		world.Run(5)
	end
	function world.Slash(cmd)
		local word, rest = cmd:match('^/(%S+)%s*(.*)$')
		for k, f in pairs(env.SlashCmdList) do
			for i = 1, 9 do
				local s = env['SLASH_' .. k .. i]
				if not s then break end
				if s == '/' .. word then local ok, e = xpcall(f, debug.traceback, rest); if not ok then err('slash ' .. cmd, e) end; return true end
			end
		end
		err('slash', 'no command ' .. cmd)
	end
	-- WoW's own swallowed errors that are expected in this stand-in
	world.expected = {}
	function world.Report()
		local out = {}
		for _, e in ipairs(world.errors) do out[#out + 1] = 'ERROR ' .. e .. (world.errors[e] > 1 and (' (x' .. world.errors[e] .. ')') or '') end
		for _, m in ipairs(world.swallowed or {}) do
			local ok = false
			for _, x in ipairs(world.expected) do if m:find(x, 1, true) then ok = true end end
			if not ok then out[#out + 1] = 'SWALLOWED ' .. m:gsub('\n', ' <- '):sub(1, 600) end
		end
		for _, t in ipairs(world.texts) do out[#out + 1] = 'TEXT ' .. t end
		return out
	end
	return world
end

return W
