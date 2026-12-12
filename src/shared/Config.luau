--!nocheck
-- Shared settings for the game. Used by the server and the client.

local Config = {}

Config.MAX_LEVEL = 50
Config.MAX_COINS = 1e30

-- Price of the next house level (index = current level).
Config.HOUSE_COSTS = {
	50, 180, 640, 2300, 8200, 29000, 105000, 380000, 1350000, 4900000,
	17800000, 64000000, 230000000, 830000000,
}
for level = #Config.HOUSE_COSTS + 1, Config.MAX_LEVEL - 1 do
	local growth = level < 25 and 1.75 or 1.8
	Config.HOUSE_COSTS[level] = math.floor(Config.HOUSE_COSTS[level - 1] * growth)
end

-- Click: crit chance and its multiplier.
Config.CRIT_CHANCE = 0.1
Config.CRIT_MULTIPLIER = 3

-- Rebirth: minimum house level and the bonus of one stud.
Config.REBIRTH_MIN_LEVEL = 10
Config.STUD_BONUS = 0.1

-- Day and night. A full cycle lasts DAY_LENGTH seconds.
-- Clicks are worth more in daylight and less at night.
Config.DAY_LENGTH = 360
Config.DAY_CLICK_MULTIPLIER = 1.5
Config.NIGHT_CLICK_MULTIPLIER = 0.7

-- Movement speed.
Config.WALK_SPEED = 16
Config.SPRINT_SPEED = 30

Config.UPGRADES = {
	{ id = "autoclick", name = "Auto Clicker", hint = "+0.6 clicks per second", cost = 150, growth = 1.7, maxLevel = 12 },
	{ id = "drone", name = "Collector Drone", hint = "+15% income", cost = 400, growth = 1.75, maxLevel = 10 },
	{ id = "butler", name = "Butler", hint = "+12% click power", cost = 900, growth = 1.8, maxLevel = 10 },
	{ id = "gardener", name = "Gardener", hint = "plants a tree in the yard", cost = 2500, growth = 1.9, maxLevel = 6 },
	{ id = "lanterns", name = "Lamp Lighter", hint = "a lamp by the path", cost = 6000, growth = 2, maxLevel = 4 },
	{ id = "fountain", name = "Garden Fountain", hint = "decorates the yard", cost = 15000, growth = 2, maxLevel = 1 },
}

-- Shop goods. Bought with coins and kept after a rebirth.
Config.SHOP = {
	{ id = "dog", name = "Dog", hint = "Follows you around, +20% income", cost = 5000, growth = 1, maxLevel = 1 },
	{ id = "cat", name = "Cat", hint = "Naps on the porch, +20% click power", cost = 9000, growth = 1, maxLevel = 1 },
	{ id = "statue", name = "Statue", hint = "Yard ornament, +12% income", cost = 25000, growth = 2.2, maxLevel = 3 },
	{ id = "flag", name = "House Flag", hint = "Flag on the roof, +10% click power", cost = 40000, growth = 2.5, maxLevel = 2 },
}

function Config.upgradeCost(def, level)
	return math.floor(def.cost * def.growth ^ level)
end

function Config.shopCost(def, level)
	return math.floor(def.cost * def.growth ^ level)
end

function Config.formatNumber(value)
	local number = math.max(0, tonumber(value) or 0)
	if number < 1000000 then
		local rounded = math.floor(number + 0.5)
		local grouped = tostring(rounded):reverse():gsub("(%d%d%d)", "%1 "):reverse()
		return (grouped:gsub("^%s+", ""))
	end

	local suffixes = { "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }
	local suffix = 0
	while number >= 1000 and suffix < #suffixes do
		number /= 1000
		suffix += 1
	end
	if number >= 1000 then
		return string.format("%.2e", tonumber(value) or 0)
	end
	return string.format(number >= 100 and "%.0f%s" or "%.1f%s", number, suffixes[suffix])
end

-- Base click power: a new house level takes about 400 clicks without boosts.
function Config.baseClickPower(level)
	local index = math.clamp(level, 1, #Config.HOUSE_COSTS)
	return math.max(1, math.ceil(Config.HOUSE_COSTS[index] / 400))
end

function Config.studsBonus(studs)
	return 1 + (studs or 0) * Config.STUD_BONUS
end

function Config.clickPower(level, up, shop, studs)
	up = up or {}
	shop = shop or {}
	local mult = 1 + (up.butler or 0) * 0.12
	mult *= 1 + (shop.cat or 0) * 0.2 + (shop.flag or 0) * 0.1
	return Config.baseClickPower(level) * mult * Config.studsBonus(studs)
end

function Config.incomePerSecond(level, up, shop, studs, clickPowerValue)
	up = up or {}
	shop = shop or {}
	local droneMult = 1 + (up.drone or 0) * 0.15
	local shopMult = 1 + (shop.dog or 0) * 0.2 + (shop.statue or 0) * 0.12
	local passive = (level - 1) * clickPowerValue * 0.02
	local auto = (up.autoclick or 0) * clickPowerValue * 0.6
	return (passive + auto) * droneMult * shopMult * Config.studsBonus(studs)
end

-- How many studs a rebirth would give right now.
function Config.studsFor(level, upgradeSum)
	local above = math.max(0, level - Config.REBIRTH_MIN_LEVEL + 1)
	return math.floor(above * (1 + (upgradeSum or 0) * 0.12))
end

-- 0 at night, 1 in full daylight, smooth between 5-7 and 19-21.
function Config.daylight(clockTime)
	local ct = clockTime % 24
	if ct >= 7 and ct <= 19 then
		return 1
	end
	if ct <= 5 or ct >= 21 then
		return 0
	end
	if ct < 7 then
		return (ct - 5) / 2
	end
	return (21 - ct) / 2
end

function Config.clickMultiplier(clockTime)
	local day = Config.daylight(clockTime)
	return Config.NIGHT_CLICK_MULTIPLIER
		+ (Config.DAY_CLICK_MULTIPLIER - Config.NIGHT_CLICK_MULTIPLIER) * day
end

-- Repeatable quest chains that grow with the player.
Config.QUESTS = {
	{ id = "clicks", name = "Click Practice", hint = "Press the click button", target = 25, targetGrowth = 1.6, reward = 60, rewardGrowth = 1.55 },
	{ id = "upgrade", name = "Housewarming", hint = "Raise the house level", target = 1, targetGrowth = 1.6, reward = 120, rewardGrowth = 1.6 },
	{ id = "buy", name = "Helpers", hint = "Buy upgrades", target = 1, targetGrowth = 1.7, reward = 100, rewardGrowth = 1.55 },
	{ id = "earn", name = "Piggy Bank", hint = "Earn coins", target = 400, targetGrowth = 1.9, reward = 80, rewardGrowth = 1.6 },
	{ id = "talk", name = "Chatter", hint = "Talk to villagers", target = 2, targetGrowth = 1.5, reward = 150, rewardGrowth = 1.6 },
	{ id = "shop", name = "Shopper", hint = "Buy goods in the shop", target = 1, targetGrowth = 2, reward = 200, rewardGrowth = 1.7 },
	{ id = "rebirth", name = "New Life", hint = "Rebirth once", target = 1, targetGrowth = 2, reward = 300, rewardGrowth = 2 },
}

function Config.questTarget(def, stage)
	return math.max(1, math.floor(def.target * def.targetGrowth ^ (stage - 1)))
end

function Config.questReward(def, stage)
	return math.max(1, math.floor(def.reward * def.rewardGrowth ^ (stage - 1)))
end

return Config
