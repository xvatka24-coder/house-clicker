--!nocheck
-- Клиент «Дом-Кликер»: панель монет, кнопки и дерево улучшений.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local remotes = ReplicatedStorage:WaitForChild("HouseRemotes")
local stateRemote = remotes:WaitForChild("State")
local clickRemote = remotes:WaitForChild("Click")
local upgradeRemote = remotes:WaitForChild("Upgrade")
local buyRemote = remotes:WaitForChild("Buy")
local popupRemote = remotes:WaitForChild("Popup")
local questClaimRemote = remotes:WaitForChild("QuestClaim")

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
local GREEN = Color3.fromRGB(86, 214, 140)
local DARK = Color3.fromRGB(22, 26, 36)

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function stroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color or Color3.fromRGB(255, 255, 255)
	s.Thickness = thickness or 2
	s.Transparency = transparency or 0.4
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function gradient(parent, c1, c2, rotation)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(c1, c2)
	g.Rotation = rotation or 90
	g.Parent = parent
	return g
end

local function formatNumber(n)
	n = math.floor((n or 0) + 0.5)
	local s = tostring(n)
	local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (out:gsub("^%s+", ""))
end

---------------------------------------------------------------------
-- Верхняя карточка
---------------------------------------------------------------------
local card = Instance.new("Frame")
card.Name = "Card"
card.AnchorPoint = Vector2.new(0.5, 0)
card.Position = UDim2.new(0.5, 0, 0, 18)
card.Size = UDim2.new(0, 400, 0, 146)
card.BackgroundColor3 = DARK
card.BackgroundTransparency = 0.08
card.Parent = gui
corner(card, 22)
stroke(card, GOLD, 2, 0.55)
gradient(card, Color3.fromRGB(44, 50, 72), Color3.fromRGB(16, 18, 26), 90)

local coinsLabel = Instance.new("TextLabel")
coinsLabel.Name = "Coins"
coinsLabel.BackgroundTransparency = 1
coinsLabel.Position = UDim2.new(0, 0, 0, 26)
coinsLabel.Size = UDim2.new(1, 0, 0, 50)
coinsLabel.Font = Enum.Font.GothamBlack
coinsLabel.Text = "0"
coinsLabel.TextSize = 44
coinsLabel.TextColor3 = GOLD
coinsLabel.TextXAlignment = Enum.TextXAlignment.Center
coinsLabel.Parent = card

local infoLabel = Instance.new("TextLabel")
infoLabel.Name = "Info"
infoLabel.BackgroundTransparency = 1
infoLabel.Position = UDim2.new(0, 0, 0, 76)
infoLabel.Size = UDim2.new(1, 0, 0, 18)
infoLabel.Font = Enum.Font.GothamBold
infoLabel.Text = "Уровень 1 · доход 0/сек"
infoLabel.TextSize = 14
infoLabel.TextColor3 = Color3.fromRGB(210, 220, 235)
infoLabel.TextXAlignment = Enum.TextXAlignment.Center
infoLabel.Parent = card

local barBg = Instance.new("Frame")
barBg.Name = "BarBg"
barBg.AnchorPoint = Vector2.new(0.5, 0)
barBg.Position = UDim2.new(0.5, 0, 0, 104)
barBg.Size = UDim2.new(0, 320, 0, 12)
barBg.BackgroundColor3 = Color3.fromRGB(46, 50, 62)
barBg.BorderSizePixel = 0
barBg.Parent = card
corner(barBg, 6)

local barFill = Instance.new("Frame")
barFill.Name = "Fill"
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = GREEN
barFill.BorderSizePixel = 0
barFill.Parent = barBg
corner(barFill, 6)
gradient(barFill, Color3.fromRGB(120, 240, 170), Color3.fromRGB(48, 168, 108), 0)

