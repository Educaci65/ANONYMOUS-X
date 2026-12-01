--[[
	ANONYMOUS X - Utilities
	Shared helper functions (client + server safe).
]]

local Utilities = {}

function Utilities.DeepCopy(original: any): any
	if type(original) ~= "table" then
		return original
	end
	local copy = {}
	for k, v in pairs(original) do
		copy[Utilities.DeepCopy(k)] = Utilities.DeepCopy(v)
	end
	return copy
end

function Utilities.FormatNumber(n: number): string
	if typeof(n) ~= "number" then return "0" end
	local abs = math.abs(n)
	if abs >= 1e12 then
		return string.format("%.2fT", n / 1e12)
	elseif abs >= 1e9 then
		return string.format("%.2fB", n / 1e9)
	elseif abs >= 1e6 then
		return string.format("%.2fM", n / 1e6)
	elseif abs >= 1e3 then
		return string.format("%.1fK", n / 1e3)
	end
	return string.format("%.0f", n)
end

function Utilities.FormatMoney(n: number): string
	return "$" .. Utilities.FormatNumber(n)
end

function Utilities.FormatPercent(n: number): string
	return string.format("%.1f%%", n)
end

function Utilities.Clamp(value: number, min: number, max: number): number
	return math.max(min, math.min(max, value))
end

function Utilities.GenerateId(prefix: string?): string
	local p = prefix or "id"
	return string.format("%s_%d_%d", p, os.time(), math.random(10000, 99999))
end

function Utilities.SafeCall(fn: (...any) -> ...any, ...): (boolean, ...any)
	return pcall(fn, ...)
end

function Utilities.TimeAgo(timestamp: number): string
	local diff = os.time() - timestamp
	if diff < 60 then return "just now"
	elseif diff < 3600 then return math.floor(diff / 60) .. "m ago"
	elseif diff < 86400 then return math.floor(diff / 3600) .. "h ago"
	else return math.floor(diff / 86400) .. "d ago"
	end
end

function Utilities.TableLength(t: {[any]: any}): number
	local count = 0
	for _ in pairs(t) do
		count += 1
	end
	return count
end

function Utilities.IsMobile(viewportSize: Vector2): boolean
	return viewportSize.X < 500
end

return Utilities
