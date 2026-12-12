--!nocheck
-- Мир игры: остров с границей, деревня, магазин и гуляющие жители.
-- Модуль возвращает готовый мир и список жителей.

local RunService = game:GetService("RunService")

local World = {}

-- Участки игроков стоят позади деревни, в один ряд вдоль острова.
World.PLOT_Z = 150
World.PLOT_SPACING = 110

function World.plotBase(index)
	local column = index % 10
	local row = math.floor(index / 10)
	return CFrame.new((column - 4.5) * World.PLOT_SPACING, 0, World.PLOT_Z + row * 20)
end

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
local WARM = Color3.fromRGB(255, 226, 150)
local LEAF = Color3.fromRGB(72, 148, 80)
local LEAF2 = Color3.fromRGB(52, 116, 62)
local WATER = Color3.fromRGB(74, 160, 212)
local GRASS = Color3.fromRGB(98, 148, 86)
local CLOTH = Color3.fromRGB(206, 96, 82)
local SIGN = Color3.fromRGB(238, 196, 84)

---------------------------------------------------------------------
-- Примитивы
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
	-- Цилиндр Roblox направлен вдоль X, поворачиваем ось Y вверх.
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
	light.Brightness = 2.5
	light.Range = 26
	light.Color = WARM
	light.Parent = glow
	return glow
end

local function sign(parent, cf, size, text, textColor, bgColor)
	local board = part(parent, size, cf, bgColor or WOOD_DARK, Enum.Material.Wood)
	local face = Instance.new("SurfaceGui")
	face.Face = Enum.NormalId.Front
	face.CanvasSize = Vector2.new(500, 220)
	face.Parent = board
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = textColor or WALL2
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.Parent = face
	return board
end

---------------------------------------------------------------------
-- Постройки деревни
---------------------------------------------------------------------
local function villageHouse(parent, base, w, h, d, wallColor, roofColor)
	part(parent, Vector3.new(w + 1.2, 1, d + 1.2), base * CFrame.new(0, 0.5, 0), STONE, Enum.Material.Concrete)
	part(parent, Vector3.new(w, h, d), base * CFrame.new(0, 1 + h / 2, 0), wallColor, Enum.Material.Plaster)
	part(parent, Vector3.new(w + 1.6, 0.5, d + 1.6), base * CFrame.new(0, 1 + h + 0.25, 0), roofColor, Enum.Material.Slate)
	part(parent, Vector3.new(2.6, 3.8, 0.3), base * CFrame.new(0, 1 + 1.9, d / 2 + 0.15), WOOD_DARK, Enum.Material.Wood)
	for _, x in ipairs({ -w * 0.3, w * 0.3 }) do
		part(parent, Vector3.new(2.2, 2.4, 0.3), base * CFrame.new(x, 1 + h * 0.62, d / 2 + 0.15),
			WARM, Enum.Material.Neon, 0.35)
	end
	part(parent, Vector3.new(0.3, 3, d * 0.6), base * CFrame.new(w / 2 + 0.15, 1 + h * 0.5, 0),
		WARM, Enum.Material.Neon, 0.45)
end

local function tree(parent, base, scale)
	cyl(parent, Vector3.new(0.7 * scale, 5 * scale, 0.7 * scale),
		base * CFrame.new(0, 2.5 * scale, 0), WOOD, Enum.Material.Wood)
	ball(parent, Vector3.new(5 * scale, 5 * scale, 5 * scale),
		base * CFrame.new(0, 5.6 * scale, 0), LEAF, Enum.Material.Grass)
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

local function well(parent, base)
	cyl(parent, Vector3.new(4.4, 3, 4.4), base * CFrame.new(0, 1.5, 0), STONE, Enum.Material.Concrete)
	cyl(parent, Vector3.new(3.4, 0.4, 3.4), base * CFrame.new(0, 3.0, 0), WATER, Enum.Material.Glass)
	part(parent, Vector3.new(0.35, 5, 0.35), base * CFrame.new(-1.6, 5.5, 0), WOOD, Enum.Material.Wood)
	part(parent, Vector3.new(0.35, 5, 0.35), base * CFrame.new(1.6, 5.5, 0), WOOD, Enum.Material.Wood)
	part(parent, Vector3.new(5, 0.5, 5), base * CFrame.new(0, 8.2, 0), ROOF, Enum.Material.Slate)
end