---------------------------------------------------------------------
-- Кнопки снизу
---------------------------------------------------------------------
local clickBtn = Instance.new("TextButton")
clickBtn.Name = "ClickButton"
clickBtn.AnchorPoint = Vector2.new(0.5, 1)
clickBtn.Position = UDim2.new(0.5, -108, 1, -26)
clickBtn.Size = UDim2.new(0, 200, 0, 92)
clickBtn.BackgroundColor3 = Color3.fromRGB(96, 232, 158)
clickBtn.AutoButtonColor = false
clickBtn.Text = ""
clickBtn.Parent = gui
corner(clickBtn, 24)
stroke(clickBtn, Color3.fromRGB(200, 255, 225), 2, 0.18)
gradient(clickBtn, Color3.fromRGB(96, 232, 158), Color3.fromRGB(36, 152, 96), 90)

local clickTitle = Instance.new("TextLabel")
clickTitle.BackgroundTransparency = 1
clickTitle.Position = UDim2.new(0, 0, 0, 24)
clickTitle.Size = UDim2.new(1, 0, 0, 34)
clickTitle.Font = Enum.Font.GothamBlack
clickTitle.Text = "КЛИК"
clickTitle.TextSize = 30
clickTitle.TextColor3 = Color3.new(1, 1, 1)
clickTitle.Parent = clickBtn

local clickHint = Instance.new("TextLabel")
clickHint.BackgroundTransparency = 1
clickHint.Position = UDim2.new(0, 0, 0, 58)
clickHint.Size = UDim2.new(1, 0, 0, 18)
clickHint.Font = Enum.Font.GothamBold
clickHint.Text = "+1"
clickHint.TextSize = 14
clickHint.TextColor3 = Color3.fromRGB(220, 255, 235)
clickHint.Parent = clickBtn

local clickScale = Instance.new("UIScale")
clickScale.Parent = clickBtn

local clickSound = Instance.new("Sound")
clickSound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
clickSound.Volume = 0.3
clickSound.Parent = clickBtn

local upgradeBtn = Instance.new("TextButton")
upgradeBtn.Name = "UpgradeButton"
upgradeBtn.AnchorPoint = Vector2.new(0.5, 1)
upgradeBtn.Position = UDim2.new(0.5, 108, 1, -26)
upgradeBtn.Size = UDim2.new(0, 200, 0, 92)
upgradeBtn.BackgroundColor3 = Color3.fromRGB(252, 216, 120)
upgradeBtn.AutoButtonColor = false
upgradeBtn.Font = Enum.Font.GothamBlack
upgradeBtn.TextSize = 21
upgradeBtn.TextColor3 = Color3.fromRGB(42, 32, 12)
upgradeBtn.Text = "УЛУЧШИТЬ"
upgradeBtn.Parent = gui
corner(upgradeBtn, 24)
stroke(upgradeBtn, Color3.fromRGB(255, 240, 190), 2, 0.2)
gradient(upgradeBtn, Color3.fromRGB(252, 216, 120), Color3.fromRGB(196, 144, 40), 90)

local upgradeScale = Instance.new("UIScale")
upgradeScale.Parent = upgradeBtn

---------------------------------------------------------------------
-- Панель улучшений (дерево прокачки)
---------------------------------------------------------------------
local panel = Instance.new("Frame")
panel.Name = "Upgrades"
panel.AnchorPoint = Vector2.new(1, 0.5)
panel.Position = UDim2.new(1, -18, 0.5, 0)
panel.Size = UDim2.new(0, 300, 0, 460)
panel.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
panel.BackgroundTransparency = 0.06
panel.Parent = gui
corner(panel, 18)
stroke(panel, Color3.fromRGB(120, 190, 255), 2, 0.4)

local panelTitle = Instance.new("TextLabel")
panelTitle.BackgroundTransparency = 1
panelTitle.Position = UDim2.new(0, 0, 0, 10)
panelTitle.Size = UDim2.new(1, 0, 0, 22)
panelTitle.Font = Enum.Font.GothamBlack
panelTitle.Text = "УЛУЧШЕНИЯ"
panelTitle.TextSize = 15
panelTitle.TextColor3 = Color3.fromRGB(170, 220, 255)
panelTitle.TextXAlignment = Enum.TextXAlignment.Center
panelTitle.Parent = panel

