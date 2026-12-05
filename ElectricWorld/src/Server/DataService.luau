local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Config = require(EW.Shared.Config)
local Util = require(EW.Shared.Util)
local Vehicles = require(EW.Gameplay.Vehicles)
local Upgrades = require(EW.Gameplay.Upgrades)

local DataService = {}

local store
local storeAvailable = false
do
	local success, result = pcall(function()
		return DataStoreService:GetDataStore(Config.DataStoreName)
	end)
	if success then
		store = result
		storeAvailable = true
	else
		warn("[ElectricWorld] DataStore unavailable; profiles will use in-memory storage: " .. tostring(result))
	end
end

local profiles = {}
local dirty = {}
local loaded = {}

local function defaultProfile()
	return {
		schemaVersion = Config.DataSchemaVersion,
		cash = Config.StartingCash,
		xp = 0,
		reputation = 0,
		job = nil,
		clockedIn = false,
		shiftStarted = 0,
		inventory = Util.deepCopy(Config.DefaultInventory),
		upgrades = Upgrades.sanitizeLevels(nil),
		vehicles = {
			owned = {
				cadet = true
			},
			active = Vehicles.StarterId
		},
		activeMissions = {},
		missionCooldowns = {},
		stats = {
			missions = 0,
			repairs = 0,
			inspections = 0,
			income = 0,
			shifts = 0,
			upgrades = 0
		},
		companyId = nil,
		settings = {
			notifications = true,
			sfx = true,
			music = true,
			language = "auto"
		},
		activity = {},
		joinedAt = os.time(),
		lastSeen = os.time(),
		lastPosition = nil
	}
end

local function sanitizeProfile(profile)
	if type(profile.cash) ~= "number" then
		profile.cash = Config.StartingCash
	end
	profile.cash = math.max(0, math.floor(profile.cash))
	if type(profile.xp) ~= "number" then
		profile.xp = 0
	end
	profile.xp = math.max(0, math.floor(profile.xp))
	if type(profile.reputation) ~= "number" then
		profile.reputation = 0
	end
	if type(profile.inventory) ~= "table" then
		profile.inventory = Util.deepCopy(Config.DefaultInventory)
	end
	profile.upgrades = Upgrades.sanitizeLevels(profile.upgrades)
	if type(profile.vehicles) ~= "table" then
		profile.vehicles = { owned = { cadet = true }, active = Vehicles.StarterId }
	end
	if type(profile.vehicles.owned) ~= "table" then
		profile.vehicles.owned = { cadet = true }
	end
	if not profile.vehicles.owned[Vehicles.StarterId] then
		profile.vehicles.owned[Vehicles.StarterId] = true
	end
	if type(profile.vehicles.active) ~= "string" or not profile.vehicles.owned[profile.vehicles.active] then
		profile.vehicles.active = Vehicles.StarterId
	end
	if type(profile.activeMissions) ~= "table" then
		profile.activeMissions = {}
	end
	if type(profile.missionCooldowns) ~= "table" then
		profile.missionCooldowns = {}
	end
	if type(profile.stats) ~= "table" then
		profile.stats = {}
	end
	if type(profile.settings) ~= "table" then
		profile.settings = {}
	end
	if type(profile.settings.notifications) ~= "boolean" then
		profile.settings.notifications = true
	end
	if type(profile.settings.sfx) ~= "boolean" then
		profile.settings.sfx = true
	end
	if type(profile.settings.music) ~= "boolean" then
		profile.settings.music = true
	end
	if profile.settings.language ~= "en" and profile.settings.language ~= "vi" then
		profile.settings.language = "auto"
	end
	profile.clockedIn = false
	profile.shiftStarted = 0
	profile.lastSeen = os.time()
	return profile
end

function DataService.get(player)
	if not player then
		return nil
	end
	return profiles[player.UserId]
end

function DataService.isLoaded(player)
	return loaded[player.UserId] == true
end

function DataService.markDirty(player)
	if player then
		dirty[player.UserId] = true
	end
end

function DataService.load(player)
	local key = "Player_" .. player.UserId
	if not storeAvailable then
		local profile = defaultProfile()
		profiles[player.UserId] = profile
		loaded[player.UserId] = true
		dirty[player.UserId] = true
		return profile
	end
	local success, result
	for attempt = 1, Config.DataRetries do
		success, result = pcall(function()
			return store:GetAsync(key)
		end)
		if success then
			break
		end
		task.wait(attempt * 0.8)
	end
	local profile
	if success and type(result) == "table" then
		profile = Util.mergeDefaults(defaultProfile(), result)
	else
		profile = defaultProfile()
		if not success then
			warn("[ElectricWorld] Profile load failed for " .. player.Name .. ": " .. tostring(result))
		end
	end
	profile = sanitizeProfile(profile)
	profiles[player.UserId] = profile
	loaded[player.UserId] = true
	dirty[player.UserId] = true
	return profile
end

function DataService.save(player, force)
	local profile = profiles[player.UserId]
	if not profile then
		return false
	end
	if not force and not dirty[player.UserId] then
		return true
	end
	if not storeAvailable then
		dirty[player.UserId] = nil
		return true
	end
	profile.lastSeen = os.time()
	local success, result = pcall(function()
		store:SetAsync("Player_" .. player.UserId, Util.deepCopy(profile))
	end)
	if success then
		dirty[player.UserId] = nil
	else
		warn("[ElectricWorld] Profile save failed for " .. player.Name .. ": " .. tostring(result))
	end
	return success
end

function DataService.release(player)
	profiles[player.UserId] = nil
	dirty[player.UserId] = nil
	loaded[player.UserId] = nil
end

function DataService.saveAll()
	for _, player in ipairs(Players:GetPlayers()) do
		if profiles[player.UserId] then
			DataService.save(player, true)
		end
	end
end

return DataService