local function questBoard(parent, base)
	part(parent, Vector3.new(0.35, 3.4, 0.35), base * CFrame.new(-2.4, 1.7, 0), WOOD, Enum.Material.Wood)
	part(parent, Vector3.new(0.35, 3.4, 0.35), base * CFrame.new(2.4, 1.7, 0), WOOD, Enum.Material.Wood)
	local board = sign(parent, base * CFrame.new(0, 3.25, 0), Vector3.new(5.4, 3.1, 0.4),
		"ДОСКА ЗАДАНИЙ", WOOD_DARK, WALL2)
	part(parent, Vector3.new(6.4, 0.35, 1.2), base * CFrame.new(0, 5.05, 0), ROOF, Enum.Material.Slate)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "QuestBoardPrompt"
	prompt.ActionText = "Открыть задания"
	prompt.ObjectText = "Доска заказов"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = board
end

local function shopBuilding(parent, base)
	local w, h, d = 24, 9, 16
	part(parent, Vector3.new(w + 2, 1, d + 2), base * CFrame.new(0, 0.5, 0), STONE, Enum.Material.Concrete)
	part(parent, Vector3.new(w, h, d), base * CFrame.new(0, 1 + h / 2, 0), WALL2, Enum.Material.Plaster)
	part(parent, Vector3.new(w + 2, 0.6, d + 2), base * CFrame.new(0, 1 + h + 0.3, 0), ROOF_GOLD, Enum.Material.Slate)

	for _, x in ipairs({ -w * 0.28, w * 0.28 }) do
		part(parent, Vector3.new(4, 3.6, 0.35), base * CFrame.new(x, 1 + h * 0.58, d / 2 + 0.18),
			WARM, Enum.Material.Neon, 0.3)
	end

	-- вход: дверной проём и ступенька
	part(parent, Vector3.new(5, 6, 0.4), base * CFrame.new(0, 1 + 3, d / 2 + 0.2), WOOD_DARK, Enum.Material.Wood)
	part(parent, Vector3.new(6, 0.5, 2), base * CFrame.new(0, 0.25, d / 2 + 1.2), STONE2, Enum.Material.Concrete)

	-- вывеска над входом
	local banner = sign(parent, base * CFrame.new(0, 1 + h + 1.6, d / 2 + 0.1), Vector3.new(16, 2.8, 0.4),
		"МАГАЗИН", WOOD_DARK, SIGN)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ShopPrompt"
	prompt.ActionText = "Открыть магазин"
	prompt.ObjectText = "Магазин деревни"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = banner
end

---------------------------------------------------------------------
-- Жители: ходят по маршруту, каждый со своим шагом
---------------------------------------------------------------------
local npcs = {}

local function buildNpc(parent, startCF, shirt, pants, skin, path, phase)
	local model = Instance.new("Model")
	model.Name = "Villager"

	local body = part(model, Vector3.new(1.5, 2, 0.9), startCF, shirt, Enum.Material.Fabric)
	body.Name = "Body"
	model.PrimaryPart = body
	part(model, Vector3.new(1.15, 1.15, 1.15), startCF, skin, Enum.Material.SmoothPlastic).Name = "Head"
	part(model, Vector3.new(0.5, 0.5, 0.5), startCF, WOOD_DARK, Enum.Material.Fabric).Name = "Hair"

	local limb = function(name, color)
		local p = part(model, Vector3.new(0.55, 1.6, 0.55), startCF, color, Enum.Material.Fabric)
		p.Name = name
		return p
	end
	local armL = limb("ArmL", shirt)
	local armR = limb("ArmR", shirt)
	local legL = limb("LegL", pants)
	local legR = limb("LegR", pants)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TalkPrompt"
	prompt.ActionText = "Поговорить"
	prompt.ObjectText = "Житель"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = body

	model.Parent = parent

	npcs[#npcs + 1] = {
		model = model,
		body = body,
		head = model.Head,
		hair = model.Hair,
		armL = armL,
		armR = armR,
		legL = legL,
		legR = legR,
		path = path,
		index = 1,
		phase = phase or 0,
		waiting = 0,
		position = startCF.Position,
		lookAt = startCF.LookVector,
		speed = 6 + math.random() * 3,
		name = "Житель",
	}
	return model
end

