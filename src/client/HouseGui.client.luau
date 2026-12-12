--!nocheck
-- Client for House Clicker: coins, clicking, upgrades, quests, shop and rebirth.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local remotes = ReplicatedStorage:WaitForChild("HouseRemotes")
local stateRemote = remotes:WaitForChild("State")
local clickRemote = remotes:WaitForChild("Click")
local clickFxRemote = remotes:WaitForChild("ClickFx")
local upgradeRemote = remotes:WaitForChild("Upgrade")
local buyRemote = remotes:WaitForChild("Buy")
local shopRemote = remotes:WaitForChild("ShopBuy")
local rebirthRemote = remotes:WaitForChild("Rebirth")
local popupRemote = remotes:WaitForChild("Popup")
local questClaimRemote = remotes:WaitForChild("QuestClaim")
local readyRemote = remotes:WaitForChild("Ready")
local talkRemote = remotes:WaitForChild("Talk")

local oldGui = playerGui:FindFirstChild("HouseGui")
if oldGui then
	oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "HouseGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local GOLD = Color3.fromRGB(255, 214, 102)
local GOLD_BTN = Color3.fromRGB(252, 216, 120)
local GREEN = Color3.fromRGB(96, 232, 158)
local DARK = Color3.fromRGB(22, 26, 36)
local GREY_BTN = Color3.fromRGB(74, 82, 96)
local GREY_TEXT = Color3.fromRGB(165, 172, 186)
local BLUE_STROKE = Color3.fromRGB(150, 210, 255)
local PURPLE = Color3.fromRGB(168, 132, 240)

---------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------
local function formatNumber(n)
	return Config.formatNumber(n)
end

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function circular(parent)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = parent
	return c
end

local function stroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function gradient(parent, c1, c2, rotation)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(c1, c2)
	g.Rotation = rotation
	g.Parent = parent
	return g
end

local function makeLabel(parent, props)
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	for key, value in pairs(props) do
		lbl[key] = value
	end
	lbl.Parent = parent
	return lbl
end

local function makeButton(parent, props)
	local btn = Instance.new("TextButton")
	btn.AutoButtonColor = false
	btn.Font = Enum.Font.GothamBold
	btn.TextColor3 = Color3.new(1, 1, 1)
	for key, value in pairs(props) do
		btn[key] = value
	end
	btn.Parent = parent
	return btn
end

local function tween(obj, time, props, style)
	local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function scaleOf(obj)
	local s = obj:FindFirstChildOfClass("UIScale")
	if not s then
		s = Instance.new("UIScale")
		s.Parent = obj
	end
	return s
end

local function pressAnim(obj)
	local s = scaleOf(obj)
	s.Scale = 0.92
	tween(s, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
end

local glowTweens = {}
local function setGlow(s, active)
	local running = glowTweens[s]
	if active and not running then
		s.Transparency = 0.6
		local t = TweenService:Create(s, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0 })
		t:Play()
		glowTweens[s] = t
	elseif not active and running then
		running:Cancel()
		glowTweens[s] = nil
		s.Transparency = 0.6
	end
end

---------------------------------------------------------------------
-- Top card
---------------------------------------------------------------------
local card = Instance.new("Frame")
card.Name = "Card"
card.AnchorPoint = Vector2.new(0.5, 0)
card.Position = UDim2.new(0.5, 0, 0, 12)
card.Size = UDim2.new(0, 340, 0, 150)
card.BackgroundColor3 = DARK
card.BackgroundTransparency = 0.08
card.Parent = gui
corner(card, 20)
stroke(card, GOLD, 2, 0.55)
gradient(card, Color3.fromRGB(44, 50, 72), Color3.fromRGB(16, 18, 26), 90)

makeLabel(card, {
	Name = "CoinCaption",
	Position = UDim2.new(0, 0, 0, 4),
	Size = UDim2.new(1, 0, 0, 14),
	Text = "COINS",
	TextSize = 10,
	TextColor3 = Color3.fromRGB(202, 186, 146),
	TextXAlignment = Enum.TextXAlignment.Center,
})

local coinsLabel = makeLabel(card, {
	Name = "Coins",
	Position = UDim2.new(0, 0, 0, 16),
	Size = UDim2.new(1, 0, 0, 36),
	Font = Enum.Font.GothamBlack,
	Text = "0",
	TextSize = 34,
	TextColor3 = GOLD,
	TextXAlignment = Enum.TextXAlignment.Center,
})

local infoLabel = makeLabel(card, {
	Name = "Info",
	Position = UDim2.new(0, 0, 0, 54),
	Size = UDim2.new(1, 0, 0, 16),
	Text = "",
	TextSize = 12,
	TextColor3 = Color3.fromRGB(210, 220, 235),
	TextXAlignment = Enum.TextXAlignment.Center,
})

