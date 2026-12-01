-- ANONYMOUS X | Shared Configuration
-- Version: 1.0.0
-- Place this ModuleScript in: ReplicatedStorage > ANONYMOUSX > Shared > Config

local Config = {}

Config.Version = "1.0.0"
Config.ProjectName = "ANONYMOUS X"
Config.Author = "ANONYMOUS X Team"

-- Theme (Black & Red)
Config.Theme = {
	Background = Color3.fromRGB(12, 12, 14),
	Surface = Color3.fromRGB(22, 22, 26),
	SurfaceElevated = Color3.fromRGB(32, 32, 38),
	Primary = Color3.fromRGB(220, 38, 38),      -- Red
	PrimaryHover = Color3.fromRGB(185, 28, 28),
	PrimaryDark = Color3.fromRGB(153, 27, 27),
	TextPrimary = Color3.fromRGB(255, 255, 255),
	TextSecondary = Color3.fromRGB(180, 180, 190),
	TextMuted = Color3.fromRGB(120, 120, 130),
	Success = Color3.fromRGB(34, 197, 94),
	Warning = Color3.fromRGB(234, 179, 8),
	Error = Color3.fromRGB(239, 68, 68),
	Border = Color3.fromRGB(50, 50, 58),
	Accent = Color3.fromRGB(220, 38, 38),
}

-- GUI Settings
Config.GUI = {
	MainSize = UDim2.new(0, 420, 0, 620),       -- Base size (scales on mobile)
	MinSize = UDim2.new(0, 320, 0, 480),
	CornerRadius = UDim.new(0, 12),
	ButtonCorner = UDim.new(0, 8),
	AnimationSpeed = 0.25,
	SidebarWidth = 64,
	HeaderHeight = 52,
}

-- DataStore
Config.DataStore = {
	Name = "AnonymousX_PlayerData_v1",
	KeyPrefix = "Player_",
	AutoSaveInterval = 60, -- seconds
	MaxRetries = 3,
}

-- Rate Limits (server side)
Config.RateLimits = {
	Teleport = 2,          -- seconds between teleports
	Purchase = 1,
	DataSave = 5,
	DeviceOperation = 1,
}

-- Economy defaults
Config.Economy = {
	StartingBalance = 0,
	CurrencyName = "Cash",
	CurrencySymbol = "$",
}

-- Teleport defaults (own experiences only)
Config.Teleport = {
	ConfirmationRequired = true,
	MaxHistory = 30,
	MaxFavorites = 20,
}

-- Device Flipping
Config.DeviceFlipping = {
	MaxDevices = 200,
	MaxHistory = 100,
}

-- Christmas Event (user must fill real data)
Config.Christmas = {
	Enabled = false, -- Enable when event is active
	MaxBoxes = 50,
}

-- Shop
Config.Shop = {
	MaxItems = 100,
	AllowDuplicates = false,
}

return Config
