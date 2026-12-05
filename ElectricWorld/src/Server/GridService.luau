local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Config = require(EW.Shared.Config)
local Util = require(EW.Shared.Util)
local DataService = require(script.Parent.DataService)
local StateService = require(script.Parent.StateService)

local GridService = {}

local function makeUnits(prefix, count, capacity, efficiency, online)
	local units = {}
	for index = 1, count do
		units[index] = {
			id = index,
			label = string.format("%s %02d", prefix, index),
			capacity = capacity,
			online = online,
			baseEfficiency = efficiency,
			serviceBonus = 0,
			serviceExpires = 0
		}
	end
	return units
end

local Grid = {
	plants = {
		thermal = {
			id = "thermal",
			name = "Thermal Station",
			shortName = "THERMAL",
			color = Color3.fromRGB(255, 148, 52),
			factor = 1,
			units = makeUnits("GEN", 3, 140, 0.94, true)
		},
		hydro = {
			id = "hydro",
			name = "Blue River Hydro",
			shortName = "HYDRO",
			color = Color3.fromRGB(0, 176, 224),
			factor = 1,
			units = makeUnits("HYDRO", 2, 130, 0.95, true)
		},
		wind = {
			id = "wind",
			name = "Aurora Wind Farm",
			shortName = "WIND",
			color = Color3.fromRGB(54, 210, 188),
			factor = 0.72,
			units = makeUnits("WT", 6, 30, 0.9, true)
		},
		solar = {
			id = "solar",
			name = "Solaris PV Farm",
			shortName = "SOLAR",
			color = Color3.fromRGB(246, 198, 54),
			factor = 0.8,
			units = makeUnits("INV", 8, 18.75, 0.88, true)
		}
	},
	faults = {
		TX1 = { id = "TX1", repaired = false },
		TX2 = { id = "TX2", repaired = true }
	},
	demand = 560,
	frequency = 50,
	stability = "STABLE",
	generation = 0,
	delivered = 0,
	reserve = 0,
	windFactor = 0.72,
	solarFactor = 0.8,
	nextFaultCheck = os.clock() + 180
}

local tickConnection
local actionCooldowns = {}
local inspectCooldowns = {}

local function clamp(value, minimum, maximum)
	if value < minimum then
		return minimum
	elseif value > maximum then
		return maximum
	end
	return value
end

local function cooldownAllowed(player, key, seconds)
	local userId = player.UserId
	actionCooldowns[userId] = actionCooldowns[userId] or {}
	local now = os.clock()
	local last = actionCooldowns[userId][key] or 0
	if now - last < seconds then
		return false
	end
	actionCooldowns[userId][key] = now
	return true
end

local function findPlant(plantKey)
	if type(plantKey) ~= "string" then
		return nil
	end
	local key = string.lower(plantKey)
	return Grid.plants[key], key
end

local function updateFaultVisuals()
	local enabled = false
	for _, fault in pairs(Grid.faults) do
		if not fault.repaired then
			enabled = true
		end
	end
	for _, spark in ipairs(CollectionService:GetTagged(Config.TransformerFaultTag)) do
		if spark:IsA("ParticleEmitter") then
			spark.Enabled = enabled
		end
	end
	local map = Workspace:FindFirstChild("ElectricWorldMap")
	if map then
		local scada = map:FindFirstChild("SubstationSCADA", true)
		if scada then
			local gui = scada:FindFirstChild("SurfaceUI")
			local label = gui and gui:FindFirstChild("Text")
			if label then
				local status = string.format("SUBSTATION 07\nBUS VOLTAGE 229.8 KV\nFREQUENCY %.2f HZ\nTRANSFORMER 1 %s", Grid.frequency, Grid.faults.TX1.repaired and "ONLINE" or "FAULT")
				label.Text = status
				label.TextColor3 = Grid.faults.TX1.repaired and Color3.fromRGB(120, 230, 255) or Color3.fromRGB(255, 126, 104)
			end
		end
	end
end