local studsLabel = makeLabel(card, {
	Name = "Studs",
	Position = UDim2.new(0, 0, 0, 72),
	Size = UDim2.new(1, 0, 0, 14),
	Text = "",
	TextSize = 11,
	TextColor3 = PURPLE,
	TextXAlignment = Enum.TextXAlignment.Center,
})

local timeLabel = makeLabel(card, {
	Name = "TimeOfDay",
	Position = UDim2.new(0, 0, 0, 88),
	Size = UDim2.new(1, 0, 0, 14),
	Text = "",
	TextSize = 11,
	TextColor3 = Color3.fromRGB(214, 196, 150),
	TextXAlignment = Enum.TextXAlignment.Center,
})

local barBg = Instance.new("Frame")
barBg.Name = "BarBg"
barBg.AnchorPoint = Vector2.new(0.5, 0)
barBg.Position = UDim2.new(0.5, 0, 0, 107)
barBg.Size = UDim2.new(0, 278, 0, 8)
barBg.BackgroundColor3 = Color3.fromRGB(46, 50, 62)
barBg.BorderSizePixel = 0
barBg.Parent = card
corner(barBg, 4)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = GREEN
barFill.BorderSizePixel = 0
barFill.Parent = barBg
corner(barFill, 4)
gradient(barFill, Color3.fromRGB(120, 240, 170), Color3.fromRGB(48, 168, 108), 0)

local barText = makeLabel(card, {
	Name = "BarText",
	Position = UDim2.new(0, 0, 0, 120),
	Size = UDim2.new(1, 0, 0, 18),
	Text = "",
	TextSize = 10,
	TextColor3 = Color3.fromRGB(170, 190, 210),
	TextXAlignment = Enum.TextXAlignment.Center,
})

local coinValue = Instance.new("NumberValue")
coinValue.Parent = gui
coinValue.Changed:Connect(function(value)
	coinsLabel.Text = formatNumber(value)
end)

---------------------------------------------------------------------
-- Bottom buttons
---------------------------------------------------------------------
local clickBtn = makeButton(gui, {
	Name = "ClickButton",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, -102, 1, -22),
	Size = UDim2.new(0, 148, 0, 148),
	BackgroundColor3 = GREEN,
	Text = "",
})
circular(clickBtn)
stroke(clickBtn, Color3.fromRGB(200, 255, 225), 3, 0.2)
gradient(clickBtn, Color3.fromRGB(120, 240, 172), Color3.fromRGB(36, 152, 96), 90)

makeLabel(clickBtn, {
	Position = UDim2.new(0, 0, 0.5, -26),
	Size = UDim2.new(1, 0, 0, 32),
	Font = Enum.Font.GothamBlack,
	Text = "CLICK",
	TextSize = 28,
	TextXAlignment = Enum.TextXAlignment.Center,
})

local clickHint = makeLabel(clickBtn, {
	Position = UDim2.new(0, 0, 0.5, 10),
	Size = UDim2.new(1, 0, 0, 18),
	Text = "+1",
	TextSize = 15,
	TextColor3 = Color3.fromRGB(220, 255, 235),
	TextXAlignment = Enum.TextXAlignment.Center,
})

local clickSound = Instance.new("Sound")
clickSound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
clickSound.Volume = 0.3
clickSound.Parent = clickBtn

local upgradeBtn = makeButton(gui, {
	Name = "UpgradeButton",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 104, 1, -22),
	Size = UDim2.new(0, 172, 0, 70),
	BackgroundColor3 = GOLD_BTN,
	Font = Enum.Font.GothamBlack,
	TextSize = 16,
	TextColor3 = Color3.fromRGB(42, 32, 12),
	Text = "UPGRADE HOUSE",
})
corner(upgradeBtn, 20)
stroke(upgradeBtn, Color3.fromRGB(255, 240, 190), 2, 0.3)
local upgradeStroke = stroke(upgradeBtn, Color3.fromRGB(255, 240, 190), 3, 0.6)
gradient(upgradeBtn, GOLD_BTN, Color3.fromRGB(196, 144, 40), 90)

local rebirthBtn = makeButton(gui, {
	Name = "RebirthButton",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 104, 1, -102),
	Size = UDim2.new(0, 172, 0, 42),
	BackgroundColor3 = Color3.fromRGB(86, 64, 132),
	Font = Enum.Font.GothamBlack,
	TextSize = 12,
	TextColor3 = Color3.fromRGB(232, 220, 255),
	Text = "REBIRTH",
})
corner(rebirthBtn, 14)
stroke(rebirthBtn, PURPLE, 2, 0.35)

