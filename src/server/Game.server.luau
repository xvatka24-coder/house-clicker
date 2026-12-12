--!nocheck
-- Сервер «Дом-Кликер»: монеты, улучшения и красивая постройка дома.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MAX_LEVEL = 12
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
-- Remotes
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
-- Палитра
---------------------------------------------------------------------
local STONE = Color3.fromRGB(176, 174, 168)
local STONE2 = Color3.fromRGB(148, 146, 140)
local WALL = Color3.fromRGB(242, 234, 216)
local WALL2 = Color3.fromRGB(226, 214, 190)
local ROOF = Color3.fromRGB(146, 52, 48)
local ROOF2 = Color3.fromRGB(112, 38, 36)
local ROOF_GOLD = Color3.fromRGB(212, 168, 62)
local WOOD = Color3.fromRGB(124, 88, 56)
local WOOD_DARK = Color3.fromRGB(82, 56, 34)
local GLASS = Color3.fromRGB(168, 214, 240)
local WARM = Color3.fromRGB(255, 226, 150)
local LEAF = Color3.fromRGB(70, 148, 78)
local LEAF2 = Color3.fromRGB(52, 118, 62)
local WATER = Color3.fromRGB(74, 162, 214)
local GOLD = Color3.fromRGB(238, 196, 84)
local BRICK = Color3.fromRGB(96, 52, 46)
local GRASS = Color3.fromRGB(96, 148, 84)