local function computeOutputs()
	local clock = Lighting.ClockTime % 24
	local sun = 0
	if clock >= Config.NightEnd and clock <= Config.NightStart then
		sun = math.clamp(math.sin((clock - Config.NightEnd) / (Config.NightStart - Config.NightEnd) * math.pi), 0.08, 1)
	end
	Grid.solarFactor = Util.lerp(Grid.solarFactor, sun, 0.25)
	Grid.plants.solar.factor = Grid.solarFactor
	local windTarget = 0.45 + math.noise(os.clock() * 0.03, 0) * 0.35
	Grid.windFactor = clamp(Util.lerp(Grid.windFactor, windTarget, 0.08), 0.28, 0.92)
	Grid.plants.wind.factor = Grid.windFactor

	local total = 0
	for _, plant in pairs(Grid.plants) do
		local plantOutput = 0
		for _, unit in ipairs(plant.units) do
			local bonus = 0
			if unit.serviceBonus > 0 and os.clock() < unit.serviceExpires then
				bonus = unit.serviceBonus
			end
			local efficiency = math.min(1, unit.baseEfficiency + bonus)
			unit.output = unit.online and unit.capacity * plant.factor * efficiency or 0
			plantOutput += unit.output
			total += unit.output
		end
		plant.output = plantOutput
	end
	Grid.generation = total

	local faultCount = 0
	for _, fault in pairs(Grid.faults) do
		if not fault.repaired then
			faultCount += 1
		end
	end
	local delivered = total * (1 - faultCount * 0.17)
	Grid.delivered = delivered
	Grid.demand = clamp(Grid.demand + math.random(-14, 14), 500, 820)
	Grid.reserve = delivered - Grid.demand
	local balance = Grid.reserve / math.max(1, Grid.demand)
	Grid.frequency = clamp(50 + balance * 2.3, 47.4, 51.6)
	if Grid.frequency >= 49.8 and Grid.frequency <= 50.3 then
		Grid.stability = "STABLE"
	elseif Grid.frequency >= 49.0 and Grid.frequency <= 50.9 then
		Grid.stability = "STRAINED"
	else
		Grid.stability = "CRITICAL"
	end
	updateFaultVisuals()
end

function GridService.getState()
	local plants = {}
	for _, key in ipairs({ "thermal", "hydro", "wind", "solar" }) do
		local plant = Grid.plants[key]
		local units = {}
		for _, unit in ipairs(plant.units) do
			table.insert(units, {
				id = unit.id,
				label = unit.label,
				online = unit.online,
				capacity = unit.capacity,
				output = Util.round(unit.output or 0, 1),
				efficiency = Util.round(math.min(1, unit.baseEfficiency + (os.clock() < unit.serviceExpires and unit.serviceBonus or 0)), 3)
			})
		end
		table.insert(plants, {
			id = plant.id,
			name = plant.name,
			shortName = plant.shortName,
			color = plant.color,
			factor = plant.factor,
			output = Util.round(plant.output or 0, 1),
			units = units
		})
	end
	local faults = {}
	for _, fault in pairs(Grid.faults) do
		table.insert(faults, { id = fault.id, repaired = fault.repaired })
	end
	table.sort(faults, function(a, b)
		return a.id < b.id
	end)
	return {
		plants = plants,
		faults = faults,
		demand = Grid.demand,
		generation = Util.round(Grid.generation, 1),
		delivered = Util.round(Grid.delivered, 1),
		reserve = Util.round(Grid.reserve, 1),
		frequency = Util.round(Grid.frequency, 2),
		stability = Grid.stability,
		windFactor = Util.round(Grid.windFactor, 2),
		solarFactor = Util.round(Grid.solarFactor, 2),
		updatedAt = os.time()
	}
end

function GridService.pushGrid()
	StateService.pushAll("Grid", GridService.getState())
end

function GridService.toggleUnit(player, plantKey, unitIndex)
	local plant, key = findPlant(plantKey)
	if not plant then
		StateService.notify(player, "Unknown generator plant.", "error")
		return false
	end
	local unit = plant.units[tonumber(unitIndex) or 0]
	if not unit then
		StateService.notify(player, "Unknown generating unit.", "error")
		return false
	end
	if not cooldownAllowed(player, "toggle_" .. key .. "_" .. unit.id, 2) then
		return false
	end
	unit.online = not unit.online
	StateService.notify(player, unit.label .. (unit.online and " ONLINE" or " OFFLINE"), unit.online and "success" or "warning")
	GridService.pushGrid()
	return true
end

function GridService.repairTransformer(player, transformerId)
	local id = tostring(transformerId or "TX1"):upper()
	local fault = Grid.faults[id]
	if not fault then
		StateService.notify(player, "Unknown transformer.", "error")
		return false
	end
	if fault.repaired then
		StateService.notify(player, "Transformer " .. id .. " is already online.", "warning")
		return false
	end
	local profile = DataService.get(player)
	if profile then
		profile.stats.repairs = (profile.stats.repairs or 0) + 1
		DataService.markDirty(player)
		StateService.pushProfile(player)
	end
	fault.repaired = true
	StateService.notify(player, "TRANSFORMER " .. id .. " REPAIRED - delivery restored.", "success")
	computeOutputs()
	GridService.pushGrid()
	return true
