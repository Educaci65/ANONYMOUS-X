--[[
	ANONYMOUS X - Main.server.lua
	Place as a Script inside ServerScriptService.ANONYMOUSX
	Creates remotes, services and handles all server logic.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- === Bootstrap folders ===
local root = ReplicatedStorage:FindFirstChild("ANONYMOUSX")
if not root then
	root = Instance.new("Folder")
	root.Name = "ANONYMOUSX"
	root.Parent = ReplicatedStorage
end

local remotesFolder = root:FindFirstChild("Remotes")
if not remotesFolder then
	remotesFolder = Instance.new("Folder")
	remotesFolder.Name = "Remotes"
	remotesFolder.Parent = root
end

local function getOrCreateRemote(name: string, className: string)
	local existing = remotesFolder:FindFirstChild(name)
	if existing then return existing end
	local r = Instance.new(className)
	r.Name = name
	r.Parent = remotesFolder
	return r
end

local RF_GetData = getOrCreateRemote("GetData", "RemoteFunction")
local RF_Purchase = getOrCreateRemote("Purchase", "RemoteFunction")
local RF_Teleport = getOrCreateRemote("Teleport", "RemoteFunction")
local RF_RegisterDevice = getOrCreateRemote("RegisterDevice", "RemoteFunction")
local RF_SellDevice = getOrCreateRemote("SellDevice", "RemoteFunction")
local RF_RegisterBox = getOrCreateRemote("RegisterBox", "RemoteFunction")
local RF_RegisterOpening = getOrCreateRemote("RegisterOpening", "RemoteFunction")
local RF_GetCatalog = getOrCreateRemote("GetCatalog", "RemoteFunction")
local RF_GetDestinations = getOrCreateRemote("GetDestinations", "RemoteFunction")
local RF_AddFavorite = getOrCreateRemote("AddFavorite", "RemoteFunction")
local RF_GetStats = getOrCreateRemote("GetStats", "RemoteFunction")
local RE_Notify = getOrCreateRemote("Notify", "RemoteEvent")

-- DataStore
local DataStoreService = game:GetService("DataStoreService")
local store = DataStoreService:GetDataStore("AnonymousX_PlayerData_v1")
local playerData = {}
local saving = {}

local DEFAULT = {
	Balance = 5000,
	TotalEarned = 0,
	TotalSpent = 0,
	Operations = 0,
	Devices = {},
	DeviceHistory = {},
	Boxes = {},
	Openings = {},
	TeleportHistory = {},
	Favorites = {},
	ShopTransactions = {},
	Stats = { BoxesRegistered = 0, RewardsObtained = 0 },
}

local function loadPlayer(player)
	local key = "Player_" .. player.UserId
	local ok, data = pcall(function() return store:GetAsync(key) end)
	if ok and data then
		for k, v in pairs(DEFAULT) do
			if data[k] == nil then data[k] = (type(v) == "table" and {} or v) end
		end
		playerData[player.UserId] = data
	else
		local d = {}
		for k, v in pairs(DEFAULT) do
			d[k] = type(v) == "table" and {} or v
		end
		playerData[player.UserId] = d
	end
	return playerData[player.UserId]
end

local function savePlayer(player)
	if saving[player.UserId] then return end
	saving[player.UserId] = true
	local data = playerData[player.UserId]
	if data then
		pcall(function()
			store:UpdateAsync("Player_" .. player.UserId, function() return data end)
		end)
	end
	saving[player.UserId] = nil
end

local function getData(player)
	return playerData[player.UserId] or loadPlayer(player)
end

-- EDIT THESE FOR YOUR EXPERIENCE
local SHOP_CATALOG = {
	["item_1"] = { Name = "Basic Pack", Price = 150, Stock = 50, Category = "Packs" },
	["item_2"] = { Name = "Premium Key", Price = 800, Stock = 20, Category = "Keys" },
	["item_3"] = { Name = "Speed Boost", Price = 300, Stock = 100, Category = "Boosts" },
	["item_4"] = { Name = "Mystery Box", Price = 500, Stock = 30, Category = "Boxes" },
}

local DESTINATIONS = {
	["spawn"] = { Name = "Spawn", Type = "CFrame", Value = CFrame.new(0, 10, 0), Description = "Main spawn point", RequireConfirm = false },
	["shop"]  = { Name = "Shop Area", Type = "CFrame", Value = CFrame.new(50, 10, 0), Description = "Shop zone", RequireConfirm = true },
	["event"] = { Name = "Event Plaza", Type = "CFrame", Value = CFrame.new(-40, 10, 30), Description = "Christmas event area", RequireConfirm = true },
}

local cooldowns = {}
local function checkRate(player, action, limit)
	local key = player.UserId .. "_" .. action
	local now = os.clock()
	if cooldowns[key] and (now - cooldowns[key]) < limit then
		return false
	end
	cooldowns[key] = now
	return true
end

RF_GetData.OnServerInvoke = function(player)
	return getData(player)
end

RF_GetStats.OnServerInvoke = function(player)
	local d = getData(player)
	return {
		Balance = d.Balance or 0,
		TotalEarned = d.TotalEarned or 0,
		TotalSpent = d.TotalSpent or 0,
		NetProfit = (d.TotalEarned or 0) - (d.TotalSpent or 0),
		Operations = d.Operations or 0,
		BoxesRegistered = (d.Stats and d.Stats.BoxesRegistered) or 0,
		RewardsObtained = (d.Stats and d.Stats.RewardsObtained) or 0,
		Devices = #(d.Devices or {}),
		Openings = #(d.Openings or {}),
	}
end

RF_GetCatalog.OnServerInvoke = function(player)
	local list = {}
	for id, item in pairs(SHOP_CATALOG) do
		table.insert(list, {
			Id = id,
			Name = item.Name,
			Price = item.Price,
			Stock = item.Stock,
			Category = item.Category,
		})
	end
	return list
end

RF_GetDestinations.OnServerInvoke = function(player)
	local list = {}
	for id, dest in pairs(DESTINATIONS) do
		table.insert(list, {
			Id = id,
			Name = dest.Name,
			Type = dest.Type,
			Description = dest.Description or "",
			RequireConfirm = dest.RequireConfirm,
		})
	end
	return list
end

RF_Purchase.OnServerInvoke = function(player, itemId)
	if typeof(itemId) ~= "string" then return false, "Invalid item" end
	if not checkRate(player, "purchase", 0.8) then return false, "Rate limited" end

	local item = SHOP_CATALOG[itemId]
	if not item then return false, "Item not found" end
	if item.Stock ~= nil and item.Stock <= 0 then return false, "Out of stock" end

	local d = getData(player)
	if (d.Balance or 0) < item.Price then return false, "Insufficient balance" end

	d.Balance -= item.Price
	d.TotalSpent = (d.TotalSpent or 0) + item.Price
	d.Operations = (d.Operations or 0) + 1
	if item.Stock then item.Stock -= 1 end

	d.ShopTransactions = d.ShopTransactions or {}
	table.insert(d.ShopTransactions, {
		ItemId = itemId,
		Name = item.Name,
		Price = item.Price,
		Timestamp = os.time(),
	})
	while #d.ShopTransactions > 80 do table.remove(d.ShopTransactions, 1) end

	return true, "Purchased " .. item.Name
end

RF_Teleport.OnServerInvoke = function(player, destinationId, confirmed)
	if typeof(destinationId) ~= "string" then return false, "Invalid destination" end
	if not checkRate(player, "teleport", 1.5) then return false, "Cooldown" end

	local dest = DESTINATIONS[destinationId]
	if not dest then return false, "Destination not authorized" end
	if dest.RequireConfirm and not confirmed then return false, "Confirmation required" end

	local char = player.Character
	if not char then return false, "No character" end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return false, "No HumanoidRootPart" end

	local ok, err = pcall(function()
		if dest.Type == "CFrame" then
			hrp.CFrame = dest.Value
		elseif dest.Type == "Position" then
			hrp.CFrame = CFrame.new(dest.Value)
		elseif dest.Type == "PlaceId" then
			game:GetService("TeleportService"):Teleport(dest.Value, player)
		end
	end)
	if not ok then return false, tostring(err) end

	local d = getData(player)
	d.TeleportHistory = d.TeleportHistory or {}
	table.insert(d.TeleportHistory, { Id = destinationId, Name = dest.Name, Timestamp = os.time() })
	while #d.TeleportHistory > 40 do table.remove(d.TeleportHistory, 1) end

	return true, "Teleported to " .. dest.Name
end

RF_AddFavorite.OnServerInvoke = function(player, destinationId)
	if not DESTINATIONS[destinationId] then return false, "Invalid" end
	local d = getData(player)
	d.Favorites = d.Favorites or {}
	for _, id in ipairs(d.Favorites) do
		if id == destinationId then return true, "Already favorite" end
	end
	table.insert(d.Favorites, destinationId)
	while #d.Favorites > 15 do table.remove(d.Favorites, 1) end
	return true, "Added to favorites"
end

RF_RegisterDevice.OnServerInvoke = function(player, deviceData)
	if typeof(deviceData) ~= "table" then return false, "Invalid data" end
	if not checkRate(player, "device", 0.4) then return false, "Rate limited" end

	local name = tostring(deviceData.Name or "Unknown"):sub(1, 40)
	local cost = tonumber(deviceData.Cost) or 0
	local sellPrice = tonumber(deviceData.SellPrice) or 0
	local qty = math.max(1, math.floor(tonumber(deviceData.Quantity) or 1))
	local buyer = tostring(deviceData.Buyer or ""):sub(1, 30)

	if cost < 0 or sellPrice < 0 then return false, "Negative values not allowed" end

	local profit = (sellPrice - cost) * qty
	local margin = cost > 0 and ((sellPrice - cost) / cost * 100) or 0

	local entry = {
		Id = "dev_" .. os.time() .. "_" .. math.random(1000, 9999),
		Name = name,
		Cost = cost,
		SellPrice = sellPrice,
		Quantity = qty,
		Profit = profit,
		Margin = margin,
		Buyer = buyer,
		Status = "InStock",
		Timestamp = os.time(),
	}

	local d = getData(player)
	d.Devices = d.Devices or {}
	table.insert(d.Devices, entry)
	while #d.Devices > 200 do table.remove(d.Devices, 1) end
	d.Operations = (d.Operations or 0) + 1
	return true, entry
end

RF_SellDevice.OnServerInvoke = function(player, deviceId)
	if typeof(deviceId) ~= "string" then return false, "Invalid id" end
	if not checkRate(player, "device", 0.4) then return false, "Rate limited" end

	local d = getData(player)
	d.Devices = d.Devices or {}
	for i, dev in ipairs(d.Devices) do
		if dev.Id == deviceId and dev.Status == "InStock" then
			dev.Status = "Sold"
			dev.SoldAt = os.time()

			d.Balance = (d.Balance or 0) + (dev.Profit or 0)
			d.TotalEarned = (d.TotalEarned or 0) + (dev.Profit or 0)
			d.Operations = (d.Operations or 0) + 1

			d.DeviceHistory = d.DeviceHistory or {}
			table.insert(d.DeviceHistory, dev)
			while #d.DeviceHistory > 100 do table.remove(d.DeviceHistory, 1) end

			table.remove(d.Devices, i)
			return true, "Sold. Profit: " .. tostring(dev.Profit)
		end
	end
	return false, "Device not found or already sold"
end

RF_RegisterBox.OnServerInvoke = function(player, boxData)
	if typeof(boxData) ~= "table" then return false, "Invalid data" end
	if not checkRate(player, "box", 0.4) then return false, "Rate limited" end

	local name = tostring(boxData.Name or "Box"):sub(1, 40)
	local location = tostring(boxData.Location or "Unknown"):sub(1, 60)

	local entry = {
		Id = "box_" .. os.time() .. "_" .. math.random(1000, 9999),
		Name = name,
		Location = location,
		Timestamp = os.time(),
	}

	local d = getData(player)
	d.Boxes = d.Boxes or {}
	table.insert(d.Boxes, entry)
	while #d.Boxes > 150 do table.remove(d.Boxes, 1) end
	d.Stats = d.Stats or {}
	d.Stats.BoxesRegistered = (d.Stats.BoxesRegistered or 0) + 1
	d.Operations = (d.Operations or 0) + 1

	return true, entry
end

RF_RegisterOpening.OnServerInvoke = function(player, openingData)
	if typeof(openingData) ~= "table" then return false, "Invalid data" end
	if not checkRate(player, "box", 0.4) then return false, "Rate limited" end

	local boxName = tostring(openingData.BoxName or "Box"):sub(1, 40)
	local reward = tostring(openingData.Reward or "Unknown"):sub(1, 50)
	local rarity = tostring(openingData.Rarity or "Common"):sub(1, 20)

	local entry = {
		Id = "open_" .. os.time() .. "_" .. math.random(1000, 9999),
		BoxName = boxName,
		Reward = reward,
		Rarity = rarity,
		Timestamp = os.time(),
	}

	local d = getData(player)
	d.Openings = d.Openings or {}
	table.insert(d.Openings, entry)
	while #d.Openings > 300 do table.remove(d.Openings, 1) end
	d.Stats = d.Stats or {}
	d.Stats.RewardsObtained = (d.Stats.RewardsObtained or 0) + 1
	d.Operations = (d.Operations or 0) + 1

	return true, entry
end

Players.PlayerAdded:Connect(function(player)
	loadPlayer(player)
end)

Players.PlayerRemoving:Connect(function(player)
	savePlayer(player)
	playerData[player.UserId] = nil
end)

task.spawn(function()
	while true do
		task.wait(60)
		for _, player in ipairs(Players:GetPlayers()) do
			savePlayer(player)
		end
	end
end)

for _, player in ipairs(Players:GetPlayers()) do
	loadPlayer(player)
end

print("[ANONYMOUS X] Server initialized | v1.0.0")
