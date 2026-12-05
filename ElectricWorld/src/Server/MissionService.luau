local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Config = require(EW.Shared.Config)
local Missions = require(EW.Gameplay.Missions)
local Progression = require(EW.Gameplay.Progression)
local Upgrades = require(EW.Gameplay.Upgrades)
local DataService = require(script.Parent.DataService)
local StateService = require(script.Parent.StateService)
local EconomyService = require(script.Parent.EconomyService)

local MissionService = {}

local function getActiveList(profile)
	local list = {}
	for _, active in pairs(profile.activeMissions) do
		table.insert(list, active)
	end
	return list
end

local function countActive(profile)
	local count = 0
	for _ in pairs(profile.activeMissions) do
		count += 1
	end
	return count
end

function MissionService.accept(player, missionId)
	local profile = DataService.get(player)
	if not profile then
		return false
	end
	local template = Missions.get(missionId)
	if not template then
		StateService.notify(player, "Unknown mission.", "error")
		return false
	end
	if profile.activeMissions[missionId] then
		StateService.notify(player, "Mission already active.", "warning")
		return false
	end
	local maxActive = Upgrades.maxMissionSlots(Upgrades.getLevel(profile, "mission_logistics"))
	if countActive(profile) >= maxActive then
		StateService.notify(player, "Mission log full (" .. tostring(countActive(profile)) .. "/" .. tostring(maxActive) .. ").", "warning")
		return false
	end
	local cooldownUntil = profile.missionCooldowns[missionId] or 0
	if cooldownUntil > os.time() then
		StateService.notify(player, "Mission cooldown: " .. tostring(cooldownUntil - os.time()) .. "s remaining.", "warning")
		return false
	end
	local level = Progression.getLevel(profile.xp)
	if level < template.minLevel then
		StateService.notify(player, "Requires level " .. tostring(template.minLevel) .. ".", "error")
		return false
	end
	if template.job and profile.job ~= template.job then
		StateService.notify(player, "Requires the " .. template.job:gsub("_", " ") .. " job.", "error")
		return false
	end
	local steps = {}
	for index, step in ipairs(template.steps) do
		steps[index] = {
			count = 0,
			seen = {}
		}
	end
	profile.activeMissions[missionId] = {
		missionId = missionId,
		acceptedAt = os.time(),
		steps = steps,
		completed = false
	}
	DataService.markDirty(player)
	StateService.pushProfile(player)
	StateService.notify(player, "MISSION ACCEPTED - " .. template.title, "success")
	return true
end

function MissionService.abandon(player, missionId)
	local profile = DataService.get(player)
	if not profile then
		return false
	end
	if not profile.activeMissions[missionId] then
		StateService.notify(player, "Mission is not active.", "warning")
		return false
	end
	profile.activeMissions[missionId] = nil
	profile.missionCooldowns[missionId] = os.time() + Config.MissionAbandonCooldown
	DataService.markDirty(player)
	StateService.pushProfile(player)
	StateService.notify(player, "Mission abandoned.", "info")
	return true
end

function MissionService.claim(player, missionId)
	local profile = DataService.get(player)
	if not profile then
		return false
	end
	local active = profile.activeMissions[missionId]
	if not active then
		StateService.notify(player, "Mission is not active.", "warning")
		return false
	end
	local template = Missions.get(missionId)
	if not template then
		profile.activeMissions[missionId] = nil
		return false
	end
	if not active.completed then
		StateService.notify(player, "Mission objectives are not complete.", "warning")
		return false
	end
	profile.activeMissions[missionId] = nil
	profile.missionCooldowns[missionId] = os.time() + Config.MissionCooldown
	profile.stats.missions = (profile.stats.missions or 0) + 1
	EconomyService.grantRewards(player, template.cash, template.xp, template.reputation, template.title)
	DataService.markDirty(player)
	StateService.notify(player, "MISSION COMPLETE - " .. template.title, "success")
	return true
end

function MissionService.progress(player, action, payload)
	local profile = DataService.get(player)
	if not profile then
		return
	end
	local changed = false
	for missionId, active in pairs(profile.activeMissions) do
		local template = Missions.get(missionId)
		if template and not active.completed then
			for stepIndex, step in ipairs(template.steps) do
				local progress = active.steps[stepIndex]
				if progress and progress.count < step.count and step.action == action and Missions.payloadMatches(step, payload) then
					local key = tostring(payload.id or payload.unit or (tostring(payload.plant or "") .. ":" .. tostring(payload.unit or "")))
					if step.unique and progress.seen[key] then
						continue
					end
					progress.count += 1
					progress.seen[key] = true
					changed = true
					StateService.notify(player, template.title .. " - " .. step.label .. " (" .. tostring(progress.count) .. "/" .. tostring(step.count) .. ")", "info")
				end
			end
			local allComplete = true
			for stepIndex, step in ipairs(template.steps) do
				local progress = active.steps[stepIndex]
				if not progress or progress.count < step.count then
					allComplete = false
					break
				end
			end
			if allComplete then
				active.completed = true
				active.completedAt = os.time()
				changed = true
				StateService.notify(player, template.title .. " READY TO CLAIM - open the Missions app.", "success")
			end
		end
	end
	if changed then
		DataService.markDirty(player)
		StateService.pushProfile(player)
	end
end

function MissionService.getState(player)
	local profile = DataService.get(player)
	if not profile then
		return nil
	end
	return {
		active = getActiveList(profile),
		cooldowns = profile.missionCooldowns,
		max = Upgrades.maxMissionSlots(Upgrades.getLevel(profile, "mission_logistics"))
	}
end

return MissionService
