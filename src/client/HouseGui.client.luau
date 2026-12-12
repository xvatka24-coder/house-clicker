--!nocheck
-- Клиент «Дом-кликер»: интерфейс. Rojo кладёт файл в StarterPlayer/StarterPlayerScripts.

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

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function stroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color or Color3.fromRGB(255, 255, 255)
	s.Thickness = thickness or 2
	s.Transparency = transparency or 0.35
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
end

local function gradient(parent, c1, c2, rotation)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(c1, c2)
	g.Rotation = rotation or 90
	g.Parent = parent
end

local function label(parent, name, pos, size, text, textSize, color, font)
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Position = pos
	l.Size = size
	l.Font = font or Enum.Font.GothamBold
	l.Text = text
	l.TextSize = textSize
	l.TextColor3 = color or Color3.fromRGB(255, 255, 255)
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = parent
	return l
end

local function formatNumber(n)
	n = math.floor((n or 0) + 0.5)
	local s = tostring(n)
	local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (out:gsub("^%s+", ""))
end

---------------------------------------------------------------------
-- Верхняя панель
---------------------------------------------------------------------
local hud = Instance.new("Frame")
hud.Name = "Hud"
hud.AnchorPoint = Vector2.new(0.5, 0)
hud.Position = UDim2.new(0.5, 0, 0, 16)
hud.Size = UDim2.new(0, 440, 0, 112)
hud.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
hud.BackgroundTransparency = 0.12
hud.Parent = gui
corner(hud, 18)
stroke(hud, Color3.fromRGB(120, 190, 255), 2, 0.3)
gradient(hud, Color3.fromRGB(34, 40, 58), Color3.fromRGB(14, 16, 22), 90)

local hudTitle = label(hud, "Title", UDim2.new(0, 18, 0, 10), UDim2.new(1, -36, 0, 26),
	"ДОМ-КЛИКЕР", 18, Color3.fromRGB(170, 220, 255))
hudTitle.TextXAlignment = Enum.TextXAlignment.Center

local coinsLabel = label(hud, "Coins", UDim2.new(0, 18, 0, 36), UDim2.new(1, -36, 0, 34),
	"Монеты: 0", 28, Color3.fromRGB(255, 226, 140))
coinsLabel.TextXAlignment = Enum.TextXAlignment.Center

local levelLabel = label(hud, "Level", UDim2.new(0, 18, 0, 72), UDim2.new(1, -36, 0, 16),
	"Уровень дома: 1", 15, Color3.fromRGB(215, 225, 240))
levelLabel.TextXAlignment = Enum.TextXAlignment.Center

local incomeLabel = label(hud, "Income", UDim2.new(0, 18, 0, 88), UDim2.new(1, -36, 0, 16),
	"Доход: 0/сек · Клик: 0", 14, Color3.fromRGB(140, 200, 255))
incomeLabel.TextXAlignment = Enum.TextXAlignment.Center

---------------------------------------------------------------------
-- Кнопки
---------------------------------------------------------------------
local clickBtn = Instance.new("TextButton")
clickBtn.Name = "ClickButton"
clickBtn.AnchorPoint = Vector2.new(0.5, 1)
clickBtn.Position = UDim2.new(0.5, -100, 1, -26)
clickBtn.Size = UDim2.new(0, 200, 0, 88)
clickBtn.BackgroundColor3 = Color3.fromRGB(66, 196, 128)
clickBtn.Text = "КЛИК"
clickBtn.TextSize = 34
clickBtn.Font = Enum.Font.GothamBlack
clickBtn.TextColor3 = Color3.new(1, 1, 1)
clickBtn.AutoButtonColor = false
clickBtn.Parent = gui
corner(clickBtn, 22)
stroke(clickBtn, Color3.fromRGB(200, 255, 225), 2, 0.15)
gradient(clickBtn, Color3.fromRGB(96, 232, 158), Color3.fromRGB(36, 152, 96), 90)

local clickScale = Instance.new("UIScale")
clickScale.Scale = 1
clickScale.Parent = clickBtn

local clickSound = Instance.new("Sound")
clickSound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
clickSound.Volume = 0.35
clickSound.PlaybackSpeed = 1.15
clickSound.Parent = clickBtn

