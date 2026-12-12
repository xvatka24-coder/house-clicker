--!nocheck
-- Сервер «Дом-Кликер».
-- Дом начинается крошечным и растёт с каждым улучшением.
-- Все детали примыкают друг к другу — ничего не висит в воздухе.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MAX_LEVEL = 12
local COSTS = { 50, 150, 400, 1000, 2500, 6000, 15000, 35000, 80000, 200000, 500000 }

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

local function ensureRemote(name)
	local r = remotes:FindFirstChild(name)
	if not r then
		r = Instance.new("RemoteEvent")
		r.Name = name
		r.Parent = remotes
	end
	return r
end

local clickRemote = ensureRemote("Click")
local upgradeRemote = ensureRemote("Upgrade")
local stateRemote = ensureRemote("State")
local popupRemote = ensureRemote("Popup")

---------------------------------------------------------------------
-- Палитра
---------------------------------------------------------------------
local STONE = Color3.fromRGB(178, 176, 170)
local STONE2 = Color3.fromRGB(146, 144, 138)
local WALL = Color3.fromRGB(240, 232, 214)
local WALL2 = Color3.fromRGB(222, 208, 184)
local ROOF = Color3.fromRGB(142, 54, 50)
local ROOF_GOLD = Color3.fromRGB(214, 170, 64)
local WOOD = Color3.fromRGB(126, 90, 58)
local WOOD_DARK = Color3.fromRGB(84, 58, 36)
local GLASS = Color3.fromRGB(158, 212, 238)
local WARM = Color3.fromRGB(255, 226, 150)
local LEAF = Color3.fromRGB(72, 148, 80)
local LEAF2 = Color3.fromRGB(52, 116, 62)
local WATER = Color3.fromRGB(74, 160, 212)
local GOLD = Color3.fromRGB(238, 196, 84)
local BRICK = Color3.fromRGB(110, 62, 52)
local GRASS = Color3.fromRGB(98, 148, 86)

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

local function ball(parent, size, cf, color, material)
	local p = part(parent, size, cf, color, material)
	p.Shape = Enum.PartType.Ball
	return p
end