-- Плавное движение жителей: модель не падает и не проваливается.
local function startNpcs()
	for _, npc in ipairs(npcs) do
		npc.position = npc.path[1]
	end
	RunService.Heartbeat:Connect(function(dt)
		for _, npc in ipairs(npcs) do
			local target = npc.path[npc.index]
			if npc.waiting > 0 then
				npc.waiting -= dt
			else
				local flatTarget = Vector3.new(target.X, npc.position.Y, target.Z)
				local delta = flatTarget - npc.position
				local dist = delta.Magnitude
				if dist < 1.5 then
					npc.index = npc.index % #npc.path + 1
					npc.waiting = 1.5 + math.random() * 3
				else
					local step = math.min(dist, npc.speed * dt)
					npc.position += delta.Unit * step
					npc.lookAt = delta.Unit
				end
			end
			npc.phase += dt * (npc.waiting > 0 and 2 or 7)

			local swing = npc.waiting > 0 and 0 or math.sin(npc.phase) * 0.5
			local bob = npc.waiting > 0 and 0 or math.abs(math.sin(npc.phase)) * 0.12
			local root = CFrame.new(npc.position + Vector3.new(0, 1.2 + bob, 0), npc.position + npc.lookAt + Vector3.new(0, 1.2 + bob, 0))

			npc.body.CFrame = root + Vector3.new(0, 0.5, 0)
			npc.head.CFrame = root + Vector3.new(0, 2.05, 0)
			npc.hair.CFrame = root + Vector3.new(0, 2.6, 0)
			npc.armL.CFrame = root * CFrame.new(-1.05, 1.8, 0) * CFrame.Angles(-swing, 0, 0) * CFrame.new(0, -0.8, 0)
			npc.armR.CFrame = root * CFrame.new(1.05, 1.8, 0) * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -0.8, 0)
			npc.legL.CFrame = root * CFrame.new(-0.4, 0, 0) * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -0.8, 0)
			npc.legR.CFrame = root * CFrame.new(0.4, 0, 0) * CFrame.Angles(-swing, 0, 0) * CFrame.new(0, -0.8, 0)
		end
	end)
end

