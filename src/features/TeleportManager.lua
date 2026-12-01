--[[
	ANONYMOUS X - TeleportManager feature
]]

local TeleportManager = {}

function TeleportManager.NeedsConfirmation(dest): boolean
	return dest and dest.RequireConfirm == true
end

return TeleportManager
