local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local AdminConfig = require(EW.Shared.AdminConfig)
local Util = require(EW.Shared.Util)
local Progression = require(EW.Gameplay.Progression)
local Shop = require(EW.Gameplay.Shop)
local Vehicles = require(EW.Gameplay.Vehicles)
local DataService = require(script.Parent.DataService)
local StateService = require(script.Parent.StateService)
local GiftCodeService = require(script.Parent.GiftCodeService)
local AuditService = require(script.Parent.AuditService)

local AdminService = {}

local started = false
local lastCommand = {}

local CREATE_ERRORS = {
	INVALID_CODE = "Invalid giftcode format.",
	CODE_EXISTS = "That giftcode already exists.",
	INVALID_REWARD = "Reward values must be positive.",
	REWARD_LIMIT = "Reward value exceeds the admin limit.",
	UNKNOWN_ITEM = "Unknown item id.",
	UNKNOWN_VEHICLE = "Unknown vehicle id.",
	INVALID_QUANTITY = "Invalid item quantity.",
	NO_REWARD = "Giftcode needs at least one reward.",
	INVALID_USES = "Invalid use limit.",
	INVALID_DAYS = "Invalid expiry days.",
	STORE_ERROR = "Giftcode storage is unavailable.",
	REJECTED = "Giftcode could not be created."
}

local GRANT_ERRORS = {
	TARGET_NOT_FOUND = "Player is not online.",
	PROFILE_NOT_READY = "Player profile is not ready.",
	INVALID_AMOUNT = "Invalid grant amount.",
	NOTHING_TO_GRANT = "No reward values were provided.",
	UNKNOWN_ITEM = "Unknown item id.",
	UNKNOWN_VEHICLE = "Unknown vehicle id.",
	LIMIT = "Grant exceeds the configured admin limit."
}

local function notify(player, message, kind)
	StateService.notify(player, message, kind or "info")
end

local function findPlayer(name)
	if type(name) ~= "string" or #name == 0 then
		return nil
	end
	local exact = Players:FindFirstChild(name)
	if exact and exact:IsA("Player") then
		return exact
	end
	local lower = string.lower(name)
	for _, player in ipairs(Players:GetPlayers()) do
		if string.lower(player.Name) == lower then
			return player
		end
	end
	return nil
end

local function playerList()
	local list = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local profile = DataService.get(player)
		if profile then
			table.insert(list, {
				name = player.Name,
				userId = player.UserId,
				cash = profile.cash,
				level = Progression.getLevel(profile.xp),
				job = profile.job or "Unemployed"
			})
		end
	end
	table.sort(list, function(a, b)
		return string.lower(a.name) < string.lower(b.name)
	end)
	return list
end

local function buildState(player)
	local role = AdminConfig.roleFor(player)
	if not role then
		return nil
	end
	return {
		role = role,
		roleLabel = AdminConfig.RoleLabels[role] or string.upper(role),
		mutating = AdminConfig.hasRole(role, "admin"),
		storeAvailable = GiftCodeService.isStoreAvailable(),
		codes = GiftCodeService.list(),
		players = playerList(),
		audit = AuditService.getRecent(10)
	}
end

function AdminService.getRole(player)
	return AdminConfig.roleFor(player)
end

function AdminService.pushState(player)
	if not player or not player.Parent then
		return
	end
	local role = AdminConfig.roleFor(player)
	if not role then
		return
	end
	task.spawn(function()
		GiftCodeService.refresh()
		local state = buildState(player)
		if state then
			StateService.push(player, "Admin", state)
		end
	end)
end

local function formatGrantSummary(payload)
	local parts = {}
	if (payload.cash or 0) > 0 then
		table.insert(parts, "$" .. tostring(payload.cash))
	end
	if (payload.xp or 0) > 0 then
		table.insert(parts, tostring(payload.xp) .. " XP")
	end
	if (payload.reputation or 0) > 0 then
		table.insert(parts, tostring(payload.reputation) .. " REP")
	end
	if payload.itemId then
		table.insert(parts, payload.itemId .. " x" .. tostring(payload.itemQty or 1))
	end
	if payload.vehicleId then
		table.insert(parts, "VEHICLE " .. payload.vehicleId)
	end
	return table.concat(parts, " + ")