local sprintLabel = makeLabel(gui, {
	Name = "SprintHint",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -12, 1, -150),
	Size = UDim2.new(0, 200, 0, 18),
	Text = "Shift to sprint",
	TextSize = 12,
	TextColor3 = Color3.fromRGB(220, 230, 245),
	TextStrokeTransparency = 0.5,
	TextXAlignment = Enum.TextXAlignment.Right,
	Visible = not UserInputService.TouchEnabled,
})
local sprintButton = makeButton(gui, {
	Name = "SprintButton",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -16, 1, -210),
	Size = UDim2.new(0, 132, 0, 42),
	BackgroundColor3 = Color3.fromRGB(72, 106, 144),
	Text = "SPRINT",
	TextSize = 14,
	Visible = UserInputService.TouchEnabled,
})
corner(sprintButton, 13)
stroke(sprintButton, Color3.fromRGB(174, 210, 255), 2, 0.35)

---------------------------------------------------------------------
-- Click effects
---------------------------------------------------------------------
local function ring()
	local r = Instance.new("Frame")
	r.AnchorPoint = Vector2.new(0.5, 0.5)
	r.Position = UDim2.new(0.5, 0, 0.5, 0)
	r.Size = UDim2.new(1, 0, 1, 0)
	r.BackgroundTransparency = 1
	r.Parent = clickBtn
	circular(r)
	local s = stroke(r, Color3.fromRGB(210, 255, 230), 3, 0.1)
	tween(r, 0.45, { Size = UDim2.new(1.5, 0, 1.5, 0) })
	tween(s, 0.45, { Transparency = 1 })
	task.delay(0.5, function()
		r:Destroy()
	end)
end

local function coinBurst(count)
	for _ = 1, count do
		local coin = Instance.new("Frame")
		coin.AnchorPoint = Vector2.new(0.5, 0.5)
		coin.Position = UDim2.new(0.5, 0, 0.5, 0)
		coin.Size = UDim2.new(0, 14, 0, 14)
		coin.BackgroundColor3 = GOLD
		coin.BorderSizePixel = 0
		coin.ZIndex = 3
		coin.Parent = clickBtn
		circular(coin)
		tween(coin, 0.6, {
			Position = UDim2.new(0.5, math.random(-110, 110), 0.5, math.random(-150, -60)),
			BackgroundTransparency = 1,
		})
		task.delay(0.62, function()
			coin:Destroy()
		end)
	end
end

local function floatText(text, crit)
	local x = math.random(-30, 30)
	local lbl = makeLabel(clickBtn, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, x, 0, -6),
		Size = UDim2.new(0, 190, 0, 36),
		Font = Enum.Font.GothamBlack,
		Text = text,
		TextSize = crit and 28 or 24,
		TextColor3 = crit and Color3.fromRGB(255, 170, 60) or Color3.fromRGB(150, 255, 190),
		TextStrokeTransparency = 0.3,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 5,
	})
	tween(lbl, 0.8, {
		Position = UDim2.new(0.5, x, 0, -90),
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	})
	task.delay(0.85, function()
		lbl:Destroy()
	end)
end

---------------------------------------------------------------------
-- Panels
---------------------------------------------------------------------
local function makeToggle(name, text, position, color)
	local btn = makeButton(gui, {
		Name = name,
		Position = position,
		Size = UDim2.new(0, 116, 0, 36),
		BackgroundColor3 = color,
		Text = text,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(235, 246, 255),
	})
	corner(btn, 12)
	stroke(btn, BLUE_STROKE, 1.5, 0.3)
	return btn
end

local upgradesToggle = makeToggle("UpgradesToggle", "UPGRADES", UDim2.new(0, 12, 0, 12), Color3.fromRGB(42, 62, 92))
local questsToggle = makeToggle("QuestsToggle", "QUESTS", UDim2.new(0, 12, 0, 56), Color3.fromRGB(42, 86, 116))
local shopToggle = makeToggle("ShopToggle", "SHOP", UDim2.new(0, 12, 0, 100), Color3.fromRGB(96, 78, 40))
local questsToggleStroke = stroke(questsToggle, BLUE_STROKE, 2, 0.6)

