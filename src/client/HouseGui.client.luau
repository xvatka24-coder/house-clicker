--!nocheck
-- Клиент «Дом-Кликер»: аккуратный интерфейс.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local remotes = ReplicatedStorage:WaitForChild("HouseRemotes")
local stateRemote = remotes:WaitForChild("State")
local clickRemote = remotes:WaitForChild("Click")
local upgradeRemote = remotes:WaitForChild("Upgrade")
local popupRemote = remotes:WaitForChild("Popup")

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
card.Size = UDim2.new(0, 420, 0, 150)
card.BackgroundColor3 = DARK
card.BackgroundTransparency = 0.08
card.Parent = gui
corner(card, 22)
stroke(card, Color3.fromRGB(255, 214, 120), 2, 0.55)
gradient(card, Color3.fromRGB(44, 50, 72), Color3.fromRGB(16, 18, 26), 90)

local title = Instance.new("TextLabel")
title.Name = "Title"
title.BackgroundTransparency = 1
title.Position = UDim2.new(0, 0, 0, 10)
title.Size = UDim2.new(1, 0, 0, 18)
title.Font = Enum.Font.GothamBold
title.Text = "ДОМ · КЛИКЕР"
title.TextSize = 13
title.TextColor3 = Color3.fromRGB(150, 190, 230)
title.TextXAlignment = Enum.TextXAlignment.Center
title.Parent = card

local coinsLabel = Instance.new("TextLabel")
coinsLabel.Name = "Coins"
coinsLabel.BackgroundTransparency = 1
coinsLabel.Position = UDim2.new(0, 0, 0, 28)
coinsLabel.Size = UDim2.new(1, 0, 0, 52)
coinsLabel.Font = Enum.Font.GothamBlack
coinsLabel.Text = "0"
coinsLabel.TextSize = 46
coinsLabel.TextColor3 = GOLD
coinsLabel.TextXAlignment = Enum.TextXAlignment.Center
coinsLabel.Parent = card

local coinsCaption = Instance.new("TextLabel")
coinsCaption.Name = "Caption"
coinsCaption.BackgroundTransparency = 1
coinsCaption.Position = UDim2.new(0, 0, 0, 78)
coinsCaption.Size = UDim2.new(1, 0, 0, 16)
coinsCaption.Font = Enum.Font.GothamMedium
coinsCaption.Text = "МОНЕТЫ"
coinsCaption.TextSize = 12
coinsCaption.TextColor3 = Color3.fromRGB(190, 190, 205)
coinsCaption.TextXAlignment = Enum.TextXAlignment.Center
coinsCaption.Parent = card

local levelLabel = Instance.new("TextLabel")
levelLabel.Name = "Level"
levelLabel.BackgroundTransparency = 1
levelLabel.Position = UDim2.new(0.5, 0, 0, 98)
levelLabel.Size = UDim2.new(1, -40, 0, 16)
levelLabel.Font = Enum.Font.GothamBold
levelLabel.Text = "Уровень 1 · доход 0/сек"
levelLabel.TextSize = 14
levelLabel.TextColor3 = Color3.fromRGB(210, 220, 235)
levelLabel.TextXAlignment = Enum.TextXAlignment.Center
levelLabel.Parent = card

local barBg = Instance.new("Frame")
barBg.Name = "BarBg"
barBg.AnchorPoint = Vector2.new(0.5, 0)
barBg.Position = UDim2.new(0.5, 0, 0, 120)
barBg.Size = UDim2.new(0, 340, 0, 12)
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
local function makeButton(name, offsetX, colorTop, colorBottom, textColor, strokeColor)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.AnchorPoint = Vector2.new(0.5, 1)
	btn.Position = UDim2.new(0.5, offsetX, 1, -30)
	btn.Size = UDim2.new(0, 210, 0, 96)
	btn.BackgroundColor3 = colorTop
	btn.AutoButtonColor = false
	btn.Font = Enum.Font.GothamBlack
	btn.TextSize = 30
	btn.TextColor3 = textColor
	btn.Parent = gui
	corner(btn, 24)
	stroke(btn, strokeColor, 2, 0.2)
	gradient(btn, colorTop, colorBottom, 90)
	local scale = Instance.new("UIScale")
	scale.Scale = 1
	scale.Parent = btn
	return btn, scale
end

local clickBtn, clickScale = makeButton("ClickButton", -112,
	Color3.fromRGB(96, 232, 158), Color3.fromRGB(36, 152, 96), Color3.new(1, 1, 1),
	Color3.fromRGB(200, 255, 225))

local clickTitle = Instance.new("TextLabel")
clickTitle.BackgroundTransparency = 1
clickTitle.Position = UDim2.new(0, 0, 0, 26)
clickTitle.Size = UDim2.new(1, 0, 0, 34)
clickTitle.Font = Enum.Font.GothamBlack
clickTitle.Text = "КЛИК"
clickTitle.TextSize = 30
clickTitle.TextColor3 = Color3.new(1, 1, 1)
clickTitle.Parent = clickBtn

local clickHint = Instance.new("TextLabel")
clickHint.BackgroundTransparency = 1
clickHint.Position = UDim2.new(0, 0, 0, 60)
clickHint.Size = UDim2.new(1, 0, 0, 18)
clickHint.Font = Enum.Font.GothamBold
clickHint.Text = "+1"
clickHint.TextSize = 14
clickHint.TextColor3 = Color3.fromRGB(220, 255, 235)
clickHint.Parent = clickBtn

local clickSound = Instance.new("Sound")
clickSound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
clickSound.Volume = 0.35
clickSound.PlaybackSpeed = 1.15
clickSound.Parent = clickBtn

