--[[
	ANONYMOUS X - Modules
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = {}

local ROOT = ReplicatedStorage:WaitForChild("ANONYMOUSX", 10)
if not ROOT then
	warn("[ANONYMOUS X] ReplicatedStorage.ANONYMOUSX not found. Check installation.")
end

function Modules.GetShared(name: string): ModuleScript?
	if not ROOT then return nil end
	local shared = ROOT:FindFirstChild("Shared")
	if not shared then return nil end
	return shared:FindFirstChild(name)
end

function Modules.GetFeature(name: string): ModuleScript?
	if not ROOT then return nil end
	local features = ROOT:FindFirstChild("Features")
	if not features then return nil end
	return features:FindFirstChild(name)
end

function Modules.RequireShared(name: string): any
	local mod = Modules.GetShared(name)
	if not mod then
		error("[ANONYMOUS X] Shared module not found: " .. name)
	end
	return require(mod)
end

function Modules.RequireFeature(name: string): any
	local mod = Modules.GetFeature(name)
	if not mod then
		error("[ANONYMOUS X] Feature module not found: " .. name)
	end
	return require(mod)
end

function Modules.GetRemotes(): Folder?
	if not ROOT then return nil end
	return ROOT:FindFirstChild("Remotes")
end

return Modules
