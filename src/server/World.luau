--!nocheck
-- World builder: compact island, plaza next to the player plot, solid buildings,
-- walking villagers and a day/night cycle with lamps that only shine at night.

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local World = {}

-- Plots sit right behind the plaza, close to the village.
World.PLOT_Z = 92
World.PLOT_SPACING = 104
World.SPAWN = CFrame.new(0, 4, 26)

function World.plotBase(index)
	local column = index % 6
	local row = math.floor(index / 6)
	return CFrame.new((column - 2.5) * World.PLOT_SPACING, 0, World.PLOT_Z + row * 96)
end

---------------------------------------------------------------------
-- Palette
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
local SIGN = Color3.fromRGB(238, 196, 84)
local MARBLE = Color3.fromRGB(232, 228, 216)
local GOLD_METAL = Color3.fromRGB(238, 196, 84)

---------------------------------------------------------------------
-- Primitives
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

local function solid(parent, size, cf, color, material)
	local p = part(parent, size, cf, color, material)
	p.CanCollide = true
	return p
end

local function cyl(parent, size, cf, color, material)
	-- Roblox cylinders point along X, so turn the Y axis upwards.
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

-- Lamps are collected and lit only at night.
local lamps = {}

local function lamp(parent, cf, scale)
	scale = scale or 1
	local glow = ball(parent, Vector3.new(1.1 * scale, 1.1 * scale, 1.1 * scale), cf, WARM, Enum.Material.Neon)
	glow.Transparency = 1
	local light = Instance.new("PointLight")
	light.Brightness = 0
	light.Range = 30 * scale
	light.Color = WARM
	light.Parent = glow
	lamps[#lamps + 1] = { glow = glow, light = light }
	return glow
end

local function signBoard(parent, cf, size, text, textColor, bgColor)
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
-- Village buildings
---------------------------------------------------------------------

-- A house with a hollow doorway: walls are solid, the doorway is walkable
-- and there is an invisible stop just inside so nobody enters.
local function villageHouse(parent, base, w, h, d, wallColor, roofColor)
	solid(parent, Vector3.new(w + 1.2, 1, d + 1.2), base * CFrame.new(0, 0.5, 0), STONE, Enum.Material.Concrete)

	local wallT = 0.8
	local doorW = 4.4
	local floorY = 1
	local bodyH = h - 1

	-- front wall in two pieces, leaving the doorway
	for _, sx in ipairs({ -1, 1 }) do
		local pieceW = (w - doorW) / 2
		solid(parent, Vector3.new(pieceW, bodyH, wallT),
			base * CFrame.new(sx * (doorW / 2 + pieceW / 2), floorY + bodyH / 2, d / 2 - wallT / 2),
			wallColor, Enum.Material.Plaster)
	end
	-- lintel above the door
	solid(parent, Vector3.new(doorW, bodyH - 5.4, wallT),
		base * CFrame.new(0, floorY + bodyH - (bodyH - 5.4) / 2, d / 2 - wallT / 2), wallColor, Enum.Material.Plaster)

	-- back and side walls
	solid(parent, Vector3.new(w, bodyH, wallT),
		base * CFrame.new(0, floorY + bodyH / 2, -(d / 2 - wallT / 2)), wallColor, Enum.Material.Plaster)
	for _, sx in ipairs({ -1, 1 }) do
		solid(parent, Vector3.new(wallT, bodyH, d - wallT * 2),
			base * CFrame.new(sx * (w / 2 - wallT / 2), floorY + bodyH / 2, 0), wallColor, Enum.Material.Plaster)
	end

	-- invisible stop inside the doorway, so the house cannot be entered
	local blocker = part(parent, Vector3.new(doorW, 2, 0.6),
		base * CFrame.new(0, floorY + 1, d / 2 - 1.6), wallColor, Enum.Material.SmoothPlastic, 1)
	blocker.CanCollide = true

	-- roof
	solid(parent, Vector3.new(w + 1.6, 0.5, d + 1.6),
		base * CFrame.new(0, 1 + h + 0.25, 0), roofColor, Enum.Material.Slate)

	-- door frame and windows
	part(parent, Vector3.new(doorW + 0.6, 0.3, 0.35),
		base * CFrame.new(0, floorY + 5.4, d / 2 + 0.1), WOOD_DARK, Enum.Material.Wood)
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
	-- lantern housing so the lamp post reads as a real object
	part(parent, Vector3.new(1.4, 0.3, 1.4), base * CFrame.new(0, 9.5, 0), STONE2, Enum.Material.Metal)
	part(parent, Vector3.new(1.4, 0.3, 1.4), base * CFrame.new(0, 7.9, 0), STONE2, Enum.Material.Metal)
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
	local board = signBoard(parent, base * CFrame.new(0, 3.25, 0), Vector3.new(5.4, 3.1, 0.4),
		"QUEST BOARD", WOOD_DARK, WALL2)
	part(parent, Vector3.new(6.4, 0.35, 1.2), base * CFrame.new(0, 5.05, 0), ROOF, Enum.Material.Slate)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "QuestBoardPrompt"
	prompt.ActionText = "Open quests"
	prompt.ObjectText = "Quest board"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = board
end

local function shopBuilding(parent, base)
	local w, h, d = 26, 10, 18
	solid(parent, Vector3.new(w + 2, 1, d + 2), base * CFrame.new(0, 0.5, 0), STONE, Enum.Material.Concrete)

	local wallT = 0.8
	local doorW = 6
	local floorY = 1
	local bodyH = h - 1

	for _, sx in ipairs({ -1, 1 }) do
		local pieceW = (w - doorW) / 2
		solid(parent, Vector3.new(pieceW, bodyH, wallT),
			base * CFrame.new(sx * (doorW / 2 + pieceW / 2), floorY + bodyH / 2, d / 2 - wallT / 2),
			WALL2, Enum.Material.Plaster)
	end
	solid(parent, Vector3.new(doorW, bodyH - 6.4, wallT),
		base * CFrame.new(0, floorY + bodyH - (bodyH - 6.4) / 2, d / 2 - wallT / 2), WALL2, Enum.Material.Plaster)
	solid(parent, Vector3.new(w, bodyH, wallT),
		base * CFrame.new(0, floorY + bodyH / 2, -(d / 2 - wallT / 2)), WALL2, Enum.Material.Plaster)
	for _, sx in ipairs({ -1, 1 }) do
		solid(parent, Vector3.new(wallT, bodyH, d - wallT * 2),
			base * CFrame.new(sx * (w / 2 - wallT / 2), floorY + bodyH / 2, 0), WALL2, Enum.Material.Plaster)
	end

	local blocker = part(parent, Vector3.new(doorW, 2, 0.6),
		base * CFrame.new(0, floorY + 1, d / 2 - 1.8), WALL2, Enum.Material.SmoothPlastic, 1)
	blocker.CanCollide = true

	solid(parent, Vector3.new(w + 2, 0.6, d + 2), base * CFrame.new(0, 1 + h + 0.3, 0), ROOF_GOLD, Enum.Material.Slate)

	for _, x in ipairs({ -w * 0.32, w * 0.32 }) do
		part(parent, Vector3.new(4, 3.6, 0.35), base * CFrame.new(x, 1 + h * 0.6, d / 2 + 0.18),
			WARM, Enum.Material.Neon, 0.3)
	end

	part(parent, Vector3.new(doorW + 1, 0.4, 2.4), base * CFrame.new(0, 0.2, d / 2 + 1), STONE2, Enum.Material.Concrete)

	local banner = signBoard(parent, base * CFrame.new(0, 1 + h + 1.6, d / 2 + 0.1), Vector3.new(18, 2.8, 0.4),
		"SHOP", WOOD_DARK, SIGN)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ShopPrompt"
	prompt.ActionText = "Open shop"
	prompt.ObjectText = "Village shop"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = banner
end

---------------------------------------------------------------------
-- Statues: a small monument corner on the plaza
---------------------------------------------------------------------
local function heroStatue(parent, base, scale)
	scale = scale or 1
	cyl(parent, Vector3.new(5 * scale, 1.2 * scale, 5 * scale),
		base * CFrame.new(0, 0.6 * scale, 0), STONE, Enum.Material.Concrete)
	cyl(parent, Vector3.new(3.6 * scale, 0.6 * scale, 3.6 * scale),
		base * CFrame.new(0, 1.5 * scale, 0), MARBLE, Enum.Material.Marble)

	local plinth = 1.8 * scale
	part(parent, Vector3.new(2.6 * scale, plinth, 2.6 * scale),
		base * CFrame.new(0, 1.8 * scale + plinth / 2, 0), MARBLE, Enum.Material.Marble)

	-- body, head, raised arm and sword
	local bodyY = 1.8 * scale + plinth + 2.6 * scale
	part(parent, Vector3.new(1.6 * scale, 2.8 * scale, 1 * scale),
		base * CFrame.new(0, bodyY, 0), MARBLE, Enum.Material.Marble)
	ball(parent, Vector3.new(1.3 * scale, 1.3 * scale, 1.3 * scale),
		base * CFrame.new(0, bodyY + 2.05 * scale, 0), MARBLE, Enum.Material.Marble)
	part(parent, Vector3.new(0.55 * scale, 2.4 * scale, 0.55 * scale),
		base * CFrame.new(-1.1 * scale, bodyY + 0.6 * scale, 0) * CFrame.Angles(0, 0, math.rad(28)),
		MARBLE, Enum.Material.Marble)
	part(parent, Vector3.new(0.55 * scale, 2.4 * scale, 0.55 * scale),
		base * CFrame.new(1.15 * scale, bodyY + 0.7 * scale, 0) * CFrame.Angles(0, 0, math.rad(-20)),
		MARBLE, Enum.Material.Marble)
	for _, sx in ipairs({ -1, 1 }) do
		part(parent, Vector3.new(0.6 * scale, 2.6 * scale, 0.6 * scale),
			base * CFrame.new(sx * 0.45 * scale, 1.8 * scale + plinth + 1.3 * scale, 0),
			MARBLE, Enum.Material.Marble)
	end
	part(parent, Vector3.new(0.18 * scale, 3.6 * scale, 0.18 * scale),
		base * CFrame.new(1.1 * scale, bodyY + 3.4 * scale, 0), GOLD_METAL, Enum.Material.Metal)

	lamp(parent, base * CFrame.new(-3.2 * scale, 2 * scale, 0), 0.8)
	lamp(parent, base * CFrame.new(3.2 * scale, 2 * scale, 0), 0.8)
end

---------------------------------------------------------------------
-- Villagers
---------------------------------------------------------------------
local npcs = {}

local function buildNpc(parent, startCF, shirt, pants, skin, path, phase)
	local model = Instance.new("Model")
	model.Name = "Villager"

	-- Rounded body built from a ball and a cylinder for a softer look.
	local body = part(model, Vector3.new(1.5, 2, 0.95), startCF, shirt, Enum.Material.Fabric)
	body.Name = "Body"
	model.PrimaryPart = body
	part(model, Vector3.new(1.2, 1.2, 1.2), startCF, skin, Enum.Material.SmoothPlastic).Name = "Head"
	part(model, Vector3.new(0.62, 0.5, 0.62), startCF, WOOD_DARK, Enum.Material.Fabric).Name = "Hair"

	local limb = function(name, color)
		local p = part(model, Vector3.new(0.5, 1.6, 0.5), startCF, color, Enum.Material.Fabric)
		p.Name = name
		return p
	end
	local armL = limb("ArmL", shirt)
	local armR = limb("ArmR", shirt)
	local legL = limb("LegL", pants)
	local legR = limb("LegR", pants)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TalkPrompt"
	prompt.ActionText = "Talk"
	prompt.ObjectText = "Villager"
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
	}
	return model
