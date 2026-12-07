--// koneko · local-only cosmetics for RIVALS
local env = (getgenv and getgenv()) or _G
for _, k in ipairs({ "__abass_cosmetic", "__koneko" }) do if env[k] then pcall(env[k]) end end
-- two loads overlapping (manual run during an autoload) would stack hooks and double the mouse movement
if env.__koneko_booting and os.clock() - env.__koneko_booting < 25 then return end
env.__koneko_booting = os.clock()

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting     = game:GetService("Lighting")
local Http         = game:GetService("HttpService")
local StarterGui   = game:GetService("StarterGui")
local Stats        = game:GetService("Stats")
local RS           = game:GetService("ReplicatedStorage")

local lp = Players.LocalPlayer
local PS = lp:WaitForChild("PlayerScripts")
local MB1, MOVE = Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseMovement
local conns, refreshers, order = {}, {}, 0
local TAG = Http:GenerateGUID(false)
local RS_FOV, RS_LIGHT, RS_MOUSE = "kn_fov_" .. TAG, "kn_light_" .. TAG, "kn_mouse_" .. TAG
local function bind(sig, fn) local c = sig:Connect(fn) conns[#conns + 1] = c return c end
local function nextOrder() order += 1 return order end
local function refreshAll() for _, r in ipairs(refreshers) do pcall(r) end end

--// embedded art (white on transparent, tinted at runtime)
local LOGO_B64 = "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"
local TILE_B64 = "iVBORw0KGgoAAAANSUhEUgAAAHAAAABwCAYAAADG4PRLAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAALGSURBVHhe7d1NkpswEIZhhE1VljlFVqmcIwfJ+Xwjr71LeeGZxZQZ0i03jkaALYPAP/U+NYTGhkmKz5JwFlIBAAAAAAAAAAAAAACARWy3219WJtvtdj+txA2c7bM5Ho+fVhbr9bq08qIx1+Ak680Kg1DxcZ/4nLqur16D/2b/tEtAtZUdfe81TWMVUmQLcL/f/7Yy5iSoNw1LW1uwvet7p1O+OhwOf6zEFdnGQA3FyiwYC9Nwk57cvQJsnHM62IUbRsgSoDx4DHbFEpTuNCDtYv3WfMoVSip777zZ+Ug0ewvUnKxUGlq794GFIYbhyWUkmWDJLtSHJnnJN736wz+Tyuab4ylU5b7mjWuWDNC5Un/kD+fWZVmu1it51HSlf0nfJ7zbTe6mLn190C7RQvFdpBbBPvy72zr+9zTydWJlNXpMDlDpeFULOxwSNy89HgquWAn5AMTXIJKlC5XsjtIl/rDDIRpSu6n4+Eyyq/QDIR+MJbv4p9S5eWNZVxq2qklogWmyBdiShvNXWs53O7yJXPdRVdU3O0SC7AG2Lj3c9OH/PseZ7aZpILrpeGYvdWw2m6o9z14CAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAXsQjrYsx2zwxryqc/yZ1epQx16RifpYbxJMXpUxmFJ9TZ14XgwAnkoDuui4GASZ61HUxGAMTaShWZpFrLKQFPjkCnMdi62IQYAKdUtrKDp0XXGhA2sX6TSfi9xZYF4MAJ9KcrFTtEgp+iQXbn0MMw5PLsiRJgPn40JZeF4MA87nLuhh5O+QXdOnrg3aJForvIrUI9uG9bev4fk9eF4MAE+h4pcsg2OGQuHnp8VBw2WblpwtNINk97LoYnV+OftaVhq1qklwtkABvJA3nodbFIMCRLj3c9JlraQXGwJE0EN10PLOXOlgXAwAAAAAAAAAAAACA51QU/wDEm61IcmsGcgAAAABJRU5ErkJggg=="
local FOLDER, FILE = "koneko", "koneko/config.json"
local function b64decode(s)
	if crypt and crypt.base64decode then return crypt.base64decode(s) end
	if base64_decode then return base64_decode(s) end
	local map, out = {}, {}
	local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	for i = 1, 64 do map[chars:sub(i, i)] = i - 1 end
	s = s:gsub("[^%w%+/]", "")
	for i = 1, #s, 4 do
		local a, b, c, d = map[s:sub(i, i)], map[s:sub(i + 1, i + 1)], map[s:sub(i + 2, i + 2)], map[s:sub(i + 3, i + 3)]
		local n = a * 262144 + b * 4096 + (c or 0) * 64 + (d or 0)
		out[#out + 1] = string.char(bit32.rshift(n, 16) % 256)
		if c then out[#out + 1] = string.char(bit32.rshift(n, 8) % 256) end
		if d then out[#out + 1] = string.char(n % 256) end
	end
	return table.concat(out)
end
local function asset(name, b64)
	local path = FOLDER .. "/" .. name
	pcall(function()
		if isfolder and not isfolder(FOLDER) then makefolder(FOLDER) end
		if not (isfile and isfile(path)) then writefile(path, b64decode(b64)) end
	end)
	local ok, id = pcall(function() return getcustomasset(path) end)
	return ok and id or nil
end
local LOGO = asset("logo_v1.png", LOGO_B64)
local TILE = asset("tile_v1.png", TILE_B64)

--// game modules
local function findClass(name)
	for _, d in ipairs(PS.Modules.ClientReplicatedClasses:GetDescendants()) do
		if d.Name == name and d:IsA("ModuleScript") then return d end
	end
end
local CL  = require(RS.Modules.CosmeticLibrary)
local IL  = require(RS.Modules.ItemLibrary)
local RC  = require(RS.Modules.ReplicatedClass)
local CVM = require(findClass("ClientViewModel"))
local FC  = require(PS.Controllers.FighterController)
local PDC = require(PS.Controllers.PlayerDataController)
local VMAssets = PS.Assets.ViewModels

--// catalog
local SKIN_TO_WEAPON, SKINS_BY_WEAPON, WRAPS, WEAPONS = {}, {}, {}, {}
for name, d in pairs(CL.Cosmetics) do
	if d.Type == "Skin" and d.ItemName and d.ItemName ~= "MISSING_WEAPON" and IL.ViewModels[name] and VMAssets:FindFirstChild(name, true) then
		SKIN_TO_WEAPON[name] = d.ItemName
		SKINS_BY_WEAPON[d.ItemName] = SKINS_BY_WEAPON[d.ItemName] or {}
		table.insert(SKINS_BY_WEAPON[d.ItemName], name)
	elseif d.Type == "Wrap" and type(d.WrapGroups) == "table" then
		table.insert(WRAPS, name)
	end
end
for w, list in pairs(SKINS_BY_WEAPON) do table.sort(list) WEAPONS[#WEAPONS + 1] = w end
table.sort(WEAPONS)
table.sort(WRAPS)
local function rarityColor(name)
	local d = CL.Cosmetics[name]
	local r = d and CL.Rarities[d.Rarity]
	local c = (r and typeof(r.Color) == "Color3") and r.Color or Color3.new(0.6, 0.6, 0.6)
	local h, s, v = c:ToHSV()
	return Color3.fromHSV(h, s * 0.8, math.max(v, 0.55))
end

--// config
local DEFAULT = {
	fovOn = false, fov = 80,
	darkOn = false, dark = 45,
	clockOn = false, clock = 14,
	gradeOn = false, sat = 10, con = 6, tint = "white",
	xOn = false, xSize = 7, xGap = 4, xThick = 2, xDot = true, xColor = "white",
	stats = false, hideUI = false, name = "",
	skins = {}, wraps = {}, wrapInv = {},
	theme = "Dark", accent = "39147a", corners = "Soft", font = "Builder Sans", scale = 100, key = "Insert", anim = true,
	pattern = true, patternAlpha = 7,
	aimOn = false, aimKey = "MouseButton2", aimPart = "Head", aimFov = 120, aimSmooth = 8,
	aimTeam = true, aimVis = true, aimSticky = true, aimCircle = true, aimMaxDist = 500,
	espOn = false, espBox = true, espName = true, espHealth = true, espDist = true, espTracer = false, espTeam = true, espColor = "accent", espMaxDist = 1000,
	aimPredict = 0, aimPriority = "Crosshair", aimDebug = false, trigOn = false, trigDelay = 60,
	espSkeleton = false, espHeadDot = false, espChams = false, espChamsFill = 70,
	espRadar = false, espRadarSize = 140, espRadarRange = 150, hudList = false, panicKey = "None",
	aimMode = "Hold", aimDeadzone = 0, aimMaxStep = 0, aimJitter = 0, aimDelay = 0, aimLine = false, aimColor = "accent",
	trigHead = false, trigHold = false,
}
local cfg = {}
for k, v in pairs(DEFAULT) do cfg[k] = type(v) == "table" and table.clone(v) or v end
local UI_KEYS = { "theme", "accent", "corners", "font", "scale", "key", "anim", "pattern", "patternAlpha" }
pcall(function()
	if isfile and readfile and isfile(FILE) then
		local d = Http:JSONDecode(readfile(FILE))
		for k, dv in pairs(DEFAULT) do if type(d[k]) == type(dv) then cfg[k] = d[k] end end
	end
end)

--// theme
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()
local rgb = Color3.fromRGB
local THEMES = {
	Dark     = { bg = rgb(13, 13, 16), panel = rgb(19, 19, 23), line = rgb(33, 33, 41), ctrl = rgb(38, 38, 47), text = rgb(234, 234, 240), sub = rgb(130, 130, 145) },
	Midnight = { bg = rgb(9, 10, 16), panel = rgb(14, 15, 24), line = rgb(29, 31, 45), ctrl = rgb(34, 36, 52), text = rgb(228, 230, 242), sub = rgb(120, 125, 152) },
	Graphite = { bg = rgb(23, 23, 25), panel = rgb(30, 30, 33), line = rgb(45, 45, 50), ctrl = rgb(53, 53, 59), text = rgb(236, 236, 238), sub = rgb(142, 142, 148) },
	Light    = { bg = rgb(244, 244, 247), panel = rgb(255, 255, 255), line = rgb(224, 224, 231), ctrl = rgb(231, 231, 237), text = rgb(24, 24, 30), sub = rgb(110, 110, 124) },
}
local THEME_ORDER = { "Dark", "Midnight", "Graphite", "Light" }
local ACCENTS = {
	{ "Koneko", "39147a" }, { "Violet", "7c5cff" }, { "Blue", "3b82f6" }, { "Cyan", "06b6d4" },
	{ "Emerald", "10b981" }, { "Rose", "f43f5e" }, { "Amber", "f59e0b" }, { "Mono", "d4d4d8" }, { "Rainbow", "rainbow" },
}
local FONTS = {
	["Builder Sans"] = "rbxasset://fonts/families/BuilderSans.json",
	["Gotham"]       = "rbxasset://fonts/families/GothamSSm.json",
	["Montserrat"]   = "rbxasset://fonts/families/Montserrat.json",
	["Roboto"]       = "rbxasset://fonts/families/Roboto.json",
	["Ubuntu"]       = "rbxasset://fonts/families/Ubuntu.json",
}
local FONT_ORDER = { "Builder Sans", "Gotham", "Montserrat", "Roboto", "Ubuntu" }
local RADII = { Sharp = 2, Soft = 6, Round = 10 }
local KEYS = { "Insert", "RightShift", "RightControl", "RightAlt", "Home", "End", "Delete", "PageUp", "PageDown", "F1", "F2", "F3", "F4" }
local PALETTE = {
	white = rgb(245, 245, 250), blue = rgb(59, 130, 246), cyan = rgb(34, 211, 238), green = rgb(74, 222, 128),
	yellow = rgb(250, 204, 21), orange = rgb(251, 146, 60), pink = rgb(244, 114, 182), red = rgb(248, 113, 113),
}
local ORDER = { "white", "blue", "cyan", "green", "yellow", "orange", "pink", "red" }

local T = {}
local function lum(c) return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B end
local function computeTheme()
	for k, v in pairs(THEMES[cfg.theme] or THEMES.Dark) do T[k] = v end
	local ok, a = pcall(Color3.fromHex, cfg.accent)
	a = ok and a or Color3.fromHex("39147a")
	if cfg.accent == "rainbow" then a = Color3.fromHSV((os.clock() * 0.08) % 1, 0.62, 1) end
	T.acc = a
	T.dark = lum(T.bg) < 0.5
	if T.dark then
		T.accHi = lum(a) < 0.45 and a:Lerp(WHITE, 0.45) or a
	else
		T.accHi = lum(a) > 0.55 and a:Lerp(BLACK, 0.4) or a
	end
	T.onAcc = lum(a) > 0.6 and rgb(18, 18, 22) or WHITE
	T.white = WHITE
end
computeTheme()
local function swatch(name) if name == "accent" then return T.accHi end return PALETTE[name] or WHITE end
local function colorOptions()
	local o = { { value = "accent", label = "Accent", color = T.accHi } }
	for _, n in ipairs(ORDER) do o[#o + 1] = { value = n, label = n:sub(1, 1):upper() .. n:sub(2), color = PALETTE[n] } end
	return o
end

--// themed instance factory: colour props take role names, FontFace takes a FontWeight
-- strong tables on purpose: weak-keyed Instance tables get cleared by GC while the Instance is alive
local paints, fonts, corners = {}, {}, {}
local COLOR_PROPS = { BackgroundColor3 = true, TextColor3 = true, Color = true, ImageColor3 = true, ScrollBarImageColor3 = true, PlaceholderColor3 = true }
local function fontFamily() return FONTS[cfg.font] or FONTS["Builder Sans"] end
local function new(class, props, kids)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v
		elseif COLOR_PROPS[k] and type(v) == "string" then
			paints[o] = paints[o] or {}
			paints[o][k] = v
			o[k] = T[v]
		elseif k == "FontFace" and typeof(v) == "EnumItem" then
			fonts[o] = v
			o.FontFace = Font.new(fontFamily(), v)
		else o[k] = v end
	end
	for _, c in ipairs(kids or {}) do c.Parent = o end
	if parent then o.Parent = parent end
	return o
end
local function radius(spec)
	if spec.pill then return UDim.new(0, cfg.corners == "Sharp" and 2 or spec.pill) end
	return UDim.new(0, math.floor((RADII[cfg.corners] or 6) * spec.m + 0.5))
end
local function corner(m, pill)
	local c = Instance.new("UICorner")
	corners[c] = { m = m or 1, pill = pill }
	c.CornerRadius = radius(corners[c])
	return c
end
local function stroke(role, t, tr)
	return new("UIStroke", { Color = role or "line", Thickness = t or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local function pad(l, r, t, b)
	return new("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingRight = UDim.new(0, r or l), PaddingTop = UDim.new(0, t or l), PaddingBottom = UDim.new(0, b or t or l) })
end
local function tween(o, t, p, style)
	if not cfg.anim then for k, v in pairs(p) do o[k] = v end return nil end
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), p)
	tw:Play()
	return tw
end
local function label(parent, str, props)
	local p = { BackgroundTransparency = 1, FontFace = Enum.FontWeight.Medium, Text = str, TextSize = 14, TextColor3 = "text",
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, Parent = parent }
	for k, v in pairs(props or {}) do p[k] = v end
	return new("TextLabel", p)
end
local function NS(points)
	local kp = {}
	for _, pnt in ipairs(points) do kp[#kp + 1] = NumberSequenceKeypoint.new(pnt[1], pnt[2]) end
	return NumberSequence.new(kp)
end

-- shine: soft top-down gloss overlay. must be created before the element's other children so text stays on top.
local function gloss(parent, m, pill, strength)
	local f = new("Frame", { BackgroundColor3 = WHITE, Size = UDim2.fromScale(1, 1), Parent = parent }, { corner(m, pill) })
	new("UIGradient", { Rotation = 90, Transparency = NS({ { 0, 1 - (strength or 0.07) }, { 0.55, 1 }, { 1, 1 } }), Parent = f })
	return f
end
-- shine: diagonal light sweep, returns a trigger
local function sweep(parent, m, pill)
	local f = new("Frame", { BackgroundColor3 = WHITE, BackgroundTransparency = 0, Size = UDim2.fromScale(1, 1), Parent = parent }, { corner(m, pill) })
	local g = new("UIGradient", { Rotation = 18, Offset = Vector2.new(-1.2, 0),
		Transparency = NS({ { 0, 1 }, { 0.38, 1 }, { 0.5, 0.82 }, { 0.62, 1 }, { 1, 1 } }), Parent = f })
	return function()
		if not cfg.anim then return end
		g.Offset = Vector2.new(-1.2, 0)
		tween(g, 0.65, { Offset = Vector2.new(1.2, 0) }, Enum.EasingStyle.Sine)
	end
end

--// root
local guiParent = (gethui and gethui()) or game:GetService("CoreGui")
local gui = new("ScreenGui", { Name = TAG, ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 1000, Parent = guiParent })

local W, H, SIDE, HEAD = 780, 540, 204, 70
local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(W, H), Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2), Visible = false, ZIndex = 1, Parent = gui })
local holderScale = new("UIScale", { Scale = cfg.scale / 100, Parent = holder })
do -- soft drop shadow: stacked rounded layers, faded with the window
	local sh = new("CanvasGroup", { Name = "Shadow", BackgroundTransparency = 1, GroupTransparency = 1, Position = UDim2.fromOffset(-40, -28), Size = UDim2.new(1, 80, 1, 80), ZIndex = 0, Parent = holder })
	for i = 1, 8 do
		local inset = 40 - i * 5
		new("Frame", { BackgroundColor3 = BLACK, BackgroundTransparency = 0.955, Position = UDim2.fromOffset(inset, inset - 8 + i), Size = UDim2.new(1, -inset * 2, 1, -inset * 2), ZIndex = 0, Parent = sh }, { corner(1.8 + (8 - i) * 0.6) })
	end
end
local win = new("CanvasGroup", { BackgroundColor3 = "bg", Size = UDim2.fromScale(1, 1), GroupTransparency = 1, Parent = holder }, { corner(1.8) })
local borderStroke = stroke("line", 1, 1)
new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 10, Parent = holder }, { corner(1.8), borderStroke })
local modal = new("TextButton", { Modal = true, BackgroundTransparency = 1, Text = "", Size = UDim2.fromOffset(0, 0), Parent = holder })

-- background: tiled cat pattern, accent glow, top highlight
local pattern = new("ImageLabel", { BackgroundTransparency = 1, Image = TILE or "", ImageColor3 = "accHi", ScaleType = Enum.ScaleType.Tile,
	TileSize = UDim2.fromOffset(112, 112), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.7, 1.9),
	Rotation = -10, Parent = win })
local function applyPattern()
	pattern.Visible = cfg.pattern and TILE ~= nil
	pattern.ImageTransparency = 1 - cfg.patternAlpha / 100
end
local glow = new("Frame", { BackgroundColor3 = "acc", Size = UDim2.new(1, 0, 0, 220), Parent = win })
new("UIGradient", { Rotation = 90, Transparency = NS({ { 0, 0.8 }, { 1, 1 } }), Parent = glow })
new("Frame", { BackgroundColor3 = WHITE, BackgroundTransparency = 0.94, Size = UDim2.new(1, 0, 0, 1), ZIndex = 5, Parent = win })

--// sidebar
local side = new("Frame", { BackgroundColor3 = "panel", BackgroundTransparency = 0.25, Size = UDim2.new(0, SIDE, 1, 0), Parent = win })
new("Frame", { BackgroundColor3 = "line", Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), Parent = side })
local brand = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, HEAD), Parent = side })
local logo = new("ImageLabel", { BackgroundTransparency = 1, Image = LOGO or "", ImageColor3 = "accHi", Size = UDim2.fromOffset(30, 27),
	Position = UDim2.new(0, 20, 0.5, -14), Parent = brand })
