local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Progression = require(EW.Gameplay.Progression)
local Jobs = require(EW.Gameplay.Jobs)
local DataService = require(script.Parent.DataService)

local StateService = {}

local remotes

local function getEvent(name)
	if not remotes then
		local folder = ReplicatedStorage:FindFirstChild("Remotes")
		if not folder then
			return nil
		end
		remotes = folder
	end
	return remotes:FindFirstChild(name)
end

function StateService.setRemotes(folder)
	remotes = folder
end

function StateService.push(player, topic, payload)
	local event = getEvent("State")
	if event and player and player.Parent then
		local success, err = pcall(function()
			event:FireClient(player, topic, payload)
		end)
		if not success then
			warn("[ElectricWorld] State push failed: " .. tostring(err))
		end
	end
end

function StateService.pushAll(topic, payload)
	local event = getEvent("State")
	if event then
		event:FireAllClients(topic, payload)
	end
end

function StateService.notify(player, message, kind)
	local event = getEvent("Notify")
	if event and player and player.Parent then
		event:FireClient(player, {
			message = message,
			kind = kind or "info",
			timestamp = os.time()
		})
	end
end

function StateService.notifyAll(message, kind)
	local event = getEvent("Notify")
	if event then
		event:FireAllClients({
			message = message,
			kind = kind or "info",
			timestamp = os.time()
		})
	end
end

function StateService.serializeProfile(profile, userId)
	local progress = Progression.getProgress(profile.xp)
	local jobDefinition = profile.job and Jobs.get(profile.job) or nil
	return {
		userId = userId,
		cash = profile.cash,
		xp = profile.xp,
		level = progress.level,
		xpInLevel = progress.xp,
		xpNeeded = progress.needed,
		xpProgress = progress.progress,
		title = Progression.titleForLevel(progress.level),
		reputation = profile.reputation,
		job = profile.job,
		jobName = jobDefinition and jobDefinition.name or "Unemployed",
		jobColor = jobDefinition and jobDefinition.color or nil,
		jobPay = jobDefinition and jobDefinition.pay or 0,
		clockedIn = profile.clockedIn,
		inventory = profile.inventory,
		upgrades = profile.upgrades,
		vehicles = profile.vehicles,
		activeMissions = profile.activeMissions,
		missionCooldowns = profile.missionCooldowns,
		stats = profile.stats,
		companyId = profile.companyId,
		settings = profile.settings,
		activity = profile.activity,
		joinedAt = profile.joinedAt
	}
end

function StateService.pushProfile(player)
	local profile = DataService.get(player)
	if not profile then
		return
	end
	StateService.push(player, "Profile", StateService.serializeProfile(profile, player.UserId))
end

function StateService.pushProfiles()
	for _, player in ipairs(Players:GetPlayers()) do
		if DataService.isLoaded(player) then
			StateService.pushProfile(player)
		end
	end
end

return StateService
