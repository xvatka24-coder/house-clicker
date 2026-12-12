--!nocheck
-- Постройка дома игрока: дом растёт с уровнем, украшения из магазина.
-- Все детали крепятся друг к другу, ничего не висит в воздухе.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local Build = {}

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
local FUR = Color3.fromRGB(168, 126, 84)
local FUR2 = Color3.fromRGB(226, 196, 148)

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
	local glow = ball(parent, Vector3.new(0.8, 0.8, 0.8), cf, WARM, Enum.Material.Neon)
	local light = Instance.new("PointLight")
	light.Brightness = 0.65
	light.Range = 16
	light.Color = WARM
	light.Parent = glow
	return glow
end

local function tree(parent, base, scale)
	cyl(parent, Vector3.new(0.7 * scale, 5 * scale, 0.7 * scale),
		base * CFrame.new(0, 2.5 * scale, 0), WOOD, Enum.Material.Wood)
	ball(parent, Vector3.new(5 * scale, 5 * scale, 5 * scale),
		base * CFrame.new(0, 5.6 * scale, 0), LEAF, Enum.Material.Grass)
	ball(parent, Vector3.new(3.4 * scale, 3.4 * scale, 3.4 * scale),
		base * CFrame.new(1.3 * scale, 4.4 * scale, 0.8 * scale), LEAF2, Enum.Material.Grass)
end

---------------------------------------------------------------------
-- Питомцы и украшения
---------------------------------------------------------------------

-- A small, ground-level dog that follows the player around the plot.
local function dogStart(base)
	return base * CFrame.new(8, 0, 12)
end

local function spawnDog(model, base, player)
	local dog = Instance.new("Model")
	dog.Name = "Dog"
	local start = dogStart(base)
	local body = part(dog, Vector3.new(1.45, 0.82, 1.9), start * CFrame.new(0, 0.62, 0), FUR, Enum.Material.SmoothPlastic)
	body.Name = "Body"
	dog.PrimaryPart = body

	ball(dog, Vector3.new(0.95, 0.9, 0.95), start * CFrame.new(0, 0.82, -0.95), FUR, Enum.Material.SmoothPlastic).Name = "Head"
	ball(dog, Vector3.new(0.56, 0.42, 0.5), start * CFrame.new(0, 0.57, -1.5), FUR2, Enum.Material.SmoothPlastic).Name = "Muzzle"
	ball(dog, Vector3.new(0.22, 0.22, 0.22), start * CFrame.new(0, 0.72, -1.75), WOOD_DARK, Enum.Material.SmoothPlastic).Name = "Nose"
	for _, x in ipairs({ -0.22, 0.22 }) do
		ball(dog, Vector3.new(0.12, 0.12, 0.08), start * CFrame.new(x, 0.95, -1.42), WOOD_DARK, Enum.Material.SmoothPlastic)
		ball(dog, Vector3.new(0.22, 0.38, 0.22), start * CFrame.new(x * 1.5, 1.28, -0.93), FUR, Enum.Material.SmoothPlastic)
	end
	for _, x in ipairs({ -0.48, 0.48 }) do
		for _, z in ipairs({ -0.55, 0.55 }) do
			part(dog, Vector3.new(0.34, 0.55, 0.34), start * CFrame.new(x, 0.28, z), FUR, Enum.Material.SmoothPlastic)
		end
	end
	part(dog, Vector3.new(0.18, 0.18, 0.85), start * CFrame.new(0, 0.88, 1.22) * CFrame.Angles(math.rad(-18), 0, 0), FUR, Enum.Material.SmoothPlastic)
	dog.Parent = model

	local conn
	conn = RunService.Heartbeat:Connect(function(dt)
		if not dog.Parent or not player.Parent then
			conn:Disconnect()
			return
		end
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local targetCF = CFrame.new(start.Position + Vector3.new(0, 0.62, 0))
		if hrp then
			local target = hrp.Position - hrp.CFrame.LookVector * 4
			local targetPosition = Vector3.new(target.X, base.Position.Y + 0.62, target.Z)
			targetCF = CFrame.lookAt(targetPosition, Vector3.new(hrp.Position.X, targetPosition.Y, hrp.Position.Z))
		end
		local current = dog:GetPivot()
		dog:PivotTo(current:Lerp(targetCF, math.clamp(dt * 3.5, 0, 1)))
	end)
	return dog
end