if not LOGO then new("Frame", { BackgroundColor3 = "accHi", Size = UDim2.fromOffset(10, 10), Position = UDim2.new(0, 30, 0.5, -5), Parent = brand }, { corner(0.4) }) end
label(brand, "koneko", { FontFace = Enum.FontWeight.Bold, TextSize = 20, Position = UDim2.fromOffset(60, 15), Size = UDim2.new(1, -60, 0, 22) })
label(brand, "rivals suite", { FontFace = Enum.FontWeight.Regular, TextSize = 12, TextColor3 = "sub", Position = UDim2.fromOffset(60, 37), Size = UDim2.new(1, -60, 0, 14) })
new("Frame", { BackgroundColor3 = "line", Position = UDim2.fromOffset(16, HEAD), Size = UDim2.new(1, -32, 0, 1), Parent = side })
local nav = new("ScrollingFrame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, HEAD + 10), Size = UDim2.new(1, 0, 1, -(HEAD + 10) - 64),
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0, Parent = side }, {
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }), pad(10, 10, 0, 8),
})
local prof = new("Frame", { BackgroundColor3 = "ctrl", BackgroundTransparency = 0.4, Size = UDim2.new(1, -20, 0, 46), Position = UDim2.new(0, 10, 1, -56), Parent = side }, { corner(1.2) })
gloss(prof, 1.2)
local avatar = new("ImageLabel", { BackgroundColor3 = "ctrl", Size = UDim2.fromOffset(30, 30), Position = UDim2.new(0, 8, 0.5, -15), Parent = prof }, { corner(nil, 15), stroke("accHi", 1.5) })
local profName = label(prof, lp.DisplayName, { FontFace = Enum.FontWeight.SemiBold, TextSize = 13, Position = UDim2.fromOffset(46, 7), Size = UDim2.new(1, -54, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd })
label(prof, "@" .. lp.Name, { FontFace = Enum.FontWeight.Regular, TextSize = 11, TextColor3 = "sub", Position = UDim2.fromOffset(46, 23), Size = UDim2.new(1, -54, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd })
task.spawn(function()
	local ok, img = pcall(Players.GetUserThumbnailAsync, Players, lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
	if ok and avatar.Parent then avatar.Image = img end
end)

--// content
local content = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(SIDE, 0), Size = UDim2.new(1, -SIDE, 1, 0), Parent = win })
local head = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, HEAD), Parent = content })
local hTitle = label(head, "", { FontFace = Enum.FontWeight.Bold, TextSize = 22, Position = UDim2.fromOffset(28, 14), Size = UDim2.new(1, -100, 0, 26) })
local hSub = label(head, "", { FontFace = Enum.FontWeight.Regular, TextSize = 12, TextColor3 = "sub", Position = UDim2.fromOffset(28, 40), Size = UDim2.new(1, -100, 0, 14) })
local closeBtn = new("TextButton", { AutoButtonColor = false, Text = "×", FontFace = Enum.FontWeight.Medium, TextSize = 20, TextColor3 = "sub", BackgroundColor3 = "ctrl",
	BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0), Size = UDim2.fromOffset(28, 28), Parent = head }, { corner(1) })
bind(closeBtn.MouseEnter, function() tween(closeBtn, .12, { BackgroundTransparency = 0 }) end)
bind(closeBtn.MouseLeave, function() tween(closeBtn, .12, { BackgroundTransparency = 1 }) end)
new("Frame", { BackgroundColor3 = "line", Position = UDim2.fromOffset(28, HEAD), Size = UDim2.new(1, -56, 0, 1), Parent = content })
local pagesRoot = new("Frame", { BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(0, HEAD + 1), Size = UDim2.new(1, 0, 1, -(HEAD + 1)), Parent = content })

