--!nocheck
-- House Clicker server.
-- The world and the house come from the World and Build modules; this script
-- holds the economy, quests, shop, villager chats and rebirths.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Lighting = game:GetService("Lighting")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local World = require(script.Parent:WaitForChild("World"))
local Build = require(script.Parent:WaitForChild("Build"))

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
local shopRemote = ensureRemote("ShopBuy")
local rebirthRemote = ensureRemote("Rebirth")
local talkRemote = ensureRemote("Talk")

---------------------------------------------------------------------
-- Состояние
---------------------------------------------------------------------
local states = {}
local plotIndex = {}
local nextIndex = 0
local clickTimes = {}
local SAVE_INTERVAL = 45
local MAX_OFFLINE_SECONDS = 4 * 60 * 60
local MAX_QUEST_STAGE = 100

local dataStoreOk, dataStore = pcall(function()
	return DataStoreService:GetDataStore("HouseClicker_PlayerData_v2")
end)
if not dataStoreOk then
	warn("House Clicker: DataStore is unavailable: " .. tostring(dataStore))
	dataStore = nil
end

local plotsFolder = workspace:FindFirstChild("HousePlots")
if not plotsFolder then
	plotsFolder = Instance.new("Folder")
	plotsFolder.Name = "HousePlots"
	plotsFolder.Parent = workspace
end

local function plotBase(index)
	return World.plotBase(index)
end

local function getHouse(st)
	local idx = st.index or 0
	World.ensurePlotIndex(idx)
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

