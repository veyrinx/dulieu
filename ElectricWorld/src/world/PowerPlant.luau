local CollectionService = game:GetService("CollectionService")

local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)
local Builder = require(script.Parent.Builder)
local Layout = require(script.Parent.Layout)
local Roads = require(script.Parent.Roads)

local PowerPlant = {}

local CONCRETE = Color3.fromRGB(132, 134, 136)
local DARK_STEEL = Color3.fromRGB(58, 64, 72)
local YELLOW = Color3.fromRGB(242, 192, 46)
local ORANGE = Color3.fromRGB(242, 130, 46)

local function smokeEmitter(parent, position, color, rate, sizeMin, sizeMax)
	local anchor = Builder.part(parent, {
		size = Vector3.new(0.5, 0.5, 0.5),
		pos = position,
		transparency = 1,
		cancollide = false,
		canquery = false,
		cantouch = false,
		castshadow = false,
		name = "SmokeAnchor"
	})
	local attachment = Instance.new("Attachment")
	attachment.Parent = anchor
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	emitter.Color = ColorSequence.new(color or Color3.fromRGB(220, 224, 228))
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, sizeMin or 14),
		NumberSequenceKeypoint.new(1, sizeMax or 32)
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.45),
		NumberSequenceKeypoint.new(0.15, 0.55),
		NumberSequenceKeypoint.new(1, 1)
	})
	emitter.Lifetime = NumberRange.new(7, 11)
	emitter.Rate = rate or 6
	emitter.Speed = NumberRange.new(7, 12)
	emitter.SpreadAngle = Vector2.new(14, 14)
	emitter.Acceleration = Vector3.new(0, 3, 0)
	emitter.LightEmission = 0.02
	emitter.LightInfluence = 0.4
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-8, 8)
	emitter.Parent = attachment
	return emitter
end

