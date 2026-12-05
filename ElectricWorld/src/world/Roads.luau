local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)
local Builder = require(script.Parent.Builder)

local Roads = {}

local ASPHALT = Color3.fromRGB(48, 52, 58)
local ASPHALT_MAIN = Color3.fromRGB(42, 46, 53)
local GRAVEL = Color3.fromRGB(112, 102, 88)
local WHITE = Color3.fromRGB(226, 232, 238)
local YELLOW = Color3.fromRGB(240, 190, 55)
local LAMP_COLOR = Color3.fromRGB(255, 214, 140)

local function roadFrame(from, to)
	local delta = to - from
	local length = delta.Magnitude
	if length < 0.1 then
		return nil, 0
	end
	local direction = delta.Unit
	local center = from + delta * 0.5
	return CFrame.lookAt(center, center + direction), length
end

function Roads.segment(parent, from, to, width, opts)
	opts = opts or {}
	local cf, length = roadFrame(from, to)
	if not cf then
		return
	end
	local main = opts.main
	local gravel = opts.gravel
	local y = 0.2
	local roadCF = cf + Vector3.new(0, y, 0)
	local folder = Builder.model(parent, opts.name or "Road")

	local surfaceColor = gravel and GRAVEL or (main and ASPHALT_MAIN or ASPHALT)
	local material = gravel and Enum.Material.Ground or Enum.Material.Asphalt
	Builder.box(folder, roadCF, Vector3.new(width, 0.4, length), surfaceColor, material, {
		cancollide = true,
		castshadow = false,
		name = "Surface"
	})

	if not gravel then
		local edgeOffset = width / 2 - 0.9
		for _, side in ipairs({ -1, 1 }) do
			Builder.box(folder, roadCF * CFrame.new(side * edgeOffset, 0.23, 0), Vector3.new(0.3, 0.05, length - 2), WHITE, Enum.Material.SmoothPlastic, {
				cancollide = false,
				canquery = false,
				castshadow = false,
				transparency = 0.35
			})
		end
		if main then
			for _, side in ipairs({ -1, 1 }) do
				Builder.box(folder, roadCF * CFrame.new(side * 0.55, 0.23, 0), Vector3.new(0.16, 0.05, length - 2), YELLOW, Enum.Material.Neon, {
					cancollide = false,
					canquery = false,
					castshadow = false,
					transparency = 0.15
				})
			end
		else
			local dashCount = math.floor(length / 18)
			for index = 0, dashCount do
				local z = -length / 2 + 6 + index * 18
				if z < length / 2 - 4 then
					Builder.box(folder, roadCF * CFrame.new(0, 0.23, z), Vector3.new(0.3, 0.05, 7), WHITE, Enum.Material.SmoothPlastic, {
						cancollide = false,
						canquery = false,
						castshadow = false,
						transparency = 0.25
					})
				end
			end
		end
	end

	if opts.lamps ~= false and not gravel then
		local spacing = opts.lampSpacing or (main and 84 or 64)
		local direction = cf.LookVector
		local right = Vector3.new(-direction.Z, 0, direction.X)
		local lampCount = math.max(1, math.floor(length / spacing))
		for index = 0, lampCount do
			local t = -length / 2 + 8 + index * spacing
			if t > length / 2 - 8 then
				break
			end
			local side = (index % 2 == 0) and 1 or -1
			local base = from + direction * (t + length / 2) + right * (side * (width / 2 + 2.4))
			base = Vector3.new(base.X, 0, base.Z)
			Roads.lamp(folder, base, -right * side, opts.lampRange)
		end
	end

	return folder
end