local function spawnCat(model, base)
	local cat = Instance.new("Model")
	cat.Name = "Cat"
	local body = part(cat, Vector3.new(1.25, 0.78, 1.65), base * CFrame.new(0, 0.55, 0), FUR2, Enum.Material.SmoothPlastic)
	body.Name = "Body"
	cat.PrimaryPart = body
	ball(cat, Vector3.new(0.88, 0.82, 0.84), base * CFrame.new(0, 0.72, -0.82), FUR2, Enum.Material.SmoothPlastic).Name = "Head"
	for _, x in ipairs({ -0.26, 0.26 }) do
		ball(cat, Vector3.new(0.3, 0.42, 0.22), base * CFrame.new(x, 1.2, -0.82), FUR2, Enum.Material.SmoothPlastic)
		ball(cat, Vector3.new(0.12, 0.12, 0.08), base * CFrame.new(x, 0.8, -1.24), WOOD_DARK, Enum.Material.SmoothPlastic)
	end
	ball(cat, Vector3.new(0.18, 0.14, 0.14), base * CFrame.new(0, 0.58, -1.28), Color3.fromRGB(214, 132, 140), Enum.Material.SmoothPlastic)
	for _, x in ipairs({ -0.42, 0.42 }) do
		for _, z in ipairs({ -0.48, 0.48 }) do
			ball(cat, Vector3.new(0.34, 0.25, 0.38), base * CFrame.new(x, 0.15, z), FUR2, Enum.Material.SmoothPlastic)
		end
	end
	part(cat, Vector3.new(0.16, 0.16, 1), base * CFrame.new(0, 0.72, 1.18) * CFrame.Angles(math.rad(-22), 0, 0), FUR, Enum.Material.SmoothPlastic)
	cat.Parent = model
end

local function spawnStatue(model, base, level)
	local h = 3 + level * 0.6
	cyl(model, Vector3.new(3.4, 0.9, 3.4), base * CFrame.new(0, 0.45, 0), STONE, Enum.Material.Concrete)
	part(model, Vector3.new(2.2, h, 2.2), base * CFrame.new(0, 0.9 + h / 2, 0), STONE2, Enum.Material.Marble)
	ball(model, Vector3.new(1.8, 1.8, 1.8), base * CFrame.new(0, 0.9 + h + 0.7, 0), GOLD, Enum.Material.Metal)
	part(model, Vector3.new(2.6, 0.5, 2.6), base * CFrame.new(0, 0.9 + h + 1.6, 0), GOLD, Enum.Material.Metal)
end

