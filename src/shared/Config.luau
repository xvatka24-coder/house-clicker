--!nocheck
-- Общие настройки игры: используются сервером и интерфейсом.

local Config = {}

Config.MAX_LEVEL = 12
Config.HOUSE_COSTS = { 50, 150, 400, 1000, 2500, 6000, 15000, 35000, 80000, 200000, 500000 }

-- Ветка улучшений (дерево прокачки)
Config.UPGRADES = {
	{ id = "autoclick", name = "Автокликер", hint = "+1 автоклик в секунду", cost = 120, growth = 1.55, maxLevel = 10 },
	{ id = "drone", name = "Дрон-сборщик", hint = "+20% к доходу", cost = 300, growth = 1.6, maxLevel = 10 },
	{ id = "butler", name = "Дворецкий", hint = "+10% к силе клика", cost = 800, growth = 1.65, maxLevel = 10 },
	{ id = "gardener", name = "Садовник", hint = "высаживает дерево", cost = 1500, growth = 1.75, maxLevel = 6 },
	{ id = "lanterns", name = "Фонарщик", hint = "фонарь у дорожки", cost = 3000, growth = 1.85, maxLevel = 4 },
	{ id = "fountain", name = "Фонтан во дворе", hint = "украшение двора", cost = 8000, growth = 2, maxLevel = 1 },
}

function Config.upgradeCost(def, level)
	return math.floor(def.cost * def.growth ^ level)
end

function Config.clickPower(houseLevel, butlerLevel)
	local base = 1 + (houseLevel - 1) * 2
	return base * (1 + butlerLevel * 0.1)
end

function Config.idleIncome(houseLevel, droneLevel, autoclickLevel, clickPowerValue)
	local droneMult = 1 + droneLevel * 0.2
	return (houseLevel - 1) * 2 * droneMult + autoclickLevel * clickPowerValue * droneMult
end

return Config
