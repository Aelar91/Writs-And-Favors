local _, ns = ...
local S = {}
ns.Skin = S

local WHITE = 'Interface\\Buttons\\WHITE8X8'
S.colors = {
	bg = { 0.067, 0.067, 0.071, 0.94 },
	panel = { 0.11, 0.11, 0.118, 0.96 },
	border = { 0.22, 0.22, 0.24, 1 },
	hover = { 0.17, 0.17, 0.18, 1 },
	text = { 0.92, 0.92, 0.92 },
	muted = { 0.58, 0.58, 0.6 },
	gold = { 1, 0.78, 0.25 },
	green = { 0.35, 0.8, 0.45 },
	red = { 1, 0.36, 0.36 },
}
local C = S.colors

local font
-- Locales whose text needs glyphs a Latin-only face has not got (the panel shows the
-- game's own item names, so Expressway would drop them): use the client's own font.
local GLYPH_LOCALES = { zhCN = true, zhTW = true, koKR = true, ruRU = true }

-- A font path is only usable if the client can actually open the file: SetFont throws
-- on a missing asset instead of returning false, which used to kill the whole panel.
local function resolves(path, size)
	if type(path) ~= 'string' or path == '' then return false end
	local host = UIParent
	if not host or not host.CreateFontString then return true end
	local probe = host:CreateFontString(nil, 'OVERLAY')
	local ok, res = pcall(probe.SetFont, probe, path, size or 12, '')
	probe:Hide()
	if not ok then return false end
	return res ~= false
end

function S.Font()
	if font then return font end
	local f
	local locale = GetLocale and GetLocale()
	if not (locale and GLYPH_LOCALES[locale]) then
		local lsm = LibStub and LibStub('LibSharedMedia-3.0', true)
		f = lsm and lsm:Fetch('font', 'Expressway', true)
		if not f and type(EllesmereUI) == 'table' then f = EllesmereUI.EXPRESSWAY end
		if not f then
			local loaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
			if loaded and loaded('EllesmereUI') then
				for _, path in ipairs({
					'Interface\\AddOns\\EllesmereUI\\media\\fonts\\EUI Highway.ttf', -- current EllesmereUI name for Expressway
					'Interface\\AddOns\\EllesmereUI\\media\\fonts\\Expressway.TTF', -- older EllesmereUI builds
				}) do
					if resolves(path) then f = path; break end
				end
			end
		end
		if f and not resolves(f) then f = nil end
	end
	font = f or STANDARD_TEXT_FONT
	return font
end

-- Set a font without ever throwing: fall back to the client font.
function S.SetFont(fs, size, flags)
	size, flags = size or 12, flags or ''
	local ok, res = pcall(fs.SetFont, fs, S.Font(), size, flags)
	if ok and res ~= false then return true end
	pcall(fs.SetFont, fs, STANDARD_TEXT_FONT, size, flags)
	return false
end

function S.Box(f, bg, border)
	bg, border = bg or C.bg, border or C.border
	if not f.skinBg then
		f.skinBg = f:CreateTexture(nil, 'BACKGROUND', nil, -8)
		f.skinBg:SetTexture(WHITE)
		f.skinBg:SetAllPoints()
		f.skinEdge = {}
		for i, pts in ipairs({ { 'TOPLEFT', 'TOPRIGHT', nil, 1 }, { 'BOTTOMLEFT', 'BOTTOMRIGHT', nil, 1 }, { 'TOPLEFT', 'BOTTOMLEFT', 1, nil }, { 'TOPRIGHT', 'BOTTOMRIGHT', 1, nil } }) do
			local t = f:CreateTexture(nil, 'BORDER', nil, 7)
			t:SetTexture(WHITE)
			t:SetPoint(pts[1]); t:SetPoint(pts[2])
			if pts[3] then t:SetWidth(pts[3]) else t:SetHeight(pts[4]) end
			f.skinEdge[i] = t
		end
	end
	f.skinBg:SetVertexColor(bg[1], bg[2], bg[3], bg[4] or 1)
	for _, t in ipairs(f.skinEdge) do t:SetVertexColor(border[1], border[2], border[3], border[4] or 1) end
end

local fresh, waiting = {}, false
local function settle()
	waiting = false
	local list = fresh
	fresh = {}
	for _, t in ipairs(list) do
		local s = t.GetText and t:GetText()
		if s and s ~= '' then t:SetText(''); t:SetText(s) end
	end
end
S.Settle = settle

-- Localisation hook: ns.T is installed by zhCN.lua (identity when it is absent).
local function tr(s)
	local f = ns.T
	if f and type(s) == 'string' then return f(s) end
	return s
end

function S.Text(parent, size, color, justify)
	local t = parent:CreateFontString(nil, 'OVERLAY')
	S.SetFont(t, size or 12, '')
	local setText = t.SetText
	t.SetText = function(self, s)
		if type(s) == 'string' then s = tr(s) end
		return setText(self, s)
	end
	fresh[#fresh + 1] = t
	if not waiting and C_Timer and C_Timer.After then waiting = true; C_Timer.After(0.1, settle) end
	local c = color or C.text
	t:SetTextColor(c[1], c[2], c[3])
	t:SetJustifyH(justify or 'LEFT')
	t:SetShadowOffset(1, -1)
	t:SetShadowColor(0, 0, 0, 0.6)
	return t
end

function S.Button(parent, text, w, h, onClick, accent)
	local b = CreateFrame('Button', nil, parent)
	b:SetSize(w, h or 24)
	S.Box(b, C.panel, accent and { C.gold[1] * 0.6, C.gold[2] * 0.6, C.gold[3] * 0.6, 1 } or C.border)
	b.label = S.Text(b, 12, accent and C.gold or C.text, 'CENTER')
	b.label:SetPoint('CENTER', 0, 0)
	b.label:SetWidth(math.max(1, w - 12))
	b.label:SetWordWrap(false)
	b:SetScript('OnSizeChanged', function(self, bw) if bw and bw > 12 then self.label:SetWidth(bw - 12) end end)
	b.SetText = function(self, s) self.label:SetText(s) end
	b.GetText = function(self) return self.label:GetText() end
	b:SetText(text)
	local function rest(self)
		if self.warn and self:IsEnabled() then return S.Box(self, { 0.32, 0.07, 0.07, 1 }, C.red) end
		S.Box(self, C.panel, accent and { C.gold[1] * 0.6, C.gold[2] * 0.6, C.gold[3] * 0.6, 1 } or C.border)
	end
	local function ink(self)
		local c = not self:IsEnabled() and C.muted or (self.warn and { 1, 0.82, 0.82 }) or (accent and C.gold) or C.text
		self.label:SetTextColor(c[1], c[2], c[3])
	end
	b.Warn = function(self, on)
		on = on and true or false
		if self.warn == on then return end
		self.warn = on
		rest(self); ink(self)
	end
	b:SetScript('OnEnter', function(self) if self:IsEnabled() then S.Box(self, self.warn and { 0.45, 0.1, 0.1, 1 } or C.hover, self.warn and C.red or C.gold) end end)
	b:SetScript('OnLeave', rest)
	b:SetScript('OnDisable', function(self) rest(self); ink(self) end)
	b:SetScript('OnEnable', function(self) rest(self); ink(self) end)
	if onClick then b:SetScript('OnClick', onClick) end
	return b
end

function S.Bar(parent, w, h)
	local bar = CreateFrame('StatusBar', nil, parent)
	bar:SetSize(w, h)
	bar:SetStatusBarTexture(WHITE)
	bar:SetStatusBarColor(C.green[1], C.green[2], C.green[3])
	S.Box(bar, { 0.16, 0.16, 0.17, 1 }, C.border)
	return bar
end

function S.Slider(parent, w)
	local s = CreateFrame('Slider', nil, parent)
	s:SetOrientation('HORIZONTAL')
	s:SetSize(w, 16)
	local track = s:CreateTexture(nil, 'BACKGROUND')
	track:SetTexture(WHITE); track:SetVertexColor(0.25, 0.25, 0.27, 1)
	track:SetPoint('LEFT'); track:SetPoint('RIGHT'); track:SetHeight(3)
	local th = s:CreateTexture(nil, 'OVERLAY')
	th:SetColorTexture(C.gold[1], C.gold[2], C.gold[3], 1)
	th:SetSize(10, 16)
	s:SetThumbTexture(th)
	return s
end

function S.Heading(parent, text)
	local t = S.Text(parent, 11, C.muted)
	t:SetText(text:upper())
	return t
end