local upgradeBtn, upgradeScale = makeButton("UpgradeButton", 112,
	Color3.fromRGB(252, 216, 120), Color3.fromRGB(196, 144, 40), Color3.fromRGB(42, 32, 12),
	Color3.fromRGB(255, 240, 190))

---------------------------------------------------------------------
-- Всплывающие сообщения
---------------------------------------------------------------------
local popup = Instance.new("TextLabel")
popup.Name = "Popup"
popup.AnchorPoint = Vector2.new(0.5, 0.5)
popup.Position = UDim2.new(0.5, 0, 0.62, 0)
popup.Size = UDim2.new(0, 480, 0, 40)
popup.BackgroundTransparency = 1
popup.Font = Enum.Font.GothamBlack
popup.Text = ""
popup.TextSize = 26
popup.TextColor3 = GOLD
popup.TextStrokeTransparency = 0.4
popup.TextTransparency = 1
popup.Parent = gui

local popupTween = nil
local function showPopup(text)
	popup.Text = text
	if popupTween then
		popupTween:Cancel()
	end
	popup.Position = UDim2.new(0.5, 0, 0.62, 12)
	popup.TextTransparency = 0
	TweenService:Create(popup, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0.62, 0),
	}):Play()
	popupTween = TweenService:Create(popup, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		TextTransparency = 1,
	})
	popupTween:Play()
end

local function floatPlus(amount)
	local lbl = Instance.new("TextLabel")
	lbl.AnchorPoint = Vector2.new(0.5, 0.5)
	lbl.Position = UDim2.new(0.5, -112 + math.random(-30, 30), 1, -140)
	lbl.Size = UDim2.new(0, 120, 0, 40)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.Text = "+" .. formatNumber(amount)
	lbl.TextSize = 26
	lbl.TextColor3 = Color3.fromRGB(150, 255, 190)
	lbl.TextStrokeTransparency = 0.3
	lbl.Parent = gui
	TweenService:Create(lbl, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, lbl.Position.X.Offset, 1, -260),
		TextTransparency = 1,
	}):Play()
	task.delay(0.85, function()
		lbl:Destroy()
	end)
end

---------------------------------------------------------------------
-- Анимация нажатия
---------------------------------------------------------------------
local function pressAnim(scaleObj, btn, restoreColor)
	scaleObj.Scale = 0.92
	TweenService:Create(scaleObj, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1,
	}):Play()
	local tween = TweenService:Create(btn, TweenInfo.new(0.1), {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	})
	tween:Play()
	tween.Completed:Connect(function()
		btn.BackgroundColor3 = restoreColor()
	end)
end

---------------------------------------------------------------------
-- Состояние
---------------------------------------------------------------------
local current = {
	coins = 0, level = 1, nextCost = 50, maxLevel = 12, clickPower = 1, income = 0,
}

local fillTween = nil

local function refresh(state)
	current = state or current

	coinsLabel.Text = formatNumber(current.coins)
	levelLabel.Text = "Уровень " .. tostring(current.level) .. " / " .. tostring(current.maxLevel)
		.. "   ·   доход " .. formatNumber(current.income) .. "/сек"
	clickHint.Text = "+" .. formatNumber(current.clickPower)

	local can = current.nextCost ~= nil and current.coins >= current.nextCost
	upgradeBtn:SetAttribute("CanUpgrade", can)

	if current.nextCost then
		upgradeBtn.Text = "УЛУЧШИТЬ\n" .. formatNumber(current.nextCost)
		upgradeBtn.TextSize = 22
		upgradeBtn.TextColor3 = can and Color3.fromRGB(42, 32, 12) or Color3.fromRGB(190, 182, 160)
		upgradeBtn.BackgroundColor3 = can and Color3.fromRGB(252, 216, 120) or Color3.fromRGB(72, 70, 62)
		local progress = math.clamp(current.coins / current.nextCost, 0, 1)
		if fillTween then
			fillTween:Cancel()
		end
		fillTween = TweenService:Create(barFill, TweenInfo.new(0.25), {
			Size = UDim2.new(progress, 0, 1, 0),
		})
		fillTween:Play()
		barFill.BackgroundColor3 = can and GREEN or Color3.fromRGB(120, 150, 190)
	else
		upgradeBtn.Text = "МАКСИМУМ"
		upgradeBtn.TextSize = 24
		upgradeBtn.TextColor3 = Color3.fromRGB(210, 205, 195)
		upgradeBtn.BackgroundColor3 = Color3.fromRGB(70, 74, 84)
		barFill.Size = UDim2.new(1, 0, 1, 0)
	end
end

-- Сначала отправляем клик на сервер, и только потом анимации:
-- если анимация сломается, монеты всё равно начислятся.
clickBtn.MouseButton1Click:Connect(function()
	clickRemote:FireServer()

	local ok = pcall(function()
		pressAnim(clickScale, clickBtn, function()
			return Color3.fromRGB(96, 232, 158)
		end)
	end)
	if ok then
		pcall(function()
			clickSound.Play()
		end)
		pcall(floatPlus, current.clickPower)
	end
end)

upgradeBtn.MouseButton1Click:Connect(function()
	upgradeRemote:FireServer()

	if not upgradeBtn:GetAttribute("CanUpgrade") then
		pcall(showPopup, "Нужно " .. formatNumber(math.max((current.nextCost or 0) - current.coins, 0)))
		return
	end

	pcall(function()
		pressAnim(upgradeScale, upgradeBtn, function()
			return upgradeBtn:GetAttribute("CanUpgrade") and Color3.fromRGB(252, 216, 120)
				or Color3.fromRGB(72, 70, 62)
		end)
	end)
end)

stateRemote.OnClientEvent:Connect(refresh)
popupRemote.OnClientEvent:Connect(showPopup)
