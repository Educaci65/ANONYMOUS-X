-- ANONYMOUS X | Module Loader
-- Place in: ReplicatedStorage > ANONYMOUSX > Shared > Modules

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = {}

local root = ReplicatedStorage:WaitForChild("ANONYMOUSX", 10)
if not root then
	error("[ANONYMOUS X] Root folder ANONYMOUSX not found in ReplicatedStorage")
end

local Shared = root:WaitForChild("Shared")
local Features = root:WaitForChild("Features", 5)

function Modules.GetShared(name: string)
	local module = Shared:FindFirstChild(name)
	if not module then
		error("[ANONYMOUS X] Shared module not found: " .. name)
	end
	return require(module)
end

function Modules.GetFeature(name: string)
	if not Features then
		error("[ANONYMOUS X] Features folder not found")
	end
	local module = Features:FindFirstChild(name)
	if not module then
		error("[ANONYMOUS X] Feature module not found: " .. name)
	end
	return require(module)
end

-- Convenience
Modules.Config = Modules.GetShared("Config")
Modules.Utilities = Modules.GetShared("Utilities")

return Modules
