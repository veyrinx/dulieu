local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)

local Progression = {}

Progression.MaxLevel = 50

function Progression.xpForLevel(level)
	if level <= 1 then
		return 0
	end
	return math.floor(Config.XpBase * Config.XpGrowth ^ (level - 2))
end

function Progression.totalXpForLevel(level)
	local total = 0
	for current = 2, level do
		total += Progression.xpForLevel(current)
	end
	return total
end

function Progression.getLevel(xp)
	local level = 1
	local remaining = math.max(0, xp or 0)
	local requirement = Progression.xpForLevel(2)
	while level < Progression.MaxLevel and remaining >= requirement do
		remaining -= requirement
		level += 1
		requirement = Progression.xpForLevel(level + 1)
	end
	return level
end

function Progression.getProgress(xp)
	local level = 1
	local remaining = math.max(0, xp or 0)
	local requirement = Progression.xpForLevel(2)
	while level < Progression.MaxLevel and remaining >= requirement do
		remaining -= requirement
		level += 1
		requirement = Progression.xpForLevel(level + 1)
	end
	local needed = level >= Progression.MaxLevel and 0 or requirement
	return {
		level = level,
		xp = remaining,
		needed = needed,
		progress = needed > 0 and math.clamp(remaining / needed, 0, 1) or 1,
		total = xp or 0
	}
end

function Progression.titleForLevel(level)
	if level >= 40 then
		return "GRID LEGEND"
	elseif level >= 25 then
		return "CHIEF ENGINEER"
	elseif level >= 15 then
		return "SENIOR SPECIALIST"
	elseif level >= 8 then
		return "FIELD SPECIALIST"
	elseif level >= 4 then
		return "TECHNICIAN"
	end
	return "TRAINEE"
end

return Progression
