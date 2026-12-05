local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)
local Builder = require(script.Parent.Builder)
local Layout = require(script.Parent.Layout)

local Garage = {}

local WALL = Color3.fromRGB(186, 190, 188)
local DARK = Color3.fromRGB(34, 44, 54)
local STEEL = Color3.fromRGB(108, 118, 126)
local ACCENT = Color3.fromRGB(0, 186, 255)
local WARNING = Color3.fromRGB(240, 190, 52)

local function buildServiceBay(parent, bayIndex, center, z)
	local model = Builder.model(parent, "ServiceBay" .. bayIndex)
	local lift = Builder.box(model, CFrame.new(center.X - 10, 1.4, z), Vector3.new(26, 1.8, 38), Color3.fromRGB(96, 104, 110), Enum.Material.Metal, {
		cancollide = true,
		castshadow = false
	})
	lift.Name = "VehicleLift"
	Builder.box(model, CFrame.new(center.X - 10, 2.4, z), Vector3.new(24, 0.3, 36), WARNING, Enum.Material.SmoothPlastic, {
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	for _, side in ipairs({ -1, 1 }) do
		Builder.cylinderBetween(model, Vector3.new(center.X - 10 + side * 12, 0.5, z - 17), Vector3.new(center.X - 10 + side * 12, 8, z - 17), 0.5, STEEL, {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
		Builder.cylinderBetween(model, Vector3.new(center.X - 10 + side * 12, 0.5, z + 17), Vector3.new(center.X - 10 + side * 12, 8, z + 17), 0.5, STEEL, {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
	end

	local toolbox = Builder.box(model, CFrame.new(center.X - 88, 2.6, z), Vector3.new(10, 4.8, 22), Color3.fromRGB(180, 64, 46), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true
	})
	toolbox.Name = "Toolbox"
	Builder.box(model, CFrame.new(center.X - 88, 5.2, z), Vector3.new(10.4, 0.4, 22.4), Color3.fromRGB(120, 44, 34), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})

	local partsRack = Builder.box(model, CFrame.new(center.X - 82, 6, z + 30), Vector3.new(5, 11, 20), Color3.fromRGB(74, 84, 90), Enum.Material.Metal, {
		cancollide = true,
		castshadow = false
	})
	for shelfIndex = 0, 3 do
		Builder.box(model, CFrame.new(center.X - 79.4, 2 + shelfIndex * 2.6, z + 30), Vector3.new(0.6, 0.3, 19), STEEL, Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
	end

	local tireStack = Builder.cylinder(model, Vector3.new(center.X - 94, 2.6, z - 32), 3.2, 1.2, Color3.fromRGB(28, 30, 34), {
		axis = "y",
		material = Enum.Material.Rubber,
		cancollide = false,
		castshadow = false
	})
	for tireIndex = 1, 3 do
		Builder.cylinder(model, Vector3.new(center.X - 94, 2.6 + tireIndex * 1.3, z - 32), 3.2, 1.1, Color3.fromRGB(32, 34, 38), {
			material = Enum.Material.Rubber,
			cancollide = false,
			castshadow = false
		})
	end
	tireStack.Name = "TireRack"

	local sign = Builder.signBoard(model, CFrame.lookAt(Vector3.new(center.X + 73.5, 13, z), Vector3.new(center.X - 40, 13, z)), Vector3.new(22, 4.4, 0.4), "BAY " .. bayIndex .. "\nFLEET SERVICE", {
		boardColor = Color3.fromRGB(10, 26, 36),
		textColor = Color3.fromRGB(160, 232, 255),
		trimColor = ACCENT
	})
	sign.Name = "BaySign"

	local workLight = Builder.box(model, CFrame.new(center.X - 10, 30, z), Vector3.new(20, 0.4, 2), Color3.fromRGB(240, 246, 255), Enum.Material.Neon, {
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	Builder.pointLight(workLight, Color3.fromRGB(226, 238, 255), 1.6, 34, { night = false, enabled = true })

	return model
end

function Garage.build(parent)
	local folder = Builder.folder(parent, "Garage")
	local zoneCenter = Vector3.new(-220, 0, 540)
	local center = Layout.GarageBuilding.center
	local width = Layout.GarageBuilding.size.X
	local depth = Layout.GarageBuilding.size.Y
	local height = Layout.GarageBuilding.height
	local halfX = width / 2
	local halfZ = depth / 2

	Builder.groundPad(folder, zoneCenter, 420, 300, Color3.fromRGB(88, 92, 96), Enum.Material.Asphalt)
	Builder.fence(folder, zoneCenter, 420, 300, 7, {
		color = Color3.fromRGB(104, 112, 118),
		gateSide = "East",
		gateGap = 34,
		gateOffset = 0,
		postSpacing = 14
	})
	Builder.groundPad(folder, center, width + 24, depth + 24, Color3.fromRGB(148, 148, 140), Enum.Material.Concrete)

	Builder.box(folder, CFrame.new(center.X, 0.7, center.Z), Vector3.new(width - 2, 0.8, depth - 2), Color3.fromRGB(106, 112, 114), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = false
	})
	Builder.box(folder, CFrame.new(center.X, height / 2, center.Z - halfZ), Vector3.new(width, height, 2), WALL, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(folder, CFrame.new(center.X, height / 2, center.Z + halfZ), Vector3.new(width, height, 2), WALL, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(folder, CFrame.new(center.X - halfX, height / 2, center.Z), Vector3.new(2, height, depth), WALL, Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true
	})

	local bayZ = { center.Z - 40, center.Z, center.Z + 40 }
	local bayGap = 24
	for bayIndex, z in ipairs(bayZ) do
		local northEdge = center.Z - halfZ
		local southEdge = center.Z + halfZ
		local segmentTop = z - bayGap / 2
		local segmentBottom = z + bayGap / 2
		if bayIndex == 1 then
			Builder.box(folder, CFrame.new(center.X + halfX, height / 2, (northEdge + segmentTop) / 2), Vector3.new(2, height, segmentTop - northEdge), WALL, Enum.Material.Concrete, {
				cancollide = true,
				castshadow = true
			})
		end
		if bayIndex == #bayZ then
			Builder.box(folder, CFrame.new(center.X + halfX, height / 2, (segmentBottom + southEdge) / 2), Vector3.new(2, height, southEdge - segmentBottom), WALL, Enum.Material.Concrete, {
				cancollide = true,
				castshadow = true
			})
		else
			local nextZ = bayZ[bayIndex + 1]
			Builder.box(folder, CFrame.new(center.X + halfX, height / 2, (segmentBottom + (nextZ - bayGap / 2)) / 2), Vector3.new(2, height, (nextZ - bayGap / 2) - segmentBottom), WALL, Enum.Material.Concrete, {
				cancollide = true,
				castshadow = true
			})
		end
		Builder.box(folder, CFrame.new(center.X + halfX, height - 2.5, z), Vector3.new(2, 5, bayGap), WALL, Enum.Material.Concrete, {
			cancollide = true,
			castshadow = true
		})
		local door = Builder.box(folder, CFrame.new(center.X + halfX + 0.2, 6.5, z), Vector3.new(0.4, 13, bayGap - 2), Color3.fromRGB(46, 62, 72), Enum.Material.Glass, {
			transparency = 0.35,
			cancollide = false,
			castshadow = false
		})
		Builder.surfaceText(door, Enum.NormalId.Right, "BAY " .. bayIndex, {
			textColor = Color3.fromRGB(130, 230, 255),
			backgroundTransparency = 1
		})
		for railIndex = 0, 3 do
			Builder.box(folder, CFrame.new(center.X + halfX + 0.35, 12 - railIndex * 3.2, z), Vector3.new(0.2, 0.3, bayGap - 4), Color3.fromRGB(160, 170, 176), Enum.Material.Metal, {
				cancollide = false,
				castshadow = false
			})
		end
	end

	Builder.box(folder, CFrame.new(center.X, height + 0.6, center.Z), Vector3.new(width + 6, 1.2, depth + 6), Color3.fromRGB(84, 94, 102), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true
	})
	for skylightIndex = 0, 2 do
		Builder.box(folder, CFrame.new(center.X - 40 + skylightIndex * 60, height + 1.3, center.Z), Vector3.new(24, 0.3, 40), Color3.fromRGB(126, 180, 200), Enum.Material.Glass, {
			transparency = 0.35,
			cancollide = false,
			castshadow = false
		})
	end

	for bayIndex, z in ipairs(bayZ) do
		buildServiceBay(folder, bayIndex, center, z)
	end

	local officeX = center.X - 72
	local officeZ = center.Z - 42
	Builder.box(folder, CFrame.new(officeX, 0.8, officeZ), Vector3.new(74, 1.4, 52), Color3.fromRGB(122, 126, 124), Enum.Material.Concrete, {
		cancollide = false,
		castshadow = false
	})
	local officeGlass = Builder.box(folder, CFrame.new(officeX + 37, 7, officeZ - 5), Vector3.new(0.4, 12, 38), Color3.fromRGB(54, 118, 140), Enum.Material.Glass, {
		transparency = 0.4,
		cancollide = false,
		castshadow = false
	})
	Builder.tag(officeGlass, Config.WindowTag)
	Builder.box(folder, CFrame.new(officeX, 3.4, officeZ + 8), Vector3.new(16, 1, 6), Color3.fromRGB(54, 66, 74), Enum.Material.Metal, {
		cancollide = true,
		castshadow = false
	})
	local clockScreen = Builder.box(folder, CFrame.new(officeX, 4.4, officeZ + 9.2), Vector3.new(8, 3.8, 0.4), Color3.fromRGB(12, 30, 40), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(clockScreen, Enum.NormalId.Back, "MAINTENANCE\nCLOCK IN", {
		textColor = Color3.fromRGB(130, 230, 255),
		backgroundTransparency = 1
	})
	Builder.interact(clockScreen, "ClockStation", { job = "maintenance_technician" }, "Clock In", {
		hold = 0.6,
		distance = 10,
		objectText = "MAINTENANCE STATION"
	})
	local partsScreen = Builder.box(folder, CFrame.new(officeX + 20, 4.4, officeZ + 9.2), Vector3.new(8, 3.8, 0.4), Color3.fromRGB(12, 30, 40), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(partsScreen, Enum.NormalId.Back, "FLEET\nSHOP", {
		textColor = Color3.fromRGB(255, 224, 140),
		backgroundTransparency = 1
	})
	Builder.interact(partsScreen, "OpenShopApp", {}, "Fleet Shop", {
		hold = 0.2,
		distance = 9,
		objectText = "FLEET STORE"
	})

	local backBoard = Builder.box(folder, CFrame.new(officeX, 13, center.Z - halfZ + 1.3), Vector3.new(70, 16, 0.5), DARK, Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(backBoard, Enum.NormalId.Back, "ELECTRIC WORLD FLEET\nSERVICE & DEPLOYMENT", {
		textColor = Color3.fromRGB(130, 230, 255),
		backgroundTransparency = 1
	})

	for padIndex, padCf in ipairs(Config.GaragePadPositions) do
		local padPos = padCf.Position
		Builder.groundPad(folder, Vector3.new(padPos.X, 0, padPos.Z), 30, 34, Color3.fromRGB(56, 70, 78), Enum.Material.Metal)
		Builder.hazardStripes(folder, CFrame.new(padPos.X, 0.47, padPos.Z - 15), 28, 2, WARNING, Color3.fromRGB(26, 28, 32), 7)
		Builder.hazardStripes(folder, CFrame.new(padPos.X, 0.47, padPos.Z + 15), 28, 2, WARNING, Color3.fromRGB(26, 28, 32), 7)
		local post = Builder.box(folder, CFrame.new(padPos.X + 20, 5, padPos.Z), Vector3.new(2.4, 10, 2.4), Color3.fromRGB(48, 60, 68), Enum.Material.Metal, {
			cancollide = true,
			castshadow = false
		})
		post.Name = "ChargePost"
		local glow = Builder.box(folder, CFrame.new(padPos.X + 18.7, 7.6, padPos.Z), Vector3.new(0.4, 3.4, 1.4), Color3.fromRGB(70, 220, 255), Enum.Material.Neon, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		Builder.pointLight(glow, Color3.fromRGB(70, 210, 255), 1.4, 22, { night = false, enabled = true })
		local sign = Builder.signBoard(folder, CFrame.lookAt(Vector3.new(padPos.X, 9, padPos.Z + 16), Vector3.new(padPos.X, 9, padPos.Z + 60)), Vector3.new(18, 4, 0.3), "DEPLOY\nBAY " .. padIndex, {
			boardColor = Color3.fromRGB(10, 26, 36),
			textColor = Color3.fromRGB(160, 232, 255),
			trimColor = ACCENT
		})
		Builder.billboard(sign, "DEPLOYMENT PAD", "VEHICLE BAY", {
			offset = Vector3.new(0, 5, 0),
			size = UDim2.fromOffset(280, 90)
		})
	end

	for lampIndex = 0, 7 do
		Builder.nightLamp(folder, Vector3.new(-30, 11, 430 + lampIndex * 32), Color3.fromRGB(180, 230, 255), {
			brightness = 1.4,
			range = 38
		})
	end

	local sign = Builder.signBoard(folder, CFrame.lookAt(Vector3.new(center.X + halfX + 2, height + 3, center.Z), Vector3.new(center.X + halfX + 100, height + 3, center.Z)), Vector3.new(70, 8, 0.5), "ELECTRIC WORLD FLEET\nVEHICLE DEPOT", {
		boardColor = Color3.fromRGB(10, 26, 36),
		textColor = Color3.fromRGB(160, 232, 255),
		trimColor = ACCENT,
		backText = "ELECTRIC WORLD FLEET"
	})
	Builder.billboard(sign, "FLEET DEPOT", "VEHICLES & SERVICE", {
		offset = Vector3.new(0, 8, 0),
		size = UDim2.fromOffset(560, 130)
	})

	local gateSign = Builder.signBoard(folder, CFrame.lookAt(Vector3.new(-30, 8, 540), Vector3.new(60, 8, 540)), Vector3.new(24, 7, 0.4), "FLEET DEPOT\nSTAFF & CONTRACTORS", {
		boardColor = Color3.fromRGB(10, 26, 36),
		textColor = Color3.fromRGB(160, 232, 255),
		trimColor = ACCENT
	})
	Builder.billboard(gateSign, "FLEET DEPOT", "SITE GATE", {
		offset = Vector3.new(0, 6, 0)
	})

	return folder
end

return Garage
