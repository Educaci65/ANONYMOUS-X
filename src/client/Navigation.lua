--[[
	ANONYMOUS X - Navigation
]]

local Navigation = {}
Navigation.__index = Navigation

function Navigation.new()
	local self = setmetatable({}, Navigation)
	self.history = {}
	self.current = "home"
	return self
end

function Navigation:Go(pageId: string)
	table.insert(self.history, self.current)
	self.current = pageId
	return pageId
end

function Navigation:Back(): string?
	if #self.history == 0 then return nil end
	local prev = table.remove(self.history)
	self.current = prev
	return prev
end

function Navigation:GetCurrent(): string
	return self.current
end

return Navigation