local function makePanel(name, title, color)
	local panel = Instance.new("Frame")
	panel.Name = name
	panel.Position = UDim2.new(0, 12, 0, 146)
	panel.Size = UDim2.new(0, 292, 1, -158)
	panel.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
	panel.BackgroundTransparency = 0.04
	panel.Visible = false
	panel.Parent = gui
	corner(panel, 16)
	stroke(panel, color, 2, 0.35)

	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.new(292, 430)
	constraint.Parent = panel

	makeLabel(panel, {
		Position = UDim2.new(0, 14, 0, 10),
		Size = UDim2.new(1, -54, 0, 24),
		Font = Enum.Font.GothamBlack,
		Text = title,
		TextSize = 15,
		TextColor3 = color,
	})

	local close = makeButton(panel, {
		Position = UDim2.new(1, -38, 0, 8),
		Size = UDim2.new(0, 28, 0, 28),
		BackgroundColor3 = Color3.fromRGB(54, 64, 80),
		Text = "×",
		TextSize = 20,
	})
	corner(close, 9)

	local list = Instance.new("ScrollingFrame")
	list.Position = UDim2.new(0, 8, 0, 42)
	list.Size = UDim2.new(1, -16, 1, -50)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 4
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new(0, 0, 0, 0)
	list.Parent = panel

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	return panel, list, close
end

local upgradesPanel, upgradesList, upgradesClose = makePanel("Upgrades", "UPGRADES", Color3.fromRGB(120, 190, 255))
local questsPanel, questsList, questsClose = makePanel("QuestPanel", "QUEST BOARD", Color3.fromRGB(110, 190, 240))
local shopPanel, shopList, shopClose = makePanel("Shop", "SHOP", Color3.fromRGB(238, 196, 84))

local panels = { upgradesPanel, questsPanel, shopPanel }

local function openPanel(panel)
	for _, p in ipairs(panels) do
		p.Visible = false
	end
	panel.Position = UDim2.new(0, -300, 0, 146)
	panel.Visible = true
	tween(panel, 0.3, { Position = UDim2.new(0, 12, 0, 146) }, Enum.EasingStyle.Back)
end

local function togglePanel(panel)
	if panel.Visible then
		panel.Visible = false
	else
		openPanel(panel)
	end
end

---------------------------------------------------------------------
-- List rows
---------------------------------------------------------------------
local rows = {}
local questRows = {}
local shopRows = {}

local function makeRow(list, order, height, name)
	local row = Instance.new("Frame")
	row.Name = name
	row.LayoutOrder = order
	row.Size = UDim2.new(1, -8, 0, height)
	row.BackgroundColor3 = Color3.fromRGB(32, 38, 52)
	row.BackgroundTransparency = 0.12
	row.Parent = list
	corner(row, 12)
	return row
end

local function makeBuyButton(row, onPress)
	local btn = makeButton(row, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.new(0, 86, 0, 38),
		BackgroundColor3 = GREY_BTN,
		Text = "",
		TextSize = 12,
		TextColor3 = GREY_TEXT,
	})
	corner(btn, 10)
	btn.MouseButton1Click:Connect(onPress)
	return btn
end

local function priceState(btn, cost, coins, maxed, maxedText)
	if maxed then
		btn.Text = maxedText or "MAX"
		btn.BackgroundColor3 = GREY_BTN
		btn.TextColor3 = GREY_TEXT
		return
	end
	local affordable = coins >= cost
	btn.Text = formatNumber(cost)
	btn.BackgroundColor3 = affordable and Color3.fromRGB(96, 200, 150) or GREY_BTN
	btn.TextColor3 = affordable and Color3.fromRGB(16, 32, 24) or GREY_TEXT
end

