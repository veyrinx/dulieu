local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Config = require(EW.Shared.Config)
local Util = require(EW.Shared.Util)
local CompanyProjects = require(EW.Gameplay.CompanyProjects)
local Progression = require(EW.Gameplay.Progression)
local DataService = require(script.Parent.DataService)
local StateService = require(script.Parent.StateService)
local EconomyService = require(script.Parent.EconomyService)

local CompanyService = {}

local store
local storeAvailable = false
do
	local success, result = pcall(function()
		return DataStoreService:GetDataStore(Config.CompanyStoreName)
	end)
	if success then
		store = result
		storeAvailable = true
	else
		warn("[ElectricWorld] Company DataStore unavailable; companies will use in-memory storage: " .. tostring(result))
	end
end

local companies = {}
local dirty = false
local loaded = false

local function saveCompanies(force)
	if not force and not dirty then
		return
	end
	if not storeAvailable then
		dirty = false
		return
	end
	local success, result = pcall(function()
		store:SetAsync("CompaniesV1", Util.deepCopy(companies))
	end)
	if success then
		dirty = false
	else
		warn("[ElectricWorld] Company save failed: " .. tostring(result))
	end
end

local function markDirty()
	dirty = true
end

local function findCompanyByName(name)
	local lowered = string.lower(tostring(name or ""))
	for _, company in pairs(companies) do
		if string.lower(company.name) == lowered then
			return company
		end
	end
	return nil
end

local function findCompanyForPlayer(player)
	local profile = DataService.get(player)
	if not profile or not profile.companyId then
		return nil
	end
	return companies[profile.companyId]
end

