--[[
	ANONYMOUS X - Main.client.lua
	Place as LocalScript in StarterPlayerScripts.ANONYMOUSX
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local root = ReplicatedStorage:WaitForChild("ANONYMOUSX", 15)
if not root then
	warn("[ANONYMOUS X] Root folder not found")
	return
end

local remotes = root:WaitForChild("Remotes", 10)
if not remotes then
	warn("[ANONYMOUS X] Remotes not found")
	return
end

local interfaceModule = script.Parent:WaitForChild("Interface", 10)
if not interfaceModule then
	warn("[ANONYMOUS X] Interface module missing")
	return
end

local Interface = require(interfaceModule)

local gui = Interface.new(remotes)
gui:Mount(playerGui)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.M then
		gui:Toggle()
	end
end)

print("[ANONYMOUS X] Client ready | Press M to toggle")
