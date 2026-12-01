--[[
	ANONYMOUS X - DeviceFlipping feature
]]

local DeviceFlipping = {}

function DeviceFlipping.CalculateProfit(cost: number, sellPrice: number, quantity: number?): (number, number)
	local qty = quantity or 1
	local profit = (sellPrice - cost) * qty
	local margin = 0
	if cost > 0 then
		margin = ((sellPrice - cost) / cost) * 100
	end
	return profit, margin
end

function DeviceFlipping.IsProfitable(cost: number, sellPrice: number): boolean
	return sellPrice > cost
end

return DeviceFlipping