end

function AdminService.grant(actor, targetName, payload)
	local target = findPlayer(targetName)
	if not target then
		return false, "TARGET_NOT_FOUND"
	end
	local profile = DataService.get(target)
	if not profile then
		return false, "PROFILE_NOT_READY"
	end
	payload = payload or {}
	local cash = math.floor(tonumber(payload.cash) or 0)
	local xp = math.floor(tonumber(payload.xp) or 0)
	local reputation = math.floor(tonumber(payload.reputation) or 0)
	if cash < 0 or xp < 0 or reputation < 0 then
		return false, "INVALID_AMOUNT"
	end
	if cash > AdminConfig.MaxCashGrant or xp > AdminConfig.MaxXpGrant or reputation > AdminConfig.MaxGiftReputation then
		return false, "LIMIT"
	end
	local itemId = payload.itemId
	if type(itemId) == "string" then
		itemId = string.gsub(itemId, "^%s+", "")
		itemId = string.gsub(itemId, "%s+$", "")
		if itemId == "" then
			itemId = nil
		end
	end
	local itemQty = math.floor(tonumber(payload.itemQty) or 1)
	if itemId then
		if not Shop.get(itemId) then
			return false, "UNKNOWN_ITEM"
		end
		if itemQty < 1 or itemQty > AdminConfig.MaxItemGrant then
			return false, "LIMIT"
		end
	end
	local vehicleId = payload.vehicleId
	if type(vehicleId) == "string" then
		vehicleId = string.gsub(vehicleId, "^%s+", "")
		vehicleId = string.gsub(vehicleId, "%s+$", "")
		if vehicleId == "" then
			vehicleId = nil
		end
	end
	if vehicleId and not Vehicles.get(vehicleId) then
		return false, "UNKNOWN_VEHICLE"
	end
	if cash == 0 and xp == 0 and reputation == 0 and not itemId and not vehicleId then
		return false, "NOTHING_TO_GRANT"
	end
	local oldLevel = Progression.getLevel(profile.xp)
	profile.cash += cash
	profile.xp += xp
	profile.reputation += reputation
	if cash > 0 then
		profile.stats.income = (profile.stats.income or 0) + cash
	end
	if itemId then
		profile.inventory[itemId] = (profile.inventory[itemId] or 0) + itemQty
	end
	if vehicleId then
		profile.vehicles.owned[vehicleId] = true
	end
	local newLevel = Progression.getLevel(profile.xp)
	DataService.markDirty(target)
	StateService.pushProfile(target)
	local summary = formatGrantSummary({
		cash = cash,
		xp = xp,
		reputation = reputation,
		itemId = itemId,
		itemQty = itemQty,
		vehicleId = vehicleId
	})
	StateService.notify(target, "ADMIN GRANT - " .. summary, "success")
	if newLevel > oldLevel then
		StateService.notify(target, "LEVEL " .. tostring(newLevel) .. " REACHED - " .. Progression.titleForLevel(newLevel), "success")
	end
	AuditService.record(actor, "admin.grant", target.Name .. " // " .. summary)
	return true, summary
end

function AdminService.createCode(actor, payload)
	return GiftCodeService.create(actor, payload)
end

function AdminService.revokeCode(actor, code)
	return GiftCodeService.revoke(actor, code)
end

function AdminService.announce(actor, message)
	local clean = Util.sanitizeText(message, 200)
	clean = string.gsub(clean, "^%s+", "")
	clean = string.gsub(clean, "%s+$", "")
	if #clean < 2 then
		return false, "INVALID_MESSAGE"
	end
	StateService.notifyAll("ANNOUNCEMENT // " .. clean, "info")
	AuditService.record(actor, "admin.announce", clean)
	return true, clean
end

function AdminService.kick(actor, targetName, reason)
	local target = findPlayer(targetName)
	if not target then
		return false, "TARGET_NOT_FOUND"
	end
	local cleanReason = Util.sanitizeText(reason or "", 120)
	cleanReason = string.gsub(cleanReason, "^%s+", "")
	cleanReason = string.gsub(cleanReason, "%s+$", "")
	if #cleanReason < 2 then
		cleanReason = "Removed by Vieture Studio staff"
	end
	AuditService.record(actor, "admin.kick", target.Name .. " // " .. cleanReason)
	target:Kick("ELECTRIC WORLD // " .. cleanReason)
	return true, target.Name