for index, def in ipairs(Config.UPGRADES) do
	local row = makeRow(upgradesList, index, 58, def.id)
	makeLabel(row, {
		Position = UDim2.new(0, 10, 0, 6),
		Size = UDim2.new(1, -104, 0, 18),
		Text = def.name,
		TextSize = 14,
		TextColor3 = Color3.fromRGB(235, 240, 250),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	makeLabel(row, {
		Position = UDim2.new(0, 10, 0, 24),
		Size = UDim2.new(1, -104, 0, 14),
		Font = Enum.Font.GothamMedium,
		Text = def.hint,
		TextSize = 11,
		TextColor3 = Color3.fromRGB(160, 180, 205),
	})
	local levelLabel = makeLabel(row, {
		Position = UDim2.new(0, 10, 0, 40),
		Size = UDim2.new(1, -104, 0, 14),
		Text = "",
		TextSize = 11,
		TextColor3 = Color3.fromRGB(140, 200, 255),
	})
	local buyBtn = makeBuyButton(row, function()
		buyRemote:FireServer(def.id)
		pressAnim(buyBtn)
	end)
	rows[def.id] = { def = def, row = row, levelLabel = levelLabel, buyBtn = buyBtn }
end

for index, def in ipairs(Config.QUESTS) do
	local row = makeRow(questsList, index, 70, def.id)
	local nameLabel = makeLabel(row, {
		Position = UDim2.new(0, 10, 0, 6),
		Size = UDim2.new(1, -104, 0, 18),
		Text = def.name,
		TextSize = 14,
		TextColor3 = Color3.fromRGB(240, 245, 252),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	makeLabel(row, {
		Position = UDim2.new(0, 10, 0, 24),
		Size = UDim2.new(1, -104, 0, 14),
		Font = Enum.Font.GothamMedium,
		Text = def.hint,
		TextSize = 11,
		TextColor3 = Color3.fromRGB(170, 190, 210),
	})
	local progressLabel = makeLabel(row, {
		Position = UDim2.new(0, 10, 0, 40),
		Size = UDim2.new(1, -104, 0, 14),
		Text = "",
		TextSize = 11,
		TextColor3 = Color3.fromRGB(195, 215, 235),
	})

	local barBackground = Instance.new("Frame")
	barBackground.Position = UDim2.new(0, 10, 0, 58)
	barBackground.Size = UDim2.new(1, -112, 0, 5)
	barBackground.BackgroundColor3 = Color3.fromRGB(64, 76, 92)
	barBackground.BorderSizePixel = 0
	barBackground.Parent = row
	corner(barBackground, 3)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(88, 205, 150)
	fill.BorderSizePixel = 0
	fill.Parent = barBackground
	corner(fill, 3)

	local claimBtn = makeBuyButton(row, function()
		questClaimRemote:FireServer(def.id)
		pressAnim(claimBtn)
	end)
	claimBtn.Size = UDim2.new(0, 88, 0, 40)
	claimBtn.TextSize = 11
	local glow = stroke(claimBtn, GOLD, 2, 0.6)

	questRows[def.id] = {
		nameLabel = nameLabel,
		progressLabel = progressLabel,
		fill = fill,
		claimBtn = claimBtn,
		glow = glow,
	}
end

for index, def in ipairs(Config.SHOP) do
	local row = makeRow(shopList, index, 62, def.id)
	makeLabel(row, {
		Position = UDim2.new(0, 10, 0, 8),
		Size = UDim2.new(1, -104, 0, 18),
		Text = def.name,
		TextSize = 14,
		TextColor3 = Color3.fromRGB(250, 242, 220),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	makeLabel(row, {
		Position = UDim2.new(0, 10, 0, 26),
		Size = UDim2.new(1, -104, 0, 14),
		Font = Enum.Font.GothamMedium,
		Text = def.hint,
		TextSize = 11,
		TextColor3 = Color3.fromRGB(196, 186, 165),
	})
	local levelLabel = makeLabel(row, {
		Position = UDim2.new(0, 10, 0, 42),
		Size = UDim2.new(1, -104, 0, 14),
		Text = "",
		TextSize = 11,
		TextColor3 = Color3.fromRGB(238, 196, 84),
	})
	local buyBtn = makeBuyButton(row, function()
		shopRemote:FireServer(def.id)
		pressAnim(buyBtn)
	end)
	shopRows[def.id] = { def = def, row = row, levelLabel = levelLabel, buyBtn = buyBtn }
end

---------------------------------------------------------------------
-- Popup
---------------------------------------------------------------------
local popup = makeLabel(gui, {
	Name = "Popup",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.4, 0),
	Size = UDim2.new(0, 540, 0, 40),
	Font = Enum.Font.GothamBlack,
	Text = "",
	TextSize = 21,
	TextColor3 = GOLD,
	TextStrokeTransparency = 0.4,
	TextTransparency = 1,
	TextXAlignment = Enum.TextXAlignment.Center,
})

local popupTween
local function showPopup(text)
	popup.Text = text
	if popupTween then
		popupTween:Cancel()
	end
	popup.TextTransparency = 0
	popupTween = tween(popup, 1.5, { TextTransparency = 1 })
end

---------------------------------------------------------------------
-- Villager dialogue
---------------------------------------------------------------------
local dialogue = Instance.new("Frame")
dialogue.Name = "VillagerDialogue"
dialogue.AnchorPoint = Vector2.new(0.5, 0.5)
dialogue.Position = UDim2.new(0.5, 0, 0.62, 0)
dialogue.Size = UDim2.new(0.9, 0, 0, 260)
dialogue.BackgroundColor3 = DARK
dialogue.BackgroundTransparency = 0.03
dialogue.Visible = false
dialogue.ZIndex = 10
dialogue.Parent = gui
corner(dialogue, 18)
stroke(dialogue, PURPLE, 2, 0.2)
gradient(dialogue, Color3.fromRGB(42, 42, 64), Color3.fromRGB(18, 20, 30), 90)
local dialogueSize = Instance.new("UISizeConstraint")
dialogueSize.MinSize = Vector2.new(320, 260)
dialogueSize.MaxSize = Vector2.new(420, 260)
dialogueSize.Parent = dialogue

local dialogueTitle = makeLabel(dialogue, {
	Position = UDim2.new(0, 16, 0, 12),
	Size = UDim2.new(1, -64, 0, 26),
	Font = Enum.Font.GothamBlack,
	Text = "Villager",
	TextSize = 18,
	TextColor3 = Color3.fromRGB(218, 202, 255),
	ZIndex = 11,
})
local dialogueClose = makeButton(dialogue, {
	Position = UDim2.new(1, -42, 0, 10),
	Size = UDim2.new(0, 30, 0, 30),
	BackgroundColor3 = GREY_BTN,
	Text = "×",
	TextSize = 20,
	ZIndex = 11,
})
corner(dialogueClose, 9)
local dialogueText = makeLabel(dialogue, {
	Position = UDim2.new(0, 16, 0, 44),
	Size = UDim2.new(1, -32, 0, 38),
	Font = Enum.Font.GothamMedium,
	Text = "What would you like to ask?",
	TextSize = 14,
	TextWrapped = true,
	TextColor3 = Color3.fromRGB(225, 228, 240),
	ZIndex = 11,
})

local function makeTalkButton(name, y, text)
	local button = makeButton(dialogue, {
		Name = name,
		Position = UDim2.new(0, 12, 0, y),
		Size = UDim2.new(1, -24, 0, 36),
		BackgroundColor3 = Color3.fromRGB(56, 62, 82),
		Text = text,
		TextSize = 13,
		TextColor3 = Color3.fromRGB(245, 243, 255),
		ZIndex = 11,
	})
	corner(button, 10)
	return button
end

local askNameButton = makeTalkButton("AskName", 90, "What's your name?")
local askMoneyButton = makeTalkButton("AskMoney", 132, "Could you spare some coins?")
local goodbyeButton = makeTalkButton("Goodbye", 174, "Goodbye")
local offer33Button = makeTalkButton("Offer33", 86, "Ask for 33 coins  ·  75% chance")
local offer44Button = makeTalkButton("Offer44", 128, "Ask for 44 coins  ·  50% chance")
local offer55Button = makeTalkButton("Offer55", 170, "Ask for 55 coins  ·  9% chance")
local dialogueBackButton = makeTalkButton("DialogueBack", 212, "Back")

local activeNpcId
local dialogueName = "Villager"
local canAskMoney = false
local function setDialogueMode(mode)
	for _, button in ipairs({ askNameButton, askMoneyButton, goodbyeButton,
		offer33Button, offer44Button, offer55Button, dialogueBackButton }) do
		button.Visible = false
	end
	if mode == "main" then
		askNameButton.Visible = true
		askMoneyButton.Visible = true
		goodbyeButton.Visible = true
		askMoneyButton.Text = canAskMoney and "Could you spare some coins?" or "Money request already used"
		askMoneyButton.Active = canAskMoney
		askMoneyButton.BackgroundColor3 = canAskMoney and Color3.fromRGB(82, 70, 118) or GREY_BTN
	elseif mode == "money" then
		offer33Button.Visible = true
		offer44Button.Visible = true
		offer55Button.Visible = true
		dialogueBackButton.Visible = true
	end
end

local function closeDialogue()
	if activeNpcId then
		talkRemote:FireServer("Close", activeNpcId)
	end
	activeNpcId = nil
	dialogue.Visible = false
end

local function requestTalk(action, amount)
	if not activeNpcId then
		return
	end
	setDialogueMode("waiting")
	dialogueText.Text = action == "Name" and "Let me think..." or "Let's see..."
	talkRemote:FireServer(action, activeNpcId, amount)
end

askNameButton.MouseButton1Click:Connect(function()
	requestTalk("Name")
end)
askMoneyButton.MouseButton1Click:Connect(function()
	if canAskMoney then
		dialogueText.Text = "Choose an amount. You can try once with each villager."
		setDialogueMode("money")
	end
end)
offer33Button.MouseButton1Click:Connect(function()
	requestTalk("Money", 33)
end)
offer44Button.MouseButton1Click:Connect(function()
	requestTalk("Money", 44)
end)
offer55Button.MouseButton1Click:Connect(function()
	requestTalk("Money", 55)
end)
dialogueBackButton.MouseButton1Click:Connect(function()
	dialogueText.Text = "What would you like to ask?"
	setDialogueMode("main")
end)
goodbyeButton.MouseButton1Click:Connect(closeDialogue)
dialogueClose.MouseButton1Click:Connect(closeDialogue)

talkRemote.OnClientEvent:Connect(function(action, npcId, name, available)
	if action == "Open" then
		activeNpcId = npcId
		dialogueName = name or "Villager"
		canAskMoney = available == true
		dialogueTitle.Text = "Talking to " .. dialogueName
		dialogueText.Text = "What would you like to ask?"
		dialogue.Visible = true
		setDialogueMode("main")
	elseif action == "Reply" and dialogue.Visible then
		dialogueText.Text = npcId or ""
		canAskMoney = name == true
		setDialogueMode("main")
	end
end)

---------------------------------------------------------------------
-- State refresh
---------------------------------------------------------------------
local current = {
	coins = 0, level = 1, nextCost = 50, maxLevel = 50, clickPower = 1, income = 0,
	up = {}, shop = {}, studs = 0, rebirths = 0, rebirthStuds = 0, quests = {},
	clockTime = 12, daylight = 1, dayMultiplier = 1,
}
local barTween
local coinTween

local function flash(frame)
	frame.BackgroundColor3 = Color3.fromRGB(70, 140, 104)
	tween(frame, 0.6, { BackgroundColor3 = Color3.fromRGB(32, 38, 52) })
end

local function clockText(ct)
	local hour = math.floor(ct) % 24
	local minute = math.floor((ct % 1) * 60)
	return string.format("%02d:%02d", hour, minute)
end

local function refresh(state)
	current = state
	local up = current.up or {}
	local shop = current.shop or {}
	local cost = current.nextCost
	local canUpgrade = cost ~= nil and current.coins >= cost

	if coinTween then
		coinTween:Cancel()
	end
	coinTween = tween(coinValue, 0.35, { Value = current.coins })

	infoLabel.Text = "House Lv. " .. tostring(current.level) .. "  ·  +" .. formatNumber(current.clickPower)
		.. "/tap  ·  " .. formatNumber(current.income) .. "/s"
	studsLabel.Text = "Studs: " .. formatNumber(current.studs) .. "  ·  rebirths: " .. tostring(current.rebirths)
		.. "  (x" .. string.format("%.1f", 1 + (current.studs or 0) * 0.1) .. ")"

	local day = current.daylight or 0
	local phase = day > 0.85 and "Day" or (day > 0.15 and "Dusk dawn" or "Night")
	if day > 0.85 then
		phase = "Day"
	elseif day < 0.15 then
		phase = "Night"
	else
		phase = "Twilight"
	end
	timeLabel.Text = clockText(current.clockTime or 12) .. "  ·  " .. phase
		.. "  ·  click x" .. string.format("%.2f", current.dayMultiplier or 1)

	clickHint.Text = "+" .. formatNumber(current.clickPower * (current.dayMultiplier or 1))

	if barTween then
		barTween:Cancel()
	end
	if cost then
		local progress = math.clamp(current.coins / cost, 0, 1)
		barText.Text = formatNumber(current.coins) .. " / " .. formatNumber(cost)
		barTween = tween(barFill, 0.3, { Size = UDim2.new(progress, 0, 1, 0) })
		upgradeBtn.Text = "UPGRADE HOUSE\n" .. formatNumber(cost)
		upgradeBtn.BackgroundColor3 = canUpgrade and GOLD_BTN or GREY_BTN
		upgradeBtn.TextColor3 = canUpgrade and Color3.fromRGB(42, 32, 12) or GREY_TEXT
	else
		barText.Text = "House is fully upgraded"
		barFill.Size = UDim2.new(1, 0, 1, 0)
		upgradeBtn.Text = "HOUSE\nMAXED"
		upgradeBtn.BackgroundColor3 = GREY_BTN
		upgradeBtn.TextColor3 = GREY_TEXT
	end
	setGlow(upgradeStroke, canUpgrade)

	if current.level >= (current.rebirthMin or 10) then
		rebirthBtn.Text = "REBIRTH +" .. formatNumber(current.rebirthStuds)
		rebirthBtn.BackgroundColor3 = Color3.fromRGB(120, 88, 190)
	else
		rebirthBtn.Text = "REBIRTH AT LVL " .. tostring(current.rebirthMin or 10)
		rebirthBtn.BackgroundColor3 = Color3.fromRGB(70, 62, 88)
	end

	for id, info in pairs(rows) do
		local lv = up[id] or 0
		if info.level and lv > info.level then
			flash(info.row)
		end
		info.level = lv
		info.levelLabel.Text = "lvl " .. tostring(lv) .. " / " .. tostring(info.def.maxLevel)
		priceState(info.buyBtn, Config.upgradeCost(info.def, lv), current.coins, lv >= info.def.maxLevel)
	end

	for id, info in pairs(shopRows) do
		local lv = shop[id] or 0
		if info.level and lv > info.level then
			flash(info.row)
		end
		info.level = lv
		info.levelLabel.Text = info.def.maxLevel > 1
			and ("owned: " .. tostring(lv) .. " / " .. tostring(info.def.maxLevel))
			or (lv > 0 and "owned" or "not owned")
		if info.def.maxLevel > 1 then
			priceState(info.buyBtn, Config.shopCost(info.def, lv), current.coins, lv >= info.def.maxLevel)
		elseif lv > 0 then
			priceState(info.buyBtn, 0, current.coins, true, "OWNED")
		else
			priceState(info.buyBtn, info.def.cost, current.coins, false)
		end
	end

	local byId = {}
	local anyComplete = false
	for _, quest in ipairs(current.quests or {}) do
		byId[quest.id] = quest
		if quest.complete then
			anyComplete = true
		end
	end
	questsToggleStroke.Color = anyComplete and GOLD or BLUE_STROKE
	setGlow(questsToggleStroke, anyComplete)

	for id, view in pairs(questRows) do
		local quest = byId[id]
		if quest then
			local ratio = math.clamp(quest.progress / math.max(quest.target, 1), 0, 1)
			view.nameLabel.Text = quest.name .. " · stage " .. tostring(quest.stage)
			view.progressLabel.Text = formatNumber(quest.progress) .. " / " .. formatNumber(quest.target)
				.. "  ·  +" .. formatNumber(quest.reward)
			tween(view.fill, 0.3, { Size = UDim2.new(ratio, 0, 1, 0) })
			view.claimBtn.Text = quest.complete and "CLAIM" or "IN PROGRESS"
			view.claimBtn.BackgroundColor3 = quest.complete and GOLD_BTN or GREY_BTN
			view.claimBtn.TextColor3 = quest.complete and Color3.fromRGB(45, 34, 12) or GREY_TEXT
			setGlow(view.glow, quest.complete)
		end
	end
end

---------------------------------------------------------------------
-- Sprint
---------------------------------------------------------------------
local sprinting = false
local baseSpeed, sprintSpeed

local function setSprinting(on)
	sprinting = on
	local char = player.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	if humanoid then
		baseSpeed = baseSpeed or Config.WALK_SPEED or humanoid.WalkSpeed
		sprintSpeed = Config.SPRINT_SPEED or (baseSpeed * 1.9)
		humanoid.WalkSpeed = on and sprintSpeed or baseSpeed
	end
	sprintButton.Text = on and "SPRINTING" or "SPRINT"
	sprintButton.BackgroundColor3 = on and Color3.fromRGB(74, 154, 112) or Color3.fromRGB(72, 106, 144)
end

local function bindSprint()
	ContextActionService:BindAction("HouseClickerSprint", function(_, state)
		if state == Enum.UserInputState.Begin then
			setSprinting(true)
		elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
			setSprinting(false)
		end
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
			setSprinting(true)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
			setSprinting(false)
		end
	end)
end

bindSprint()
sprintButton.MouseButton1Click:Connect(function()
	setSprinting(not sprinting)
	pressAnim(sprintButton)
end)

local function applyWalkSpeed()
	if sprinting then
		setSprinting(true)
	end
end

player.CharacterAdded:Connect(function(char)
	local humanoid = char:WaitForChild("Humanoid", 5)
	if humanoid then
		baseSpeed = Config.WALK_SPEED or humanoid.WalkSpeed
		humanoid.WalkSpeed = baseSpeed
		applyWalkSpeed()
	end
end)

---------------------------------------------------------------------
-- Handlers
---------------------------------------------------------------------
clickBtn.MouseButton1Click:Connect(function()
	clickRemote:FireServer()
	pressAnim(clickBtn)
	ring()
	coinBurst(2)
	clickSound:Play()
end)

upgradeBtn.MouseButton1Click:Connect(function()
	upgradeRemote:FireServer()
	pressAnim(upgradeBtn)
end)

rebirthBtn.MouseButton1Click:Connect(function()
	rebirthRemote:FireServer()
	pressAnim(rebirthBtn)
end)

upgradesToggle.MouseButton1Click:Connect(function()
	togglePanel(upgradesPanel)
end)
questsToggle.MouseButton1Click:Connect(function()
	togglePanel(questsPanel)
end)
shopToggle.MouseButton1Click:Connect(function()
	togglePanel(shopPanel)
end)
upgradesClose.MouseButton1Click:Connect(function()
	upgradesPanel.Visible = false
end)
questsClose.MouseButton1Click:Connect(function()
	questsPanel.Visible = false
end)
shopClose.MouseButton1Click:Connect(function()
	shopPanel.Visible = false
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt)
	if prompt.Name == "QuestBoardPrompt" then
		openPanel(questsPanel)
	elseif prompt.Name == "ShopPrompt" then
		openPanel(shopPanel)
	end
end)

clickFxRemote.OnClientEvent:Connect(function(amount, crit)
	floatText((crit and "CRIT! +" or "+") .. formatNumber(amount), crit)
	if crit then
		coinBurst(6)
	end
end)

stateRemote.OnClientEvent:Connect(refresh)
popupRemote.OnClientEvent:Connect(showPopup)

readyRemote:FireServer()