---------------------------------------------------------------------
-- Данные игрока
---------------------------------------------------------------------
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

	local shop = {}
	local savedShop = type(raw.shop) == "table" and raw.shop or {}
	for _, def in ipairs(Config.SHOP) do
		shop[def.id] = math.clamp(math.floor(safeNumber(savedShop[def.id], 0)), 0, def.maxLevel)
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

	return {
		coins = math.clamp(safeNumber(raw.coins, 0), 0, Config.MAX_COINS),
		level = math.clamp(math.floor(safeNumber(raw.level, 1)), 1, Config.MAX_LEVEL),
		up = up,
		shop = shop,
		quests = quests,
		studs = math.max(0, math.floor(safeNumber(raw.studs, 0))),
		rebirths = math.max(0, math.floor(safeNumber(raw.rebirths, 0))),
		conversed = type(raw.conversed) == "table" and raw.conversed or {},
		moneyTried = type(raw.moneyTried) == "table" and raw.moneyTried or {},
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
		warn("House Clicker: could not load data for " .. player.UserId .. ": " .. tostring(result))
		if attempt < 3 then
			task.wait(attempt)
		end
	end
	return normalizeData(nil), false
end

---------------------------------------------------------------------
-- Экономика
---------------------------------------------------------------------
local function findUpgrade(id)
	for _, def in ipairs(Config.UPGRADES) do
		if def.id == id then
			return def
		end
	end
end

local function findShop(id)
	for _, def in ipairs(Config.SHOP) do
		if def.id == id then
			return def
		end
	end
end

local function findQuest(id)
	for _, def in ipairs(Config.QUESTS) do
		if def.id == id then
			return def
		end
	end
end

local function upgradeSum(st)
	local sum = 0
	for _, level in pairs(st.up or {}) do
		sum += level
	end
	return sum
end

local function clickPowerOf(st)
	return Config.clickPower(st.level, st.up, st.shop, st.studs)
end

local function incomeOf(st)
	return Config.incomePerSecond(st.level, st.up, st.shop, st.studs, clickPowerOf(st))
end

local function advanceQuest(st, id, amount)
	if amount <= 0 then
		return
	end
	local quest = st.quests[id]
	local def = findQuest(id)
	if not quest or not def then
		return
	end
	local target = Config.questTarget(def, quest.stage)
	quest.progress = math.min(target, quest.progress + amount)
end

local function awardCoins(st, amount, isClick)
	if amount <= 0 then
		return
	end
	st.coins = math.min(st.coins + amount, Config.MAX_COINS)
	advanceQuest(st, "earn", amount)
	if isClick then
		advanceQuest(st, "clicks", 1)
	end
end

local function rebuild(st)
	local house, base = getHouse(st)
	Build.house(house, st, base)
end

---------------------------------------------------------------------
-- Отправка состояния клиенту
---------------------------------------------------------------------
local sendState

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
	local cp = clickPowerOf(st)
	stateRemote:FireClient(player, {
		coins = st.coins,
		level = st.level,
		nextCost = Config.HOUSE_COSTS[st.level],
		maxLevel = Config.MAX_LEVEL,
		clickPower = cp,
		income = incomeOf(st),
		up = st.up,
		shop = st.shop,
		studs = st.studs,
		rebirths = st.rebirths,
		rebirthStuds = Config.studsFor(st.level, upgradeSum(st)),
		rebirthMin = Config.REBIRTH_MIN_LEVEL,
		quests = getQuestSnapshot(st),
		clockTime = Lighting.ClockTime,
		daylight = Config.daylight(Lighting.ClockTime),
		dayMultiplier = Config.clickMultiplier(Lighting.ClockTime),
	})
end

---------------------------------------------------------------------
-- Клик
---------------------------------------------------------------------
local handleClick
handleClick = function(player)
	local st = states[player]
	if not st then
		return
	end
	local now = os.clock()
	if now - (clickTimes[player] or 0) < 0.05 then
		return
	end
	clickTimes[player] = now

	local amount = clickPowerOf(st) * Config.clickMultiplier(Lighting.ClockTime)
	local crit = math.random() < Config.CRIT_CHANCE
	if crit then
		amount *= Config.CRIT_MULTIPLIER
	end
	awardCoins(st, amount, true)
	clickFxRemote:FireClient(player, amount, crit)
	sendState(player)
end

---------------------------------------------------------------------
-- Сохранение
---------------------------------------------------------------------
local function savePlayer(player)
	local st = states[player]
	if not st or not st.canSave or st.saving or not dataStore then
		return false
	end
	st.saving = true

	local up, shop, quests, conversed, moneyTried = {}, {}, {}, {}, {}
	for id, level in pairs(st.up) do
		up[id] = level
	end
	for id, level in pairs(st.shop) do
		shop[id] = level
	end
	for id, quest in pairs(st.quests) do
		quests[id] = { stage = quest.stage, progress = quest.progress }
	end
	for id, value in pairs(st.conversed) do
		conversed[id] = value
	end
	for id, value in pairs(st.moneyTried) do
		moneyTried[id] = value
	end

	local snapshot = {
		version = 3,
		coins = st.coins,
		level = st.level,
		up = up,
		shop = shop,
		quests = quests,
		studs = st.studs,
		rebirths = st.rebirths,
		conversed = conversed,
		moneyTried = moneyTried,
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
		warn("House Clicker: could not save data for " .. player.UserId .. ": " .. tostring(err))
	end
	return ok
end

---------------------------------------------------------------------
-- Вход игрока
---------------------------------------------------------------------
local function placeCharacter(st, character)
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if hrp then
		hrp.CFrame = World.SPAWN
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
		shop = saved.shop,
		quests = saved.quests,
		studs = saved.studs,
		rebirths = saved.rebirths,
		conversed = saved.conversed,
		moneyTried = saved.moneyTried,
		player = player,
		canSave = canSave,
		onHouseClick = handleClick,
	}
	states[player] = st

	rebuild(st)

	local offlineSeconds = math.clamp(os.time() - saved.savedAt, 0, MAX_OFFLINE_SECONDS)
	local offlineCoins = math.floor(incomeOf(st) * offlineSeconds)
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
		popupRemote:FireClient(player, "Saving is off: publish the game and enable API Services")
	elseif offlineCoins > 0 then
		popupRemote:FireClient(player, "While you were away: +" .. Config.formatNumber(offlineCoins) .. " coins")
	end
end

---------------------------------------------------------------------
-- Мир
---------------------------------------------------------------------
local worldOk, worldErr = pcall(World.build)
if not worldOk then
	warn("House Clicker: could not build the world: " .. tostring(worldErr))
end

---------------------------------------------------------------------
-- Обработчики событий
---------------------------------------------------------------------
Players.PlayerAdded:Connect(function(player)
	task.spawn(setupPlayer, player)
end)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayer, p)
end