local rows = {}
for i, def in ipairs(Config.UPGRADES) do
	local row = Instance.new("Frame")
	row.Name = def.id
	row.Position = UDim2.new(0, 12, 0, 34 + (i - 1) * 66)
	row.Size = UDim2.new(1, -24, 0, 60)
	row.BackgroundColor3 = Color3.fromRGB(32, 38, 52)
	row.BackgroundTransparency = 0.15
	row.Parent = panel
	corner(row, 12)

	local nameLabel = Instance.new("TextLabel")
	nameLabel.BackgroundTransparency = 1
	nameLabel.Position = UDim2.new(0, 10, 0, 6)
	nameLabel.Size = UDim2.new(1, -90, 0, 18)
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.Text = def.name
	nameLabel.TextSize = 14
	nameLabel.TextColor3 = Color3.fromRGB(235, 240, 250)
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Parent = row

	local hintLabel = Instance.new("TextLabel")
	hintLabel.Name = "Hint"
	hintLabel.BackgroundTransparency = 1
	hintLabel.Position = UDim2.new(0, 10, 0, 24)
	hintLabel.Size = UDim2.new(1, -90, 0, 16)
	hintLabel.Font = Enum.Font.GothamMedium
	hintLabel.Text = def.hint
	hintLabel.TextSize = 12
	hintLabel.TextColor3 = Color3.fromRGB(160, 180, 205)
	hintLabel.TextXAlignment = Enum.TextXAlignment.Left
	hintLabel.Parent = row

	local levelLabel = Instance.new("TextLabel")
	levelLabel.Name = "Level"
	levelLabel.BackgroundTransparency = 1
	levelLabel.Position = UDim2.new(0, 10, 0, 42)
	levelLabel.Size = UDim2.new(1, -90, 0, 14)
	levelLabel.Font = Enum.Font.GothamBold
	levelLabel.Text = "ур. 0"
	levelLabel.TextSize = 12
	levelLabel.TextColor3 = Color3.fromRGB(140, 200, 255)
	levelLabel.TextXAlignment = Enum.TextXAlignment.Left
	levelLabel.Parent = row

	local buyBtn = Instance.new("TextButton")
	buyBtn.Name = "Buy"
	buyBtn.AnchorPoint = Vector2.new(1, 0.5)
	buyBtn.Position = UDim2.new(1, -8, 0.5, 0)
	buyBtn.Size = UDim2.new(0, 78, 0, 40)
	buyBtn.BackgroundColor3 = Color3.fromRGB(96, 200, 150)
	buyBtn.Font = Enum.Font.GothamBold
	buyBtn.TextSize = 13
	buyBtn.TextColor3 = Color3.fromRGB(16, 32, 24)
	buyBtn.Text = "Купить"
	buyBtn.AutoButtonColor = false
	buyBtn.Parent = row
	corner(buyBtn, 10)

	buyBtn.MouseButton1Click:Connect(function()
		buyRemote:FireServer(def.id)
	end)

	rows[def.id] = {
		def = def, row = row, buyBtn = buyBtn, levelLabel = levelLabel,
	}
end

---------------------------------------------------------------------
-- Задания у доски и в быстром меню
---------------------------------------------------------------------
local questToggle = Instance.new("TextButton")
questToggle.Name = "QuestToggle"
questToggle.Position = UDim2.new(0, 18, 0, 178)
questToggle.Size = UDim2.new(0, 148, 0, 42)
questToggle.BackgroundColor3 = Color3.fromRGB(42, 86, 116)
questToggle.AutoButtonColor = false
questToggle.Font = Enum.Font.GothamBlack
questToggle.Text = "ЗАДАНИЯ"
questToggle.TextSize = 15
questToggle.TextColor3 = Color3.fromRGB(235, 246, 255)
questToggle.Parent = gui
corner(questToggle, 14)
stroke(questToggle, Color3.fromRGB(150, 210, 255), 1.5, 0.3)

local questPanel = Instance.new("Frame")
questPanel.Name = "QuestPanel"
questPanel.Position = UDim2.new(0, 18, 0, 230)
questPanel.Size = UDim2.new(0, 300, 0, 300)
questPanel.BackgroundColor3 = Color3.fromRGB(20, 27, 38)
questPanel.BackgroundTransparency = 0.04
questPanel.Visible = false
questPanel.Parent = gui
corner(questPanel, 18)
stroke(questPanel, Color3.fromRGB(110, 190, 240), 2, 0.35)

