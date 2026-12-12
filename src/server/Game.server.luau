--!nocheck
-- Сервер «Дом-кликер». Rojo кладёт этот файл в ServerScriptService/Server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MAX_LEVEL = 12
local START_COINS = 0
local UPGRADE_COSTS = {
	[1] = 50, [2] = 150, [3] = 400, [4] = 1000, [5] = 2500, [6] = 6000,
	[7] = 15000, [8] = 35000, [9] = 80000, [10] = 200000, [11] = 500000,
}

local function clickPower(level)
	return 1 + (level - 1) * 2
end

local function incomePerSecond(level)
	return (level - 1) * 2
end

---------------------------------------------------------------------
-- Remote-события
---------------------------------------------------------------------
local remotes = ReplicatedStorage:FindFirstChild("HouseRemotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "HouseRemotes"
	remotes.Parent = ReplicatedStorage
end

local function ensureRemote(name, class)
	local r = remotes:FindFirstChild(name)
	if not r then
		r = Instance.new(class)
		r.Name = name
		r.Parent = remotes
	end
	return r
end

local clickRemote = ensureRemote("Click", "RemoteEvent")
local upgradeRemote = ensureRemote("Upgrade", "RemoteEvent")
local stateRemote = ensureRemote("State", "RemoteEvent")
local popupRemote = ensureRemote("Popup", "RemoteEvent")

---------------------------------------------------------------------
-- Визуал дома
---------------------------------------------------------------------
local COLORS = {
	stone = Color3.fromRGB(150, 150, 158),
	wall = Color3.fromRGB(238, 231, 214),
	wall2 = Color3.fromRGB(222, 208, 184),
	roof = Color3.fromRGB(148, 58, 52),
	roof2 = Color3.fromRGB(84, 44, 40),
	trim = Color3.fromRGB(96, 62, 38),
	glass = Color3.fromRGB(160, 214, 240),
	wood = Color3.fromRGB(122, 86, 56),
	leaf = Color3.fromRGB(64, 142, 72),
	pool = Color3.fromRGB(72, 158, 214),
	gold = Color3.fromRGB(236, 196, 86),
	light = Color3.fromRGB(255, 236, 170),
}

local function makePart(parent, size, cf, color, material)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function buildHouse(model, level, base)
	model:ClearAllChildren()

	local fw = 16 + (level - 1) * 2
	local fd = 12 + (level - 1) * 1.5
	local wallH = 6 + (level >= 6 and 5 or 0)
	local t = 0.5

	makePart(model, Vector3.new(fw + 2, 1, fd + 2), base * CFrame.new(0, 0.5, 0), COLORS.stone, Enum.Material.Concrete)

	makePart(model, Vector3.new(fw, wallH, t), base * CFrame.new(0, 1 + wallH / 2, -fd / 2), COLORS.wall, Enum.Material.Plaster)
	makePart(model, Vector3.new(t, wallH, fd), base * CFrame.new(-fw / 2, 1 + wallH / 2, 0), COLORS.wall2, Enum.Material.Plaster)
	makePart(model, Vector3.new(t, wallH, fd), base * CFrame.new(fw / 2, 1 + wallH / 2, 0), COLORS.wall2, Enum.Material.Plaster)

	local doorW = 4
	local sideW = (fw - doorW) / 2
	local frontZ = fd / 2
	makePart(model, Vector3.new(sideW, wallH, t), base * CFrame.new(-(doorW / 2 + sideW / 2), 1 + wallH / 2, frontZ), COLORS.wall, Enum.Material.Plaster)
	makePart(model, Vector3.new(sideW, wallH, t), base * CFrame.new((doorW / 2 + sideW / 2), 1 + wallH / 2, frontZ), COLORS.wall, Enum.Material.Plaster)
	makePart(model, Vector3.new(doorW, wallH - 4.5, t), base * CFrame.new(0, 1 + 4.5 + (wallH - 4.5) / 2, frontZ), COLORS.wall, Enum.Material.Plaster)
	makePart(model, Vector3.new(doorW - 0.6, 4.2, 0.25), base * CFrame.new(0, 1 + 2.1, frontZ + 0.4), COLORS.trim, Enum.Material.Wood)
	makePart(model, Vector3.new(doorW + 1.5, 0.4, 2.5), base * CFrame.new(0, 1.2, frontZ + 2), COLORS.stone, Enum.Material.Concrete)

	local topY = 1 + wallH
	local tilt = math.rad(24)
	local roofLen = fd / 2.8
	local ridgeY = topY + math.sin(tilt) * roofLen
	for _, s in ipairs({ -1, 1 }) do
		local cf = base
			* CFrame.new(0, (topY + ridgeY) / 2, s * fd / 4)
			* CFrame.Angles(s * tilt, 0, 0)
		makePart(model, Vector3.new(fw + 2, 0.4, roofLen * 1.7), cf, (level >= 10) and COLORS.gold or COLORS.roof, Enum.Material.Slate)
	end

	for i = 1, math.min(level + 1, 8) do
		local row = math.floor((i - 1) / 2)
		local sideZ = ((i % 2 == 1) and -1 or 1) * (fd / 4)
		local y = 3 + row * 2.2
		makePart(model, Vector3.new(0.25, 1.8, 2.2), base * CFrame.new(-fw / 2 - 0.05, y, sideZ), COLORS.glass, Enum.Material.Glass)
		makePart(model, Vector3.new(0.25, 1.8, 2.2), base * CFrame.new(fw / 2 + 0.05, y, sideZ), COLORS.glass, Enum.Material.Glass)
	end

	for lv = 2, level, 2 do
		local y = 1 + wallH * (lv - 1) / level
		makePart(model, Vector3.new(fw * 0.6, 0.35, 3), base * CFrame.new(0, y, frontZ + 1.5), COLORS.trim, Enum.Material.Wood)
	end

	if level >= 3 then
		makePart(model, Vector3.new(1.6, 4.5, 1.6), base * CFrame.new(fw / 2 - 2.5, topY + 2, -fd / 4), COLORS.roof2, Enum.Material.Brick)
	end

	if level >= 7 then
		local gBase = base * CFrame.new(fw / 2 + 5, 0, -1)
		local gw, gh, gd = 9, 5, 10
		makePart(model, Vector3.new(gw, 0.5, gd), gBase * CFrame.new(0, 0.25, 0), COLORS.stone, Enum.Material.Concrete)
		makePart(model, Vector3.new(gw, gh, 0.4), gBase * CFrame.new(0, gh / 2, -gd / 2), COLORS.wall2, Enum.Material.Plaster)
		makePart(model, Vector3.new(0.4, gh, gd), gBase * CFrame.new(-gw / 2, gh / 2, 0), COLORS.wall2, Enum.Material.Plaster)
		makePart(model, Vector3.new(0.4, gh, gd), gBase * CFrame.new(gw / 2, gh / 2, 0), COLORS.wall2, Enum.Material.Plaster)
		makePart(model, Vector3.new(gw + 1, 0.4, gd + 1), gBase * CFrame.new(0, gh + 0.2, 0), COLORS.roof, Enum.Material.Slate)
		makePart(model, Vector3.new(5, 4, 0.25), gBase * CFrame.new(0, 2, gd / 2 + 0.15), COLORS.trim, Enum.Material.Wood)
	end

	if level >= 8 then
		local spots = {
			Vector3.new(-fw / 2 - 4, 0, fd / 2 + 3),
			Vector3.new(fw / 2 + 3, 0, -fd / 2 - 4),
			Vector3.new(-fw / 2 - 5, 0, -fd / 2 - 3),
		}
		for _, p in ipairs(spots) do
			makePart(model, Vector3.new(0.8, 3, 0.8), base * CFrame.new(p.X, 1.5, p.Z), COLORS.wood, Enum.Material.Wood)
			local crown = makePart(model, Vector3.new(4, 4, 4), base * CFrame.new(p.X, 4.5, p.Z), COLORS.leaf, Enum.Material.Grass)
			crown.Shape = Enum.PartType.Ball
		end
	end

	if level >= 9 then
		for _, v in ipairs({
			Vector3.new(-22, 0, -22), Vector3.new(22, 0, -22),
			Vector3.new(-22, 0, 22), Vector3.new(22, 0, 22),
			Vector3.new(-22, 0, 0), Vector3.new(22, 0, 0),
			Vector3.new(0, 0, -22), Vector3.new(0, 0, 22),
		}) do
			makePart(model, Vector3.new(0.4, 3, 0.4), base * CFrame.new(v.X, 1.5, v.Z), COLORS.wood, Enum.Material.Wood)
		end
	end

	if level >= 10 then
		local pb = base * CFrame.new(-fw / 2 - 9, 0, 0)
		makePart(model, Vector3.new(12, 0.6, 8), pb * CFrame.new(0, 0.15, 0), COLORS.pool, Enum.Material.Glass)
	end

	if level >= 11 then
		makePart(model, Vector3.new(4, 0.6, 4), base * CFrame.new(0, 0.9, frontZ + 8), COLORS.stone, Enum.Material.Concrete)
		makePart(model, Vector3.new(1, 3, 1), base * CFrame.new(0, 2.5, frontZ + 8), COLORS.pool, Enum.Material.Glass)
	end

	if level >= 12 then
		for i = 1, 4 do
			local lamp = makePart(model, Vector3.new(0.6, 0.6, 0.6),
				base * CFrame.new(-fw / 3 + (i - 1) * fw / 4.5, wallH, frontZ),
				COLORS.light, Enum.Material.Neon)
			local light = Instance.new("PointLight")
			light.Brightness = 2
			light.Range = 18
			light.Color = COLORS.light
			light.Parent = lamp
		end
		makePart(model, Vector3.new(0.15, 6, 0.15), base * CFrame.new(0, ridgeY + 3, 0), COLORS.gold, Enum.Material.Metal)
		makePart(model, Vector3.new(fw + 2.2, 0.12, fd + 2.2), base * CFrame.new(0, 1.06, 0), COLORS.gold, Enum.Material.Metal)
	end
end

---------------------------------------------------------------------
-- Участки и состояние игроков
---------------------------------------------------------------------
local states = {}
local plotIndex = {}
local nextIndex = 0
local clickTimes = {}

local plotsFolder = workspace:FindFirstChild("HousePlots")
if not plotsFolder then
	plotsFolder = Instance.new("Folder")
	plotsFolder.Name = "HousePlots"
	plotsFolder.Parent = workspace
end

local function plotBase(index)
	return CFrame.new(index * 70, 0, -40)
end

local function getHouse(player)
	local idx = plotIndex[player] or 0
	local plotName = "Plot_" .. idx
	local plot = plotsFolder:FindFirstChild(plotName)
	if not plot then
		plot = Instance.new("Model")
		plot.Name = plotName
		plot.Parent = plotsFolder
	end
	local house = plot:FindFirstChild("House")
	if not house then
		house = Instance.new("Model")
		house.Name = "House"
		house.Parent = plot
	end
	return house, plotBase(idx)
end

local function placeCharacter(player, character)
	local idx = plotIndex[player] or 0
	local target = plotBase(idx) * CFrame.new(0, 8, 26)
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if hrp then
		hrp.CFrame = target
	end
end

local function sendState(player)
	local st = states[player]
	if not st then
		return
	end
	stateRemote:FireClient(player, {
		coins = st.coins,
		level = st.level,
		nextCost = UPGRADE_COSTS[st.level],
		maxLevel = MAX_LEVEL,
		clickPower = clickPower(st.level),
		income = incomePerSecond(st.level),
	})
end

local function setupPlayer(player)
	plotIndex[player] = nextIndex
	nextIndex += 1
	states[player] = { coins = START_COINS, level = 1 }

	local house, base = getHouse(player)
	buildHouse(house, 1, base)

	if player.Character then
		placeCharacter(player, player.Character)
	end
	player.CharacterAdded:Connect(function(char)
		task.wait(0.4)
		placeCharacter(player, char)
	end)

	sendState(player)
end

Players.PlayerAdded:Connect(setupPlayer)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayer, p)
end

