--!nocheck
-- Сервер «Дом-Кликер».
-- Деревня + дом игрока, который начинается крошечным и растёт.
-- Ветка улучшений: автокликер, дрон, дворецкий, садовник, фонарщик, фонтан.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

---------------------------------------------------------------------
-- Remotes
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
local buyRemote = ensureRemote("Buy")
local stateRemote = ensureRemote("State")
local popupRemote = ensureRemote("Popup")
local questClaimRemote = ensureRemote("QuestClaim")
local readyRemote = ensureRemote("Ready")
local clickFxRemote = ensureRemote("ClickFx")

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
local AWAY = Color3.fromRGB(206, 96, 82)

---------------------------------------------------------------------
-- Строительные примитивы
---------------------------------------------------------------------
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
	-- Roblox-цилиндр направлен вдоль X; поворачиваем ось Y вверх.
	local p = part(parent, Vector3.new(size.Y, size.X, size.Z),
		cf * CFrame.Angles(0, 0, math.rad(90)), color, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

local function ball(parent, size, cf, color, material)
	local p = part(parent, size, cf, color, material)
	p.Shape = Enum.PartType.Ball
	return p
end

local function lamp(parent, cf)
	local glow = ball(parent, Vector3.new(1.1, 1.1, 1.1), cf, WARM, Enum.Material.Neon)
	local light = Instance.new("PointLight")
	light.Brightness = 3
	light.Range = 28
	light.Color = WARM
	light.Parent = glow
	return glow
end

---------------------------------------------------------------------
-- Деревня
---------------------------------------------------------------------
local function villageHouse(parent, base, w, h, d, wallColor, roofColor, winColor)
	part(parent, Vector3.new(w + 1.2, 1, d + 1.2), base * CFrame.new(0, 0.5, 0), STONE, Enum.Material.Concrete)
	part(parent, Vector3.new(w, h, d), base * CFrame.new(0, 1 + h / 2, 0), wallColor, Enum.Material.Plaster)
	part(parent, Vector3.new(w + 1.6, 0.5, d + 1.6), base * CFrame.new(0, 1 + h + 0.25, 0), roofColor, Enum.Material.Slate)
	part(parent, Vector3.new(2.6, 3.8, 0.3), base * CFrame.new(0, 1 + 1.9, d / 2 + 0.15), WOOD_DARK, Enum.Material.Wood)
	for _, x in ipairs({ -w * 0.3, w * 0.3 }) do
		part(parent, Vector3.new(2.2, 2.4, 0.3), base * CFrame.new(x, 1 + h * 0.62, d / 2 + 0.15), winColor, Enum.Material.Neon, 0.35)
	end
	part(parent, Vector3.new(0.3, 3, d * 0.6), base * CFrame.new(w / 2 + 0.15, 1 + h * 0.5, 0), winColor, Enum.Material.Neon, 0.45)
end

local function tree(parent, base, scale)
	cyl(parent, Vector3.new(0.7 * scale, 5 * scale, 0.7 * scale),
		base * CFrame.new(0, 2.5 * scale, 0), WOOD, Enum.Material.Wood)
	ball(parent, Vector3.new(5 * scale, 5 * scale, 5 * scale), base * CFrame.new(0, 5.6 * scale, 0), LEAF, Enum.Material.Grass)
	ball(parent, Vector3.new(3.4 * scale, 3.4 * scale, 3.4 * scale),
		base * CFrame.new(1.3 * scale, 4.4 * scale, 0.8 * scale), LEAF2, Enum.Material.Grass)
end

local function bench(parent, base)
	part(parent, Vector3.new(4, 0.3, 1.5), base * CFrame.new(0, 1.55, 0), WOOD, Enum.Material.Wood)
	part(parent, Vector3.new(4, 1.1, 0.25), base * CFrame.new(0, 2.25, -0.62), WOOD, Enum.Material.Wood)
	for _, x in ipairs({ -1.6, 1.6 }) do
		part(parent, Vector3.new(0.3, 1.4, 1.3), base * CFrame.new(x, 0.7, 0), WOOD_DARK, Enum.Material.Wood)
	end
end

local function lampPost(parent, base)
	part(parent, Vector3.new(0.3, 8, 0.3), base * CFrame.new(0, 4, 0), STONE2, Enum.Material.Metal)
	lamp(parent, base * CFrame.new(0, 8.7, 0))
end

local function person(parent, base, shirt, pants, skin)
	part(parent, Vector3.new(1.4, 2, 0.9), base * CFrame.new(0, 3, 0), shirt, Enum.Material.Fabric)
	part(parent, Vector3.new(0.6, 1.8, 0.6), base * CFrame.new(-0.4, 0.9, 0), pants, Enum.Material.Fabric)
	part(parent, Vector3.new(0.6, 1.8, 0.6), base * CFrame.new(0.4, 0.9, 0), pants, Enum.Material.Fabric)
	part(parent, Vector3.new(0.5, 1.6, 0.5), base * CFrame.new(-0.95, 3.1, 0), shirt, Enum.Material.Fabric)
	part(parent, Vector3.new(0.5, 1.6, 0.5), base * CFrame.new(0.95, 3.1, 0), shirt, Enum.Material.Fabric)
	ball(parent, Vector3.new(1.1, 1.1, 1.1), base * CFrame.new(0, 4.55, 0), skin, Enum.Material.SmoothPlastic)
end

local function stall(parent, base)
	part(parent, Vector3.new(6, 0.4, 3.4), base * CFrame.new(0, 1.6, 0), WOOD, Enum.Material.Wood)
	for _, sx in ipairs({ -2.7, 2.7 }) do
		for _, sz in ipairs({ -1.5, 1.5 }) do
			part(parent, Vector3.new(0.3, 3.6, 0.3), base * CFrame.new(sx, 1.8, sz), WOOD_DARK, Enum.Material.Wood)
		end
	end
	part(parent, Vector3.new(7, 0.3, 4.4), base * CFrame.new(0, 3.7, 0), AWAY, Enum.Material.Fabric)
	part(parent, Vector3.new(6.6, 0.2, 4), base * CFrame.new(0, 3.5, 0), WALL2, Enum.Material.SmoothPlastic)
end

local function questBoard(parent, base)
	part(parent, Vector3.new(0.35, 3.4, 0.35), base * CFrame.new(-2.4, 1.7, 0), WOOD, Enum.Material.Wood)
	part(parent, Vector3.new(0.35, 3.4, 0.35), base * CFrame.new(2.4, 1.7, 0), WOOD, Enum.Material.Wood)
	local sign = part(parent, Vector3.new(5.4, 3.1, 0.4), base * CFrame.new(0, 3.25, 0), WOOD_DARK, Enum.Material.Wood)
	part(parent, Vector3.new(6.4, 0.35, 1.2), base * CFrame.new(0, 5.05, 0), ROOF, Enum.Material.Slate)

	local face = Instance.new("SurfaceGui")
	face.Face = Enum.NormalId.Front
	face.CanvasSize = Vector2.new(500, 280)
	face.Parent = sign
	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromScale(1, 1)
	title.BackgroundColor3 = WALL2
	title.BackgroundTransparency = 0.05
	title.Text = "ДОСКА ЗАДАНИЙ\nПодойди, чтобы открыть"
	title.TextColor3 = WOOD_DARK
	title.TextScaled = true
	title.Font = Enum.Font.GothamBlack
	title.Parent = face

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "QuestBoardPrompt"
	prompt.ActionText = "Открыть задания"
	prompt.ObjectText = "Доска заказов"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = sign
end

local function well(parent, base)
	cyl(parent, Vector3.new(4.4, 3, 4.4), base * CFrame.new(0, 1.5, 0), STONE, Enum.Material.Concrete)
	cyl(parent, Vector3.new(3.4, 0.4, 3.4), base * CFrame.new(0, 3.0, 0), WATER, Enum.Material.Glass)
	part(parent, Vector3.new(0.35, 5, 0.35), base * CFrame.new(-1.6, 5.5, 0), WOOD, Enum.Material.Wood)
	part(parent, Vector3.new(0.35, 5, 0.35), base * CFrame.new(1.6, 5.5, 0), WOOD, Enum.Material.Wood)
	part(parent, Vector3.new(5, 0.5, 5), base * CFrame.new(0, 8.2, 0), ROOF, Enum.Material.Slate)
end

local village
local function buildVillage()
	if village then
		village:Destroy()
	end
	village = Instance.new("Folder")
	village.Name = "Village"
	village.Parent = workspace

	local center = CFrame.new(-280, 0, 0)
	part(village, Vector3.new(260, 0.2, 260), center * CFrame.new(0, 0.1, 0), GRASS, Enum.Material.Grass)

	-- площадь: каменные плиты
	for x = -3, 3 do
		for z = -3, 3 do
			part(village, Vector3.new(7.8, 0.16, 7.8),
				center * CFrame.new(x * 8, 0.2, z * 8), STONE2, Enum.Material.Concrete)
		end
	end

	well(village, center)
	questBoard(village, center * CFrame.new(-42, 0, 0) * CFrame.Angles(0, math.rad(-90), 0))

	local houses = {
		{ CFrame.new(-70, 0, -16), 22, 10, 16, WALL, ROOF },
		{ CFrame.new(70, 0, -16), 18, 9, 14, WALL2, ROOF_GOLD },
		{ CFrame.new(-70, 0, 60), 26, 11, 16, WALL, ROOF },
		{ CFrame.new(70, 0, 60), 20, 10, 15, WALL2, ROOF },
	}
	for _, h in ipairs(houses) do
		villageHouse(village, center * h[1], h[2], h[3], h[4], h[5], h[6], WARM)
	end

	stall(village, center * CFrame.new(30, 0, 30))

	for _, b in ipairs({
		CFrame.new(-16, 0, -30), CFrame.new(16, 0, -30), CFrame.new(-16, 0, 30), CFrame.new(16, 0, 30),
	}) do
		bench(village, center * b)
	end

	for _, c in ipairs({
		CFrame.new(-46, 0, -40), CFrame.new(46, 0, -40),
		CFrame.new(-46, 0, 44), CFrame.new(46, 0, 44),
		CFrame.new(-20, 0, 12), CFrame.new(20, 0, -12),
		CFrame.new(-10, 0, -46), CFrame.new(12, 0, 46),
	}) do
		lampPost(village, center * c)
	end

	for _, c in ipairs({
		{ CFrame.new(-100, 0, 30), 1.2 }, { CFrame.new(100, 0, 20), 1.1 },
		{ CFrame.new(-90, 0, -50), 1.0 }, { CFrame.new(96, 0, -46), 1.3 },
		{ CFrame.new(-30, 0, 86), 0.9 }, { CFrame.new(34, 0, 84), 1.15 },
		{ CFrame.new(-116, 0, 6), 0.95 }, { CFrame.new(114, 0, 4), 1.05 },
	}) do
		tree(village, center * c[1], c[2])
	end

	local skins = {
		Color3.fromRGB(236, 190, 156), Color3.fromRGB(214, 164, 124),
		Color3.fromRGB(198, 148, 112), Color3.fromRGB(244, 206, 172),
	}
	local shirts = {
		Color3.fromRGB(64, 112, 190), Color3.fromRGB(190, 72, 74),
		Color3.fromRGB(88, 152, 96), Color3.fromRGB(220, 186, 96),
		Color3.fromRGB(120, 82, 158), Color3.fromRGB(64, 156, 168),
	}
	local spots = {
		CFrame.new(-17.5, 0, -29), CFrame.new(17.6, 0, -29),
		CFrame.new(-16.2, 0, 31.2), CFrame.new(16.4, 0, 31),
		CFrame.new(29, 0, 28), CFrame.new(34, 0, 30.6),
		CFrame.new(-8, 0, 8), CFrame.new(10, 0, -6),
	}
	for i, c in ipairs(spots) do
		local shirt = shirts[(i - 1) % #shirts + 1]
		local pants = Color3.fromRGB(52, 58, 74)
		person(village, center * c * CFrame.Angles(0, math.rad(i * 37), 0),
			shirt, pants, skins[(i - 1) % #skins + 1])
	end
end

---------------------------------------------------------------------
-- Дом игрока
---------------------------------------------------------------------
local sendState
local handleClick

local function buildHouse(model, st, base)
	model:ClearAllChildren()

	local level = st.level
	local up = st.up or {}
	local mag = 0.4 + (level - 1) * (0.6 / (Config.MAX_LEVEL - 1))

	local w, d, h = 24 * mag, 18 * mag, 10 * mag
	local t = 0.7 * mag
	local frontZ = d / 2
	local floorY = 0.9 * mag
	local roofColor = (level >= 10) and ROOF_GOLD or ROOF
	local winT = 0.28 * mag
	local glowT = 0.1 * mag

	-- Газон и дорожка: камни идут только от крыльца наружу.
	part(model, Vector3.new(58, 0.12, 68), base * CFrame.new(0, 0.06, 0), GRASS, Enum.Material.Grass)
	for i = 1, 6 do
		part(model, Vector3.new(3.4 * mag, 0.1, 2.8 * mag),
			base * CFrame.new(0, 0.13, frontZ + (6.2 * mag) + (i - 1) * 3 * mag), STONE2, Enum.Material.Concrete)
	end

	-- Фундамент стоит на земле, а ступень соединяет его с крыльцом.
	part(model, Vector3.new(w + 1.6 * mag, floorY, d + 1.6 * mag),
		base * CFrame.new(0, floorY / 2, 0), STONE, Enum.Material.Concrete)
	local stepH = floorY
	part(model, Vector3.new(5 * mag, stepH, 1.4 * mag),
		base * CFrame.new(0, stepH / 2, frontZ + 4.1 * mag), STONE2, Enum.Material.Concrete)

	-- корпус: один сплошной объём
	local bodyY = floorY + h / 2
	local body = part(model, Vector3.new(w, h, d), base * CFrame.new(0, bodyY, 0), WALL, Enum.Material.Plaster)
	local bodyTop = floorY + h

	-- угловые балки, цоколь и карниз (вровень с гранями)
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			part(model, Vector3.new(t, h, t),
				base * CFrame.new(sx * (w / 2 - t / 2), bodyY, sz * (d / 2 - t / 2)), WOOD_DARK, Enum.Material.Wood)
		end
	end
	part(model, Vector3.new(w + 0.4 * mag, 0.5 * mag, d + 0.4 * mag),
		base * CFrame.new(0, floorY + 0.25 * mag, 0), WOOD_DARK, Enum.Material.Wood)
	part(model, Vector3.new(w + 0.4 * mag, 0.4 * mag, d + 0.4 * mag),
		base * CFrame.new(0, bodyTop - 0.2 * mag, 0), WOOD_DARK, Enum.Material.Wood)

	-- окна: рама примыкает к стене, стекло примыкает к раме
	local winY = floorY + h * 0.58
	for _, x in ipairs({ -w * 0.3, 0, w * 0.3 }) do
		part(model, Vector3.new(2.8 * mag, 3 * mag, winT),
			base * CFrame.new(x, winY, frontZ + winT / 2), WOOD_DARK, Enum.Material.Wood)
		part(model, Vector3.new(2.1 * mag, 2.3 * mag, glowT),
			base * CFrame.new(x, winY, frontZ + winT + glowT / 2), GLASS, Enum.Material.Neon, 0.4)
	end
	for sx = -1, 1, 2 do
		for i = -1, 1, 2 do
			local z = i * d * 0.24
			part(model, Vector3.new(winT, 2.8 * mag, 2.4 * mag),
				base * CFrame.new(sx * (w / 2 + winT / 2), winY, z), WOOD_DARK, Enum.Material.Wood)
			part(model, Vector3.new(glowT, 2.1 * mag, 1.8 * mag),
				base * CFrame.new(sx * (w / 2 + winT + glowT / 2), winY, z), GLASS, Enum.Material.Neon, 0.4)
		end
	end

	-- дверь: на поверхности стены, ручка — на двери
	part(model, Vector3.new(3.4 * mag, 4.6 * mag, winT),
		base * CFrame.new(0, floorY + 2.3 * mag, frontZ + winT / 2), WOOD_DARK, Enum.Material.Wood)
	ball(model, Vector3.new(0.32 * mag, 0.32 * mag, 0.32 * mag),
		base * CFrame.new(1.1 * mag, floorY + 2.3 * mag, frontZ + winT + 0.16 * mag), GOLD, Enum.Material.Metal)

	-- крыльцо: пол примыкает к фундаменту, стойки — к полу и козырьку
	local porchD = 3.4 * mag
	local porchY = floorY
	part(model, Vector3.new(4.6 * mag, 0.3 * mag, porchD),
		base * CFrame.new(0, porchY, frontZ + porchD / 2), WOOD, Enum.Material.Wood)
	for sx = -1, 1, 2 do
		part(model, Vector3.new(0.4 * mag, 4 * mag, 0.4 * mag),
			base * CFrame.new(sx * 1.9 * mag, porchY + 2 * mag, frontZ + porchD), WOOD, Enum.Material.Wood)
	end
	part(model, Vector3.new(5.2 * mag, 0.3 * mag, porchD + 0.6 * mag),
		base * CFrame.new(0, porchY + 4 * mag, frontZ + porchD / 2), roofColor, Enum.Material.Slate)

	-- Низкие цветники по сторонам от входа, вне дорожки.
	local flowerColors = {
		Color3.fromRGB(244, 112, 132), Color3.fromRGB(255, 208, 96), Color3.fromRGB(176, 132, 232),
	}
	for _, sx in ipairs({ -1, 1 }) do
		local bedBase = base * CFrame.new(sx * 7 * mag, 0, frontZ + porchD / 2)
		part(model, Vector3.new(3.6 * mag, 0.3 * mag, 1.2 * mag),
			bedBase * CFrame.new(0, 0.13 * mag, 0), WOOD_DARK, Enum.Material.Wood)
		for i = -1, 1 do
			ball(model, Vector3.new(0.8 * mag, 0.8 * mag, 0.8 * mag),
				bedBase * CFrame.new(i * 0.95 * mag, 0.55 * mag, 0), flowerColors[i + 2], Enum.Material.Grass)
		end
	end

	-- плоская крыша с парапетом (лежит на корпусе)
	local slabH = 0.5 * mag
	part(model, Vector3.new(w + 1.4 * mag, slabH, d + 1.4 * mag),
		base * CFrame.new(0, bodyTop + slabH / 2, 0), roofColor, Enum.Material.Slate)
	local roofTop = bodyTop + slabH
	local parH = 1.2 * mag
	local parT = 0.25 * mag
	part(model, Vector3.new(w + 1.4 * mag, parH, parT), base * CFrame.new(0, roofTop + parH / 2, (d + 1.4 * mag) / 2 - parT / 2), WALL2, Enum.Material.Concrete)
	part(model, Vector3.new(w + 1.4 * mag, parH, parT), base * CFrame.new(0, roofTop + parH / 2, -((d + 1.4 * mag) / 2 - parT / 2)), WALL2, Enum.Material.Concrete)
	part(model, Vector3.new(parT, parH, d + 1.4 * mag), base * CFrame.new((w + 1.4 * mag) / 2 - parT / 2, roofTop + parH / 2, 0), WALL2, Enum.Material.Concrete)
	part(model, Vector3.new(parT, parH, d + 1.4 * mag), base * CFrame.new(-((w + 1.4 * mag) / 2 - parT / 2), roofTop + parH / 2, 0), WALL2, Enum.Material.Concrete)

	-- второй ярус со 3 уровня
	local uw, ud, uh = w * 0.6, d * 0.6, h * 0.55
	if level >= 3 then
		local uY = roofTop + uh / 2
		part(model, Vector3.new(uw, uh, ud), base * CFrame.new(0, uY, 0), WALL2, Enum.Material.Plaster)
		for sx = -1, 1, 2 do
			for sz = -1, 1, 2 do
				part(model, Vector3.new(t, uh, t),
					base * CFrame.new(sx * (uw / 2 - t / 2), uY, sz * (ud / 2 - t / 2)), WOOD_DARK, Enum.Material.Wood)
			end
		end
		local uTop = roofTop + uh
		part(model, Vector3.new(uw + 1.2 * mag, slabH, ud + 1.2 * mag),
			base * CFrame.new(0, uTop + slabH / 2, 0), roofColor, Enum.Material.Slate)
		-- окна второго яруса
		for i = -1, 1, 2 do
			part(model, Vector3.new(2.2 * mag, 2.2 * mag, winT),
				base * CFrame.new(i * uw * 0.26, roofTop + uh * 0.55, ud / 2 + winT / 2), WOOD_DARK, Enum.Material.Wood)
			part(model, Vector3.new(1.6 * mag, 1.7 * mag, glowT),
				base * CFrame.new(i * uw * 0.26, roofTop + uh * 0.55, ud / 2 + winT + glowT / 2), GLASS, Enum.Material.Neon, 0.4)
		end
	end

	-- балкон на втором ярусе
	if level >= 6 then
		local bY = roofTop + uh * 0.35
		local bw = uw * 0.9
		part(model, Vector3.new(bw, 0.3 * mag, 2.6 * mag),
			base * CFrame.new(0, bY, ud / 2 + 1.3 * mag), WOOD, Enum.Material.Wood)
		part(model, Vector3.new(bw, 1 * mag, 0.2 * mag),
			base * CFrame.new(0, bY + 0.65 * mag, ud / 2 + 2.5 * mag), WOOD_DARK, Enum.Material.Wood)
		for i = -1, 1, 2 do
			part(model, Vector3.new(0.2 * mag, 1 * mag, 0.2 * mag),
				base * CFrame.new(i * bw / 2, bY + 0.65 * mag, ud / 2 + 1.2 * mag), WOOD_DARK, Enum.Material.Wood)
		end
	end

	-- труба на крыше (стоит на плите, не врезаясь)
	if level >= 4 then
		local cx = w * 0.28
		local cz = -d * 0.3
		local chH = 4 * mag
		local chimney = part(model, Vector3.new(1.8 * mag, chH, 1.8 * mag),
			base * CFrame.new(cx, roofTop + chH / 2, cz), BRICK, Enum.Material.Brick)
		part(model, Vector3.new(2.4 * mag, 0.4 * mag, 2.4 * mag),
			base * CFrame.new(cx, roofTop + chH + 0.2 * mag, cz), STONE, Enum.Material.Concrete)
		local smoke = Instance.new("Smoke")
		smoke.Color = Color3.fromRGB(198, 198, 198)
		smoke.Opacity = 0.2
		smoke.RiseVelocity = 4
		smoke.Size = 3
		smoke.Parent = chimney
	end

	-- гараж: примыкает к стене дома
	if level >= 8 then
		local gw, gd, gh = 9 * mag, 10 * mag, 5 * mag
		local gx = w / 2 + gw / 2
		local gBase = base * CFrame.new(gx, 0, -d * 0.1)
		part(model, Vector3.new(gw + 1 * mag, floorY, gd + 1 * mag),
			gBase * CFrame.new(0, floorY / 2, 0), STONE, Enum.Material.Concrete)
		part(model, Vector3.new(gw, gh, gd), gBase * CFrame.new(0, floorY + gh / 2, 0), WALL2, Enum.Material.Plaster)
		part(model, Vector3.new(gw + 1.2 * mag, 0.4 * mag, gd + 1.2 * mag),
			gBase * CFrame.new(0, floorY + gh + 0.2 * mag, 0), roofColor, Enum.Material.Slate)
		part(model, Vector3.new(gw * 0.62, gh * 0.7, winT),
			gBase * CFrame.new(0, floorY + gh * 0.38, gd / 2 + winT / 2), WOOD_DARK, Enum.Material.Wood)
	end

	-- сад: базовые деревья с 9 уровня + садовник
	if level >= 9 then
		local spots = { { -1, 1 }, { 1, -1 }, { -1.1, -0.7 } }
		for _, s in ipairs(spots) do
			tree(model, base * CFrame.new(s[1] * (w / 2 + 6 * mag), 0, s[2] * (d / 2 + 5 * mag)), 0.9 * mag)
		end
	end
	for i = 1, (up.gardener or 0) do
		local angle = (i / 6) * math.pi * 2
		tree(model, base * CFrame.new(math.cos(angle) * (w / 2 + 9 * mag), 0, math.sin(angle) * (d / 2 + 8 * mag)), 0.75 * mag)
	end

	-- забор с 10 уровня
	if level >= 10 then
		local halfW = w / 2 + 13 * mag
		local halfD = d / 2 + 11 * mag
		for _, x in ipairs({ -halfW, halfW }) do
			for i = 0, 8 do
				local z = -halfD + i * (halfD * 2) / 8
				part(model, Vector3.new(0.22, 1.7 * mag, 0.22), base * CFrame.new(x, 0.85 * mag, z), WOOD, Enum.Material.Wood)
			end
			part(model, Vector3.new(0.2, 0.2, halfD * 2), base * CFrame.new(x, 1.35 * mag, 0), WOOD, Enum.Material.Wood)
		end
		for _, z in ipairs({ -halfD, halfD }) do
			for i = 0, 8 do
				local x = -halfW + i * (halfW * 2) / 8
				local gateOpening = z > 0 and math.abs(x) < 6 * mag
				if not gateOpening then
					part(model, Vector3.new(0.22, 1.7 * mag, 0.22),
						base * CFrame.new(x, 0.85 * mag, z), WOOD, Enum.Material.Wood)
				end
			end
			if z > 0 then
				local railLength = halfW - 6 * mag
				for _, side in ipairs({ -1, 1 }) do
					local railX = side * (6 * mag + railLength / 2)
					part(model, Vector3.new(railLength, 0.2 * mag, 0.2 * mag),
						base * CFrame.new(railX, 1.35 * mag, z), WOOD, Enum.Material.Wood)
				end
			else
				part(model, Vector3.new(halfW * 2, 0.2 * mag, 0.2 * mag),
					base * CFrame.new(0, 1.35 * mag, z), WOOD, Enum.Material.Wood)
			end
		end
	end

	-- бассейн с 11 уровня
	if level >= 11 then
		local pb = base * CFrame.new(-(w / 2 + 8 * mag), 0, 0)
		part(model, Vector3.new(9 * mag, 1 * mag, 7 * mag), pb * CFrame.new(0, 0.5 * mag, 0), STONE, Enum.Material.Concrete)
		part(model, Vector3.new(7.6 * mag, 0.4 * mag, 5.8 * mag), pb * CFrame.new(0, 1.1 * mag, 0), WATER, Enum.Material.Glass)
	end

	-- фонарщик: фонари вдоль дорожки
	for i = 1, (up.lanterns or 0) do
		for sx = -1, 1, 2 do
			local base2 = base * CFrame.new(sx * 3.6 * mag, 0, frontZ + (4 + (i - 1) * 4) * mag)
			part(model, Vector3.new(0.22, 3.4 * mag, 0.22), base2 * CFrame.new(0, 1.7 * mag, 0), WOOD_DARK, Enum.Material.Wood)
			lamp(model, base2 * CFrame.new(0, 3.8 * mag, 0))
		end
	end

	-- фонтан во дворе
	if (up.fountain or 0) > 0 then
		local fb = base * CFrame.new(-9 * mag, 0, frontZ + 13 * mag)
		cyl(model, Vector3.new(5 * mag, 0.8 * mag, 5 * mag),
			fb * CFrame.new(0, 0.4 * mag, 0), STONE, Enum.Material.Concrete)
		cyl(model, Vector3.new(4.2 * mag, 0.4 * mag, 4.2 * mag),
			fb * CFrame.new(0, 0.85 * mag, 0), WATER, Enum.Material.Glass)
		cyl(model, Vector3.new(0.8 * mag, 2.4 * mag, 0.8 * mag), fb * CFrame.new(0, 1.4 * mag, 0), STONE, Enum.Material.Concrete)
		ball(model, Vector3.new(0.7 * mag, 0.7 * mag, 0.7 * mag), fb * CFrame.new(0, 2.9 * mag, 0), WATER, Enum.Material.Glass)
	end

	-- клик по дому тоже даёт монеты
	if st.player then
		local cd = Instance.new("ClickDetector")
		cd.MaxActivationDistance = 60
		cd.Parent = body
		cd.MouseClick:Connect(function(who)
			if who == st.player then
				handleClick(who)
			end
		end)
	end
end

---------------------------------------------------------------------
-- Участки и состояние
---------------------------------------------------------------------
local states = {}
local plotIndex = {}
local nextIndex = 0
local clickTimes = {}
local SAVE_INTERVAL = 60
local MAX_OFFLINE_SECONDS = 8 * 60 * 60
local MAX_QUEST_STAGE = 100
-- Если API сохранений недоступен, игра всё равно запускается (без сохранения).
local dataStoreOk, dataStore = pcall(function()
	return DataStoreService:GetDataStore("HouseClicker_PlayerData_v1")
end)
if not dataStoreOk then
	warn("House Clicker: DataStore недоступен: " .. tostring(dataStore))
	dataStore = nil
end

local plotsFolder = workspace:FindFirstChild("HousePlots")
if not plotsFolder then
	plotsFolder = Instance.new("Folder")
	plotsFolder.Name = "HousePlots"
	plotsFolder.Parent = workspace
end

local function plotBase(index)
	return CFrame.new(index * 90, 0, -50)
end

local function getHouse(st)
	local idx = st.index or 0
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

local function defaultQuests()
	local quests = {}
	for _, def in ipairs(Config.QUESTS) do
		quests[def.id] = { stage = 1, progress = 0 }
	end
	return quests
end

local function safeNumber(value, fallback)
	local number = tonumber(value)
	if not number or number ~= number or number == math.huge or number == -math.huge then
		return fallback
	end
	return number
end

local function normalizeData(raw)
	if type(raw) ~= "table" then
		raw = {}
	end

	local up = {}
	local savedUp = type(raw.up) == "table" and raw.up or {}
	for _, def in ipairs(Config.UPGRADES) do
		up[def.id] = math.clamp(math.floor(safeNumber(savedUp[def.id], 0)), 0, def.maxLevel)
	end

	local quests = defaultQuests()
	local savedQuests = type(raw.quests) == "table" and raw.quests or {}
	for _, def in ipairs(Config.QUESTS) do
		local saved = savedQuests[def.id]
		if type(saved) == "table" then
			local stage = math.clamp(math.floor(safeNumber(saved.stage, 1)), 1, MAX_QUEST_STAGE)
			local target = Config.questTarget(def, stage)
			quests[def.id] = {
				stage = stage,
				progress = math.clamp(safeNumber(saved.progress, 0), 0, target),
			}
		end
	end

	local level = math.clamp(math.floor(safeNumber(raw.level, 1)), 1, Config.MAX_LEVEL)
	return {
		coins = math.clamp(safeNumber(raw.coins, 0), 0, 1e15),
		level = level,
		up = up,
		quests = quests,
		savedAt = math.max(0, math.floor(safeNumber(raw.savedAt, 0))),
	}
end

local function loadPlayerData(player)
	local key = "Player_" .. player.UserId
	if not dataStore then
		return normalizeData(nil), false
	end
	for attempt = 1, 3 do
		local ok, result = pcall(function()
			return dataStore:GetAsync(key)
		end)
		if ok then
			return normalizeData(result), true
		end
		warn("House Clicker: не удалось загрузить данные для " .. player.UserId .. ": " .. tostring(result))
		if attempt < 3 then
			task.wait(attempt)
		end
	end
	return normalizeData(nil), false
end

local function advanceQuest(st, id, amount)
	if amount <= 0 then
		return
	end
	local quest = st.quests[id]
	if not quest then
		return
	end
	local def
	for _, candidate in ipairs(Config.QUESTS) do
		if candidate.id == id then
			def = candidate
			break
		end
	end
	if not def then
		return
	end
	local target = Config.questTarget(def, quest.stage)
	quest.progress = math.min(target, quest.progress + amount)
end

local function awardCoins(st, amount, isClick)
	if amount <= 0 then
		return
	end
	st.coins = math.min(st.coins + amount, 1e15)
	advanceQuest(st, "earn", amount)
	if isClick then
		advanceQuest(st, "clicks", 1)
	end
end

local function getQuestSnapshot(st)
	local result = {}
	for _, def in ipairs(Config.QUESTS) do
		local quest = st.quests[def.id]
		local target = Config.questTarget(def, quest.stage)
		result[#result + 1] = {
			id = def.id,
			name = def.name,
			hint = def.hint,
			stage = quest.stage,
			target = target,
			progress = math.min(quest.progress, target),
			reward = Config.questReward(def, quest.stage),
			complete = quest.progress >= target,
		}
	end
	return result
end

sendState = function(player)
	local st = states[player]
	if not st then
		return
	end
	local up = st.up or {}
	local cp = Config.clickPower(st.level, up.butler or 0)
	local idle = Config.idleIncome(st.level, up.drone or 0, up.autoclick or 0, cp)
	stateRemote:FireClient(player, {
		coins = st.coins,
		level = st.level,
		nextCost = Config.HOUSE_COSTS[st.level],
		maxLevel = Config.MAX_LEVEL,
		clickPower = cp,
		income = idle,
		up = up,
		quests = getQuestSnapshot(st),
	})
end

handleClick = function(player)
	local st = states[player]
	if not st then
		return
	end
	local now = os.clock()
	if now - (clickTimes[player] or 0) < 0.02 then
		return
	end
	clickTimes[player] = now
	local amount = Config.clickPower(st.level, (st.up or {}).butler or 0)
	local crit = math.random() < Config.CRIT_CHANCE
	if crit then
		amount *= Config.CRIT_MULTIPLIER
	end
	awardCoins(st, amount, true)
	clickFxRemote:FireClient(player, amount, crit)
	sendState(player)
end

local function savePlayer(player)
	local st = states[player]
	if not st or not st.canSave or st.saving or not dataStore then
		return false
	end
	st.saving = true

	local up = {}
	for id, level in pairs(st.up) do
		up[id] = level
	end
	local quests = {}
	for id, quest in pairs(st.quests) do
		quests[id] = { stage = quest.stage, progress = quest.progress }
	end
	local snapshot = {
		version = 1,
		coins = st.coins,
		level = st.level,
		up = up,
		quests = quests,
		savedAt = os.time(),
	}

	local ok, err = false, nil
	for attempt = 1, 3 do
		ok, err = pcall(function()
			dataStore:UpdateAsync("Player_" .. player.UserId, function()
				return snapshot
			end)
		end)
		if ok then
			break
		end
		if attempt < 3 then
			task.wait(attempt)
		end
	end
	st.saving = false
	if not ok then
		warn("House Clicker: не удалось сохранить данные для " .. player.UserId .. ": " .. tostring(err))
	end
	return ok
end

local function placeCharacter(st, character)
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if hrp then
		hrp.CFrame = plotBase(st.index) * CFrame.new(0, 6, 28)
	end
end

local function setupPlayer(player)
	if states[player] then
		return
	end
	local saved, canSave = loadPlayerData(player)
	if not player.Parent then
		return
	end

	plotIndex[player] = nextIndex
	nextIndex += 1
	local st = {
		coins = saved.coins,
		level = saved.level,
		index = plotIndex[player],
		up = saved.up,
		quests = saved.quests,
		player = player,
		canSave = canSave,
	}
	states[player] = st

	local house, base = getHouse(st)
	buildHouse(house, st, base)

	local offlineSeconds = math.clamp(os.time() - saved.savedAt, 0, MAX_OFFLINE_SECONDS)
	local clickPower = Config.clickPower(st.level, st.up.butler or 0)
	local offlineCoins = math.floor(Config.idleIncome(st.level, st.up.drone or 0, st.up.autoclick or 0, clickPower) * offlineSeconds)
	if offlineCoins > 0 then
		awardCoins(st, offlineCoins, false)
	end

	if player.Character then
		placeCharacter(st, player.Character)
	end
	player.CharacterAdded:Connect(function(char)
		task.wait(0.4)
		if states[player] == st then
			placeCharacter(st, char)
		end
	end)

	task.wait(0.5)
	sendState(player)
	if not canSave then
		popupRemote:FireClient(player, "Сохранение недоступно: проверь DataStore API Services")
	elseif offlineCoins > 0 then
		popupRemote:FireClient(player, "Пока тебя не было: +" .. tostring(offlineCoins) .. " монет")
	end
end

local villageOk, villageErr = pcall(buildVillage)
if not villageOk then
	warn("House Clicker: не удалось построить деревню: " .. tostring(villageErr))
end

Players.PlayerAdded:Connect(function(player)
	task.spawn(setupPlayer, player)
end)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayer, p)
end

clickRemote.OnServerEvent:Connect(handleClick)

upgradeRemote.OnServerEvent:Connect(function(player)
	local st = states[player]
	if not st then
		return
	end

	local cost = Config.HOUSE_COSTS[st.level]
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
	advanceQuest(st, "upgrade", 1)

	local house, base = getHouse(st)
	buildHouse(house, st, base)

	sendState(player)
	popupRemote:FireClient(player, "Дом вырос: уровень " .. st.level)
end)

buyRemote.OnServerEvent:Connect(function(player, id)
	local st = states[player]
	if not st or type(id) ~= "string" then
		return
	end

	local def
	for _, d in ipairs(Config.UPGRADES) do
		if d.id == id then
			def = d
			break
		end
	end
	if not def then
		return
	end

	local level = (st.up or {})[id] or 0
	if level >= def.maxLevel then
		popupRemote:FireClient(player, "Уже максимум")
		return
	end

	local cost = Config.upgradeCost(def, level)
	if st.coins < cost then
		popupRemote:FireClient(player, "Нужно " .. cost .. " монет")
		return
	end

	st.coins -= cost
	st.up[id] = level + 1
	advanceQuest(st, "buy", 1)

	local house, base = getHouse(st)
	buildHouse(house, st, base)

	sendState(player)
	popupRemote:FireClient(player, def.name .. ": " .. (level + 1))
end)

questClaimRemote.OnServerEvent:Connect(function(player, id)
	local st = states[player]
	if not st or type(id) ~= "string" then
		return
	end

	local def
	for _, candidate in ipairs(Config.QUESTS) do
		if candidate.id == id then
			def = candidate
			break
		end
	end
	local quest = def and st.quests[def.id]
	if not quest then
		return
	end

	local target = Config.questTarget(def, quest.stage)
	if quest.progress < target then
		return
	end

	local reward = Config.questReward(def, quest.stage)
	st.coins = math.min(st.coins + reward, 1e15)
	advanceQuest(st, "earn", reward)
	quest.stage = math.min(quest.stage + 1, MAX_QUEST_STAGE)
	quest.progress = 0
	sendState(player)
	popupRemote:FireClient(player, "Задание выполнено: +" .. tostring(reward) .. " монет")
end)

readyRemote.OnServerEvent:Connect(function(player)
	if states[player] then
		sendState(player)
	end
end)

task.spawn(function()
	while true do
		task.wait(1)
		for player, st in pairs(states) do
			local up = st.up or {}
			local cp = Config.clickPower(st.level, up.butler or 0)
			local inc = Config.idleIncome(st.level, up.drone or 0, up.autoclick or 0, cp)
			if inc > 0 then
				awardCoins(st, inc, false)
				sendState(player)
			end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(SAVE_INTERVAL)
		for player in pairs(states) do
			task.spawn(savePlayer, player)
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	local st = states[player]
	if st then
		while st.saving do
			task.wait(0.1)
		end
		savePlayer(player)
	end
	states[player] = nil
	clickTimes[player] = nil
	plotIndex[player] = nil
end)

game:BindToClose(function()
	local pending = 0
	for player in pairs(states) do
		pending += 1
		task.spawn(function()
			local st = states[player]
			while st and st.saving do
				task.wait(0.1)
			end
			savePlayer(player)
			pending -= 1
		end)
	end

	local deadline = os.clock() + 25
	while pending > 0 and os.clock() < deadline do
		task.wait(0.1)
	end
end)