local questHeading = Instance.new("TextLabel")
questHeading.BackgroundTransparency = 1
questHeading.Position = UDim2.new(0, 14, 0, 10)
questHeading.Size = UDim2.new(1, -54, 0, 24)
questHeading.Font = Enum.Font.GothamBlack
questHeading.Text = "ДОСКА ЗАДАНИЙ"
questHeading.TextSize = 15
questHeading.TextColor3 = Color3.fromRGB(180, 225, 255)
questHeading.TextXAlignment = Enum.TextXAlignment.Left
questHeading.Parent = questPanel

local questClose = Instance.new("TextButton")
questClose.Position = UDim2.new(1, -38, 0, 7)
questClose.Size = UDim2.new(0, 28, 0, 28)
questClose.BackgroundColor3 = Color3.fromRGB(54, 64, 80)
questClose.Font = Enum.Font.GothamBold
questClose.Text = "×"
questClose.TextSize = 20
questClose.TextColor3 = Color3.new(1, 1, 1)
questClose.Parent = questPanel
corner(questClose, 9)

local questList = Instance.new("ScrollingFrame")
questList.Name = "QuestList"
questList.Position = UDim2.new(0, 9, 0, 42)
questList.Size = UDim2.new(1, -18, 1, -50)
questList.BackgroundTransparency = 1
questList.BorderSizePixel = 0
questList.ScrollBarThickness = 4
questList.CanvasSize = UDim2.new(0, 0, 0, #Config.QUESTS * 74)
questList.Parent = questPanel

local questRows = {}
for index, def in ipairs(Config.QUESTS) do
	local row = Instance.new("Frame")
	row.Name = def.id
	row.Position = UDim2.new(0, 2, 0, (index - 1) * 74)
	row.Size = UDim2.new(1, -10, 0, 68)
	row.BackgroundColor3 = Color3.fromRGB(34, 43, 58)
	row.BackgroundTransparency = 0.08
	row.Parent = questList
	corner(row, 11)

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "Name"
	nameLabel.BackgroundTransparency = 1
	nameLabel.Position = UDim2.new(0, 9, 0, 5)
	nameLabel.Size = UDim2.new(1, -88, 0, 18)
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.Text = def.name
	nameLabel.TextSize = 13
	nameLabel.TextColor3 = Color3.fromRGB(240, 245, 252)
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Parent = row

	local hintLabel = Instance.new("TextLabel")
	hintLabel.Name = "Hint"
	hintLabel.BackgroundTransparency = 1
	hintLabel.Position = UDim2.new(0, 9, 0, 23)
	hintLabel.Size = UDim2.new(1, -88, 0, 15)
	hintLabel.Font = Enum.Font.GothamMedium
	hintLabel.Text = def.hint
	hintLabel.TextSize = 10
	hintLabel.TextColor3 = Color3.fromRGB(170, 190, 210)
	hintLabel.TextXAlignment = Enum.TextXAlignment.Left
	hintLabel.Parent = row

	local progressLabel = Instance.new("TextLabel")
	progressLabel.Name = "Progress"
	progressLabel.BackgroundTransparency = 1
	progressLabel.Position = UDim2.new(0, 9, 0, 40)
	progressLabel.Size = UDim2.new(1, -88, 0, 15)
	progressLabel.Font = Enum.Font.GothamBold
	progressLabel.Text = "0 / 0 · награда 0"
	progressLabel.TextSize = 10
	progressLabel.TextColor3 = Color3.fromRGB(195, 215, 235)
	progressLabel.TextXAlignment = Enum.TextXAlignment.Left
	progressLabel.Parent = row

	local progressBg = Instance.new("Frame")
	progressBg.Position = UDim2.new(0, 9, 0, 58)
	progressBg.Size = UDim2.new(1, -94, 0, 5)
	progressBg.BackgroundColor3 = Color3.fromRGB(64, 76, 92)
	progressBg.BorderSizePixel = 0
	progressBg.Parent = row
	corner(progressBg, 3)

	local progressFill = Instance.new("Frame")
	progressFill.Name = "Fill"
	progressFill.Size = UDim2.new(0, 0, 1, 0)
	progressFill.BackgroundColor3 = Color3.fromRGB(88, 205, 150)
	progressFill.BorderSizePixel = 0
	progressFill.Parent = progressBg
	corner(progressFill, 3)

	local claimBtn = Instance.new("TextButton")
	claimBtn.Name = "Claim"
	claimBtn.AnchorPoint = Vector2.new(1, 0.5)
	claimBtn.Position = UDim2.new(1, -7, 0.5, 0)
	claimBtn.Size = UDim2.new(0, 72, 0, 36)
	claimBtn.BackgroundColor3 = Color3.fromRGB(68, 78, 94)
	claimBtn.AutoButtonColor = false
	claimBtn.Font = Enum.Font.GothamBold
	claimBtn.Text = "В РАБОТЕ"
	claimBtn.TextSize = 10
	claimBtn.TextColor3 = Color3.fromRGB(180, 190, 205)
	claimBtn.Parent = row
	corner(claimBtn, 9)
	claimBtn.MouseButton1Click:Connect(function()
		questClaimRemote:FireServer(def.id)
	end)

	questRows[def.id] = {
		nameLabel = nameLabel,
		progressLabel = progressLabel,
		progressFill = progressFill,
		claimBtn = claimBtn,
	}
end

questToggle.MouseButton1Click:Connect(function()
	questPanel.Visible = not questPanel.Visible
end)
questClose.MouseButton1Click:Connect(function()
	questPanel.Visible = false
end)
ProximityPromptService.PromptTriggered:Connect(function(prompt)
	if prompt.Name == "QuestBoardPrompt" then
		questPanel.Visible = true
	end
end)

---------------------------------------------------------------------
-- Всплывающие сообщения и «+N»
---------------------------------------------------------------------
local popup = Instance.new("TextLabel")
popup.Name = "Popup"
popup.AnchorPoint = Vector2.new(0.5, 0.5)
popup.Position = UDim2.new(0.5, 0, 0.6, 0)
popup.Size = UDim2.new(0, 520, 0, 40)
popup.BackgroundTransparency = 1
popup.Font = Enum.Font.GothamBlack
popup.Text = ""
popup.TextSize = 24
popup.TextColor3 = GOLD
popup.TextStrokeTransparency = 0.4
popup.TextTransparency = 1
popup.Parent = gui

local popupTween
local function showPopup(text)
	popup.Text = text
	if popupTween then
		popupTween:Cancel()
	end
	popup.TextTransparency = 0
	popupTween = TweenService:Create(popup, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		TextTransparency = 1,
	})
	popupTween:Play()
