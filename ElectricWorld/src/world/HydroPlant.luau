local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)
local Builder = require(script.Parent.Builder)
local Layout = require(script.Parent.Layout)

local HydroPlant = {}

local CONCRETE = Color3.fromRGB(176, 176, 168)
local DARK_CONCRETE = Color3.fromRGB(124, 126, 122)
local WATER = Color3.fromRGB(36, 108, 148)
local STEEL = Color3.fromRGB(94, 106, 118)
local ACCENT = Color3.fromRGB(0, 176, 224)

local function buildDam(parent)
	local model = Builder.model(parent, "BlueRiverDam")
	local damCenter = Layout.Hydro.damCenter

	Builder.box(model, CFrame.new(-497, 0.35, damCenter.Z), Vector3.new(212, 0.7, 500), WATER, Enum.Material.Water, {
		transparency = 0.15,
		cancollide = false,
		canquery = false,
		castshadow = false
	})

	Builder.box(model, CFrame.new(damCenter.X, 9, damCenter.Z), Vector3.new(62, 22, 560), DARK_CONCRETE, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(damCenter.X, 22, damCenter.Z), Vector3.new(56, 6, 560), CONCRETE, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(damCenter.X, 27.2, damCenter.Z), Vector3.new(48, 4.4, 560), CONCRETE, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(damCenter.X, 29.8, damCenter.Z), Vector3.new(44, 0.8, 560), Color3.fromRGB(86, 90, 92), Enum.Material.Asphalt, {
		cancollide = true,
		castshadow = false
	})
	Builder.box(model, CFrame.new(damCenter.X, 29.9, damCenter.Z), Vector3.new(0.8, 0.1, 540), Color3.fromRGB(238, 206, 92), Enum.Material.SmoothPlastic, {
		cancollide = false,
		canquery = false,
		castshadow = false
	})

	for _, side in ipairs({ -1, 1 }) do
		local x = damCenter.X + side * 21
		Builder.railing(model, CFrame.new(x, 28.2, damCenter.Z) * CFrame.Angles(0, math.rad(90), 0), 548, 3, Color3.fromRGB(120, 130, 140), {
			spacing = 11
		})
	end

	for gateIndex = 0, 5 do
		local z = damCenter.Z + 140 + gateIndex * 16
		local gate = Builder.box(model, CFrame.new(damCenter.X + 32, 17, z), Vector3.new(2.4, 14, 13.5), Color3.fromRGB(52, 80, 96), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false,
			name = "SpillwayGate"
		})
		Builder.box(model, CFrame.new(damCenter.X + 30.6, 17, z), Vector3.new(0.3, 1, 11), ACCENT, Enum.Material.Neon, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		Builder.cylinder(model, Vector3.new(damCenter.X + 30, 25.4, z), 0.5, 6, STEEL, {
			axis = "x",
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
		gate:SetAttribute("EWGate", gateIndex + 1)
		if gateIndex < 5 then
			Builder.box(model, CFrame.new(damCenter.X + 32, 22, z + 8), Vector3.new(9, 26, 2.4), CONCRETE, Enum.Material.Concrete, {
				cancollide = false,
				castshadow = true
			})
		end
	end

	Builder.box(model, CFrame.new(damCenter.X + 34, 36, damCenter.Z + 180), Vector3.new(8, 1.2, 110), STEEL, Enum.Material.Metal, {
		cancollide = false,
		castshadow = true
	})
	for gantryIndex = 0, 5 do
		Builder.cylinderBetween(model, Vector3.new(damCenter.X + 34, 29.9, damCenter.Z + 130 + gantryIndex * 20), Vector3.new(damCenter.X + 34, 36, damCenter.Z + 130 + gantryIndex * 20), 0.35, STEEL, {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
	end

	local spillwayWater = Builder.box(model, CFrame.new(damCenter.X + 60, 4, damCenter.Z + 180), Vector3.new(120, 0.6, 120), WATER, Enum.Material.Water, {
		transparency = 0.2,
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	spillwayWater.Name = "SpillwayWater"

	for _, side in ipairs({ -1, 1 }) do
		local pipeZ = damCenter.Z + (side == -1 and -25 or 25)
		Builder.pipe(model, Vector3.new(damCenter.X - 34, 18, pipeZ), Vector3.new(damCenter.X + 46, 12, pipeZ), 4.2, Color3.fromRGB(74, 88, 100), {
			flanges = true
		})
		Builder.cylinder(model, Vector3.new(damCenter.X + 46, 12, pipeZ), 5.6, 3, Color3.fromRGB(58, 70, 82), {
			axis = "x",
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = true
		})
		local valve = Builder.cylinder(model, Vector3.new(damCenter.X + 12, 26, pipeZ), 2.4, 1.6, Color3.fromRGB(200, 84, 46), {
			axis = "y",
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
		valve.Name = "PenstockValve"
	end

	Builder.signBoard(model, CFrame.new(damCenter.X + 35, 7, damCenter.Z - 130), Vector3.new(22, 8, 0.4), "BLUE RIVER DAM\nNO PUBLIC ACCESS", {
		boardColor = Color3.fromRGB(238, 190, 46),
		textColor = Color3.fromRGB(26, 26, 26),
		backText = "BLUE RIVER DAM"
	})

	local beacon = Builder.ball(model, Vector3.new(damCenter.X, 32, damCenter.Z - 260), 0.9, Color3.fromRGB(255, 48, 48), {
		material = Enum.Material.Neon,
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	Builder.aviation(beacon, Vector3.new(0, 0, 0))

	return model
end

local function buildPowerhouse(parent)
	local model = Builder.model(parent, "HydroPowerhouse")
	local center = Layout.Hydro.powerhouse.center
	local width = Layout.Hydro.powerhouse.size.X
	local depth = Layout.Hydro.powerhouse.size.Y
	local height = Layout.Hydro.powerhouse.height
	local halfX = width / 2
	local halfZ = depth / 2
	local wallColor = Color3.fromRGB(196, 202, 204)

	Builder.groundPad(model, center, 190, 140, Color3.fromRGB(132, 136, 134), Enum.Material.Concrete)
	Builder.box(model, CFrame.new(center.X, 0.7, center.Z), Vector3.new(width - 2, 0.8, depth - 2), Color3.fromRGB(96, 106, 108), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = false
	})

	Builder.box(model, CFrame.new(center.X, height / 2, center.Z - halfZ), Vector3.new(width, height, 2), wallColor, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(center.X, height / 2, center.Z + halfZ), Vector3.new(width, height, 2), wallColor, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(center.X - halfX, height / 2, center.Z), Vector3.new(2, height, depth), wallColor, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(center.X + halfX, height / 2, center.Z - 36), Vector3.new(2, height, 28), wallColor, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(center.X + halfX, height / 2, center.Z + 36), Vector3.new(2, height, 28), wallColor, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(center.X + halfX, (height + 9) / 2, center.Z), Vector3.new(2, height - 9, 44), wallColor, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(center.X, height + 0.5, center.Z), Vector3.new(width + 4, 1, depth + 4), Color3.fromRGB(86, 96, 104), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true
	})

	for _, side in ipairs({ -1, 1 }) do
		local z = center.Z + side * (halfZ - 1.2)
		local band = Builder.box(model, CFrame.new(center.X - 18, height * 0.62, z), Vector3.new(100, 12, 0.3), Color3.fromRGB(44, 110, 146), Enum.Material.Glass, {
			transparency = 0.2,
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		Builder.tag(band, Config.WindowTag)
	end

	local door = Builder.box(model, CFrame.new(center.X + halfX + 0.15, 5.4, center.Z), Vector3.new(0.3, 9, 44), Color3.fromRGB(40, 58, 70), Enum.Material.Glass, {
		transparency = 0.25,
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(door, Enum.NormalId.Right, "HYDRO\nPOWERHOUSE", {
		textColor = Color3.fromRGB(210, 245, 255),
		backgroundTransparency = 1
	})

	Builder.box(model, CFrame.new(center.X - 10, 0.65, center.Z), Vector3.new(100, 0.2, 24), Color3.fromRGB(238, 204, 64), Enum.Material.SmoothPlastic, {
		cancollide = false,
		canquery = false,
		castshadow = false
	})

	for unitIndex = 1, 2 do
		local z = center.Z + (unitIndex == 1 and -25 or 25)
		local x = center.X - 60
		Builder.cylinder(model, Vector3.new(x, 6, z), 9, 8, Color3.fromRGB(84, 94, 104), {
			axis = "y",
			material = Enum.Material.Metal,
			cancollide = true,
			castshadow = true
		})
		Builder.cylinder(model, Vector3.new(x, 12, z), 5, 4, Color3.fromRGB(148, 154, 158), {
			axis = "y",
			material = Enum.Material.Metal,
			cancollide = true,
			castshadow = true
		})
		Builder.cylinder(model, Vector3.new(x, 18, z), 1.5, 12, STEEL, {
			axis = "y",
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
		Builder.cylinder(model, Vector3.new(x, 25, z), 6.5, 6, Color3.fromRGB(58, 104, 128), {
			axis = "y",
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = true
		})
		Builder.railing(model, CFrame.new(x, 12.4, z + 14), 26, 4, Color3.fromRGB(196, 170, 60), {
			spacing = 6,
			postSize = 0.25
		})

		local cabinet = Builder.box(model, CFrame.new(x + 18, 3.2, z), Vector3.new(5, 6, 3), Color3.fromRGB(42, 54, 66), Enum.Material.Metal, {
			cancollide = true,
			castshadow = false
		})
		local screen = Builder.box(model, CFrame.new(x + 18, 4.2, z + 1.65), Vector3.new(4.2, 2.4, 0.25), Color3.fromRGB(14, 34, 46), Enum.Material.SmoothPlastic, {
			cancollide = false,
			castshadow = false
		})
		Builder.surfaceText(screen, Enum.NormalId.Back, "HYDRO UNIT " .. unitIndex .. "\nREADY", {
			textColor = Color3.fromRGB(120, 230, 255),
			backgroundTransparency = 1,
			font = Enum.Font.Code
		})
		Builder.interact(screen, "ServiceTurbine", { plant = "hydro", unit = unitIndex }, "Service Unit", {
			hold = 1.2,
			distance = 14,
			objectText = "HYDRO TURBINE " .. unitIndex
		})

		local pipeZ = center.Z + (unitIndex == 1 and -40 or 40)
		Builder.pipe(model, Vector3.new(center.X - halfX, 14, pipeZ), Vector3.new(x, 14, z), 3.5, Color3.fromRGB(74, 88, 100), {
			flanges = true,
			cancollide = false
		})
	end

	Builder.box(model, CFrame.new(center.X + 8, 30, center.Z), Vector3.new(width - 30, 1.2, 3), STEEL, Enum.Material.Metal, {
		cancollide = false,
		castshadow = true
	})
	Builder.box(model, CFrame.new(center.X + 8, 30.6, center.Z), Vector3.new(14, 2.4, 4), Color3.fromRGB(236, 188, 52), Enum.Material.Metal, {
		cancollide = false,
		castshadow = true
	})

	local controlX = center.X + 36
	local controlZ = center.Z - 30
	Builder.box(model, CFrame.new(controlX, 0.8, controlZ), Vector3.new(46, 1.2, 34), Color3.fromRGB(84, 92, 98), Enum.Material.Concrete, {
		cancollide = false,
		castshadow = false
	})
	Builder.box(model, CFrame.new(controlX, 8, controlZ + 17), Vector3.new(46, 14, 0.4), Color3.fromRGB(52, 128, 164), Enum.Material.Glass, {
		transparency = 0.35,
		cancollide = false,
		castshadow = false
	})
	local scada = Builder.box(model, CFrame.new(controlX, 10, controlZ - 16.4), Vector3.new(34, 10, 0.4), Color3.fromRGB(14, 32, 46), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(scada, Enum.NormalId.Back, "HYDRO SCADA\nOUTPUT  0 MW\nHEAD  42 M\nFLOW  0 M3/S", {
		textColor = Color3.fromRGB(120, 230, 255),
		backgroundTransparency = 1,
		font = Enum.Font.Code
	})
	Builder.box(model, CFrame.new(controlX, 4.2, controlZ - 10), Vector3.new(30, 3, 8), Color3.fromRGB(48, 62, 74), Enum.Material.Metal, {
		cancollide = true,
		castshadow = false
	})
	local clockScreen = Builder.box(model, CFrame.new(controlX, 6.4, controlZ - 8.4), Vector3.new(8, 3.6, 0.4), Color3.fromRGB(14, 32, 46), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(clockScreen, Enum.NormalId.Back, "RENEWABLE TECH\nCLOCK IN", {
		textColor = Color3.fromRGB(120, 230, 255),
		backgroundTransparency = 1
	})
	Builder.interact(clockScreen, "ClockStation", { job = "renewable_technician" }, "Clock In", {
		hold = 0.6,
		distance = 10,
		objectText = "RENEWABLE TECHNICIAN STATION"
	})
	local gridScreen = Builder.box(model, CFrame.new(controlX + 14, 6.4, controlZ - 8.4), Vector3.new(6, 3.4, 0.4), Color3.fromRGB(14, 32, 46), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(gridScreen, Enum.NormalId.Back, "GRID", {
		textColor = Color3.fromRGB(120, 230, 255),
		backgroundTransparency = 1
	})
	Builder.interact(gridScreen, "OpenGridApp", {}, "Grid Monitor", {
		hold = 0.2,
		distance = 9,
		objectText = "GRID CONSOLE"
	})

	local turbineSign = Builder.signBoard(model, CFrame.new(center.X, height + 4, center.Z + halfZ + 0.5), Vector3.new(72, 6, 0.4), "BLUE RIVER HYDRO", {
		boardColor = Color3.fromRGB(10, 24, 38),
		textColor = Color3.fromRGB(120, 230, 255),
		trimColor = ACCENT,
		backText = "BLUE RIVER HYDRO"
	})
	Builder.billboard(turbineSign, "BLUE RIVER HYDRO", "RENEWABLE GENERATION", {
		offset = Vector3.new(0, 10, 0),
		size = UDim2.fromOffset(560, 120)
	})

	return model
end

local function buildSwitchyard(parent)
	local folder = Builder.folder(parent, "HydroSwitchyard")
	local base = Vector3.new(-700, 0, 610)
	Builder.groundPad(folder, base, 130, 90, Color3.fromRGB(146, 146, 138), Enum.Material.Concrete)
	for index = 0, 1 do
		local x = base.X - 30 + index * 60
		Builder.box(folder, CFrame.new(x, 5, base.Z), Vector3.new(16, 8, 10), Color3.fromRGB(92, 104, 112), Enum.Material.Metal, {
			cancollide = true,
			castshadow = true
		})
		Builder.cylinder(folder, Vector3.new(x, 11, base.Z), 3.4, 6, Color3.fromRGB(184, 180, 168), {
			material = Enum.Material.Marble,
			cancollide = false,
			castshadow = false
		})
		Builder.aviation(Builder.ball(folder, Vector3.new(x, 15, base.Z), 0.2, Color3.fromRGB(255, 48, 48), {
			transparency = 1,
			cancollide = false,
			canquery = false,
			castshadow = false
		}), Vector3.new(0, 0, 0))
	end
	for index = 0, 3 do
		local x = base.X - 45 + index * 30
		Builder.cylinderBetween(folder, Vector3.new(x, 12, base.Z - 30), Vector3.new(x, 24, base.Z - 30), 0.4, Color3.fromRGB(190, 190, 182), {
			material = Enum.Material.Marble,
			cancollide = false,
			castshadow = false
		})
	end
	Builder.box(folder, CFrame.new(base.X, 24, base.Z - 30), Vector3.new(120, 1.2, 1.2), STEEL, Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	Builder.cable(folder, Vector3.new(base.X - 20, 26, base.Z), Vector3.new(-620, 38, 740), Color3.fromRGB(44, 48, 52), 0.2, {
		sag = 4
	})
	Builder.cable(folder, Vector3.new(base.X + 20, 26, base.Z), Vector3.new(-425, 30, 760), Color3.fromRGB(44, 48, 52), 0.2, {
		sag = 4
	})
	return folder
end

function HydroPlant.build(parent)
	local folder = Builder.folder(parent, "HydroPlant")
	local center = Vector3.new(-810, 0, 750)
	Builder.groundPad(folder, Vector3.new(-810, 0, 750), 840, 600, Color3.fromRGB(126, 132, 122), Enum.Material.Grass)
	Builder.fence(folder, center, 840, 580, 7, {
		color = Color3.fromRGB(88, 104, 108),
		gateSide = "East",
		gateGap = 30,
		gateOffset = -150,
		postSpacing = 14
	})
	buildDam(folder)
	buildPowerhouse(folder)
	buildSwitchyard(folder)

	for index = 0, 5 do
		Builder.nightLamp(folder, Vector3.new(-390, 12, 500 + index * 70), Color3.fromRGB(190, 220, 255), {
			brightness = 1.4,
			range = 44
		})
	end
	Builder.nightLamp(folder, Vector3.new(-450, 10, 640), Color3.fromRGB(255, 214, 140), {
		brightness = 2,
		range = 40
	})

	local gateSign = Builder.signBoard(folder, CFrame.new(-405, 9, 585), Vector3.new(22, 7, 0.4), "BLUE RIVER HYDRO\nAUTHORIZED PERSONNEL", {
		boardColor = Color3.fromRGB(10, 26, 38),
		textColor = Color3.fromRGB(150, 230, 255),
		trimColor = ACCENT
	})
	Builder.billboard(gateSign, "BLUE RIVER HYDRO", "SITE GATE", {
		offset = Vector3.new(0, 7, 0)
	})

	return folder
end

return HydroPlant