end

function AdminService.handleAction(player, action, payload)
	local role = AdminConfig.roleFor(player)
	if not role then
		return false
	end
	if action == "RequestAdminState" then
		AdminService.pushState(player)
		return true
	end
	if not AdminConfig.hasRole(role, "admin") then
		notify(player, "ADMIN ROLE REQUIRED.", "error")
		return true
	end
	if action == "AdminCreateCode" then
		local success, result = AdminService.createCode(player, payload)
		if success then
			notify(player, "GIFTCODE CREATED // " .. result.code, "success")
		else
			notify(player, CREATE_ERRORS[result] or tostring(result), "error")
		end
		AdminService.pushState(player)
		return true
	elseif action == "AdminRevokeCode" then
		local success, result = AdminService.revokeCode(player, payload.code)
		if success then
			notify(player, "GIFTCODE REVOKED // " .. tostring(payload.code), "info")
		else
			notify(player, "GIFTCODE REVOKE FAILED // " .. tostring(result), "error")
		end
		AdminService.pushState(player)
		return true
	elseif action == "AdminGrant" then
		local success, result = AdminService.grant(player, payload.target, payload)
		if success then
			notify(player, "GRANT SENT // " .. tostring(payload.target) .. " // " .. result, "success")
		else
			notify(player, GRANT_ERRORS[result] or tostring(result), "error")
		end
		AdminService.pushState(player)
		return true
	elseif action == "AdminAnnounce" then
		local success, result = AdminService.announce(player, payload.message)
		if success then
			notify(player, "ANNOUNCEMENT SENT.", "success")
		else
			notify(player, "ANNOUNCEMENT FAILED.", "error")
		end
		AdminService.pushState(player)
		return true
	elseif action == "AdminKick" then
		local success, result = AdminService.kick(player, payload.target, payload.reason)
		if success then
			notify(player, "PLAYER KICKED // " .. tostring(result), "warning")
		else
			notify(player, GRANT_ERRORS[result] or tostring(result), "error")
		end
		AdminService.pushState(player)
		return true
	end
	return false
end

local function commandHelp(player)
	notify(player, "ADMIN COMMANDS // !code create CODE cash=1000 xp=500 uses=100 days=30 item=coffee qty=1 vehicle=ranger // !code revoke CODE // !code list // !give Player cash 500 // !give Player xp 500 // !give Player item coffee 2 // !give Player vehicle ranger // !announce message // !kick Player reason", "info")
end

local function parseOptions(tokens, startIndex)
	local options = {}
	for index = startIndex, #tokens do
		local key, value = string.match(tokens[index], "^([%w_]+)=(.+)$")
		if key then
			options[string.lower(key)] = value
		end
	end
	return options
end

local function handleCodeCommand(player, tokens, message)
	local subcommand = string.lower(tokens[2] or "")
	if subcommand == "create" then
		local code = tokens[3]
		local options = parseOptions(tokens, 4)
		local success, result = AdminService.createCode(player, {
			code = code,
			cash = tonumber(options.cash) or 0,
			xp = tonumber(options.xp) or 0,
			reputation = tonumber(options.rep) or tonumber(options.reputation) or 0,
			uses = tonumber(options.uses) or tonumber(options.maxuses) or 100,
			days = tonumber(options.days) or 0,
			itemId = options.item,
			itemQty = tonumber(options.qty) or 1,
			vehicleId = options.vehicle
		})
		if success then
			notify(player, "GIFTCODE CREATED // " .. result.code, "success")
		else
			notify(player, CREATE_ERRORS[result] or tostring(result), "error")
		end
		AdminService.pushState(player)
		return
	elseif subcommand == "revoke" then
		local success, result = AdminService.revokeCode(player, tokens[3])
		if success then
			notify(player, "GIFTCODE REVOKED // " .. tostring(tokens[3]), "info")
		else
			notify(player, "GIFTCODE REVOKE FAILED // " .. tostring(result), "error")
		end
		AdminService.pushState(player)
		return
	elseif subcommand == "list" then
		local list = GiftCodeService.list()
		local lines = {}
		for index, entry in ipairs(list) do
			if index > 5 then
				break
			end
			table.insert(lines, string.format("%s %s %d/%d", entry.code, entry.active and "ON" or "OFF", entry.uses, entry.maxUses))
		end
		if #lines == 0 then
			notify(player, "NO GIFTCODES CREATED.", "info")
		else
			notify(player, "GIFTCODES // " .. table.concat(lines, " // "), "info")
		end
		return
	end
	commandHelp(player)