--// toasts
local toastRoot = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -18), Size = UDim2.fromOffset(300, 300), Parent = gui }, {
	new("UIListLayout", { Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder }),
})
local function toast(msg)
	local t = new("CanvasGroup", { BackgroundColor3 = "panel", GroupTransparency = 1, Size = UDim2.fromOffset(290, 42), LayoutOrder = nextOrder(), Parent = toastRoot }, { corner(1.2) })
	gloss(t, 1.2, nil, 0.06)
	new("Frame", { BackgroundColor3 = "accHi", Size = UDim2.new(0, 3, 1, 0), Parent = t })
	if LOGO then new("ImageLabel", { BackgroundTransparency = 1, Image = LOGO, ImageColor3 = "accHi", Size = UDim2.fromOffset(18, 16), Position = UDim2.new(0, 14, 0.5, -8), Parent = t }) end
	label(t, msg, { TextSize = 13, Position = UDim2.fromOffset(LOGO and 40 or 16, 0), Size = UDim2.new(1, -(LOGO and 50 or 26), 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
	tween(t, .2, { GroupTransparency = 0 })
	task.delay(2.8, function()
		if not t.Parent then return end
		local tw = tween(t, .25, { GroupTransparency = 1 })
		if tw then tw.Completed:Wait() end
		t:Destroy()
	end)
end

--// dropdown popup (one at a time, floats above the window)
-- full-screen click catcher under the popup: closes it on any outside click without coordinate math
-- (the executor's ScreenGui origin is offset by the topbar inset, so mouse-vs-AbsolutePosition checks drift)
local catcher = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 49, Visible = false, Parent = gui })
local popup, popupAnchor, popupOnClose
local function closePopup()
	local cb = popupOnClose
	popupOnClose = nil
	catcher.Visible = false
	if popup then popup:Destroy() popup = nil end
	popupAnchor = nil
	if cb then cb() end
end
bind(catcher.MouseButton1Down, closePopup)
bind(catcher.MouseButton2Down, closePopup)
local function openPopup(anchor, options, current, onPick, searchable, onClose)
	closePopup()
	popupAnchor, popupOnClose = anchor, onClose
	catcher.Visible = true
	local sc = cfg.scale / 100
	local width = anchor.AbsoluteSize.X / sc
	local ROW, MAXH = 28, 252
	local top = searchable and 40 or 0
	local frame = new("Frame", { BackgroundColor3 = "panel", Size = UDim2.fromOffset(width, 40), ZIndex = 50, Parent = gui }, { corner(1), stroke("line"), new("UIScale", { Scale = sc }) })
	popup = frame
	gloss(frame, 1, nil, 0.05)
	local scroll = new("ScrollingFrame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, top), Size = UDim2.new(1, 0, 1, -top), CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, ScrollBarImageColor3 = "accHi", Parent = frame }, {
		new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }), pad(4, 4, 4, 4),
	})
	local function place(h)
		-- convert absolute coords into the ScreenGui's own offset space
		local o = gui.AbsolutePosition
		local ap, as = anchor.AbsolutePosition - o, anchor.AbsoluteSize
		local below = ap.Y + as.Y + 4
		if below + h * sc > gui.AbsoluteSize.Y - 8 then
			frame.AnchorPoint, frame.Position = Vector2.new(0, 1), UDim2.fromOffset(ap.X, ap.Y - 4)
		else
			frame.AnchorPoint, frame.Position = Vector2.new(0, 0), UDim2.fromOffset(ap.X, below)
		end
		frame.Size = UDim2.fromOffset(width, h)
	end
	local function build(q)
		for _, c in ipairs(scroll:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		local n = 0
		for i, o in ipairs(options) do
			if q == "" or string.find(string.lower(o.label), q, 1, true) then
				n += 1
				local sel = o.value == current
				local b = new("TextButton", { AutoButtonColor = false, Text = "", BackgroundColor3 = "ctrl", BackgroundTransparency = sel and 0 or 1,
					Size = UDim2.new(1, 0, 0, ROW), LayoutOrder = i, Parent = scroll }, { corner(0.7) })
				if o.color then
					new("Frame", { BackgroundColor3 = o.color, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(8, 8), Parent = b }, { corner(nil, 4) })
				end
				label(b, o.label, { TextSize = 13, TextColor3 = sel and "accHi" or "text", Position = UDim2.fromOffset(o.color and 26 or 10, 0),
					Size = UDim2.new(1, -46, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
				if sel then
					new("Frame", { BackgroundColor3 = "accHi", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(6, 6), Parent = b }, { corner(nil, 3) })
				else
					b.MouseEnter:Connect(function() tween(b, .1, { BackgroundTransparency = 0 }) end)
					b.MouseLeave:Connect(function() tween(b, .1, { BackgroundTransparency = 1 }) end)
				end
				b.MouseButton1Click:Connect(function() onPick(o.value) closePopup() end)
			end
		end
		if n == 0 then
			label(scroll, "no results", { TextSize = 13, TextColor3 = "sub", Size = UDim2.new(1, 0, 0, ROW), TextXAlignment = Enum.TextXAlignment.Center })
			n = 1
		end
		place(math.min(n * (ROW + 2) + 8, MAXH) + top)
	end
	if searchable then
		local sb = new("TextBox", { BackgroundColor3 = "bg", Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 28), Text = "", PlaceholderText = "search",
			PlaceholderColor3 = "sub", TextColor3 = "text", TextSize = 13, FontFace = Enum.FontWeight.Medium, ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left, Parent = frame }, { corner(0.8), pad(9, 9, 0, 0), stroke("line") })
		sb:GetPropertyChangedSignal("Text"):Connect(function() build(string.lower(sb.Text)) end)
		task.defer(function() if sb.Parent then sb:CaptureFocus() end end)
	end
	build("")
end

--// sidebar navigation: collapsible groups, each item owns a page
local pages, navItems, groups, currentPage = {}, {}, {}, nil
local function renderNav()
	for id, it in pairs(navItems) do
		local on = id == currentPage
		it.btn.BackgroundTransparency = on and 0 or 1
		it.bar.BackgroundTransparency = on and 0 or 1
		it.lbl.TextColor3 = on and T.text or T.sub
		it.shine.Visible = on
	end
end
refreshers[#refreshers + 1] = renderNav
local function selectPage(id)
	if currentPage == id then return end
	closePopup()
	currentPage = id
	for pid, pg in pairs(pages) do pg.frame.Visible = pid == id end
	local pg = pages[id]
	hTitle.Text, hSub.Text = pg.title, pg.group
	pg.frame.Position = UDim2.fromOffset(0, 8)
	tween(pg.frame, .28, { Position = UDim2.fromOffset(0, 0) })
	renderNav()
	if navItems[id] then navItems[id].sweep() end
end
local function ScrollPage()
	local s = new("ScrollingFrame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 2, ScrollBarImageColor3 = "accHi", Visible = false, Parent = pagesRoot }, {
		new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }), pad(28, 28, 6, 24),
	})
	bind(s:GetPropertyChangedSignal("CanvasPosition"), closePopup)
	return s
end
local function Group(name)
	local g = { open = true, n = 0, name = name }
	local frame = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), ClipsDescendants = true, LayoutOrder = nextOrder(), Parent = nav })
	g.frame = frame
	local hbtn = new("TextButton", { AutoButtonColor = false, Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), Parent = frame })
	label(hbtn, string.upper(name), { FontFace = Enum.FontWeight.Bold, TextSize = 11, TextColor3 = "sub", Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -40, 1, 0) })
	local chev = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(10, 6), Parent = hbtn })
	new("Frame", { BackgroundColor3 = "sub", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(7, 2), Rotation = 40, Parent = chev })
	new("Frame", { BackgroundColor3 = "sub", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(7, 3), Size = UDim2.fromOffset(7, 2), Rotation = -40, Parent = chev })
	local box = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = frame }, {
		new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local function height() return 30 + (g.open and g.n * 34 or 0) end
	local function layout(anim)
		if anim then tween(frame, .25, { Size = UDim2.new(1, 0, 0, height()) }) tween(chev, .2, { Rotation = g.open and 0 or -90 })
		else frame.Size = UDim2.new(1, 0, 0, height()) chev.Rotation = g.open and 0 or -90 end
	end
	bind(hbtn.MouseButton1Click, function() g.open = not g.open layout(true) end)
	function g.Item(title)
		g.n += 1
		local id = name .. "/" .. title
		local btn = new("TextButton", { AutoButtonColor = false, Text = "", BackgroundColor3 = "ctrl", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32),
			LayoutOrder = g.n, Parent = box }, { corner(1) })
		local shine = gloss(btn, 1, nil, 0.08)
		local sw = sweep(btn, 1)
		local bar = new("Frame", { BackgroundColor3 = "accHi", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(3, 16), Parent = btn }, { corner(nil, 2) })
		local lbl = label(btn, title, { TextSize = 14, TextColor3 = "sub", Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -20, 1, 0) })
		navItems[id] = { btn = btn, bar = bar, lbl = lbl, shine = shine, sweep = sw }
		bind(btn.MouseButton1Click, function() selectPage(id) end)
		bind(btn.MouseEnter, function() if currentPage ~= id then tween(lbl, .12, { TextColor3 = T.text }) end end)
		bind(btn.MouseLeave, function() if currentPage ~= id then tween(lbl, .12, { TextColor3 = T.sub }) end end)
		local page = ScrollPage()
		pages[id] = { frame = page, title = title, group = name }
		layout(false)
		return page, id
	end
	groups[#groups + 1] = g
	return g
end

--// components
local function accessor(key)
	if type(key) == "table" then return key.get, key.set end
	return function() return cfg[key] end, function(v) cfg[key] = v end
end

-- rows land in the page's current section card
local cardOf = {}
local function row(page, title, desc)
	local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, desc and 58 or 48), LayoutOrder = nextOrder(), Parent = cardOf[page] or page })
	new("Frame", { BackgroundColor3 = "line", BackgroundTransparency = 0.35, Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), Parent = f })
	if desc then
		label(f, title, { Position = UDim2.fromOffset(0, 11), Size = UDim2.new(1, -244, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd })
		label(f, desc, { FontFace = Enum.FontWeight.Regular, TextSize = 12, TextColor3 = "sub", Position = UDim2.fromOffset(0, 31), Size = UDim2.new(1, -244, 0, 15), TextTruncate = Enum.TextTruncate.AtEnd })
	else
		label(f, title, { Size = UDim2.new(1, -244, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
	end
	return f
end

local function Section(page, title)
	local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = nextOrder(), Parent = page })
	new("Frame", { BackgroundColor3 = "accHi", Position = UDim2.fromOffset(2, 21), Size = UDim2.fromOffset(6, 6), Parent = f }, { corner(nil, 3) })
	label(f, string.upper(title), { FontFace = Enum.FontWeight.Bold, TextSize = 11, TextColor3 = "sub", Position = UDim2.fromOffset(16, 16), Size = UDim2.new(1, -16, 0, 16) })
	local card = new("Frame", { BackgroundColor3 = "panel", BackgroundTransparency = 0.15, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = nextOrder(), Parent = page }, {
		corner(1.6), pad(16, 16, 2, 2), new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
		new("UIGradient", { Rotation = 90, Transparency = NS({ { 0, 0 }, { 1, 0.35 } }) }),
	})
	stroke("line").Parent = card
	cardOf[page] = card
	return card
end

local function Toggle(page, title, desc, key, cb)
	local get, set = accessor(key)
	local f = row(page, title, desc)
	local track = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(38, 20), Parent = f }, { corner(nil, 10) })
	gloss(track, nil, 10, 0.18)
	local sw = sweep(track, nil, 10)
	local knob = new("Frame", { BackgroundColor3 = WHITE, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(14, 14), Parent = track }, { corner(nil, 7) })
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(WHITE, rgb(222, 222, 230)), Parent = knob })
	local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = f })
	local function render(anim)
		local on = get() == true
		paints[track] = { BackgroundColor3 = on and "acc" or "ctrl" }
		local a = { BackgroundColor3 = on and T.acc or T.ctrl }
		local b = { Position = on and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }
		if anim then tween(track, .18, a) tween(knob, .18, b, Enum.EasingStyle.Back)
		else track.BackgroundColor3, knob.Position = a.BackgroundColor3, b.Position end
	end
	bind(hit.MouseButton1Click, function()
		set(not (get() == true))
		render(true)
		if get() then sw() end
		if cb then cb(get()) end
	end)
	render(false)
	refreshers[#refreshers + 1] = function() render(false) end
end

local function Slider(page, title, key, min, max, step, suffix, cb)
	local f = row(page, title)
	local box = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(228, 22), Parent = f })
	local valBox = new("Frame", { BackgroundColor3 = "ctrl", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(52, 22), Parent = box }, { corner(0.8) })
	gloss(valBox, 0.8, nil, 0.07)
	local val = label(valBox, "", { TextSize = 12, FontFace = Enum.FontWeight.SemiBold, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1) })
	local bar = new("Frame", { BackgroundColor3 = "ctrl", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, -66, 0, 5), Parent = box }, { corner(nil, 3) })
	local fill = new("Frame", { BackgroundColor3 = "accHi", Size = UDim2.fromScale(0, 1), Parent = bar }, { corner(nil, 3) })
	new("UIGradient", { Color = ColorSequence.new(rgb(200, 200, 200), WHITE), Parent = fill })
	local knob = new("Frame", { BackgroundColor3 = WHITE, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(14, 14), ZIndex = 2, Parent = bar }, { corner(nil, 7), stroke("accHi", 2) })
	local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -6, 0.5, 0), Size = UDim2.new(1, 12, 0, 24), ZIndex = 3, Parent = bar })
	local function fmt(v) return step < 1 and string.format("%.1f", v) or tostring(math.floor(v + 0.5)) end
	local function render(anim)
		local r = (cfg[key] - min) / (max - min)
		if anim then tween(fill, .08, { Size = UDim2.fromScale(r, 1) }) tween(knob, .08, { Position = UDim2.fromScale(r, 0.5) })
		else fill.Size, knob.Position = UDim2.fromScale(r, 1), UDim2.fromScale(r, 0.5) end
		val.Text = fmt(cfg[key]) .. (suffix or "")
	end
	local dragging = false
	local function set(x)
		local r = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		local v = math.clamp(math.floor((min + r * (max - min)) / step + 0.5) * step, min, max)
		if v ~= cfg[key] then cfg[key] = v render(true) if cb then cb(v) end end
	end
	bind(hit.InputBegan, function(i)
		if i.UserInputType == MB1 then dragging = true set(i.Position.X) tween(knob, .1, { Size = UDim2.fromOffset(17, 17) }) end
	end)
	bind(UIS.InputChanged, function(i) if dragging and i.UserInputType == MOVE then set(i.Position.X) end end)
	bind(UIS.InputEnded, function(i)
		if dragging and i.UserInputType == MB1 then dragging = false tween(knob, .1, { Size = UDim2.fromOffset(14, 14) }) end
	end)
	render(false)
	refreshers[#refreshers + 1] = function() render(false) end
end

-- spec: options() -> { {value, label, color?} }, get(), set(v), search?, fallback?(v) -> label, color
local function Dropdown(page, title, desc, spec)
	local f = row(page, title, desc)
	local box = new("TextButton", { AutoButtonColor = false, Text = "", BackgroundColor3 = "ctrl", BackgroundTransparency = 0.35, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(228, 32), Parent = f }, { corner(1) })
	gloss(box, 1, nil, 0.08)
	local sw = sweep(box, 1)
	local st = stroke("line") st.Parent = box
	local dot = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(8, 8), Visible = false, Parent = box }, { corner(nil, 4) })
	local val = label(box, "", { TextSize = 13, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -46, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
	local chev = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -18, 0.5, 0), Size = UDim2.fromOffset(10, 6), Parent = box })
	new("Frame", { BackgroundColor3 = "sub", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(7, 2), Rotation = 40, Parent = chev })
	new("Frame", { BackgroundColor3 = "sub", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(7, 3), Size = UDim2.fromOffset(7, 2), Rotation = -40, Parent = chev })
	local function render()
		local v = spec.get()
		local hit
		for _, o in ipairs(spec.options()) do if o.value == v then hit = o break end end
		local text, color
		if hit then text, color = hit.label, hit.color
		elseif spec.fallback then text, color = spec.fallback(v)
		else text = tostring(v) end
		val.Text = text
		dot.Visible = color ~= nil
		if color then dot.BackgroundColor3 = color end
		val.Position = UDim2.fromOffset(color and 28 or 12, 0)
	end
	local isOpen = false
	bind(box.MouseButton1Click, function()
		if popup and popupAnchor == box then closePopup() return end
		isOpen = true
		tween(chev, .15, { Rotation = 180 })
		st.Color = T.accHi
		openPopup(box, spec.options(), spec.get(), function(v) spec.set(v) render() end, spec.search, function()
			isOpen = false
			tween(chev, .15, { Rotation = 0 })
			st.Color = T.line
		end)
	end)
	bind(box.MouseEnter, function() if not isOpen then st.Color = T.sub sw() end end)
	bind(box.MouseLeave, function() if not isOpen then st.Color = T.line end end)
	render()
	refreshers[#refreshers + 1] = render
end

local function Input(page, title, key, placeholder, cb)
	local get, set = accessor(key)
	local f = row(page, title)
	local box = new("TextBox", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(228, 32), BackgroundColor3 = "bg",
		BackgroundTransparency = 0.2, FontFace = Enum.FontWeight.Medium, TextSize = 13, TextColor3 = "text", PlaceholderText = placeholder, PlaceholderColor3 = "sub",
		Text = get(), ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, Parent = f }, { corner(1), pad(12, 12, 0, 0) })
	local st = stroke("line") st.Parent = box
	bind(box.Focused, function() st.Color = T.accHi end)
	bind(box.FocusLost, function()
		st.Color = T.line
		set(box.Text)
		if cb then cb(get()) end
		box.Text = get()
	end)
	refreshers[#refreshers + 1] = function() box.Text = get() end
end

local function Buttons(page, list)
	local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 56), LayoutOrder = nextOrder(), Parent = cardOf[page] or page })
	local n = #list
	for i, b in ipairs(list) do
		local ghost = b[3] == "ghost"
		local btn = new("TextButton", { AutoButtonColor = false, Text = "", BackgroundColor3 = ghost and "ctrl" or "acc", BackgroundTransparency = ghost and 0.35 or 0,
			AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(1 / n, -8 * (n - 1) / n, 0, 36), Position = UDim2.new((i - 1) / n, (i - 1) * 8 / n, 0.5, 0), Parent = f }, { corner(1) })
		gloss(btn, 1, nil, ghost and 0.07 or 0.16)
		local sw = sweep(btn, 1)
		stroke(ghost and "line" or "accHi", 1, ghost and 0 or 0.4).Parent = btn
		label(btn, b[1], { FontFace = Enum.FontWeight.SemiBold, TextSize = 14, TextColor3 = ghost and "text" or "onAcc", TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1) })
		local sc = new("UIScale", { Parent = btn })
		bind(btn.MouseEnter, function() sw() end)
		bind(btn.MouseButton1Down, function() tween(sc, .08, { Scale = 0.97 }) end)
		bind(btn.MouseButton1Up, function() tween(sc, .12, { Scale = 1 }) end)
		bind(btn.MouseLeave, function() tween(sc, .12, { Scale = 1 }) end)
		bind(btn.MouseButton1Click, b[2])
	end
