local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)

local Upgrades = {}

Upgrades.Order = {
	"safety_certification",
	"efficiency_training",
	"field_negotiation",
	"mobility_rig",
	"mission_logistics"
}

Upgrades.Definitions = {
	safety_certification = {
		id = "safety_certification",
		name = "Safety Certification",
		description = "Advanced safety credentials and hazard pay. Increases salary earned while clocked in.",
		color = Color3.fromRGB(40, 208, 124),
		maxLevel = 10,
		baseCost = 500,
		costGrowth = 1.55,
		effectLabel = function(level)
			return string.format("+%d%% SALARY", level * 5)
		end
	},
	efficiency_training = {
		id = "efficiency_training",
		name = "Efficiency Training",
		description = "Structured simulations and field drills. Increases experience earned from all sources.",
		color = Color3.fromRGB(150, 120, 255),
		maxLevel = 10,
		baseCost = 400,
		costGrowth = 1.55,
		effectLabel = function(level)
			return string.format("+%d%% XP", level * 6)
		end
	},
	field_negotiation = {
		id = "field_negotiation",
		name = "Field Negotiation",
		description = "Contract negotiation skills. Increases cash rewards from missions.",
		color = Color3.fromRGB(255, 196, 45),
		maxLevel = 10,
		baseCost = 650,
		costGrowth = 1.6,
		effectLabel = function(level)
			return string.format("+%d%% MISSION CASH", level * 6)
		end
	},
	mobility_rig = {
		id = "mobility_rig",
		name = "Mobility Rig",
		description = "Lightweight exosuit tuning. Increases your walking speed.",
		color = Color3.fromRGB(0, 219, 255),
		maxLevel = 6,
		baseCost = 450,
		costGrowth = 1.5,
		effectLabel = function(level)
			return string.format("+%.1f WALK SPEED", level * 1.5)
		end
	},
	mission_logistics = {
		id = "mission_logistics",
		name = "Mission Logistics",
		description = "Better dispatch planning. Adds extra active mission slots.",
		color = Color3.fromRGB(255, 138, 52),
		maxLevel = 3,
		baseCost = 1200,
		costGrowth = 2,
		effectLabel = function(level)
			if level <= 0 then
				return "NO EXTRA SLOTS"
			end
			return string.format("+%d MISSION SLOT%s", level, level == 1 and "" or "S")
		end
	}
}

function Upgrades.get(trackId)
	if type(trackId) ~= "string" then
		return nil
	end
	return Upgrades.Definitions[trackId]
end

function Upgrades.getAll()
	local list = {}
	for _, trackId in ipairs(Upgrades.Order) do
		table.insert(list, Upgrades.Definitions[trackId])
	end
	return list
end

function Upgrades.costFor(trackId, currentLevel)
	local track = Upgrades.get(trackId)
	if not track then
		return nil
	end
	local level = math.max(0, math.floor(tonumber(currentLevel) or 0))
	if level >= track.maxLevel then
		return nil
	end
	local raw = track.baseCost * track.costGrowth ^ level
	return math.floor(raw / 5 + 0.5) * 5
end

function Upgrades.getLevel(profile, trackId)
	local upgrades = profile and profile.upgrades
	if type(upgrades) ~= "table" then
		return 0
	end
	local track = Upgrades.get(trackId)
	if not track then
		return 0
	end
	local level = tonumber(upgrades[trackId]) or 0
	return math.clamp(math.floor(level), 0, track.maxLevel)
end

function Upgrades.salaryBonus(level)
	return math.max(0, tonumber(level) or 0) * 0.05
end

function Upgrades.xpBonus(level)
	return math.max(0, tonumber(level) or 0) * 0.06
end

function Upgrades.cashBonus(level)
	return math.max(0, tonumber(level) or 0) * 0.06
end

function Upgrades.walkSpeedBonus(level)
	return math.max(0, tonumber(level) or 0) * 1.5
end

function Upgrades.extraMissionSlots(level)
	return math.max(0, math.floor(tonumber(level) or 0))
end

function Upgrades.maxMissionSlots(level)
	return Config.MaxActiveMissions + Upgrades.extraMissionSlots(level)
end

function Upgrades.sanitizeLevels(raw)
	local clean = {}
	for _, track in ipairs(Upgrades.getAll()) do
		local level = 0
		if type(raw) == "table" then
			level = tonumber(raw[track.id]) or 0
		end
		clean[track.id] = math.clamp(math.floor(level), 0, track.maxLevel)
	end
	return clean
end

return Upgrades