end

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
			local root = CFrame.new(npc.position + Vector3.new(0, 1.2 + bob, 0),
				npc.position + npc.lookAt + Vector3.new(0, 1.2 + bob, 0))

			npc.body.CFrame = root + Vector3.new(0, 0.5, 0)
			npc.head.CFrame = root + Vector3.new(0, 2.05, 0)
			npc.hair.CFrame = root + Vector3.new(0, 2.55, 0)
			npc.armL.CFrame = root * CFrame.new(-1.02, 1.8, 0) * CFrame.Angles(-swing, 0, 0) * CFrame.new(0, -0.8, 0)
			npc.armR.CFrame = root * CFrame.new(1.02, 1.8, 0) * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -0.8, 0)
			npc.legL.CFrame = root * CFrame.new(-0.36, 0, 0) * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -0.8, 0)
			npc.legR.CFrame = root * CFrame.new(0.36, 0, 0) * CFrame.Angles(-swing, 0, 0) * CFrame.new(0, -0.8, 0)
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
		Vector3.new(-16, 0, -14), Vector3.new(16, 0, -14),
		Vector3.new(16, 0, 14), Vector3.new(-16, 0, 14),
	}
	local shopPath = {
		Vector3.new(0, 0, -34), Vector3.new(-12, 0, -20),
		Vector3.new(-4, 0, 6), Vector3.new(-12, 0, -20),
	}
	local lanePath = {
		Vector3.new(-46, 0, 44), Vector3.new(-8, 0, 54),
		Vector3.new(34, 0, 44), Vector3.new(-8, 0, 34),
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
-- Island edge: visible rim, invisible walls
---------------------------------------------------------------------
local function buildFence(parent, halfW, halfD)
	for _, z in ipairs({ -halfD, halfD }) do
		solid(parent, Vector3.new(halfW * 2, 80, 2), CFrame.new(0, 40, z), GRASS, Enum.Material.Grass)
	end
	for _, x in ipairs({ -halfW, halfW }) do
		solid(parent, Vector3.new(2, 80, halfD * 2), CFrame.new(x, 40, 0), GRASS, Enum.Material.Grass)
	end

	local rimH, rimT = 2.4, 1.6
	for _, z in ipairs({ -halfD + rimT / 2, halfD - rimT / 2 }) do
		solid(parent, Vector3.new(halfW * 2, rimH, rimT), CFrame.new(0, rimH / 2, z), STONE2, Enum.Material.Concrete)
	end
	for _, x in ipairs({ -halfW + rimT / 2, halfW - rimT / 2 }) do
		solid(parent, Vector3.new(rimT, rimH, halfD * 2 - rimT * 2), CFrame.new(x, rimH / 2, 0),
			STONE2, Enum.Material.Concrete)
	end
end

---------------------------------------------------------------------
-- Day and night
---------------------------------------------------------------------
local worldFolder
local clockTime = 8

local function applyLighting(ct)
	Lighting.ClockTime = ct
	local day = Config.daylight(ct)
	-- Sky tint and brightness follow the cycle.
	Lighting.Brightness = 0.6 + day * 1.6
	Lighting.OutdoorAmbient = Color3.fromRGB(42, 48, 64):Lerp(Color3.fromRGB(128, 132, 140), day)
	Lighting.Ambient = Color3.fromRGB(30, 34, 48):Lerp(Color3.fromRGB(78, 80, 86), day)

	local lit = day < 0.35
	for _, entry in ipairs(lamps) do
		if lit then
			entry.glow.Transparency = 0
			entry.light.Brightness = 2.6
		else
			entry.glow.Transparency = 1
			entry.light.Brightness = 0
		end
	end
end

local function startDayCycle()
	task.spawn(function()
		while true do
			task.wait(1)
			clockTime = (clockTime + 24 / Config.DAY_LENGTH) % 24
			applyLighting(clockTime)
		end
	end)
end

---------------------------------------------------------------------
-- Build
---------------------------------------------------------------------
function World.build()
	local old = workspace:FindFirstChild("Village")
	if old then
		old:Destroy()
	end
	lamps = {}

	-- The baseplate spawn is replaced by our own spawn point on the plaza.
	local defaultSpawn = workspace:FindFirstChildOfClass("SpawnLocation")
	if defaultSpawn then
		defaultSpawn:Destroy()
	end

	worldFolder = Instance.new("Folder")
	worldFolder.Name = "Village"
	worldFolder.Parent = workspace

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "PlazaSpawn"
	spawn.Size = Vector3.new(10, 0.4, 10)
	spawn.CFrame = World.SPAWN
	spawn.Anchored = true
	spawn.CanCollide = false
	spawn.Transparency = 1
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Parent = worldFolder

	local halfW, halfD = 260, 165
	local ground = solid(worldFolder, Vector3.new(halfW * 2, 8, halfD * 2), CFrame.new(0, -4, 0),
		GRASS, Enum.Material.Grass)
	_ = ground
	buildFence(worldFolder, halfW, halfD)

	-- plaza tiles
	for x = -3, 3 do
		for z = -3, 3 do
			solid(worldFolder, Vector3.new(7.8, 0.3, 7.8), CFrame.new(x * 8, 0.15, z * 8), STONE2, Enum.Material.Concrete)
		end
	end

	well(worldFolder, CFrame.new(0, 0, 0))
	questBoard(worldFolder, CFrame.new(-30, 0, 0) * CFrame.Angles(0, math.rad(90), 0))
	shopBuilding(worldFolder, CFrame.new(-64, 0, -24) * CFrame.Angles(0, math.rad(90), 0))

	-- statue corner on the plaza
	heroStatue(worldFolder, CFrame.new(30, 0, -12), 1)
	heroStatue(worldFolder, CFrame.new(62, 0, 30), 1.2)

	-- path from the plaza to the plots
	for i = 0, 4 do
		solid(worldFolder, Vector3.new(8, 0.22, 6), CFrame.new(0, 0.11, 40 + i * 7), STONE2, Enum.Material.Concrete)
	end

	villageHouse(worldFolder, CFrame.new(-92, 0, 62), 22, 11, 16, WALL, ROOF)
	villageHouse(worldFolder, CFrame.new(92, 0, 62), 20, 10, 15, WALL2, ROOF_GOLD)
	villageHouse(worldFolder, CFrame.new(-104, 0, -62), 26, 12, 16, WALL, ROOF)
	villageHouse(worldFolder, CFrame.new(104, 0, -62), 20, 10, 15, WALL2, ROOF)

	for _, spec in ipairs({
		{ Vector3.new(-22, 0, -30), 0 }, { Vector3.new(22, 0, -30), 0 },
		{ Vector3.new(-22, 0, 26), 180 }, { Vector3.new(22, 0, 26), 180 },
	}) do
		bench(worldFolder, CFrame.new(spec[1]) * CFrame.Angles(0, math.rad(spec[2]), 0))
	end

	for _, c in ipairs({
		Vector3.new(-40, 0, -34), Vector3.new(40, 0, -34),
		Vector3.new(-40, 0, 34), Vector3.new(40, 0, 34),
		Vector3.new(-16, 0, 44), Vector3.new(16, 0, 44),
		Vector3.new(-70, 0, 20), Vector3.new(70, 0, 20),
	}) do
		lampPost(worldFolder, CFrame.new(c))
	end

	for _, spec in ipairs({
		{ Vector3.new(-72, 0, 6), 1.1 }, { Vector3.new(76, 0, -4), 1.05 },
		{ Vector3.new(-140, 0, 40), 1.0 }, { Vector3.new(140, 0, 34), 1.2 },
		{ Vector3.new(-150, 0, -90), 0.95 }, { Vector3.new(148, 0, -96), 1.1 },
		{ Vector3.new(-190, 0, 70), 1.0 }, { Vector3.new(190, 0, 66), 1.05 },
		{ Vector3.new(-60, 0, 108), 1.0 }, { Vector3.new(60, 0, 108), 1.1 },
		{ Vector3.new(-170, 0, 130), 1.0 }, { Vector3.new(170, 0, 130), 1.0 },
	}) do
		tree(worldFolder, CFrame.new(spec[1]), spec[2])
	end

	spawnNpcs(worldFolder)
	startNpcs()
	startDayCycle()
	applyLighting(clockTime)

	return worldFolder
end

return World