end

local function Note(page, title, value)
	local f = row(page, title)
	label(f, value, { FontFace = Enum.FontWeight.Regular, TextSize = 13, TextColor3 = "sub", TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 228, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
end

--// features: grading / fov / lighting
local cc = new("ColorCorrectionEffect", { Name = TAG, Enabled = false, Parent = Lighting })
local function applyGrade()
	cc.Enabled = cfg.gradeOn
	cc.Saturation, cc.Contrast = cfg.sat / 100, cfg.con / 100
	cc.TintColor = swatch(cfg.tint):Lerp(WHITE, 0.72)
end

local origFov
local function onFov(on)
	local cam = workspace.CurrentCamera
	if on then origFov = cam and cam.FieldOfView or 70
	elseif origFov and cam then cam.FieldOfView = origFov end
end

-- tracks the game's own value so it can be offset per frame and restored on release
local function tracker(prop, isColor)
	local base, last
	local function differs(a, b)
		if isColor then return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) > 1e-3 end
		return math.abs(a - b) > 1e-3
	end
	return function(active, compute)
		local cur = Lighting[prop]
		local changed = last == nil or differs(cur, last)
		if changed then base = cur end
		if active then
			Lighting[prop] = compute(base)
			last = Lighting[prop]
		elseif last ~= nil then
			if not changed then Lighting[prop] = base end
			last = nil
		end
	end
end
local trExp, trBri = tracker("ExposureCompensation"), tracker("Brightness")
local trAmb, trOut = tracker("Ambient", true), tracker("OutdoorAmbient", true)
local trClock = tracker("ClockTime")
local function lightingStep()
	local on = cfg.darkOn
	local d = cfg.dark / 100
	trExp(on, function(b) return b - d * 2.5 end)
	trBri(on, function(b) return b * (1 - d * 0.6) end)
	trAmb(on, function(b) return b:Lerp(BLACK, d * 0.85) end)
	trOut(on, function(b) return b:Lerp(BLACK, d * 0.85) end)
	trClock(cfg.clockOn, function() return cfg.clock end)
end

--// features: crosshair / stats / ui / name
local xh = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(1, 1), Visible = false, Parent = gui })
local xparts = {}
for i = 1, 5 do
	local s = Instance.new("UIStroke") s.Color = BLACK s.Transparency = 0.5
	xparts[i] = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Parent = xh }, { s })
end
local function applyX()
	xh.Visible = cfg.xOn
	local s, g, t, c = cfg.xSize, cfg.xGap, cfg.xThick, swatch(cfg.xColor)
	local off = g + s / 2
	local defs = { { t, s, 0, -off }, { t, s, 0, off }, { s, t, -off, 0 }, { s, t, off, 0 } }
	for i = 1, 4 do
		local p, d = xparts[i], defs[i]
		p.Size, p.Position, p.BackgroundColor3, p.Visible = UDim2.fromOffset(d[1], d[2]), UDim2.new(0.5, d[3], 0.5, d[4]), c, s > 0
	end
	local dot = xparts[5]
	dot.Size, dot.Position, dot.BackgroundColor3, dot.Visible = UDim2.fromOffset(math.max(2, t), math.max(2, t)), UDim2.fromScale(0.5, 0.5), c, cfg.xDot
end

local pill = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 60), Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = "panel", BackgroundTransparency = 0.05, Visible = false, Parent = gui }, { corner(1), stroke("line"), pad(12, 12, 0, 0) })
gloss(pill, 1, nil, 0.06)
local statLbl = label(pill, "", { RichText = true, TextSize = 13, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0) })
local function applyStats() pill.Visible = cfg.stats end

local hiddenGuis = {}
local function applyHide()
	local pg = lp:FindFirstChildOfClass("PlayerGui")
	if cfg.hideUI and pg then
		for _, g in ipairs(pg:GetChildren()) do
			if g:IsA("ScreenGui") and g.Enabled then hiddenGuis[g] = true g.Enabled = false end
		end
	else
		for g in pairs(hiddenGuis) do if g.Parent then g.Enabled = true end end
		table.clear(hiddenGuis)
	end
	pcall(StarterGui.SetCore, StarterGui, "TopbarEnabled", not cfg.hideUI)
end

local function applyName()
	if cfg.name == "" then return end
	pcall(function() lp.DisplayName = cfg.name end)
	local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.DisplayName = cfg.name end
	profName.Text = cfg.name