end

function GridService.inspectPylon(player, pylonId)
	local id = tonumber(pylonId)
	if not id then
		return false
	end
	local now = os.clock()
	if now - (inspectCooldowns[player.UserId] or 0) < 1.5 then
		return false
	end
	inspectCooldowns[player.UserId] = now
	local profile = DataService.get(player)
	if profile then
		profile.stats.inspections = (profile.stats.inspections or 0) + 1
		DataService.markDirty(player)
	end
	StateService.notify(player, "TOWER #" .. tostring(id) .. " INSPECTION LOGGED", "info")
	return true
end

function GridService.serviceTurbine(player, plantKey, unitIndex)
	local plant, key = findPlant(plantKey)
	if not plant or (key ~= "wind" and key ~= "hydro") then
		StateService.notify(player, "Unknown turbine site.", "error")
		return false
	end
	local unit = plant.units[tonumber(unitIndex) or 0]
	if not unit then
		StateService.notify(player, "Unknown turbine unit.", "error")
		return false
	end
	if not cooldownAllowed(player, "service_" .. key .. "_" .. unit.id, 10) then
		StateService.notify(player, "This unit was just serviced.", "warning")
		return false
	end
	unit.serviceBonus = 0.06
	unit.serviceExpires = os.clock() + 300
	StateService.notify(player, unit.label .. " SERVICE COMPLETE - output restored.", "success")
	computeOutputs()
	GridService.pushGrid()
	return true
end

function GridService.calibrateInverter(player, plantKey, unitIndex)
	local plant, key = findPlant(plantKey)
	if not plant or key ~= "solar" then
		StateService.notify(player, "Unknown solar site.", "error")
		return false
	end
	local requested = tonumber(unitIndex) or 0
	if requested <= 0 then
		return false
	end
	local unit = plant.units[((requested - 1) % #plant.units) + 1]
	if not cooldownAllowed(player, "calibrate_" .. requested, 8) then
		StateService.notify(player, "Inverter calibration on cooldown.", "warning")
		return false
	end
	unit.serviceBonus = 0.05
	unit.serviceExpires = os.clock() + 300
	StateService.notify(player, "INVERTER INV-" .. string.format("%02d", requested) .. " CALIBRATED", "success")
	computeOutputs()
	GridService.pushGrid()
	return true
end

function GridService.repairNearestFault(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return false
	end
	local bestFault, bestDistance
	local map = Workspace:FindFirstChild("ElectricWorldMap")
	for _, fault in pairs(Grid.faults) do
		if not fault.repaired then
			local targetPosition = Vector3.new(-250, 5, -215)
			if map then
				local transformer = map:FindFirstChild("Transformer" .. fault.id, true)
				if transformer and transformer:IsA("Model") then
					targetPosition = transformer:GetPivot().Position
				end
			end
			local distance = (root.Position - targetPosition).Magnitude
			if not bestDistance or distance < bestDistance then
				bestFault = fault
				bestDistance = distance
			end
		end
	end
	if not bestFault then
		StateService.notify(player, "No faulted transformers found.", "warning")
		return false
	end
	return GridService.repairTransformer(player, bestFault.id)
end

local function backgroundTick()
	while true do
		task.wait(Config.GridTickInterval)
		local success, err = pcall(function()
			computeOutputs()
			GridService.pushGrid()
			if os.clock() >= Grid.nextFaultCheck then
				Grid.nextFaultCheck = os.clock() + 240
				if Grid.faults.TX1.repaired and #Players:GetPlayers() > 0 and math.random() < 0.45 then
					Grid.faults.TX1.repaired = false
					updateFaultVisuals()
					StateService.notifyAll("GRID ALERT - Transformer TX1 has faulted again. Dispatch a line technician.", "error")
				end
			end
		end)
		if not success then
			warn("[ElectricWorld] Grid tick error: " .. tostring(err))
		end
	end
end

function GridService.start()
	Grid.plants.thermal.units[2].online = false
	Grid.plants.thermal.units[3].online = false
	computeOutputs()
	updateFaultVisuals()
	GridService.pushGrid()
	if not tickConnection then
		tickConnection = task.spawn(backgroundTick)
	end
end

return GridService
