local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Progression = require(EW.Gameplay.Progression)
local Upgrades = require(EW.Gameplay.Upgrades)
local DataService = require(script.Parent.DataService)
local StateService = require(script.Parent.StateService)

local EconomyService = {}

local ACTIVITY_LIMIT = 6

local function clampMoney(amount)
	local rounded = math.floor(tonumber(amount) or 0)
	if rounded ~= rounded then
		return 0
	end
	return rounded
end

function EconomyService.getCashMultiplier(profile)
	local multiplier = 1
	local inventory = profile.inventory or {}
	local scannerCount = inventory.diagnostic_scanner or 0
	if scannerCount > 0 then
		multiplier += 0.1
	end
	multiplier += Upgrades.cashBonus(Upgrades.getLevel(profile, "field_negotiation"))
	return multiplier
end

function EconomyService.getXpMultiplier(profile)
	local multiplier = 1
	local inventory = profile.inventory or {}
	local notebookCount = inventory.research_notebook or 0
	if notebookCount > 0 then
		multiplier += 0.08
	end
	multiplier += Upgrades.xpBonus(Upgrades.getLevel(profile, "efficiency_training"))
	return multiplier
end

function EconomyService.getSalaryMultiplier(profile)
	local multiplier = 1
	local inventory = profile.inventory or {}
	local gloveCount = inventory.insulated_gloves or 0
	if gloveCount > 0 then
		multiplier += 0.06
	end
	multiplier += Upgrades.salaryBonus(Upgrades.getLevel(profile, "safety_certification"))
	return multiplier
end

function EconomyService.log(profile, message)
	local activity = profile.activity
	table.insert(activity, 1, {
		message = message,
		timestamp = os.time()
	})
	while #activity > ACTIVITY_LIMIT do
		table.remove(activity)
	end
end

function EconomyService.addCash(player, amount, reason, silent)
	local profile = DataService.get(player)
	if not profile then
		return false
	end
	local value = clampMoney(amount)
	if value == 0 then
		return false
	end
	profile.cash = math.max(0, profile.cash + value)
	if value > 0 then
		profile.stats.income = (profile.stats.income or 0) + value
	end
	if reason then
		EconomyService.log(profile, (reason or "Payment") .. (value >= 0 and " +$" or " -$") .. tostring(math.abs(value)))
	end
	DataService.markDirty(player)
	if not silent then
		StateService.pushProfile(player)
		StateService.notify(player, (value >= 0 and "+" or "-") .. "$" .. tostring(math.abs(value)) .. " " .. tostring(reason or ""), value >= 0 and "success" or "warning")
	end
	return true
end

function EconomyService.spendCash(player, amount, reason)
	local profile = DataService.get(player)
	if not profile then
		return false, "PROFILE_NOT_READY"
	end
	local value = clampMoney(amount)
	if value <= 0 then
		return false, "INVALID_AMOUNT"
	end
	if profile.cash < value then
		return false, "NOT_ENOUGH_CASH"
	end
	profile.cash -= value
	EconomyService.log(profile, tostring(reason or "Purchase") .. " -$" .. tostring(value))
	DataService.markDirty(player)
	StateService.pushProfile(player)
	return true
end

function EconomyService.addXp(player, amount, reason, silent)
	local profile = DataService.get(player)
	if not profile then
		return 0
	end
	local value = math.max(0, math.floor((tonumber(amount) or 0) * EconomyService.getXpMultiplier(profile)))
	if value <= 0 then
		return 0
	end
	local oldLevel = Progression.getLevel(profile.xp)
	profile.xp += value
	local newLevel = Progression.getLevel(profile.xp)
	if reason then
		EconomyService.log(profile, (reason or "XP") .. " +" .. tostring(value) .. " XP")
	end
	DataService.markDirty(player)
	if not silent then
		StateService.pushProfile(player)
		StateService.notify(player, "+" .. tostring(value) .. " XP " .. tostring(reason or ""), "info")
	end
	if newLevel > oldLevel then
		StateService.notify(player, "LEVEL " .. tostring(newLevel) .. " REACHED - " .. Progression.titleForLevel(newLevel), "success")
		EconomyService.log(profile, "Reached level " .. tostring(newLevel))
	end
	return value
end

function EconomyService.addReputation(player, amount, reason)
	local profile = DataService.get(player)
	if not profile then
		return
	end
	local value = math.max(0, math.floor(tonumber(amount) or 0))
	profile.reputation += value
	if value > 0 then
		EconomyService.log(profile, (reason or "Reputation") .. " +" .. tostring(value) .. " REP")
		DataService.markDirty(player)
	end
end

function EconomyService.grantRewards(player, cash, xp, reputation, reason)
	local profile = DataService.get(player)
	if not profile then
		return
	end
	local finalCash = math.max(0, math.floor((cash or 0) * EconomyService.getCashMultiplier(profile)))
	local finalXp = math.max(0, math.floor((xp or 0) * EconomyService.getXpMultiplier(profile)))
	local oldLevel = Progression.getLevel(profile.xp)
	profile.cash += finalCash
	profile.xp += finalXp
	profile.reputation += math.max(0, math.floor(reputation or 0))
	profile.stats.income = (profile.stats.income or 0) + finalCash
	local newLevel = Progression.getLevel(profile.xp)
	EconomyService.log(profile, (reason or "Reward") .. " +$" .. tostring(finalCash) .. " +" .. tostring(finalXp) .. " XP")
	DataService.markDirty(player)
	StateService.pushProfile(player)
	StateService.notify(player, tostring(reason or "Reward") .. " +$" .. tostring(finalCash) .. " / +" .. tostring(finalXp) .. " XP", "success")
	if newLevel > oldLevel then
		StateService.notify(player, "LEVEL " .. tostring(newLevel) .. " REACHED - " .. Progression.titleForLevel(newLevel), "success")
		EconomyService.log(profile, "Reached level " .. tostring(newLevel))
		StateService.pushProfile(player)
	end
end

return EconomyService
