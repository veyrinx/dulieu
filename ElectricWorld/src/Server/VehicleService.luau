local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Config = require(EW.Shared.Config)
local Vehicles = require(EW.Gameplay.Vehicles)
local Progression = require(EW.Gameplay.Progression)
local DataService = require(script.Parent.DataService)
local StateService = require(script.Parent.StateService)
local EconomyService = require(script.Parent.EconomyService)
local VehicleKit = require(EW.World.VehicleKit)

local VehicleService = {}

local activeVehicles = {}
local occupiedPads = {}
local lastDepotState = {}
local depotCheck = 0
local vehicleFolder
local heartbeat

local function ensureFolder()
	if vehicleFolder and vehicleFolder.Parent then
		return vehicleFolder
	end
	vehicleFolder = Workspace:FindFirstChild("ElectricWorldVehicles")
	if not vehicleFolder then
		vehicleFolder = Instance.new("Folder")
		vehicleFolder.Name = "ElectricWorldVehicles"
		vehicleFolder.Parent = Workspace
	end
	return vehicleFolder
end

local function getPadIndex(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return nil
	end
	local garageCenter = Vector3.new(-245, 0, 525)
	if (root.Position - garageCenter).Magnitude > 300 then
		return nil
	end
	local bestIndex, bestDistance
	for index, padCf in ipairs(Config.GaragePadPositions) do
		if not occupiedPads[index] then
			local distance = (root.Position - padCf.Position).Magnitude
			if not bestDistance or distance < bestDistance then
				bestDistance = distance
				bestIndex = index
			end
		end
	end
	return bestIndex
end

local function despawn(player, silent)
	local record = activeVehicles[player.UserId]
	if not record then
		return
	end
	activeVehicles[player.UserId] = nil
	if record.padIndex then
		occupiedPads[record.padIndex] = nil
	end
	if record.model then
		record.model:Destroy()
	end
	if not silent then
		StateService.notify(player, "Vehicle recalled to the depot.", "info")
	end
	StateService.push(player, "Vehicles", VehicleService.getState(player))
end

local function cleanupRecord(userId)
	local player = Players:GetPlayerByUserId(userId)
	if player then
		despawn(player, true)
	else
		local record = activeVehicles[userId]
		if record then
			activeVehicles[userId] = nil
			if record.padIndex then
				occupiedPads[record.padIndex] = nil
			end
			if record.model then
				record.model:Destroy()
			end
		end
	end
end

function VehicleService.getState(player)
	local profile = DataService.get(player)
	if not profile then
		return nil
	end
	local owned = {}
	for vehicleId in pairs(profile.vehicles.owned) do
		local spec = Vehicles.get(vehicleId)
		if spec then
			table.insert(owned, {
				id = spec.id,
				name = spec.name,
				className = spec.className,
				description = spec.description,
				topSpeed = spec.topSpeed,
				turnSpeed = spec.turnSpeed,
				color = spec.color,
				accentColor = spec.accentColor,
				price = spec.price,
				minLevel = spec.minLevel
			})
		end
	end
	table.sort(owned, function(a, b)
		return a.price < b.price
	end)
	return {
		owned = owned,
		active = profile.vehicles.active,
		spawned = activeVehicles[player.UserId] ~= nil,
		atDepot = getPadIndex(player) ~= nil
	}
end

function VehicleService.pushVehicles(player)
	StateService.push(player, "Vehicles", VehicleService.getState(player))
end

function VehicleService.buy(player, vehicleId)
	local profile = DataService.get(player)
	if not profile then
		return false
	end
	local spec = Vehicles.get(vehicleId)
	if not spec then
		StateService.notify(player, "Unknown vehicle.", "error")
		return false
	end
	if profile.vehicles.owned[vehicleId] then
		StateService.notify(player, "You already own the " .. spec.name .. ".", "warning")
		return false
	end
	local level = Progression.getLevel(profile.xp)
	if level < spec.minLevel then
		StateService.notify(player, spec.name .. " requires level " .. tostring(spec.minLevel) .. ".", "error")
		return false
	end
	if profile.cash < spec.price then
		StateService.notify(player, "Not enough cash for the " .. spec.name .. ".", "error")
		return false
	end
	local success = EconomyService.spendCash(player, spec.price, "Vehicle: " .. spec.name)
	if not success then
		return false
	end
	profile.vehicles.owned[vehicleId] = true
	profile.vehicles.active = vehicleId
	DataService.markDirty(player)
	StateService.pushProfile(player)
	StateService.notify(player, "PURCHASED " .. spec.name, "success")
	VehicleService.pushVehicles(player)
	return true
end

function VehicleService.setActive(player, vehicleId)
	local profile = DataService.get(player)
	if not profile then
		return false
	end
	if not profile.vehicles.owned[vehicleId] or not Vehicles.get(vehicleId) then
		StateService.notify(player, "Vehicle is not owned.", "error")
		return false
	end
	if profile.vehicles.active == vehicleId then
		return false
	end
	profile.vehicles.active = vehicleId
	DataService.markDirty(player)
	if activeVehicles[player.UserId] then
		despawn(player, true)
	end
	StateService.pushProfile(player)
	VehicleService.pushVehicles(player)
	local spec = Vehicles.get(vehicleId)
	StateService.notify(player, spec.name .. " set as active vehicle.", "info")
	return true
end

function VehicleService.spawn(player)
	local profile = DataService.get(player)
	if not profile then
		return false
	end
	if activeVehicles[player.UserId] then
		StateService.notify(player, "Active vehicle is already deployed.", "warning")
		return false
	end
	local padIndex = getPadIndex(player)
	if not padIndex then
		StateService.notify(player, "Travel to the Fleet Depot to deploy a vehicle.", "warning")
		return false
	end
	local spec = Vehicles.get(profile.vehicles.active)
	if not spec then
		StateService.notify(player, "Select an owned vehicle first.", "error")
		return false
	end
	local padCf = Config.GaragePadPositions[padIndex]
	local model = VehicleKit.build(spec)
	model.Parent = ensureFolder()
	model:PivotTo(CFrame.new(padCf.Position.X, spec.hoverHeight, padCf.Position.Z))
	local root = model.PrimaryPart
	if not root then
		model:Destroy()
		return false
	end
	root.Anchored = false
	root:SetNetworkOwner(nil)
	local seat = model:FindFirstChild("DriveSeat")
	if seat then
		seat.Anchored = false
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Recall"
		prompt.ObjectText = spec.name
		prompt.HoldDuration = 0.4
		prompt.MaxActivationDistance = 12
		prompt.RequiresLineOfSight = false
		prompt:SetAttribute("EWAction", "RecallVehicle")
		prompt:SetAttribute("EWPayload", "{}")
		prompt.Parent = seat
	end
	local record = {
		model = model,
		root = root,
		seat = seat,
		spec = spec,
		padIndex = padIndex,
		yaw = 0,
		spawnedAt = os.clock()
	}
	activeVehicles[player.UserId] = record
	occupiedPads[padIndex] = player.UserId
	StateService.notify(player, spec.name .. " DEPLOYED - sit in the driver seat to drive.", "success")
	VehicleService.pushVehicles(player)
	return true
end

function VehicleService.recall(player)
	if not activeVehicles[player.UserId] then
		StateService.notify(player, "No vehicle is deployed.", "warning")
		return false
	end
	despawn(player, false)
	return true
end

function VehicleService.onPlayerRemoving(player)
	despawn(player, true)
	lastDepotState[player.UserId] = nil
end

local function updateDepotStates(deltaTime)
	depotCheck += deltaTime
	if depotCheck < 0.5 then
		return
	end
	depotCheck = 0
	for _, player in ipairs(Players:GetPlayers()) do
		if DataService.get(player) then
			local atDepot = getPadIndex(player) ~= nil
			if lastDepotState[player.UserId] ~= atDepot then
				lastDepotState[player.UserId] = atDepot
				StateService.push(player, "Vehicles", VehicleService.getState(player))
			end
		end
	end
end

local function updateVehicles(deltaTime)
	for userId, record in pairs(activeVehicles) do
		local model = record.model
		local root = record.root
		local seat = record.seat
		if not model or not model.Parent or not root or not root.Parent then
			cleanupRecord(userId)
			continue
		end
		local player = Players:GetPlayerByUserId(userId)
		if not player then
			cleanupRecord(userId)
			continue
		end
		if seat and seat.Occupant then
			local occupantCharacter = seat.Occupant.Parent
			local occupantPlayer = occupantCharacter and Players:GetPlayerFromCharacter(occupantCharacter)
			if occupantPlayer and occupantPlayer.UserId ~= userId then
				local humanoid = occupantCharacter:FindFirstChildOfClass("Humanoid")
				if humanoid then
					humanoid.Sit = false
				end
			end
		end
		local throttle = seat and seat.Throttle or 0
		local steer = seat and seat.Steer or 0
		local speedFactor = 0.4 + 0.6 * math.min(1, math.abs(throttle))
		record.yaw -= steer * record.spec.turnSpeed * deltaTime * speedFactor
		local forward = Vector3.new(-math.sin(record.yaw), 0, -math.cos(record.yaw))
		local velocity = record.root:FindFirstChild("HoverVelocity")
		local gyro = record.root:FindFirstChild("HoverGyro")
		if velocity then
			local targetY = record.spec.hoverHeight
			local vertical = math.clamp((targetY - root.Position.Y) * 4, -24, 26)
			local horizontal = forward * (record.spec.topSpeed * throttle)
			velocity.Velocity = Vector3.new(horizontal.X, vertical, horizontal.Z)
		end
		if gyro then
			gyro.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, record.yaw, 0)
		end
		if player.Character then
			local characterRoot = player.Character:FindFirstChild("HumanoidRootPart")
			if characterRoot and (characterRoot.Position - root.Position).Magnitude > Config.VehicleMaxDistance then
				StateService.notify(player, "Vehicle auto-recalled - too far from the driver.", "warning")
				despawn(player, true)
			end
		end
	end
end

function VehicleService.start()
	ensureFolder()
	if not heartbeat then
		heartbeat = RunService.Heartbeat:Connect(function(deltaTime)
			local success, err = pcall(updateVehicles, deltaTime)
			if not success then
				warn("[ElectricWorld] Vehicle update error: " .. tostring(err))
			end
			local depotSuccess, depotErr = pcall(updateDepotStates, deltaTime)
			if not depotSuccess then
				warn("[ElectricWorld] Vehicle depot state error: " .. tostring(depotErr))
			end
		end)
	end
end

return VehicleService
