local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Config = require(EW.Shared.Config)
local DataService = require(script.Parent.DataService)
local StateService = require(script.Parent.StateService)
local EconomyService = require(script.Parent.EconomyService)
local JobService = require(script.Parent.JobService)
local GridService = require(script.Parent.GridService)
local MissionService = require(script.Parent.MissionService)
local ShopService = require(script.Parent.ShopService)
local CompanyService = require(script.Parent.CompanyService)
local VehicleService = require(script.Parent.VehicleService)
local UpgradeService = require(script.Parent.UpgradeService)
local GiftCodeService = require(script.Parent.GiftCodeService)
local AdminService = require(script.Parent.AdminService)

local ActionRouter = {}

local lastRemoteAction = {}
local researchCooldowns = {}

local OPEN_APPS = {
	OpenCompanyApp = "company",
	OpenGridApp = "grid",
	OpenJobsApp = "jobs",
	OpenMissionsApp = "missions",
	OpenShopApp = "shop"
}

local function sanitizePayload(payload)
	if type(payload) ~= "table" then
		return {}
	end
	local clean = {}
	for key, value in pairs(payload) do
		if type(key) == "string" then
			if type(value) == "string" then
				clean[key] = string.sub(value, 1, 200)
			elseif type(value) == "number" or type(value) == "boolean" then
				clean[key] = value
			end
		end
	end
	return clean
end

local function openApp(player, app)
	StateService.push(player, "UI", { open = app })
	if app == "company" then
		StateService.pushProfile(player)
		local company = CompanyService.getState(player)
		if company then
			StateService.push(player, "Company", company)
		end
	elseif app == "grid" then
		StateService.push(player, "Grid", GridService.getState())
	elseif app == "vehicles" then
		VehicleService.pushVehicles(player)
	elseif app == "admin" then
		AdminService.pushState(player)
	end
end

local function toggleSetting(player, key, value)
	local profile = DataService.get(player)
	if not profile then
		return
	end
	if key == "language" then
		if value ~= "en" and value ~= "vi" and value ~= "auto" then
			return
		end
		profile.settings.language = value
		DataService.markDirty(player)
		StateService.pushProfile(player)
		return
	end
	local allowed = { notifications = true, sfx = true, music = true }
	if not allowed[key] or type(value) ~= "boolean" then
		return
	end
	profile.settings[key] = value
	DataService.markDirty(player)
	StateService.pushProfile(player)
end

local function requestState(player)
	StateService.pushProfile(player)
	StateService.push(player, "Grid", GridService.getState())
	VehicleService.pushVehicles(player)
	local company = CompanyService.getState(player)
	if company then
		StateService.push(player, "Company", company)
	end
	AdminService.pushState(player)
end

local function handlePrompt(player, action, payload)
	if action == "ClockStation" then
		local jobId = payload.jobId or payload.job
		JobService.toggleClock(player, jobId)
		return true
	elseif action == "ToggleUnit" then
		if GridService.toggleUnit(player, payload.plant, payload.unit) then
			MissionService.progress(player, action, payload)
		end
		return true
	elseif action == "RepairTransformer" then
		if GridService.repairTransformer(player, payload.id) then
			MissionService.progress(player, action, payload)
		end
		return true
	elseif action == "InspectPylon" then
		if GridService.inspectPylon(player, payload.id) then
			MissionService.progress(player, action, payload)
		end
		return true
	elseif action == "ServiceTurbine" then
		if GridService.serviceTurbine(player, payload.plant, payload.unit) then
			MissionService.progress(player, action, payload)
		end
		return true
	elseif action == "CalibrateInverter" then
		if GridService.calibrateInverter(player, payload.plant, payload.unit) then
			MissionService.progress(player, action, payload)
		end
		return true
	elseif action == "ResearchTerminal" then
		local now = os.clock()
		if now - (researchCooldowns[player.UserId] or 0) < 3 then
			return true
		end
		researchCooldowns[player.UserId] = now
		EconomyService.addXp(player, 12, "Research simulation", true)
		StateService.pushProfile(player)
		MissionService.progress(player, action, payload)
		StateService.notify(player, "SIMULATION COMPLETE - results uploaded.", "success")
		return true
	elseif action == "RecallVehicle" then
		VehicleService.recall(player)
		return true
	elseif OPEN_APPS[action] then
		openApp(player, OPEN_APPS[action])
		return true
	end
	return false
end

local function handleRemote(player, action, payload)
	local now = os.clock()
	local last = lastRemoteAction[player.UserId] or 0
	if now - last < 0.12 then
		return
	end
	lastRemoteAction[player.UserId] = now

	if action == "JoinJob" then
		JobService.joinJob(player, payload.jobId)
	elseif action == "QuitJob" then
		JobService.quitJob(player)
	elseif action == "AcceptMission" then
		MissionService.accept(player, payload.missionId)
	elseif action == "AbandonMission" then
		MissionService.abandon(player, payload.missionId)
	elseif action == "ClaimMission" then
		MissionService.claim(player, payload.missionId)
	elseif action == "BuyItem" then
		ShopService.buy(player, payload.itemId)
	elseif action == "UseItem" then
		ShopService.use(player, payload.itemId)
	elseif action == "BuyVehicle" then
		VehicleService.buy(player, payload.vehicleId)
	elseif action == "PurchaseUpgrade" then
		UpgradeService.purchase(player, payload.trackId)
	elseif action == "SetActiveVehicle" then
		VehicleService.setActive(player, payload.vehicleId)
	elseif action == "SpawnVehicle" then
		VehicleService.spawn(player)
	elseif action == "RecallVehicle" then
		VehicleService.recall(player)
	elseif action == "CreateCompany" then
		CompanyService.create(player, payload.name, payload.tag)
	elseif action == "JoinCompany" then
		CompanyService.join(player, payload.name)
	elseif action == "LeaveCompany" then
		CompanyService.leave(player)
	elseif action == "ContributeCompany" then
		CompanyService.contribute(player, payload.amount)
	elseif action == "FundProject" then
		CompanyService.fundProject(player, payload.projectId, payload.amount)
	elseif action == "CompanyChat" then
		CompanyService.chat(player, payload.message)
	elseif action == "SetSetting" then
		toggleSetting(player, payload.key, payload.value)
	elseif action == "RedeemGiftCode" then
		GiftCodeService.redeem(player, payload.code)
	elseif action == "RequestAdminState" then
		AdminService.handleAction(player, action, payload)
	elseif action == "AdminCreateCode" or action == "AdminRevokeCode" or action == "AdminGrant" or action == "AdminAnnounce" or action == "AdminKick" then
		AdminService.handleAction(player, action, payload)
	elseif action == "RequestState" then
		requestState(player)
	elseif action == "RequestRespawn" then
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health <= 0 then
			player:LoadCharacter()
		end
	elseif action == "OpenApp" then
		local allowed = { company = true, grid = true, jobs = true, missions = true, shop = true, vehicles = true, upgrades = true, settings = true, admin = true }
		if allowed[payload.app] then
			openApp(player, payload.app)
		end
	end
end

function ActionRouter.handle(player, action, payload, source)
	if not player or type(action) ~= "string" then
		return
	end
	payload = sanitizePayload(payload)
	if source == "remote" then
		local success, err = pcall(handleRemote, player, action, payload)
		if not success then
			warn("[ElectricWorld] Remote action error: " .. tostring(err))
		end
	else
		handlePrompt(player, action, payload)
	end
end

return ActionRouter