clickRemote.OnServerEvent:Connect(handleClick)

readyRemote.OnServerEvent:Connect(function(player)
	if states[player] then
		sendState(player)
	end
end)

upgradeRemote.OnServerEvent:Connect(function(player)
	local st = states[player]
	if not st then
		return
	end

	local cost = Config.HOUSE_COSTS[st.level]
	if not cost then
		popupRemote:FireClient(player, "The house is fully upgraded")
		return
	end
	if st.coins < cost then
		popupRemote:FireClient(player, "You need " .. Config.formatNumber(cost) .. " coins")
		return
	end

	st.coins -= cost
	st.level += 1
	advanceQuest(st, "upgrade", 1)
	rebuild(st)
	sendState(player)
	popupRemote:FireClient(player, "House upgraded: level " .. st.level)
end)

buyRemote.OnServerEvent:Connect(function(player, id)
	local st = states[player]
	local def = type(id) == "string" and findUpgrade(id) or nil
	if not st or not def then
		return
	end

	local level = st.up[id] or 0
	if level >= def.maxLevel then
		popupRemote:FireClient(player, "Already maxed out")
		return
	end

	local cost = Config.upgradeCost(def, level)
	if st.coins < cost then
		popupRemote:FireClient(player, "You need " .. Config.formatNumber(cost) .. " coins")
		return
	end

	st.coins -= cost
	st.up[id] = level + 1
	advanceQuest(st, "buy", 1)
	rebuild(st)
	sendState(player)
	popupRemote:FireClient(player, def.name .. ": " .. (level + 1))
end)

shopRemote.OnServerEvent:Connect(function(player, id)
	local st = states[player]
	local def = type(id) == "string" and findShop(id) or nil
	if not st or not def then
		return
	end

	local level = st.shop[id] or 0
	if level >= def.maxLevel then
		popupRemote:FireClient(player, "Already bought")
		return
	end

	local cost = Config.shopCost(def, level)
	if st.coins < cost then
		popupRemote:FireClient(player, "You need " .. Config.formatNumber(cost) .. " coins")
		return
	end

	st.coins -= cost
	st.shop[id] = level + 1
	advanceQuest(st, "shop", 1)
	rebuild(st)
	sendState(player)
	popupRemote:FireClient(player, "Bought: " .. def.name)
end)

rebirthRemote.OnServerEvent:Connect(function(player)
	local st = states[player]
	if not st then
		return
	end
	if st.level < Config.REBIRTH_MIN_LEVEL then
		popupRemote:FireClient(player, "Rebirth unlocks at house level " .. Config.REBIRTH_MIN_LEVEL)
		return
	end

	local gained = Config.studsFor(st.level, upgradeSum(st))
	if gained <= 0 then
		popupRemote:FireClient(player, "Nothing to rebirth for yet")
		return
	end

	st.studs += gained
	st.rebirths += 1
	st.level = 1
	st.coins = 0
	for id in pairs(st.up) do
		st.up[id] = 0
	end
	for _, quest in pairs(st.quests) do
		quest.progress = 0
	end
	advanceQuest(st, "rebirth", 1)

	rebuild(st)
	sendState(player)
	popupRemote:FireClient(player, "Reborn! +" .. Config.formatNumber(gained) .. " studs")
end)