end

local function handleGiveCommand(player, tokens)
	local targetName = tokens[2]
	local kind = string.lower(tokens[3] or "")
	local value = tokens[4]
	local payload = {}
	if kind == "cash" then
		payload.cash = tonumber(value) or 0
	elseif kind == "xp" then
		payload.xp = tonumber(value) or 0
	elseif kind == "rep" or kind == "reputation" then
		payload.reputation = tonumber(value) or 0
	elseif kind == "item" then
		payload.itemId = value
		payload.itemQty = tonumber(tokens[5]) or 1
	elseif kind == "vehicle" then
		payload.vehicleId = value
	else
		notify(player, "USAGE // !give Player cash 500 // !give Player item coffee 2 // !give Player vehicle ranger", "warning")
		return
	end
	local success, result = AdminService.grant(player, targetName, payload)
	if success then
		notify(player, "GRANT SENT // " .. tostring(targetName) .. " // " .. result, "success")
	else
		notify(player, GRANT_ERRORS[result] or tostring(result), "error")
	end
	AdminService.pushState(player)
end

function AdminService.handleCommand(player, rawMessage)
	if type(rawMessage) ~= "string" then
		return false
	end
	local message = string.gsub(rawMessage, "^%s+", "")
	message = string.gsub(message, "%s+$", "")
	local tokens = {}
	for token in string.gmatch(message, "%S+") do
		table.insert(tokens, token)
	end
	local command = string.lower(tokens[1] or "")
	if command == "!id" or command == "!adminid" then
		local role = AdminConfig.roleFor(player)
		local text = "YOUR USER ID // " .. tostring(player.UserId)
		if role then
			text ..= " // ROLE // " .. string.upper(role)
		end
		notify(player, text, "info")
		return true
	elseif command == "!redeem" then
		if tokens[2] then
			GiftCodeService.redeem(player, tokens[2])
		else
			notify(player, "USAGE // !redeem CODE", "warning")
		end
		return true
	elseif command ~= "!admin" and command ~= "!code" and command ~= "!give" and command ~= "!announce" and command ~= "!kick" then
		return false
	end
	local now = os.clock()
	if now - (lastCommand[player.UserId] or 0) < 0.4 then
		return true
	end
	lastCommand[player.UserId] = now
	local role = AdminConfig.roleFor(player)
	if not role then
		notify(player, "You do not have admin access.", "error")
		return true
	end
	if command == "!admin" then
		commandHelp(player)
		return true
	end
	if not AdminConfig.hasRole(role, "admin") then
		notify(player, "ADMIN ROLE REQUIRED.", "error")
		return true
	end
	if command == "!code" then
		handleCodeCommand(player, tokens, message)
	elseif command == "!give" then
		handleGiveCommand(player, tokens)
	elseif command == "!announce" then
		local content = string.sub(message, 11)
		local success = AdminService.announce(player, content)
		if success then
			notify(player, "ANNOUNCEMENT SENT.", "success")
		else
			notify(player, "ANNOUNCEMENT FAILED.", "error")
		end
		AdminService.pushState(player)
	elseif command == "!kick" then
		local reason = table.concat(tokens, " ", 3)
		local success, result = AdminService.kick(player, tokens[2], reason)
		if success then
			notify(player, "PLAYER KICKED // " .. tostring(result), "warning")
		else
			notify(player, GRANT_ERRORS[result] or tostring(result), "error")
		end
		AdminService.pushState(player)
	end
	return true
end

function AdminService.start()
	if started then
		return
	end
	started = true
	local function connect(player)
		player.Chatted:Connect(function(message)
			AdminService.handleCommand(player, message)
		end)
	end
	for _, player in ipairs(Players:GetPlayers()) do
		connect(player)
	end
	Players.PlayerAdded:Connect(connect)
end

return AdminService