end

local function floatPlus(amount)
	local lbl = Instance.new("TextLabel")
	lbl.AnchorPoint = Vector2.new(0.5, 0.5)
	lbl.Position = UDim2.new(0.5, -108 + math.random(-26, 26), 1, -130)
	lbl.Size = UDim2.new(0, 120, 0, 40)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.Text = "+" .. formatNumber(amount)
	lbl.TextSize = 26
	lbl.TextColor3 = Color3.fromRGB(150, 255, 190)
	lbl.TextStrokeTransparency = 0.3
	lbl.Parent = gui
	TweenService:Create(lbl, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, lbl.Position.X.Offset, 1, -250),
		TextTransparency = 1,
	}):Play()
	task.delay(0.85, function()
		lbl:Destroy()
	end)
end

local function pressAnim(scaleObj, btn)
	scaleObj.Scale = 0.92
	TweenService:Create(scaleObj, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1,
	}):Play()
	local original = btn.BackgroundColor3
	TweenService:Create(btn, TweenInfo.new(0.1), {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	}):Play()
	task.delay(0.12, function()
		btn.BackgroundColor3 = original
	end)
end

---------------------------------------------------------------------
-- Обновление интерфейса
---------------------------------------------------------------------
local current = {
	coins = 0, level = 1, nextCost = 50, maxLevel = 12, clickPower = 1, income = 0, up = {}, quests = {},
}

local fillTween

