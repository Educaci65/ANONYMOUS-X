--[[
	ANONYMOUS X - ShopManager feature
]]

local ShopManager = {}

function ShopManager.FormatItem(item): string
	return string.format("%s — $%s (Stock: %s)", item.Name, tostring(item.Price), tostring(item.Stock or "∞"))
end

return ShopManager
