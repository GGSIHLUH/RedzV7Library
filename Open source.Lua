--[[
	ASTA LIBRARY v1  (gaya redz Hub)
	- Kecil & rapi | warna merah campur putih + kilatan cahaya
	- Tombol buka tutup = ikon kecil yang bisa digeser
	- Category di sidebar, banner iklan di dalam UI, semua ikon Lucide (https://lucide.dev/icons/)
	- Element: Toggle, Button, Slider, Dropdown (single / multi), Textbox, Keybind, ColorPicker, Finder, Label, Paragraph, Section, Divider

	Pakai:
		local Asta = loadstring(game:HttpGet("LINK_RAW_LIBRARY_INI"))()
		local Win  = Asta:CreateWindow({ Title = "Asta Hub", Game = "Blox Fruits" })
		Win:CreateCategory("Main")
		local Tab = Win:CreateTab({ Title = "Farm", Icon = "swords" })
		Tab:CreateToggle({ Title = "Auto Farm", Description = "Farm otomatis", Callback = print })
]]

local env = (getgenv and getgenv()) or _G
if type(env.__AstaLibCleanup) == "function" then pcall(env.__AstaLibCleanup) end

local function svc(n)
	local s = game:GetService(n)
	if cloneref then
		local ok, c = pcall(cloneref, s)
		if ok and c then return c end
	end
	return s
end
local Players = svc("Players")
local TweenService = svc("TweenService")
local UIS = svc("UserInputService")
local RunService = svc("RunService")
local HttpService = svc("HttpService")
local LP = Players.LocalPlayer

local V2, UD, C3 = Vector2.new, UDim2.new, Color3.fromRGB
local WHITE, BLACK = C3(255, 255, 255), C3(0, 0, 0)

-- ============================================================ ASSET BAWAAN
local ASSET_ICON = "rbxassetid://95111391861836"     -- icon AstaRaids
local ASSET_BANNER = "rbxassetid://105871043783269"  -- banner iklan di dalam UI
local ASSET_UNDER = "rbxassetid://78710519295074"    -- gambar di bawah teks Hub

-- ============================================================ WARNA (merah campur putih)
local T = {
	bg = C3(26, 9, 11), side = C3(19, 7, 9), row = C3(40, 15, 18), row2 = C3(54, 20, 24), stroke = C3(98, 34, 40),
	text = C3(255, 243, 243), sub = C3(206, 150, 155),
	a1 = C3(236, 36, 52), a2 = C3(255, 118, 124), a3 = C3(255, 228, 228),
	good = C3(120, 235, 150), warn = C3(255, 205, 90),
}
local function accentSeq(rot)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, T.a1), ColorSequenceKeypoint.new(0.55, T.a2), ColorSequenceKeypoint.new(1, T.a3),
	})
end

local Library = { Version = "1.0.0", Flags = {}, Windows = {} }
local Conns = {}

-- ============================================================ UTIL
local function new(class, props, parent)
	local o = Instance.new(class)
	if props then
		for k, v in pairs(props) do o[k] = v end
	end
	if parent then o.Parent = parent end
	return o
end
local function tw(o, t, props, style, dir)
	local x = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	x:Play()
	return x
end
local function corner(o, r)
	return new("UICorner", { CornerRadius = (r == "full") and UDim.new(1, 0) or UDim.new(0, r) }, o)
