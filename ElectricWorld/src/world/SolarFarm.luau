local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)
local Builder = require(script.Parent.Builder)
local Layout = require(script.Parent.Layout)

local SolarFarm = {}

local PANEL_BLUE = Color3.fromRGB(28, 58, 96)
local FRAME = Color3.fromRGB(158, 166, 170)
local ACCENT = Color3.fromRGB(246, 198, 54)
local DIRT = Color3.fromRGB(140, 134, 122)

local function buildPanelArray(parent, position, rowIndex, columnIndex)
	local model = Builder.model(parent, string.format("PV_%d_%d", rowIndex, columnIndex))
	local size = Vector3.new(Layout.Solar.panelWidth, 0.35, 15)
	local panelCf = CFrame.new(position.X, 4.6, position.Z) * CFrame.Angles(math.rad(20), 0, 0)
	local glass = Builder.box(model, panelCf, size, PANEL_BLUE, Enum.Material.Glass, {
		reflectance = 0.28,
		cancollide = false,
		castshadow = false,
		transparency = 0.08
	})
	glass.Name = "PVPanel"
	Builder.box(model, panelCf, Vector3.new(size.X + 0.5, 0.18, size.Z + 0.5), FRAME, Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	}).Name = "PanelFrame"

	local rearLegHeight = 4.9
	local frontLegHeight = 3.1
	local spanZ = size.Z / 2 - 1.4
	for _, sideX in ipairs({ -1, 1 }) do
		local x = position.X + sideX * (size.X / 2 - 1.8)
		local frontBase = Vector3.new(x, 0.5, position.Z + spanZ)
		local frontTop = Vector3.new(x, frontLegHeight, position.Z + spanZ)
		Builder.cylinderBetween(model, frontBase, frontTop, 0.16, FRAME, {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
		local rearBase = Vector3.new(x, 0.5, position.Z - spanZ)
		local rearTop = Vector3.new(x, rearLegHeight, position.Z - spanZ)
		Builder.cylinderBetween(model, rearBase, rearTop, 0.16, FRAME, {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
		Builder.cylinderBetween(model, frontTop, rearTop, 0.1, FRAME, {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
	end
	return model
end

local function buildInverter(parent, position, unitIndex)
	local model = Builder.model(parent, "Inverter" .. unitIndex)
	local body = Builder.box(model, CFrame.new(position.X, 2.4, position.Z), Vector3.new(5, 4.4, 3), Color3.fromRGB(52, 64, 72), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true
	})
	body.Name = "InverterCabinet"
	local screen = Builder.box(model, CFrame.new(position.X, 2.9, position.Z + 1.55), Vector3.new(4.2, 2.4, 0.25), Color3.fromRGB(12, 34, 42), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(screen, Enum.NormalId.Back, "INV-" .. string.format("%02d", unitIndex) .. "\nDC 0.82 KV\nOUTPUT READY", {
		textColor = Color3.fromRGB(255, 230, 140),
		backgroundTransparency = 1,
		font = Enum.Font.Code
	})
	Builder.interact(screen, "CalibrateInverter", { plant = "solar", unit = unitIndex }, "Calibrate", {
		hold = 0.9,
		distance = 12,
		objectText = "SOLAR INVERTER INV-" .. string.format("%02d", unitIndex)
	})
	Builder.box(model, CFrame.new(position.X, 4.9, position.Z), Vector3.new(5.4, 0.3, 3.4), FRAME, Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	return model
end

local function buildControlBuilding(parent)
	local model = Builder.model(parent, "SolarControlBuilding")
	local origin = Vector3.new(950, 0, 580)
	local width = 62
	local depth = 38
	local height = 15
	Builder.groundPad(model, origin, 90, 62, Color3.fromRGB(144, 144, 134), Enum.Material.Concrete)
	Builder.box(model, CFrame.new(origin.X, 0.7, origin.Z), Vector3.new(width - 2, 0.8, depth - 2), Color3.fromRGB(88, 94, 92), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = false
	})
	Builder.box(model, CFrame.new(origin.X - 20.5, height / 2, origin.Z - depth / 2), Vector3.new(41, height, 2), Color3.fromRGB(222, 220, 210), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(origin.X + 22.5, height / 2, origin.Z - depth / 2), Vector3.new(17, height, 2), Color3.fromRGB(222, 220, 210), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(origin.X + 14, (height + 7) / 2, origin.Z - depth / 2), Vector3.new(8, height - 7, 2), Color3.fromRGB(222, 220, 210), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(origin.X, height / 2, origin.Z + depth / 2), Vector3.new(width, height, 2), Color3.fromRGB(222, 220, 210), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(origin.X - width / 2, height / 2, origin.Z), Vector3.new(2, height, depth), Color3.fromRGB(222, 220, 210), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(origin.X + width / 2, height / 2, origin.Z), Vector3.new(2, height, depth), Color3.fromRGB(222, 220, 210), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(origin.X, height + 0.5, origin.Z), Vector3.new(width + 4, 1, depth + 4), Color3.fromRGB(96, 104, 104), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true
	})

	local frontWallZ = origin.Z - depth / 2
	Builder.box(model, CFrame.new(origin.X - 16, 6.5, frontWallZ - 0.1), Vector3.new(24, 9, 0.35), Color3.fromRGB(58, 126, 146), Enum.Material.Glass, {
		transparency = 0.28,
		cancollide = false,
		castshadow = false
	})
	local door = Builder.box(model, CFrame.new(origin.X + 14, 4.5, frontWallZ - 0.2), Vector3.new(8, 7, 0.3), Color3.fromRGB(42, 68, 82), Enum.Material.Glass, {
		transparency = 0.35,
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(door, Enum.NormalId.Front, "SOLARIS\nCONTROL", {
		textColor = Color3.fromRGB(255, 238, 170),
		backgroundTransparency = 1
	})

	local scada = Builder.box(model, CFrame.new(origin.X, 8.8, origin.Z + depth / 2 - 0.9), Vector3.new(46, 11, 0.4), Color3.fromRGB(14, 32, 38), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(scada, Enum.NormalId.Front, "SOLARIS PV SCADA\nIRRADIANCE  820 W/M2\nOUTPUT  0 MW\nINVERTERS  0 / 8", {
		textColor = Color3.fromRGB(255, 230, 140),
		backgroundTransparency = 1,
		font = Enum.Font.Code
	})
	Builder.box(model, CFrame.new(origin.X - 4, 3.6, origin.Z + 4), Vector3.new(46, 3.4, 10), Color3.fromRGB(70, 78, 82), Enum.Material.Metal, {
		cancollide = true,
		castshadow = false
	})
	local clockScreen = Builder.box(model, CFrame.new(origin.X - 14, 6, origin.Z + 3.3), Vector3.new(9, 3.8, 0.4), Color3.fromRGB(14, 32, 38), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(clockScreen, Enum.NormalId.Front, "RENEWABLE TECH\nCLOCK IN", {
		textColor = Color3.fromRGB(255, 230, 140),
		backgroundTransparency = 1
	})
	Builder.interact(clockScreen, "ClockStation", { job = "renewable_technician" }, "Clock In", {
		hold = 0.6,
		distance = 10,
		objectText = "RENEWABLE TECHNICIAN STATION"
	})
	local gridScreen = Builder.box(model, CFrame.new(origin.X + 14, 6, origin.Z + 3.3), Vector3.new(7, 3.6, 0.4), Color3.fromRGB(14, 32, 38), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(gridScreen, Enum.NormalId.Front, "GRID", {
		textColor = Color3.fromRGB(255, 230, 140),
		backgroundTransparency = 1
	})
	Builder.interact(gridScreen, "OpenGridApp", {}, "Grid Monitor", {
		hold = 0.2,
		distance = 9,
		objectText = "GRID CONSOLE"
	})

	local sign = Builder.signBoard(model, CFrame.new(origin.X, height + 4.4, frontWallZ - 1.6), Vector3.new(46, 6, 0.4), "SOLARIS PV FARM", {
		boardColor = Color3.fromRGB(12, 28, 34),
		textColor = Color3.fromRGB(255, 232, 150),
		trimColor = ACCENT,
		backText = "SOLARIS PV FARM"
	})
	Builder.billboard(sign, "SOLARIS PV FARM", "SOLAR GENERATION", {
		offset = Vector3.new(0, 8, 0),
		size = UDim2.fromOffset(540, 120)
	})

	for index = 0, 1 do
		local x = origin.X + 48 + index * 16
		Builder.box(model, CFrame.new(x, 3.4, origin.Z + 8), Vector3.new(10, 6.4, 12), Color3.fromRGB(70, 78, 84), Enum.Material.Metal, {
			cancollide = true,
			castshadow = true
		})
		Builder.cylinder(model, Vector3.new(x, 8.4, origin.Z + 8), 1.8, 5, Color3.fromRGB(190, 186, 172), {
			material = Enum.Material.Marble,
			cancollide = false,
			castshadow = false
		})
	end

	return model
end

function SolarFarm.build(parent)
	local folder = Builder.folder(parent, "SolarFarm")
	local zoneCenter = Vector3.new(825, 0, 775)
	Builder.groundPad(folder, zoneCenter, 590, 490, Color3.fromRGB(134, 136, 118), Enum.Material.Grass)
	Builder.fence(folder, zoneCenter, 590, 490, 7, {
		color = Color3.fromRGB(102, 112, 106),
		gateSide = "North",
		gateGap = 30,
		gateOffset = 25,
		postSpacing = 13
	})

	Builder.box(folder, CFrame.new(850, 0.45, 790), Vector3.new(18, 0.1, 520), Color3.fromRGB(146, 140, 128), Enum.Material.Ground, {
		cancollide = false,
		castshadow = false
	})
	Builder.box(folder, CFrame.new(950, 0.46, 610), Vector3.new(16, 0.1, 120), Color3.fromRGB(146, 140, 128), Enum.Material.Ground, {
		cancollide = false,
		castshadow = false
	})

	local rowZ = {}
	for rowIndex = 1, Layout.Solar.rows do
		local z = Layout.Solar.startZ + (rowIndex - 1) * Layout.Solar.rowSpacing
		table.insert(rowZ, z)
		for columnIndex = 1, Layout.Solar.westCount do
			local x = Layout.Solar.westStartX + (columnIndex - 1) * Layout.Solar.panelSpacing
			buildPanelArray(folder, Vector3.new(x, 0, z), rowIndex, columnIndex)
		end
		for columnIndex = 1, Layout.Solar.eastCount do
			local x = Layout.Solar.eastStartX + (columnIndex - 1) * Layout.Solar.panelSpacing
			buildPanelArray(folder, Vector3.new(x, 0, z), rowIndex, columnIndex + 20)
		end
	end

	local interactiveRows = { 1, 3, 5, 7 }
	for _, rowIndex in ipairs(interactiveRows) do
		local z = rowZ[rowIndex]
		buildInverter(folder, Vector3.new(792, 0, z), rowIndex)
		buildInverter(folder, Vector3.new(865, 0, z), rowIndex + 10)
		Builder.signBoard(folder, CFrame.lookAt(Vector3.new(792, 5.8, z), Vector3.new(792, 5.8, z + 50)), Vector3.new(8, 3, 0.3), "ROW " .. rowIndex .. "\nSOLAR ARRAY", {
			boardColor = Color3.fromRGB(12, 30, 34),
			textColor = Color3.fromRGB(255, 232, 150),
			trimColor = ACCENT
		})
	end

	buildControlBuilding(folder)

	for lampIndex = 0, 3 do
		Builder.nightLamp(folder, Vector3.new(834, 10, 620 + lampIndex * 90), Color3.fromRGB(255, 234, 172), {
			brightness = 1.5,
			range = 46
		})
	end

	Builder.box(folder, CFrame.new(840, 0.45, 900), Vector3.new(80, 0.1, 10), DIRT, Enum.Material.Ground, {
		cancollide = false,
		castshadow = false
	})

	local gateSign = Builder.signBoard(folder, CFrame.lookAt(Vector3.new(850, 8, 550), Vector3.new(850, 8, 400)), Vector3.new(28, 7, 0.4), "SOLARIS PV FARM\nAUTHORIZED PERSONNEL ONLY", {
		boardColor = Color3.fromRGB(12, 28, 34),
		textColor = Color3.fromRGB(255, 232, 150),
		trimColor = ACCENT
	})
	Builder.billboard(gateSign, "SOLARIS PV FARM", "SITE GATE", {
		offset = Vector3.new(0, 7, 0)
	})

	return folder
end

return SolarFarm
