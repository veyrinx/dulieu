local CollectionService = game:GetService("CollectionService")

local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)
local Builder = require(script.Parent.Builder)
local Layout = require(script.Parent.Layout)
local Roads = require(script.Parent.Roads)

local Substation = {}

local STEEL = Color3.fromRGB(96, 104, 112)
local YELLOW = Color3.fromRGB(242, 192, 46)

local function bushing(parent, position, height, radius)
	local stack = Builder.model(parent, "Bushing")
	for index = 0, 5 do
		local segmentHeight = height / 6
		Builder.cylinder(stack, position + Vector3.new(0, segmentHeight * index + segmentHeight / 2, 0), radius + (index % 2 == 0 and 0.15 or 0), segmentHeight, Color3.fromRGB(200, 198, 190), {
			material = Enum.Material.Marble,
			cancollide = false,
			castshadow = false
		})
		Builder.cylinder(stack, position + Vector3.new(0, segmentHeight * (index + 1), 0), radius + 0.3, 0.25, Color3.fromRGB(160, 156, 148), {
			material = Enum.Material.Marble,
			cancollide = false,
			castshadow = false
		})
	end
	return stack
end

local function buildTransformer(parent, position, id, interactive)
	local model = Builder.model(parent, "Transformer" .. id)
	Builder.groundPad(model, position, 34, 28, Color3.fromRGB(120, 118, 110), Enum.Material.Concrete)
	local bund = Builder.box(model, CFrame.new(position.X, 0.9, position.Z), Vector3.new(30, 0.8, 24), Color3.fromRGB(146, 142, 130), Enum.Material.Concrete, {
		cancollide = false,
		castshadow = false
	})
	bund.Name = "OilBund"

	Builder.box(model, CFrame.new(position.X, 5.4, position.Z), Vector3.new(18, 8, 12), Color3.fromRGB(74, 84, 92), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true,
		name = "Tank"
	})
	Builder.box(model, CFrame.new(position.X, 9.8, position.Z), Vector3.new(16, 0.8, 10), Color3.fromRGB(92, 100, 108), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	for index = 0, 7 do
		local x = position.X - 11 + index * 3
		Builder.box(model, CFrame.new(x, 5.4, position.Z + 7.2), Vector3.new(1.2, 5.2, 2.4), Color3.fromRGB(110, 116, 122), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
		Builder.box(model, CFrame.new(x, 5.4, position.Z - 7.2), Vector3.new(1.2, 5.2, 2.4), Color3.fromRGB(110, 116, 122), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
	end
	Builder.cylinder(model, position + Vector3.new(0, 13.4, 0), 3.6, 3, Color3.fromRGB(138, 142, 146), {
		axis = "x",
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = false
	})

	for _, side in ipairs({ -1, 1 }) do
		bushing(model, Vector3.new(position.X + side * 5, 11, position.Z), 7, 0.8)
		bushing(model, Vector3.new(position.X + side * 5, 18.4, position.Z), 1.2, 0.35)
	end

	local cabinet = Builder.box(model, CFrame.new(position.X + 12, 3.4, position.Z - 8), Vector3.new(4.6, 6, 4), Color3.fromRGB(58, 72, 84), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true,
		name = "ControlCabinet"
	})
	Builder.surfaceText(cabinet, Enum.NormalId.Back, "TRANSFORMER\n" .. id, {
		textColor = Color3.fromRGB(120, 220, 255),
		backgroundTransparency = 0.3,
		backgroundColor = Color3.fromRGB(8, 18, 28),
		font = Enum.Font.Code,
		padding = 3
	})
	local gauge = Builder.box(model, CFrame.new(position.X + 12, 7.2, position.Z - 8), Vector3.new(3.2, 2.4, 0.4), Color3.fromRGB(14, 34, 48), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(gauge, Enum.NormalId.Back, "230 KV\nONLINE", {
		textColor = Color3.fromRGB(60, 230, 140),
		backgroundTransparency = 1,
		font = Enum.Font.Code
	})

	local sparkAnchor = Builder.part(model, {
		size = Vector3.new(0.4, 0.4, 0.4),
		pos = position + Vector3.new(0, 19.8, 0),
		transparency = 1,
		cancollide = false,
		canquery = false,
		castshadow = false,
		name = "SparkAnchor"
	})
	local sparkAttachment = Instance.new("Attachment")
	sparkAttachment.Parent = sparkAnchor
	local spark = Instance.new("ParticleEmitter")
	spark.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	spark.Color = ColorSequence.new(Color3.fromRGB(120, 230, 255))
	spark.Size = NumberSequence.new(1.4)
	spark.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(1, 1)
	})
	spark.Lifetime = NumberRange.new(0.15, 0.4)
	spark.Rate = 0
	spark.Speed = NumberRange.new(8, 18)
	spark.SpreadAngle = Vector2.new(180, 180)
	spark.Acceleration = Vector3.new(0, -30, 0)
	spark.LightEmission = 1
	spark.Enabled = false
	spark.Parent = sparkAttachment
	spark.Name = "FaultSparks"
	CollectionService:AddTag(spark, Config.TransformerFaultTag)

	if interactive then
		Builder.interact(cabinet, "RepairTransformer", { id = id }, "Repair Transformer", {
			hold = 1.2,
			distance = 12,
			objectText = "TRANSFORMER " .. id
		})
	end

	Builder.hazardStripes(model, CFrame.new(position.X, 1.4, position.Z + 13), 26, 1.4, YELLOW, Color3.fromRGB(30, 32, 36), 8)
	return model
end

local function buildGantry(parent, position, height, spanZ)
	local model = Builder.model(parent, "BusGantry")
	for _, zOffset in ipairs({ -spanZ / 2, spanZ / 2 }) do
		for _, xOffset in ipairs({ -2.2, 2.2 }) do
			Builder.box(model, CFrame.new(position.X + xOffset, height / 2, position.Z + zOffset), Vector3.new(0.7, height, 0.7), STEEL, Enum.Material.Metal, {
				cancollide = false,
				castshadow = true
			})
		end
		Builder.box(model, CFrame.new(position.X, height * 0.55, position.Z + zOffset), Vector3.new(5.4, 0.6, 0.6), STEEL, Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
		Builder.box(model, CFrame.new(position.X, height * 0.55, position.Z + zOffset), Vector3.new(0.6, 0.6, 5.4), STEEL, Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
	end
	Builder.box(model, CFrame.new(position.X, height, position.Z), Vector3.new(1, 1, spanZ + 2), STEEL, Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	return model
end

local function buildSwitchgear(parent)
	local folder = Builder.model(parent, "Switchgear")
	local positions = {
		Vector3.new(-380, 0, -215),
		Vector3.new(-250, 0, -215),
		Vector3.new(-120, 0, -215)
	}
	for _, position in ipairs(positions) do
		buildGantry(folder, position, 28, 130)
	end
	for _, zOffset in ipairs({ -65, 65 }) do
		for _, yOffset in ipairs({ -2, 2 }) do
			Builder.cylinder(folder, Vector3.new(-250, 27 + yOffset, -215 + zOffset), 0.26, 270, Color3.fromRGB(188, 178, 152), {
				axis = "x",
				material = Enum.Material.Metal,
				cancollide = false,
				castshadow = false
			})
		end
	end

	local breakerPositions = {
		Vector3.new(-190, 0, -140),
		Vector3.new(-300, 0, -280)
	}
	for _, position in ipairs(breakerPositions) do
		local breaker = Builder.model(folder, "CircuitBreaker")
		Builder.groundPad(breaker, position, 18, 12, Color3.fromRGB(124, 122, 116), Enum.Material.Concrete)
		Builder.box(breaker, CFrame.new(position.X, 2.2, position.Z), Vector3.new(10, 4, 6), Color3.fromRGB(82, 92, 100), Enum.Material.Metal, {
			cancollide = true,
			castshadow = true
		})
		bushing(breaker, Vector3.new(position.X - 3.6, 4.4, position.Z), 7, 0.45)
		bushing(breaker, Vector3.new(position.X + 3.6, 4.4, position.Z), 7, 0.45)
		Builder.box(breaker, CFrame.new(position.X, 9, position.Z), Vector3.new(8.4, 0.6, 2), Color3.fromRGB(150, 156, 160), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
	end

	for index = 0, 2 do
		local position = Vector3.new(-160 + index * 40, 0, -280)
		Builder.cylinder(folder, position + Vector3.new(0, 1, 0), 2.4, 2, Color3.fromRGB(120, 118, 112), {
			material = Enum.Material.Concrete,
			cancollide = false,
			castshadow = false
		})
		local arrester = Builder.cylinder(folder, position + Vector3.new(0, 6.5, 0), 1.2, 11, Color3.fromRGB(210, 208, 200), {
			material = Enum.Material.Marble,
			cancollide = false,
			castshadow = false
		})
		arrester.Name = "SurgeArrester"
	end

	for index = 0, 3 do
		local position = Vector3.new(-360 + index * 58, 0, -95)
		Builder.box(folder, CFrame.new(position.X, 0.8, position.Z), Vector3.new(12, 0.5, 3), Color3.fromRGB(78, 82, 88), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
		Builder.box(folder, CFrame.new(position.X, 0.8, position.Z + 2.5), Vector3.new(12, 1.6, 0.4), Color3.fromRGB(60, 64, 70), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
	end
	return folder
end

local function buildControlHouse(parent)
	local model = Builder.model(parent, "SubstationControlHouse")
	local center = Vector3.new(-155, 0, -300)
	Builder.groundPad(model, center, 74, 62, Color3.fromRGB(128, 126, 118), Enum.Material.Concrete)
	Builder.box(model, CFrame.new(center.X, 0.55, center.Z), Vector3.new(58, 0.8, 46), Color3.fromRGB(140, 138, 132), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = false
	})
	local wallColor = Color3.fromRGB(196, 198, 196)
	Builder.box(model, CFrame.new(center.X, 4.8, center.Z - 23), Vector3.new(60, 9, 2), wallColor, Enum.Material.Concrete, { cancollide = true, castshadow = true })
	Builder.box(model, CFrame.new(center.X - 29, 4.8, center.Z), Vector3.new(2, 9, 48), wallColor, Enum.Material.Concrete, { cancollide = true, castshadow = true })
	Builder.box(model, CFrame.new(center.X + 29, 4.8, center.Z), Vector3.new(2, 9, 48), wallColor, Enum.Material.Concrete, { cancollide = true, castshadow = true })
	Builder.box(model, CFrame.new(center.X - 17.5, 4.8, center.Z + 23), Vector3.new(25, 9, 2), wallColor, Enum.Material.Concrete, { cancollide = true, castshadow = true })
	Builder.box(model, CFrame.new(center.X + 17.5, 4.8, center.Z + 23), Vector3.new(25, 9, 2), wallColor, Enum.Material.Concrete, { cancollide = true, castshadow = true })
	Builder.box(model, CFrame.new(center.X, 7.7, center.Z + 23), Vector3.new(12, 2.6, 2), wallColor, Enum.Material.Concrete, { cancollide = true, castshadow = true })
	Builder.box(model, CFrame.new(center.X, 10, center.Z), Vector3.new(64, 1, 52), Color3.fromRGB(92, 98, 104), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true
	})
	local door = Builder.box(model, CFrame.new(center.X, 3.2, center.Z + 24.3), Vector3.new(10, 6.4, 0.5), Color3.fromRGB(70, 126, 152), Enum.Material.Glass, {
		transparency = 0.3,
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(door, Enum.NormalId.Back, "CONTROL\nHOUSE", {
		textColor = Color3.fromRGB(210, 240, 250),
		backgroundTransparency = 1,
		font = Enum.Font.GothamBold
	})
	Builder.signBoard(model, CFrame.new(center.X, 8, center.Z + 25.1), Vector3.new(28, 3.4, 0.4), "SUBSTATION CONTROL", {
		boardColor = Color3.fromRGB(18, 30, 44),
		textColor = Color3.fromRGB(160, 230, 255),
		backText = "SUBSTATION CONTROL",
		trimColor = Color3.fromRGB(0, 190, 255)
	})
	for index = 0, 2 do
		local x = center.X - 22 + index * 22
		local window = Builder.box(model, CFrame.new(x, 6.4, center.Z + 24.2), Vector3.new(10, 4, 0.3), Color3.fromRGB(62, 110, 132), Enum.Material.Glass, {
			transparency = 0.3,
			cancollide = false,
			castshadow = false
		})
		window.Name = "Window"
	end
	Builder.box(model, CFrame.new(center.X, 3.4, center.Z - 10), Vector3.new(64, 0.5, 8), Color3.fromRGB(46, 54, 64), Enum.Material.Metal, {
		cancollide = false
	})
	for index = 0, 2 do
		local consoleX = center.X - 18 + index * 18
		local desk = Builder.box(model, CFrame.new(consoleX, 1.6, center.Z - 2), Vector3.new(10, 2.2, 5), Color3.fromRGB(38, 48, 62), Enum.Material.Metal, {
			cancollide = true
		})
		local monitor = Builder.box(model, CFrame.new(consoleX, 3.7, center.Z - 3.4), Vector3.new(5.2, 2.8, 0.3), Color3.fromRGB(10, 28, 42), Enum.Material.SmoothPlastic, {
			cancollide = false,
			castshadow = false
		})
		Builder.surfaceText(monitor, Enum.NormalId.Back, index == 1 and "BUS 230KV\nLIVE" or "LINE " .. index, {
			textColor = Color3.fromRGB(0, 220, 255),
			backgroundTransparency = 0.2,
			backgroundColor = Color3.fromRGB(6, 16, 26),
			font = Enum.Font.Code,
			padding = 2
		})
		Builder.pointLight(monitor, Color3.fromRGB(0, 170, 255), 0.4, 8, { night = false, enabled = true })
	end
	local scada = Builder.box(model, CFrame.new(center.X, 5.6, center.Z - 23.3), Vector3.new(38, 5.4, 0.4), Color3.fromRGB(8, 20, 32), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false,
		name = "SubstationSCADA"
	})
	Builder.surfaceText(scada, Enum.NormalId.Back, "SUBSTATION 07\nBUS VOLTAGE 229.8 KV\nFREQUENCY 50.01 HZ\nTRANSFORMER 1 FAULT", {
		textColor = Color3.fromRGB(255, 126, 104),
		backgroundTransparency = 1,
		font = Enum.Font.Code,
		padding = 6,
		alignX = Enum.TextXAlignment.Left
	})
	local clockStand = Builder.box(model, CFrame.new(center.X + 26, 3.2, center.Z - 16), Vector3.new(4, 6, 3), Color3.fromRGB(32, 42, 56), Enum.Material.Metal, {
		cancollide = true,
		name = "LineTechClock"
	})
	local clockScreen = Builder.box(model, CFrame.new(center.X + 26, 5.4, center.Z - 17.5), Vector3.new(3.4, 2.4, 0.3), Color3.fromRGB(14, 32, 46), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(clockScreen, Enum.NormalId.Back, "LINE TECH\nCLOCK IN", {
		textColor = Color3.fromRGB(130, 236, 255),
		backgroundTransparency = 1,
		font = Enum.Font.GothamBold,
		padding = 2
	})
	Builder.interact(clockScreen, "ClockStation", { jobId = "line_technician" }, "Clock In / Out", { hold = 0.5, distance = 10, objectText = "LINE TECHNICIAN" })
	for index = 0, 2 do
		local strip = Builder.box(model, CFrame.new(center.X - 16 + index * 16, 9.2, center.Z), Vector3.new(10, 0.2, 1), Color3.fromRGB(220, 240, 255), Enum.Material.Neon, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		Builder.pointLight(strip, Color3.fromRGB(200, 232, 255), 0.9, 18, { night = false, enabled = true })
	end
	return model
end

local function buildToolRack(parent)
	local model = Builder.model(parent, "ToolRack")
	local position = Vector3.new(-255, 0, -340)
	Builder.box(model, CFrame.new(position.X, 3, position.Z), Vector3.new(18, 6, 2), Color3.fromRGB(70, 74, 80), Enum.Material.Metal, {
		cancollide = true,
		castshadow = false
	})
	for index = 0, 4 do
		local x = position.X - 7 + index * 3.5
		Builder.box(model, CFrame.new(x, 3, position.Z + 1.2), Vector3.new(0.4, 4, 0.4), Color3.fromRGB(160, 162, 166), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
	end
	Builder.signBoard(model, CFrame.new(position.X, 7, position.Z), Vector3.new(16, 2.4, 0.3), "LIVE LINE TOOLS", {
		boardColor = Color3.fromRGB(32, 38, 44),
		textColor = Color3.fromRGB(255, 202, 90)
	})
	return model
end

function Substation.build(parent)
	local folder = Builder.folder(parent, "Substation07")
	local site = Layout.Substation.center
	local size = Layout.Substation.size
	Builder.groundPad(folder, site, size.X, size.Y, Color3.fromRGB(122, 118, 108), Enum.Material.Ground)
	Builder.fence(folder, site, size.X, size.Y, 9, {
		color = Color3.fromRGB(82, 92, 104),
		postSpacing = 13,
		gateGap = 28,
		gateSide = "South",
		gateOffset = 0,
		panelTransparency = 0.8
	})
	Roads.segment(folder, Vector3.new(-250, 0, -75), Vector3.new(-250, 0, -320), 14, { name = "SubstationAccess", lamps = false })

	Builder.box(folder, CFrame.new(-250, 0.35, -215), Vector3.new(180, 0.3, 10), Color3.fromRGB(178, 164, 96), Enum.Material.SmoothPlastic, {
		cancollide = false,
		canquery = false,
		castshadow = false,
		transparency = 0.2
	})
	for index = 0, 5 do
		Builder.box(folder, CFrame.new(-250, 0.36, -300 + index * 34), Vector3.new(230, 0.05, 0.6), Color3.fromRGB(178, 164, 96), Enum.Material.SmoothPlastic, {
			cancollide = false,
			canquery = false,
			castshadow = false,
			transparency = 0.25
		})
	end

	buildTransformer(folder, Vector3.new(-330, 0, -245), "TX1", true)
	buildTransformer(folder, Vector3.new(-330, 0, -160), "TX2", false)
	buildSwitchgear(folder)
	buildControlHouse(folder)
	buildToolRack(folder)

	for _, position in ipairs({ Vector3.new(-380, 0, -340), Vector3.new(-130, 0, -90) }) do
		Builder.cylinder(folder, position + Vector3.new(0, 15, 0), 0.5, 30, Color3.fromRGB(90, 98, 108), {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
		local head = Builder.box(folder, CFrame.new(position.X, 30.2, position.Z), Vector3.new(5, 1.2, 3), Color3.fromRGB(58, 64, 72), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
		local lens = Builder.box(folder, CFrame.new(position.X, 29.4, position.Z), Vector3.new(4, 0.3, 2.4), Color3.fromRGB(255, 248, 224), Enum.Material.Neon, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		Builder.pointLight(lens, Color3.fromRGB(255, 244, 214), 2.4, 54)
	end

	local pylonIn = Layout.Pylons[4] + Vector3.new(0, 78, 0)
	local pylonOut = Layout.Pylons[5] + Vector3.new(0, 78, 0)
	Builder.cable(folder, Vector3.new(-380, 28, -280), pylonIn, Color3.fromRGB(44, 48, 54), 0.2, { sag = 8 })
	Builder.cable(folder, Vector3.new(-380, 24, -150), pylonIn + Vector3.new(0, -6, 0), Color3.fromRGB(44, 48, 54), 0.2, { sag = 8 })
	Builder.cable(folder, Vector3.new(-120, 28, -280), pylonOut, Color3.fromRGB(44, 48, 54), 0.2, { sag = 8 })
	Builder.cable(folder, Vector3.new(-120, 24, -150), pylonOut + Vector3.new(0, -6, 0), Color3.fromRGB(44, 48, 54), 0.2, { sag = 8 })

	Builder.signBoard(folder, CFrame.new(-250, 6, -84), Vector3.new(34, 4.6, 0.5), "SUBSTATION 07", {
		boardColor = Color3.fromRGB(30, 38, 44),
		textColor = Color3.fromRGB(255, 206, 84),
		backText = "DANGER HIGH VOLTAGE",
		trimColor = Color3.fromRGB(255, 196, 45)
	})

	return folder
end

return Substation