local upgradeBtn = Instance.new("TextButton")
upgradeBtn.Name = "UpgradeButton"
upgradeBtn.AnchorPoint = Vector2.new(0.5, 1)
upgradeBtn.Position = UDim2.new(0.5, 100, 1, -26)
upgradeBtn.Size = UDim2.new(0, 200, 0, 88)
upgradeBtn.BackgroundColor3 = Color3.fromRGB(235, 186, 70)
upgradeBtn.Text = "Улучшить · 50"
upgradeBtn.TextSize = 24
upgradeBtn.Font = Enum.Font.GothamBlack
upgradeBtn.TextColor3 = Color3.fromRGB(40, 30, 10)
upgradeBtn.AutoButtonColor = false
upgradeBtn.Parent = gui
corner(upgradeBtn, 22)
stroke(upgradeBtn, Color3.fromRGB(255, 236, 180), 2, 0.2)
gradient(upgradeBtn, Color3.fromRGB(252, 216, 120), Color3.fromRGB(196, 144, 40), 90)

local upgradeScale = Instance.new("UIScale")
upgradeScale.Scale = 1
upgradeScale.Parent = upgradeBtn

---------------------------------------------------------------------
-- Всплывающее сообщение
---------------------------------------------------------------------
local popup = label(gui, "Popup",
	UDim2.new(0.5, -220, 0.30, 0), UDim2.new(0, 440, 0, 34),
	"", 22, Color3.fromRGB(255, 232, 150))
popup.TextXAlignment = Enum.TextXAlignment.Center
popup.TextTransparency = 1

local popupTween = nil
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

---------------------------------------------------------------------
-- Анимация нажатия
---------------------------------------------------------------------
local function pressAnim(scaleObj, btn)
	scaleObj.Scale = 0.9
	TweenService:Create(scaleObj, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1,
	}):Play()

	local tween = TweenService:Create(btn, TweenInfo.new(0.12), {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	})
	tween:Play()
	tween.Completed:Connect(function()
		if btn == clickBtn then
			btn.BackgroundColor3 = Color3.fromRGB(66, 196, 128)
		else
			btn.BackgroundColor3 = (upgradeBtn:GetAttribute("CanUpgrade") and Color3.fromRGB(235, 186, 70))
				or Color3.fromRGB(110, 96, 70)
		end
	end)
end

---------------------------------------------------------------------
-- Отрисовка состояния
---------------------------------------------------------------------
local current = {
	coins = 0, level = 1, nextCost = 50, maxLevel = 12, clickPower = 1, income = 0,
}

local function refresh(state)
	current = state or current

	coinsLabel.Text = "Монеты: " .. formatNumber(current.coins)
	levelLabel.Text = "Уровень дома: " .. tostring(current.level) .. " / " .. tostring(current.maxLevel)
	incomeLabel.Text = "Доход: " .. formatNumber(current.income) .. "/сек · Клик: " .. formatNumber(current.clickPower)

	if current.nextCost then
		upgradeBtn.Text = "Улучшить · " .. formatNumber(current.nextCost)
		local can = current.coins >= current.nextCost
		upgradeBtn:SetAttribute("CanUpgrade", can)
		upgradeBtn.BackgroundColor3 = can and Color3.fromRGB(235, 186, 70) or Color3.fromRGB(110, 96, 70)
		upgradeBtn.TextColor3 = can and Color3.fromRGB(40, 30, 10) or Color3.fromRGB(180, 180, 190)
	else
		upgradeBtn.Text = "МАКС. УРОВЕНЬ"
		upgradeBtn:SetAttribute("CanUpgrade", false)
		upgradeBtn.BackgroundColor3 = Color3.fromRGB(80, 82, 94)
		upgradeBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
	end
end

---------------------------------------------------------------------
-- Обработчики
---------------------------------------------------------------------
clickBtn.MouseButton1Click:Connect(function()
	pressAnim(clickScale, clickBtn)
	clickSound.Play()
	clickRemote:FireServer()
end)

upgradeBtn.MouseButton1Click:Connect(function()
	if not upgradeBtn:GetAttribute("CanUpgrade") then
		showPopup("Не хватает монет")
		return
	end
	pressAnim(upgradeScale, upgradeBtn)
	upgradeRemote:FireServer()
end)

stateRemote.OnClientEvent:Connect(refresh)
popupRemote.OnClientEvent:Connect(showPopup)