end
bind(lp.CharacterAdded, function() task.wait(0.6) applyName() end)
refreshers[#refreshers + 1] = applyX
refreshers[#refreshers + 1] = applyGrade
refreshers[#refreshers + 1] = applyPattern

--// skin + wrap changer (hooks ClientViewModel:Get for the local fighter only)
local tracked = setmetatable({}, { __mode = "k" })
if env.__koneko_origGet == nil then env.__koneko_origGet = rawget(CVM, "Get") or false end
local origGet = env.__koneko_origGet or RC.Get
local function isLocal(vm)
	local ci = rawget(vm, "ClientItem")
	if ci == nil then return false end
	local ok, f = pcall(function() return ci.ClientFighter end)
	if not ok or f == nil then return false end
	if f == FC.LocalFighter then return true end
	local ok2, v = pcall(function() return f.IsLocalPlayer end)
	return ok2 and v == true
end
rawset(CVM, "Get", function(self, key, ...)
	local v = origGet(self, key, ...)
	if (key ~= "Name" and key ~= "Wrap") or not isLocal(self) then return v end
	if key == "Name" then
		if type(v) ~= "string" then return v end
		local w = SKIN_TO_WEAPON[v] or v
		tracked[self] = w
		local s = cfg.skins[w]
		if s and SKIN_TO_WEAPON[s] == w then return s end
		return v
	end
	local nm = rawget(self, "Name")
	local w = tracked[self] or (type(nm) == "string" and (SKIN_TO_WEAPON[nm] or nm))
	local o = w and cfg.wraps[w]
	if o == "__none" then return nil end
	if o and CL.Cosmetics[o] then return { Name = o, Inverted = cfg.wrapInv[w] == true } end
	return v
end)
local function refreshLiveWraps()
	for vm in pairs(tracked) do
		if rawget(vm, "Data") and not rawget(vm, "_destroyed") then pcall(vm._UpdateWrap, vm) end
	end
end

--// option lists
local WEAPON_OPTS = {}
for _, w in ipairs(WEAPONS) do WEAPON_OPTS[#WEAPON_OPTS + 1] = { value = w, label = w } end
local SKIN_OPTS = {}
local function skinOptions(w)
	if not SKIN_OPTS[w] then
		local o = { { value = "", label = "Default" } }
		for _, s in ipairs(SKINS_BY_WEAPON[w] or {}) do o[#o + 1] = { value = s, label = s, color = rarityColor(s) } end
		SKIN_OPTS[w] = o
	end
	return SKIN_OPTS[w]
end
local WRAP_OPTS = { { value = "", label = "Default" }, { value = "__none", label = "No wrap" } }
for _, n in ipairs(WRAPS) do WRAP_OPTS[#WRAP_OPTS + 1] = { value = n, label = n, color = rarityColor(n) } end
local THEME_OPTS = {}
for _, n in ipairs(THEME_ORDER) do THEME_OPTS[#THEME_OPTS + 1] = { value = n, label = n, color = THEMES[n].bg:Lerp(THEMES[n].text, 0.1) } end
local ACCENT_OPTS = {}
for _, a in ipairs(ACCENTS) do ACCENT_OPTS[#ACCENT_OPTS + 1] = { value = a[2], label = a[1], color = a[2] == "rainbow" and Color3.fromHSV(0.83, 0.62, 1) or Color3.fromHex(a[2]) } end
local FONT_OPTS = {}
for _, n in ipairs(FONT_ORDER) do FONT_OPTS[#FONT_OPTS + 1] = { value = n, label = n } end
local KEY_OPTS = {}
for _, n in ipairs(KEYS) do KEY_OPTS[#KEY_OPTS + 1] = { value = n, label = n } end
local CORNER_OPTS = { { value = "Sharp", label = "Sharp" }, { value = "Soft", label = "Soft" }, { value = "Round", label = "Round" } }
local SCALE_OPTS = { { value = 90, label = "90%" }, { value = 100, label = "100%" }, { value = 110, label = "110%" }, { value = 125, label = "125%" } }

local selWeapon = WEAPONS[1]
pcall(function()
	local fav = PDC.CurrentData.Data.StatisticFavoriteWeapon
	if SKINS_BY_WEAPON[fav] then selWeapon = fav end
end)

--// theme application
local function applyTheme()
	computeTheme()
	closePopup()
	local function alive(o) return o.Parent ~= nil or o == gui end
	for obj, map in pairs(paints) do
		if alive(obj) then
			for prop, role in pairs(map) do pcall(function() obj[prop] = T[role] end) end
		else paints[obj] = nil end
	end
	local fam = fontFamily()
	for obj, w in pairs(fonts) do
		if alive(obj) then pcall(function() obj.FontFace = Font.new(fam, w) end) else fonts[obj] = nil end
	end
	for c, spec in pairs(corners) do
		if alive(c) then pcall(function() c.CornerRadius = radius(spec) end) else corners[c] = nil end
	end
	holderScale.Scale = cfg.scale / 100
	refreshAll()
end

--// World
local gWorld = Group("World")
local p = gWorld.Item("Map")
Section(p, "darkness")
Toggle(p, "Darken map", "darker exposure, survives map swaps", "darkOn")
Slider(p, "Darkness", "dark", 0, 100, 1, "%")
p = gWorld.Item("Camera")
Section(p, "field of view")
Toggle(p, "Custom FOV", "override the camera field of view", "fovOn", onFov)
Slider(p, "Field of view", "fov", 50, 120, 1, "°")
p = gWorld.Item("Lighting")
Section(p, "time")
Toggle(p, "Lock time of day", nil, "clockOn")
Slider(p, "Clock", "clock", 0, 24, 0.5, "h")
Section(p, "grading")
Toggle(p, "Colour grading", nil, "gradeOn", applyGrade)
Slider(p, "Saturation", "sat", -100, 100, 1, "%", applyGrade)
Slider(p, "Contrast", "con", -50, 50, 1, "%", applyGrade)
Dropdown(p, "Tint", nil, { options = colorOptions, get = function() return cfg.tint end, set = function(v) cfg.tint = v applyGrade() end })

--// Skins
local activeBox
local function rebuildActive()
	for _, c in ipairs(activeBox:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
	local set = {}
	for w in pairs(cfg.skins) do set[w] = true end
	for w in pairs(cfg.wraps) do set[w] = true end
	local names = {}
	for w in pairs(set) do names[#names + 1] = w end
	table.sort(names)
	if #names == 0 then
		local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48), Parent = activeBox })
		label(f, "nothing overridden yet", { FontFace = Enum.FontWeight.Regular, TextSize = 13, TextColor3 = "sub", Size = UDim2.fromScale(1, 1) })
		return
	end
	for i, w in ipairs(names) do
		local f = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48), LayoutOrder = i, Parent = activeBox })
		new("Frame", { BackgroundColor3 = "line", Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), Parent = f })
		label(f, w, { Size = UDim2.new(0.4, 0, 1, 0) })
		local parts = {}
		if cfg.skins[w] then parts[#parts + 1] = cfg.skins[w] end
		local wr = cfg.wraps[w]
		if wr then parts[#parts + 1] = (wr == "__none" and "no wrap" or wr) .. (cfg.wrapInv[w] and " (inv)" or "") end
		label(f, table.concat(parts, "  ·  "), { FontFace = Enum.FontWeight.Regular, TextSize = 13, TextColor3 = "sub", TextXAlignment = Enum.TextXAlignment.Right,
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -38, 0, 0), Size = UDim2.new(0.6, -42, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
		local x = new("TextButton", { AutoButtonColor = false, Text = "×", FontFace = Enum.FontWeight.Medium, TextSize = 18, TextColor3 = "sub", BackgroundColor3 = "ctrl",
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(28, 28), Parent = f }, { corner(1) })
		x.MouseEnter:Connect(function() tween(x, .1, { BackgroundTransparency = 0 }) end)
		x.MouseLeave:Connect(function() tween(x, .1, { BackgroundTransparency = 1 }) end)
		x.MouseButton1Click:Connect(function()
			cfg.skins[w], cfg.wraps[w], cfg.wrapInv[w] = nil, nil, nil
			rebuildActive() refreshLiveWraps() refreshAll()
			toast(w .. " back to default")
		end)
	end
end
local function overridesChanged() rebuildActive() refreshLiveWraps() refreshAll() end

local gSkins = Group("Skins")
p = gSkins.Item("Loadout")
Section(p, "weapon")
Dropdown(p, "Weapon", nil, { options = function() return WEAPON_OPTS end, get = function() return selWeapon end,
	set = function(v) selWeapon = v refreshAll() end, search = true })
Section(p, "cosmetics")
Dropdown(p, "Skin", "shows on re-equip or next round", { options = function() return skinOptions(selWeapon) end,
	get = function() return cfg.skins[selWeapon] or "" end,
	set = function(v)
		cfg.skins[selWeapon] = v ~= "" and v or nil
		overridesChanged()
		toast(selWeapon .. " → " .. (cfg.skins[selWeapon] or "default"))
	end, search = true })
Dropdown(p, "Wrap", "applies instantly", { options = function() return WRAP_OPTS end,
	get = function() return cfg.wraps[selWeapon] or "" end,
	set = function(v) cfg.wraps[selWeapon] = v ~= "" and v or nil overridesChanged() end, search = true })
Toggle(p, "Invert wrap", nil, { get = function() return cfg.wrapInv[selWeapon] == true end,
	set = function(v) cfg.wrapInv[selWeapon] = v or nil end }, overridesChanged)
p = gSkins.Item("Active")
Section(p, "overrides")
activeBox = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(), Parent = cardOf[p] or p }, {
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
})

--// Misc
local gMisc = Group("Misc")
p = gMisc.Item("Crosshair")
Section(p, "overlay")
Toggle(p, "Custom crosshair", "drawn over the game's own", "xOn", applyX)
Dropdown(p, "Colour", nil, { options = colorOptions, get = function() return cfg.xColor end, set = function(v) cfg.xColor = v applyX() end })
Section(p, "shape")
Slider(p, "Length", "xSize", 0, 20, 1, "px", applyX)
Slider(p, "Gap", "xGap", 0, 15, 1, "px", applyX)
Slider(p, "Thickness", "xThick", 1, 6, 1, "px", applyX)
Toggle(p, "Center dot", nil, "xDot", applyX)
p = gMisc.Item("HUD")
Section(p, "overlays")
Toggle(p, "Stats", "fps and ping, top right", "stats", applyStats)
Toggle(p, "Hide game UI", "clean screen for clips", "hideUI", applyHide)
p = gMisc.Item("Identity")
Section(p, "local only")
Input(p, "Display name", "name", "enter to apply", applyName)

--// Visuals
--// Visuals
do
local gVis = Group("Visuals")
p = gVis.Item("ESP")
local preview
local function pv() if preview then preview() end end
Section(p, "preview")
local pfWrap = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 264), LayoutOrder = nextOrder(), Parent = cardOf[p] or p })
local pf = new("Frame", { BackgroundColor3 = "bg", BackgroundTransparency = 0.35, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 240), Parent = pfWrap }, { corner(1.2), stroke("line") })
new("UIGradient", { Rotation = 90, Color = ColorSequence.new(WHITE, rgb(170, 170, 190)), Parent = pf })
local state = label(pf, "", { TextSize = 12, FontFace = Enum.FontWeight.SemiBold, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromOffset(-14, 10), Size = UDim2.new(1, 0, 0, 16) })
local fig = new("CanvasGroup", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(140, 215), Parent = pf })
local bodyParts = {}
local function part(x, y, w, h, round)
	local f = new("Frame", { BackgroundColor3 = "sub", BackgroundTransparency = 0.45, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Parent = fig }, round and { corner(nil, 12) } or { corner(0.5) })
	bodyParts[#bodyParts + 1] = f
	return f
end
local function line(x, y, w, h) return new("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Parent = fig }) end
local pvTrace = new("Frame", { Position = UDim2.fromOffset(70, 172), Size = UDim2.fromOffset(1, 43), Parent = fig })
part(59, 26, 22, 22, true) part(52, 50, 36, 56) part(40, 52, 10, 50) part(90, 52, 10, 50) part(52, 108, 15, 62) part(73, 108, 15, 62)
local pvBones = { line(70, 50, 1, 58), line(45, 52, 50, 1), line(45, 52, 1, 50), line(95, 52, 1, 50), line(59, 108, 22, 1), line(59, 108, 1, 62), line(81, 108, 1, 62) }
local pvDot = new("Frame", { BackgroundColor3 = Color3.fromHSV(0.0, 0.75, 1), Position = UDim2.fromOffset(67, 34), Size = UDim2.fromOffset(7, 7), Parent = fig }, { corner(nil, 4) })
local pvBox = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(29, 22), Size = UDim2.fromOffset(82, 150), Parent = fig })
local pvStroke = new("UIStroke", { Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = pvBox })
local pvName = label(fig, "Player", { TextSize = 12, TextColor3 = "text", TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 14) })
local pvDist = label(fig, "42 st", { TextSize = 12, TextColor3 = "text", TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 174), Size = UDim2.new(1, 0, 0, 14) })
local pvHpBack = new("Frame", { BackgroundColor3 = BLACK, BackgroundTransparency = 0.2, Position = UDim2.fromOffset(21, 21), Size = UDim2.fromOffset(5, 152), Parent = fig })
new("Frame", { BackgroundColor3 = Color3.fromHSV(0.25, 1, 1), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 1, 1, -1), Size = UDim2.new(1, -2, 0.7, -1), Parent = pvHpBack })
preview = function()
	local c = swatch(cfg.espColor)
	pvBox.Visible, pvName.Visible, pvDist.Visible, pvHpBack.Visible, pvTrace.Visible = cfg.espBox, cfg.espName, cfg.espDist, cfg.espHealth, cfg.espTracer
	pvDot.Visible = cfg.espHeadDot
	pvStroke.Color, pvTrace.BackgroundColor3 = c, c
	for _, b in ipairs(pvBones) do b.BackgroundColor3, b.Visible = c, cfg.espSkeleton end
	for _, f in ipairs(bodyParts) do
		f.BackgroundColor3 = cfg.espChams and c or T.sub
		f.BackgroundTransparency = cfg.espChams and cfg.espChamsFill / 100 or 0.45
	end
	fig.GroupTransparency = cfg.espOn and 0 or 0.65
	state.Text = cfg.espOn and "ESP on" or "ESP off"
	state.TextColor3 = cfg.espOn and T.accHi or T.sub
