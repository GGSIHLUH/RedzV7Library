--[[
	MELOW | RED LIB  (UI library ukuran kecil ala redz Hub, tema merah-putih + kilatan cahaya)
	Aset  : Icon 95111391861836 | Banner iklan 105871043783269 | Gambar di bawah teks hub 78710519295074
	Icon  : Lucide (nama icon dari https://lucide.dev/icons/, mis. "sprout", "swords", "map-pin").
	        Icon di-load lewat loader Lucide (Config.IconSource). Kalau loader gagal, otomatis pakai simbol teks.
	Tombol buka/tutup: icon bulat melayang (bisa digeser) + tombol "-" di header + RightShift.
	Belum pernah dijalankan langsung di Roblox (tidak ada interpreter Lua di tempat aku bikin).

	API ringkas:
		local Lib = loadstring(game:HttpGet(URL))()
		local Win = Lib:CreateWindow{ Title="Asta Hub", Game="Blox Fruits", Size=UDim2.fromOffset(440,270), ToggleKey=Enum.KeyCode.RightShift,
		                              Banner="rbxassetid://105871043783269", BannerLink="https://..." }
		Win:AddCategory("Main")                       -- judul kategori di sidebar
		local Tab = Win:AddTab{ Title="Farm", Icon="sprout" }
		Tab:AddSection("Auto Farm")                   -- judul bagian di halaman
		Tab:AddToggle / AddButton / AddSlider / AddDropdown / AddInput / AddKeybind / AddColorPicker / AddLabel
		Win:Notify{ Title=, Content=, Duration= }   Win:Toggle()   Win:SelectTab(tab)   Win:Destroy()
		Win.Flags[nama] -> nilai terakhir elemen yang diberi Flag
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G

local Lib = {}
Lib.Version = "1.0.0"

-- ============================================================ CONFIG
Lib.Config = {
	Icon       = "rbxassetid://95111391861836",    -- icon AstaRaids (header + tombol melayang)
	Banner     = "rbxassetid://105871043783269",   -- banner iklan
	SubImage   = "rbxassetid://78710519295074",    -- gambar di bawah teks hub
	IconSource = "https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua", -- loader Lucide (belum terverifikasi, bisa kamu ganti)
}

local C = {
	Red     = Color3.fromRGB(226, 62, 72),
	RedDeep = Color3.fromRGB(190, 38, 52),
	Text    = Color3.fromRGB(84, 12, 22),
	Sub     = Color3.fromRGB(150, 74, 82),
	White   = Color3.new(1, 1, 1),
	Off     = Color3.fromRGB(214, 196, 198),
}

-- ============================================================ UTIL
local function new(class, props, parent)
	local o = Instance.new(class)
	if props then for k, v in pairs(props) do o[k] = v end end
	if parent then o.Parent = parent end
	return o
end
local function round(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function stroke(o, color, th, tr)
	return new("UIStroke", { Color = color or C.White, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function pad(o, t, r, b, l)
	return new("UIPadding", { PaddingTop = UDim.new(0, t or 0), PaddingRight = UDim.new(0, r or 0), PaddingBottom = UDim.new(0, b or 0), PaddingLeft = UDim.new(0, l or 0) }, o)
end
local function tw(o, props, t, style, dir)
	local x = TweenService:Create(o, TweenInfo.new(t or 0.18, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	x:Play()
	return x
end
local function safe(cb, ...)
	if type(cb) ~= "function" then return end
	local ok, err = pcall(cb, ...)
	if not ok then warn("[MelowRed] callback error: " .. tostring(err)) end
end
local function rndName() local s = {} for i = 1, 10 do s[i] = string.char(math.random(97, 122)) end return table.concat(s) end
local function guiParent()
	local ok, p = pcall(function() return (gethui and gethui()) or game:GetService("CoreGui") end)
	if ok and p then return p end
	return LP:WaitForChild("PlayerGui")
end
local function asImage(v)
	if type(v) == "number" then return "rbxassetid://" .. v end
	v = tostring(v)
	if tonumber(v) then return "rbxassetid://" .. v end
	return v
end
local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function isMove(i)
	return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

-- ============================================================ ICON (Lucide)
local iconLib, iconTried
local iconCache = {}
local GLYPH = { x = "✕", minus = "–", ["chevron-right"] = ">", ["chevron-down"] = "v", search = "?", settings = "*", home = "H" }

local function loadIconLib()
	if iconTried then return iconLib end
	iconTried = true
	local okGet, src = pcall(function() return game:HttpGet(Lib.Config.IconSource) end)
	if okGet and type(src) == "string" and #src > 20 then
		local ok, res = pcall(function() return loadstring(src)() end)
		if ok and type(res) == "table" then
			pcall(function() if res.SetIconsType then res.SetIconsType("lucide") end end)
			iconLib = res
		end
	end
	return iconLib
end

local function resolveIcon(name)
	if not name or name == "" then return nil end
	if iconCache[name] ~= nil then return iconCache[name] or nil end
	local res = false
	local sname = tostring(name)
	if tonumber(sname) or sname:find("rbxasset") then
		res = { Image = asImage(name) }
	else
		local lib = loadIconLib()
		if lib then
			local ok, r = pcall(function()
				if lib.Icon then return lib.Icon(sname) end
				if lib.GetIcon then return lib.GetIcon(sname) end
			end)
			if ok and r then
				if type(r) == "table" then
					local img = r[1] or r.Image or r.Id or r.Url
					local d = r[2] or r
					local size = d.ImageRectSize or d.Size
					local off = d.ImageRectPosition or d.ImageRectOffset or d.Position
					if img then res = { Image = asImage(img), Size = size, Offset = off } end
				elseif type(r) == "string" or type(r) == "number" then
					res = { Image = asImage(r) }
				end
			end
		end
	end
	iconCache[name] = res
	return res or nil
end
Lib.SetIconProvider = function(fn) -- fn(name) -> {Image=, Size=, Offset=} atau nil
	resolveIcon = function(n) return fn(n) end
end

local function makeIcon(parent, name, size, color, pos)
	local holder = new("ImageLabel", {
		BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size), Position = pos or UDim2.new(),
		ImageColor3 = color or C.White, ScaleType = Enum.ScaleType.Fit,
	}, parent)
	local r = resolveIcon(name)
	if r then
		holder.Image = r.Image
		if typeof(r.Offset) == "Vector2" and typeof(r.Size) == "Vector2" then
			holder.ImageRectOffset = r.Offset
			holder.ImageRectSize = r.Size
		end
	else
		new("TextLabel", {
			Name = "Glyph", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = GLYPH[name] or "•",
			Font = Enum.Font.GothamBold, TextSize = size, TextColor3 = color or C.White,
		}, holder)
	end
	return holder
end
local function tintIcon(holder, color)
	holder.ImageColor3 = color
	local g = holder:FindFirstChild("Glyph")
	if g then g.TextColor3 = color end
end

-- ============================================================ WINDOW
function Lib:CreateWindow(o)
	o = o or {}
	if env.__MelowRed and env.__MelowRed.Destroy then pcall(function() env.__MelowRed:Destroy() end) end

	local W = { Flags = {}, Tabs = {}, _conns = {}, _alive = true }
	local function track(c) table.insert(W._conns, c) return c end
	W.Track = track

	local size = o.Size or UDim2.fromOffset(440, 270)
	local cfgIcon = o.Icon or Lib.Config.Icon
	local cfgBanner = (o.Banner ~= nil) and o.Banner or Lib.Config.Banner

	local gui = new("ScreenGui", { Name = rndName(), ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
	gui.Parent = guiParent()
	W.Gui = gui

	-- skala otomatis agar muat di layar kecil
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local base = math.min(1, (vp.X - 30) / size.X.Offset, (vp.Y - 30) / size.Y.Offset)
	if base <= 0 or base ~= base then base = 1 end

	-- ---------- jendela utama
	local main = new("Frame", {
		Name = "Main", Size = size, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = C.White, BackgroundTransparency = 0, BorderSizePixel = 0, ClipsDescendants = true,
	}, gui)
	round(main, 10)
	stroke(main, C.Red, 1.5, 0.45)
	new("UIGradient", {
		Rotation = 125,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 246, 246)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255, 218, 221)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 190, 195)),
		}),
	}, main)
	local scale = new("UIScale", { Scale = base }, main)

	-- ---------- header
	local header = new("Frame", { Name = "Header", Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Active = true }, main)
	local logo = new("ImageLabel", {
		Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(8, 6), BackgroundTransparency = 1,
		Image = asImage(cfgIcon), ScaleType = Enum.ScaleType.Fit,
	}, header)
	round(logo, 6)
	local titleText = o.Title or "Hub"
	if o.Game then titleText = titleText .. " : " .. o.Game end
	new("TextLabel", {
		Position = UDim2.fromOffset(42, 3), Size = UDim2.new(1, -120, 0, 18), BackgroundTransparency = 1, Text = titleText,
		Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.RedDeep, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, header)
	new("ImageLabel", {   -- gambar di bawah teks hub
		Position = UDim2.fromOffset(42, 22), Size = UDim2.fromOffset(86, 13), BackgroundTransparency = 1,
		Image = asImage(Lib.Config.SubImage), ScaleType = Enum.ScaleType.Fit,
	}, header)

	local function hdrBtn(name, x)
		local b = new("TextButton", {
			Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, x, 0, 8), BackgroundColor3 = C.Red, BackgroundTransparency = 0.15,
			Text = "", AutoButtonColor = false,
		}, header)
		round(b, 6)
		local ic = makeIcon(b, name, 14, C.White, UDim2.fromOffset(5, 5))
		b.MouseEnter:Connect(function() tw(b, { BackgroundTransparency = 0 }) end)
		b.MouseLeave:Connect(function() tw(b, { BackgroundTransparency = 0.15 }) end)
		return b, ic
	end
	local minBtn = hdrBtn("minus", -58)
	local closeBtn = hdrBtn("x", -30)

	-- geser jendela lewat header
	do
		local dragging, startIn, startPos
		header.InputBegan:Connect(function(i)
			if isPress(i) then
				dragging, startIn, startPos = true, i.Position, main.Position
				i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
			end
		end)
		track(UIS.InputChanged:Connect(function(i)
			if dragging and isMove(i) then
				local d = (i.Position - startIn) / scale.Scale
				main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end))
	end

	-- ---------- sidebar
	local sidebar = new("Frame", {
		Name = "Sidebar", Position = UDim2.fromOffset(6, 42), Size = UDim2.new(0, 116, 1, -48),
		BackgroundColor3 = Color3.fromRGB(238, 84, 94), BackgroundTransparency = 0.05, BorderSizePixel = 0,
	}, main)
	round(sidebar, 8)
	stroke(sidebar, C.White, 1, 0.75)
	local sideList = new("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, sidebar)
	pad(sideList, 5, 5, 5, 5)
	new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, sideList)

	-- ---------- area konten
	local content = new("Frame", {
		Name = "Content", Position = UDim2.fromOffset(128, 42), Size = UDim2.new(1, -134, 1, -48),
		BackgroundColor3 = C.White, BackgroundTransparency = 0.25, BorderSizePixel = 0, ClipsDescendants = true,
	}, main)
	round(content, 8)
	stroke(content, C.Red, 1, 0.7)

	local pages = new("Frame", { Name = "Pages", Position = UDim2.fromOffset(0, 0), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, content)

	-- banner iklan
	if cfgBanner and cfgBanner ~= "" then
		local ban = new("ImageButton", {
			Name = "Banner", Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 46), BackgroundColor3 = C.RedDeep,
			BackgroundTransparency = 0.3, Image = asImage(cfgBanner), ScaleType = Enum.ScaleType.Crop, AutoButtonColor = false, ZIndex = 2,
		}, content)
		round(ban, 7)
		stroke(ban, C.White, 1, 0.5)
		local tag = new("TextLabel", {
			Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(22, 12), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45,
			Text = "AD", Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = C.White, ZIndex = 3,
		}, ban)
		round(tag, 4)
		local bx = new("TextButton", {
			Position = UDim2.new(1, -18, 0, 4), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45,
			Text = "x", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.White, AutoButtonColor = false, ZIndex = 4,
		}, ban)
		round(bx, 7)
		pages.Position = UDim2.fromOffset(0, 58)
		pages.Size = UDim2.new(1, 0, 1, -58)
		bx.MouseButton1Click:Connect(function()
			ban.Visible = false
			pages.Position = UDim2.fromOffset(0, 0)
			pages.Size = UDim2.fromScale(1, 1)
		end)
		if o.BannerLink then
			ban.MouseButton1Click:Connect(function()
				local f = setclipboard or toclipboard
				if f then pcall(f, o.BannerLink) end
				W:Notify({ Title = "Link disalin", Content = tostring(o.BannerLink), Duration = 3 })
			end)
		end
	end

	-- ---------- kilatan cahaya (shine) + kilau kaca
	local gloss = new("Frame", {
		Name = "Gloss", Size = UDim2.new(1, 0, 0.45, 0), BackgroundColor3 = C.White, BorderSizePixel = 0, Active = false, ZIndex = 40,
	}, main)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(1, 1) }) }, gloss)
	local shine = new("Frame", {
		Name = "Shine", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.White, BorderSizePixel = 0, Active = false, ZIndex = 41,
	}, main)
	local shineGrad = new("UIGradient", {
		Rotation = 25, Offset = Vector2.new(-1.2, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, 0.72),
			NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1),
		}),
	}, shine)
	task.spawn(function()
		while W._alive and shineGrad.Parent do
			shineGrad.Offset = Vector2.new(-1.2, 0)
			local t = tw(shineGrad, { Offset = Vector2.new(1.2, 0) }, 1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			t.Completed:Wait()
			local w = 0
			while W._alive and w < 4.5 do w += task.wait(0.25) end
		end
	end)

	-- ---------- tombol melayang (buka/tutup UI)
	local float = new("ImageButton", {
		Name = "Float", Size = UDim2.fromOffset(44, 44), Position = UDim2.new(0, 70, 0, 14), BackgroundColor3 = C.Red,
		BackgroundTransparency = 0.1, Image = asImage(cfgIcon), ScaleType = Enum.ScaleType.Fit, AutoButtonColor = false, ZIndex = 100,
	}, gui)
	round(float, 22)
	stroke(float, C.White, 2, 0.2)
	do
		local dragging, moved, startIn, startPos = false, false, nil, nil
		float.InputBegan:Connect(function(i)
			if isPress(i) then
				dragging, moved, startIn, startPos = true, false, i.Position, float.Position
				i.Changed:Connect(function()
					if i.UserInputState == Enum.UserInputState.End then
						dragging = false
						if not moved then W:Toggle() end
					end
				end)
			end
		end)
		track(UIS.InputChanged:Connect(function(i)
			if dragging and isMove(i) then
				local d = i.Position - startIn
				if d.Magnitude > 6 then moved = true end
				if moved then float.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y) end
			end
		end))
	end

	-- ---------- buka / tutup
	local opened, openTok = true, 0
	function W:Toggle(state)
		if state == nil then state = not opened end
		opened = state
		openTok += 1
		local tok = openTok
		if opened then
			main.Visible = true
			scale.Scale = base * 0.85
			tw(scale, { Scale = base }, 0.22, Enum.EasingStyle.Back)
		else
			tw(scale, { Scale = base * 0.85 }, 0.15)
			task.delay(0.16, function() if tok == openTok and not opened then main.Visible = false end end)
		end
	end
	minBtn.MouseButton1Click:Connect(function() W:Toggle(false) end)
	closeBtn.MouseButton1Click:Connect(function() W:Destroy() end)
	local toggleKey = o.ToggleKey or Enum.KeyCode.RightShift
	track(UIS.InputBegan:Connect(function(i, gp)
		if not gp and i.KeyCode == toggleKey then W:Toggle() end
	end))

	-- ---------- notifikasi
	local toastHolder = new("Frame", { Size = UDim2.new(0, 220, 1, -20), Position = UDim2.new(1, -230, 0, 10), BackgroundTransparency = 1 }, gui)
	new("UIListLayout", { Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder }, toastHolder)
	function W:Notify(n)
		n = n or {}
		local t = new("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.Red, BackgroundTransparency = 0.08, BorderSizePixel = 0,
		}, toastHolder)
		round(t, 8)
		stroke(t, C.White, 1, 0.4)
		pad(t, 6, 8, 6, 8)
		new("UIListLayout", { Padding = UDim.new(0, 2) }, t)
		new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Text = tostring(n.Title or "Notifikasi"), Font = Enum.Font.GothamBold,
			TextSize = 12, TextColor3 = C.White, TextXAlignment = Enum.TextXAlignment.Left,
		}, t)
		if n.Content then
			new("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = tostring(n.Content),
				Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.White, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
			}, t)
		end
		task.delay(n.Duration or 4, function()
			if t.Parent then
				tw(t, { BackgroundTransparency = 1 }, 0.25)
				task.wait(0.27)
				t:Destroy()
			end
		end)
	end

	-- ============================================================ TAB & CATEGORY
	local order = 0
	function W:AddCategory(title)
		order += 1
		local f = new("Frame", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = order }, sideList)
		new("TextLabel", {
			Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 12), BackgroundTransparency = 1, Text = string.upper(tostring(title)),
			Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.White, TextTransparency = 0.15, TextXAlignment = Enum.TextXAlignment.Left,
		}, f)
		new("Frame", { Position = UDim2.new(0, 4, 1, -2), Size = UDim2.new(1, -8, 0, 1), BackgroundColor3 = C.White, BackgroundTransparency = 0.6, BorderSizePixel = 0 }, f)
	end

	local TabAPI = {}
	TabAPI.__index = TabAPI

	local current
	function W:SelectTab(tab)
		if current == tab then return end
		if current then
			current.Page.Visible = false
			tw(current.Btn, { BackgroundTransparency = 1 })
			tintIcon(current.IconImg, C.White)
			current.Label.TextColor3 = C.White
			current.Bar.Visible = false
		end
		current = tab
		tab.Page.Visible = true
		tw(tab.Btn, { BackgroundTransparency = 0.7 })
		tintIcon(tab.IconImg, C.White)
		tab.Bar.Visible = true
	end

	function W:AddTab(t)
		t = t or {}
		order += 1
		local btn = new("TextButton", {
			Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.White, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = order,
		}, sideList)
		round(btn, 6)
		local bar = new("Frame", { Position = UDim2.fromOffset(0, 6), Size = UDim2.fromOffset(3, 16), BackgroundColor3 = C.White, BorderSizePixel = 0, Visible = false }, btn)
		round(bar, 2)
		local ic = makeIcon(btn, t.Icon or "circle", 15, C.White, UDim2.fromOffset(9, 6))
		local lbl = new("TextLabel", {
			Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -34, 1, 0), BackgroundTransparency = 1, Text = tostring(t.Title or "Tab"),
			Font = Enum.Font.GothamSemibold, TextSize = 12, TextColor3 = C.White, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, btn)

		local page = new("ScrollingFrame", {
			Name = "Page", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
			ScrollBarImageColor3 = C.Red, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
		}, pages)
		pad(page, 6, 8, 8, 6)
		new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, page)

		local tab = setmetatable({ Win = W, Page = page, Btn = btn, IconImg = ic, Label = lbl, Bar = bar, _n = 0 }, TabAPI)
		btn.MouseButton1Click:Connect(function() W:SelectTab(tab) end)
		btn.MouseEnter:Connect(function() if current ~= tab then tw(btn, { BackgroundTransparency = 0.7 }) end end)
		btn.MouseLeave:Connect(function() if current ~= tab then tw(btn, { BackgroundTransparency = 1 }) end end)
		table.insert(W.Tabs, tab)
		if #W.Tabs == 1 then W:SelectTab(tab) end
		return tab
	end

	-- ============================================================ ELEMEN
	local function nextOrder(self) self._n += 1 return self._n end

	local function card(self, h)
		local f = new("Frame", {
			Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = C.White, BackgroundTransparency = 0.3, BorderSizePixel = 0,
			ClipsDescendants = true, LayoutOrder = nextOrder(self),
		}, self.Page)
		round(f, 7)
		stroke(f, C.Red, 1, 0.78)
		return f
	end

	local function titles(row, title, desc, rightPad)
		local t = new("TextLabel", {
			Position = UDim2.fromOffset(10, desc and 4 or 0), Size = UDim2.new(1, -(rightPad or 60), 0, desc and 16 or 30), BackgroundTransparency = 1,
			Text = tostring(title or ""), Font = Enum.Font.GothamSemibold, TextSize = 12, TextColor3 = C.Text,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
		local d
		if desc then
			d = new("TextLabel", {
				Position = UDim2.fromOffset(10, 21), Size = UDim2.new(1, -(rightPad or 60), 0, 14), BackgroundTransparency = 1,
				Text = tostring(desc), Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.Sub,
				TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
			}, row)
		end
		return t, d
	end

	local function flag(o, v) if o.Flag then W.Flags[o.Flag] = v end end

	function TabAPI:AddSection(title)
		local f = new("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = nextOrder(self) }, self.Page)
		new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Text = tostring(title), Font = Enum.Font.GothamBold, TextSize = 14,
			TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
		}, f)
		new("Frame", { Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.Red, BackgroundTransparency = 0.55, BorderSizePixel = 0 }, f)
	end

	function TabAPI:AddLabel(text)
		local row = new("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.White, BackgroundTransparency = 0.45,
			BorderSizePixel = 0, LayoutOrder = nextOrder(self),
		}, self.Page)
		round(row, 7)
		pad(row, 6, 10, 6, 10)
		local l = new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = tostring(text),
			Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.Text, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
		}, row)
		return { Set = function(_, t) l.Text = tostring(t) end }
	end

	function TabAPI:AddToggle(o)
		o = o or {}
		local row = card(self, o.Desc and 40 or 30)
		titles(row, o.Title, o.Desc, 62)
		local sw = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(34, 16), BackgroundColor3 = C.Off, BorderSizePixel = 0 }, row)
		round(sw, 8)
		local knob = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = C.White, BorderSizePixel = 0 }, sw)
		round(knob, 6)
		local hit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" }, row)
		local state = o.Default and true or false
		local obj = {}
		local function render()
			tw(sw, { BackgroundColor3 = state and C.Red or C.Off })
			tw(knob, { Position = state and UDim2.new(1, -14, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) })
		end
		function obj:Set(v, silent)
			state = v and true or false
			render(); flag(o, state)
			if not silent then safe(o.Callback, state) end
		end
		function obj:Get() return state end
		hit.MouseButton1Click:Connect(function() obj:Set(not state) end)
		render(); flag(o, state)
		if state then safe(o.Callback, state) end
		return obj
	end

	function TabAPI:AddButton(o)
		o = o or {}
		local row = card(self, o.Desc and 40 or 30)
		titles(row, o.Title, o.Desc, 34)
		makeIcon(row, "chevron-right", 14, C.Red, UDim2.new(1, -24, 0.5, -7))
		local hit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" }, row)
		hit.MouseEnter:Connect(function() tw(row, { BackgroundTransparency = 0.15 }) end)
		hit.MouseLeave:Connect(function() tw(row, { BackgroundTransparency = 0.3 }) end)
		hit.MouseButton1Click:Connect(function()
			tw(row, { BackgroundTransparency = 0 }, 0.08)
			task.delay(0.1, function() tw(row, { BackgroundTransparency = 0.3 }) end)
			safe(o.Callback)
		end)
		return { SetTitle = function(_, t) row:FindFirstChildWhichIsA("TextLabel").Text = tostring(t) end }
	end

	-- pengikat slider generik (dipakai Slider & ColorPicker)
	local function bindSlider(page, hit, track_, min, max, step, onValue)
		local dragging = false
		local function upd(x)
			local a = math.clamp((x - track_.AbsolutePosition.X) / math.max(track_.AbsoluteSize.X, 1), 0, 1)
			local v = min + (max - min) * a
			if step and step > 0 then v = math.floor(v / step + 0.5) * step end
			onValue(math.clamp(v, min, max))
		end
		hit.InputBegan:Connect(function(i)
			if isPress(i) then dragging = true; page.ScrollingEnabled = false; upd(i.Position.X) end
		end)
		track(UIS.InputEnded:Connect(function(i)
			if isPress(i) and dragging then dragging = false; page.ScrollingEnabled = true end
		end))
		track(UIS.InputChanged:Connect(function(i)
			if dragging and isMove(i) then upd(i.Position.X) end
		end))
	end

	function TabAPI:AddSlider(o)
		o = o or {}
		local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
		local row = card(self, 44)
		titles(row, o.Title, nil, 70)
		row:FindFirstChildWhichIsA("TextLabel").Size = UDim2.new(1, -70, 0, 24)
		local valLbl = new("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.fromOffset(56, 24), BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Red, TextXAlignment = Enum.TextXAlignment.Right,
		}, row)
		local tr = new("Frame", { Position = UDim2.fromOffset(10, 30), Size = UDim2.new(1, -20, 0, 6), BackgroundColor3 = C.Off, BorderSizePixel = 0 }, row)
		round(tr, 3)
		local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.Red, BorderSizePixel = 0 }, tr)
		round(fill, 3)
		local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = C.White, BorderSizePixel = 0 }, tr)
		round(knob, 6)
		stroke(knob, C.Red, 2, 0)
		local hit = new("TextButton", { Position = UDim2.fromOffset(4, 24), Size = UDim2.new(1, -8, 0, 18), BackgroundTransparency = 1, Text = "" }, row)

		local value = math.clamp(o.Default or min, min, max)
		local obj = {}
		local function render()
			local a = (max > min) and (value - min) / (max - min) or 0
			fill.Size = UDim2.fromScale(a, 1)
			knob.Position = UDim2.fromScale(a, 0.5)
			valLbl.Text = tostring(math.floor(value * 100 + 0.5) / 100) .. (o.Suffix or "")
		end
		function obj:Set(v, silent)
			value = math.clamp(v, min, max)
			render(); flag(o, value)
			if not silent then safe(o.Callback, value) end
		end
		function obj:Get() return value end
		bindSlider(self.Page, hit, tr, min, max, step, function(v) if v ~= value then obj:Set(v) end end)
		render(); flag(o, value)
		return obj
	end

	function TabAPI:AddDropdown(o)
		o = o or {}
		local opts = o.Options or {}
		local multi = o.Multi and true or false
		local row = card(self, 32)
		titles(row, o.Title, nil, 140)
		local right = new("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -26, 0, 0), Size = UDim2.fromOffset(110, 32), BackgroundTransparency = 1,
			Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.Red, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Text = "-",
		}, row)
		local arrow = makeIcon(row, "chevron-down", 13, C.Red, UDim2.new(1, -22, 0, 9))
		local head = new("TextButton", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Text = "" }, row)
		local list = new("Frame", { Position = UDim2.fromOffset(6, 34), Size = UDim2.new(1, -12, 0, 0), BackgroundTransparency = 1 }, row)
		new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, list)

		local selected = multi and {} or nil
		local single = nil
		local open = false
		local btns = {}
		local obj = {}

		local function display()
			if multi then
				local t = {}
				for _, v in ipairs(opts) do if selected[v] then table.insert(t, v) end end
				right.Text = (#t > 0) and table.concat(t, ", ") or "-"
			else
				right.Text = single and tostring(single) or "-"
			end
		end
		local function paint()
			for v, b in pairs(btns) do
				local on = multi and selected[v] or (single == v)
				tw(b, { BackgroundTransparency = on and 0.35 or 0.85 })
			end
		end
		local function result()
			if multi then
				local t = {}
				for _, v in ipairs(opts) do if selected[v] then table.insert(t, v) end end
				return t
			end
			return single
		end
		local function resize()
			row.Size = UDim2.new(1, 0, 0, open and (32 + #opts * 24 + 6) or 32)
			arrow.Rotation = open and 180 or 0
		end
		local function build()
			for _, b in pairs(btns) do b:Destroy() end
			btns = {}
			for i, v in ipairs(opts) do
				local b = new("TextButton", {
					Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = C.Red, BackgroundTransparency = 0.85, Text = tostring(v), Font = Enum.Font.Gotham,
					TextSize = 11, TextColor3 = C.Text, AutoButtonColor = false, LayoutOrder = i,
				}, list)
				round(b, 5)
				btns[v] = b
				b.MouseButton1Click:Connect(function()
					if multi then selected[v] = not selected[v] or nil
					else single = v; open = false; resize() end
					display(); paint(); flag(o, result())
					safe(o.Callback, result())
				end)
			end
			paint(); display(); resize()
		end
		function obj:Set(v, silent)
			if multi then
				selected = {}
				for _, x in ipairs(v or {}) do selected[x] = true end
			else single = v end
			display(); paint(); flag(o, result())
			if not silent then safe(o.Callback, result()) end
		end
		function obj:Refresh(newOpts) opts = newOpts or {}; build() end
		function obj:Get() return result() end
		head.MouseButton1Click:Connect(function() open = not open; resize() end)
		build()
		if o.Default ~= nil then obj:Set(o.Default, true) end
		flag(o, result())
		return obj
	end

	function TabAPI:AddInput(o)
		o = o or {}
		local row = card(self, 30)
		titles(row, o.Title, nil, 130)
		local box = new("TextBox", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(110, 20), BackgroundColor3 = C.White,
			BackgroundTransparency = 0.2, Text = tostring(o.Default or ""), PlaceholderText = o.Placeholder or "...", Font = Enum.Font.Gotham,
			TextSize = 11, TextColor3 = C.Text, PlaceholderColor3 = C.Sub, ClearTextOnFocus = false,
		}, row)
		round(box, 5)
		stroke(box, C.Red, 1, 0.6)
		local obj = {}
		function obj:Set(v, silent) box.Text = tostring(v); flag(o, box.Text); if not silent then safe(o.Callback, box.Text) end end
		function obj:Get() return box.Text end
		box.FocusLost:Connect(function() flag(o, box.Text); safe(o.Callback, box.Text) end)
		flag(o, box.Text)
		return obj
	end

	function TabAPI:AddKeybind(o)
		o = o or {}
		local row = card(self, 30)
		titles(row, o.Title, nil, 90)
		local key = o.Default
		local btn = new("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(70, 20), BackgroundColor3 = C.Red,
			BackgroundTransparency = 0.25, Text = key and key.Name or "None", Font = Enum.Font.GothamSemibold, TextSize = 11, TextColor3 = C.White, AutoButtonColor = false,
		}, row)
		round(btn, 5)
		local listening = false
		local obj = {}
		function obj:Set(k) key = k; btn.Text = k and k.Name or "None"; flag(o, key) end
		function obj:Get() return key end
		btn.MouseButton1Click:Connect(function() listening = true; btn.Text = "..." end)
		track(UIS.InputBegan:Connect(function(i, gp)
			if listening then
				if i.UserInputType == Enum.UserInputType.Keyboard then
					listening = false
					obj:Set(i.KeyCode ~= Enum.KeyCode.Escape and i.KeyCode or nil)
				end
			elseif not gp and key and i.KeyCode == key then
				safe(o.Callback, key)
			end
		end))
		flag(o, key)
		return obj
	end

	function TabAPI:AddColorPicker(o)
		o = o or {}
		local row = card(self, 32)
		titles(row, o.Title, nil, 60)
		local color = o.Default or Color3.fromRGB(226, 62, 72)
		local h, s, v = color:ToHSV()
		local sw = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), Size = UDim2.fromOffset(30, 16), BackgroundColor3 = color, BorderSizePixel = 0 }, row)
		round(sw, 5)
		stroke(sw, C.White, 1, 0.2)
		local head = new("TextButton", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Text = "" }, row)
		local obj = {}
		local function apply(silent)
			color = Color3.fromHSV(h, s, v)
			sw.BackgroundColor3 = color
			flag(o, color)
			if not silent then safe(o.Callback, color) end
		end
		local fills = {}
		local function miniSlider(y, label, getv, setv)
			new("TextLabel", { Position = UDim2.fromOffset(10, y), Size = UDim2.fromOffset(14, 16), BackgroundTransparency = 1, Text = label, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.Sub }, row)
			local tr = new("Frame", { Position = UDim2.fromOffset(28, y + 5), Size = UDim2.new(1, -40, 0, 6), BackgroundColor3 = C.Off, BorderSizePixel = 0 }, row)
			round(tr, 3)
			local f = new("Frame", { Size = UDim2.fromScale(getv(), 1), BackgroundColor3 = C.Red, BorderSizePixel = 0 }, tr)
			round(f, 3)
			table.insert(fills, { f, getv })
			local hit = new("TextButton", { Position = UDim2.fromOffset(24, y), Size = UDim2.new(1, -32, 0, 16), BackgroundTransparency = 1, Text = "" }, row)
			bindSlider(self.Page, hit, tr, 0, 1, 0, function(val) setv(val); f.Size = UDim2.fromScale(val, 1); apply() end)
		end
		miniSlider(36, "H", function() return h end, function(x) h = x end)
		miniSlider(56, "S", function() return s end, function(x) s = x end)
		miniSlider(76, "V", function() return v end, function(x) v = x end)
		local open = false
		head.MouseButton1Click:Connect(function() open = not open; row.Size = UDim2.new(1, 0, 0, open and 100 or 32) end)
		function obj:Set(c, silent)
			h, s, v = c:ToHSV()
			for _, p in ipairs(fills) do p[1].Size = UDim2.fromScale(p[2](), 1) end
			apply(silent)
		end
		function obj:Get() return color end
		flag(o, color)
		return obj
	end

	-- ============================================================ DESTROY
	function W:Destroy()
		W._alive = false
		for _, c in ipairs(W._conns) do pcall(function() c:Disconnect() end) end
		W._conns = {}
		pcall(function() gui:Destroy() end)
		if env.__MelowRed == W then env.__MelowRed = nil end
	end

	env.__MelowRed = W
	return W
end

return Lib
