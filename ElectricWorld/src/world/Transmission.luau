local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)
local Builder = require(script.Parent.Builder)
local Layout = require(script.Parent.Layout)

local Transmission = {}

local STEEL = Color3.fromRGB(104, 112, 120)
local DARK = Color3.fromRGB(64, 72, 80)
local YELLOW = Color3.fromRGB(242, 192, 46)

local function pylonPoints(base)
	return {
		upperLeft = base + Vector3.new(-14, 71, 0),
		upperRight = base + Vector3.new(14, 71, 0),
		lowerLeft = base + Vector3.new(-17.5, 59, 0),
		lowerRight = base + Vector3.new(17.5, 59, 0),
		shield = base + Vector3.new(0, 93, 0)
	}
end

function Transmission.pointsAt(position)
	return pylonPoints(position)
end

local function buildPylon(parent, position, index)
	local model = Builder.model(parent, "Pylon" .. index)
	Builder.groundPad(model, position, 22, 22, Color3.fromRGB(118, 116, 108), Enum.Material.Concrete)

	local levels = { 0, 24, 48, 68, 84 }
	local offsets = { 8.2, 6.2, 4.6, 3.1, 1.5 }
	local corners = {
		{ x = -1, z = -1 },
		{ x = 1, z = -1 },
		{ x = -1, z = 1 },
		{ x = 1, z = 1 }
	}

	local function cornerPoint(levelIndex, corner)
		return position + Vector3.new(corner.x * offsets[levelIndex], levels[levelIndex], corner.z * offsets[levelIndex])
	end

	for cornerIndex, corner in ipairs(corners) do
		for levelIndex = 1, #levels - 1 do
			local pointA = cornerPoint(levelIndex, corner)
			local pointB = cornerPoint(levelIndex + 1, corner)
			Builder.cylinderBetween(model, pointA, pointB, 0.32, STEEL, {
				material = Enum.Material.Metal,
				cancollide = false,
				castshadow = true
			})
		end
		if cornerIndex <= 2 then
			Builder.cylinderBetween(model, position + Vector3.new(corner.x * 8.2, 0.4, corner.z * 8.2), position + Vector3.new(corner.x * 9.4, 0.4, corner.z * 9.4), 0.5, STEEL, {
				material = Enum.Material.Metal,
				cancollide = false,
				castshadow = false
			})
		end
	end

	for levelIndex = 1, #levels do
		local y = levels[levelIndex]
		local radius = offsets[levelIndex]
		for _, pair in ipairs({ { 1, 2 }, { 3, 4 }, { 1, 3 }, { 2, 4 } }) do
			local cornerA = corners[pair[1]]
			local cornerB = corners[pair[2]]
			Builder.cylinderBetween(model, position + Vector3.new(cornerA.x * radius, y, cornerA.z * radius), position + Vector3.new(cornerB.x * radius, y, cornerB.z * radius), 0.16, STEEL, {
				material = Enum.Material.Metal,
				cancollide = false,
				castshadow = false
			})
		end
		if levelIndex < #levels then
			local nextRadius = offsets[levelIndex + 1]
			local nextY = levels[levelIndex + 1]
			for _, pair in ipairs({ { 1, 2 }, { 3, 4 }, { 1, 3 }, { 2, 4 } }) do
				local cornerA = corners[pair[1]]
				local cornerB = corners[pair[2]]
				local bottomA = position + Vector3.new(cornerA.x * radius, y, cornerA.z * radius)
				local topB = position + Vector3.new(cornerB.x * nextRadius, nextY, cornerB.z * nextRadius)
				Builder.cylinderBetween(model, bottomA, topB, 0.12, DARK, {
					material = Enum.Material.Metal,
					cancollide = false,
					castshadow = false
				})
			end
		end
	end

	local function crossArm(y, halfWidth, armThickness)
		Builder.box(model, CFrame.new(position.X, y, position.Z), Vector3.new(halfWidth * 2, armThickness, armThickness), STEEL, Enum.Material.Metal, {
			cancollide = false,
			castshadow = true
		})
		for _, side in ipairs({ -1, 1 }) do
			Builder.cylinderBetween(model, position + Vector3.new(side * halfWidth * 0.7, y - 6, 0), position + Vector3.new(side * halfWidth, y, 0), 0.14, DARK, {
				material = Enum.Material.Metal,
				cancollide = false,
				castshadow = false
			})
		end
	end

	crossArm(65.5, 18.5, 0.9)
	crossArm(78.5, 15.5, 0.8)

	local wireLevels = {
		{ y = 65.5, halfWidth = 17.5, drop = 5.2 },
		{ y = 78.5, halfWidth = 14.5, drop = 5.2 }
	}
	for _, level in ipairs(wireLevels) do
		for _, side in ipairs({ -1, 1 }) do
			local x = position.X + side * level.halfWidth
			local topY = level.y - 0.6
			local insulators = 4
			for insulatorIndex = 0, insulators - 1 do
				local segmentY = topY - insulatorIndex * 1.1
				Builder.cylinder(model, Vector3.new(x, segmentY, position.Z), 0.26, 1.05, Color3.fromRGB(214, 210, 200), {
					material = Enum.Material.Marble,
					cancollide = false,
					castshadow = false
				})
			end
			Builder.ball(model, Vector3.new(x, topY - insulators * 1.1, position.Z), 0.3, Color3.fromRGB(120, 120, 120), {
				material = Enum.Material.Metal,
				cancollide = false,
				castshadow = false
			})
		end
	end

	local mastTop = position + Vector3.new(0, 88, 0)
	Builder.cylinderBetween(model, position + Vector3.new(0, 84, 0), mastTop, 0.22, STEEL, {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = false
	})
	local aviationBulb = Builder.ball(model, mastTop + Vector3.new(0, 1, 0), 0.8, Color3.fromRGB(255, 50, 50), {
		material = Enum.Material.Neon,
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	Builder.aviation(aviationBulb, Vector3.new(0, 0, 0))

	for ladderIndex = 0, 8 do
		Builder.box(model, CFrame.new(position.X - 8.6, 12 + ladderIndex * 8, position.Z), Vector3.new(0.2, 0.2, 1.6), STEEL, Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
	end

	local warning = Builder.signBoard(model, CFrame.new(position.X, 4.6, position.Z + 9.2), Vector3.new(9, 3.2, 0.3), "DANGER\nHIGH VOLTAGE", {
		boardColor = Color3.fromRGB(242, 192, 46),
		textColor = Color3.fromRGB(26, 26, 26),
		backText = "DANGER HIGH VOLTAGE"
	})
	Builder.pointLight(Builder.ball(model, Vector3.new(position.X, 4.6, position.Z + 9.7), 0.28, YELLOW, {
		material = Enum.Material.Neon,
		cancollide = false,
		canquery = false,
		castshadow = false
	}), YELLOW, 0.8, 10)

	local inspect = table.find(Layout.PylonInspectIds, index)
	if inspect then
		local box = Builder.box(model, CFrame.new(position.X + 5.6, 3, position.Z + 8), Vector3.new(3.2, 5, 2.2), Color3.fromRGB(38, 50, 62), Enum.Material.Metal, {
			cancollide = true,
			castshadow = false,
			name = "InspectionBox"
		})
		local screen = Builder.box(model, CFrame.new(position.X + 5.6, 4.2, position.Z + 9.15), Vector3.new(2.4, 1.8, 0.25), Color3.fromRGB(14, 32, 46), Enum.Material.SmoothPlastic, {
			cancollide = false,
			castshadow = false
		})
		Builder.surfaceText(screen, Enum.NormalId.Back, "TOWER\n" .. index, {
			textColor = Color3.fromRGB(120, 230, 255),
			backgroundTransparency = 1,
			font = Enum.Font.Code
		})
		Builder.interact(screen, "InspectPylon", { id = index }, "Inspect Tower", {
			hold = 0.8,
			distance = 12,
			objectText = "TRANSMISSION TOWER #" .. index
		})
	end

	return model
end

function Transmission.build(parent)
	local folder = Builder.folder(parent, "TransmissionGrid")
	local models = {}
	for index, position in ipairs(Layout.Pylons) do
		models[index] = buildPylon(folder, position, index)
	end

	for index = 1, #Layout.Pylons - 1 do
		local from = pylonPoints(Layout.Pylons[index])
		local to = pylonPoints(Layout.Pylons[index + 1])
		local span = (Layout.Pylons[index + 1] - Layout.Pylons[index]).Magnitude
		local sag = math.clamp(span * 0.032, 4, 12)
		local wires = {
			{ from.upperLeft, to.upperLeft },
			{ from.upperRight, to.upperRight },
			{ from.lowerLeft, to.lowerLeft },
			{ from.lowerRight, to.lowerRight },
			{ from.shield, to.shield }
		}
		for wireIndex, wire in ipairs(wires) do
			Builder.cable(folder, wire[1], wire[2], wireIndex == 5 and Color3.fromRGB(72, 78, 86) or Color3.fromRGB(42, 46, 52), wireIndex == 5 and 0.12 or 0.18, {
				sag = wireIndex == 5 and sag * 1.2 or sag
			})
		end
	end

	for index, position in ipairs(Layout.Pylons) do
		if index < #Layout.Pylons then
			local mid = (position + Layout.Pylons[index + 1]) / 2
			local ancestor = Builder.cylinder(folder, Vector3.new(mid.X, 0.4, mid.Z), 0.7, 0.8, Color3.fromRGB(110, 108, 100), {
				material = Enum.Material.Concrete,
				cancollide = false,
				castshadow = false
			})
			ancestor.Name = "LineMarker"
		end
	end

	return folder
end

return Transmission