function Roads.lamp(parent, position, armDirection, range)
	local model = Builder.model(parent, "StreetLamp")
	local base = Builder.cylinder(model, position + Vector3.new(0, 0.4, 0), 1.5, 0.8, Color3.fromRGB(74, 80, 88), {
		material = Enum.Material.Concrete,
		cancollide = false,
		castshadow = false
	})
	base.Name = "Base"
	local pole = Builder.cylinder(model, position + Vector3.new(0, 11, 0), 0.42, 21, Color3.fromRGB(64, 72, 82), {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = false
	})
	pole.Name = "Pole"
	local armStart = position + Vector3.new(0, 21.2, 0)
	local armEnd = armStart + armDirection * 5.4
	Builder.cylinderBetween(model, armStart, armEnd, 0.24, Color3.fromRGB(64, 72, 82), {
		material = Enum.Material.Metal,
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	local head = Builder.box(model, CFrame.lookAt(armEnd, armEnd + armDirection), Vector3.new(1.5, 0.55, 2.8), LAMP_COLOR, Enum.Material.Neon, {
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	head.Name = "LampHead"
	Builder.pointLight(head, LAMP_COLOR, 2.1, range or 42, { shadows = false })
	return model
end

function Roads.parkLamp(parent, position)
	return Roads.lamp(parent, position, Vector3.new(0, 0, 1), 30)
end

local function crosswalk(parent, center, roadWidth, direction)
	local folder = Builder.model(parent, "Crosswalk")
	local rotation = CFrame.new(center.X, 0.26, center.Z)
		* CFrame.Angles(0, math.atan2(direction.X, direction.Z), 0)
	local stripeCount = 9
	local span = roadWidth - 3
	for index = 0, stripeCount do
		local offset = -span / 2 + (span / stripeCount) * index
		Builder.box(folder, rotation * CFrame.new(offset, 0, 0), Vector3.new(0.85, 0.06, 5.4), WHITE, Enum.Material.SmoothPlastic, {
			cancollide = false,
			canquery = false,
			castshadow = false,
			transparency = 0.15
		})
	end
end

local function trafficLight(parent, position, facing)
	local model = Builder.model(parent, "TrafficLight")
	local pole = Builder.cylinder(model, position + Vector3.new(0, 8, 0), 0.34, 16, Color3.fromRGB(55, 62, 70), {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = false
	})
	pole.Name = "Pole"
	local boxCF = CFrame.lookAt(position + Vector3.new(0, 15, 0), position + Vector3.new(0, 15, 0) + facing)
	local housing = Builder.box(model, boxCF, Vector3.new(1.7, 4.4, 1.1), Color3.fromRGB(26, 30, 36), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	housing.Name = "Housing"
	local colors = {
		{ offset = 1.4, color = Color3.fromRGB(255, 58, 58), lit = false },
		{ offset = 0, color = Color3.fromRGB(255, 196, 45), lit = false },
		{ offset = -1.4, color = Color3.fromRGB(48, 220, 120), lit = true }
	}
	for _, spec in ipairs(colors) do
		local bulb = Builder.ball(model, boxCF * CFrame.new(0, spec.offset, 0.5).Position, 0.42, spec.color, {
			material = spec.lit and Enum.Material.Neon or Enum.Material.SmoothPlastic,
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		bulb.Name = "Signal"
	end
	return model
end

function Roads.build(parent, layout)
	local folder = Builder.folder(parent, "RoadNetwork")
	for _, road in ipairs(layout.Roads) do
		Roads.segment(folder, road.from, road.to, road.width, {
			main = road.main,
			gravel = road.gravel
		})
	end
	for _, street in ipairs(layout.CityStreets) do
		Roads.segment(folder, street.from, street.to, street.width, { lamps = true, lampSpacing = 70 })
	end

	local intersections = {}
	for _, x in ipairs({ 400, 560, 720, 880 }) do
		crosswalk(folder, Vector3.new(x, 0, 0), 30, Vector3.new(1, 0, 0))
		table.insert(intersections, Vector3.new(x, 0, 0))
	end
	for _, x in ipairs({ 400, 720, 880 }) do
		crosswalk(folder, Vector3.new(x, 0, 160), 18, Vector3.new(0, 0, 1))
		crosswalk(folder, Vector3.new(x, 0, -160), 18, Vector3.new(0, 0, 1))
	end

	trafficLight(folder, Vector3.new(393, 0, 17), Vector3.new(0, 0, -1))
	trafficLight(folder, Vector3.new(567, 0, -17), Vector3.new(0, 0, 1))
	trafficLight(folder, Vector3.new(727, 0, 17), Vector3.new(0, 0, -1))
	trafficLight(folder, Vector3.new(887, 0, -17), Vector3.new(0, 0, 1))

	local signPositions = {
		{ position = Vector3.new(-470, 0, 18), text = "ELECTRIC BLVD" },
		{ position = Vector3.new(300, 0, -18), text = "CENTRAL CITY" },
		{ position = Vector3.new(100, 0, -540), text = "RESEARCH LAB" },
		{ position = Vector3.new(840, 0, 520), text = "SOLARIS PV FARM" }
	}
	for _, spec in ipairs(signPositions) do
		local position = spec.position
		local pole = Builder.cylinder(folder, position + Vector3.new(0, 4, 0), 0.16, 8, Color3.fromRGB(90, 98, 108), {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
		pole.Name = "SignPost"
		Builder.signBoard(folder, CFrame.new(position + Vector3.new(0, 8, 0)), Vector3.new(14, 2.8, 0.25), spec.text, {
			boardColor = Color3.fromRGB(14, 72, 130),
			textColor = Color3.fromRGB(240, 248, 255)
		})
	end

	return folder
end

return Roads
