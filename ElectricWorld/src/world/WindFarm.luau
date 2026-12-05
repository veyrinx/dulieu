local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)
local Builder = require(script.Parent.Builder)
local Layout = require(script.Parent.Layout)

local WindFarm = {}

local WHITE = Color3.fromRGB(226, 230, 230)
local GREY = Color3.fromRGB(146, 152, 156)
local DARK = Color3.fromRGB(52, 62, 70)
local ACCENT = Color3.fromRGB(54, 210, 188)

local function buildTurbine(parent, basePosition, index)
	local model = Builder.model(parent, "WindTurbine" .. index)
	Builder.cylinder(model, Vector3.new(basePosition.X, 0.5, basePosition.Z), 13, 1, Color3.fromRGB(142, 144, 134), {
		material = Enum.Material.Concrete,
		cancollide = true,
		castshadow = false
	})
	Builder.groundPad(model, basePosition, 40, 40, Color3.fromRGB(122, 128, 118), Enum.Material.Grass)

	Builder.cylinder(model, Vector3.new(basePosition.X, 16, basePosition.Z), 3.6, 28, WHITE, {
		material = Enum.Material.SmoothPlastic,
		cancollide = true,
		castshadow = true
	})
	Builder.cylinder(model, Vector3.new(basePosition.X, 44, basePosition.Z), 3.0, 28, WHITE, {
		material = Enum.Material.SmoothPlastic,
		cancollide = true,
		castshadow = true
	})
	Builder.cylinder(model, Vector3.new(basePosition.X, 72.5, basePosition.Z), 2.45, 30, WHITE, {
		material = Enum.Material.SmoothPlastic,
		cancollide = true,
		castshadow = true
	})
	for ringIndex = 1, 3 do
		Builder.cylinder(model, Vector3.new(basePosition.X, 30 + (ringIndex - 1) * 30, basePosition.Z), 3.8, 0.8, GREY, {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
	end

	local door = Builder.box(model, CFrame.new(basePosition.X, 3.4, basePosition.Z + 3.3), Vector3.new(4.6, 6.8, 0.6), Color3.fromRGB(54, 62, 68), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	door.Name = "TurbineDoor"

	for ladderIndex = 0, 10 do
		Builder.box(model, CFrame.new(basePosition.X - 3.9, 6 + ladderIndex * 7.6, basePosition.Z), Vector3.new(0.22, 0.22, 1.4), GREY, Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
	end

	local nacelle = Builder.box(model, CFrame.new(basePosition.X, 93, basePosition.Z), Vector3.new(7.4, 7.6, 18), WHITE, Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = true
	})
	nacelle.Name = "Nacelle"
	Builder.box(model, CFrame.new(basePosition.X, 96.6, basePosition.Z + 2), Vector3.new(5, 1.1, 9), GREY, Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})

	local hubPosition = Vector3.new(basePosition.X, 93, basePosition.Z + 10.4)
	local rotor = Builder.model(model, "Rotor")
	rotor:SetAttribute("EWRotorSpeed", 0.9 + index * 0.06)
	Builder.ball(rotor, hubPosition, 2.2, Color3.fromRGB(206, 212, 214), {
		material = Enum.Material.SmoothPlastic,
		cancollide = false,
		castshadow = true
	})
	for bladeIndex = 0, 2 do
		local angle = math.rad(bladeIndex * 120) + index * 0.7
		local bladeCf = CFrame.new(hubPosition) * CFrame.Angles(0, 0, angle)
		local blade = Builder.box(rotor, bladeCf * CFrame.new(0, 18.5, 0), Vector3.new(2.5, 33, 0.85), WHITE, Enum.Material.SmoothPlastic, {
			cancollide = false,
			castshadow = true
		})
		blade.Name = "Blade" .. (bladeIndex + 1)
		local tip = Builder.box(rotor, bladeCf * CFrame.new(0, 33.4, 0), Vector3.new(2.55, 2.6, 0.9), Color3.fromRGB(218, 72, 46), Enum.Material.SmoothPlastic, {
			cancollide = false,
			castshadow = false
		})
		tip.Name = "BladeTip"
	end
	rotor.WorldPivot = CFrame.new(hubPosition) * CFrame.Angles(0, 0, index * 0.8)
	Builder.tag(rotor, Config.RotorTag)

	local beacon = Builder.ball(model, Vector3.new(basePosition.X, 98, basePosition.Z - 7), 0.5, Color3.fromRGB(255, 48, 48), {
		material = Enum.Material.Neon,
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	Builder.aviation(beacon, Vector3.new(0, 0, 0))

	local cabinet = Builder.box(model, CFrame.new(basePosition.X + 7, 3, basePosition.Z + 7), Vector3.new(4.8, 6, 3), Color3.fromRGB(38, 54, 62), Enum.Material.Metal, {
		cancollide = true,
		castshadow = false
	})
	local screen = Builder.box(model, CFrame.new(basePosition.X + 7, 3.8, basePosition.Z + 8.55), Vector3.new(4, 2.6, 0.25), Color3.fromRGB(12, 34, 42), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(screen, Enum.NormalId.Back, "TURBINE WT-" .. string.format("%02d", index) .. "\nWIND  8.4 M/S\nSTATUS READY", {
		textColor = Color3.fromRGB(120, 250, 226),
		backgroundTransparency = 1,
		font = Enum.Font.Code
	})
	Builder.interact(screen, "ServiceTurbine", { plant = "wind", unit = index }, "Service Turbine", {
		hold = 1.1,
		distance = 14,
		objectText = "WIND TURBINE WT-" .. string.format("%02d", index)
	})

	local nameBoard = Builder.signBoard(model, CFrame.lookAt(Vector3.new(basePosition.X, 5.6, basePosition.Z + 6.2), Vector3.new(basePosition.X, 5.6, basePosition.Z + 60)), Vector3.new(9, 3.2, 0.3), "WT-" .. string.format("%02d", index) .. "\nAURORA WIND FARM", {
		boardColor = Color3.fromRGB(10, 28, 34),
		textColor = Color3.fromRGB(140, 250, 230),
		trimColor = ACCENT,
		backText = "WT-" .. string.format("%02d", index)
	})
	Builder.billboard(nameBoard, "WT-" .. string.format("%02d", index), "AURORA WIND FARM", {
		offset = Vector3.new(0, 5, 0),
		size = UDim2.fromOffset(300, 100),
		maxDistance = 280
	})

	return model
end

local function buildServiceBuilding(parent)
	local model = Builder.model(parent, "WindServiceBuilding")
	local origin = Layout.WindServiceBuilding.Position
	local width = 60
	local depth = 40
	local height = 16
	Builder.groundPad(model, origin, 92, 66, Color3.fromRGB(138, 140, 132), Enum.Material.Concrete)

	Builder.box(model, CFrame.new(origin.X, 0.7, origin.Z), Vector3.new(width - 2, 0.8, depth - 2), Color3.fromRGB(82, 92, 94), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = false
	})
	Builder.box(model, CFrame.new(origin.X, height / 2, origin.Z - depth / 2), Vector3.new(width, height, 2), Color3.fromRGB(216, 218, 214), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(origin.X - width / 2, height / 2, origin.Z), Vector3.new(2, height, depth), Color3.fromRGB(216, 218, 214), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(origin.X + width / 2, height / 2, origin.Z), Vector3.new(2, height, depth), Color3.fromRGB(216, 218, 214), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(origin.X - 18, height / 2, origin.Z + depth / 2), Vector3.new(24, height, 2), Color3.fromRGB(216, 218, 214), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(origin.X + 18, height / 2, origin.Z + depth / 2), Vector3.new(24, height, 2), Color3.fromRGB(216, 218, 214), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(origin.X, height - 1.5, origin.Z + depth / 2), Vector3.new(12, 3, 2), Color3.fromRGB(216, 218, 214), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(origin.X, height + 0.5, origin.Z), Vector3.new(width + 4, 1, depth + 4), Color3.fromRGB(100, 112, 118), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true
	})

	local glass = Builder.box(model, CFrame.new(origin.X, 6.4, origin.Z + depth / 2 + 0.2), Vector3.new(32, 9, 0.3), Color3.fromRGB(64, 146, 156), Enum.Material.Glass, {
		transparency = 0.3,
		cancollide = false,
		castshadow = false
	})
	Builder.tag(glass, Config.WindowTag)

	local scada = Builder.box(model, CFrame.new(origin.X, 8.4, origin.Z - depth / 2 + 0.6), Vector3.new(30, 10, 0.4), Color3.fromRGB(12, 32, 40), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(scada, Enum.NormalId.Back, "AURORA WIND SCADA\nWIND  9.1 M/S\nOUTPUT  0 MW\nTURBINES  0 / 6", {
		textColor = Color3.fromRGB(130, 250, 230),
		backgroundTransparency = 1,
		font = Enum.Font.Code
	})
	Builder.box(model, CFrame.new(origin.X, 4, origin.Z - 6), Vector3.new(38, 3.4, 9), Color3.fromRGB(58, 72, 80), Enum.Material.Metal, {
		cancollide = true,
		castshadow = false
	})
	local clockScreen = Builder.box(model, CFrame.new(origin.X - 8, 6.2, origin.Z - 4.4), Vector3.new(9, 3.8, 0.4), Color3.fromRGB(12, 32, 40), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(clockScreen, Enum.NormalId.Back, "RENEWABLE TECH\nCLOCK IN", {
		textColor = Color3.fromRGB(130, 250, 230),
		backgroundTransparency = 1
	})
	Builder.interact(clockScreen, "ClockStation", { job = "renewable_technician" }, "Clock In", {
		hold = 0.6,
		distance = 10,
		objectText = "RENEWABLE TECHNICIAN STATION"
	})
	local gridScreen = Builder.box(model, CFrame.new(origin.X + 8, 6.2, origin.Z - 4.4), Vector3.new(7, 3.6, 0.4), Color3.fromRGB(12, 32, 40), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(gridScreen, Enum.NormalId.Back, "GRID", {
		textColor = Color3.fromRGB(130, 250, 230),
		backgroundTransparency = 1
	})
	Builder.interact(gridScreen, "OpenGridApp", {}, "Grid Monitor", {
		hold = 0.2,
		distance = 9,
		objectText = "GRID CONSOLE"
	})

	local battery = Builder.box(model, CFrame.new(origin.X + 45, 4.5, origin.Z - 6), Vector3.new(14, 8, 20), Color3.fromRGB(74, 82, 88), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true
	})
	battery.Name = "BatteryContainer"
	Builder.box(model, CFrame.new(origin.X + 45, 6, origin.Z + 4.3), Vector3.new(10, 3, 0.3), ACCENT, Enum.Material.Neon, {
		cancollide = false,
		canquery = false,
		castshadow = false
	})

	local sign = Builder.signBoard(model, CFrame.lookAt(Vector3.new(origin.X, height + 5, origin.Z + depth / 2 + 1.4), Vector3.new(origin.X, height + 5, origin.Z + 100)), Vector3.new(40, 6, 0.4), "AURORA WIND FARM\nSERVICE BUILDING", {
		boardColor = Color3.fromRGB(10, 26, 32),
		textColor = Color3.fromRGB(140, 250, 230),
		trimColor = ACCENT,
		backText = "AURORA WIND FARM"
	})
	Builder.billboard(sign, "AURORA WIND FARM", "RENEWABLE OPERATIONS", {
		offset = Vector3.new(0, 7, 0),
		size = UDim2.fromOffset(520, 120)
	})

	return model
end

function WindFarm.build(parent)
	local folder = Builder.folder(parent, "WindFarm")
	local zoneCenter = Vector3.new(600, 0, -855)
	Builder.groundPad(folder, zoneCenter, 640, 450, Color3.fromRGB(122, 130, 112), Enum.Material.Grass)
	Builder.fence(folder, zoneCenter, 640, 450, 7, {
		color = Color3.fromRGB(96, 108, 112),
		gateSide = "South",
		gateGap = 30,
		gateOffset = -100,
		postSpacing = 14
	})

	local paths = {
		{ center = Vector3.new(500, 0, -730), size = Vector2.new(16, 200) },
		{ center = Vector3.new(660, 0, -800), size = Vector2.new(340, 16) },
		{ center = Vector3.new(800, 0, -760), size = Vector2.new(16, 110) },
		{ center = Vector3.new(430, 0, -850), size = Vector2.new(16, 60) }
	}
	for _, path in ipairs(paths) do
		Builder.box(folder, CFrame.new(path.center.X, 0.45, path.center.Z), Vector3.new(path.size.X, 0.1, path.size.Y), Color3.fromRGB(138, 134, 124), Enum.Material.Ground, {
			cancollide = false,
			castshadow = false
		})
	end

	for index, position in ipairs(Layout.WindTurbines) do
		buildTurbine(folder, position, index)
	end
	buildServiceBuilding(folder)

	Builder.nightLamp(folder, Vector3.new(500, 11, -660), Color3.fromRGB(200, 255, 236), {
		brightness = 1.6,
		range = 46
	})
	Builder.nightLamp(folder, Vector3.new(700, 11, -800), Color3.fromRGB(200, 255, 236), {
		brightness = 1.4,
		range = 44
	})

	local gateSign = Builder.signBoard(folder, CFrame.lookAt(Vector3.new(500, 8, -645), Vector3.new(500, 8, -400)), Vector3.new(26, 7, 0.4), "AURORA WIND FARM\nAUTHORIZED PERSONNEL ONLY", {
		boardColor = Color3.fromRGB(10, 26, 32),
		textColor = Color3.fromRGB(140, 250, 230),
		trimColor = ACCENT
	})
	Builder.billboard(gateSign, "AURORA WIND FARM", "SITE GATE", {
		offset = Vector3.new(0, 7, 0)
	})

	return folder
end

return WindFarm
