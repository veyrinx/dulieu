local DataStoreService = game:GetService("DataStoreService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local AdminConfig = require(EW.Shared.AdminConfig)
local Util = require(EW.Shared.Util)
local Shop = require(EW.Gameplay.Shop)
local Vehicles = require(EW.Gameplay.Vehicles)
local Progression = require(EW.Gameplay.Progression)
local DataService = require(script.Parent.DataService)
local StateService = require(script.Parent.StateService)
local AuditService = require(script.Parent.AuditService)

local GiftCodeService = {}

local STORE_KEY = "codes"

local store
local storeAvailable = false
local codes = {}
local loaded = false
local lastRedeem = {}

do
	local success, result = pcall(function()
		return DataStoreService:GetDataStore(AdminConfig.GiftCodeStoreName)
	end)
	if success then
		store = result
		storeAvailable = true
	else
		warn("[ElectricWorld] Giftcode DataStore unavailable; using memory storage: " .. tostring(result))
	end
end

local function normalizeCode(value)
	if type(value) ~= "string" then
		return nil
	end
	local code = string.upper(value)
	code = string.gsub(code, "^%s+", "")
	code = string.gsub(code, "%s+$", "")
	if #code < 3 or #code > 32 then
		return nil
	end
	if not string.match(code, "^[A-Z0-9_%-]+$") then
		return nil
	end
	return code
end

local function normalizeRewards(input)
	local rewards = {
		cash = math.floor(tonumber(input.cash) or 0),
		xp = math.floor(tonumber(input.xp) or 0),
		reputation = math.floor(tonumber(input.reputation) or 0)
	}
	if rewards.cash < 0 or rewards.xp < 0 or rewards.reputation < 0 then
		return nil, "INVALID_REWARD"
	end
	if rewards.cash > AdminConfig.MaxGiftCash or rewards.xp > AdminConfig.MaxGiftXp or rewards.reputation > AdminConfig.MaxGiftReputation then
		return nil, "REWARD_LIMIT"
	end
	if type(input.itemId) == "string" and #input.itemId > 0 then
		if not Shop.get(input.itemId) then
			return nil, "UNKNOWN_ITEM"
		end
		local quantity = math.floor(tonumber(input.itemQty) or 1)
		if quantity < 1 or quantity > AdminConfig.MaxItemGrant then
			return nil, "INVALID_QUANTITY"
		end
		rewards.itemId = input.itemId
		rewards.itemQty = quantity
	end
	if type(input.vehicleId) == "string" and #input.vehicleId > 0 then
		if not Vehicles.get(input.vehicleId) then
			return nil, "UNKNOWN_VEHICLE"
		end
		rewards.vehicleId = input.vehicleId
	end
	if rewards.cash == 0 and rewards.xp == 0 and rewards.reputation == 0 and not rewards.itemId and not rewards.vehicleId then
		return nil, "NO_REWARD"
	end
	return rewards
end

local function formatExpiry(entry)
	local expiresAt = tonumber(entry.expiresAt) or 0
	if expiresAt <= 0 then
		return "NEVER"
	end
	return os.date("%Y-%m-%d", expiresAt)
end

local function mutate(mutator)
	if store and storeAvailable then
		local reason
		local success, result = pcall(function()
			return store:UpdateAsync(STORE_KEY, function(current)
				local working = type(current) == "table" and Util.deepCopy(current) or {}
				local ok, nextCodes, err = mutator(working)
				if not ok then
					reason = err
					return nil
				end
				return nextCodes
			end)
		end)
		if not success then
			warn("[ElectricWorld] Giftcode store error: " .. tostring(result))
			return false, "STORE_ERROR"
		end
		if not result then
			return false, reason or "REJECTED"
		end
		codes = result
		loaded = true
		return true
	end
	local working = Util.deepCopy(codes)
	local ok, nextCodes, err = mutator(working)
	if not ok then
		return false, err
	end
	codes = nextCodes
	loaded = true
	return true
end

local function formatRewardText(rewards)
	local parts = {}
	if (rewards.cash or 0) > 0 then
		table.insert(parts, "$" .. tostring(rewards.cash))
	end
	if (rewards.xp or 0) > 0 then
		table.insert(parts, tostring(rewards.xp) .. " XP")
	end
	if (rewards.reputation or 0) > 0 then
		table.insert(parts, tostring(rewards.reputation) .. " REP")
	end
	if rewards.itemId then
		table.insert(parts, rewards.itemId .. " x" .. tostring(rewards.itemQty or 1))
	end
	if rewards.vehicleId then
		table.insert(parts, "VEHICLE " .. rewards.vehicleId)
	end
	return table.concat(parts, " + ")
end

local function applyRewards(player, rewards, code)
	local profile = DataService.get(player)
	if not profile then
		error("profile is not loaded")
	end
	local cash = math.max(0, math.floor(tonumber(rewards.cash) or 0))
	local xp = math.max(0, math.floor(tonumber(rewards.xp) or 0))
	local reputation = math.max(0, math.floor(tonumber(rewards.reputation) or 0))
	local oldLevel = Progression.getLevel(profile.xp)
	profile.cash += cash
	profile.xp += xp
	profile.reputation += reputation
	if cash > 0 then
		profile.stats.income = (profile.stats.income or 0) + cash
	end
	if rewards.itemId and Shop.get(rewards.itemId) then
		profile.inventory[rewards.itemId] = (profile.inventory[rewards.itemId] or 0) + math.max(1, math.floor(tonumber(rewards.itemQty) or 1))
	end
	if rewards.vehicleId and Vehicles.get(rewards.vehicleId) then
		profile.vehicles.owned[rewards.vehicleId] = true
	end
	local newLevel = Progression.getLevel(profile.xp)
	DataService.markDirty(player)
	StateService.pushProfile(player)
	StateService.notify(player, "GIFTCODE " .. code .. " REDEEMED - " .. formatRewardText(rewards), "success")
	if newLevel > oldLevel then
		StateService.notify(player, "LEVEL " .. tostring(newLevel) .. " REACHED - " .. Progression.titleForLevel(newLevel), "success")
	end
end

local REDEEM_ERRORS = {
	INVALID_CODE = "Invalid giftcode.",
	CODE_NOT_FOUND = "Giftcode not found.",
	CODE_INACTIVE = "Giftcode is no longer active.",
	CODE_EXPIRED = "Giftcode has expired.",
	CODE_MAX_USES = "Giftcode has been fully redeemed.",
	CODE_ALREADY_USED = "You already redeemed this giftcode.",
	STORE_ERROR = "Giftcode system is temporarily unavailable.",
	REJECTED = "Giftcode could not be redeemed.",
	GRANT_FAILED = "Giftcode could not be applied. Please contact support."
}

function GiftCodeService.init()
	if not storeAvailable then
		loaded = true
		return
	end
	local success, result = pcall(function()
		return store:GetAsync(STORE_KEY)
	end)
	if success then
		codes = type(result) == "table" and result or {}
	else
		warn("[ElectricWorld] Giftcode load failed: " .. tostring(result))
		codes = {}
	end
	loaded = true
end

function GiftCodeService.refresh()
	if not storeAvailable then
		return
	end
	local success, result = pcall(function()
		return store:GetAsync(STORE_KEY)
	end)
	if success then
		codes = type(result) == "table" and result or {}
		loaded = true
	end
end

function GiftCodeService.isStoreAvailable()
	return storeAvailable
end

function GiftCodeService.normalizeCode(value)
	return normalizeCode(value)
end

function GiftCodeService.create(actor, input)
	input = input or {}
	local code = normalizeCode(input.code)
	if not code then
		return false, "INVALID_CODE"
	end
	local rewards, rewardError = normalizeRewards(input)
	if not rewards then
		return false, rewardError
	end
	local maxUses = math.floor(tonumber(input.uses) or tonumber(input.maxUses) or 100)
	if maxUses < 1 or maxUses > AdminConfig.MaxGiftUses then
		return false, "INVALID_USES"
	end
	local days = tonumber(input.days) or 0
	if days < 0 or days > AdminConfig.MaxGiftDays then
		return false, "INVALID_DAYS"
	end
	local entry = {
		code = code,
		active = true,
		uses = 0,
		maxUses = maxUses,
		perPlayer = input.perPlayer ~= false,
		rewards = rewards,
		createdAt = os.time(),
		createdBy = actor and actor.Name or "SYSTEM",
		createdById = actor and actor.UserId or 0,
		expiresAt = days > 0 and (os.time() + math.floor(days * 86400)) or 0,
		usedBy = {}
	}
	local success, err = mutate(function(working)
		if working[code] then
			return false, "CODE_EXISTS"
		end
		working[code] = entry
		return true, working
	end)
	if not success then
		return false, err
	end
	AuditService.record(actor, "giftcode.create", code .. " " .. formatRewardText(rewards) .. " uses=" .. tostring(maxUses))
	return true, entry
end

function GiftCodeService.revoke(actor, rawCode)
	local code = normalizeCode(rawCode)
	if not code then
		return false, "INVALID_CODE"
	end
	local success, err = mutate(function(working)
		local entry = working[code]
		if not entry then
			return false, "CODE_NOT_FOUND"
		end
		entry.active = false
		return true, working
	end)
	if not success then
		return false, err
	end
	AuditService.record(actor, "giftcode.revoke", code)
	return true
end

function GiftCodeService.list()
	local list = {}
	for code, entry in pairs(codes) do
		if type(entry) == "table" then
			local used = tonumber(entry.uses) or 0
			table.insert(list, {
				code = tostring(code),
				active = entry.active ~= false,
				uses = used,
				maxUses = tonumber(entry.maxUses) or 0,
				perPlayer = entry.perPlayer ~= false,
				rewards = Util.deepCopy(entry.rewards or {}),
				createdAt = tonumber(entry.createdAt) or 0,
				createdBy = tostring(entry.createdBy or "SYSTEM"),
				expiresAt = tonumber(entry.expiresAt) or 0,
				expiryLabel = formatExpiry(entry)
			})
		end
	end
	table.sort(list, function(a, b)
		if a.active ~= b.active then
			return a.active
		end
		return (a.createdAt or 0) > (b.createdAt or 0)
	end)
	return list
end

function GiftCodeService.redeem(player, rawCode)
	if not player or not player.Parent then
		return false, "INVALID_PLAYER"
	end
	local now = os.clock()
	if now - (lastRedeem[player.UserId] or 0) < AdminConfig.CodeCooldown then
		StateService.notify(player, "Please wait before redeeming another giftcode.", "warning")
		return false, "COOLDOWN"
	end
	lastRedeem[player.UserId] = now
	local code = normalizeCode(rawCode)
	if not code then
		StateService.notify(player, REDEEM_ERRORS.INVALID_CODE, "error")
		return false, "INVALID_CODE"
	end
	local profile = DataService.get(player)
	if not profile then
		StateService.notify(player, "Profile is not ready yet.", "warning")
		return false, "PROFILE_NOT_READY"
	end
	local granted
	local reason
	local success, err = mutate(function(working)
		local entry = working[code]
		if type(entry) ~= "table" then
			reason = "CODE_NOT_FOUND"
			return false, reason
		end
		if entry.active == false then
			reason = "CODE_INACTIVE"
			return false, reason
		end
		local expiresAt = tonumber(entry.expiresAt) or 0
		if expiresAt > 0 and os.time() >= expiresAt then
			reason = "CODE_EXPIRED"
			return false, reason
		end
		local maxUses = tonumber(entry.maxUses) or 0
		if maxUses > 0 and (tonumber(entry.uses) or 0) >= maxUses then
			reason = "CODE_MAX_USES"
			return false, reason
		end
		entry.usedBy = entry.usedBy or {}
		local userIdKey = tostring(player.UserId)
		if entry.perPlayer ~= false and entry.usedBy[userIdKey] then
			reason = "CODE_ALREADY_USED"
			return false, reason
		end
		entry.usedBy[userIdKey] = os.time()
		entry.uses = (tonumber(entry.uses) or 0) + 1
		granted = Util.deepCopy(entry.rewards or {})
		return true, working
	end)
	if not success then
		if reason then
			StateService.notify(player, REDEEM_ERRORS[reason] or REDEEM_ERRORS.REJECTED, "error")
		else
			StateService.notify(player, REDEEM_ERRORS[err] or REDEEM_ERRORS.REJECTED, "error")
		end
		return false, reason or err
	end
	if type(granted) ~= "table" then
		StateService.notify(player, REDEEM_ERRORS.GRANT_FAILED, "error")
		return false, "GRANT_FAILED"
	end
	local grantSuccess, grantError = pcall(applyRewards, player, granted, code)
	if not grantSuccess then
		warn("[ElectricWorld] Giftcode reward grant failed: " .. tostring(grantError))
		mutate(function(working)
			local entry = working[code]
			if type(entry) == "table" then
				entry.usedBy = entry.usedBy or {}
				entry.usedBy[tostring(player.UserId)] = nil
				entry.uses = math.max(0, (tonumber(entry.uses) or 1) - 1)
			end
			return true, working
		end)
		StateService.notify(player, REDEEM_ERRORS.GRANT_FAILED, "error")
		return false, "GRANT_FAILED"
	end
	AuditService.record(player, "giftcode.redeem", code)
	return true, granted
end

return GiftCodeService
