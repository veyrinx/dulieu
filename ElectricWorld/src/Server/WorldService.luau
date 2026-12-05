local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local WorldService = {}

local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local World = EW:WaitForChild("World")
local Config = require(EW.Shared.Config)
local Builder = require(World.Builder)
local Layout = require(World.Layout)
local Roads = require(World.Roads)
local Landscaping = require(World.Landscaping)
local City = require(World.City)
local Office = require(World.Office)
local PowerPlant = require(World.PowerPlant)
local Substation = require(World.Substation)
local Transmission = require(World.Transmission)
local HydroPlant = require(World.HydroPlant)
local WindFarm = require(World.WindFarm)
local SolarFarm = require(World.SolarFarm)
local ResearchLab = require(World.ResearchLab)
local Garage = require(World.Garage)
local Signage = require(World.Signage)

local rotorAccumulator = 0
local blinkAccumulator = 0
local blinkOn = true
local rotorConnections = {}

local function clearDefaults()
	for _, name in ipairs({ "Baseplate", "SpawnLocation" }) do
		local existing = Workspace:FindFirstChild(name)
		if existing then
			existing:Destroy()
		end
	end
end

function WorldService.build()
	if Workspace:FindFirstChild("ElectricWorldMap") then
		return Workspace.ElectricWorldMap
	end
	clearDefaults()
	local map = Builder.folder(Workspace, "ElectricWorldMap")
	Landscaping.buildTerrain(map)
	Roads.build(map, Layout)
	Landscaping.build(map, Layout)
	City.build(map)
	Office.build(map)
	PowerPlant.build(map)
	Substation.build(map)
	Transmission.build(map)
	HydroPlant.build(map)
	WindFarm.build(map)
	SolarFarm.build(map)
	ResearchLab.build(map)
	Garage.build(map)
	Signage.build(map)
	return map
end

local function ensureRotorConnections()
	for _, model in ipairs(CollectionService:GetTagged(Config.RotorTag)) do
		if not rotorConnections[model] then
			rotorConnections[model] = true
			model.Destroying:Connect(function()
				rotorConnections[model] = nil
			end)
		end
	end
end

function WorldService.start()
	ensureRotorConnections()
	CollectionService:GetInstanceAddedSignal(Config.RotorTag):Connect(ensureRotorConnections)
	RunService.Heartbeat:Connect(function(deltaTime)
		rotorAccumulator += deltaTime
		blinkAccumulator += deltaTime
		if rotorAccumulator >= 1 / 30 then
			local step = rotorAccumulator
			rotorAccumulator = 0
			for _, model in ipairs(CollectionService:GetTagged(Config.RotorTag)) do
				if model:IsA("Model") and model.Parent then
					local speed = model:GetAttribute("EWRotorSpeed") or 0.8
					local pivot = model:GetPivot()
					model:PivotTo(pivot * CFrame.Angles(0, 0, speed * step))
				end
			end
		end
		if blinkAccumulator >= 1.1 then
			blinkAccumulator = 0
			blinkOn = not blinkOn
			for _, light in ipairs(CollectionService:GetTagged(Config.AviationTag)) do
				if light:IsA("PointLight") then
					light.Enabled = blinkOn
				end
			end
		end
	end)
end

return WorldService
