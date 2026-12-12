--!nocheck
-- Общие настройки игры: используются сервером и интерфейсом.

local Config = {}

Config.MAX_LEVEL = 12
Config.HOUSE_COSTS = { 50, 150, 400, 1000, 2500, 6000, 15000, 35000, 80000, 200000, 500000 }

-- Клик: шанс крита и его множитель.
Config.CRIT_CHANCE = 0.1
Config.CRIT_MULTIPLIER = 3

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

-- Серии заданий продолжаются по мере развития игрока.
Config.QUESTS = {
	{ id = "clicks", name = "Практика клика", hint = "Нажми кнопку клика", target = 15, targetGrowth = 1.55, reward = 40, rewardGrowth = 1.5 },
	{ id = "upgrade", name = "Новоселье", hint = "Улучши уровень дома", target = 1, targetGrowth = 1.5, reward = 80, rewardGrowth = 1.55 },
	{ id = "buy", name = "Помощники", hint = "Купи улучшение дома", target = 1, targetGrowth = 1.6, reward = 60, rewardGrowth = 1.5 },
	{ id = "earn", name = "Копилка", hint = "Заработай монеты любым способом", target = 250, targetGrowth = 1.7, reward = 50, rewardGrowth = 1.55 },
}

function Config.questTarget(def, stage)
	return math.max(1, math.floor(def.target * def.targetGrowth ^ (stage - 1)))
end

function Config.questReward(def, stage)
	return math.max(1, math.floor(def.reward * def.rewardGrowth ^ (stage - 1)))
end

return Config
