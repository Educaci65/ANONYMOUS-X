-- ANONYMOUS X | DataService (Server)
-- Place as ModuleScript in: ServerScriptService > ANONYMOUSX > DataService

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = require(ReplicatedStorage:WaitForChild("ANONYMOUSX"):WaitForChild("Shared"):WaitForChild("Modules"))
local Config = Modules.Config
local Utilities = Modules.Utilities

local DataService = {}
DataService.__index = DataService

local dataStore = DataStoreService:GetDataStore(Config.DataStore.Name)
local playerCache = {} -- [userId] = data
local saving = {} -- prevent concurrent saves

local DEFAULT_DATA = {
	Balance = Config.Economy.StartingBalance,
	TotalEarned = 0,
	TotalSpent = 0,
	Operations = 0,
	Devices = {},          -- Device flipping records
	DeviceHistory = {},    -- Sales history
	Buyers = {},           -- Registered buyers
	ChristmasBoxes = {},   -- Registered boxes
	ChristmasOpenings = {},
	RewardsObtained = {},
	TeleportHistory = {},
	TeleportFavorites = {},
	ShopTransactions = {},
	Inventory = {},
	Statistics = {
		BoxesRegistered = 0,
		RewardsObtained = 0,
		Teleports = 0,
	},
	LastSave = 0,
}

function DataService.new()
	local self = setmetatable({}, DataService)
	return self
end

function DataService:GetKey(userId: number): string
	return Config.DataStore.KeyPrefix .. tostring(userId)
end

function DataService:Load(player: Player)
	local userId = player.UserId
	if playerCache[userId] then
		return playerCache[userId]
	end

	local key = self:GetKey(userId)
	local success, data = pcall(function()
		return dataStore:GetAsync(key)
	end)

	if success and data then
		-- Merge with defaults to support future fields
		for k, v in pairs(DEFAULT_DATA) do
			if data[k] == nil then
				data[k] = Utilities.DeepCopy(v)
			end
		end
		playerCache[userId] = data
	else
		if not success then
			warn("[DataService] Load failed for", userId, data)
		end
		playerCache[userId] = Utilities.DeepCopy(DEFAULT_DATA)
	end

	playerCache[userId].LastSave = Utilities.Now()
	return playerCache[userId]
end

function DataService:Get(player: Player)
	return playerCache[player.UserId] or self:Load(player)
end

function DataService:Save(player: Player)
	local userId = player.UserId
	if saving[userId] then return false end
	local data = playerCache[userId]
	if not data then return false end

	saving[userId] = true
	data.LastSave = Utilities.Now()

	local key = self:GetKey(userId)
	local success, err = pcall(function()
		dataStore:UpdateAsync(key, function(old)
			return data
		end)
	end)

	saving[userId] = nil

	if not success then
		warn("[DataService] Save failed for", userId, err)
		return false
	end
	return true
end

function DataService:Update(player: Player, updater: (data: any) -> ())
	local data = self:Get(player)
	updater(data)
	-- Auto save is handled by interval or on leave
end

function DataService:AddBalance(player: Player, amount: number)
	if not Utilities.IsValidNumber(amount) then return false end
	local data = self:Get(player)
	data.Balance += amount
	if amount > 0 then
		data.TotalEarned += amount
	else
		data.TotalSpent += math.abs(amount)
	end
	data.Operations += 1
	return true
end

function DataService:CanAfford(player: Player, cost: number): boolean
	local data = self:Get(player)
	return data.Balance >= cost
end

function DataService:OnPlayerRemoving(player: Player)
	self:Save(player)
	playerCache[player.UserId] = nil
	saving[player.UserId] = nil
end

return DataService
