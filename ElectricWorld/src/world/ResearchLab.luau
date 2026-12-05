local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)
local Builder = require(script.Parent.Builder)
local Layout = require(script.Parent.Layout)

local ResearchLab = {}

local WALL = Color3.fromRGB(216, 218, 214)
local ACCENT = Color3.fromRGB(0, 186, 255)
local DARK = Color3.fromRGB(20, 34, 44)
local STEEL = Color3.fromRGB(118, 126, 134)

local function buildInterior(parent, center, width, depth)
	local floor = Builder.box(parent, CFrame.new(center.X, 0.7, center.Z), Vector3.new(width - 4, 0.6, depth - 4), Color3.fromRGB(206, 208, 204), Enum.Material.SmoothPlastic, {
		cancollide = true,
		castshadow = false
	})
	floor.Name = "LabFloor"

	Builder.box(parent, CFrame.new(center.X, 0.74, center.Z), Vector3.new(10, 0.1, depth - 12), Color3.fromRGB(230, 190, 60), Enum.Material.SmoothPlastic, {
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	Builder.box(parent, CFrame.new(center.X, 0.74, center.Z), Vector3.new(width - 12, 0.1, 10), Color3.fromRGB(230, 190, 60), Enum.Material.SmoothPlastic, {
		cancollide = false,
		canquery = false,
		castshadow = false
	})

	local reception = Builder.box(parent, CFrame.new(center.X - 45, 3.4, center.Z), Vector3.new(30, 4, 9), Color3.fromRGB(58, 72, 82), Enum.Material.SmoothPlastic, {
		cancollide = true,
		castshadow = true
	})
	reception.Name = "ReceptionDesk"
	Builder.box(parent, CFrame.new(center.X - 45, 5.5, center.Z), Vector3.new(31, 0.5, 10), Color3.fromRGB(86, 100, 108), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	local logo = Builder.box(parent, CFrame.new(center.X - 45, 13, center.Z - 70), Vector3.new(46, 14, 0.5), Color3.fromRGB(16, 30, 40), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(logo, Enum.NormalId.Back, "POWER SYSTEMS\nRESEARCH LAB", {
		textColor = Color3.fromRGB(130, 230, 255),
		backgroundTransparency = 1
	})

	local clockConsole = Builder.box(parent, CFrame.new(center.X - 58, 1.1, center.Z - 22), Vector3.new(7, 2.2, 5), Color3.fromRGB(48, 60, 70), Enum.Material.Metal, {
		cancollide = true,
		castshadow = false
	})
	local clockScreen = Builder.box(parent, CFrame.new(center.X - 58, 2.8, center.Z - 19.4), Vector3.new(6.6, 3.4, 0.35), Color3.fromRGB(12, 32, 42), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(clockScreen, Enum.NormalId.Back, "RESEARCHER\nCLOCK IN", {
		textColor = Color3.fromRGB(130, 230, 255),
		backgroundTransparency = 1
	})
	Builder.interact(clockScreen, "ClockStation", { job = "researcher" }, "Clock In", {
		hold = 0.6,
		distance = 10,
		objectText = "RESEARCHER STATION"
	})

	local missionBoard = Builder.box(parent, CFrame.new(center.X - 20, 6, center.Z - 70), Vector3.new(24, 12, 0.5), Color3.fromRGB(16, 30, 40), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(missionBoard, Enum.NormalId.Back, "RESEARCH\nCONTRACTS\n\nOPEN MISSION BOARD", {
		textColor = Color3.fromRGB(255, 220, 130),
		backgroundTransparency = 1,
		font = Enum.Font.Code
	})
	Builder.interact(missionBoard, "OpenMissionsApp", {}, "Mission Board", {
		hold = 0.2,
		distance = 11,
		objectText = "RESEARCH CONTRACTS"
	})

	local terminalBase = Builder.box(parent, CFrame.new(center.X + 10, 2.2, center.Z + 18), Vector3.new(26, 4, 14), Color3.fromRGB(38, 52, 62), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true
	})
	terminalBase.Name = "ResearchTerminal"
	local terminalScreen = Builder.box(parent, CFrame.new(center.X + 10, 7.6, center.Z + 18), Vector3.new(24, 11, 0.8), Color3.fromRGB(12, 30, 42), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(terminalScreen, Enum.NormalId.Front, "GRID RESEARCH TERMINAL\n\nANALYSIS READY\nSELECT RESEARCH PROJECT", {
		textColor = Color3.fromRGB(130, 230, 255),
		backgroundTransparency = 1,
		font = Enum.Font.Code
	})
	Builder.surfaceText(terminalScreen, Enum.NormalId.Back, "RESEARCH TERMINAL", {
		textColor = Color3.fromRGB(130, 230, 255),
		backgroundTransparency = 1,
		font = Enum.Font.Code
	})
	Builder.interact(terminalScreen, "ResearchTerminal", {}, "Use Terminal", {
		hold = 0.6,
		distance = 12,
		objectText = "GRID RESEARCH TERMINAL"
	})

	local gridConsole = Builder.box(parent, CFrame.new(center.X + 42, 2.2, center.Z + 24), Vector3.new(10, 4, 6), Color3.fromRGB(38, 52, 62), Enum.Material.Metal, {
		cancollide = true,
		castshadow = false
	})
	local gridScreen = Builder.box(parent, CFrame.new(center.X + 42, 4.8, center.Z + 24), Vector3.new(9, 4, 0.5), Color3.fromRGB(12, 30, 42), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(gridScreen, Enum.NormalId.Back, "GRID\nANALYSIS", {
		textColor = Color3.fromRGB(130, 230, 255),
		backgroundTransparency = 1,
		font = Enum.Font.Code
	})
	Builder.interact(gridScreen, "OpenGridApp", {}, "Grid Monitor", {
		hold = 0.2,
		distance = 10,
		objectText = "GRID ANALYSIS CONSOLE"
	})

	local coilX = center.X + 58
	local coilZ = center.Z - 48
	Builder.box(parent, CFrame.new(coilX, 0.8, coilZ), Vector3.new(34, 1, 34), Color3.fromRGB(70, 76, 82), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = false
	})
	Builder.cylinder(parent, Vector3.new(coilX, 6, coilZ), 1.6, 10, Color3.fromRGB(204, 170, 96), {
		axis = "y",
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = true
	})
	for ringIndex = 1, 6 do
		Builder.cylinder(parent, Vector3.new(coilX, 2.2 + ringIndex * 1.3, coilZ), 2.6, 0.25, Color3.fromRGB(234, 198, 110), {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
	end
	local torusTop = Builder.ball(parent, Vector3.new(coilX, 13.4, coilZ), 5.2, Color3.fromRGB(84, 92, 100), {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = true
	})
	Builder.surfaceText(torusTop, Enum.NormalId.Top, "HIGH VOLTAGE", {
		textColor = Color3.fromRGB(255, 210, 120),
		backgroundTransparency = 1
	})
	for sparkIndex = 1, 4 do
		local spark = Builder.ball(parent, Vector3.new(coilX + math.cos(sparkIndex) * 3, 13.5 + sparkIndex * 0.4, coilZ + math.sin(sparkIndex) * 3), 0.4, Color3.fromRGB(160, 230, 255), {
			material = Enum.Material.Neon,
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		Builder.pointLight(spark, Color3.fromRGB(130, 220, 255), 1.2, 16, { night = false, enabled = true })
	end
	Builder.railing(parent, CFrame.new(coilX, 1.2, coilZ - 17), 34, 4.5, Color3.fromRGB(230, 190, 60), {
		spacing = 6
	})
	Builder.railing(parent, CFrame.new(coilX, 1.2, coilZ + 17), 34, 4.5, Color3.fromRGB(230, 190, 60), {
		spacing = 6
	})
	Builder.railing(parent, CFrame.new(coilX - 17, 1.2, coilZ) * CFrame.Angles(0, math.rad(90), 0), 34, 4.5, Color3.fromRGB(230, 190, 60), {
		spacing = 6
	})
	Builder.railing(parent, CFrame.new(coilX + 17, 1.2, coilZ) * CFrame.Angles(0, math.rad(90), 0), 34, 4.5, Color3.fromRGB(230, 190, 60), {
		spacing = 6
	})

	for rackIndex = 0, 3 do
		local x = center.X - 70 + rackIndex * 14
		Builder.box(parent, CFrame.new(x, 5, center.Z - 56), Vector3.new(8, 10, 18), Color3.fromRGB(26, 36, 44), Enum.Material.Metal, {
			cancollide = true,
			castshadow = true
		})
		for lightIndex = 0, 3 do
			Builder.box(parent, CFrame.new(x, 2.5 + lightIndex * 2, center.Z - 46.8), Vector3.new(1.2, 0.4, 0.2), Color3.fromRGB(80, 220, 190), Enum.Material.Neon, {
				cancollide = false,
				canquery = false,
				castshadow = false
			})
		end
	end

	local hologramBase = Builder.cylinder(parent, Vector3.new(center.X + 44, 1.4, center.Z), 10, 2, Color3.fromRGB(50, 62, 72), {
		axis = "y",
		material = Enum.Material.Metal,
		cancollide = true,
		castshadow = false
	})
	hologramBase.Name = "HologramTable"
	for ringIndex = 1, 4 do
		local ring = Builder.cylinder(parent, Vector3.new(center.X + 44, 4 + ringIndex * 1.7, center.Z), 6 - ringIndex * 0.6, 0.12, ACCENT, {
			material = Enum.Material.Neon,
			transparency = 0.35,
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		ring.Name = "HoloRing"
	end
	local holoCore = Builder.ball(parent, Vector3.new(center.X + 44, 10.5, center.Z), 1.4, Color3.fromRGB(140, 230, 255), {
		material = Enum.Material.Neon,
		transparency = 0.15,
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	Builder.pointLight(holoCore, ACCENT, 2.4, 30, { night = false, enabled = true })

	local bench = Builder.box(parent, CFrame.new(center.X + 22, 2.8, center.Z - 28), Vector3.new(40, 1.2, 14), Color3.fromRGB(60, 72, 82), Enum.Material.Metal, {
		cancollide = true,
		castshadow = false
	})
	bench.Name = "LabBench"
	for sampleIndex = 0, 4 do
		Builder.cylinder(parent, Vector3.new(center.X + 6 + sampleIndex * 8, 4, center.Z - 28), 1.4, 2.2, Color3.fromRGB(120, 180, 190), {
			material = Enum.Material.Glass,
			transparency = 0.25,
			cancollide = false,
			castshadow = false
		})
	end

	local robotBase = Builder.cylinder(parent, Vector3.new(center.X + 30, 1.8, center.Z - 58), 5, 1.8, Color3.fromRGB(56, 66, 74), {
		axis = "y",
		material = Enum.Material.Metal,
		cancollide = true,
		castshadow = false
	})
	robotBase.Name = "RobotArmBase"
	local jointA = Vector3.new(center.X + 30, 3, center.Z - 58)
	local jointB = Vector3.new(center.X + 24, 12, center.Z - 54)
	local jointC = Vector3.new(center.X + 34, 16, center.Z - 50)
	Builder.cylinderBetween(parent, jointA, jointB, 1.5, Color3.fromRGB(236, 186, 58), {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = true
	})
	Builder.cylinderBetween(parent, jointB, jointC, 1.1, Color3.fromRGB(236, 186, 58), {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = true
	})
	Builder.cylinderBetween(parent, jointC, jointC + Vector3.new(3, -4, 0), 0.6, STEEL, {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = false
	})
	for _, joint in ipairs({ jointA, jointB, jointC }) do
		Builder.ball(parent, joint, 1.8, Color3.fromRGB(64, 76, 84), {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
	end

	local shelf = Builder.box(parent, CFrame.new(center.X + 70, 4, center.Z + 50), Vector3.new(24, 8, 8), Color3.fromRGB(72, 78, 82), Enum.Material.Metal, {
		cancollide = true,
		castshadow = false
	})
	shelf.Name = "BatteryShelf"
	for cellIndex = 0, 3 do
		Builder.box(parent, CFrame.new(center.X + 62 + cellIndex * 5, 5, center.Z + 50), Vector3.new(3.6, 5.5, 6), Color3.fromRGB(30, 46, 54), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
		Builder.box(parent, CFrame.new(center.X + 62 + cellIndex * 5, 7.9, center.Z + 47), Vector3.new(2.4, 0.3, 0.2), Color3.fromRGB(80, 230, 190), Enum.Material.Neon, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
	end

	for lightIndex = 0, 4 do
		local lightPart = Builder.box(parent, CFrame.new(center.X - 60 + lightIndex * 30, 36, center.Z), Vector3.new(10, 0.4, 2), Color3.fromRGB(240, 246, 255), Enum.Material.Neon, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		Builder.pointLight(lightPart, Color3.fromRGB(220, 236, 255), 1.7, 40, { night = false, enabled = true })
	end
end

function ResearchLab.build(parent)
	local folder = Builder.folder(parent, "ResearchLab")
	local zoneCenter = Vector3.new(290, 0, -525)
	local center = Layout.ResearchBuilding.center
	local width = Layout.ResearchBuilding.size.X
	local depth = Layout.ResearchBuilding.size.Y
	local height = Layout.ResearchBuilding.height
	local halfX = width / 2
	local halfZ = depth / 2

	Builder.groundPad(folder, zoneCenter, 280, 190, Color3.fromRGB(128, 132, 124), Enum.Material.Grass)
	Builder.fence(folder, zoneCenter, 280, 190, 7, {
		color = Color3.fromRGB(100, 110, 116),
		gateSide = "West",
		gateGap = 26,
		gateOffset = 5,
		postSpacing = 11
	})
	Builder.groundPad(folder, center, width + 36, depth + 36, Color3.fromRGB(150, 150, 142), Enum.Material.Concrete)
	Builder.groundPad(folder, Vector3.new(216, 0, center.Z), 60, 40, Color3.fromRGB(140, 140, 132), Enum.Material.Concrete)

	Builder.box(folder, CFrame.new(center.X, height / 2, center.Z - halfZ), Vector3.new(width, height, 2), WALL, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(folder, CFrame.new(center.X, height / 2, center.Z + halfZ), Vector3.new(width, height, 2), WALL, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(folder, CFrame.new(center.X + halfX, height / 2, center.Z), Vector3.new(2, height, depth), WALL, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	local gateZ = -520
	local gateGap = 20
	local northSegment = (gateZ - gateGap / 2) - (center.Z - halfZ)
	local southSegment = (center.Z + halfZ) - (gateZ + gateGap / 2)
	Builder.box(folder, CFrame.new(center.X - halfX, height / 2, (center.Z - halfZ) + northSegment / 2), Vector3.new(2, height, northSegment), WALL, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(folder, CFrame.new(center.X - halfX, height / 2, (gateZ + gateGap / 2) + southSegment / 2), Vector3.new(2, height, southSegment), WALL, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(folder, CFrame.new(center.X - halfX, height - 2.5, gateZ), Vector3.new(2, 5, gateGap), WALL, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(folder, CFrame.new(center.X, height + 0.6, center.Z), Vector3.new(width + 6, 1.2, depth + 6), Color3.fromRGB(88, 98, 106), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true
	})

	for _, side in ipairs({ -1, 1 }) do
		local z = center.Z + side * (halfZ - 1.15)
		local band = Builder.box(folder, CFrame.new(center.X, 27, z), Vector3.new(width - 24, 14, 0.3), Color3.fromRGB(42, 106, 140), Enum.Material.Glass, {
			transparency = 0.25,
			cancollide = false,
			castshadow = false
		})
		Builder.tag(band, Config.WindowTag)
	end
	for bandIndex = 0, 2 do
		local x = center.X - halfX - 0.15
		local band = Builder.box(folder, CFrame.new(x, 26, center.Z - 55 + bandIndex * 34), Vector3.new(0.3, 16, 22), Color3.fromRGB(42, 106, 140), Enum.Material.Glass, {
			transparency = 0.25,
			cancollide = false,
			castshadow = false
		})
		Builder.tag(band, Config.WindowTag)
	end

	local door = Builder.box(folder, CFrame.new(center.X - halfX - 0.2, 4.8, gateZ), Vector3.new(0.4, 9.6, gateGap - 2), Color3.fromRGB(40, 74, 92), Enum.Material.Glass, {
		transparency = 0.3,
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(door, Enum.NormalId.Left, "RESEARCH\nLAB", {
		textColor = Color3.fromRGB(170, 238, 255),
		backgroundTransparency = 1
	})

	Builder.box(folder, CFrame.new(center.X - halfX - 9, 12.5, gateZ), Vector3.new(20, 0.8, gateGap + 18), Color3.fromRGB(70, 82, 90), Enum.Material.Metal, {
		cancollide = false,
		castshadow = true
	})
	for _, side in ipairs({ -1, 1 }) do
		Builder.cylinderBetween(folder, Vector3.new(center.X - halfX - 18, 0.5, gateZ + side * 15), Vector3.new(center.X - halfX - 18, 12.5, gateZ + side * 15), 0.4, STEEL, {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
	end

	buildInterior(folder, center, width, depth)

	local sign = Builder.signBoard(folder, CFrame.lookAt(Vector3.new(center.X - halfX - 1.2, 24, center.Z + 25), Vector3.new(center.X - halfX - 200, 24, center.Z + 25)), Vector3.new(54, 9, 0.5), "POWER SYSTEMS\nRESEARCH LAB", {
		boardColor = Color3.fromRGB(10, 26, 36),
		textColor = Color3.fromRGB(160, 236, 255),
		trimColor = ACCENT,
		backText = "POWER SYSTEMS RESEARCH LAB"
	})
	Builder.billboard(sign, "POWER SYSTEMS LAB", "RESEARCH & DEVELOPMENT", {
		offset = Vector3.new(0, 10, 0),
		size = UDim2.fromOffset(560, 130)
	})

	local domeBase = Builder.box(folder, CFrame.new(center.X + 60, height + 2, center.Z + 30), Vector3.new(20, 3, 20), Color3.fromRGB(84, 92, 98), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true
	})
	domeBase.Name = "ObservatoryBase"
	local dishPivot = CFrame.new(center.X + 60, height + 6, center.Z + 30) * CFrame.Angles(math.rad(-30), math.rad(35), 0)
	local dish = Builder.cylinder(folder, Vector3.new(center.X + 60, height + 6, center.Z + 30), 9, 2, Color3.fromRGB(224, 226, 222), {
		axis = "y",
		cancollide = false,
		castshadow = true
	})
	dish.CFrame = dishPivot
	dish.Name = "ResearchDish"
	Builder.cylinderBetween(folder, Vector3.new(center.X + 60, height + 4, center.Z + 30), Vector3.new(center.X + 60, height + 10, center.Z + 30), 0.8, STEEL, {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = false
	})
	local mastBase = Vector3.new(center.X - 60, height, center.Z - 30)
	Builder.cylinderBetween(folder, mastBase, mastBase + Vector3.new(0, 26, 0), 0.4, STEEL, {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = false
	})
	Builder.aviation(Builder.ball(folder, mastBase + Vector3.new(0, 27, 0), 0.2, Color3.fromRGB(255, 48, 48), {
		transparency = 1,
		cancollide = false,
		canquery = false,
		castshadow = false
	}), Vector3.new(0, 0, 0))

	for hvacIndex = 0, 2 do
		Builder.box(folder, CFrame.new(center.X - 30 + hvacIndex * 30, height + 2.4, center.Z - 25), Vector3.new(16, 4, 12), Color3.fromRGB(152, 158, 160), Enum.Material.Metal, {
			cancollide = true,
			castshadow = true
		})
	end

	Builder.nightLamp(folder, Vector3.new(170, 10, -500), Color3.fromRGB(180, 232, 255), {
		brightness = 1.8,
		range = 44
	})
	Builder.nightLamp(folder, Vector3.new(250, 10, -540), Color3.fromRGB(180, 232, 255), {
		brightness = 1.4,
		range = 40
	})

	return folder
end

return ResearchLab