local function part(parent, size, cf, color, material, transparency)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Transparency = transparency or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function cyl(parent, size, cf, color, material)
	local p = part(parent, size, cf, color, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

---------------------------------------------------------------------
-- Постройка дома
---------------------------------------------------------------------
local function buildHouse(model, level, base)
	model:ClearAllChildren()

	local w = 18 + (level - 1) * 2
	local d = 14 + (level - 1) * 1.5
	local h = 8 + (level >= 6 and 5 or 0)
	local t = 0.6
	local topY = 1.4 + h
	local frontZ = d / 2

	part(model, Vector3.new(w + 30, 0.2, d + 30), base * CFrame.new(0, 0.1, 0), GRASS, Enum.Material.Grass)

	for i = 1, 4 do
		part(model, Vector3.new(4.6, 0.22, 3.4), base * CFrame.new(0, 0.22, frontZ + 3 + i * 4), STONE2, Enum.Material.Concrete)
	end

	part(model, Vector3.new(w + 2.4, 1.4, d + 2.4), base * CFrame.new(0, 0.7, 0), STONE, Enum.Material.Concrete)
	part(model, Vector3.new(w * 0.55, 0.4, 2.4), base * CFrame.new(0, 1.15, frontZ + 1.2), STONE2, Enum.Material.Concrete)
	part(model, Vector3.new(w * 0.55, 0.4, 1.6), base * CFrame.new(0, 0.55, frontZ + 2.6), STONE2, Enum.Material.Concrete)

	local wallY = 1.4 + h / 2
	part(model, Vector3.new(w, h, t), base * CFrame.new(0, wallY, -d / 2), WALL, Enum.Material.Plaster)
	part(model, Vector3.new(t, h, d), base * CFrame.new(-w / 2, wallY, 0), WALL2, Enum.Material.Plaster)
	part(model, Vector3.new(t, h, d), base * CFrame.new(w / 2, wallY, 0), WALL2, Enum.Material.Plaster)

	local doorW = 4.5
	local sideW = (w - doorW) / 2
	part(model, Vector3.new(sideW, h, t), base * CFrame.new(-(doorW / 2 + sideW / 2), wallY, frontZ), WALL, Enum.Material.Plaster)
	part(model, Vector3.new(sideW, h, t), base * CFrame.new(doorW / 2 + sideW / 2, wallY, frontZ), WALL, Enum.Material.Plaster)
	part(model, Vector3.new(doorW, h - 5, t), base * CFrame.new(0, 1.4 + 5 + (h - 5) / 2, frontZ), WALL, Enum.Material.Plaster)

	part(model, Vector3.new(doorW - 0.8, 5, 0.3), base * CFrame.new(0, 1.4 + 2.5, frontZ + 0.35), WOOD_DARK, Enum.Material.Wood)
	part(model, Vector3.new(0.28, 0.28, 0.36), base * CFrame.new(doorW / 2 - 1.1, 1.4 + 2.5, frontZ + 0.6), GOLD, Enum.Material.Metal)

	part(model, Vector3.new(doorW + 3, 0.45, 4.4), base * CFrame.new(0, 1.4 + 5.7, frontZ + 1.9), ROOF2, Enum.Material.Slate)
	for _, sx in ipairs({ -1, 1 }) do
		cyl(model, Vector3.new(0.9, 5, 0.9), base * CFrame.new(sx * (doorW / 2 + 1.2), 1.4 + 2.5, frontZ + 3)
			* CFrame.Angles(0, 0, math.rad(90)), WOOD, Enum.Material.Wood)
	end

	local tilt = math.rad(26)
	local roofRun = d / 2 + 1.8
	local ridgeY = topY + math.sin(tilt) * roofRun
	local roofColor = (level >= 10) and ROOF_GOLD or ROOF
	for _, s in ipairs({ -1, 1 }) do
		local cf = base
			* CFrame.new(0, (topY + ridgeY) / 2 + 0.2, s * d / 4)
			* CFrame.Angles(s * tilt, 0, 0)
		part(model, Vector3.new(w + 3.4, 0.55, roofRun * 1.1), cf, roofColor, Enum.Material.Slate)
	end
	part(model, Vector3.new(w + 3.6, 0.4, 0.6), base * CFrame.new(0, ridgeY + 0.3, 0), roofColor, Enum.Material.Slate)

	if level >= 10 then
		part(model, Vector3.new(0.16, 3, 0.16), base * CFrame.new(0, ridgeY + 1.8, 0), GOLD, Enum.Material.Metal)
		part(model, Vector3.new(1.4, 0.8, 0.1), base * CFrame.new(0.7, ridgeY + 3, 0), GOLD, Enum.Material.Metal)
	end

	local rows = (h > 8) and 2 or 1
	for row = 1, rows do
		local y = 1.4 + h * (rows == 1 and 0.55 or (row == 1 and 0.32 or 0.72))
		local count = math.min(1 + level, 4)
		for i = 1, count do
			local zOff = -d / 3 + (i - 1) * (d * 0.66) / math.max(count - 1, 1)
			for _, s in ipairs({ -1, 1 }) do
				local cf = base * CFrame.new(s * (w / 2 + 0.05), y, zOff)
				part(model, Vector3.new(0.3, 3.2, 2.8), cf, WOOD_DARK, Enum.Material.Wood)
				part(model, Vector3.new(0.2, 2.6, 2.2), cf * CFrame.new(s * 0.12, 0, 0), GLASS, Enum.Material.Glass)
				part(model, Vector3.new(0.2, 2.2, 1.8), cf * CFrame.new(s * 0.2, 0, 0), WARM, Enum.Material.Neon, 0.55)
			end
		end
	end

	part(model, Vector3.new(3, 2.4, 0.2), base * CFrame.new(0, 1.4 + h - 1.8, frontZ + 0.05), GLASS, Enum.Material.Glass)

	if level >= 3 then
		local cx = w / 2 - 3.6
		local chimney = part(model, Vector3.new(2, 5, 2), base * CFrame.new(cx, topY + 2.4, -d / 4), BRICK, Enum.Material.Brick)
		part(model, Vector3.new(2.6, 0.4, 2.6), base * CFrame.new(cx, topY + 5.0, -d / 4), STONE, Enum.Material.Concrete)
		local smoke = Instance.new("Smoke")
		smoke.Color = Color3.fromRGB(196, 196, 196)
		smoke.Opacity = 0.22
		smoke.RiseVelocity = 5
		smoke.Size = 3.5
		smoke.Parent = chimney
	end

	if level >= 5 then
		local by = 1.4 + h * 0.55
		part(model, Vector3.new(w * 0.6, 0.35, 3.4), base * CFrame.new(0, by, frontZ + 1.7), WOOD, Enum.Material.Wood)
		part(model, Vector3.new(w * 0.6, 1.1, 0.25), base * CFrame.new(0, by + 0.65, frontZ + 3.3), WOOD_DARK, Enum.Material.Wood)
		for i = 0, 4 do
			part(model, Vector3.new(0.25, 1.1, 0.25),
				base * CFrame.new(-w * 0.3 + i * (w * 0.6) / 4, by + 0.65, frontZ + 1.6), WOOD_DARK, Enum.Material.Wood)
		end
	end

	if level >= 7 then
		local gx = w / 2 + 6
		local gw, gh, gd = 10, 6, 11
		local gBase = base * CFrame.new(gx, 0, -1)
		part(model, Vector3.new(gw, 1, gd), gBase * CFrame.new(0, 0.5, 0), STONE, Enum.Material.Concrete)
		part(model, Vector3.new(gw, gh, 0.5), gBase * CFrame.new(0, gh / 2, -gd / 2), WALL2, Enum.Material.Plaster)
		part(model, Vector3.new(0.5, gh, gd), gBase * CFrame.new(-gw / 2, gh / 2, 0), WALL2, Enum.Material.Plaster)
		part(model, Vector3.new(0.5, gh, gd), gBase * CFrame.new(gw / 2, gh / 2, 0), WALL2, Enum.Material.Plaster)
		part(model, Vector3.new(gw + 1.6, 0.5, gd + 1.6), gBase * CFrame.new(0, gh + 0.3, 0), ROOF, Enum.Material.Slate)
		part(model, Vector3.new(gw * 0.6, 4.4, 0.3), gBase * CFrame.new(0, 2.2, gd / 2 + 0.1), WOOD_DARK, Enum.Material.Wood)
		part(model, Vector3.new(gw + 2, 0.4, 4), gBase * CFrame.new(0, gh + 1.2, gd / 2 + 1.4), ROOF2, Enum.Material.Slate)
	end

	if level >= 8 then
		local spots = {
			{ -w / 2 - 5, d / 2 + 4 }, { w / 2 + 4, -d / 2 - 5 },
			{ -w / 2 - 6, -d / 2 - 3 }, { w / 2 + 6, d / 2 + 2 },
		}
		for _, p in ipairs(spots) do
			cyl(model, Vector3.new(0.9, 4, 0.9), base * CFrame.new(p[1], 2, p[2])
				* CFrame.Angles(0, 0, math.rad(90)), WOOD, Enum.Material.Wood)
			local crown = part(model, Vector3.new(4.6, 4.6, 4.6), base * CFrame.new(p[1], 5.4, p[2]), LEAF, Enum.Material.Grass)
			crown.Shape = Enum.PartType.Ball
			local crown2 = part(model, Vector3.new(3, 3, 3), base * CFrame.new(p[1] + 1.4, 4.2, p[2] + 1.2), LEAF2, Enum.Material.Grass)
			crown2.Shape = Enum.PartType.Ball
		end
		for i = 1, 5 do
			local bush = part(model, Vector3.new(2, 1.6, 2), base * CFrame.new(w / 2 + 2 + i * 1.6, 0.9, -d / 2 + 3), LEAF2, Enum.Material.Grass)
			bush.Shape = Enum.PartType.Ball
		end
	end

	if level >= 9 then
		local halfW = w / 2 + 14
		local halfD = d / 2 + 12
		for _, x in ipairs({ -halfW, halfW }) do
			for i = 0, 10 do
				local z = -halfD + i * (halfD * 2) / 10
				part(model, Vector3.new(0.3, 2.2, 0.3), base * CFrame.new(x, 1.1, z), WOOD, Enum.Material.Wood)
			end
			part(model, Vector3.new(0.25, 0.25, halfD * 2), base * CFrame.new(x, 1.8, 0), WOOD, Enum.Material.Wood)
		end
		for _, z in ipairs({ -halfD, halfD }) do
			for i = 0, 10 do
				local x = -halfW + i * (halfW * 2) / 10
				part(model, Vector3.new(0.3, 2.2, 0.3), base * CFrame.new(x, 1.1, z), WOOD, Enum.Material.Wood)
			end
			part(model, Vector3.new(halfW * 2, 0.25, 0.25), base * CFrame.new(0, 1.8, z), WOOD, Enum.Material.Wood)
		end
	end

	if level >= 10 then
		local pb = base * CFrame.new(-w / 2 - 11, 0, 2)
		part(model, Vector3.new(12, 1.2, 8), pb * CFrame.new(0, 0.5, 0), STONE2, Enum.Material.Concrete)
		part(model, Vector3.new(10.6, 0.6, 6.6), pb * CFrame.new(0, 1.05, 0), WATER, Enum.Material.Glass)
		for _, s in ipairs({ -1, 1 }) do
			part(model, Vector3.new(12.6, 0.5, 0.6), pb * CFrame.new(0, 1.1, s * 4.2), STONE, Enum.Material.Concrete)
			part(model, Vector3.new(0.6, 0.5, 8.6), pb * CFrame.new(s * 6.2, 1.1, 0), STONE, Enum.Material.Concrete)
		end
	end

	if level >= 11 then
		local fb = base * CFrame.new(0, 0, frontZ + 15)
		cyl(model, Vector3.new(7, 1, 7), fb * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)), STONE, Enum.Material.Concrete)
		cyl(model, Vector3.new(6, 0.5, 6), fb * CFrame.new(0, 1.0, 0) * CFrame.Angles(0, 0, math.rad(90)), WATER, Enum.Material.Glass)
		cyl(model, Vector3.new(1.2, 3.4, 1.2), fb * CFrame.new(0, 2.2, 0), STONE, Enum.Material.Concrete)
		local jet = part(model, Vector3.new(0.6, 3, 0.6), fb * CFrame.new(0, 4.2, 0), WATER, Enum.Material.Glass, 0.35)
		jet.Shape = Enum.PartType.Ball
	end

	if level >= 12 then
		for _, sx in ipairs({ -1, 1 }) do
			part(model, Vector3.new(0.3, 5, 0.3), base * CFrame.new(sx * (doorW / 2 + 2.6), 3.2, frontZ + 4), WOOD_DARK, Enum.Material.Wood)
			local lamp = part(model, Vector3.new(0.9, 0.9, 0.9), base * CFrame.new(sx * (doorW / 2 + 2.6), 6.2, frontZ + 4), WARM, Enum.Material.Neon)
			lamp.Shape = Enum.PartType.Ball
			local light = Instance.new("PointLight")
			light.Brightness = 2.5
			light.Range = 22
			light.Color = WARM
			light.Parent = lamp
		end
		part(model, Vector3.new(w + 2.6, 0.18, d + 2.6), base * CFrame.new(0, 1.45, 0), GOLD, Enum.Material.Metal)
		part(model, Vector3.new(w + 0.2, 0.2, d + 0.2), base * CFrame.new(0, 1.4 + h + 0.05, 0), GOLD, Enum.Material.Metal)
	end
end

---------------------------------------------------------------------
-- Участки и состояние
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
	return CFrame.new(index * 90, 0, -50)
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
	local target = plotBase(idx) * CFrame.new(0, 8, 34)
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
	states[player] = { coins = 0, level = 1 }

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
		popupRemote:FireClient(player, "Нужно " .. cost .. " монет")
		return
	end

	st.coins -= cost
	st.level += 1

	local house, base = getHouse(player)
	buildHouse(house, st.level, base)

	sendState(player)
	popupRemote:FireClient(player, "Уровень дома: " .. st.level)
end)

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