local function buildCoolingTower(parent, center, radius, height)
	local model = Builder.model(parent, "CoolingTower")
	Builder.cylinder(model, center + Vector3.new(0, 1.5, 0), radius + 10, 3, Color3.fromRGB(118, 120, 122), {
		material = Enum.Material.Concrete,
		cancollide = true,
		castshadow = false
	})
	Builder.cylinder(model, center + Vector3.new(0, 3.05, 0), radius + 6, 0.4, Color3.fromRGB(54, 102, 132), {
		material = Enum.Material.Glass,
		transparency = 0.25,
		cancollide = false,
		castshadow = false
	})

	local bands = {
		{ y = 0, height = height * 0.36, radius = radius * 0.98 },
		{ y = height * 0.36, height = height * 0.34, radius = radius * 0.74 },
		{ y = height * 0.7, height = height * 0.3, radius = radius * 0.84 }
	}
	local panelCount = 22
	for bandIndex, band in ipairs(bands) do
		local panelWidth = (2 * math.pi * band.radius / panelCount) * 1.08
		for index = 1, panelCount do
			local angle = (math.pi * 2 / panelCount) * index
			local radial = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local tangent = Vector3.new(-math.sin(angle), 0, math.cos(angle))
			local position = center + radial * band.radius + Vector3.new(0, band.y + band.height / 2, 0)
			local panelColor = Color3.fromRGB(146 - bandIndex * 4, 148 - bandIndex * 4, 150 - bandIndex * 4)
			local cf = CFrame.fromMatrix(position, tangent, Vector3.new(0, 1, 0), -radial)
			Builder.box(model, cf, Vector3.new(panelWidth, band.height + 0.2, 1.1), panelColor, Enum.Material.Concrete, {
				cancollide = false,
				canquery = false,
				castshadow = true
			})
		end
	end

	local topRadius = radius * 0.84
	local topY = height
	for index = 1, 22 do
		local angle = (math.pi * 2 / 22) * index
		local radial = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local tangent = Vector3.new(-math.sin(angle), 0, math.cos(angle))
		local cf = CFrame.fromMatrix(center + radial * topRadius + Vector3.new(0, topY, 0), tangent, Vector3.new(0, 1, 0), -radial)
		Builder.box(model, cf, Vector3.new((2 * math.pi * topRadius / 22) * 1.05, 2.2, 1.8), Color3.fromRGB(132, 134, 136), Enum.Material.Concrete, {
			cancollide = false,
			castshadow = false
		})
	end

	for index = 1, 10 do
		local angle = (math.pi * 2 / 10) * index
		local radial = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local postPos = center + radial * (radius - 6) + Vector3.new(0, height * 0.55, 0)
		Builder.cylinderBetween(model, center + radial * (radius - 1) + Vector3.new(0, 2, 0), postPos, 0.8, Color3.fromRGB(108, 110, 112), {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
	end

	smokeEmitter(model, center + Vector3.new(0, height + 2, 0), Color3.fromRGB(228, 230, 232), 10, 26, 46)
	Builder.aviation(Builder.ball(model, center + Vector3.new(topRadius * 0.4, height + 3, 0), 0.7, Color3.fromRGB(255, 60, 60), {
		material = Enum.Material.Neon,
		cancollide = false,
		canquery = false,
		castshadow = false
	}), Vector3.new(0, 0, 0))
	return model
end

local function buildStack(parent, position, height)
	local model = Builder.model(parent, "Chimney")
	Builder.cylinder(model, position + Vector3.new(0, 1, 0), 14, 2, Color3.fromRGB(104, 104, 104), {
		material = Enum.Material.Concrete,
		cancollide = true
	})
	local segments = 9
	local segmentHeight = height / segments
	for index = 0, segments - 1 do
		local radius = 7.2 - index * 0.22
		local color = (index % 2 == 0) and Color3.fromRGB(224, 226, 228) or Color3.fromRGB(206, 74, 74)
		Builder.cylinder(model, position + Vector3.new(0, 2 + segmentHeight * index + segmentHeight / 2, 0), radius, segmentHeight + 0.1, color, {
			material = Enum.Material.Concrete,
			cancollide = false,
			castshadow = true
		})
	end
	Builder.cylinder(model, position + Vector3.new(0, 2 + height, 0), 4.6, 1.4, Color3.fromRGB(70, 72, 74), {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = false
	})
	local top = Builder.ball(model, position + Vector3.new(0, height + 3.6, 0), 0.9, Color3.fromRGB(255, 48, 48), {
		material = Enum.Material.Neon,
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	Builder.aviation(top, Vector3.new(0, 0, 0))
	smokeEmitter(model, position + Vector3.new(0, height + 4, 0), Color3.fromRGB(188, 190, 192), 7, 18, 34)
	return model
end

local function generatorUnit(parent, index, position)
	local model = Builder.model(parent, "GeneratorUnit" .. index)
	Builder.box(model, CFrame.new(position.X, 0.9, position.Z), Vector3.new(48, 1.8, 28), Color3.fromRGB(118, 120, 122), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = false
	})
	Builder.cylinder(model, position + Vector3.new(0, 7, 0), 6.4, 30, Color3.fromRGB(56, 88, 112), {
		axis = "x",
		material = Enum.Material.Metal,
		reflectance = 0.1,
		cancollide = true
	})
	Builder.cylinder(model, position + Vector3.new(0, 7, 0), 6.8, 2.2, ORANGE, {
		axis = "x",
		material = Enum.Material.Metal,
		cancollide = false
	})
	Builder.cylinder(model, position + Vector3.new(12, 7, 0), 4.6, 12, Color3.fromRGB(80, 96, 110), {
		axis = "x",
		material = Enum.Material.Metal,
		cancollide = false
	})
	Builder.ball(model, position + Vector3.new(-15.4, 7, 0), 3.2, Color3.fromRGB(72, 88, 104), {
		material = Enum.Material.Metal,
		cancollide = false
	})

	local pipe = Builder.cylinder(model, position + Vector3.new(0, 16, -6), 1.4, 20, Color3.fromRGB(98, 104, 110), {
		material = Enum.Material.Metal,
		cancollide = false
	})
	Builder.cylinder(model, position + Vector3.new(0, 24, -6), 1.8, 2, ORANGE, {
		material = Enum.Material.Metal,
		cancollide = false
	})
	pipe.Name = "Exhaust"

	for _, offset in ipairs({ Vector3.new(-12, 0, 10), Vector3.new(12, 0, 10) }) do
		local frame = Builder.box(model, CFrame.new(position.X + offset.X, 3, position.Z + offset.Z), Vector3.new(1, 6, 1), DARK_STEEL, Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
		frame.Name = "PipeSupport"
	end

	local panelPosition = position + Vector3.new(0, 4, 16)
	Builder.box(model, CFrame.new(panelPosition.X, 2, panelPosition.Z), Vector3.new(9, 4, 2.4), Color3.fromRGB(32, 40, 52), Enum.Material.Metal, {
		cancollide = true
	})
	local screen = Builder.box(model, CFrame.new(panelPosition.X, 5.4, panelPosition.Z + 1.05), Vector3.new(7.6, 3.2, 0.3), Color3.fromRGB(12, 34, 48), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false,
		name = "ControlPanel"
	})
	Builder.surfaceText(screen, Enum.NormalId.Back, string.format("GENERATOR %02d\nTHERMAL", index), {
		textColor = Color3.fromRGB(80, 230, 255),
		backgroundTransparency = 0.25,
		backgroundColor = Color3.fromRGB(8, 18, 28),
		font = Enum.Font.Code,
		padding = 4
	})
	local indicator = Builder.ball(model, CFrame.new(panelPosition.X + 3, 6.8, panelPosition.Z + 1.3).Position, 0.38, Color3.fromRGB(40, 220, 120), {
		material = Enum.Material.Neon,
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	indicator.Name = "UnitIndicator"
	Builder.interact(screen, "ToggleUnit", { plant = "Thermal", unit = index }, "Start / Stop Generator", {
		hold = 0.5,
		distance = 14,
		objectText = "THERMAL GENERATOR " .. index
	})
	Builder.hazardStripes(model, CFrame.new(position.X, 1.85, position.Z - 13), 40, 1.4, YELLOW, Color3.fromRGB(32, 34, 36), 10)
	return model
end

local function buildTurbineHall(parent)
	local spec = Layout.PowerPlant.turbineHall
	local center = spec.center
	local width = spec.size.X
	local depth = spec.size.Y
	local height = spec.height
	local model = Builder.model(parent, "TurbineHall")

	Builder.groundPad(model, center, width + 8, depth + 8, Color3.fromRGB(118, 120, 122), Enum.Material.Concrete)
	local floor = Builder.box(model, CFrame.new(center.X, 0.5, center.Z), Vector3.new(width - 4, 0.6, depth - 4), Color3.fromRGB(132, 130, 124), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = false
	})
	floor.Name = "HallFloor"

	local wallColor = Color3.fromRGB(154, 150, 142)
	local left = center.X - width / 2
	local right = center.X + width / 2
	local front = center.Z - depth / 2
	local back = center.Z + depth / 2

	local function wallSegment(cf, size)
		Builder.box(model, cf, size, wallColor, Enum.Material.Concrete, {
			cancollide = true,
			castshadow = true
		})
	end

	wallSegment(CFrame.new(center.X, 5, front), Vector3.new(width, 10, 2))
	wallSegment(CFrame.new(center.X - 69, 5, back), Vector3.new(102, 10, 2))
	wallSegment(CFrame.new(center.X + 69, 5, back), Vector3.new(102, 10, 2))
	wallSegment(CFrame.new(center.X, 30, back), Vector3.new(36, 32, 2))
	wallSegment(CFrame.new(left, 5, center.Z), Vector3.new(2, 10, depth))
	wallSegment(CFrame.new(right, 5, center.Z - 35), Vector3.new(2, 10, 40))
	wallSegment(CFrame.new(right, 5, center.Z + 35), Vector3.new(2, 10, 40))

	for _, side in ipairs({ -1, 1 }) do
		local x = center.X + side * (width / 2 - 3)
		Builder.box(model, CFrame.new(x, height / 2 + 4, center.Z), Vector3.new(1.6, height - 8, 1.6), DARK_STEEL, Enum.Material.Metal, {
			cancollide = false,
			castshadow = true
		})
	end
	for index = 0, 5 do
		local x = left + 6 + (width - 12) / 5 * index
		for _, side in ipairs({ -1, 1 }) do
			Builder.box(model, CFrame.new(x, height / 2 + 4, center.Z + side * (depth / 2 - 2)), Vector3.new(1.4, height - 6, 1.4), DARK_STEEL, Enum.Material.Metal, {
				cancollide = false,
				castshadow = true
			})
		end
	end

	local glassBands = {
		{ y = 17, height = 12 },
		{ y = 33, height = 10 }
	}
	for _, band in ipairs(glassBands) do
		local color = Color3.fromRGB(58, 94, 112)
		local partFront = Builder.box(model, CFrame.new(center.X, band.y, front - 0.4), Vector3.new(width - 18, band.height, 0.4), color, Enum.Material.Glass, {
			transparency = 0.35,
			cancollide = false,
			castshadow = false
		})
		partFront:SetAttribute("EWDayColor", color)
		CollectionService:AddTag(partFront, Config.WindowTag)
		local partBack = Builder.box(model, CFrame.new(center.X, band.y, back + 0.4), Vector3.new(width - 18, band.height, 0.4), color, Enum.Material.Glass, {
			transparency = 0.35,
			cancollide = false,
			castshadow = false
		})
		partBack:SetAttribute("EWDayColor", color)
		CollectionService:AddTag(partBack, Config.WindowTag)
		local partLeft = Builder.box(model, CFrame.new(left - 0.4, band.y, center.Z), Vector3.new(0.4, band.height, depth - 18), color, Enum.Material.Glass, {
			transparency = 0.35,
			cancollide = false,
			castshadow = false
		})
		partLeft:SetAttribute("EWDayColor", color)
		CollectionService:AddTag(partLeft, Config.WindowTag)
		local partRight = Builder.box(model, CFrame.new(right + 0.4, band.y, center.Z), Vector3.new(0.4, band.height, depth - 18), color, Enum.Material.Glass, {
			transparency = 0.35,
			cancollide = false,
			castshadow = false
		})
		partRight:SetAttribute("EWDayColor", color)
		CollectionService:AddTag(partRight, Config.WindowTag)
	end

	Builder.box(model, CFrame.new(center.X, height + 2, center.Z), Vector3.new(width + 4, 2, depth + 4), Color3.fromRGB(116, 118, 122), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true,
		name = "Roof"
	})
	for index = 0, 3 do
		local monitorX = left + 40 + index * 52
		Builder.box(model, CFrame.new(monitorX, height + 5, center.Z), Vector3.new(30, 4, 22), Color3.fromRGB(104, 108, 114), Enum.Material.Metal, {
			cancollide = false,
			castshadow = true
		})
		Builder.box(model, CFrame.new(monitorX, height + 7.2, center.Z), Vector3.new(26, 0.8, 18), Color3.fromRGB(60, 90, 104), Enum.Material.Glass, {
			transparency = 0.35,
			cancollide = false,
			castshadow = false
		})
	end

	Builder.box(model, CFrame.new(center.X, 8, back - 0.2), Vector3.new(36, 16, 1), DARK_STEEL, Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	local door = Builder.box(model, CFrame.new(center.X, 7, back - 0.9), Vector3.new(32, 14, 0.4), Color3.fromRGB(70, 80, 92), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(door, Enum.NormalId.Back, "TURBINE HALL", {
		textColor = Color3.fromRGB(230, 240, 250),
		backgroundTransparency = 1,
		font = Enum.Font.GothamBlack
	})
	Builder.hazardStripes(model, CFrame.new(center.X, 0.85, back + 0.4), 36, 1.2, YELLOW, Color3.fromRGB(28, 30, 34), 9)

	for _, offset in ipairs({ Vector3.new(-16, 0, -8), Vector3.new(0, 0, -8), Vector3.new(16, 0, -8) }) do
		Builder.box(model, CFrame.new(center.X + offset.X, 1.05, back + 4 + offset.Z * -1), Vector3.new(1.2, 0.5, 10), YELLOW, Enum.Material.SmoothPlastic, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
	end

	local unitXPositions = { center.X - 70, center.X, center.X + 70 }
	for index, x in ipairs(unitXPositions) do
		generatorUnit(model, index, Vector3.new(x, 0, center.Z))
	end

	for index = 0, 5 do
		local strip = Builder.box(model, CFrame.new(left + 30 + index * 36, height - 2.6, center.Z), Vector3.new(20, 0.3, 1.6), Color3.fromRGB(220, 238, 255), Enum.Material.Neon, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		Builder.pointLight(strip, Color3.fromRGB(200, 228, 255), 1.2, 26, { night = false, enabled = true })
	end

	local craneBeam = Builder.box(model, CFrame.new(center.X, height - 8, center.Z), Vector3.new(width - 30, 1.8, 2.4), YELLOW, Enum.Material.Metal, {
		cancollide = false,
		castshadow = false,
		name = "OverheadCrane"
	})
	Builder.box(model, CFrame.new(center.X, height - 15, center.Z), Vector3.new(2.4, 12, 2.4), DARK_STEEL, Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	Builder.box(model, CFrame.new(center.X, height - 21, center.Z), Vector3.new(3.2, 1.2, 3.2), YELLOW, Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	Builder.signBoard(model, CFrame.new(center.X, 22, back + 1.6), Vector3.new(60, 7, 0.5), "TURBINE HALL 01", {
		boardColor = Color3.fromRGB(20, 30, 42),
		textColor = Color3.fromRGB(230, 244, 252),
		backText = "TURBINE HALL 01",
		trimColor = Color3.fromRGB(0, 190, 255)
	})
	return model
end

local function buildBoilerHouse(parent)
	local spec = Layout.PowerPlant.boilerHouse
	local center = spec.center
	local size = spec.size
	local height = spec.height
	local model = Builder.model(parent, "BoilerHouse")
	Builder.groundPad(model, center, size.X + 8, size.Y + 8, Color3.fromRGB(110, 112, 114), Enum.Material.Concrete)
	local body = Builder.box(model, CFrame.new(center.X, height / 2 + 1, center.Z), Vector3.new(size.X, height, size.Y), Color3.fromRGB(126, 124, 118), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	body.Name = "BoilerBody"

	for index = 0, 2 do
		local x = center.X - 60 + index * 60
		local furnace = Builder.box(model, CFrame.new(x, 8, center.Z - size.Y / 2 - 0.4), Vector3.new(26, 10, 0.5), Color3.fromRGB(255, 132, 58), Enum.Material.Neon, {
			transparency = 0.15,
			cancollide = false,
			castshadow = false
		})
		furnace.Name = "FurnaceGlow"
		Builder.pointLight(furnace, Color3.fromRGB(255, 130, 60), 2.2, 30, { night = false, enabled = true })
	end

	for index = 0, 3 do
		local x = center.X - 72 + index * 48
		local drum = Builder.cylinder(model, Vector3.new(x, height + 6, center.Z), 5.6, 42, Color3.fromRGB(92, 100, 108), {
			axis = "x",
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
		drum.Name = "BoilerDrum"
	end

	for index = 0, 2 do
		local z = center.Z - 30 + index * 30
		Builder.cylinderBetween(model, Vector3.new(center.X - 74, height - 2, z), Vector3.new(center.X + 74, height - 2, z), 1.5, Color3.fromRGB(90, 96, 104), {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
	end

	for index = 0, 3 do
		local x = center.X - 78 + index * 52
		Builder.pipe(model, Vector3.new(x, 18, center.Z + size.Y / 2 + 0.6), Vector3.new(x, 18, center.Z + size.Y / 2 + 34), 1.8, Color3.fromRGB(96, 102, 110), { material = Enum.Material.Metal })
	end

	Builder.signBoard(model, CFrame.new(center.X, 20, center.Z - size.Y / 2 - 1.6), Vector3.new(58, 8, 0.6), "BOILER HOUSE", {
		boardColor = Color3.fromRGB(24, 30, 36),
		textColor = Color3.fromRGB(255, 196, 120),
		backText = "BOILER HOUSE",
		trimColor = ORANGE
	})
	return model
end

local function buildFuelTank(parent, position, radius)
	local model = Builder.model(parent, "FuelTank")
	Builder.cylinder(model, position + Vector3.new(0, 0.8, 0), radius + 4, 1.6, Color3.fromRGB(112, 114, 116), {
		material = Enum.Material.Concrete,
		cancollide = true,
		castshadow = false
	})
	Builder.cylinder(model, position + Vector3.new(0, radius * 0.65 + 1.4, 0), radius, radius * 1.3 + 3, Color3.fromRGB(214, 212, 204), {
		material = Enum.Material.Metal,
		reflectance = 0.08,
		cancollide = true,
		castshadow = true
	})
	Builder.cylinder(model, position + Vector3.new(0, radius * 1.3 + 2, 0), radius * 0.98, 1.2, Color3.fromRGB(166, 162, 154), {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = false
	})
	Builder.cylinder(model, position + Vector3.new(0, radius * 1.3 + 3.2, 0), radius * 0.4, 1.8, Color3.fromRGB(190, 188, 180), {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = false
	})
	local band = Builder.cylinder(model, position + Vector3.new(0, radius * 1.0, 0), radius + 0.2, 2.4, Color3.fromRGB(196, 92, 58), {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = false
	})
	band.Name = "TankBand"
	for index = 0, 11 do
		local angle = (math.pi * 2 / 12) * index
		local stepPos = position + Vector3.new(math.cos(angle) * (radius + 1.6), 2 + index * (radius * 1.3 / 12), math.sin(angle) * (radius + 1.6))
		Builder.box(model, CFrame.new(stepPos) * CFrame.Angles(0, -angle, 0), Vector3.new(4, 0.35, 1.4), Color3.fromRGB(104, 110, 116), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
	end
	local labelPos = position + Vector3.new(0, radius * 0.75, radius + 0.5)
	Builder.signBoard(model, CFrame.lookAt(labelPos, labelPos + Vector3.new(0, 0, 1)), Vector3.new(radius * 0.8, 4, 0.4), "FUEL OIL", {
		boardColor = Color3.fromRGB(30, 36, 42),
		textColor = Color3.fromRGB(240, 200, 140),
		backText = "FUEL OIL"
	})
	return model
end

local function buildControlRoom(parent)
	local spec = Layout.PowerPlant.controlRoom
	local center = spec.center
	local size = spec.size
	local height = spec.height
	local model = Builder.model(parent, "ControlRoom")
	Builder.groundPad(model, center, size.X + 12, size.Y + 12, Color3.fromRGB(126, 128, 130), Enum.Material.Concrete)

	local left = center.X - size.X / 2
	local right = center.X + size.X / 2
	local front = center.Z - size.Y / 2
	local back = center.Z + size.Y / 2
	local wallColor = Color3.fromRGB(208, 212, 216)

	Builder.box(model, CFrame.new(center.X, 4.5, back), Vector3.new(size.X, 9, 1.5), wallColor, Enum.Material.Concrete, { cancollide = true })
	Builder.box(model, CFrame.new(left, 4.5, center.Z), Vector3.new(1.5, 9, size.Y), wallColor, Enum.Material.Concrete, { cancollide = true })
	Builder.box(model, CFrame.new(right, 4.5, center.Z), Vector3.new(1.5, 9, size.Y), wallColor, Enum.Material.Concrete, { cancollide = true })
	Builder.box(model, CFrame.new(center.X, 4.5, front), Vector3.new(size.X, 9, 1.5), wallColor, Enum.Material.Concrete, { cancollide = true })
	Builder.box(model, CFrame.new(center.X, height - 1.2, center.Z), Vector3.new(size.X + 2, 1, size.Y + 2), Color3.fromRGB(88, 94, 102), Enum.Material.Concrete, { cancollide = true, name = "Roof" })

	local door = Builder.box(model, CFrame.new(left - 0.2, 3.6, center.Z), Vector3.new(0.4, 7.2, 11), Color3.fromRGB(74, 146, 178), Enum.Material.Glass, {
		transparency = 0.35,
		cancollide = false,
		castshadow = false
	})
	door.Name = "EntryGlass"
	Builder.box(model, CFrame.new(left - 0.8, 7.6, center.Z), Vector3.new(2.4, 0.6, 15), DARK_STEEL, Enum.Material.Metal, { cancollide = false, castshadow = false })
	for _, offset in ipairs({ Vector3.new(0, 6.7, -8), Vector3.new(0, 6.7, 8) }) do
		local glass = Builder.box(model, CFrame.new(center.X + offset.Z, offset.Y, front - 0.3), Vector3.new(12, 3.4, 0.3), Color3.fromRGB(80, 130, 150), Enum.Material.Glass, {
			transparency = 0.3,
			cancollide = false,
			castshadow = false
		})
		Builder.pointLight(glass, Color3.fromRGB(180, 226, 255), 0.9, 12, { night = false, enabled = true })
	end

	local scadaWall = Builder.box(model, CFrame.new(center.X + 2, 5.2, back - 1.0), Vector3.new(38, 6.4, 0.4), Color3.fromRGB(10, 22, 34), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false,
		name = "SCADAWall"
	})
	Builder.surfaceText(scadaWall, Enum.NormalId.Back, "PLANT SCADA\n\nGENERATION  0 MW\nFREQUENCY  50.00 HZ\nBREAKERS  0000", {
		textColor = Color3.fromRGB(0, 220, 255),
		backgroundTransparency = 1,
		font = Enum.Font.Code,
		padding = 8,
		alignX = Enum.TextXAlignment.Left
	})
	Builder.pointLight(scadaWall, Color3.fromRGB(0, 180, 255), 0.8, 20, { night = false, enabled = true })

	local consoleZ = center.Z + 2
	for index = -1, 1 do
		local consoleX = center.X + index * 16
		Builder.box(model, CFrame.new(consoleX, 1.6, consoleZ), Vector3.new(11, 2.4, 6), Color3.fromRGB(38, 48, 62), Enum.Material.Metal, {
			cancollide = true
		})
		Builder.box(model, CFrame.new(consoleX, 3.1, consoleZ - 1.6), Vector3.new(9, 1.2, 2.4), Color3.fromRGB(54, 70, 88), Enum.Material.Metal, {
			cancollide = false
		})
		local monitor = Builder.box(model, CFrame.new(consoleX, 4.4, consoleZ - 1.8), Vector3.new(5.6, 3.2, 0.3), Color3.fromRGB(12, 32, 46), Enum.Material.SmoothPlastic, {
			cancollide = false,
			castshadow = false
		})
		Builder.surfaceText(monitor, Enum.NormalId.Back, index == 0 and "GRID" or "UNIT " .. (index + 2), {
			textColor = Color3.fromRGB(0, 220, 255),
			backgroundTransparency = 0.2,
			backgroundColor = Color3.fromRGB(6, 14, 24),
			font = Enum.Font.Code,
			padding = 2
		})
		Builder.pointLight(monitor, Color3.fromRGB(0, 160, 255), 0.5, 8, { night = false, enabled = true })
		local seat = Builder.model(model, "OperatorChair")
		Builder.box(seat, CFrame.new(consoleX, 1.5, consoleZ + 4.8), Vector3.new(3, 0.5, 3), Color3.fromRGB(28, 36, 48), Enum.Material.SmoothPlastic, { cancollide = false })
		Builder.box(seat, CFrame.new(consoleX, 3, consoleZ + 6), Vector3.new(3, 3, 0.4), Color3.fromRGB(28, 36, 48), Enum.Material.SmoothPlastic, { cancollide = false })
	end

	local clockPanel = Builder.box(model, CFrame.new(right - 3, 3.4, front + 5), Vector3.new(4, 5.6, 3), Color3.fromRGB(30, 40, 54), Enum.Material.Metal, {
		cancollide = true,
		castshadow = false,
		name = "OperatorClock"
	})
	local clockScreen = Builder.box(model, CFrame.new(right - 3, 5.2, front + 3.4), Vector3.new(3.4, 2.2, 0.3), Color3.fromRGB(12, 30, 44), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(clockScreen, Enum.NormalId.Back, "OPERATOR\nCLOCK IN", {
		textColor = Color3.fromRGB(120, 230, 255),
		backgroundTransparency = 1,
		font = Enum.Font.GothamBold,
		padding = 2
	})
	Builder.interact(clockScreen, "ClockStation", { jobId = "plant_operator" }, "Clock In / Out", { hold = 0.5, distance = 10, objectText = "PLANT OPERATOR" })

	local gridKiosk = Builder.box(model, CFrame.new(left + 5, 2.2, back - 3), Vector3.new(3, 4.4, 3), Color3.fromRGB(24, 34, 46), Enum.Material.Metal, {
		cancollide = true,
		name = "GridKiosk"
	})
	local gridScreen = Builder.box(model, CFrame.new(left + 5, 3.4, back - 4.5), Vector3.new(2.6, 1.8, 0.25), Color3.fromRGB(0, 34, 50), Enum.Material.Neon, {
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	Builder.surfaceText(gridScreen, Enum.NormalId.Back, "GRID", {
		textColor = Color3.fromRGB(6, 30, 44),
		backgroundTransparency = 1,
		font = Enum.Font.GothamBlack
	})
	Builder.interact(gridScreen, "OpenGridApp", {}, "Open Power Grid", { hold = 0.2, distance = 10, objectText = "SCADA TERMINAL" })

	for index = 0, 2 do
		local strip = Builder.box(model, CFrame.new(center.X - 16 + index * 16, height - 2.2, center.Z), Vector3.new(12, 0.2, 1), Color3.fromRGB(222, 240, 255), Enum.Material.Neon, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		Builder.pointLight(strip, Color3.fromRGB(210, 235, 255), 1.2, 20, { night = false, enabled = true })
	end

	local sign = Builder.signBoard(model, CFrame.new(center.X, 12.4, front - 1.2), Vector3.new(30, 4.4, 0.6), "CONTROL ROOM", {
		boardColor = Color3.fromRGB(18, 30, 44),
		textColor = Color3.fromRGB(180, 236, 255),
		backText = "CONTROL ROOM",
		trimColor = Color3.fromRGB(0, 190, 255)
	})
	Builder.billboard(sign, "CONTROL ROOM", "THERMAL OPERATIONS", {
		size = UDim2.fromOffset(300, 84),
		maxDistance = 220,
		strokeColor = Color3.fromRGB(0, 190, 255)
	})
	return model
end

local function buildWarehouse(parent)
	local spec = Layout.PowerPlant.admin
	local center = spec.center
	local size = spec.size
	local height = spec.height
	local model = Builder.model(parent, "MaintenanceWarehouse")
	Builder.groundPad(model, center, size.X + 10, size.Y + 10, Color3.fromRGB(112, 114, 116), Enum.Material.Concrete)
	Builder.box(model, CFrame.new(center.X, height / 2 + 1, center.Z), Vector3.new(size.X, height, size.Y), Color3.fromRGB(108, 114, 118), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, CFrame.new(center.X, height + 2, center.Z), Vector3.new(size.X + 4, 2, size.Y + 4), Color3.fromRGB(92, 98, 104), Enum.Material.Metal, {
		cancollide = false,
		castshadow = true
	})
	for index = 0, 2 do
		local door = Builder.box(model, CFrame.new(center.X + size.X / 2 + 0.4, 6, center.Z - 30 + index * 30), Vector3.new(0.4, 10, 20), Color3.fromRGB(84, 90, 96), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
		door.Name = "RollUpDoor"
	end
	Builder.signBoard(model, CFrame.new(center.X, 15, center.Z - 1), Vector3.new(60, 5, 0.5), "MAINTENANCE WAREHOUSE", {
		boardColor = Color3.fromRGB(66, 62, 52),
		textColor = Color3.fromRGB(240, 214, 140),
		backText = "MAINTENANCE WAREHOUSE"
	})
	for index = 0, 4 do
		local crate = Builder.box(model, CFrame.new(center.X - size.X / 2 - 9 - (index % 2) * 6, 3, center.Z - 40 + index * 16), Vector3.new(5, 5, 5), Color3.fromRGB(126, 96, 58), Enum.Material.WoodPlanks, {
			cancollide = true,
			castshadow = true
		})
		crate.Name = "Crate"
	end
	for index = 0, 3 do
		local barrel = Builder.cylinder(model, CFrame.new(center.X + size.X / 2 + 10, 2.6, center.Z - 30 + index * 18).Position, 1.8, 5, Color3.fromRGB(70, 88, 104), {
			material = Enum.Material.Metal,
			cancollide = true,
			castshadow = true
		})
		barrel.Name = "Barrel"
	end
	return model
end

local function buildSwitchyard(parent)
	local model = Builder.model(parent, "PlantSwitchyard")
	local center = Vector3.new(-610, 0, -590)
	Builder.groundPad(model, center, 78, 100, Color3.fromRGB(120, 118, 110), Enum.Material.Ground)
	Builder.fence(model, Vector3.new(center.X, 0, center.Z), 74, 96, 8, {
		color = Color3.fromRGB(84, 94, 104),
		gateGap = 16,
		gateSide = "South",
		gateOffset = 0,
		panelTransparency = 0.82
	})
	for _, xOffset in ipairs({ -20, 20 }) do
		local gantry = Builder.model(model, "Gantry")
		for _, zOffset in ipairs({ -26, 26 }) do
			for _, sx in ipairs({ -1, 1 }) do
				Builder.box(gantry, CFrame.new(center.X + xOffset + sx * 5, 16, center.Z + zOffset), Vector3.new(0.8, 32, 0.8), Color3.fromRGB(100, 106, 112), Enum.Material.Metal, {
					cancollide = false,
					castshadow = true
				})
			end
			Builder.box(gantry, CFrame.new(center.X + xOffset, 30, center.Z + zOffset), Vector3.new(13, 0.9, 1), Color3.fromRGB(100, 106, 112), Enum.Material.Metal, {
				cancollide = false,
				castshadow = false
			})
		end
		for _, zOffset in ipairs({ -26, 0, 26 }) do
			Builder.box(gantry, CFrame.new(center.X + xOffset, 29, center.Z + zOffset), Vector3.new(12, 0.7, 0.7), Color3.fromRGB(150, 158, 168), Enum.Material.Metal, {
				cancollide = false,
				castshadow = false
			})
		end
	end
	for _, xOffset in ipairs({ -20, 20 }) do
		local transformer = Builder.model(model, "StepUpTransformer")
		Builder.box(transformer, CFrame.new(center.X + xOffset, 4.5, center.Z + 2), Vector3.new(14, 7, 9), Color3.fromRGB(72, 82, 90), Enum.Material.Metal, {
			cancollide = true,
			castshadow = true
		})
		for index = 0, 5 do
			Builder.box(transformer, CFrame.new(center.X + xOffset - 6 + index * 2.2, 3.8, center.Z + 7.4), Vector3.new(1.4, 3.4, 0.4), Color3.fromRGB(108, 116, 124), Enum.Material.Metal, {
				cancollide = false,
				castshadow = false
			})
		end
		for _, side in ipairs({ -1, 1 }) do
			Builder.cylinder(transformer, CFrame.new(center.X + xOffset + side * 4, 11, center.Z + 2).Position, 0.6, 5, Color3.fromRGB(196, 198, 200), {
				material = Enum.Material.Marble,
				cancollide = false,
				castshadow = false
			})
		end
		Builder.signBoard(transformer, CFrame.new(center.X + xOffset, 7, center.Z + 7.8), Vector3.new(11, 2.4, 0.3), "230 / 13.8 KV", {
			boardColor = Color3.fromRGB(28, 34, 40),
			textColor = Color3.fromRGB(240, 200, 100)
		})
	end
	Builder.hazardStripes(model, CFrame.new(center.X, 0.45, center.Z - 48), 60, 1.4, YELLOW, Color3.fromRGB(32, 34, 36), 14)

	local pylonTarget = Layout.Pylons[1] + Vector3.new(0, 78, 0)
	local cableStart = Vector3.new(center.X - 20, 30, center.Z + 20)
	Builder.cable(model, cableStart, pylonTarget + Vector3.new(-14, 0, 0), Color3.fromRGB(44, 48, 54), 0.2, { sag = 9 })
	Builder.cable(model, cableStart + Vector3.new(0, -4, 0), pylonTarget + Vector3.new(14, -4, 0), Color3.fromRGB(44, 48, 54), 0.2, { sag = 9 })
	return model
end

local function buildGate(parent)
	local model = Builder.model(parent, "PlantGate")
	local gatePos = Vector3.new(-700, 0, -490)
	Builder.groundPad(model, gatePos, 44, 16, Color3.fromRGB(94, 96, 98), Enum.Material.Concrete)
	for _, side in ipairs({ -1, 1 }) do
		Builder.box(model, CFrame.new(gatePos.X + side * 20, 7, gatePos.Z), Vector3.new(2.4, 14, 2.4), Color3.fromRGB(72, 80, 90), Enum.Material.Metal, {
			cancollide = true,
			castshadow = true
		})
		Builder.aviation(Builder.ball(model, CFrame.new(gatePos.X + side * 20, 14.5, gatePos.Z).Position, 0.6, Color3.fromRGB(255, 60, 60), {
			material = Enum.Material.Neon,
			cancollide = false,
			canquery = false,
			castshadow = false
		}), Vector3.new(0, 0, 0))
	end
	Builder.box(model, CFrame.new(gatePos.X, 13.8, gatePos.Z), Vector3.new(42, 2, 2), Color3.fromRGB(18, 28, 40), Enum.Material.Metal, { cancollide = false })
	local sign = Builder.signBoard(model, CFrame.new(gatePos.X, 13.8, gatePos.Z - 1.2), Vector3.new(38, 4.6, 0.4), "ELECTRIC WORLD POWER STATION", {
		boardColor = Color3.fromRGB(14, 26, 40),
		textColor = Color3.fromRGB(210, 238, 252),
		backText = "AUTHORIZED PERSONNEL ONLY",
		trimColor = Color3.fromRGB(0, 190, 255)
	})
	Builder.billboard(sign, "POWER STATION", "THERMAL GENERATION", {
		size = UDim2.fromOffset(360, 90),
		maxDistance = 260,
		strokeColor = Color3.fromRGB(0, 190, 255)
	})

	local booth = Builder.model(model, "GuardBooth")
	local boothPos = Vector3.new(-662, 0, -520)
	Builder.groundPad(booth, boothPos, 24, 30, Color3.fromRGB(118, 120, 122), Enum.Material.Concrete)
	Builder.box(booth, CFrame.new(boothPos.X, 5, boothPos.Z), Vector3.new(16, 10, 20), Color3.fromRGB(88, 98, 108), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(booth, CFrame.new(boothPos.X - 8.1, 6, boothPos.Z), Vector3.new(0.3, 4, 14), Color3.fromRGB(60, 120, 150), Enum.Material.Glass, {
		transparency = 0.3,
		cancollide = false,
		castshadow = false
	})
	Builder.box(booth, CFrame.new(boothPos.X, 11, boothPos.Z), Vector3.new(20, 1.2, 24), Color3.fromRGB(66, 74, 82), Enum.Material.Metal, {
		cancollide = false,
		castshadow = true
	})

	local barrierPost = Builder.cylinder(model, CFrame.new(-724, 3.2, -500).Position, 0.8, 6.4, YELLOW, {
		material = Enum.Material.Metal,
		cancollide = true
	})
	Builder.box(model, CFrame.new(-712, 5.8, -500), Vector3.new(3, 0.6, 0.6), Color3.fromRGB(240, 240, 240), Enum.Material.SmoothPlastic, {
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	Builder.box(model, CFrame.new(-710, 7.2, -500), Vector3.new(0.7, 24, 0.7), Color3.fromRGB(240, 240, 240), Enum.Material.SmoothPlastic, {
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	return model
end

local function buildSiteLighting(parent)
	local folder = Builder.folder(parent, "SiteLighting")
	local positions = {
		Vector3.new(-980, 0, -560),
		Vector3.new(-820, 0, -880),
		Vector3.new(-600, 0, -850),
		Vector3.new(-740, 0, -720)
	}
	for _, position in ipairs(positions) do
		Builder.cylinder(folder, position + Vector3.new(0, 15, 0), 0.5, 30, Color3.fromRGB(92, 100, 108), {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
		local head = Builder.box(folder, CFrame.new(position.X, 30.5, position.Z), Vector3.new(6, 1.4, 3), DARK_STEEL, Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
		local lens = Builder.box(folder, CFrame.new(position.X, 29.6, position.Z), Vector3.new(5, 0.4, 2.4), Color3.fromRGB(255, 246, 220), Enum.Material.Neon, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		Builder.pointLight(lens, Color3.fromRGB(255, 240, 210), 2.6, 64)
	end
	return folder
end

function PowerPlant.build(parent)
	local folder = Builder.folder(parent, "PowerStation")
	local site = Vector3.new(-800, 0, -775)
	Builder.groundPad(folder, site, 520, 580, Color3.fromRGB(108, 110, 112), Enum.Material.Concrete)

	local roadFolder = Roads.segment(folder, Layout.PowerPlant.internalRoadStart, Layout.PowerPlant.internalRoadEnd, 24, {
		name = "PlantMainRoad",
		lamps = true,
		lampSpacing = 90
	})
	Roads.segment(roadFolder, Vector3.new(-700, 0, -720), Vector3.new(-980, 0, -720), 18, { name = "WestServiceRoad", lamps = false })
	Roads.segment(roadFolder, Vector3.new(-700, 0, -575), Vector3.new(-880, 0, -575), 16, { name = "FuelRoad", lamps = false })

	Builder.fence(folder, site, 520, 580, 9, {
		color = Color3.fromRGB(74, 84, 96),
		postSpacing = 14,
		gateGap = 38,
		gateSide = "South",
		gateOffset = 100,
		panelTransparency = 0.8
	})

	buildTurbineHall(folder)
	buildBoilerHouse(folder)
	buildControlRoom(folder)
	buildWarehouse(folder)
	buildSwitchyard(folder)
	buildGate(folder)
	buildSiteLighting(folder)

	for index, center in ipairs(Layout.PowerPlant.coolingTowers) do
		buildCoolingTower(folder, center.center, center.radius, center.height)
	end
	for index, position in ipairs(Layout.PowerPlant.stacks) do
		buildStack(folder, position, index == 1 and 165 or 185)
	end
	for _, position in ipairs(Layout.PowerPlant.fuelTanks) do
		buildFuelTank(folder, position, 18)
	end

	local tankFarm = Builder.folder(folder, "FuelFarm")
	Builder.box(tankFarm, CFrame.new(-880, 1.5, -600), Vector3.new(210, 3, 120), Color3.fromRGB(120, 118, 110), Enum.Material.Concrete, {
		cancollide = false,
		castshadow = false,
		transparency = 0.15
	})
	for index = 0, 3 do
		Builder.pipe(folder, Vector3.new(-930 + index * 25, 2.4, -610), Vector3.new(-930 + index * 25, 2.4, -735), 1.1, Color3.fromRGB(90, 96, 102), { material = Enum.Material.Metal })
	end

	local pipes = Builder.folder(folder, "PipeNetwork")
	Builder.pipe(pipes, Vector3.new(-940, 12, -790), Vector3.new(-940, 12, -660), 1.6, Color3.fromRGB(94, 100, 108), { material = Enum.Material.Metal })
	Builder.pipe(pipes, Vector3.new(-880, 14, -790), Vector3.new(-880, 14, -660), 1.4, Color3.fromRGB(94, 100, 108), { material = Enum.Material.Metal })
	Builder.pipe(pipes, Vector3.new(-820, 10, -790), Vector3.new(-820, 10, -660), 1.2, Color3.fromRGB(94, 100, 108), { material = Enum.Material.Metal })
	for index = 0, 4 do
		local valve = Builder.cylinder(pipes, Vector3.new(-940, 12, -770 + index * 26), 2.4, 1.2, ORANGE, {
			axis = "y",
			material = Enum.Material.Metal,
			cancollide = false
		})
		Builder.cylinder(pipes, valve.Position + Vector3.new(3, 0, 0), 0.3, 5, Color3.fromRGB(230, 230, 230), {
			axis = "x",
			material = Enum.Material.Metal,
			cancollide = false
		})
	end

	local props = Builder.folder(folder, "PlantProps")
	for index = 0, 5 do
		Builder.box(props, CFrame.new(-690 - (index % 2) * 8, 2.5, -820 - index * 12), Vector3.new(4.5, 5, 4.5), Color3.fromRGB(120, 92, 58), Enum.Material.WoodPlanks, {
			cancollide = true,
			castshadow = true
		})
	end
	for index = 0, 2 do
		Builder.cylinder(props, Vector3.new(-660 + index * 6, 2.6, -760), 1.6, 5, Color3.fromRGB(72, 90, 106), {
			material = Enum.Material.Metal,
			cancollide = true,
			castshadow = true
		})
	end
	Builder.hazardStripes(props, CFrame.new(-700, 0.45, -520), 24, 1.6, YELLOW, Color3.fromRGB(32, 34, 36), 6)

	return folder
end

return PowerPlant
