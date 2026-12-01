--[[
	ANONYMOUS X - Statistics feature
]]

local Statistics = {}

function Statistics.FormatStats(stats): {[string]: string}
	return {
		Balance = "$" .. tostring(stats.Balance or 0),
		TotalEarned = "$" .. tostring(stats.TotalEarned or 0),
		TotalSpent = "$" .. tostring(stats.TotalSpent or 0),
		NetProfit = "$" .. tostring(stats.NetProfit or 0),
		Operations = tostring(stats.Operations or 0),
	}
end

return Statistics