---------------------------------------------------------------------
-- Клик по дому
---------------------------------------------------------------------
clickRemote.OnServerEvent:Connect(function(player)
	local st = states[player]
	if not st then
		return
	end
	local now = os.clock()
	if now - (clickTimes[player] or 0) < 0.03 then
		return
	end
	clickTimes[player] = now
	st.coins += clickPower(st.level)
	sendState(player)
end)

---------------------------------------------------------------------
-- Улучшение
---------------------------------------------------------------------
upgradeRemote.OnServerEvent:Connect(function(player)
	local st = states[player]
	if not st then
		return
	end

	local cost = UPGRADE_COSTS[st.level]
	if not cost then
		popupRemote:FireClient(player, "Дом уже максимального уровня")
		return
	end
	if st.coins < cost then
		popupRemote:FireClient(player, "Не хватает монет: нужно " .. cost)
		return
	end

	st.coins -= cost
	st.level += 1

	local house, base = getHouse(player)
	buildHouse(house, st.level, base)

	sendState(player)
	popupRemote:FireClient(player, "Новый уровень дома: " .. st.level)
end)

---------------------------------------------------------------------
-- Доход и уборка
---------------------------------------------------------------------
task.spawn(function()
	while true do
		task.wait(1)
		for player, st in pairs(states) do
			local inc = incomePerSecond(st.level)
			if inc > 0 then
				st.coins += inc
				sendState(player)
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	states[player] = nil
	clickTimes[player] = nil
end)
