--!nocheck
-- Общие настройки игры. Rojo кладёт файл в ReplicatedStorage/Shared.

local Shared = {}

Shared.MAX_LEVEL = 12
Shared.START_COINS = 0
Shared.UPGRADE_COSTS = {
	[1] = 50, [2] = 150, [3] = 400, [4] = 1000, [5] = 2500, [6] = 6000,
	[7] = 15000, [8] = 35000, [9] = 80000, [10] = 200000, [11] = 500000,
}

function Shared.clickPower(level)
	return 1 + (level - 1) * 2
end

function Shared.incomePerSecond(level)
	return (level - 1) * 2
end

return Shared
