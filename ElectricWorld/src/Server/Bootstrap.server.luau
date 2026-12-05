local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Config = require(EW.Shared.Config)
local Remotes = require(EW.Shared.Remotes)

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
local DayNightService = require(script.Parent.DayNightService)
local WorldService = require(script.Parent.WorldService)
local InteractionService = require(script.Parent.InteractionService)
local ActionRouter = require(script.Parent.ActionRouter)
local AuditService = require(script.Parent.AuditService)
local GiftCodeService = require(script.Parent.GiftCodeService)
local AdminService = require(script.Parent.AdminService)

local remotesFolder = Remotes.serverInit()
StateService.setRemotes(remotesFolder)

AuditService.init()
GiftCodeService.init()
AdminService.start()
WorldService.build()
CompanyService.init()
WorldService.start()
DayNightService.start()
GridService.start()
JobService.start()
VehicleService.start()
UpgradeService.start()
InteractionService.init()

local function resolvePlayerLanguage(player)
	local success, localeId = pcall(function()
		return player.LocaleId
	end)
	if success and type(localeId) == "string" and string.sub(string.lower(localeId), 1, 2) == "vi" then
		return "vi"
	end
	return "en"
end

local function onPlayerAdded(player)
	task.spawn(function()
		local profile = DataService.load(player)
		if not profile then
			return
		end
		if profile.settings.language ~= "en" and profile.settings.language ~= "vi" then
			profile.settings.language = resolvePlayerLanguage(player)
			DataService.markDirty(player)
		end
		StateService.pushProfile(player)
		StateService.push(player, "Grid", GridService.getState())
		StateService.push(player, "World", DayNightService.getState())
		VehicleService.pushVehicles(player)
		CompanyService.reconcile(player)
		AdminService.pushState(player)
		UpgradeService.apply(player)
		StateService.notify(player, "WELCOME TO " .. Config.GameName .. " - open your phone to get started.", "success")
		EconomyService.log(profile, "Entered Electric World")
	end)
end

local function onPlayerRemoving(player)
	JobService.onPlayerRemoving(player)
	VehicleService.onPlayerRemoving(player)
	DataService.save(player, true)
	DataService.release(player)
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, player in ipairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end

remotesFolder.Action.OnServerEvent:Connect(function(player, action, payload)
	ActionRouter.handle(player, action, payload, "remote")
end)

game:BindToClose(function()
	DataService.saveAll()
	CompanyService.saveAll()
	task.wait(1)
end)