local function spawnFlag(model, base, height, level)
	local poleH = 7
	cyl(model, Vector3.new(0.25, poleH, 0.25), base * CFrame.new(0, height + poleH / 2, 0), STONE2, Enum.Material.Metal)
	local colors = { Color3.fromRGB(206, 96, 82), Color3.fromRGB(78, 132, 206), Color3.fromRGB(88, 184, 120) }
	local cloth = part(model, Vector3.new(3.4, 2, 0.15),
		base * CFrame.new(1.75, height + poleH - 1.4, 0), colors[(level - 1) % #colors + 1], Enum.Material.Fabric)
	ball(model, Vector3.new(0.5, 0.5, 0.5), base * CFrame.new(0, height + poleH, 0), GOLD, Enum.Material.Metal)
	return cloth
end

---------------------------------------------------------------------
-- Дом
---------------------------------------------------------------------
function Build.house(model, st, base)
	model:ClearAllChildren()

	local level = st.level
	local up = st.up or {}
	local shop = st.shop or {}
	local earlyGrowth = math.min(level - 1, 14) * (0.6 / 14)
	local lateGrowth = math.max(0, level - 15) * (0.15 / 35)
	local mag = 0.4 + earlyGrowth + lateGrowth

	local w, d, h = 24 * mag, 18 * mag, 10 * mag
	local frontZ = d / 2
	local floorY = 0.9 * mag
	local roofColor = (level >= 10) and ROOF_GOLD or ROOF
	local winT = 0.28 * mag
	local glowT = 0.1 * mag

	-- A path leads outward from the porch; the island grass is the yard surface.
	for i = 1, 6 do
		part(model, Vector3.new(3.4 * mag, 0.1, 2.8 * mag),
			base * CFrame.new(0, 0.13, frontZ + (6.2 * mag) + (i - 1) * 3 * mag), STONE2, Enum.Material.Concrete)
	end

	-- Фундамент на земле, ступень соединяет его с крыльцом.
	local foundation = part(model, Vector3.new(w, floorY, d),
		base * CFrame.new(0, floorY / 2, 0), STONE, Enum.Material.Concrete)
	foundation.CanCollide = true
	local stepH = floorY + 0.15 * mag
	part(model, Vector3.new(5 * mag, stepH, 1.4 * mag),
		base * CFrame.new(0, stepH / 2, frontZ + 4.1 * mag), STONE2, Enum.Material.Concrete).CanCollide = true

	-- Корпус: сплошной объём с коллизией, внутрь дома не зайти.
	local bodyY = floorY + h / 2
	local body = part(model, Vector3.new(w, h, d), base * CFrame.new(0, bodyY, 0), WALL, Enum.Material.Plaster)
	body.CanCollide = true
	local bodyTop = floorY + h

	-- Keep the outer walls as clean, uninterrupted faces for the doors and windows.
	-- Окна: рама к стене, стекло к раме.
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

	-- Дверь и ручка.
	part(model, Vector3.new(3.4 * mag, 4.6 * mag, winT),
		base * CFrame.new(0, floorY + 2.3 * mag, frontZ + winT / 2), WOOD_DARK, Enum.Material.Wood)
	ball(model, Vector3.new(0.32 * mag, 0.32 * mag, 0.32 * mag),
		base * CFrame.new(1.1 * mag, floorY + 2.3 * mag, frontZ + winT + 0.16 * mag), GOLD, Enum.Material.Metal)

	-- Крыльцо: пол к фундаменту, стойки к полу и козырьку.
	local porchD = 3.4 * mag
	local porchY = floorY
	part(model, Vector3.new(4.6 * mag, 0.3 * mag, porchD),
		base * CFrame.new(0, porchY, frontZ + porchD / 2), WOOD, Enum.Material.Wood).CanCollide = true
	for sx = -1, 1, 2 do
		part(model, Vector3.new(0.4 * mag, 3.7 * mag, 0.4 * mag),
			base * CFrame.new(sx * 1.9 * mag, porchY + 2 * mag, frontZ + porchD), WOOD, Enum.Material.Wood).CanCollide = true
	end
	part(model, Vector3.new(5.2 * mag, 0.3 * mag, porchD),
		base * CFrame.new(0, porchY + 4 * mag, frontZ + porchD / 2), roofColor, Enum.Material.Slate).CanCollide = true

	-- Цветники по сторонам от входа.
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

	-- Плоская крыша с парапетом.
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

	-- Второй ярус с 3 уровня.
	local uw, ud, uh = w * 0.6, d * 0.6, h * 0.55
	if level >= 3 then
		local uY = roofTop + uh / 2
		part(model, Vector3.new(uw, uh, ud), base * CFrame.new(0, uY, 0), WALL2, Enum.Material.Plaster).CanCollide = true
		local uTop = roofTop + uh
		part(model, Vector3.new(uw + 1.2 * mag, slabH, ud + 1.2 * mag),
			base * CFrame.new(0, uTop + slabH / 2, 0), roofColor, Enum.Material.Slate)
		for i = -1, 1, 2 do
			part(model, Vector3.new(2.2 * mag, 2.2 * mag, winT),
				base * CFrame.new(i * uw * 0.26, roofTop + uh * 0.55, ud / 2 + winT / 2), WOOD_DARK, Enum.Material.Wood)
			part(model, Vector3.new(1.6 * mag, 1.7 * mag, glowT),
				base * CFrame.new(i * uw * 0.26, roofTop + uh * 0.55, ud / 2 + winT + glowT / 2), GLASS, Enum.Material.Neon, 0.4)
		end
	end

	-- Балкон на втором ярусе.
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

	-- Труба с дымом.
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

	-- Гараж примыкает к стене дома.
	if level >= 8 then
		local gw, gd, gh = 9 * mag, 10 * mag, 5 * mag
		local gx = w / 2 + gw / 2
		local gBase = base * CFrame.new(gx, 0, -d * 0.1)
		part(model, Vector3.new(gw, floorY, gd),
			gBase * CFrame.new(0, floorY / 2, 0), STONE, Enum.Material.Concrete)
		part(model, Vector3.new(gw, gh, gd), gBase * CFrame.new(0, floorY + gh / 2, 0), WALL2, Enum.Material.Plaster)
		part(model, Vector3.new(gw, 0.4 * mag, gd),
			gBase * CFrame.new(0, floorY + gh + 0.2 * mag, 0), roofColor, Enum.Material.Slate)
		part(model, Vector3.new(gw * 0.62, gh * 0.7, winT),
			gBase * CFrame.new(0, floorY + gh * 0.38, gd / 2 + winT / 2), WOOD_DARK, Enum.Material.Wood)
	end

	-- Сад: базовые деревья с 9 уровня и деревья садовника.
	if level >= 9 then
		for _, s in ipairs({ { -1, 1 }, { 1, -1 }, { -1.1, -0.7 } }) do
			tree(model, base * CFrame.new(s[1] * (w / 2 + 6 * mag), 0, s[2] * (d / 2 + 5 * mag)), 0.9 * mag)
		end
	end
	for i = 1, (up.gardener or 0) do
		local angle = (i / 6) * math.pi * 2
		tree(model, base * CFrame.new(math.cos(angle) * (w / 2 + 9 * mag), 0, math.sin(angle) * (d / 2 + 8 * mag)), 0.75 * mag)
	end

	-- Забор с проходом.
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

	-- Бассейн с 11 уровня.
	if level >= 11 then
		local pb = base * CFrame.new(-(w / 2 + 8 * mag), 0, 0)
		part(model, Vector3.new(9 * mag, 1 * mag, 7 * mag), pb * CFrame.new(0, 0.5 * mag, 0), STONE, Enum.Material.Concrete)
		part(model, Vector3.new(7.6 * mag, 0.4 * mag, 5.8 * mag), pb * CFrame.new(0, 1.1 * mag, 0), WATER, Enum.Material.Glass)
	end

	-- Фонари вдоль дорожки.
	for i = 1, (up.lanterns or 0) do
		for sx = -1, 1, 2 do
			local base2 = base * CFrame.new(sx * 3.6 * mag, 0, frontZ + (4 + (i - 1) * 4) * mag)
			part(model, Vector3.new(0.22, 3.4 * mag, 0.22), base2 * CFrame.new(0, 1.7 * mag, 0), WOOD_DARK, Enum.Material.Wood)
			lamp(model, base2 * CFrame.new(0, 3.8 * mag, 0))
		end
	end

	-- Фонтан во дворе.
	if (up.fountain or 0) > 0 then
		local fb = base * CFrame.new(-9 * mag, 0, frontZ + 13 * mag)
		cyl(model, Vector3.new(5 * mag, 0.8 * mag, 5 * mag),
			fb * CFrame.new(0, 0.4 * mag, 0), STONE, Enum.Material.Concrete)
		cyl(model, Vector3.new(4.2 * mag, 0.4 * mag, 4.2 * mag),
			fb * CFrame.new(0, 0.85 * mag, 0), WATER, Enum.Material.Glass)
		cyl(model, Vector3.new(0.8 * mag, 2.4 * mag, 0.8 * mag), fb * CFrame.new(0, 1.4 * mag, 0), STONE, Enum.Material.Concrete)
		ball(model, Vector3.new(0.7 * mag, 0.7 * mag, 0.7 * mag), fb * CFrame.new(0, 2.9 * mag, 0), WATER, Enum.Material.Glass)
	end

	-- Магазин: статуя, флаг, кот и собака.
	for i = 1, (shop.statue or 0) do
		local statueX = -(w / 2 + 3 * mag)
		local statueZ = frontZ + (5 + (i - 1) * 5.2) * mag
		spawnStatue(model, base * CFrame.new(statueX, 0, statueZ), i)
	end
	if (shop.flag or 0) > 0 then
		spawnFlag(model, base, roofTop + slabH, level)
	end
	if (shop.cat or 0) > 0 then
		spawnCat(model, base * CFrame.new(3.2 * mag, 0, frontZ + porchD * 0.6))
	end
	if (shop.dog or 0) > 0 and st.player then
		spawnDog(model, base, st.player)
	end

	-- Клик по дому тоже даёт монеты.
	if st.player and st.onHouseClick then
		local cd = Instance.new("ClickDetector")
		cd.MaxActivationDistance = 60
		cd.Parent = body
		cd.MouseClick:Connect(function(who)
			if who == st.player then
				st.onHouseClick(who)
			end
		end)
	end
end

return Build