---------------------------------------------------------------------
-- Одна постройка: дом, растущий по уровню
---------------------------------------------------------------------
local function buildHouse(model, level, base, player)
	model:ClearAllChildren()

	-- масштаб дома: 0.35 на 1 уровне → 1.0 на 12
	local mag = 0.35 + (level - 1) * (0.65 / (MAX_LEVEL - 1))
	local w, d, h = 22 * mag, 18 * mag, 11 * mag
	local t = 0.8 * mag
	local frontZ = d / 2
	local floorY = 0.9 * mag
	local roofColor = (level >= 10) and ROOF_GOLD or ROOF

	-- газон и дорожка
	part(model, Vector3.new(48, 0.15, 42), base * CFrame.new(0, 0.07, 0), GRASS, Enum.Material.Grass)
	part(model, Vector3.new(3.6 * mag, 0.22, 13), base * CFrame.new(0, 0.16, frontZ + 7), STONE2, Enum.Material.Concrete)

	-- фундамент и ступень
	part(model, Vector3.new(w + 2 * mag, floorY * 2, d + 2 * mag), base * CFrame.new(0, floorY, 0), STONE, Enum.Material.Concrete)
	part(model, Vector3.new(5.4 * mag, 0.32 * mag, 1.8 * mag), base * CFrame.new(0, floorY * 0.6, frontZ + 1.4 * mag), STONE2, Enum.Material.Concrete)

	-- корпус — один сплошной блок, детали примыкают к нему
	local bodyY = floorY + h / 2
	local body = part(model, Vector3.new(w, h, d), base * CFrame.new(0, bodyY, 0), WALL, Enum.Material.Plaster)

	-- деревянные углы
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			part(model, Vector3.new(t, h, t),
				base * CFrame.new(sx * (w / 2 - t / 2), bodyY, sz * (d / 2 - t / 2)), WOOD_DARK, Enum.Material.Wood)
		end
	end
	-- цоколь (поясок) и карниз
	part(model, Vector3.new(w + 0.5, 0.5 * mag, d + 0.5), base * CFrame.new(0, floorY + 0.25 * mag, 0), WOOD_DARK, Enum.Material.Wood)
	part(model, Vector3.new(w + 0.5, 0.4 * mag, d + 0.5), base * CFrame.new(0, floorY + h - 0.2 * mag, 0), WOOD, Enum.Material.Wood)

	-- дверь и ручка (на поверхности стены)
	part(model, Vector3.new(3.4 * mag, 4.6 * mag, 0.32), base * CFrame.new(0, floorY + 2.3 * mag, frontZ + 0.16), WOOD_DARK, Enum.Material.Wood)
	ball(model, Vector3.new(0.3 * mag, 0.3 * mag, 0.3 * mag), base * CFrame.new(1.1 * mag, floorY + 2.3 * mag, frontZ + 0.34), GOLD, Enum.Material.Metal)

	-- крыльцо: пол, две стойки, козырёк — всё касается тела дома
	local porchD = 3.2 * mag
	part(model, Vector3.new(4.4 * mag, 0.35 * mag, porchD), base * CFrame.new(0, floorY * 1.4, frontZ + porchD / 2), WOOD, Enum.Material.Wood)
	for sx = -1, 1, 2 do
		cyl(model, Vector3.new(0.5 * mag, 4.4 * mag, 0.5 * mag),
			base * CFrame.new(sx * 1.8 * mag, floorY * 1.4 + 2.2 * mag, frontZ + porchD)
			* CFrame.Angles(0, 0, math.rad(90)), WOOD, Enum.Material.Wood)
	end
	part(model, Vector3.new(5 * mag, 0.35 * mag, porchD + 0.6 * mag),
		base * CFrame.new(0, floorY * 1.4 + 4.4 * mag, frontZ + porchD / 2), roofColor, Enum.Material.Slate)

	-- окна на передней стене (примыкают к поверхности)
	local winY = floorY + h * 0.62
	for i = -1, 1 do
		local x = i * w * 0.3
		part(model, Vector3.new(2.6 * mag, 3 * mag, 0.3), base * CFrame.new(x, winY, frontZ + 0.1), WOOD_DARK, Enum.Material.Wood)
		part(model, Vector3.new(2 * mag, 2.4 * mag, 0.2), base * CFrame.new(x, winY, frontZ + 0.24), GLASS, Enum.Material.Glass)
		part(model, Vector3.new(1.6 * mag, 2 * mag, 0.12), base * CFrame.new(x, winY, frontZ + 0.33), WARM, Enum.Material.Neon, 0.6)
	end
	-- окна на боках
	for sx = -1, 1, 2 do
		for i = -1, 1, 2 do
			local z = i * d * 0.22
			part(model, Vector3.new(0.3, 2.8 * mag, 2.4 * mag),
				base * CFrame.new(sx * (w / 2 + 0.1), winY, z), WOOD_DARK, Enum.Material.Wood)
			part(model, Vector3.new(0.2, 2.2 * mag, 1.8 * mag),
				base * CFrame.new(sx * (w / 2 + 0.24), winY, z), GLASS, Enum.Material.Glass)
		end
	end

	-- второй ярус со 3 уровня (стоит на крыше первого)
	if level >= 3 then
		local uw, ud, uh = w * 0.66, d * 0.66, h * 0.5
		local uY = floorY + h + uh / 2
		part(model, Vector3.new(uw, uh, ud), base * CFrame.new(0, uY, 0), WALL2, Enum.Material.Plaster)
		for sx = -1, 1, 2 do
			for sz = -1, 1, 2 do
				part(model, Vector3.new(t, uh, t),
					base * CFrame.new(sx * (uw / 2 - t / 2), uY, sz * (ud / 2 - t / 2)), WOOD_DARK, Enum.Material.Wood)
			end
		end
		-- окна второго яруса
		for i = -1, 1, 2 do
			part(model, Vector3.new(2.2 * mag, 2.4 * mag, 0.28),
				base * CFrame.new(i * uw * 0.28, uY, ud / 2 + 0.1), WOOD_DARK, Enum.Material.Wood)
			part(model, Vector3.new(1.7 * mag, 1.9 * mag, 0.18),
				base * CFrame.new(i * uw * 0.28, uY, ud / 2 + 0.22), GLASS, Enum.Material.Glass)
		end
		-- плоская крыша второго яруса, с нависанием
		part(model, Vector3.new(uw + 1.6 * mag, 0.5 * mag, ud + 1.6 * mag),
			base * CFrame.new(0, floorY + h + uh + 0.25 * mag, 0), roofColor, Enum.Material.Slate)
		-- конёк-флюгер на 10 уровне
		if level >= 10 then
			part(model, Vector3.new(0.18, 3 * mag, 0.18),
				base * CFrame.new(0, floorY + h + uh + 2 * mag, 0), GOLD, Enum.Material.Metal)
		end
	end

	-- труба на крыше (стоит на верхнем ярусе или на корпусе)
	if level >= 4 then
		local cY = (level >= 3) and (floorY + h + h * 0.5) or (floorY + h)
		local chimney = part(model, Vector3.new(1.8 * mag, 4 * mag, 1.8 * mag),
			base * CFrame.new(w / 3, cY + 2 * mag, -d / 4), BRICK, Enum.Material.Brick)
		part(model, Vector3.new(2.4 * mag, 0.4 * mag, 2.4 * mag),
			base * CFrame.new(w / 3, cY + 4 * mag, -d / 4), STONE, Enum.Material.Concrete)
		local smoke = Instance.new("Smoke")
		smoke.Color = Color3.fromRGB(198, 198, 198)
		smoke.Opacity = 0.2
		smoke.RiseVelocity = 4
		smoke.Size = 3
		smoke.Parent = chimney
	end

	-- балкон на втором ярусе
	if level >= 6 then
		local uY = floorY + h + h * 0.3
		local bw = w * 0.5
		part(model, Vector3.new(bw, 0.3 * mag, 2.6 * mag),
			base * CFrame.new(0, uY, frontZ * 0.66 + 1.3 * mag), WOOD, Enum.Material.Wood)
		part(model, Vector3.new(bw, 1 * mag, 0.25),
			base * CFrame.new(0, uY + 0.6 * mag, frontZ * 0.66 + 2.5 * mag), WOOD_DARK, Enum.Material.Wood)
		for i = -1, 1, 2 do
			part(model, Vector3.new(0.25, 1 * mag, 0.25),
				base * CFrame.new(i * bw / 2, uY + 0.6 * mag, frontZ * 0.66 + 1.2 * mag), WOOD_DARK, Enum.Material.Wood)
		end
	end

	-- гараж: стоит вплотную к стене дома
	if level >= 8 then
		local gw, gd, gh = 9 * mag, 10 * mag, 5 * mag
		local gx = w / 2 + gw / 2
		local gBase = base * CFrame.new(gx, 0, -1)
		part(model, Vector3.new(gw + 1 * mag, floorY * 2, gd + 1 * mag),
			gBase * CFrame.new(0, floorY, 0), STONE, Enum.Material.Concrete)
		part(model, Vector3.new(gw, gh, gd), gBase * CFrame.new(0, floorY + gh / 2, 0), WALL2, Enum.Material.Plaster)
		part(model, Vector3.new(gw + 1.4 * mag, 0.45 * mag, gd + 1.4 * mag),
			gBase * CFrame.new(0, floorY + gh + 0.2 * mag, 0), roofColor, Enum.Material.Slate)
		part(model, Vector3.new(gw * 0.62, gh * 0.75, 0.3),
			gBase * CFrame.new(0, floorY + gh * 0.4, gd / 2 + 0.12), WOOD_DARK, Enum.Material.Wood)
	end

	-- сад: деревья и кусты на газоне
	if level >= 9 then
		local spots = { { -1, 1 }, { 1, -1 }, { -1.4, -0.6 } }
		for _, s in ipairs(spots) do
			local x = s[1] * (w / 2 + 6 * mag)
			local z = s[2] * (d / 2 + 5 * mag)
			cyl(model, Vector3.new(0.55 * mag, 3.4 * mag, 0.55 * mag),
				base * CFrame.new(x, 1.7 * mag, z) * CFrame.Angles(0, 0, math.rad(90)), WOOD, Enum.Material.Wood)
			ball(model, Vector3.new(3.6 * mag, 3.6 * mag, 3.6 * mag), base * CFrame.new(x, 4.4 * mag, z), LEAF, Enum.Material.Grass)
			ball(model, Vector3.new(2.4 * mag, 2.4 * mag, 2.4 * mag), base * CFrame.new(x + 1.1 * mag, 3.2 * mag, z + 0.8 * mag), LEAF2, Enum.Material.Grass)
		end
		for i = 1, 4 do
			ball(model, Vector3.new(1.6 * mag, 1.3 * mag, 1.6 * mag),
				base * CFrame.new(w / 2 + 2 * mag + i * 1.4 * mag, 0.75 * mag, -d / 2 + 2 * mag), LEAF2, Enum.Material.Grass)
		end
	end

	-- забор
	if level >= 10 then
		local halfW = w / 2 + 12 * mag
		local halfD = d / 2 + 10 * mag
		for _, x in ipairs({ -halfW, halfW }) do
			for i = 0, 8 do
				local z = -halfD + i * (halfD * 2) / 8
				part(model, Vector3.new(0.25, 1.8 * mag, 0.25), base * CFrame.new(x, 0.9 * mag, z), WOOD, Enum.Material.Wood)
			end
			part(model, Vector3.new(0.2, 0.2, halfD * 2), base * CFrame.new(x, 1.5 * mag, 0), WOOD, Enum.Material.Wood)
		end
		for _, z in ipairs({ -halfD, halfD }) do
			for i = 0, 8 do
				local x = -halfW + i * (halfW * 2) / 8
				part(model, Vector3.new(0.25, 1.8 * mag, 0.25), base * CFrame.new(x, 0.9 * mag, z), WOOD, Enum.Material.Wood)
			end
			part(model, Vector3.new(halfW * 2, 0.2, 0.2), base * CFrame.new(0, 1.5 * mag, z), WOOD, Enum.Material.Wood)
		end
	end

	-- бассейн
	if level >= 11 then
		local pb = base * CFrame.new(-(w / 2 + 9 * mag), 0, 0)
		part(model, Vector3.new(9 * mag, 1 * mag, 7 * mag), pb * CFrame.new(0, 0.5 * mag, 0), STONE, Enum.Material.Concrete)
		part(model, Vector3.new(7.6 * mag, 0.5 * mag, 5.8 * mag), pb * CFrame.new(0, 1.05 * mag, 0), WATER, Enum.Material.Glass)
	end

	-- фонтан
	if level >= 12 then
		local fb = base * CFrame.new(0, 0, frontZ + 12 * mag)
		cyl(model, Vector3.new(5 * mag, 0.8 * mag, 5 * mag),
			fb * CFrame.new(0, 0.4 * mag, 0) * CFrame.Angles(0, 0, math.rad(90)), STONE, Enum.Material.Concrete)
		cyl(model, Vector3.new(4.2 * mag, 0.4 * mag, 4.2 * mag),
			fb * CFrame.new(0, 0.85 * mag, 0) * CFrame.Angles(0, 0, math.rad(90)), WATER, Enum.Material.Glass)
		cyl(model, Vector3.new(0.8 * mag, 2.4 * mag, 0.8 * mag), fb * CFrame.new(0, 1.4 * mag, 0), STONE, Enum.Material.Concrete)
		ball(model, Vector3.new(0.7 * mag, 0.7 * mag, 0.7 * mag), fb * CFrame.new(0, 2.9 * mag, 0), WATER, Enum.Material.Glass)
		-- фонари у дорожки
		for sx = -1, 1, 2 do
			part(model, Vector3.new(0.25, 3.4 * mag, 0.25),
				base * CFrame.new(sx * 3.6 * mag, 1.7 * mag, frontZ + 5 * mag), WOOD_DARK, Enum.Material.Wood)
			local lamp = ball(model, Vector3.new(0.8 * mag, 0.8 * mag, 0.8 * mag),
				base * CFrame.new(sx * 3.6 * mag, 3.7 * mag, frontZ + 5 * mag), WARM, Enum.Material.Neon)
			local light = Instance.new("PointLight")
			light.Brightness = 2
			light.Range = 18
			light.Color = WARM
			light.Parent = lamp
		end
	end

	-- клик по самому дому тоже даёт монеты
	if player then
		local cd = Instance.new("ClickDetector")
		cd.MaxActivationDistance = 60
		cd.Parent = body
		cd.MouseClick:Connect(function(who)
			if who == player then
				local st = states[player]
				if st then
					st.coins += clickPower(st.level)
					sendState(player)
				end
			end
		end)
	end