local function serializeCompany(company, viewer)
	local members = {}
	for userId, member in pairs(company.members) do
		local onlinePlayer = Players:GetPlayerByUserId(userId)
		table.insert(members, {
			userId = userId,
			name = member.name,
			rank = member.rank,
			contribution = member.contribution or 0,
			joinedAt = member.joinedAt,
			online = onlinePlayer ~= nil
		})
	end
	table.sort(members, function(a, b)
		if a.rank ~= b.rank then
			return a.rank == "CEO"
		end
		return (a.contribution or 0) > (b.contribution or 0)
	end)
	local projects = {}
	for _, projectId in ipairs(CompanyProjects.Order) do
		local definition = CompanyProjects.get(projectId)
		local saved = company.projects[projectId] or { progress = 0, completed = false }
		table.insert(projects, {
			id = projectId,
			name = definition.name,
			description = definition.description,
			required = definition.required,
			minLevel = definition.minLevel,
			rewardCash = definition.rewardCash,
			rewardXp = definition.rewardXp,
			rewardReputation = definition.rewardReputation,
			progress = saved.progress or 0,
			completed = saved.completed or false
		})
	end
	local chat = {}
	local startIndex = math.max(1, #company.chat - Config.CompanyChatLimit + 1)
	for index = startIndex, #company.chat do
		table.insert(chat, company.chat[index])
	end
	local myRank = company.members[viewer.UserId] and company.members[viewer.UserId].rank or "MEMBER"
	return {
		id = company.id,
		name = company.name,
		tag = company.tag,
		ownerId = company.ownerId,
		ownerName = company.ownerName,
		createdAt = company.createdAt,
		treasury = company.treasury,
		reputation = company.reputation,
		members = members,
		projects = projects,
		chat = chat,
		myRank = myRank,
		maxMembers = Config.CompanyMaxMembers,
		contributionPresets = Config.CompanyContributionPresets
	}
end

local function pushCompanyToMembers(company)
	for userId in pairs(company.members) do
		local player = Players:GetPlayerByUserId(userId)
		if player then
			StateService.push(player, "Company", serializeCompany(company, player))
		end
	end
end

function CompanyService.init()
	if not storeAvailable then
		companies = {}
		loaded = true
		return
	end
	local success, result
	for attempt = 1, Config.DataRetries do
		success, result = pcall(function()
			return store:GetAsync("CompaniesV1")
		end)
		if success then
			break
		end
		task.wait(attempt * 0.8)
	end
	if success and type(result) == "table" then
		companies = result
	else
		companies = {}
		if not success then
			warn("[ElectricWorld] Company load failed: " .. tostring(result))
		end
	end
	for _, company in pairs(companies) do
		company.projects = company.projects or {}
		company.chat = company.chat or {}
		company.members = company.members or {}
		local normalizedMembers = {}
		for key, member in pairs(company.members) do
			local numericId = tonumber(key)
			normalizedMembers[numericId or key] = member
		end
		company.members = normalizedMembers
	end
	loaded = true
	task.spawn(function()
		while true do
			task.wait(30)
			saveCompanies(false)
		end
	end)
end

function CompanyService.saveAll()
	saveCompanies(true)
end

function CompanyService.reconcile(player)
	local profile = DataService.get(player)
	if not profile or not profile.companyId then
		return
	end
	local company = companies[profile.companyId]
	if not company or not company.members[player.UserId] then
		profile.companyId = nil
		DataService.markDirty(player)
		StateService.pushProfile(player)
		StateService.push(player, "Company", nil)
		return
	end
	if not loaded then
		return
	end
	StateService.push(player, "Company", serializeCompany(company, player))
end

function CompanyService.create(player, name, tag)
	local profile = DataService.get(player)
	if not profile then
		return false
	end
	if profile.companyId then
		StateService.notify(player, "Leave your current company first.", "warning")
		return false
	end
	local cleanName = Util.sanitizeText(name, Config.CompanyNameMax):gsub("^%s+", ""):gsub("%s+$", "")
	if #cleanName < Config.CompanyNameMin then
		StateService.notify(player, "Company name too short.", "error")
		return false
	end
	if findCompanyByName(cleanName) then
		StateService.notify(player, "A company with that name already exists.", "error")
		return false
	end
	local cleanTag = Util.sanitizeText(tag or "", 5):upper():gsub("[^A-Z0-9]", "")
	if #cleanTag < 2 then
		cleanTag = string.upper(string.sub(cleanName, 1, 4))
	end
	if profile.cash < Config.CompanyCreateCost then
		StateService.notify(player, "Company registration costs $" .. tostring(Config.CompanyCreateCost) .. ".", "error")
		return false
	end
	local success = EconomyService.spendCash(player, Config.CompanyCreateCost, "Company registration")
	if not success then
		return false
	end
	local companyId = Util.uuid()
	local company = {
		id = companyId,
		name = cleanName,
		tag = cleanTag,
		ownerId = player.UserId,
		ownerName = player.Name,
		createdAt = os.time(),
		treasury = 0,
		reputation = 0,
		members = {
			[player.UserId] = {
				name = player.Name,
				rank = "CEO",
				contribution = 0,
				joinedAt = os.time()
			}
		},
		projects = {},
		chat = {}
	}
	companies[companyId] = company
	profile.companyId = companyId
	EconomyService.log(profile, "Founded company " .. cleanName)
	DataService.markDirty(player)
	markDirty()
	StateService.pushProfile(player)
	pushCompanyToMembers(company)
	StateService.notify(player, "COMPANY FOUNDED - " .. cleanName .. " [" .. cleanTag .. "]", "success")
	return true
end

function CompanyService.join(player, name)
	local profile = DataService.get(player)
	if not profile then
		return false
	end
	if profile.companyId then
		StateService.notify(player, "You are already in a company.", "warning")
		return false
	end
	local company = findCompanyByName(name)
	if not company then
		StateService.notify(player, "Company not found.", "error")
		return false
	end
	local memberCount = Util.countTable(company.members)
	if memberCount >= Config.CompanyMaxMembers then
		StateService.notify(player, "Company is full.", "error")
		return false
	end
	company.members[player.UserId] = {
		name = player.Name,
		rank = "MEMBER",
		contribution = 0,
		joinedAt = os.time()
	}
	profile.companyId = company.id
	EconomyService.log(profile, "Joined company " .. company.name)
	DataService.markDirty(player)
	markDirty()
	StateService.pushProfile(player)
	pushCompanyToMembers(company)
	StateService.notify(player, "JOINED " .. company.name .. " [" .. company.tag .. "]", "success")
	return true
end

function CompanyService.leave(player)
	local profile = DataService.get(player)
	if not profile or not profile.companyId then
		StateService.notify(player, "You are not in a company.", "warning")
		return false
	end
	local company = companies[profile.companyId]
	profile.companyId = nil
	DataService.markDirty(player)
	StateService.push(player, "Company", nil)
	if not company then
		StateService.pushProfile(player)
		return true
	end
	local wasOwner = company.ownerId == player.UserId
	company.members[player.UserId] = nil
	if Util.countTable(company.members) == 0 then
		companies[company.id] = nil
		markDirty()
		StateService.pushProfile(player)
		StateService.notify(player, "Company dissolved.", "info")
		return true
	end
	if wasOwner then
		local newOwnerId, newOwner
		for userId, member in pairs(company.members) do
			newOwnerId = userId
			newOwner = member
			break
		end
		if newOwner then
			newOwner.rank = "CEO"
			company.ownerId = newOwnerId
			company.ownerName = newOwner.name
		end
	end
	markDirty()
	StateService.pushProfile(player)
	pushCompanyToMembers(company)
	StateService.notify(player, "You left the company.", "info")
	return true
end

function CompanyService.contribute(player, amount)
	local profile = DataService.get(player)
	local company = findCompanyForPlayer(player)
	if not profile or not company then
		StateService.notify(player, "Join a company first.", "warning")
		return false
	end
	local value = math.floor(tonumber(amount) or 0)
	if value <= 0 or not Util.contains(Config.CompanyContributionPresets, value) then
		StateService.notify(player, "Invalid contribution amount.", "error")
		return false
	end
	if profile.cash < value then
		StateService.notify(player, "Not enough cash.", "error")
		return false
	end
	local success = EconomyService.spendCash(player, value, "Company contribution")
	if not success then
		return false
	end
	company.treasury += value
	local member = company.members[player.UserId]
	if member then
		member.contribution = (member.contribution or 0) + value
	end
	markDirty()
	pushCompanyToMembers(company)
	StateService.notify(player, "CONTRIBUTED $" .. tostring(value) .. " to the company treasury.", "success")
	return true
end

function CompanyService.fundProject(player, projectId, amount)
	local profile = DataService.get(player)
	local company = findCompanyForPlayer(player)
	if not profile or not company then
		StateService.notify(player, "Join a company first.", "warning")
		return false
	end
	local definition = CompanyProjects.get(projectId)
	if not definition then
		StateService.notify(player, "Unknown company project.", "error")
		return false
	end
	local level = Progression.getLevel(profile.xp)
	if level < definition.minLevel then
		StateService.notify(player, "Project requires company level " .. tostring(definition.minLevel) .. ".", "error")
		return false
	end
	local project = company.projects[projectId] or { progress = 0, completed = false }
	if project.completed then
		StateService.notify(player, "Project already completed.", "warning")
		return false
	end
	local value = math.floor(tonumber(amount) or 0)
	if value <= 0 or not Util.contains(Config.CompanyContributionPresets, value) then
		StateService.notify(player, "Invalid project funding amount.", "error")
		return false
	end
	if company.treasury < value then
		StateService.notify(player, "Company treasury does not have that much.", "error")
		return false
	end
	company.treasury -= value
	project.progress = math.min(definition.required, (project.progress or 0) + value)
	if project.progress >= definition.required then
		project.completed = true
		project.completedAt = os.time()
		company.treasury += definition.rewardCash
		company.reputation += definition.rewardReputation
		for userId in pairs(company.members) do
			local memberPlayer = Players:GetPlayerByUserId(userId)
			if memberPlayer then
				EconomyService.addXp(memberPlayer, definition.rewardXp, "Company project: " .. definition.name, true)
				StateService.notify(memberPlayer, "COMPANY PROJECT COMPLETE - " .. definition.name, "success")
			end
		end
	end
	company.projects[projectId] = project
	markDirty()
	pushCompanyToMembers(company)
	return true
end

function CompanyService.chat(player, message)
	local company = findCompanyForPlayer(player)
	if not company then
		StateService.notify(player, "Join a company first.", "warning")
		return false
	end
	local text = Util.sanitizeText(message, 140):gsub("^%s+", ""):gsub("%s+$", "")
	if #text < 1 then
		return false
	end
	local now = os.time()
	local last = company.members[player.UserId] and company.members[player.UserId].lastChat or 0
	if now - last < 2 then
		return false
	end
	company.members[player.UserId].lastChat = now
	table.insert(company.chat, {
		userId = player.UserId,
		name = player.Name,
		text = text,
		timestamp = now
	})
	while #company.chat > Config.CompanyChatLimit do
		table.remove(company.chat, 1)
	end
	markDirty()
	pushCompanyToMembers(company)
	return true
end

function CompanyService.getState(player)
	local company = findCompanyForPlayer(player)
	if not company then
		return nil
	end
	return serializeCompany(company, player)
end

return CompanyService