local function spawnNpcs(parent)
	local shirts = {
		Color3.fromRGB(64, 112, 190), Color3.fromRGB(190, 72, 74),
		Color3.fromRGB(88, 152, 96), Color3.fromRGB(220, 186, 96),
		Color3.fromRGB(120, 82, 158), Color3.fromRGB(64, 156, 168),
	}
	local skins = {
		Color3.fromRGB(236, 190, 156), Color3.fromRGB(214, 164, 124),
		Color3.fromRGB(198, 148, 112), Color3.fromRGB(244, 206, 172),
	}
	local pants = Color3.fromRGB(52, 58, 74)

	local plaza = {
		Vector3.new(-22, 0, -22), Vector3.new(22, 0, -22),
		Vector3.new(22, 0, 22), Vector3.new(-22, 0, 22),
	}
	local shopPath = {
		Vector3.new(0, 0, -60), Vector3.new(-18, 0, -30),
		Vector3.new(-6, 0, 10), Vector3.new(-18, 0, -30),
	}
	local lanePath = {
		Vector3.new(-60, 0, 62), Vector3.new(-10, 0, 74),
		Vector3.new(40, 0, 62), Vector3.new(-10, 0, 54),
	}

	local specs = {
		{ plaza, 1 }, { plaza, 3 }, { shopPath, 5 }, { lanePath, 2 }, { plaza, 5 }, { lanePath, 0 },
	}
	for i, spec in ipairs(specs) do
		local path = spec[1]
		local start = path[1] + Vector3.new(i * 2 - 6, 0, 0)
		buildNpc(parent, CFrame.new(start), shirts[(i - 1) % #shirts + 1], pants,
			skins[(i - 1) % #skins + 1], path, spec[2])
	end
end

---------------------------------------------------------------------
-- Граница острова: за неё нельзя выйти и с неё нельзя упасть
---------------------------------------------------------------------
local function buildFence(parent, halfW, halfD)
	-- Невидимые стены по краю: с острова нельзя упасть.
	for _, z in ipairs({ -halfD, halfD }) do
		local wall = part(parent, Vector3.new(halfW * 2, 80, 2), CFrame.new(0, 40, z), GRASS, Enum.Material.Grass, 1)
		wall.CanCollide = true
	end
	for _, x in ipairs({ -halfW, halfW }) do
		local wall = part(parent, Vector3.new(2, 80, halfD * 2), CFrame.new(x, 40, 0), GRASS, Enum.Material.Grass, 1)
		wall.CanCollide = true
	end

	-- Низкий каменный бортик по краю: видно, где кончается земля.
	local rimH, rimT = 2.4, 1.6
	for _, z in ipairs({ -halfD + rimT / 2, halfD - rimT / 2 }) do
		local rim = part(parent, Vector3.new(halfW * 2, rimH, rimT), CFrame.new(0, rimH / 2, z), STONE2, Enum.Material.Concrete)
		rim.CanCollide = true
	end
	for _, x in ipairs({ -halfW + rimT / 2, halfW - rimT / 2 }) do
		local rim = part(parent, Vector3.new(rimT, rimH, halfD * 2 - rimT * 2), CFrame.new(x, rimH / 2, 0),
			STONE2, Enum.Material.Concrete)
		rim.CanCollide = true
	end
end

---------------------------------------------------------------------
-- Сборка мира
---------------------------------------------------------------------
function World.build()
	local old = workspace:FindFirstChild("Village")
	if old then
		old:Destroy()
	end

	local folder = Instance.new("Folder")
	folder.Name = "Village"
	folder.Parent = workspace

	local halfW, halfD = 700, 200
	local ground = part(folder, Vector3.new(halfW * 2, 8, halfD * 2), CFrame.new(0, -4, 0), GRASS, Enum.Material.Grass)
	ground.CanCollide = true
	buildFence(folder, halfW, halfD)

	-- площадь из каменных плит
	for x = -3, 3 do
		for z = -3, 3 do
			part(folder, Vector3.new(7.8, 0.16, 7.8), CFrame.new(x * 8, 0.2, z * 8), STONE2, Enum.Material.Concrete)
		end
	end

	well(folder, CFrame.new(0, 0, 0))
	questBoard(folder, CFrame.new(-40, 0, 0) * CFrame.Angles(0, math.rad(90), 0))
	shopBuilding(folder, CFrame.new(0, 0, -95))

	-- дорожка от площади к участкам
	for i = 0, 5 do
		part(folder, Vector3.new(7, 0.14, 6), CFrame.new(0, 0.18, 62 + i * 7), STONE2, Enum.Material.Concrete)
	end

	villageHouse(folder, CFrame.new(-120, 0, -50), 22, 10, 16, WALL, ROOF)
	villageHouse(folder, CFrame.new(120, 0, -50), 18, 9, 14, WALL2, ROOF_GOLD)
	villageHouse(folder, CFrame.new(-132, 0, 40), 26, 11, 16, WALL, ROOF)
	villageHouse(folder, CFrame.new(132, 0, 40), 20, 10, 15, WALL2, ROOF)

	for _, spec in ipairs({
		{ Vector3.new(-16, 0, -30), 0 }, { Vector3.new(16, 0, -30), 0 },
		{ Vector3.new(-16, 0, 30), 180 }, { Vector3.new(16, 0, 30), 180 },
	}) do
		bench(folder, CFrame.new(spec[1]) * CFrame.Angles(0, math.rad(spec[2]), 0))
	end

	for _, c in ipairs({
		Vector3.new(-46, 0, -40), Vector3.new(46, 0, -40),
		Vector3.new(-46, 0, 46), Vector3.new(46, 0, 46),
		Vector3.new(-70, 0, -78), Vector3.new(70, 0, -78),
		Vector3.new(-70, 0, 80), Vector3.new(70, 0, 80),
		Vector3.new(-190, 0, 20), Vector3.new(190, 0, 20),
	}) do
		lampPost(folder, CFrame.new(c))
	end

	for _, spec in ipairs({
		{ Vector3.new(-95, 0, 75), 1.2 }, { Vector3.new(95, 0, 72), 1.1 },
		{ Vector3.new(-175, 0, -95), 1.0 }, { Vector3.new(178, 0, -92), 1.3 },
		{ Vector3.new(-215, 0, 95), 0.9 }, { Vector3.new(215, 0, 92), 1.15 },
		{ Vector3.new(-240, 0, 6), 1.0 }, { Vector3.new(240, 0, 4), 1.05 },
		{ Vector3.new(62, 0, -130), 1.05 }, { Vector3.new(-62, 0, -132), 0.95 },
	}) do
		tree(folder, CFrame.new(spec[1]), spec[2])
	end

	spawnNpcs(folder)
	startNpcs()

	return folder
end

return World