end
refreshers[#refreshers + 1] = preview
Section(p, "players")
Toggle(p, "ESP", "draws overlays on other players", "espOn", pv)
Toggle(p, "Box", nil, "espBox", pv)
Toggle(p, "Name", nil, "espName", pv)
Toggle(p, "Health bar", nil, "espHealth", pv)
Toggle(p, "Distance", nil, "espDist", pv)
Toggle(p, "Tracers", "line from the bottom of the screen", "espTracer", pv)
Toggle(p, "Skeleton", "bones drawn on the body", "espSkeleton", pv)
Toggle(p, "Head dot", nil, "espHeadDot", pv)
Toggle(p, "Chams", "glow through walls", "espChams", pv)
Slider(p, "Chams fill", "espChamsFill", 0, 100, 5, "%", pv)
Toggle(p, "Team check", "skip players on your own team", "espTeam")
Dropdown(p, "Colour", nil, { options = colorOptions, get = function() return cfg.espColor end, set = function(v) cfg.espColor = v pv() end })
Slider(p, "Max distance", "espMaxDist", 50, 3000, 50, "")
p = gVis.Item("Radar")
Section(p, "radar")
Toggle(p, "Radar", "players around you, needs ESP", "espRadar")
Slider(p, "Size", "espRadarSize", 80, 260, 10, "px")
Slider(p, "Range", "espRadarRange", 30, 500, 10, "")
Section(p, "indicators")
Toggle(p, "Feature list", "active features, top left", "hudList")
preview()
end

--// Combat
do
local AIM_KEY_OPTS = {
	{ value = "MouseButton2", label = "Right mouse" }, { value = "MouseButton1", label = "Left mouse" },
	{ value = "LeftShift", label = "Left shift" }, { value = "LeftAlt", label = "Left alt" },
	{ value = "E", label = "E" }, { value = "Q", label = "Q" }, { value = "C", label = "C" },
	{ value = "V", label = "V" }, { value = "X", label = "X" },
}
local AIM_PART_OPTS = {
	{ value = "Head", label = "Head" }, { value = "UpperTorso", label = "Upper torso" },
	{ value = "HumanoidRootPart", label = "Root" },
	{ value = "Closest", label = "Closest to crosshair" }, { value = "Auto", label = "Auto (head, else body)" },
}
local AIM_MODE_OPTS = { { value = "Hold", label = "Hold" }, { value = "Toggle", label = "Toggle" } }
local AIM_PRIO_OPTS = {
	{ value = "Crosshair", label = "Closest to crosshair" }, { value = "Distance", label = "Closest to you" },
	{ value = "Health", label = "Lowest health" },
}
local gCombat = Group("Combat")
p = gCombat.Item("Aimbot")
Section(p, "aim assist")
Toggle(p, "Aimbot", "pulls your aim onto targets", "aimOn")
Dropdown(p, "Aim key", nil, { options = function() return AIM_KEY_OPTS end, get = function() return cfg.aimKey end, set = function(v) cfg.aimKey = v end })
Dropdown(p, "Key mode", "hold, or press to switch", { options = function() return AIM_MODE_OPTS end, get = function() return cfg.aimMode end, set = function(v) cfg.aimMode = v end })
Dropdown(p, "Aim part", nil, { options = function() return AIM_PART_OPTS end, get = function() return cfg.aimPart end, set = function(v) cfg.aimPart = v end })
Dropdown(p, "Target priority", nil, { options = function() return AIM_PRIO_OPTS end, get = function() return cfg.aimPriority end, set = function(v) cfg.aimPriority = v end })
Slider(p, "Smoothing", "aimSmooth", 1, 50, 1, "")
Slider(p, "Prediction", "aimPredict", 0, 200, 5, "ms")
Section(p, "humanise")
Slider(p, "Deadzone", "aimDeadzone", 0, 30, 1, "px")
Slider(p, "Max speed", "aimMaxStep", 0, 60, 1, "px")
Slider(p, "Jitter", "aimJitter", 0, 20, 1, "px")
Slider(p, "Reaction delay", "aimDelay", 0, 500, 10, "ms")
Section(p, "targeting")
Slider(p, "FOV", "aimFov", 20, 500, 5, "px")
Slider(p, "Max distance", "aimMaxDist", 50, 2000, 50, "")
Toggle(p, "Team check", "skip players on your own team", "aimTeam")
Toggle(p, "Visibility check", "skip targets behind walls", "aimVis")
Toggle(p, "Sticky target", "keep one target until it's lost", "aimSticky")
Section(p, "overlay")
Toggle(p, "FOV circle", nil, "aimCircle")
Dropdown(p, "Circle colour", nil, { options = colorOptions, get = function() return cfg.aimColor end, set = function(v) cfg.aimColor = v end })
Toggle(p, "Target line", "crosshair to locked target", "aimLine")
Toggle(p, "Debug readout", "why it is or isn't locking", "aimDebug")
p = gCombat.Item("Triggerbot")
Section(p, "triggerbot")
Toggle(p, "Triggerbot", "fires when you're on an enemy", "trigOn")
Slider(p, "Delay", "trigDelay", 0, 300, 10, "ms")
Toggle(p, "Head only", "fire on head hits only", "trigHead")
Toggle(p, "Only while aiming", "needs the aim key held", "trigHold")
p = gCombat.Item("Presets")
Section(p, "one-click setups")
local function preset(name, t)
	return { name, function() for k, v in pairs(t) do cfg[k] = v end refreshAll() toast(name .. " preset applied") end }
end
Buttons(p, {
	preset("Legit", { aimSmooth = 22, aimFov = 90, aimPredict = 0, aimDeadzone = 3, aimMaxStep = 12, aimJitter = 2, aimDelay = 120, aimVis = true, aimSticky = true, aimPart = "UpperTorso", trigDelay = 120 }),
	preset("Balanced", { aimSmooth = 10, aimFov = 140, aimPredict = 20, aimDeadzone = 2, aimMaxStep = 0, aimJitter = 0, aimDelay = 40, aimVis = true, aimSticky = true, aimPart = "Auto", trigDelay = 60 }),
})
Buttons(p, {
	preset("Rage", { aimSmooth = 1, aimFov = 400, aimPredict = 40, aimDeadzone = 0, aimMaxStep = 0, aimJitter = 0, aimDelay = 0, aimVis = false, aimSticky = false, aimPart = "Head", trigDelay = 0 }),
})
Note(p, "Presets change", "smoothing, FOV, prediction, humanise, part")
end

--// config io
local function applyAll() applyGrade() applyX() applyStats() applyHide() applyName() applyPattern() end
local function setAll(src)
	local wasFov = cfg.fovOn
	for k, v in pairs(src) do
		if DEFAULT[k] ~= nil and type(v) == type(DEFAULT[k]) then cfg[k] = type(v) == "table" and table.clone(v) or v end
	end
	if cfg.fovOn ~= wasFov then onFov(cfg.fovOn) end
	applyTheme() applyAll() rebuildActive() refreshLiveWraps()
end
local function save()
	if not writefile then return toast("writefile not available") end
	pcall(function() if isfolder and not isfolder(FOLDER) then makefolder(FOLDER) end end)
	local ok, err = pcall(writefile, FILE, Http:JSONEncode(cfg))
	toast(ok and "config saved" or ("save failed: " .. tostring(err)))
end
local function load()
	if not (readfile and isfile) then return toast("readfile not available") end
	if not isfile(FILE) then return toast("no saved config yet") end
	local ok, data = pcall(function() return Http:JSONDecode(readfile(FILE)) end)
	if not ok or type(data) ~= "table" then return toast("config file is corrupt") end
	setAll(data)
	toast("config loaded")
end

--// Interface
local destroy
local gUI = Group("Interface")
p = gUI.Item("Appearance")
Section(p, "colour")
Dropdown(p, "Theme", nil, { options = function() return THEME_OPTS end, get = function() return cfg.theme end, set = function(v) cfg.theme = v applyTheme() end })
Dropdown(p, "Accent", nil, { options = function() return ACCENT_OPTS end, get = function() return cfg.accent end,
	set = function(v) cfg.accent = v applyTheme() end,
	fallback = function(v) local ok, c = pcall(Color3.fromHex, v) return "Custom  #" .. string.upper(v), ok and c or nil end })
Input(p, "Custom accent", { get = function() return cfg.accent == "rainbow" and "rainbow" or "#" .. string.upper(cfg.accent) end,
	set = function(t)
		local h = string.lower((t:gsub("[#%s]", "")))
		if h:match("^%x%x%x%x%x%x$") then
			if h ~= cfg.accent then cfg.accent = h applyTheme() end
		else toast("not a hex colour") end
	end }, "#39147A")
Section(p, "shape & type")
Dropdown(p, "Corners", nil, { options = function() return CORNER_OPTS end, get = function() return cfg.corners end, set = function(v) cfg.corners = v applyTheme() end })
Dropdown(p, "Font", nil, { options = function() return FONT_OPTS end, get = function() return cfg.font end, set = function(v) cfg.font = v applyTheme() end })
Dropdown(p, "Scale", nil, { options = function() return SCALE_OPTS end, get = function() return cfg.scale end, set = function(v) cfg.scale = v applyTheme() end })
Section(p, "background")
Toggle(p, "Cat pattern", "tiled logo behind the menu", "pattern", applyPattern)
Slider(p, "Pattern strength", "patternAlpha", 2, 25, 1, "%", applyPattern)
p = gUI.Item("Behaviour")
Section(p, "input")
Dropdown(p, "Menu key", nil, { options = function() return KEY_OPTS end, get = function() return cfg.key end, set = function(v) cfg.key = v toast("menu key → " .. v) end, search = true })
Dropdown(p, "Panic key", "unloads the script instantly", { options = function()
	local o = { { value = "None", label = "None" } }
	for _, n in ipairs({ "End", "Home", "PageDown", "PageUp", "Insert", "Backspace" }) do o[#o + 1] = { value = n, label = n } end
	return o
end, get = function() return cfg.panicKey end, set = function(v) cfg.panicKey = v end })
Section(p, "motion")
Toggle(p, "Animations", "tweens, shine sweeps, pattern drift", "anim")
p = gUI.Item("Profile")
Section(p, "config")
Buttons(p, { { "Save", save }, { "Load", load } })
Buttons(p, { { "Reset", function() setAll(DEFAULT) toast("reset to defaults") end, "ghost" }, { "Unload", function() destroy() end, "ghost" } })
Section(p, "info")
Note(p, "Config file", "workspace/" .. FILE)
Note(p, "Interface prefs", "load automatically on start")

--// open / close / drag
local open = false
local function setOpen(v)
	open = v
	local sc, sh = cfg.scale / 100, holder:FindFirstChild("Shadow")
	if v then
		holder.Visible, modal.Visible = true, true
		if cfg.anim then holderScale.Scale = sc * 0.955 end
		tween(holderScale, .32, { Scale = sc }, Enum.EasingStyle.Back)
		tween(win, .22, { GroupTransparency = 0 })
		tween(borderStroke, .22, { Transparency = 0 })
		if sh then tween(sh, .3, { GroupTransparency = 0 }) end
	else
		closePopup()
		modal.Visible = false
		tween(holderScale, .15, { Scale = sc * 0.97 })
		tween(win, .15, { GroupTransparency = 1 })
		tween(borderStroke, .15, { Transparency = 1 })
		if sh then tween(sh, .15, { GroupTransparency = 1 }) end
		task.delay(cfg.anim and 0.15 or 0, function() if not open then holder.Visible = false end end)
	end
end
bind(closeBtn.MouseButton1Click, function() setOpen(false) end)
bind(UIS.InputBegan, function(i)
	if i.KeyCode == Enum.KeyCode.Escape and popup then
		closePopup()
	elseif i.UserInputType == Enum.UserInputType.Keyboard and not UIS:GetFocusedTextBox() then
		local ok, kc = pcall(function() return Enum.KeyCode[cfg.key] end)
		if ok and i.KeyCode == kc then setOpen(not open) end
	end
end)
local dragStart, startPos
local function dragHandle(g)
	bind(g.InputBegan, function(i)
		if i.UserInputType == MB1 then closePopup() dragStart, startPos = i.Position, holder.Position end
	end)
end
dragHandle(head)
dragHandle(brand)
bind(UIS.InputChanged, function(i)
	if dragStart and i.UserInputType == MOVE then
		local d = i.Position - dragStart
		holder.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)
bind(UIS.InputEnded, function(i) if i.UserInputType == MB1 then dragStart = nil end end)

--// loops
local frames, acc, clock = 0, 0, 0
bind(RunService.RenderStepped, function(dt)
	frames += 1 acc += dt
	if open and cfg.anim and pattern.Visible then
		clock = (clock + dt * 7) % 112
		pattern.Position = UDim2.new(0.5, clock, 0.5, clock)
	end
	if acc >= 0.5 then
		if cfg.stats then
			local ping = 0
			pcall(function() ping = Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
			if ping == 0 then ping = lp:GetNetworkPing() * 1000 end
			local sub = T.sub:ToHex()
			statLbl.Text = string.format('%d <font color="#%s">fps</font>   %d <font color="#%s">ms</font>', math.floor(frames / acc + 0.5), sub, math.floor(ping + 0.5), sub)
		end
		frames, acc = 0, 0
	end
end)
RunService:BindToRenderStep(RS_FOV, Enum.RenderPriority.Camera.Value + 1, function()
	if cfg.fovOn then local cam = workspace.CurrentCamera if cam then cam.FieldOfView = cfg.fov end end
end)
RunService:BindToRenderStep(RS_LIGHT, Enum.RenderPriority.Last.Value, lightingStep)
RunService:BindToRenderStep(RS_MOUSE, Enum.RenderPriority.Last.Value, function()
	if open then UIS.MouseBehavior = Enum.MouseBehavior.Default UIS.MouseIconEnabled = true end
end)

--// aimbot (one table local: the main chunk is at the 200-register limit)
local AIM = { step = "kn_aim_" .. TAG, remX = 0, remY = 0, trigAt = 0, trigLast = 0, on = false, wasDown = false, lockAt = 0,
	PARTS = { "Head", "UpperTorso", "HumanoidRootPart" },
	stats = { players = 0, dead = 0, team = 0, off = 0, fov = 0, far = 0, vis = 0 } }
AIM.line = Drawing and Drawing.new("Line")
if AIM.line then AIM.line.Thickness, AIM.line.Visible = 1, false end
AIM.circle = Drawing and Drawing.new("Circle")
if AIM.circle then AIM.circle.Thickness, AIM.circle.NumSides, AIM.circle.Filled, AIM.circle.Visible = 1.5, 64, false, false end
AIM.dbg = Drawing and Drawing.new("Text")
if AIM.dbg then AIM.dbg.Size, AIM.dbg.Center, AIM.dbg.Outline, AIM.dbg.Color, AIM.dbg.Visible = 14, true, true, WHITE, false end
AIM.hud = Drawing and Drawing.new("Text")
if AIM.hud then AIM.hud.Size, AIM.hud.Outline, AIM.hud.Visible = 14, true, false end

-- pure: pixel offset to move this frame, with the sub-pixel remainder carried over
function AIM.delta(dx, dy, smooth, remX, remY)
	local sx, sy = dx / smooth + remX, dy / smooth + remY
	local mx, my = math.floor(sx + 0.5), math.floor(sy + 0.5)
	return mx, my, sx - mx, sy - my
end

function AIM.held()
	local k = cfg.aimKey
	if k:sub(1, 5) == "Mouse" then return UIS:IsMouseButtonPressed(Enum.UserInputType[k]) end
	return UIS:IsKeyDown(Enum.KeyCode[k])
end

-- success: part, character, humanoid. failure: nil, nil, reason
function AIM.enemy(pl)
	if pl == lp then return nil, nil, "me" end
	local char = pl.Character
	if not (char and char:IsDescendantOf(workspace)) then return nil, nil, "nochar" end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health <= 0 then return nil, nil, "dead" end
	if cfg.aimTeam then
		local mine = lp:GetAttribute("TeamID")
		if mine ~= nil and mine == pl:GetAttribute("TeamID") then return nil, nil, "team" end
	end
	local name = (cfg.aimPart == "Closest" or cfg.aimPart == "Auto") and "UpperTorso" or cfg.aimPart
	local part = char:FindFirstChild(name)
	if not (part and part:IsA("BasePart")) then return nil, nil, "nopart" end
	return part, char, hum
end

-- "Closest" picks the body part nearest the crosshair, "Auto" the first visible of head, torso, root
function AIM.refine(part, char, cam, center)
	local mode = cfg.aimPart
	if mode ~= "Closest" and mode ~= "Auto" then return part end
	local best, bestD
	for _, n in ipairs(AIM.PARTS) do
		local p = char:FindFirstChild(n)
		if p and p:IsA("BasePart") then
			local pos = AIM.aimPos(p)
			if mode == "Auto" then
				if AIM.visible(cam, pos, char) then return p end
			else
				local sp = cam:WorldToViewportPoint(pos)
				local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
				if not bestD or d < bestD then best, bestD = p, d end
			end
		end
	end
	return best or part
end

function AIM.aimPos(part)
	local lead = cfg.aimPredict / 1000
	if lead > 0 then return part.Position + part.AssemblyLinearVelocity * lead end
	return part.Position
end

-- invisible parts (hitboxes, barriers) do not count as cover
function AIM.visible(cam, pos, char)
	local ignore = { cam }
	local vm = workspace:FindFirstChild("ViewModels")
	if vm then ignore[#ignore + 1] = vm end
	if lp.Character then ignore[#ignore + 1] = lp.Character end
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl.Character and pl.Character ~= char then ignore[#ignore + 1] = pl.Character end
	end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local origin = cam.CFrame.Position
	for _ = 1, 8 do
		rp.FilterDescendantsInstances = ignore
		local hit = workspace:Raycast(origin, pos - origin, rp)
		if not hit or hit.Instance:IsDescendantOf(char) then return true end
		if hit.Instance.Transparency < 0.9 then return false end
		ignore[#ignore + 1] = hit.Instance
	end
	return true
end

function AIM.screen(cam, pos)
	local v, onScreen = cam:WorldToViewportPoint(pos)
	return Vector2.new(v.X, v.Y), onScreen and v.Z > 0, v.Z
end

function AIM.pick(cam, center)
	local best, bestScore
	local s = AIM.stats
	s.players, s.dead, s.team, s.off, s.fov, s.far, s.vis = 0, 0, 0, 0, 0, 0, 0
	for _, pl in ipairs(Players:GetPlayers()) do
		local part, char, hum = AIM.enemy(pl)
		if part then
			s.players += 1
			local sp0, on0 = AIM.screen(cam, AIM.aimPos(part))
			if on0 and (sp0 - center).Magnitude <= cfg.aimFov + 150 then part = AIM.refine(part, char, cam, center) end
			local pos = AIM.aimPos(part)
			local sp, on, depth = AIM.screen(cam, pos)
			local d = (sp - center).Magnitude
			if not on then s.off += 1
			elseif d > cfg.aimFov then s.fov += 1
			elseif depth > cfg.aimMaxDist then s.far += 1
			elseif cfg.aimVis and not AIM.visible(cam, pos, char) then s.vis += 1
			else
				local score = d
				if cfg.aimPriority == "Distance" then score = depth
				elseif cfg.aimPriority == "Health" then score = hum and hum.Health or 0 end
				if not bestScore or score < bestScore then best, bestScore = pl, score end
			end
		elseif char == nil and hum == "dead" then s.dead += 1
		elseif hum == "team" then s.team += 1 end
	end
	return best
end

function AIM.say(center, msg)
	local d = AIM.dbg
	if not d then return end
	d.Visible = cfg.aimDebug and not open
	if d.Visible then d.Text, d.Position = msg, Vector2.new(center.X, center.Y + cfg.aimFov + 12) end
end

function AIM.trigger(cam, active)
	if not (cfg.trigOn and mouse1click) or open or UIS:GetFocusedTextBox() or (cfg.trigHold and not active) then AIM.trigAt = 0 return end
	local ignore = { cam }
	local vm = workspace:FindFirstChild("ViewModels")
	if vm then ignore[#ignore + 1] = vm end
	if lp.Character then ignore[#ignore + 1] = lp.Character end
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, ignore
	local hit = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * cfg.aimMaxDist, rp)
	local model = hit and hit.Instance:FindFirstAncestorOfClass("Model")
	local pl = model and Players:GetPlayerFromCharacter(model)
	if not (pl and AIM.enemy(pl)) or (cfg.trigHead and not hit.Instance.Name:find("Head")) then AIM.trigAt = 0 return end
	local now = os.clock()
	if AIM.trigAt == 0 then AIM.trigAt = now end
	if now - AIM.trigAt >= cfg.trigDelay / 1000 and now - AIM.trigLast >= 0.08 then
		AIM.trigLast = now
		mouse1click()
	end
end

function AIM.list()
	local h = AIM.hud
	if not h then return end
	local t = {}
	if cfg.hudList and not open then
		if cfg.aimOn then t[#t + 1] = "Aimbot  [" .. cfg.aimKey .. "]" end
		if cfg.trigOn then t[#t + 1] = "Triggerbot  " .. cfg.trigDelay .. "ms" end
		if cfg.espOn then t[#t + 1] = "ESP" end
	end
	h.Visible = #t > 0
	if h.Visible then h.Text, h.Position, h.Color = table.concat(t, "\n"), Vector2.new(16, 90), T.accHi end
end

RunService:BindToRenderStep(AIM.step, Enum.RenderPriority.Last.Value + 1, function()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local center = cam.ViewportSize / 2
	AIM.list()
	if AIM.circle then
		AIM.circle.Visible = cfg.aimOn and cfg.aimCircle and not open
		AIM.circle.Position, AIM.circle.Radius, AIM.circle.Color = center, cfg.aimFov, swatch(cfg.aimColor)
	end
	local down = AIM.held()
	if AIM.modeSeen ~= cfg.aimMode then AIM.modeSeen, AIM.on = cfg.aimMode, false end
	if cfg.aimMode == "Toggle" then
		if down and not AIM.wasDown then AIM.on = not AIM.on end
	else
		AIM.on = down
	end
	AIM.wasDown = down
	local active = cfg.aimOn and AIM.on and not open and not UIS:GetFocusedTextBox()
	AIM.trigger(cam, active)
	if AIM.line then AIM.line.Visible = false end
	if not active then
		AIM.target, AIM.remX, AIM.remY, AIM.lockedFor = nil, 0, 0, nil
		if not cfg.aimOn then AIM.on = false end
		AIM.say(center, cfg.aimOn and ((cfg.aimMode == "Toggle" and "idle - press " or "idle - hold ") .. cfg.aimKey) or "aimbot off")
		return
	end
	if AIM.target then
		local part, char = AIM.enemy(AIM.target)
		if not part or (cfg.aimVis and not AIM.visible(cam, AIM.aimPos(AIM.refine(part, char, cam, center)), char)) then AIM.target = nil end
	end
	if not (AIM.target and cfg.aimSticky) then AIM.target = AIM.pick(cam, center) end
	if not AIM.target then
		local s = AIM.stats
		AIM.say(center, string.format("no target | players %d dead %d team %d off %d fov %d far %d vis %d", s.players, s.dead, s.team, s.off, s.fov, s.far, s.vis))
		return
	end
	local part, char = AIM.enemy(AIM.target)
	if not part then AIM.target = nil return end
	part = AIM.refine(part, char, cam, center)
	local pos, on = AIM.screen(cam, AIM.aimPos(part))
	if not on then return end
	if AIM.lockedFor ~= AIM.target then AIM.lockedFor, AIM.lockAt = AIM.target, os.clock() end
	if AIM.line then
		AIM.line.From, AIM.line.To, AIM.line.Color, AIM.line.Visible = center, pos, swatch(cfg.aimColor), cfg.aimLine
	end
	if os.clock() - AIM.lockAt < cfg.aimDelay / 1000 then AIM.say(center, "locked " .. AIM.target.Name .. " (reacting)") return end
	AIM.say(center, "locked " .. AIM.target.Name)
	local dx, dy = pos.X - center.X, pos.Y - center.Y
	if math.sqrt(dx * dx + dy * dy) <= cfg.aimDeadzone then return end
	if cfg.aimJitter > 0 then
		dx += (math.random() - 0.5) * 2 * cfg.aimJitter
		dy += (math.random() - 0.5) * 2 * cfg.aimJitter
	end
	local mx, my
	mx, my, AIM.remX, AIM.remY = AIM.delta(dx, dy, math.max(1, cfg.aimSmooth), AIM.remX, AIM.remY)
	local cap = cfg.aimMaxStep
	if cap > 0 then
		local m = math.sqrt(mx * mx + my * my)
		if m > cap then mx, my = math.floor(mx / m * cap + 0.5), math.floor(my / m * cap + 0.5) end
	end
	if mx ~= 0 or my ~= 0 then mousemoverel(mx, my) end
end)

--// esp (one table local: the main chunk is near the 200-register limit)
local ESP = { step = "kn_esp_" .. TAG, pool = {} }
ESP.BONES = {
	{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}

-- pure: screen box from the projected top and bottom of a character
function ESP.box(topX, topY, botX, botY)
	local h = botY - topY
	local w = h * 0.55
	return botX - w / 2, topY, w, h
end

-- pure: radar offset of a world delta (dx, dz) against the flat camera heading (look = lx, lz; right = rx, rz)
function ESP.radarPos(dx, dz, rx, rz, lx, lz, scale, maxR)
	local x, y = (dx * rx + dz * rz) * scale, -(dx * lx + dz * lz) * scale
	local m = math.sqrt(x * x + y * y)
	if m > maxR then x, y = x / m * maxR, y / m * maxR end
	return x, y
end

function ESP.make()
	local d = { all = {}, bones = {} }
	local function add(cls) local o = Drawing.new(cls) d.all[#d.all + 1] = o return o end
	d.outline, d.box, d.hpBack, d.hp = add("Square"), add("Square"), add("Square"), add("Square")
	d.name, d.dist, d.tracer = add("Text"), add("Text"), add("Line")
	d.headDot, d.dot = add("Circle"), add("Circle")
	for i = 1, #ESP.BONES do d.bones[i] = add("Line") d.bones[i].Thickness = 1 end
	d.outline.Thickness, d.outline.Filled, d.outline.Color, d.outline.ZIndex = 3, false, BLACK, 1
	d.box.Thickness, d.box.Filled, d.box.ZIndex = 1, false, 2
	d.hpBack.Filled, d.hpBack.Color, d.hpBack.ZIndex = true, BLACK, 1
	d.hp.Filled, d.hp.ZIndex = true, 2
	d.tracer.Thickness = 1
	d.headDot.Filled, d.headDot.NumSides, d.headDot.Color = true, 16, Color3.new(1, 0.25, 0.25)
	d.dot.Filled, d.dot.NumSides, d.dot.Radius = true, 12, 3
	for _, t in ipairs({ d.name, d.dist }) do t.Size, t.Center, t.Outline, t.Color = 13, true, true, WHITE end
	return d
end

function ESP.hide(d)
	for _, o in ipairs(d.all) do o.Visible = false end
	if d.hl then d.hl.Enabled = false end
end

function ESP.drop(pl)
	local d = ESP.pool[pl]
	if not d then return end
	for _, o in ipairs(d.all) do pcall(function() o:Remove() end) end
	if d.hl then pcall(function() d.hl:Destroy() end) end
	ESP.pool[pl] = nil
end

function ESP.radarFrame(cx, cy, r)
	if not ESP.radar then
		local bg, ring, me = Drawing.new("Circle"), Drawing.new("Circle"), Drawing.new("Circle")
		bg.Filled, bg.Color, bg.Transparency, bg.NumSides = true, BLACK, 0.45, 48
		ring.Filled, ring.Thickness, ring.NumSides = false, 1.5, 48
		me.Filled, me.NumSides, me.Radius, me.Color = true, 12, 3, WHITE
		ESP.radar = { bg, ring, me }
	end
	local c = Vector2.new(cx, cy)
	for _, o in ipairs(ESP.radar) do o.Position, o.Visible = c, true end
	ESP.radar[1].Radius, ESP.radar[2].Radius, ESP.radar[2].Color = r, r, T.accHi
end

function ESP.clear()
	for pl in pairs(ESP.pool) do ESP.drop(pl) end
	if ESP.radar then
		for _, o in ipairs(ESP.radar) do pcall(function() o:Remove() end) end
		ESP.radar = nil
	end
end

if Drawing then
	bind(Players.PlayerRemoving, ESP.drop)
	RunService:BindToRenderStep(ESP.step, Enum.RenderPriority.Last.Value + 1, function()
		local cam = workspace.CurrentCamera
		local seen = {}
		local radar = cfg.espOn and cfg.espRadar and cam ~= nil and not open
		local R = cfg.espRadarSize / 2
		if radar then ESP.radarFrame(24 + R, 150 + R, R)
		elseif ESP.radar then for _, o in ipairs(ESP.radar) do o.Visible = false end end
		if cfg.espOn and cam and not open then
			local camPos, vp, col = cam.CFrame.Position, cam.ViewportSize, swatch(cfg.espColor)
			local look = cam.CFrame.LookVector
			local fm = math.sqrt(look.X * look.X + look.Z * look.Z)
			local fx, fz = 0, -1
			if fm > 1e-3 then fx, fz = look.X / fm, look.Z / fm end
			local rx, rz = -fz, fx
			for _, pl in ipairs(Players:GetPlayers()) do
				local char = pl ~= lp and pl.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local head = char and char:FindFirstChild("Head")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local skip = not (root and head and hum) or hum.Health <= 0 or not char:IsDescendantOf(workspace)
				if not skip and cfg.espTeam then
					local mine = lp:GetAttribute("TeamID")
					skip = mine ~= nil and mine == pl:GetAttribute("TeamID")
				end
				local dist = not skip and (root.Position - camPos).Magnitude
				if dist and dist <= cfg.espMaxDist then
					local d = ESP.pool[pl] or ESP.make()
					ESP.pool[pl], seen[pl] = d, true
					ESP.hide(d)
					if radar then
						local delta = root.Position - camPos
						local ox, oy = ESP.radarPos(delta.X, delta.Z, rx, rz, fx, fz, R / math.max(cfg.espRadarRange, 1), R - 4)
						d.dot.Position, d.dot.Color, d.dot.Visible = Vector2.new(24 + R + ox, 150 + R + oy), col, true
					end
					local top = cam:WorldToViewportPoint(head.Position + Vector3.new(0, head.Size.Y / 2 + 0.15, 0))
					local bot = cam:WorldToViewportPoint(root.Position - Vector3.new(0, root.Size.Y / 2 + hum.HipHeight, 0))
					if top.Z > 0 and bot.Z > 0 and bot.Y - top.Y > 4 then
						local x, y, w, h = ESP.box(top.X, top.Y, bot.X, bot.Y)
						d.box.Visible, d.outline.Visible = cfg.espBox, cfg.espBox
						if cfg.espBox then
							d.box.Position, d.box.Size, d.box.Color = Vector2.new(x, y), Vector2.new(w, h), col
							d.outline.Position, d.outline.Size = Vector2.new(x, y), Vector2.new(w, h)
						end
						d.name.Visible = cfg.espName
						if cfg.espName then d.name.Text, d.name.Position = pl.DisplayName, Vector2.new(x + w / 2, y - 16) end
						d.dist.Visible = cfg.espDist
						if cfg.espDist then d.dist.Text, d.dist.Position = string.format("%d st", math.floor(dist)), Vector2.new(x + w / 2, y + h + 2) end
						d.hpBack.Visible, d.hp.Visible = cfg.espHealth, cfg.espHealth
						if cfg.espHealth then
							local f = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
							d.hpBack.Position, d.hpBack.Size = Vector2.new(x - 6, y - 1), Vector2.new(4, h + 2)
							d.hp.Position, d.hp.Size, d.hp.Color = Vector2.new(x - 5, y + h * (1 - f)), Vector2.new(2, h * f), Color3.fromHSV(f * 0.33, 1, 1)
						end
						d.tracer.Visible = cfg.espTracer
						if cfg.espTracer then d.tracer.From, d.tracer.To, d.tracer.Color = Vector2.new(vp.X / 2, vp.Y), Vector2.new(x + w / 2, y + h), col end
						if cfg.espHeadDot then
							local hp = cam:WorldToViewportPoint(head.Position)
							d.headDot.Position, d.headDot.Radius, d.headDot.Visible = Vector2.new(hp.X, hp.Y), math.clamp(h * 0.045, 2, 8), true
						end
						if cfg.espSkeleton then
							for i, b in ipairs(ESP.BONES) do
								local a, c = char:FindFirstChild(b[1]), char:FindFirstChild(b[2])
								if a and c then
									local pa, pc = cam:WorldToViewportPoint(a.Position), cam:WorldToViewportPoint(c.Position)
									if pa.Z > 0 and pc.Z > 0 then
										local ln = d.bones[i]
										ln.From, ln.To, ln.Color, ln.Visible = Vector2.new(pa.X, pa.Y), Vector2.new(pc.X, pc.Y), col, true
									end
								end
							end
						end
					end
					if cfg.espChams then
						local hl = d.hl
						if not hl then
							hl = Instance.new("Highlight")
							hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
							hl.Parent = (gethui and gethui()) or game:GetService("CoreGui")
							d.hl = hl
						end
						hl.Adornee, hl.FillColor, hl.OutlineColor, hl.FillTransparency, hl.Enabled = char, col, col, cfg.espChamsFill / 100, true
					end
				end
			end
		end
		for pl, d in pairs(ESP.pool) do
			if not seen[pl] then ESP.hide(d) end
		end
	end)
end

bind(UIS.InputBegan, function(i, gp)
	if gp or cfg.panicKey == "None" then return end
	local ok, kc = pcall(function() return Enum.KeyCode[cfg.panicKey] end)
	if ok and i.KeyCode == kc then destroy() end
end)

do -- rainbow accent: re-tint only accent-coloured elements, ~20 times a second
	local acc, ROLES = 0, { acc = true, accHi = true, onAcc = true }
	bind(RunService.Heartbeat, function(dt)
		if cfg.accent ~= "rainbow" then return end
		acc += dt
		if acc < 0.05 then return end
		acc = 0
		computeTheme()
		for obj, map in pairs(paints) do
			for prop, role in pairs(map) do
				if ROLES[role] then pcall(function() obj[prop] = T[role] end) end
			end
		end
	end)
end

--// autosave: settings survive the reload after a match teleport
do
	local acc, last = 0, nil
	bind(RunService.Heartbeat, function(dt)
		acc += dt
		if acc < 2 then return end
		acc = 0
		if not writefile then return end
		local ok, json = pcall(Http.JSONEncode, Http, cfg)
		if ok and json ~= last then
			pcall(function() if isfolder and not isfolder(FOLDER) then makefolder(FOLDER) end end)
			if pcall(writefile, FILE, json) then last = json end
		end
	end)
end

--// teardown
function destroy()
	open = false
	closePopup()
	for _, c in ipairs(conns) do c:Disconnect() end
	for _, n in ipairs({ RS_FOV, RS_LIGHT, RS_MOUSE, AIM.step, ESP.step }) do pcall(RunService.UnbindFromRenderStep, RunService, n) end
	ESP.clear()
	for _, o in ipairs({ AIM.circle, AIM.dbg, AIM.hud, AIM.line }) do pcall(function() o:Remove() end) end
	rawset(CVM, "Get", env.__koneko_origGet or nil)
	if cfg.fovOn then onFov(false) end
	cfg.darkOn, cfg.clockOn = false, false
	pcall(lightingStep)
	cfg.hideUI = false applyHide()
	table.clear(cfg.wraps) refreshLiveWraps()
	cc:Destroy()
	gui:Destroy()
	table.clear(paints) table.clear(fonts) table.clear(corners)
	env.__koneko = nil
	env.__koneko_api = nil
end
env.__koneko = destroy
env.__koneko_api = { cfg = cfg, T = T, applyTheme = applyTheme, selectPage = selectPage, win = win, gui = gui, holderScale = holderScale,
	logo = LOGO, tile = TILE, pages = pages, groups = groups, popup = function() return popup, popupAnchor end, catcher = catcher }

--// go
if cfg.fovOn then onFov(true) end
applyAll()
rebuildActive()
applyTheme()
for _, g in ipairs(groups) do
	g.frame.LayoutOrder = ({ Combat = 1, Visuals = 2, World = 3, Skins = 4, Misc = 5, Interface = 6 })[g.name] or 9
end
selectPage("Combat/Aimbot")
setOpen(not env.__koneko_autoload)
toast("koneko loaded · " .. cfg.key .. " to toggle")
env.__koneko_booting = nil
print(string.format("[koneko] up | weapons %d | wraps %d | logo %s | tile %s", #WEAPONS, #WRAPS, tostring(LOGO), tostring(TILE)))
