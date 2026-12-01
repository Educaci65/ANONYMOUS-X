--[[
	ANONYMOUS X - Interface
	Professional black & red GUI, mobile + desktop adaptive.
	All pages connected to server remotes.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Interface = {}
Interface.__index = Interface

local THEME = {
	Bg = Color3.fromRGB(12, 12, 14),
	Surface = Color3.fromRGB(22, 22, 26),
	Surface2 = Color3.fromRGB(30, 30, 36),
	Border = Color3.fromRGB(50, 50, 60),
	Accent = Color3.fromRGB(220, 38, 38),
	AccentHover = Color3.fromRGB(248, 60, 60),
	Text = Color3.fromRGB(245, 245, 245),
	TextDim = Color3.fromRGB(150, 150, 160),
	Success = Color3.fromRGB(34, 197, 94),
	Error = Color3.fromRGB(239, 68, 68),
}

local PAGES = {
	{ Id = "home", Label = "Home" },
	{ Id = "devices", Label = "Device Flip" },
	{ Id = "christmas", Label = "Christmas" },
	{ Id = "teleport", Label = "Teleport" },
	{ Id = "shop", Label = "Shop" },
	{ Id = "stats", Label = "Statistics" },
}

function Interface.new(remotes)
	local self = setmetatable({}, Interface)
	self.remotes = remotes
	self.visible = true
	self.currentPage = "home"
	self.screenGui = nil
	self.mainFrame = nil
	self.contentFrame = nil
	self.pageFrames = {}
	self.toastFrame = nil
	self.sidebarButtons = {}
	return self
end

local function create(className, props, parent)
	local inst = Instance.new(className)
	for k, v in pairs(props or {}) do
		inst[k] = v
	end
	if parent then inst.Parent = parent end
	return inst
end

local function corner(parent, radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

local function stroke(parent, color, thickness)
	return create("UIStroke", {
		Color = color or THEME.Border,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function padding(parent, t, r, b, l)
	return create("UIPadding", {
		PaddingTop = UDim.new(0, t or 8),
		PaddingRight = UDim.new(0, r or 8),
		PaddingBottom = UDim.new(0, b or 8),
		PaddingLeft = UDim.new(0, l or 8),
	}, parent)
end

function Interface:Toast(message, isError)
	if not self.toastFrame then return end
	self.toastFrame.Text = tostring(message)
	self.toastFrame.BackgroundColor3 = isError and THEME.Error or THEME.Success
	self.toastFrame.Visible = true
	self.toastFrame.BackgroundTransparency = 0.1
	task.delay(2.8, function()
		if self.toastFrame then
			TweenService:Create(self.toastFrame, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
			task.wait(0.25)
			self.toastFrame.Visible = false
		end
	end)
end

function Interface:CreateButton(text, parent, callback, accent)
	local btn = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = accent and THEME.Accent or THEME.Surface2,
		Text = text,
		TextColor3 = THEME.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		AutoButtonColor = false,
	}, parent)
	corner(btn, 6)
	stroke(btn, THEME.Border, 1)
	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12), {
			BackgroundColor3 = accent and THEME.AccentHover or Color3.fromRGB(42, 42, 50)
		}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12), {
			BackgroundColor3 = accent and THEME.Accent or THEME.Surface2
		}):Play()
	end)
	btn.MouseButton1Click:Connect(function()
		if callback then callback() end
	end)
	return btn
end