questClaimRemote.OnServerEvent:Connect(function(player, id)
	local st = states[player]
	local def = type(id) == "string" and findQuest(id) or nil
	if not st or not def then
		return
	end

	local quest = st.quests[def.id]
	local target = Config.questTarget(def, quest.stage)
	if quest.progress < target then
		return
	end

	local reward = Config.questReward(def, quest.stage)
	st.coins = math.min(st.coins + reward, Config.MAX_COINS)
	advanceQuest(st, "earn", reward)
	quest.stage = math.min(quest.stage + 1, MAX_QUEST_STAGE)
	quest.progress = 0
	sendState(player)
	popupRemote:FireClient(player, "Quest complete: +" .. Config.formatNumber(reward) .. " coins")
end)

-- Villager dialogue is server-authoritative; each name counts once for the talk quest,
-- and each villager gives one persisted money attempt per player.
local MONEY_OFFERS = {
	[33] = 0.75,
	[44] = 0.50,
	[55] = 0.09,
}
local TALK_DISTANCE = 14
local TALK_TIMEOUT = 45

local function findVillager(npcId)
	local village = workspace:FindFirstChild("Village")
	if not village then
		return nil
	end
	for _, model in ipairs(village:GetChildren()) do
		if model:IsA("Model") and model:GetAttribute("NpcId") == npcId then
			return model
		end
	end
	return nil
end

local function playerNearVillager(player, model)
	local character = player.Character
	local playerRoot = character and character:FindFirstChild("HumanoidRootPart")
	local npcRoot = model and model:FindFirstChild("HumanoidRootPart")
	return playerRoot ~= nil and npcRoot ~= nil
		and (playerRoot.Position - npcRoot.Position).Magnitude <= TALK_DISTANCE
end

ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	if prompt.Name ~= "TalkPrompt" then
		return
	end
	local st = states[player]
	local model = prompt.Parent and prompt.Parent.Parent
	local npcId = model and model:GetAttribute("NpcId")
	if not st or not model or not npcId or not playerNearVillager(player, model) then
		return
	end

	st.activeTalkNpc = npcId
	st.activeTalkExpires = os.clock() + TALK_TIMEOUT
	talkRemote:FireClient(player, "Open", npcId, model:GetAttribute("VillagerName") or "Villager",
		not st.moneyTried[npcId])
end)

talkRemote.OnServerEvent:Connect(function(player, action, npcId, amount)
	local st = states[player]
	if not st or type(action) ~= "string" or type(npcId) ~= "string" then
		return
	end
	if action == "Close" then
		if st.activeTalkNpc == npcId then
			st.activeTalkNpc = nil
			st.activeTalkExpires = nil
		end
		return
	end
	if st.activeTalkNpc ~= npcId or os.clock() > (st.activeTalkExpires or 0) then
		return
	end

	local model = findVillager(npcId)
	if not model or not playerNearVillager(player, model) then
		st.activeTalkNpc = nil
		st.activeTalkExpires = nil
		return
	end
	st.activeTalkExpires = os.clock() + TALK_TIMEOUT
	local name = model:GetAttribute("VillagerName") or "Villager"

	if action == "Name" then
		if not st.conversed[npcId] then
			st.conversed[npcId] = true
			advanceQuest(st, "talk", 1)
			sendState(player)
		end
		talkRemote:FireClient(player, "Reply", "My name is " .. name .. ".", not st.moneyTried[npcId])
		return
	end

	if action == "Money" then
		local odds = MONEY_OFFERS[amount]
		if not odds then
			return
		end
		if st.moneyTried[npcId] then
			talkRemote:FireClient(player, "Reply", "I have already answered your request.", false)
			return
		end
		st.moneyTried[npcId] = true
		local success = math.random() < odds
		if success then
			awardCoins(st, amount, false)
			sendState(player)
			talkRemote:FireClient(player, "Reply", "You received " .. amount .. " coins!", false)
		else
			talkRemote:FireClient(player, "Reply", "Sorry, I can't spare that today.", false)
		end
	end
end)

---------------------------------------------------------------------
-- Циклы: доход и автосохранение
---------------------------------------------------------------------
task.spawn(function()
	while true do
		task.wait(1)
		for player, st in pairs(states) do
			local inc = incomeOf(st)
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
