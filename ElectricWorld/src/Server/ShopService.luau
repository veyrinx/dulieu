local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Shop = require(EW.Gameplay.Shop)
local Progression = require(EW.Gameplay.Progression)
local DataService = require(script.Parent.DataService)
local StateService = require(script.Parent.StateService)
local EconomyService = require(script.Parent.EconomyService)
local GridService = require(script.Parent.GridService)

local ShopService = {}

function ShopService.buy(player, itemId)
	local profile = DataService.get(player)
	if not profile then
		return false
	end
	local item = Shop.get(itemId)
	if not item then
		StateService.notify(player, "Unknown item.", "error")
		return false
	end
	local level = Progression.getLevel(profile.xp)
	if level < item.minLevel then
		StateService.notify(player, item.name .. " requires level " .. tostring(item.minLevel) .. ".", "error")
		return false
	end
	profile.inventory[itemId] = profile.inventory[itemId] or 0
	if item.kind ~= "consumable" and profile.inventory[itemId] > 0 then
		StateService.notify(player, "You already own " .. item.name .. ".", "warning")
		return false
	end
	if profile.cash < item.price then
		StateService.notify(player, "Not enough cash for " .. item.name .. ".", "error")
		return false
	end
	local success = EconomyService.spendCash(player, item.price, "Purchase: " .. item.name)
	if not success then
		return false
	end
	profile.inventory[itemId] += 1
	DataService.markDirty(player)
	StateService.pushProfile(player)
	StateService.notify(player, "PURCHASED " .. item.name .. " for $" .. tostring(item.price), "success")
	return true
end

function ShopService.use(player, itemId)
	local profile = DataService.get(player)
	if not profile then
		return false
	end
	local item = Shop.get(itemId)
	if not item then
		StateService.notify(player, "Unknown item.", "error")
		return false
	end
	local count = profile.inventory[itemId] or 0
	if count <= 0 then
		StateService.notify(player, "You do not have " .. item.name .. ".", "warning")
		return false
	end
	if itemId == "repair_kit" then
		if not GridService.repairNearestFault(player) then
			return false
		end
	elseif itemId == "coffee" then
		EconomyService.addXp(player, 60, "Volt Coffee", true)
		StateService.notify(player, "+60 XP from Volt Coffee", "success")
	else
		StateService.notify(player, item.name .. " is equipped automatically.", "info")
		return false
	end
	profile.inventory[itemId] -= 1
	if profile.inventory[itemId] <= 0 then
		profile.inventory[itemId] = nil
	end
	DataService.markDirty(player)
	StateService.pushProfile(player)
	return true
end

return ShopService