function Interface:CreateInput(placeholder, parent)
	local box = create("TextBox", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = THEME.Surface2,
		Text = "",
		PlaceholderText = placeholder,
		PlaceholderColor3 = THEME.TextDim,
		TextColor3 = THEME.Text,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
	corner(box, 6)
	stroke(box, THEME.Border, 1)
	padding(box, 0, 10, 0, 10)
	return box
end

function Interface:CreateLabel(text, parent, size)
	return create("TextLabel", {
		Size = UDim2.new(1, 0, 0, size or 22),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = THEME.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
end

function Interface:SwitchPage(pageId)
	self.currentPage = pageId
	for id, frame in pairs(self.pageFrames) do
		frame.Visible = (id == pageId)
	end
	if self.sidebarButtons then
		for id, btn in pairs(self.sidebarButtons) do
			btn.BackgroundColor3 = (id == pageId) and THEME.Accent or THEME.Surface
		end
	end
	self:RefreshPage(pageId)
end

function Interface:RefreshPage(pageId)
	if pageId == "stats" then self:LoadStats()
	elseif pageId == "shop" then self:LoadShop()
	elseif pageId == "teleport" then self:LoadTeleports()
	elseif pageId == "devices" then self:LoadDevices()
	elseif pageId == "christmas" then self:LoadChristmas()
	end
end

function Interface:LoadStats()
	local rf = self.remotes:FindFirstChild("GetStats")
	if not rf then return end
	local ok, stats = pcall(function() return rf:InvokeServer() end)
	if not ok or type(stats) ~= "table" then return end
	local frame = self.pageFrames["stats"]
	local list = frame and frame:FindFirstChild("StatsList")
	if not list then return end
	list:ClearAllChildren()
	create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	local items = {
		{ "Balance", "$" .. tostring(stats.Balance or 0) },
		{ "Total Earned", "$" .. tostring(stats.TotalEarned or 0) },
		{ "Total Spent", "$" .. tostring(stats.TotalSpent or 0) },
		{ "Net Profit", "$" .. tostring(stats.NetProfit or 0) },
		{ "Operations", tostring(stats.Operations or 0) },
		{ "Devices Tracked", tostring(stats.Devices or 0) },
		{ "Boxes Registered", tostring(stats.BoxesRegistered or 0) },
		{ "Rewards Obtained", tostring(stats.RewardsObtained or 0) },
		{ "Inventory Items", tostring(stats.InventoryCount or 0) },
	}
	for i, item in ipairs(items) do
		local row = create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = THEME.Surface2, LayoutOrder = i }, list)
		corner(row, 6)
		create("TextLabel", { Size = UDim2.new(0.5, -10, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = item[1], TextColor3 = THEME.TextDim, Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left }, row)
		create("TextLabel", { Size = UDim2.new(0.5, -10, 1, 0), Position = UDim2.new(0.5, 0, 0, 0), BackgroundTransparency = 1, Text = item[2], TextColor3 = THEME.Text, Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Right }, row)
	end
end

function Interface:LoadShop()
	local rf = self.remotes:FindFirstChild("GetCatalog")
	if not rf then return end
	local ok, catalog = pcall(function() return rf:InvokeServer() end)
	if not ok or type(catalog) ~= "table" then return end
	local frame = self.pageFrames["shop"]
	local list = frame and frame:FindFirstChild("ShopList")
	if not list then return end
	list:ClearAllChildren()
	create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	for i, item in ipairs(catalog) do
		local row = create("Frame", { Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = THEME.Surface2, LayoutOrder = i }, list)
		corner(row, 6)
		padding(row, 6, 8, 6, 10)
		create("TextLabel", { Size = UDim2.new(0.55, 0, 0, 20), BackgroundTransparency = 1, Text = item.Name, TextColor3 = THEME.Text, Font = Enum.Font.GothamMedium, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left }, row)
		create("TextLabel", { Size = UDim2.new(0.55, 0, 0, 16), Position = UDim2.fromOffset(0, 22), BackgroundTransparency = 1, Text = "$" .. tostring(item.Price) .. "  |  Stock: " .. tostring(item.Stock or "inf"), TextColor3 = THEME.TextDim, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left }, row)
		local buyBtn = create("TextButton", { Size = UDim2.fromOffset(72, 30), Position = UDim2.new(1, -80, 0.5, -15), BackgroundColor3 = THEME.Accent, Text = "Buy", TextColor3 = THEME.Text, Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = false }, row)
		corner(buyBtn, 5)
		buyBtn.MouseButton1Click:Connect(function()
			local purchaseRF = self.remotes:FindFirstChild("Purchase")
			if not purchaseRF then return end
			local success, msg = purchaseRF:InvokeServer(item.Id)
			if success then
				self:Toast(msg or "Purchased!", false)
				self:LoadShop()
				self:LoadStats()
			else
				self:Toast(msg or "Purchase failed", true)
			end
		end)
	end
end

function Interface:LoadTeleports()
	local rf = self.remotes:FindFirstChild("GetDestinations")
	if not rf then return end
	local ok, dests = pcall(function() return rf:InvokeServer() end)
	if not ok or type(dests) ~= "table" then return end
	local frame = self.pageFrames["teleport"]
	local list = frame and frame:FindFirstChild("TeleportList")
	if not list then return end
	list:ClearAllChildren()
	create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	for i, dest in ipairs(dests) do
		local row = create("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = THEME.Surface2, LayoutOrder = i }, list)
		corner(row, 6)
		padding(row, 6, 8, 6, 10)
		create("TextLabel", { Size = UDim2.new(0.6, 0, 0, 20), BackgroundTransparency = 1, Text = dest.Name, TextColor3 = THEME.Text, Font = Enum.Font.GothamMedium, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left }, row)
		create("TextLabel", { Size = UDim2.new(0.6, 0, 0, 16), Position = UDim2.fromOffset(0, 22), BackgroundTransparency = 1, Text = dest.Description or dest.Type, TextColor3 = THEME.TextDim, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left }, row)
		local tpBtn = create("TextButton", { Size = UDim2.fromOffset(80, 30), Position = UDim2.new(1, -88, 0.5, -15), BackgroundColor3 = THEME.Accent, Text = "Go", TextColor3 = THEME.Text, Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = false }, row)
		corner(tpBtn, 5)
		tpBtn.MouseButton1Click:Connect(function()
			local tpRF = self.remotes:FindFirstChild("Teleport")
			if not tpRF then return end
			local success, msg = tpRF:InvokeServer(dest.Id, true)
			if success then self:Toast(msg or "Teleported", false) else self:Toast(msg or "Failed", true) end
		end)
	end
end

function Interface:LoadDevices()
	local rf = self.remotes:FindFirstChild("GetData")
	if not rf then return end
	local ok, data = pcall(function() return rf:InvokeServer() end)
	if not ok or type(data) ~= "table" then return end
	local frame = self.pageFrames["devices"]
	local list = frame and frame:FindFirstChild("DeviceList")
	if not list then return end
	list:ClearAllChildren()
	create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	for i, dev in ipairs(data.Devices or {}) do
		local row = create("Frame", { Size = UDim2.new(1, 0, 0, 58), BackgroundColor3 = THEME.Surface2, LayoutOrder = i }, list)
		corner(row, 6)
		padding(row, 6, 8, 6, 10)
		create("TextLabel", { Size = UDim2.new(0.55, 0, 0, 18), BackgroundTransparency = 1, Text = (dev.Name or "?") .. "  x" .. tostring(dev.Quantity or 1), TextColor3 = THEME.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left }, row)
		create("TextLabel", { Size = UDim2.new(0.55, 0, 0, 16), Position = UDim2.fromOffset(0, 22), BackgroundTransparency = 1, Text = string.format("Cost $%s -> Sell $%s | Profit $%s", tostring(dev.Cost), tostring(dev.SellPrice), tostring(dev.Profit)), TextColor3 = THEME.TextDim, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, row)
		if dev.Status == "InStock" then
			local sellBtn = create("TextButton", { Size = UDim2.fromOffset(60, 28), Position = UDim2.new(1, -68, 0.5, -14), BackgroundColor3 = THEME.Success, Text = "Sell", TextColor3 = THEME.Text, Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false }, row)
			corner(sellBtn, 5)
			sellBtn.MouseButton1Click:Connect(function()
				local sellRF = self.remotes:FindFirstChild("SellDevice")
				if not sellRF then return end
				local success, msg = sellRF:InvokeServer(dev.Id)
				self:Toast(msg or (success and "Sold" or "Failed"), not success)
				if success then self:LoadDevices() self:LoadStats() end
			end)
		end
	end
end

function Interface:LoadChristmas()
	local rf = self.remotes:FindFirstChild("GetData")
	if not rf then return end
	local ok, data = pcall(function() return rf:InvokeServer() end)
	if not ok or type(data) ~= "table" then return end
	local frame = self.pageFrames["christmas"]
	local list = frame and frame:FindFirstChild("BoxList")
	if not list then return end
	list:ClearAllChildren()
	create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	for i, box in ipairs(data.Boxes or {}) do
		local row = create("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = THEME.Surface2, LayoutOrder = i }, list)
		corner(row, 6)
		padding(row, 6, 8, 6, 10)
		create("TextLabel", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Text = (box.Name or "?") .. "  @  " .. (box.Location or "?"), TextColor3 = THEME.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left }, row)
	end
end

function Interface:BuildHome(parent)
	local f = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = true }, parent)
	self.pageFrames["home"] = f
	create("TextLabel", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Text = "ANONYMOUS X", TextColor3 = THEME.Accent, Font = Enum.Font.GothamBold, TextSize = 26, TextXAlignment = Enum.TextXAlignment.Left }, f)
	create("TextLabel", { Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 38), BackgroundTransparency = 1, Text = "v1.0.1  |  Modular control panel for your experience", TextColor3 = THEME.TextDim, Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left }, f)
	create("TextLabel", { Size = UDim2.new(1, 0, 0, 140), Position = UDim2.fromOffset(0, 80), BackgroundTransparency = 1, Text = "Device Flipping - track costs, margins and sales\nChristmas Event - register boxes and rewards\nTeleport Manager - authorized destinations only\nShop Manager - server-validated purchases + inventory\nStatistics - live economy overview\n\nPress M to toggle this panel.", TextColor3 = THEME.Text, Font = Enum.Font.Gotham, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, f)
end

function Interface:BuildDevices(parent)
	local f = create("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.fromOffset(0, 620), Visible = false }, parent)
	self.pageFrames["devices"] = f
	create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	self:CreateLabel("Register Device", f, 24)
	local nameIn = self:CreateInput("Device name", f)
	local costIn = self:CreateInput("Cost (buy price)", f)
	local sellIn = self:CreateInput("Sell price", f)
	local qtyIn = self:CreateInput("Quantity (default 1)", f)
	local buyerIn = self:CreateInput("Buyer (optional)", f)
	self:CreateButton("Register Device", f, function()
		local rf = self.remotes:FindFirstChild("RegisterDevice")
		if not rf then return end
		local success, result = rf:InvokeServer({
			Name = nameIn.Text,
			Cost = tonumber(costIn.Text) or 0,
			SellPrice = tonumber(sellIn.Text) or 0,
			Quantity = tonumber(qtyIn.Text) or 1,
			Buyer = buyerIn.Text,
		})
		if success then
			self:Toast("Device registered (cost deducted)", false)
			nameIn.Text, costIn.Text, sellIn.Text, qtyIn.Text, buyerIn.Text = "", "", "", "", ""
			self:LoadDevices()
			self:LoadStats()
		else
			self:Toast(tostring(result) or "Failed", true)
		end
	end, true)
	self:CreateLabel("Active Devices", f, 22)
	create("Frame", { Name = "DeviceList", Size = UDim2.new(1, 0, 0, 300), BackgroundTransparency = 1 }, f)
end

function Interface:BuildChristmas(parent)
	local f = create("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.fromOffset(0, 560), Visible = false }, parent)
	self.pageFrames["christmas"] = f
	create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	self:CreateLabel("Register Box (real data only)", f, 24)
	local boxName = self:CreateInput("Box name", f)
	local boxLoc = self:CreateInput("Location (as observed)", f)
	self:CreateButton("Register Box", f, function()
		local rf = self.remotes:FindFirstChild("RegisterBox")
		if not rf then return end
		local success, result = rf:InvokeServer({ Name = boxName.Text, Location = boxLoc.Text })
		self:Toast(success and "Box registered" or tostring(result), not success)
		if success then boxName.Text, boxLoc.Text = "", "" self:LoadChristmas() end
	end, true)
	self:CreateLabel("Register Opening / Reward", f, 22)
	local openBox = self:CreateInput("Box name", f)
	local openReward = self:CreateInput("Reward obtained", f)
	local openRarity = self:CreateInput("Rarity", f)
	self:CreateButton("Register Opening", f, function()
		local rf = self.remotes:FindFirstChild("RegisterOpening")
		if not rf then return end
		local success, result = rf:InvokeServer({ BoxName = openBox.Text, Reward = openReward.Text, Rarity = openRarity.Text })
		self:Toast(success and "Opening registered" or tostring(result), not success)
		if success then openBox.Text, openReward.Text, openRarity.Text = "", "", "" end
	end, true)
	self:CreateLabel("Registered Boxes", f, 22)
	create("Frame", { Name = "BoxList", Size = UDim2.new(1, 0, 0, 200), BackgroundTransparency = 1 }, f)
end

function Interface:BuildTeleport(parent)
	local f = create("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.fromOffset(0, 420), Visible = false }, parent)
	self.pageFrames["teleport"] = f
	create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	self:CreateLabel("Authorized Destinations", f, 24)
	create("Frame", { Name = "TeleportList", Size = UDim2.new(1, 0, 0, 350), BackgroundTransparency = 1 }, f)
end

function Interface:BuildShop(parent)
	local f = create("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.fromOffset(0, 420), Visible = false }, parent)
	self.pageFrames["shop"] = f
	create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	self:CreateLabel("Shop Catalog", f, 24)
	create("Frame", { Name = "ShopList", Size = UDim2.new(1, 0, 0, 350), BackgroundTransparency = 1 }, f)
end

function Interface:BuildStats(parent)
	local f = create("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.fromOffset(0, 420), Visible = false }, parent)
	self.pageFrames["stats"] = f
	create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	self:CreateLabel("Live Statistics", f, 24)
	self:CreateButton("Refresh", f, function() self:LoadStats() self:Toast("Stats refreshed", false) end, false)
	create("Frame", { Name = "StatsList", Size = UDim2.new(1, 0, 0, 360), BackgroundTransparency = 1 }, f)
end

function Interface:Mount(playerGui)
	local screen = create("ScreenGui", { Name = "AnonymousXGui", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true }, playerGui)
	self.screenGui = screen

	local main = create("Frame", { Name = "Main", Size = UDim2.fromOffset(780, 520), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = THEME.Bg, BorderSizePixel = 0 }, screen)
	self.mainFrame = main
	corner(main, 12)
	stroke(main, THEME.Border, 1)

	local titleBar = create("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = THEME.Surface, BorderSizePixel = 0 }, main)
	corner(titleBar, 12)
	create("Frame", { Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -12), BackgroundColor3 = THEME.Surface, BorderSizePixel = 0 }, titleBar)
	create("TextLabel", { Size = UDim2.new(1, -100, 1, 0), Position = UDim2.fromOffset(16, 0), BackgroundTransparency = 1, Text = "ANONYMOUS X", TextColor3 = THEME.Accent, Font = Enum.Font.GothamBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left }, titleBar)

	local closeBtn = create("TextButton", { Size = UDim2.fromOffset(32, 32), Position = UDim2.new(1, -40, 0.5, -16), BackgroundColor3 = THEME.Surface2, Text = "X", TextColor3 = THEME.Text, Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = false }, titleBar)
	corner(closeBtn, 6)
	closeBtn.MouseButton1Click:Connect(function() self:Toggle(false) end)

	local minBtn = create("TextButton", { Size = UDim2.fromOffset(32, 32), Position = UDim2.new(1, -78, 0.5, -16), BackgroundColor3 = THEME.Surface2, Text = "-", TextColor3 = THEME.Text, Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = false }, titleBar)
	corner(minBtn, 6)
	minBtn.MouseButton1Click:Connect(function() self:Toggle(false) end)

	local sidebar = create("Frame", { Size = UDim2.new(0, 180, 1, -42), Position = UDim2.fromOffset(0, 42), BackgroundColor3 = THEME.Surface, BorderSizePixel = 0 }, main)
	create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, sidebar)
	padding(sidebar, 10, 8, 10, 8)

	for i, page in ipairs(PAGES) do
		local btn = create("TextButton", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = (page.Id == "home") and THEME.Accent or THEME.Surface, Text = page.Label, TextColor3 = THEME.Text, Font = Enum.Font.GothamMedium, TextSize = 13, AutoButtonColor = false, LayoutOrder = i }, sidebar)
		corner(btn, 6)
		self.sidebarButtons[page.Id] = btn
		btn.MouseButton1Click:Connect(function() self:SwitchPage(page.Id) end)
	end

	local content = create("Frame", { Size = UDim2.new(1, -190, 1, -52), Position = UDim2.fromOffset(185, 48), BackgroundTransparency = 1, BorderSizePixel = 0 }, main)
	self.contentFrame = content
	padding(content, 4, 8, 8, 8)

	self:BuildHome(content)
	self:BuildDevices(content)
	self:BuildChristmas(content)
	self:BuildTeleport(content)
	self:BuildShop(content)
	self:BuildStats(content)

	self.toastFrame = create("TextLabel", { Size = UDim2.fromOffset(300, 36), Position = UDim2.new(0.5, -150, 1, -50), BackgroundColor3 = THEME.Success, BackgroundTransparency = 1, Text = "", TextColor3 = THEME.Text, Font = Enum.Font.GothamMedium, TextSize = 13, Visible = false, ZIndex = 20 }, main)
	corner(self.toastFrame, 8)

	-- Drag (mouse + touch)
	local dragging, dragStart, startPos = false, nil, nil
	titleBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
		end
	end)
	titleBar.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	-- Responsive mobile
	local function adapt()
		local cam = workspace.CurrentCamera
		if not cam then return end
		local size = cam.ViewportSize
		if size.X < 520 then
			main.Size = UDim2.new(0.96, 0, 0.90, 0)
			main.Position = UDim2.fromScale(0.5, 0.52)
		else
			main.Size = UDim2.fromOffset(780, 520)
			main.Position = UDim2.fromScale(0.5, 0.5)
		end
	end
	adapt()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(adapt)
	end

	self:SwitchPage("home")
end

function Interface:Toggle(force)
	if force ~= nil then self.visible = force else self.visible = not self.visible end
	if self.mainFrame then self.mainFrame.Visible = self.visible end
end

return Interface
