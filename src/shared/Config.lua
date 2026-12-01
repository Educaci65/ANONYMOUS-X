--[[
	ANONYMOUS X - Config
	Central configuration. Edit values here only.
]]

local Config = {}

Config.Version = "1.0.0"
Config.ProjectName = "ANONYMOUS X"

-- Theme (Black & Red)
Config.Theme = {
	Background = Color3.fromRGB(12, 12, 14),
	Surface = Color3.fromRGB(22, 22, 26),
	SurfaceHover = Color3.fromRGB(32, 32, 38),
	Border = Color3.fromRGB(45, 45, 55),
	Accent = Color3.fromRGB(220, 38, 38),
	AccentHover = Color3.fromRGB(248, 60, 60),
	AccentDark = Color3.fromRGB(160, 25, 25),
	TextPrimary = Color3.fromRGB(245, 245, 245),
	TextSecondary = Color3.fromRGB(160, 160, 170),
	Success = Color3.fromRGB(34, 197, 94),
	Warning = Color3.fromRGB(234, 179, 8),
	Error = Color3.fromRGB(239, 68, 68),
	SidebarWidth = 220,
}

-- GUI
Config.GUI = {
	DefaultSize = UDim2.fromOffset(780, 520),
	MinSize = Vector2.new(360, 420),
	MaxSize = Vector2.new(1100, 720),
	CornerRadius = UDim.new(0, 10),
	AnimationSpeed = 0.22,
	MobileBreakpoint = 500,
}

-- Data
Config.DataStore = {
	Name = "AnonymousX_PlayerData_v1",
	AutoSaveInterval = 60,
	MaxRetries = 3,
}

-- Economy
Config.Economy = {
	StartingBalance = 5000,
	MaxBalance = 1e12,
	MinTransaction = 1,
}

-- Rate limits (seconds)
Config.RateLimits = {
	Purchase = 0.8,
	Teleport = 1.5,
	DeviceRegister = 0.4,
	BoxRegister = 0.4,
	General = 0.3,
}

-- Teleport
Config.Teleport = {
	RequireConfirmation = true,
	MaxHistory = 40,
	MaxFavorites = 15,
}

-- Device Flipping
Config.DeviceFlipping = {
	MaxDevices = 200,
	MaxHistory = 100,
}

-- Christmas Event
Config.Christmas = {
	MaxBoxes = 150,
	MaxOpenings = 300,
}

-- Shop
Config.Shop = {
	MaxTransactionHistory = 80,
}

-- Statistics
Config.Statistics = {
	RefreshInterval = 5,
}

return Config
