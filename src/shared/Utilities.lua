-- ANONYMOUS X | Shared Utilities
-- Place in: ReplicatedStorage > ANONYMOUSX > Shared > Utilities

local Utilities = {}

local HttpService = game:GetService("HttpService")

-- Safe pcall wrapper
function Utilities.SafeCall(fn, ...)
	local success, result = pcall(fn, ...)
	if not success then
		warn("[ANONYMOUS X] SafeCall error:", result)
		return false, result
	end
	return true, result
end

-- Deep copy table
function Utilities.DeepCopy(original)
	local copy = {}
	for k, v in pairs(original) do
		if type(v) == "table" then
			copy[k] = Utilities.DeepCopy(v)
		else
			copy[k] = v
		end
	end
	return copy
end

-- Format money
function Utilities.FormatMoney(amount: number): string
	local formatted = string.format("%.2f", amount)
	local k
	while true do
		formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
		if k == 0 then break end
	end
	return "$" .. formatted
end

-- Format percentage
function Utilities.FormatPercent(value: number): string
	return string.format("%.1f%%", value * 100)
end

-- Generate unique ID
function Utilities.GenerateId(): string
	return HttpService:GenerateGUID(false)
end

-- Timestamp now
function Utilities.Now(): number
	return os.time()
end

-- Format date
function Utilities.FormatDate(timestamp: number): string
	return os.date("%Y-%m-%d %H:%M", timestamp)
end

-- Clamp
function Utilities.Clamp(value: number, min: number, max: number): number
	return math.max(min, math.min(max, value))
end

-- Table length (dictionary safe)
function Utilities.TableLength(t: {[any]: any}): number
	local count = 0
	for _ in pairs(t) do
		count += 1
	end
	return count
end

-- Validate number
function Utilities.IsValidNumber(value: any): boolean
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

-- Simple debounce
function Utilities.Debounce(func, waitTime: number)
	local lastCall = 0
	return function(...)
		local now = tick()
		if now - lastCall >= waitTime then
			lastCall = now
			return func(...)
		end
	end
end

-- Calculate profit margin
function Utilities.CalculateMargin(cost: number, sellPrice: number): number
	if cost <= 0 then return 0 end
	return (sellPrice - cost) / cost
end

-- Calculate profit
function Utilities.CalculateProfit(cost: number, sellPrice: number, quantity: number?): number
	quantity = quantity or 1
	return (sellPrice - cost) * quantity
end

return Utilities