local function refresh(state)
	current = state or current
	local up = current.up or {}

	coinsLabel.Text = formatNumber(current.coins)
	infoLabel.Text = "Уровень " .. tostring(current.level) .. " · доход "
		.. formatNumber(current.income) .. "/сек"
	clickHint.Text = "+" .. formatNumber(current.clickPower)

	local can = current.nextCost ~= nil and current.coins >= current.nextCost
	upgradeBtn:SetAttribute("CanUpgrade", can)
	if current.nextCost then
		upgradeBtn.Text = "УЛУЧШИТЬ\n" .. formatNumber(current.nextCost)
		upgradeBtn.BackgroundColor3 = can and Color3.fromRGB(252, 216, 120) or Color3.fromRGB(84, 80, 70)
		upgradeBtn.TextColor3 = can and Color3.fromRGB(42, 32, 12) or Color3.fromRGB(180, 176, 165)
		local progress = math.clamp(current.coins / current.nextCost, 0, 1)
		if fillTween then
			fillTween:Cancel()
		end
		fillTween = TweenService:Create(barFill, TweenInfo.new(0.25), {
			Size = UDim2.new(progress, 0, 1, 0),
		})
		fillTween:Play()
	else
		upgradeBtn.Text = "МАКСИМУМ"
		barFill.Size = UDim2.new(1, 0, 1, 0)
	end

	for id, info in pairs(rows) do
		local lv = up[id] or 0
		info.levelLabel.Text = "ур. " .. tostring(lv) .. " / " .. tostring(info.def.maxLevel)
		if lv >= info.def.maxLevel then
			info.buyBtn.Text = "Макс"
			info.buyBtn.BackgroundColor3 = Color3.fromRGB(70, 78, 92)
			info.buyBtn.TextColor3 = Color3.fromRGB(170, 178, 190)
		else
			local cost = Config.upgradeCost(info.def, lv)
			info.buyBtn.Text = formatNumber(cost)
			local affordable = current.coins >= cost
			info.buyBtn.BackgroundColor3 = affordable and Color3.fromRGB(96, 200, 150)
				or Color3.fromRGB(74, 82, 96)
			info.buyBtn.TextColor3 = affordable and Color3.fromRGB(16, 32, 24)
				or Color3.fromRGB(165, 172, 186)
		end
	end

	local quests = {}
	for _, quest in ipairs(current.quests or {}) do
		quests[quest.id] = quest
	end
	for id, view in pairs(questRows) do
		local quest = quests[id]
		if quest then
			local progress = math.clamp(quest.progress / math.max(quest.target, 1), 0, 1)
			view.nameLabel.Text = quest.name .. " · серия " .. tostring(quest.stage)
			view.progressLabel.Text = formatNumber(quest.progress) .. "/" .. formatNumber(quest.target)
				.. " · +" .. formatNumber(quest.reward)
			view.progressFill.Size = UDim2.new(progress, 0, 1, 0)
			view.claimBtn.Active = quest.complete
			view.claimBtn.Text = quest.complete and "ЗАБРАТЬ" or "В РАБОТЕ"
			view.claimBtn.BackgroundColor3 = quest.complete and Color3.fromRGB(250, 207, 99)
				or Color3.fromRGB(68, 78, 94)
			view.claimBtn.TextColor3 = quest.complete and Color3.fromRGB(45, 34, 12)
				or Color3.fromRGB(180, 190, 205)
		else
			view.claimBtn.Active = false
			view.claimBtn.Text = "ЗАГРУЗКА"
		end
	end
end

---------------------------------------------------------------------
-- Обработчики
---------------------------------------------------------------------
clickBtn.MouseButton1Click:Connect(function()
	clickRemote:FireServer()
	pcall(pressAnim, clickScale, clickBtn)
	pcall(function()
		clickSound.Play()
	end)
	pcall(floatPlus, current.clickPower)
end)

upgradeBtn.MouseButton1Click:Connect(function()
	upgradeRemote:FireServer()
	if not upgradeBtn:GetAttribute("CanUpgrade") then
		pcall(showPopup, "Нужно " .. formatNumber(math.max((current.nextCost or 0) - current.coins, 0)))
		return
	end
	pcall(pressAnim, upgradeScale, upgradeBtn)
end)

stateRemote.OnClientEvent:Connect(refresh)
popupRemote.OnClientEvent:Connect(showPopup)