end
local function stroke(o, col, th, tr)
	return new("UIStroke", { Color = col or T.stroke, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function grad(o, rot)
	return new("UIGradient", { Color = accentSeq(), Rotation = rot or 0 }, o)
end
local function pad(o, l, t, r, b)
	return new("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b) }, o)
end
local function vlist(o, gap)
	return new("UIListLayout", { Padding = UDim.new(0, gap or 0), SortOrder = Enum.SortOrder.LayoutOrder }, o)
end
local function text(parent, p)
	local d = {
		BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = T.text,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, BorderSizePixel = 0,
	}
	for k, v in pairs(p) do d[k] = v end
	return new("TextLabel", d, parent)
end
local function bind(sig, fn)
	local c = sig:Connect(fn)
	Conns[#Conns + 1] = c
	return c
end
local function rndName(n)
	local s = {}
	for i = 1, n do s[i] = string.char(math.random(97, 122)) end
	return table.concat(s)
end
local function asset(v)
	if v == nil or v == "" then return ASSET_ICON end
	if type(v) == "number" or tostring(v):match("^%d+$") then return "rbxassetid://" .. tostring(v) end
	return tostring(v)
end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
local function viewport()
	local cam = workspace.CurrentCamera
	return cam and cam.ViewportSize or V2(1280, 720)
end
local function fmtNum(v, inc)
	if inc >= 1 then return tostring(math.floor(v + 0.5)) end
	local d = math.max(0, -math.floor(math.log(inc, 10) + 1e-9))
	return string.format("%." .. d .. "f", v)
end
local function makeDrag(handle, target, onTap)
	local dragging, moved, sm, sp = false, false, nil, nil
	handle.InputBegan:Connect(function(i)
		if isPress(i) then
			dragging, moved, sm, sp = true, false, i.Position, target.Position
		end
	end)
	bind(UIS.InputChanged, function(i)
		if dragging and isMove(i) then
			local d = i.Position - sm
			if d.Magnitude > 5 then moved = true end
			if moved then target.Position = UD(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y) end
		end
	end)
	bind(UIS.InputEnded, function(i)
		if dragging and isPress(i) then
			dragging = false
			if not moved and onTap then onTap() end
		end
	end)
end
local function guiParent()
	local ok, p = pcall(function() return (gethui and gethui()) or game:GetService("CoreGui") end)
	if ok and p then return p end
	return LP:WaitForChild("PlayerGui")
end

-- ============================================================ IKON LUCIDE
local IconLib, IconTried = nil, false
local PendingIcons = {}
local GLYPH = { x = "×", minus = "–", ["chevron-down"] = "▾", check = "✓", search = "⌕", home = "⌂", settings = "⚙" }
local function lucideData(name)
	if not IconLib then return nil end
	local tries = {
		function() return IconLib.Icon(name) end,
		function() return IconLib.Icon("lucide:" .. name) end,
		function() return IconLib.Icon(name, "lucide") end,
		function() return IconLib.GetIcon and IconLib.GetIcon(name) end,
	}
	for _, f in ipairs(tries) do
		local ok, r = pcall(f)
		if ok and r then
			if type(r) == "table" then
				local img = r[1] or r.Image or r.Asset or r.AssetId
				local rect = type(r[2]) == "table" and r[2] or r
				local pos = rect.ImageRectPosition or rect.ImageRectOffset or rect.Position
				local sz = rect.ImageRectSize or rect.Size
				if img then return { Image = img, Pos = pos, Size = sz } end
			elseif type(r) == "string" then
				return { Image = r }
			end
		end
	end
	return nil
end
task.spawn(function()
	local sources = {
		"https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua",
		"https://raw.githubusercontent.com/Footagesus/Icons/main/Main.lua",
	}
	for _, url in ipairs(sources) do
		local ok, lib = pcall(function() return loadstring(game:HttpGet(url))() end)
		if ok and type(lib) == "table" then
			IconLib = lib
			pcall(function() if lib.SetIconsType then lib.SetIconsType("lucide") end end)
			break
		end
	end
	IconTried = true
	local p = PendingIcons
	PendingIcons = {}
	for _, f in ipairs(p) do pcall(f) end
end)
-- ikon Lucide: name = "home" | "lucide:home" | "rbxassetid://123"
local function makeIcon(parent, name, px, color)
	local holder = new("Frame", { Size = UD(0, px, 0, px), BackgroundTransparency = 1 }, parent)
	local raw = tostring(name or "")
	local nm = raw:gsub("^lucide:", "")
	local img = new("ImageLabel", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false, ImageColor3 = color or T.text }, holder)
	local txt = new("TextLabel", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, Text = GLYPH[nm] or "•", Font = Enum.Font.GothamBold, TextSize = math.floor(px * 0.85), TextColor3 = color or T.text }, holder)
	local function try()
		if raw:match("^rbxasset") or raw:match("^%d+$") then
			img.Image = asset(raw)
			img.Visible = true
			txt.Visible = false
			return true
		end
		local d = lucideData(nm)
		if d then
			img.Image = asset(d.Image)
			if d.Pos then img.ImageRectOffset = d.Pos end
			if d.Size then img.ImageRectSize = d.Size end
			img.Visible = true
			txt.Visible = false
			return true
		end
		return false
	end
	if raw ~= "" and not try() and not IconTried then PendingIcons[#PendingIcons + 1] = try end
	local function setColor(c)
		img.ImageColor3 = c
		txt.TextColor3 = c
	end
	return holder, setColor
end

-- ============================================================ ROOT / POPUP / NOTIFIKASI
local Root, Overlay, NotifyHolder
local function getRoot()
	if Root and Root.Parent then return Root end
	Root = new("ScreenGui", { Name = rndName(12), ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(Root) end end)
	Root.Parent = guiParent()
	Overlay = new("Frame", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 50 }, Root)
	NotifyHolder = new("Frame", { AnchorPoint = V2(1, 1), Position = UD(1, -10, 1, -10), Size = UD(0, 210, 1, -20), BackgroundTransparency = 1, ZIndex = 60 }, Root)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Bottom }, NotifyHolder)
	return Root
end
local Popup
local function closePopup()
	if not Popup then return end
	local p = Popup
	Popup = nil
	if p.onClose then pcall(p.onClose) end
	pcall(function() p.blocker:Destroy() end)
	pcall(function() p.menu:Destroy() end)
end
local function showPopup(menu, onClose)
	closePopup()
	getRoot()
	local blocker = new("TextButton", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, Overlay)
	menu.Parent = Overlay
	Popup = { blocker = blocker, menu = menu, onClose = onClose }
	blocker.MouseButton1Down:Connect(closePopup)
end
local function placeMenu(menu, anchor, w, h)
	local vp = viewport()
	local ap, as = anchor.AbsolutePosition, anchor.AbsoluteSize
	local x = math.clamp(ap.X + as.X - w, 4, math.max(4, vp.X - w - 4))
	local y = ap.Y + as.Y + 4
	if y + h > vp.Y - 4 then y = math.max(4, ap.Y - h - 4) end
	menu.Position = UD(0, x, 0, y)
end
local function menuFrame(w, h)
	local m = new("Frame", { Size = UD(0, w, 0, h), BackgroundColor3 = T.row2, BorderSizePixel = 0, ClipsDescendants = true })
	corner(m, 8)
	stroke(m, T.a1, 1, 0.3)
	return m
end
local NList = {}
local function notify(o)
	getRoot()
	o = o or {}
	local dur = tonumber(o.Duration) or 4
	for i = #NList, 1, -1 do
		if #NList >= 3 then
			pcall(function() NList[i]:Destroy() end)
			table.remove(NList, i)
		end
	end
	local wrap = new("Frame", { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, NotifyHolder)
	local card = new("CanvasGroup", { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UD(0, 230, 0, 0), BackgroundColor3 = T.row2, BorderSizePixel = 0, GroupTransparency = 1 }, wrap)
	corner(card, 8)
	stroke(card, T.a1, 1, 0.2)
	new("Frame", { Size = UD(0, 3, 1, 0), BackgroundColor3 = T.a1, BorderSizePixel = 0 }, card)
	local body = new("Frame", { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, card)
	pad(body, 12, 7, 8, 8)
	vlist(body, 2)
	text(body, { Size = UD(1, 0, 0, 13), Text = tostring(o.Title or "Asta"), Font = Enum.Font.GothamBold, TextSize = 11, LayoutOrder = 1 })
	local d = o.Description or o.Content
	if d and d ~= "" then
		text(body, { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = tostring(d), Font = Enum.Font.Gotham, TextSize = 9, TextWrapped = true, TextColor3 = T.sub, LayoutOrder = 2 })
	end
	NList[#NList + 1] = wrap
	tw(card, 0.4, { Position = UD(0, 0, 0, 0), GroupTransparency = 0 }, Enum.EasingStyle.Back)
	task.delay(dur, function()
		if not card.Parent then return end
		tw(card, 0.3, { Position = UD(0, 230, 0, 0), GroupTransparency = 1 })
		task.wait(0.32)
		pcall(function() wrap:Destroy() end)
		for i, n in ipairs(NList) do
			if n == wrap then
				table.remove(NList, i)
				break
			end
		end
	end)
end

-- ============================================================ ELEMEN
local Elem = {}
Elem.__index = Elem
function Elem:_changed(silent)
	if self.Flag then self.win.Flags[self.Flag] = self.Value end
	if not silent then pcall(self.Callback, self.Value) end
end
function Elem:Get() return self.Value end
function Elem:SetTitle(t) self.Title = tostring(t) self.TitleLbl.Text = self.Title end
function Elem:SetDescription(t) if self.DescLbl then self.DescLbl.Text = tostring(t) end end
Elem.SetDesc = Elem.SetDescription
function Elem:SetVisible(v) self.Card.Visible = v and true or false end
function Elem:Destroy() pcall(function() self.Card:Destroy() end) end

local Tab = {}
Tab.__index = Tab

-- baris elemen: [judul + penjelasan kecil] .... [kontrol di pinggir]
function Tab:_row(kind, o, ctrlW)
	o = o or {}
	local win = self.win
	local el = setmetatable({
		Type = kind, Title = tostring(o.Title or o.Name or kind), Callback = o.Callback or function() end,
		Flag = o.Flag or ((self.name or "tab") .. "_" .. tostring(o.Title or o.Name or kind)), win = win, tab = self,
	}, Elem)
	self._n = self._n + 1
	local row = new("Frame", { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.row, BackgroundTransparency = 0.05, BorderSizePixel = 0, LayoutOrder = self._n }, self.page)
	corner(row, 7)
	local st = stroke(row, T.stroke, 1, 0.1)
	pad(row, 9, 7, 9, 7)
	vlist(row, 6)
	row.MouseEnter:Connect(function() tw(row, 0.2, { BackgroundColor3 = T.row2 }) tw(st, 0.2, { Color = T.a1, Transparency = 0.45 }) end)
	row.MouseLeave:Connect(function() tw(row, 0.25, { BackgroundColor3 = T.row }) tw(st, 0.25, { Color = T.stroke, Transparency = 0.1 }) end)
	local top = new("Frame", { Size = UD(1, 0, 0, 20), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1 }, row)
	local ix = 0
	if o.Icon then
		local ic = makeIcon(top, o.Icon, 13, T.a2)
		ic.Position = UD(0, 0, 0, 3)
		ix = 19
	end
	local info = new("Frame", { Position = UD(0, ix, 0, 0), Size = UD(1, -(ix + ctrlW + 8), 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, top)
	vlist(info, 1)
	el.TitleLbl = text(info, { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = el.Title, Font = Enum.Font.GothamBold, TextSize = 10, TextWrapped = true, LayoutOrder = 1 })
	local desc = o.Description or o.Desc
	if desc and desc ~= "" then
		el.DescLbl = text(info, { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = tostring(desc), Font = Enum.Font.Gotham, TextSize = 8, TextWrapped = true, TextColor3 = T.sub, LayoutOrder = 2 })
	end
	el.Ctrl = new("Frame", { AnchorPoint = V2(1, 0.5), Position = UD(1, 0, 0.5, 0), Size = UD(0, ctrlW, 0, 20), BackgroundTransparency = 1 }, top)
	el.Card, el.Top = row, top
	el.Search = (el.Title .. " " .. tostring(desc or "")):lower()
	win.Elements[el.Flag] = el
	self.items[#self.items + 1] = el
	return el
end
local function hit(el)
	return new("TextButton", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 3 }, el.Top)
end

function Tab:CreateToggle(o)
	o = o or {}
	local el = self:_row("Toggle", o, 34)
	local sw = new("Frame", { AnchorPoint = V2(1, 0.5), Position = UD(1, 0, 0.5, 0), Size = UD(0, 32, 0, 17), BackgroundColor3 = WHITE, BackgroundTransparency = 0.88, BorderSizePixel = 0 }, el.Ctrl)
	corner(sw, "full")
	local ss = stroke(sw, T.stroke, 1.1, 0)
	grad(sw, 0)
	local knob = new("Frame", { AnchorPoint = V2(0, 0.5), Position = UD(0, 3, 0.5, 0), Size = UD(0, 11, 0, 11), BackgroundColor3 = T.sub, BorderSizePixel = 0 }, sw)
	corner(knob, "full")
	local function paint(on, instant)
		local a = { BackgroundTransparency = on and 0 or 0.88 }
		local b = { Position = on and UD(0, 18, 0.5, 0) or UD(0, 3, 0.5, 0), BackgroundColor3 = on and WHITE or T.sub }
		if instant then
			sw.BackgroundTransparency = a.BackgroundTransparency
			knob.Position = b.Position
			knob.BackgroundColor3 = b.BackgroundColor3
		else
			tw(sw, 0.25, a)
			tw(knob, 0.28, b, Enum.EasingStyle.Back)
		end
		ss.Transparency = on and 1 or 0
	end
	function el:Set(v, silent)
		self.Value = v and true or false
		paint(self.Value)
		self:_changed(silent)
	end
	hit(el).Activated:Connect(function() el:Set(not el.Value) end)
	el.Value = (o.Default or o.Value) and true or false
	paint(el.Value, true)
	el:_changed(true)
	return el
end

function Tab:CreateButton(o)
	o = o or {}
	local label = tostring(o.ButtonText or o.Text or "Run")
	local w = math.clamp(#label * 6 + 20, 44, 90)
	local el = self:_row("Button", o, w)
	local b = new("Frame", { AnchorPoint = V2(1, 0.5), Position = UD(1, 0, 0.5, 0), Size = UD(0, w, 0, 20), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, el.Ctrl)
	corner(b, 6)
	grad(b, 15)
	text(b, { Size = UD(1, 0, 1, 0), Text = label, Font = Enum.Font.GothamBold, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = T.bg })
	local sc = new("UIScale", {}, b)
	local h = hit(el)
	h.MouseEnter:Connect(function() tw(sc, 0.2, { Scale = 1.06 }, Enum.EasingStyle.Back) end)
	h.MouseLeave:Connect(function() tw(sc, 0.2, { Scale = 1 }) end)
	h.Activated:Connect(function()
		tw(sc, 0.07, { Scale = 0.92 })
		task.delay(0.08, function() tw(sc, 0.3, { Scale = 1 }, Enum.EasingStyle.Back) end)
		pcall(el.Callback)
	end)
	return el
end

function Tab:CreateSlider(o)
	o = o or {}
	local el = self:_row("Slider", o, 44)
	el.Min, el.Max, el.Inc = o.Min or 0, o.Max or 100, o.Increment or o.Step or 1
	local suffix = o.Suffix or ""
	local val = text(el.Ctrl, { Size = UD(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = T.a2 })
	local rowf = new("Frame", { Size = UD(1, 0, 0, 12), BackgroundTransparency = 1, LayoutOrder = 2 }, el.Card)
	local bar = new("Frame", { AnchorPoint = V2(0, 0.5), Position = UD(0, 0, 0.5, 0), Size = UD(1, 0, 0, 4), BackgroundColor3 = WHITE, BackgroundTransparency = 0.86, BorderSizePixel = 0 }, rowf)
	corner(bar, 2)
	local fill = new("Frame", { Size = UD(0, 0, 1, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, bar)
	corner(fill, 2)
	grad(fill, 0)
	local knob = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UD(0, 0, 0.5, 0), Size = UD(0, 11, 0, 11), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, bar)
	corner(knob, "full")
	stroke(knob, T.a1, 2, 0)
	local hb = new("TextButton", { Position = UD(0, 0, 0.5, -10), Size = UD(1, 0, 0, 20), BackgroundTransparency = 1, Text = "" }, bar)
	local dragging = false
	local function upd(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
		el:Set(el.Min + (el.Max - el.Min) * a)
	end
	hb.InputBegan:Connect(function(i) if isPress(i) then dragging = true tw(knob, 0.12, { Size = UD(0, 14, 0, 14) }) upd(i.Position.X) end end)
	bind(UIS.InputChanged, function(i) if dragging and isMove(i) then upd(i.Position.X) end end)
	bind(UIS.InputEnded, function(i) if isPress(i) and dragging then dragging = false tw(knob, 0.18, { Size = UD(0, 11, 0, 11) }) end end)
	function el:Set(v, silent)
		v = tonumber(v) or self.Min
		v = math.clamp(math.floor((v - self.Min) / self.Inc + 0.5) * self.Inc + self.Min, self.Min, self.Max)
		if self.Inc < 1 then v = tonumber(fmtNum(v, self.Inc)) end
		self.Value = v
		local a = (self.Max > self.Min) and (v - self.Min) / (self.Max - self.Min) or 0
		tw(fill, 0.08, { Size = UD(a, 0, 1, 0) }, Enum.EasingStyle.Linear)
		tw(knob, 0.08, { Position = UD(a, 0, 0.5, 0) }, Enum.EasingStyle.Linear)
		val.Text = fmtNum(v, self.Inc) .. suffix
		self:_changed(silent)
	end
	el:Set(o.Default or o.Value or el.Min, true)
	return el
end

function Tab:CreateDropdown(o)
	o = o or {}
	local multi = o.Multi or o.Multiple
	local el = self:_row(multi and "MultiDropdown" or "Dropdown", o, 104)
	el.Options = o.Options or o.Values or {}
	local btn = new("TextButton", { AnchorPoint = V2(1, 0.5), Position = UD(1, 0, 0.5, 0), Size = UD(1, 0, 0, 22), BackgroundColor3 = WHITE, BackgroundTransparency = 0.92, Text = "", AutoButtonColor = false, BorderSizePixel = 0 }, el.Ctrl)
	corner(btn, 6)
	stroke(btn, T.stroke, 1, 0)
	local lbl = text(btn, { Position = UD(0, 7, 0, 0), Size = UD(1, -24, 1, 0), TextSize = 9, TextTruncate = Enum.TextTruncate.AtEnd })
	local arrow = makeIcon(btn, "chevron-down", 11, T.a2)
	arrow.AnchorPoint = V2(1, 0.5)
	arrow.Position = UD(1, -6, 0.5, 0)
	local function display()
		if multi then
			lbl.Text = (#el.Value == 0) and "None" or table.concat(el.Value, ", ")
			lbl.TextTransparency = (#el.Value == 0) and 0.4 or 0
		else
			lbl.Text = el.Value ~= nil and tostring(el.Value) or "None"
			lbl.TextTransparency = el.Value == nil and 0.4 or 0
		end
	end
	local function has(name)
		if multi then
			for _, v in ipairs(el.Value) do
				if v == name then return true end
			end
			return false
		end
		return el.Value == name
	end
	function el:Set(v, silent)
		if multi then
			local set, out = {}, {}
			if type(v) == "table" then
				for _, x in ipairs(v) do set[x] = true end
			elseif v ~= nil then
				set[v] = true
			end
			for _, n in ipairs(self.Options) do
				if set[n] then out[#out + 1] = n end
			end
			self.Value = out
		else
			self.Value = v
		end
		display()
		self:_changed(silent)
	end
	function el:SetOptions(list, keep)
		self.Options = list or {}
		if not keep then self:Set(multi and {} or nil, true) end
	end
	el.Refresh = el.SetOptions
	btn.Activated:Connect(function()
		local opts = el.Options
		local n = #opts
		local w = math.max(btn.AbsoluteSize.X, 110)
		local h = math.min(math.max(n, 1), 6) * 24 + 8
		local menu = menuFrame(w, 0)
		placeMenu(menu, btn, w, h)
		local sc = new("ScrollingFrame", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = T.a1, CanvasSize = UD(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y }, menu)
		pad(sc, 4, 4, 4, 4)
		vlist(sc, 2)
		local marks = {}
		local function refresh()
			for name, m in pairs(marks) do
				local on = has(name)
				m.chk.Visible = on
				m.fill.BackgroundTransparency = on and 0.75 or 1
			end
		end
		if n == 0 then text(sc, { Size = UD(1, 0, 0, 22), Text = "Kosong", TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 0.4 }) end
		for i, name in ipairs(opts) do
			local it = new("TextButton", { Size = UD(1, 0, 0, 22), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = i, BorderSizePixel = 0 }, sc)
			local fill = new("Frame", { Size = UD(1, 0, 1, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0 }, it)
			corner(fill, 6)
			grad(fill, 0)
			text(it, { Position = UD(0, 8, 0, 0), Size = UD(1, -26, 1, 0), Text = tostring(name), TextSize = 9, TextTruncate = Enum.TextTruncate.AtEnd })
			local chk = makeIcon(it, "check", 11, T.a3)
			chk.AnchorPoint = V2(1, 0.5)
			chk.Position = UD(1, -6, 0.5, 0)
			chk.Visible = false
			marks[name] = { fill = fill, chk = chk }
			it.MouseEnter:Connect(function() if not has(name) then tw(fill, 0.12, { BackgroundTransparency = 0.9 }) end end)
			it.MouseLeave:Connect(function() if not has(name) then tw(fill, 0.18, { BackgroundTransparency = 1 }) end end)
			it.Activated:Connect(function()
				if multi then
					local cur, found = {}, false
					for _, v in ipairs(el.Value) do
						if v == name then found = true else cur[#cur + 1] = v end
					end
					if not found then cur[#cur + 1] = name end
					el:Set(cur)
					refresh()
				else
					el:Set(name)
					closePopup()
				end
			end)
		end
		refresh()
		showPopup(menu)
		menu.Size = UD(0, w, 0, 0)
		tw(menu, 0.25, { Size = UD(0, w, 0, h) })
		tw(arrow, 0.22, { Rotation = 180 })
		Popup.onClose = function() tw(arrow, 0.22, { Rotation = 0 }) end
	end)
	if multi then
		el.Value = {}
		el:Set(o.Default or o.Value or {}, true)
	else
		el.Value = nil
		el:Set(o.Default or o.Value, true)
	end
	return el
end
function Tab:CreateMultiDropdown(o)
	o = o or {}
	o.Multi = true
	return self:CreateDropdown(o)
end

function Tab:CreateTextbox(o)
	o = o or {}
	local el = self:_row("Input", o, 110)
	local f = new("Frame", { AnchorPoint = V2(1, 0.5), Position = UD(1, 0, 0.5, 0), Size = UD(1, 0, 0, 22), BackgroundColor3 = WHITE, BackgroundTransparency = 0.92, BorderSizePixel = 0 }, el.Ctrl)
	corner(f, 6)
	local st = stroke(f, T.stroke, 1, 0)
	local box = new("TextBox", {
		Position = UD(0, 7, 0, 0), Size = UD(1, -14, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = o.Placeholder or "Ketik...",
		PlaceholderColor3 = T.sub, TextColor3 = T.text, Font = Enum.Font.GothamMedium, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd,
	}, f)
	box.Focused:Connect(function() tw(st, 0.2, { Color = T.a2 }) end)
	function el:Set(v, silent)
		v = tostring(v or "")
		if o.Numeric then v = v:gsub("[^%d%.%-]", "") end
		self.Value = v
		box.Text = v
		self:_changed(silent)
	end
	box.FocusLost:Connect(function()
		tw(st, 0.25, { Color = T.stroke })
		el:Set(box.Text)
	end)
	el.Value = ""
	el:Set(o.Default or o.Value or "", true)
	return el
end
Tab.CreateInput = Tab.CreateTextbox

function Tab:CreateKeybind(o)
	o = o or {}
	local el = self:_row("Keybind", o, 54)
	local b = new("TextButton", { AnchorPoint = V2(1, 0.5), Position = UD(1, 0, 0.5, 0), Size = UD(1, 0, 0, 22), BackgroundColor3 = WHITE, BackgroundTransparency = 0.92, Text = "", Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = T.text, AutoButtonColor = false, BorderSizePixel = 0 }, el.Ctrl)
	corner(b, 6)
	stroke(b, T.stroke, 1, 0)
	el.Listening = false
	function el:Set(k, silent)
		if type(k) == "string" then k = Enum.KeyCode[k] end
		self.Value = k
		b.Text = k and k.Name or "None"
		self:_changed(true)
		if not silent and self.OnChanged then pcall(self.OnChanged, k) end
	end
	b.Activated:Connect(function()
		el.Listening = true
		b.Text = "..."
	end)
	el.Value = nil
	el:Set(o.Default or o.Value, true)
	self.win.keybinds[#self.win.keybinds + 1] = el
	return el
end

function Tab:CreateColorPicker(o)
	o = o or {}
	local el = self:_row("Colorpicker", o, 36)
	local sw = new("TextButton", { AnchorPoint = V2(1, 0.5), Position = UD(1, 0, 0.5, 0), Size = UD(0, 36, 0, 18), BackgroundColor3 = o.Default or WHITE, Text = "", AutoButtonColor = false, BorderSizePixel = 0 }, el.Ctrl)
	corner(sw, 6)
	stroke(sw, T.stroke, 1.2, 0)
	function el:Set(c, silent)
		if type(c) == "table" then c = C3(c[1] or 255, c[2] or 255, c[3] or 255) end
		self.Value = c
		sw.BackgroundColor3 = c
		self:_changed(silent)
	end
	sw.Activated:Connect(function()
		local w, h = 150, 124
		local menu = menuFrame(w, h)
		menu.ClipsDescendants = false
		placeMenu(menu, sw, w, h)
		local hh, ss, vv = el.Value:ToHSV()
		local sv = new("Frame", { Position = UD(0, 10, 0, 10), Size = UD(0, 130, 0, 76), BackgroundColor3 = Color3.fromHSV(hh, 1, 1), BorderSizePixel = 0, ClipsDescendants = true }, menu)
		corner(sv, 7)
		local wf = new("Frame", { Size = UD(1, 0, 1, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, sv)
		new("UIGradient", { Transparency = NumberSequence.new(0, 1) }, wf)
		local bf = new("Frame", { Size = UD(1, 0, 1, 0), BackgroundColor3 = BLACK, BorderSizePixel = 0 }, sv)
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, bf)
		local cur = new("Frame", { AnchorPoint = V2(0.5, 0.5), Size = UD(0, 10, 0, 10), BackgroundTransparency = 1, BorderSizePixel = 0 }, sv)
		corner(cur, "full")
		new("UIStroke", { Color = WHITE, Thickness = 2 }, cur)
		local hue = new("Frame", { Position = UD(0, 10, 0, 96), Size = UD(0, 130, 0, 10), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, menu)
		corner(hue, 5)
		local keys = {}
		for i = 0, 6 do keys[#keys + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)) end
		new("UIGradient", { Color = ColorSequence.new(keys) }, hue)
		local hk = new("Frame", { AnchorPoint = V2(0.5, 0.5), Size = UD(0, 5, 0, 14), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, hue)
		corner(hk, 2)
		local mode
		local function upd(pos)
			if mode == "sv" then
				ss = math.clamp((pos.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
				vv = 1 - math.clamp((pos.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
			elseif mode == "h" then
				hh = math.clamp((pos.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 1)
			else
				return
			end
			sv.BackgroundColor3 = Color3.fromHSV(hh, 1, 1)
			cur.Position = UD(ss, 0, 1 - vv, 0)
			hk.Position = UD(hh, 0, 0.5, 0)
			el:Set(Color3.fromHSV(hh, ss, vv))
		end
		local b1 = new("TextButton", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 5 }, sv)
		local b2 = new("TextButton", { Size = UD(1, 0, 1, 10), Position = UD(0, 0, 0, -5), BackgroundTransparency = 1, Text = "", ZIndex = 5 }, hue)
		b1.InputBegan:Connect(function(i) if isPress(i) then mode = "sv" upd(i.Position) end end)
		b2.InputBegan:Connect(function(i) if isPress(i) then mode = "h" upd(i.Position) end end)
		local c1 = UIS.InputChanged:Connect(function(i) if mode and isMove(i) then upd(i.Position) end end)
		local c2 = UIS.InputEnded:Connect(function(i) if isPress(i) then mode = nil end end)
		showPopup(menu, function()
			c1:Disconnect()
			c2:Disconnect()
		end)
		cur.Position = UD(ss, 0, 1 - vv, 0)
		hk.Position = UD(hh, 0, 0.5, 0)
	end)
	el.Value = o.Default or WHITE
	sw.BackgroundColor3 = el.Value
	el:_changed(true)
	return el
end
Tab.CreateColorpicker = Tab.CreateColorPicker

-- Finder: kotak cari yang menyaring elemen di tab ini
function Tab:CreateFinder(o)
	o = o or {}
	self._n = self._n + 1
	local f = new("Frame", { Size = UD(1, 0, 0, 26), BackgroundColor3 = T.row, BorderSizePixel = 0, LayoutOrder = self._n }, self.page)
	corner(f, 7)
	local st = stroke(f, T.stroke, 1, 0)
	local ic = makeIcon(f, "search", 12, T.a2)
	ic.Position = UD(0, 8, 0.5, -6)
	local box = new("TextBox", {
		Position = UD(0, 26, 0, 0), Size = UD(1, -34, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = o.Placeholder or "Cari fitur...",
		PlaceholderColor3 = T.sub, TextColor3 = T.text, Font = Enum.Font.GothamMedium, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
	}, f)
	box.Focused:Connect(function() tw(st, 0.2, { Color = T.a2 }) end)
	box.FocusLost:Connect(function() tw(st, 0.25, { Color = T.stroke }) end)
	box:GetPropertyChangedSignal("Text"):Connect(function()
		local q = box.Text:lower()
		for _, el in ipairs(self.items) do
			if el.Card and el.Card.Parent then el.Card.Visible = (q == "") or (el.Search:find(q, 1, true) ~= nil) end
		end
	end)
	return { Frame = f, Box = box }
end

function Tab:CreateParagraph(o)
	o = o or {}
	local el = self:_row("Paragraph", o, 0)
	el.Ctrl.Visible = false
	return el
end
function Tab:CreateLabel(t)
	self._n = self._n + 1
	local txt = type(t) == "table" and (t.Text or t.Title) or t
	local l = text(self.page, { Size = UD(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = tostring(txt), TextWrapped = true, LayoutOrder = self._n, Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = T.sub })
	return { Set = function(_, v) l.Text = tostring(v) end, Destroy = function() l:Destroy() end }
end
function Tab:CreateDivider()
	self._n = self._n + 1
	local f = new("Frame", { Size = UD(1, 0, 0, 1), BackgroundColor3 = T.stroke, BorderSizePixel = 0, LayoutOrder = self._n }, self.page)
	return f
end
-- judul bagian di dalam tab (contoh: Farm, Sword)
function Tab:CreateSection(o)
	o = type(o) == "string" and { Title = o } or (o or {})
	self._n = self._n + 1
	local f = new("Frame", { Size = UD(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = self._n }, self.page)
	text(f, { Size = UD(1, 0, 1, 0), Position = UD(0, 2, 0, 2), Text = tostring(o.Title or "Section"), Font = Enum.Font.GothamBold, TextSize = 12 })
	local ln = new("Frame", { AnchorPoint = V2(0, 1), Position = UD(0, 0, 1, 0), Size = UD(1, 0, 0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, f)
	grad(ln, 0)
	return f
end

-- ============================================================ WINDOW
local Window = {}
Window.__index = Window

function Window:CreateCategory(name)
	self._cn = self._cn + 1
	local l = text(self.tabList, { Size = UD(1, 0, 0, 16), Text = string.upper(tostring(name)), Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = T.sub, LayoutOrder = self._cn })
	pad(l, 4, 4, 0, 0)
	return l
end

function Window:CreateTab(o)
	o = type(o) == "string" and { Title = o } or (o or {})
	self._cn = self._cn + 1
	local title = tostring(o.Title or o.Name or "Tab")
	local btn = new("TextButton", { Size = UD(1, 0, 0, 24), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = self._cn, BorderSizePixel = 0 }, self.tabList)
	local fill = new("Frame", { Size = UD(1, 0, 1, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0 }, btn)
	corner(fill, 7)
	grad(fill, 0)
	local ico, setIcon = makeIcon(btn, o.Icon or "circle", 13, T.sub)
	ico.Position = UD(0, 8, 0.5, -6)
	local lbl = text(btn, { Position = UD(0, 28, 0, 0), Size = UD(1, -32, 1, 0), Text = title, TextSize = 10, TextColor3 = T.sub, TextTruncate = Enum.TextTruncate.AtEnd })
	local page = new("ScrollingFrame", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = T.a1, CanvasSize = UD(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false }, self.pages)
	pad(page, 0, 0, 4, 6)
	vlist(page, 5)
	local tab = setmetatable({ win = self, name = title, page = page, items = {}, _n = 0, btn = btn, fill = fill, lbl = lbl, setIcon = setIcon }, Tab)
	table.insert(self.tabs, tab)
	btn.MouseEnter:Connect(function() if self.current ~= tab then tw(fill, 0.15, { BackgroundTransparency = 0.88 }) end end)
	btn.MouseLeave:Connect(function() if self.current ~= tab then tw(fill, 0.2, { BackgroundTransparency = 1 }) end end)
	btn.Activated:Connect(function() self:SelectTab(tab) end)
	if not self.current then self:SelectTab(tab, true) end
	return tab
end

function Window:SelectTab(tab, instant)
	closePopup()
	self.current = tab
	for _, t in ipairs(self.tabs) do
		local on = (t == tab)
		tw(t.fill, 0.22, { BackgroundTransparency = on and 0 or 1 })
		t.lbl.TextColor3 = on and T.bg or T.sub
		t.setIcon(on and T.bg or T.sub)
		if on then
			t.page.Visible = true
			if not instant then
				t.page.Position = UD(0, 12, 0, 0)
				tw(t.page, 0.3, { Position = UD(0, 0, 0, 0) })
			end
		else
			t.page.Visible = false
		end
	end
end

function Window:Notify(o) notify(o) end
function Window:Toggle(v)
	if v == nil then v = not self.open end
	self.open = v and true or false
	if self.open then
		self.holder.Visible = true
		self.scale.Scale = 0.88
		self.body.GroupTransparency = 1
		tw(self.scale, 0.35, { Scale = self.fit }, Enum.EasingStyle.Back)
		tw(self.body, 0.25, { GroupTransparency = 0 })
	else
		closePopup()
		tw(self.scale, 0.22, { Scale = self.fit * 0.9 })
		tw(self.body, 0.2, { GroupTransparency = 1 })
		task.delay(0.22, function()
			if not self.open and self.holder then self.holder.Visible = false end
		end)
	end
end
function Window:SetBanner(id, link)
	self.bannerImg.Image = asset(id)
	self.bannerLink = link
	self.banner.Visible = true
end
function Window:SaveConfig(name)
	name = name or "default"
	if not (writefile and makefolder) then return false end
	pcall(function() if not (isfolder and isfolder(self.folder)) then makefolder(self.folder) end end)
	local data = {}
	for k, v in pairs(self.Flags) do
		local tv = typeof(v)
		if tv == "boolean" or tv == "number" or tv == "string" then
			data[k] = v
		elseif tv == "Color3" then
			data[k] = { v.R * 255, v.G * 255, v.B * 255 }
		elseif tv == "table" then
			data[k] = v
		elseif tv == "EnumItem" then
			data[k] = v.Name
		end
	end
	return pcall(function() writefile(self.folder .. "/" .. name .. ".json", HttpService:JSONEncode(data)) end)
end
function Window:LoadConfig(name)
	name = name or "default"
	if not (isfile and readfile) then return false end
	local path = self.folder .. "/" .. name .. ".json"
	if not isfile(path) then return false end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
	if not ok or type(data) ~= "table" then return false end
	for k, v in pairs(data) do
		local el = self.Elements[k]
		if el and el.Set and el.Type ~= "Button" then pcall(function() el:Set(v) end) end
	end
	return true
end
function Window:Destroy()
	closePopup()
	for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end
	Conns = {}
	pcall(function() self.float:Destroy() end)
	pcall(function() self.holder:Destroy() end)
	if Root then pcall(function() Root:Destroy() end) Root = nil end
end

function Library:CreateWindow(o)
	o = o or {}
	getRoot()
	local title = tostring(o.Title or "Asta Hub")
	local game_ = tostring(o.Game or o.Subtitle or "")
	local W, H = 340, 210
	local win = setmetatable({
		Flags = Library.Flags, Elements = {}, tabs = {}, current = nil, _cn = 0, keybinds = {}, open = true, folder = o.Folder or "AstaHub",
	}, Window)
	Library.Windows[#Library.Windows + 1] = win

	-- holder + skala
	local holder = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UD(0.5, 0, 0.5, 0), Size = UD(0, W, 0, H), BackgroundTransparency = 1 }, Root)
	local scale = new("UIScale", { Scale = 1 }, holder)
	local function fit()
		local vp = viewport()
		return math.clamp(math.min((vp.X * 0.9) / W, (vp.Y * 0.8) / H), 0.55, 1.15)
	end
	win.fit = fit()
	scale.Scale = win.fit
	win.holder, win.scale = holder, scale
	if workspace.CurrentCamera then
		bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
			win.fit = fit()
			if win.open then scale.Scale = win.fit end
		end)
	end

	-- badan (CanvasGroup supaya bisa fade + kilatan terpotong rapi)
	local body = new("CanvasGroup", { Size = UD(1, 0, 1, 0), BackgroundColor3 = T.bg, BorderSizePixel = 0, GroupTransparency = 1 }, holder)
	corner(body, 10)
	win.body = body
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(C3(40, 12, 15), T.bg) }, body)
	local bs = stroke(body, WHITE, 1.4, 0)
	grad(bs, 25)

	-- top bar
	local top = new("Frame", { Size = UD(1, 0, 0, 34), BackgroundTransparency = 1, Active = true }, body)
	local logo = new("ImageLabel", { Position = UD(0, 9, 0, 6), Size = UD(0, 22, 0, 22), BackgroundTransparency = 1, Image = asset(o.Icon or ASSET_ICON), ScaleType = Enum.ScaleType.Fit }, top)
	corner(logo, 6)
	text(top, { Position = UD(0, 38, 0, 3), Size = UD(1, -110, 0, 15), Text = title .. (game_ ~= "" and (" : " .. game_) or ""), Font = Enum.Font.GothamBold, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd })
	local under = new("ImageLabel", { Position = UD(0, 38, 0, 19), Size = UD(0, 88, 0, 11), BackgroundTransparency = 1, Image = asset(o.UnderImage or ASSET_UNDER), ScaleType = Enum.ScaleType.Fit, ImageTransparency = 0 }, top)
	under.ImageColor3 = WHITE
	local function topBtn(iconName, x, hover)
		local b = new("TextButton", { AnchorPoint = V2(1, 0), Position = UD(1, x, 0, 8), Size = UD(0, 18, 0, 18), BackgroundColor3 = WHITE, BackgroundTransparency = 0.92, Text = "", AutoButtonColor = false, BorderSizePixel = 0 }, top)
		corner(b, 6)
		local ic, setC = makeIcon(b, iconName, 11, T.text)
		ic.Position = UD(0.5, -5.5, 0.5, -5.5)
		b.MouseEnter:Connect(function() tw(b, 0.15, { BackgroundTransparency = 0.7, BackgroundColor3 = hover }) end)
		b.MouseLeave:Connect(function() tw(b, 0.2, { BackgroundTransparency = 0.92, BackgroundColor3 = WHITE }) end)
		return b
	end
	local minB = topBtn("minus", -30, T.a2)
	local closeB = topBtn("x", -8, T.a1)
	minB.Activated:Connect(function() win:Toggle(false) end)
	closeB.Activated:Connect(function() win:Destroy() end)
	new("Frame", { Position = UD(0, 0, 1, -1), Size = UD(1, 0, 0, 1), BackgroundColor3 = T.stroke, BorderSizePixel = 0 }, top)
	local topLine = new("Frame", { Position = UD(0, 0, 1, -1), Size = UD(1, 0, 0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, top)
	grad(topLine, 0)

	-- sidebar
	local SW = 96
	local side = new("Frame", { Position = UD(0, 0, 0, 34), Size = UD(0, SW, 1, -34), BackgroundColor3 = T.side, BackgroundTransparency = 0.1, BorderSizePixel = 0 }, body)
	new("Frame", { Position = UD(1, -1, 0, 0), Size = UD(0, 1, 1, 0), BackgroundColor3 = T.stroke, BorderSizePixel = 0 }, side)
	win.tabList = new("ScrollingFrame", { Position = UD(0, 4, 0, 4), Size = UD(1, -8, 1, -8), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UD(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y }, side)
	vlist(win.tabList, 2)

	-- konten (banner iklan di atas, lalu halaman)
	local content = new("Frame", { Position = UD(0, SW + 6, 0, 40), Size = UD(1, -(SW + 10), 1, -46), BackgroundTransparency = 1, ClipsDescendants = true }, body)
	local banner = new("Frame", { Size = UD(1, -6, 0, 38), BackgroundColor3 = T.row, BorderSizePixel = 0, ClipsDescendants = true, Visible = o.Banner ~= false }, content)
	corner(banner, 8)
	local bimg = new("ImageLabel", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, Image = asset(o.Banner or ASSET_BANNER), ScaleType = Enum.ScaleType.Crop }, banner)
	local bst = stroke(banner, WHITE, 1, 0)
	grad(bst, 0)
	local adTag = text(banner, { Position = UD(0, 5, 0, 4), Size = UD(0, 22, 0, 11), BackgroundTransparency = 0.35, BackgroundColor3 = BLACK, Text = "AD", Font = Enum.Font.GothamBold, TextSize = 7, TextXAlignment = Enum.TextXAlignment.Center })
	adTag.BackgroundTransparency = 0.35
	corner(adTag, 4)
	local bclose = new("TextButton", { AnchorPoint = V2(1, 0), Position = UD(1, -4, 0, 4), Size = UD(0, 13, 0, 13), BackgroundColor3 = BLACK, BackgroundTransparency = 0.4, Text = "×", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.text, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 3 }, banner)
	corner(bclose, "full")
	local bhit = new("TextButton", { Size = UD(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 2 }, banner)
	bhit.Activated:Connect(function()
		if win.bannerLink then
			local f = setclipboard or toclipboard
			if f then pcall(f, win.bannerLink) end
			notify({ Title = "Link disalin", Description = tostring(win.bannerLink), Duration = 3 })
		end
	end)
	bclose.Activated:Connect(function()
		tw(banner, 0.25, { Size = UD(1, -6, 0, 0) })
		task.delay(0.26, function()
			banner.Visible = false
			win:_layout()
		end)
	end)
	win.banner, win.bannerImg, win.bannerLink = banner, bimg, o.BannerLink
	win.pages = new("Frame", { Position = UD(0, 0, 0, 44), Size = UD(1, 0, 1, -44), BackgroundTransparency = 1, ClipsDescendants = true }, content)
	function win:_layout()
		local y = banner.Visible and 44 or 0
		self.pages.Position = UD(0, 0, 0, y)
		self.pages.Size = UD(1, 0, 1, -y)
	end
	win:_layout()

	-- kilatan cahaya (menyapu diagonal secara berkala)
	local shine = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UD(0, -60, 0.5, 0), Size = UD(0, 46, 0, H * 1.6), BackgroundColor3 = WHITE, BackgroundTransparency = 0.8, BorderSizePixel = 0, Rotation = 18, ZIndex = 20 }, body)
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1) }) }, shine)
	local acc = 0
	bind(RunService.RenderStepped, function(dt)
		acc = acc + math.min(dt, 0.1)
		local cycle = 4.2
		local p = (acc % cycle) / 1.5
		if p <= 1 then
			shine.Visible = true
			shine.Position = UD(0, -60 + (W + 120) * p, 0.5, 0)
		else
			shine.Visible = false
		end
	end)

	-- geser jendela lewat top bar
	makeDrag(top, holder)

	-- ikon buka tutup (bisa digeser)
	local float = new("ImageButton", { Position = UD(0, 12, 0, 70), Size = UD(0, 38, 0, 38), BackgroundColor3 = T.bg, Image = asset(o.Icon or ASSET_ICON), ScaleType = Enum.ScaleType.Fit, AutoButtonColor = false, ZIndex = 70 }, Root)
	corner(float, 10)
	pad(float, 3, 3, 3, 3)
	local fs = stroke(float, WHITE, 1.6, 0)
	grad(fs, 45)
	local fsc = new("UIScale", {}, float)
	float.MouseEnter:Connect(function() tw(fsc, 0.2, { Scale = 1.08 }, Enum.EasingStyle.Back) end)
	float.MouseLeave:Connect(function() tw(fsc, 0.2, { Scale = 1 }) end)
	win.float = float
	makeDrag(float, float, function() win:Toggle() end)

	-- keybind global
	bind(UIS.InputBegan, function(i, gp)
		if gp then return end
		for _, el in ipairs(win.keybinds) do
			if el.Listening and i.UserInputType == Enum.UserInputType.Keyboard then
				el.Listening = false
				el:Set(i.KeyCode == Enum.KeyCode.Escape and nil or i.KeyCode)
				return
			end
		end
		for _, el in ipairs(win.keybinds) do
			if el.Value and i.KeyCode == el.Value then pcall(el.Callback, el.Value) end
		end
		if o.ToggleKey and i.KeyCode == o.ToggleKey then win:Toggle() end
	end)

	win:Toggle(true)
	return win
end

function Library:Notify(o) notify(o) end
function Library:Destroy()
	for _, w in ipairs(Library.Windows) do pcall(function() w:Destroy() end) end
	Library.Windows = {}
end
env.__AstaLibCleanup = function() Library:Destroy() end

return Library
