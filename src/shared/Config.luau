--!nocheck
-- Общие настройки игры: используются сервером и интерфейсом.

local Config = {}

Config.MAX_LEVEL = 15

-- Цена следующего уровня дома (индекс = текущий уровень дома).
Config.HOUSE_COSTS = {
	50, 180, 640, 2300, 8200, 29000, 105000, 380000, 1350000, 4900000,
	17800000, 64000000, 230000000, 830000000,
}

-- Клик: шанс крита и его множитель.
Config.CRIT_CHANCE = 0.1
Config.CRIT_MULTIPLIER = 3

-- Перерождение: с какого уровня доступно и сколько даёт стадов.
Config.REBIRTH_MIN_LEVEL = 10
Config.STUD_BONUS = 0.1

-- Ветка улучшений (панель «Улучшения»)
Config.UPGRADES = {
	{ id = "autoclick", name = "Автокликер", hint = "+0.6 клика в секунду", cost = 150, growth = 1.7, maxLevel = 12 },
	{ id = "drone", name = "Дрон-сборщик", hint = "+15% к доходу", cost = 400, growth = 1.75, maxLevel = 10 },
	{ id = "butler", name = "Дворецкий", hint = "+12% к силе клика", cost = 900, growth = 1.8, maxLevel = 10 },
	{ id = "gardener", name = "Садовник", hint = "высаживает дерево", cost = 2500, growth = 1.9, maxLevel = 6 },
	{ id = "lanterns", name = "Фонарщик", hint = "фонарь у дорожки", cost = 6000, growth = 2, maxLevel = 4 },
	{ id = "fountain", name = "Фонтан во дворе", hint = "украшение двора", cost = 15000, growth = 2, maxLevel = 1 },
}

-- Товары магазина (покупаются за монеты, остаются после перерождения)
Config.SHOP = {
	{ id = "dog", name = "Собака", hint = "Бегает за тобой, +20% к доходу", cost = 5000, growth = 1, maxLevel = 1 },
	{ id = "cat", name = "Кот", hint = "Спит на крыльце, +20% к клику", cost = 9000, growth = 1, maxLevel = 1 },
	{ id = "statue", name = "Статуя", hint = "Стоит во дворе, +12% к доходу", cost = 25000, growth = 2.2, maxLevel = 3 },
	{ id = "flag", name = "Флаг дома", hint = "Флаг на крыше, +10% к клику", cost = 40000, growth = 2.5, maxLevel = 2 },
}

function Config.upgradeCost(def, level)
	return math.floor(def.cost * def.growth ^ level)
end

function Config.shopCost(def, level)
	return math.floor(def.cost * def.growth ^ level)
end

-- Базовая сила клика: примерно за 120 кликов копится на следующий уровень.
function Config.baseClickPower(level)
	local index = math.clamp(level, 1, #Config.HOUSE_COSTS)
	return math.max(1, math.ceil(Config.HOUSE_COSTS[index] / 120))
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

-- Сколько стадов дадут за перерождение прямо сейчас.
function Config.studsFor(level, upgradeSum)
	local above = math.max(0, level - Config.REBIRTH_MIN_LEVEL + 1)
	return math.floor(above * (1 + (upgradeSum or 0) * 0.12))
end

-- Серии заданий продолжаются по мере развития игрока.
Config.QUESTS = {
	{ id = "clicks", name = "Практика клика", hint = "Нажимай кнопку клика", target = 25, targetGrowth = 1.6, reward = 60, rewardGrowth = 1.55 },
	{ id = "upgrade", name = "Новоселье", hint = "Поднимай уровень дома", target = 1, targetGrowth = 1.6, reward = 120, rewardGrowth = 1.6 },
	{ id = "buy", name = "Помощники", hint = "Покупай улучшения", target = 1, targetGrowth = 1.7, reward = 100, rewardGrowth = 1.55 },
	{ id = "earn", name = "Копилка", hint = "Зарабатывай монеты", target = 400, targetGrowth = 1.9, reward = 80, rewardGrowth = 1.6 },
	{ id = "talk", name = "Разговоры", hint = "Говори с жителями", target = 2, targetGrowth = 1.5, reward = 150, rewardGrowth = 1.6 },
	{ id = "shop", name = "Покупатель", hint = "Покупай в магазине", target = 1, targetGrowth = 2, reward = 200, rewardGrowth = 1.7 },
	{ id = "rebirth", name = "Новая жизнь", hint = "Перерождайся", target = 1, targetGrowth = 2, reward = 300, rewardGrowth = 2 },
}

function Config.questTarget(def, stage)
	return math.max(1, math.floor(def.target * def.targetGrowth ^ (stage - 1)))
end

function Config.questReward(def, stage)
	return math.max(1, math.floor(def.reward * def.rewardGrowth ^ (stage - 1)))
end

return Config
