--[[
	ANONYMOUS X - ChristmasEvent feature
	No invented locations or probabilities.
]]

local ChristmasEvent = {}

function ChristmasEvent.ValidateBoxEntry(name: string, location: string): (boolean, string?)
	if not name or name == "" then return false, "Name required" end
	if not location or location == "" then return false, "Location required" end
	return true, nil
end

function ChristmasEvent.ValidateOpening(boxName: string, reward: string): (boolean, string?)
	if not boxName or boxName == "" then return false, "Box name required" end
	if not reward or reward == "" then return false, "Reward required" end
	return true, nil
end

return ChristmasEvent