end

---------------------------------------------------------------------
-- Участки
---------------------------------------------------------------------
local states = {}
local plots = {}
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
	return CFrame.new(index * 80, 0, -50)
end

local function getHouse(player)
	local idx = plotIndex[player] or 0
	local plot = plotsFolder:FindFirstChild("Plot_" .. idx)
	if not plot then
		plot = Instance.new("Model")
		plot.Name = "Plot_" .. idx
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
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if hrp then
		hrp.CFrame = plotBase(idx) * CFrame.new(0, 6, 40)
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
		nextCost = COSTS[st.level],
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
	buildHouse(house, 1, base, player)

	if player.Character then
		placeCharacter(player, player.Character)
	end
	player.CharacterAdded:Connect(function(char)
		task.wait(0.4)
		placeCharacter(player, char)
	end)

	task.wait(0.5)
	sendState(player)
end

Players.PlayerAdded:Connect(setupPlayer)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayer, p)
end

clickRemote.OnServerEvent:Connect(function(player)
	local st = states[player]
	if not st then
		st = { coins = 0, level = 1 }
		states[player] = st
	end
	local now = os.clock()
	if now - (clickTimes[player] or 0) < 0.02 then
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

	local cost = COSTS[st.level]
	if not cost then
		popupRemote:FireClient(player, "Дом уже максимальный")
		return
	end
	if st.coins < cost then
		popupRemote:FireClient(player, "Нужно " .. cost .. " монет")
		return
	end

	st.coins -= cost
	st.level += 1

	local house, base = getHouse(player)
	buildHouse(house, st.level, base, player)

	sendState(player)
	popupRemote:FireClient(player, "Дом вырос: " .. st.level)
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
