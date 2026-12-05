local CollectionService = game:GetService("CollectionService")

local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)
local Builder = require(script.Parent.Builder)
local Layout = require(script.Parent.Layout)
local Landscaping = require(script.Parent.Landscaping)

local City = {}

local CONCRETE = Color3.fromRGB(118, 122, 128)
local DARK = Color3.fromRGB(38, 44, 54)

local function windowStrip(parent, cf, size, color, opts)
	opts = opts or {}
	local part = Builder.part(parent, {
		cf = cf,
		size = size,
		color = color,
		material = Enum.Material.Glass,
		transparency = opts.transparency or 0.18,
		reflectance = 0.15,
		cancollide = false,
		canquery = false,
		castshadow = false,
		name = "Window"
	})
	CollectionService:AddTag(part, Config.WindowTag)
	part:SetAttribute("EWDayColor", color)
	return part
end

local function addBillboardSign(adornee, title, subtitle, accent, distance)
	return Builder.billboard(adornee, title, subtitle, {
		size = UDim2.fromOffset(330, 96),
		offset = Vector3.new(0, 4, 0),
		maxDistance = distance or 260,
		strokeColor = accent or Color3.fromRGB(0, 170, 255),
		backgroundColor = Color3.fromRGB(8, 16, 26),
		backgroundTransparency = 0.12
	})
end

local function buildEntrance(folder, spec)
	local facing = spec.facing.Unit
	local right = Vector3.new(-facing.Z, 0, facing.X)
	local halfExtent = math.abs(facing.Z) * (spec.depth / 2) + math.abs(facing.X) * (spec.width / 2)
	local base = Vector3.new(spec.center.X, 0, spec.center.Z) + facing * (halfExtent - 0.5)
	local isZ = math.abs(facing.Z) > 0.5

	local doorSize = isZ and Vector3.new(14, 9, 0.6) or Vector3.new(0.6, 9, 14)
	local doorCF = CFrame.new(base.X, 4.8, base.Z)
	local glass = Builder.box(folder, doorCF, doorSize, Color3.fromRGB(80, 160, 200), Enum.Material.Glass, {
		transparency = 0.35,
		reflectance = 0.2,
		cancollide = false,
		castshadow = false,
		name = "EntranceGlass"
	})
	glass.CanQuery = false

	local lobbyCF = CFrame.new(base.X - facing.X * 0.9, 4.8, base.Z - facing.Z * 0.9)
	local lobbySize = isZ and Vector3.new(17, 9.5, 0.3) or Vector3.new(0.3, 9.5, 17)
	Builder.box(folder, lobbyCF, lobbySize, Color3.fromRGB(255, 190, 105), Enum.Material.Neon, {
		transparency = 0.35,
		cancollide = false,
		canquery = false,
		castshadow = false,
		name = "LobbyGlow"
	})

	local frameThickness = 0.7
	if isZ then
		Builder.box(folder, doorCF * CFrame.new(-7.4, 0, 0), Vector3.new(frameThickness, 9.6, 0.9), DARK, Enum.Material.Metal, { cancollide = false })
		Builder.box(folder, doorCF * CFrame.new(7.4, 0, 0), Vector3.new(frameThickness, 9.6, 0.9), DARK, Enum.Material.Metal, { cancollide = false })
		Builder.box(folder, doorCF * CFrame.new(0, 4.8, 0), Vector3.new(15, frameThickness, 0.9), DARK, Enum.Material.Metal, { cancollide = false })
	else
		Builder.box(folder, doorCF * CFrame.new(0, 0, -7.4), Vector3.new(0.9, 9.6, frameThickness), DARK, Enum.Material.Metal, { cancollide = false })
		Builder.box(folder, doorCF * CFrame.new(0, 0, 7.4), Vector3.new(0.9, 9.6, frameThickness), DARK, Enum.Material.Metal, { cancollide = false })
		Builder.box(folder, doorCF * CFrame.new(0, 4.8, 0), Vector3.new(0.9, frameThickness, 15), DARK, Enum.Material.Metal, { cancollide = false })
	end

	local canopyCF = CFrame.new(base.X + facing.X * 3, 10.4, base.Z + facing.Z * 3)
	local canopySize = isZ and Vector3.new(19, 0.7, 7) or Vector3.new(7, 0.7, 19)
	Builder.box(folder, canopyCF, canopySize, spec.accent or CONCRETE, Enum.Material.Metal, {
		cancollide = false,
		castshadow = true,
		name = "Canopy"
	})
	local lightColor = Color3.fromRGB(220, 240, 255)
	for _, side in ipairs({ -1, 1 }) do
		local lampPos = canopyCF.Position + right * (side * (isZ and 7 or 7)) + Vector3.new(0, -0.7, 0)
		local lampPart = Builder.box(folder, CFrame.new(lampPos), Vector3.new(1.6, 0.25, 1.6), lightColor, Enum.Material.Neon, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		Builder.pointLight(lampPart, lightColor, 1.6, 22)
	end

	local stepCF = CFrame.new(base.X + facing.X * 1.6, 0.45, base.Z + facing.Z * 1.6)
	local stepSize = isZ and Vector3.new(16, 0.6, 4) or Vector3.new(4, 0.6, 16)
	Builder.box(folder, stepCF, stepSize, Color3.fromRGB(138, 140, 145), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = false
	})

	local signCF = CFrame.new(base.X + facing.X * 0.9, 12.2, base.Z + facing.Z * 0.9)
	local signSize = isZ and Vector3.new(16, 2.6, 0.4) or Vector3.new(0.4, 2.6, 16)
	local signPart = Builder.box(folder, signCF, signSize, Color3.fromRGB(12, 22, 34), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false,
		name = "BuildingSign"
	})
	addBillboardSign(signPart, spec.name, spec.subtitle, spec.accent, 220)
	Builder.surfaceText(signPart, Enum.NormalId.Front, spec.name, {
		textColor = spec.accent or Color3.fromRGB(0, 190, 255),
		backgroundTransparency = 1,
		font = Enum.Font.GothamBold,
		padding = 6
	})
	return signPart
end

local function buildTower(parent, spec)
	local folder = Builder.model(parent, spec.name)
	Builder.groundPad(folder, spec.center, spec.width + 12, spec.depth + 12, Color3.fromRGB(116, 118, 122), Enum.Material.Concrete)

	local bodyColor = spec.color or Color3.fromRGB(62, 70, 82)
	local bodyMaterial = spec.material or Enum.Material.Concrete
	Builder.box(folder, CFrame.new(spec.center.X, spec.height / 2 + 0.5, spec.center.Z), Vector3.new(spec.width - 4, spec.height, spec.depth - 4), bodyColor, bodyMaterial, {
		cancollide = true,
		castshadow = true,
		name = "Structure"
	})

	local accent = spec.accent or Color3.fromRGB(0, 170, 255)
	local cornerColor = spec.cornerColor or Color3.fromRGB(30, 36, 46)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			Builder.box(folder, CFrame.new(spec.center.X + sx * (spec.width / 2 - 2), spec.height / 2 + 0.5, spec.center.Z + sz * (spec.depth / 2 - 2)), Vector3.new(4, spec.height, 4), cornerColor, Enum.Material.Concrete, {
				cancollide = false,
				castshadow = true
			})
		end
	end

	local floorHeight = spec.floorHeight or 9
	local bandHeight = spec.style == "glass" and 5.9 or 3.1
	local bandColor = spec.glassColor or Color3.fromRGB(40, 104, 138)
	local floorCount = math.max(2, math.floor((spec.height - 12) / floorHeight))
	for floor = 1, floorCount do
		local y = floor * floorHeight + 5
		local bandWidth = spec.width - 9
		local bandDepth = spec.depth - 9
		windowStrip(folder, CFrame.new(spec.center.X, y, spec.center.Z + spec.depth / 2 - 2.05), Vector3.new(bandWidth, bandHeight, 0.3), bandColor)
		windowStrip(folder, CFrame.new(spec.center.X, y, spec.center.Z - spec.depth / 2 + 2.05), Vector3.new(bandWidth, bandHeight, 0.3), bandColor)
		windowStrip(folder, CFrame.new(spec.center.X + spec.width / 2 - 2.05, y, spec.center.Z), Vector3.new(0.3, bandHeight, bandDepth), bandColor)
		windowStrip(folder, CFrame.new(spec.center.X - spec.width / 2 + 2.05, y, spec.center.Z), Vector3.new(0.3, bandHeight, bandDepth), bandColor)
		if spec.style == "glass" then
			local slabColor = Color3.fromRGB(28, 33, 42)
			Builder.box(folder, CFrame.new(spec.center.X, y + 3.4, spec.center.Z + spec.depth / 2 - 2), Vector3.new(bandWidth + 2, 0.5, 0.7), slabColor, Enum.Material.Metal, { cancollide = false, castshadow = false })
			Builder.box(folder, CFrame.new(spec.center.X, y + 3.4, spec.center.Z - spec.depth / 2 + 2), Vector3.new(bandWidth + 2, 0.5, 0.7), slabColor, Enum.Material.Metal, { cancollide = false, castshadow = false })
		end
	end

	local mullionCount = math.floor(spec.width / 11)
	for index = 0, mullionCount do
		local offset = -spec.width / 2 + 5 + index * 11
		if offset < spec.width / 2 - 4 then
			Builder.box(folder, CFrame.new(spec.center.X + offset, spec.height / 2 + 4, spec.center.Z + spec.depth / 2 - 1.9), Vector3.new(0.35, spec.height - 10, 0.35), accent, Enum.Material.Metal, {
				cancollide = false,
				castshadow = false,
				transparency = 0.15
			})
		end
	end

	if spec.balconies then
		local facing = spec.facing.Unit
		local isZ = math.abs(facing.Z) > 0.5
		for floor = 3, floorCount, 3 do
			local y = floor * floorHeight + 4
			local offset = (isZ and spec.depth or spec.width) / 2 + 1.6
			local pos = Vector3.new(spec.center.X, y, spec.center.Z) + facing * offset
			if isZ then
				Builder.box(folder, CFrame.new(pos), Vector3.new(spec.width * 0.42, 0.4, 3.2), Color3.fromRGB(150, 148, 142), Enum.Material.Concrete, { cancollide = false })
				Builder.railing(folder, CFrame.new(pos + facing * -1.4 + Vector3.new(0, 1.2, 0)), spec.width * 0.42, 3.2, Color3.fromRGB(76, 84, 94), { spacing = 7 })
			else
				Builder.box(folder, CFrame.new(pos), Vector3.new(3.2, 0.4, spec.depth * 0.42), Color3.fromRGB(150, 148, 142), Enum.Material.Concrete, { cancollide = false })
				Builder.railing(folder, CFrame.new(pos + facing * -1.4 + Vector3.new(0, 1.2, 0)) * CFrame.Angles(0, math.rad(90), 0), spec.depth * 0.42, 3.2, Color3.fromRGB(76, 84, 94), { spacing = 7 })
			end
		end
	end

	local roofY = spec.height + 1.2
	Builder.box(folder, CFrame.new(spec.center.X, roofY, spec.center.Z), Vector3.new(spec.width - 1, 1.6, spec.depth - 1), Color3.fromRGB(84, 88, 96), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true,
		name = "Roof"
	})
	local parapetColor = Color3.fromRGB(96, 100, 108)
	for _, sx in ipairs({ -1, 1 }) do
		Builder.box(folder, CFrame.new(spec.center.X + sx * (spec.width / 2 - 3), roofY + 1.6, spec.center.Z), Vector3.new(0.6, 2.4, spec.depth - 6), parapetColor, Enum.Material.Concrete, { cancollide = false })
		Builder.box(folder, CFrame.new(spec.center.X, roofY + 1.6, spec.center.Z + sx * (spec.depth / 2 - 3)), Vector3.new(spec.width - 6, 2.4, 0.6), parapetColor, Enum.Material.Concrete, { cancollide = false })
	end
	for index = 1, 2 do
		local hvac = Builder.box(folder, CFrame.new(spec.center.X - spec.width * 0.2 + index * 12, roofY + 2.4, spec.center.Z - spec.depth * 0.18), Vector3.new(9, 3, 7), Color3.fromRGB(130, 134, 140), Enum.Material.Metal, {
			cancollide = true,
			castshadow = true,
			name = "HVAC"
		})
		Builder.cylinder(hvac.Parent, hvac.Position + Vector3.new(0, 1.9, 0), 2.2, 0.5, Color3.fromRGB(70, 74, 80), {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
	end

	if spec.height > 70 then
		local mast = Builder.cylinder(folder, Vector3.new(spec.center.X + spec.width * 0.26, roofY + 13, spec.center.Z - spec.depth * 0.2), 0.35, 24, Color3.fromRGB(180, 190, 200), {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
		Builder.aviation(mast, Vector3.new(0, 12.5, 0))
	end

	buildEntrance(folder, spec)

	if spec.roofSign then
		local signPart = Builder.box(folder, CFrame.new(spec.center.X, roofY + 7, spec.center.Z + spec.depth / 2 - 2), Vector3.new(spec.width * 0.7, 7, 1), Color3.fromRGB(8, 16, 26), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false,
			name = "RoofSign"
		})
		addBillboardSign(signPart, spec.name, spec.subtitle, accent, 620)
	end

	if spec.style == "neon" then
		for _, side in ipairs({ -1, 1 }) do
			local strip = Builder.box(folder, CFrame.new(spec.center.X + side * (spec.width / 2 - 1.2), spec.height / 2 + 3, spec.center.Z + spec.depth / 2 - 1.6), Vector3.new(0.7, spec.height - 10, 0.7), accent, Enum.Material.Neon, {
				cancollide = false,
				canquery = false,
				castshadow = false,
				transparency = 0.1
			})
			strip.Name = "NeonAccent"
		end
	end

	return folder
end

local buildingSpecs = {
	{ name = "NEXUS TOWER", subtitle = "CORPORATE OFFICES", center = Vector3.new(480, 0, -235), width = 96, depth = 100, height = 138, facing = Vector3.new(0, 0, 1), style = "glass", color = Color3.fromRGB(40, 48, 60), glassColor = Color3.fromRGB(36, 104, 146), accent = Color3.fromRGB(0, 190, 255), roofSign = true },
	{ name = "CITY BANK", subtitle = "FINANCE & TRUST", center = Vector3.new(800, 0, -235), width = 98, depth = 92, height = 62, facing = Vector3.new(0, 0, 1), style = "stone", color = Color3.fromRGB(128, 124, 116), glassColor = Color3.fromRGB(60, 92, 110), accent = Color3.fromRGB(214, 178, 92), material = Enum.Material.Concrete },
	{ name = "VOLT HEIGHTS", subtitle = "RESIDENTIAL", center = Vector3.new(480, 0, -80), width = 96, depth = 100, height = 96, facing = Vector3.new(0, 0, 1), style = "brick", color = Color3.fromRGB(132, 96, 76), glassColor = Color3.fromRGB(66, 96, 112), accent = Color3.fromRGB(255, 160, 80), material = Enum.Material.Brick, balconies = true },
	{ name = "OHM COURT", subtitle = "APARTMENTS", center = Vector3.new(800, 0, -80), width = 94, depth = 98, height = 78, facing = Vector3.new(0, 0, 1), style = "brick", color = Color3.fromRGB(112, 86, 78), glassColor = Color3.fromRGB(64, 100, 120), accent = Color3.fromRGB(255, 190, 110), material = Enum.Material.Brick, balconies = true },
	{ name = "VOLT MALL", subtitle = "RETAIL & DINING", center = Vector3.new(480, 0, 80), width = 118, depth = 104, height = 38, facing = Vector3.new(0, 0, -1), style = "glass", color = Color3.fromRGB(62, 66, 74), glassColor = Color3.fromRGB(52, 132, 164), accent = Color3.fromRGB(0, 220, 255), material = Enum.Material.Concrete },
	{ name = "GRIDWORKS", subtitle = "ENGINEERING OFFICES", center = Vector3.new(640, 0, 80), width = 98, depth = 100, height = 64, facing = Vector3.new(0, 0, -1), style = "office", color = Color3.fromRGB(92, 98, 108), glassColor = Color3.fromRGB(44, 90, 126), accent = Color3.fromRGB(0, 160, 255), roofSign = true },
	{ name = "VOLTAGE", subtitle = "ELECTRONICS", center = Vector3.new(800, 0, 80), width = 94, depth = 100, height = 34, facing = Vector3.new(0, 0, -1), style = "neon", color = Color3.fromRGB(36, 42, 54), glassColor = Color3.fromRGB(36, 74, 112), accent = Color3.fromRGB(0, 230, 255), material = Enum.Material.Metal },
	{ name = "CITY CLINIC", subtitle = "MEDICAL CENTER", center = Vector3.new(480, 0, 235), width = 96, depth = 96, height = 36, facing = Vector3.new(0, 0, -1), style = "office", color = Color3.fromRGB(212, 216, 220), glassColor = Color3.fromRGB(66, 126, 154), accent = Color3.fromRGB(255, 88, 102), material = Enum.Material.Concrete },
	{ name = "CIRCUIT LOFTS", subtitle = "RESIDENTIAL", center = Vector3.new(640, 0, 235), width = 96, depth = 96, height = 48, facing = Vector3.new(0, 0, -1), style = "brick", color = Color3.fromRGB(140, 104, 82), glassColor = Color3.fromRGB(58, 96, 114), accent = Color3.fromRGB(255, 176, 96), material = Enum.Material.Brick, balconies = true }
}

local function parkedCar(parent, cf, color)
	local model = Builder.model(parent, "ParkedCar")
	local body = Builder.box(model, cf * CFrame.new(0, 2.3, 0), Vector3.new(9.5, 2.4, 18), color, Enum.Material.SmoothPlastic, {
		cancollide = true,
		castshadow = true
	})
	Builder.box(model, cf * CFrame.new(0, 4.6, -1.6), Vector3.new(8.4, 2.6, 9.6), Color3.fromRGB(26, 34, 44), Enum.Material.Glass, {
		transparency = 0.2,
		cancollide = false,
		castshadow = false
	})
	Builder.box(model, cf * CFrame.new(0, 2.9, 9.4), Vector3.new(8.8, 1.1, 0.5), Color3.fromRGB(210, 220, 230), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			Builder.cylinder(model, (cf * CFrame.new(sx * 4.4, 1.35, sz * 5.8)).Position, 1.7, 1.2, Color3.fromRGB(24, 26, 30), {
				axis = "x",
				material = Enum.Material.Rubber,
				cancollide = false,
				castshadow = false,
				cf = cf * CFrame.new(sx * 4.4, 1.35, sz * 5.8)
			})
		end
	end
	Builder.box(model, cf * CFrame.new(0, 1.1, 0), Vector3.new(9.8, 0.4, 18.4), Color3.fromRGB(32, 36, 42), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	return model
end

local function buildParkingLot(parent)
	local folder = Builder.model(parent, "CityParking")
	Builder.groundPad(folder, Vector3.new(640, 0, -235), 112, 112, Color3.fromRGB(52, 56, 62), Enum.Material.Asphalt)
	for row = 0, 1 do
		for slot = 0, 4 do
			local x = 600 + slot * 20
			local z = -268 + row * 44
			Builder.box(folder, CFrame.new(x, 0.42, z), Vector3.new(0.35, 0.04, 18), Color3.fromRGB(230, 236, 240), Enum.Material.SmoothPlastic, {
				cancollide = false,
				canquery = false,
				castshadow = false,
				transparency = 0.2
			})
		end
	end
	Builder.box(folder, CFrame.new(640, 0.42, -235), Vector3.new(104, 0.04, 0.4), Color3.fromRGB(230, 236, 240), Enum.Material.SmoothPlastic, {
		cancollide = false,
		canquery = false,
		castshadow = false,
		transparency = 0.2
	})
	local carColors = {
		Color3.fromRGB(72, 108, 168),
		Color3.fromRGB(168, 74, 74),
		Color3.fromRGB(206, 208, 212),
		Color3.fromRGB(64, 72, 82),
		Color3.fromRGB(196, 158, 66)
	}
	for index = 0, 4 do
		local x = 600 + index * 20
		parkedCar(folder, CFrame.new(x, 0.4, -260), carColors[(index % #carColors) + 1])
		parkedCar(folder, CFrame.new(x, 0.4, -212), carColors[((index + 2) % #carColors) + 1])
	end
	Builder.signBoard(folder, CFrame.new(640, 7, -288), Vector3.new(22, 4, 0.5), "CITY PARKING", {
		boardColor = Color3.fromRGB(18, 54, 96),
		textColor = Color3.fromRGB(230, 242, 252),
		backText = "CITY PARKING"
	})
	return folder
end

local function buildSmallShops(parent)
	local shops = {
		{
			name = "CAFE VOLT",
			center = Vector3.new(345, 0, -235),
			facing = Vector3.new(0, 0, 1),
			color = Color3.fromRGB(104, 74, 54),
			accent = Color3.fromRGB(255, 170, 90)
		},
		{
			name = "POWER MART",
			center = Vector3.new(345, 0, 235),
			facing = Vector3.new(0, 0, -1),
			color = Color3.fromRGB(70, 92, 106),
			accent = Color3.fromRGB(0, 210, 255)
		}
	}
	for _, spec in ipairs(shops) do
		local folder = Builder.model(parent, spec.name)
		Builder.groundPad(folder, spec.center, 80, 110, Color3.fromRGB(132, 128, 120), Enum.Material.Concrete)
		Builder.box(folder, CFrame.new(spec.center.X, 7.5, spec.center.Z), Vector3.new(68, 15, 88), spec.color, Enum.Material.Concrete, {
			cancollide = true,
			castshadow = true
		})
		local facing = spec.facing.Unit
		local right = Vector3.new(-facing.Z, 0, facing.X)
		local glassPos = spec.center + facing * 44.6 + Vector3.new(0, 6, 0)
		local isZ = math.abs(facing.Z) > 0.5
		Builder.box(folder, CFrame.new(glassPos), isZ and Vector3.new(52, 9, 0.4) or Vector3.new(0.4, 9, 52), Color3.fromRGB(72, 140, 168), Enum.Material.Glass, {
			transparency = 0.3,
			cancollide = false,
			castshadow = false,
			reflectance = 0.2
		})
		Builder.box(folder, CFrame.new(glassPos + facing * 0.4 + Vector3.new(0, 0.8, 0)), isZ and Vector3.new(56, 1.5, 0.9) or Vector3.new(0.9, 1.5, 56), spec.accent, Enum.Material.Neon, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		Builder.box(folder, CFrame.new(spec.center + facing * 48 + Vector3.new(0, 13, 0)), isZ and Vector3.new(44, 2.6, 0.5) or Vector3.new(0.5, 2.6, 44), Color3.fromRGB(12, 20, 30), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
		local signPart = Builder.box(folder, CFrame.new(spec.center + facing * 48.4 + Vector3.new(0, 13, 0)), isZ and Vector3.new(44, 2.6, 0.4) or Vector3.new(0.4, 2.6, 44), Color3.fromRGB(12, 20, 30), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false,
			name = "ShopSign"
		})
		addBillboardSign(signPart, spec.name, "OPEN 24/7", spec.accent, 160)
		for _, side in ipairs({ -1, 1 }) do
			local tablePos = spec.center + facing * 54 + right * (side * 18)
			local table = Builder.cylinder(folder, tablePos + Vector3.new(0, 2.4, 0), 3, 0.35, Color3.fromRGB(210, 206, 196), {
				material = Enum.Material.Marble,
				cancollide = false
			})
			Builder.cylinder(folder, tablePos + Vector3.new(0, 1.2, 0), 0.4, 2.2, Color3.fromRGB(68, 72, 80), {
				material = Enum.Material.Metal,
				cancollide = false
			})
			for index = 1, 2 do
				local seatAngle = math.pi * 2 / 2 * index
				Builder.cylinder(folder, tablePos + Vector3.new(math.cos(seatAngle) * 4.4, 1.3, math.sin(seatAngle) * 4.4), 1.5, 0.4, spec.accent, {
					material = Enum.Material.SmoothPlastic,
					cancollide = false
				})
			end
		end
	end
	return shops
end

local function buildSparkPlaza(parent)
	local folder = Builder.model(parent, "SparkPlaza")
	local center = Vector3.new(345, 0, -80)
	Builder.groundPad(folder, center, 86, 136, Color3.fromRGB(88, 128, 86), Enum.Material.Grass)
	Builder.box(folder, CFrame.new(center.X, 0.42, center.Z), Vector3.new(18, 0.12, 120), Color3.fromRGB(180, 174, 160), Enum.Material.Concrete, {
		cancollide = false,
		castshadow = false
	})
	Builder.cylinder(folder, center + Vector3.new(0, 1.2, 0), 12, 2.4, Color3.fromRGB(96, 102, 110), {
		material = Enum.Material.Marble,
		cancollide = true
	})
	local boltColor = Color3.fromRGB(0, 210, 255)
	local segments = {
		{ position = Vector3.new(0, 9, 0), size = Vector3.new(3, 11, 2.4), angle = 22 },
		{ position = Vector3.new(2.4, 17, 0), size = Vector3.new(3, 12, 2.4), angle = -18 },
		{ position = Vector3.new(-1.8, 25, 0), size = Vector3.new(2.6, 10, 2.2), angle = 20 }
	}
	for _, segment in ipairs(segments) do
		local part = Builder.box(folder, CFrame.new(center + segment.position) * CFrame.Angles(0, 0, math.rad(segment.angle)), segment.size, boltColor, Enum.Material.Neon, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		part.Name = "EnergyBolt"
	end
	Builder.pointLight(Builder.ball(folder, center + Vector3.new(0, 30, 0), 1.2, boltColor, {
		material = Enum.Material.Neon,
		cancollide = false,
		canquery = false,
		castshadow = false
	}), boltColor, 2.4, 40)
	for _, offset in ipairs({ Vector3.new(22, 0, 34), Vector3.new(-22, 0, 34), Vector3.new(22, 0, -34), Vector3.new(-22, 0, -34) }) do
		Landscaping.parkLamp(folder, center + offset)
	end
	for _, offset in ipairs({ Vector3.new(18, 0, 48), Vector3.new(-18, 0, 48), Vector3.new(18, 0, -48), Vector3.new(-18, 0, -48) }) do
		Landscaping.tree(folder, center + offset, 0.8, "oak")
	end
	return folder
end

local function bench(parent, position, rotation)
	local model = Builder.model(parent, "Bench")
	local cf = CFrame.new(position) * CFrame.Angles(0, rotation or 0, 0)
	Builder.box(model, cf * CFrame.new(0, 1.9, 0), Vector3.new(7.6, 0.5, 2.3), Color3.fromRGB(96, 66, 44), Enum.Material.WoodPlanks, { cancollide = false })
	Builder.box(model, cf * CFrame.new(0, 3, -1), Vector3.new(7.6, 1.7, 0.4), Color3.fromRGB(96, 66, 44), Enum.Material.WoodPlanks, { cancollide = false })
	for _, sx in ipairs({ -1, 1 }) do
		Builder.box(model, cf * CFrame.new(sx * 3, 1, 0), Vector3.new(0.4, 2, 2), Color3.fromRGB(56, 62, 70), Enum.Material.Metal, { cancollide = false })
	end
	return model
end

local function buildPlaza(parent)
	local folder = Builder.model(parent, "SpawnPlaza")
	local center = Vector3.new(345, 0, 80)
	Builder.groundPad(folder, center, 88, 138, Color3.fromRGB(154, 150, 142), Enum.Material.Concrete)
	Builder.box(folder, CFrame.new(center.X, 0.42, center.Z), Vector3.new(70, 0.12, 124), Color3.fromRGB(178, 172, 160), Enum.Material.Marble, {
		cancollide = false,
		castshadow = false
	})
	local fountainCenter = Vector3.new(345, 0, 58)
	Builder.cylinder(folder, fountainCenter + Vector3.new(0, 0.8, 0), 14, 1.6, Color3.fromRGB(160, 164, 170), {
		material = Enum.Material.Marble,
		cancollide = true
	})
	Builder.cylinder(folder, fountainCenter + Vector3.new(0, 1.7, 0), 12.6, 0.3, Color3.fromRGB(54, 124, 174), {
		material = Enum.Material.Glass,
		transparency = 0.2,
		cancollide = false
	})
	Builder.cylinder(folder, fountainCenter + Vector3.new(0, 4.4, 0), 1.4, 6, Color3.fromRGB(176, 180, 188), {
		material = Enum.Material.Marble,
		cancollide = false
	})
	local glowBall = Builder.ball(folder, fountainCenter + Vector3.new(0, 7.8, 0), 1.8, Color3.fromRGB(0, 210, 255), {
		material = Enum.Material.Neon,
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	Builder.pointLight(glowBall, Color3.fromRGB(0, 200, 255), 1.4, 26)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "ElectricWorldSpawn"
	spawn.Size = Vector3.new(14, 1, 14)
	spawn.CFrame = CFrame.new(345, 1.6, 112)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Color = Color3.fromRGB(0, 132, 255)
	spawn.Material = Enum.Material.Neon
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.BottomSurface = Enum.SurfaceType.Smooth
	spawn.Transparency = 0.35
	spawn.Parent = folder
	Builder.surfaceText(spawn, Enum.NormalId.Top, "ELECTRIC WORLD", {
		textColor = Color3.fromRGB(240, 249, 255),
		backgroundTransparency = 1,
		font = Enum.Font.GothamBlack,
		padding = 4
	})

	local archLeft = Vector3.new(316, 0, 24)
	local archRight = Vector3.new(374, 0, 24)
	for _, x in ipairs({ 316, 374 }) do
		Builder.box(folder, CFrame.new(x, 11, 24), Vector3.new(3.4, 22, 3.4), Color3.fromRGB(46, 56, 70), Enum.Material.Metal, { cancollide = true })
	end
	Builder.box(folder, CFrame.new(345, 22.4, 24), Vector3.new(66, 3.2, 3.6), Color3.fromRGB(24, 34, 48), Enum.Material.Metal, { cancollide = false })
	local archSign = Builder.box(folder, CFrame.new(345, 22.4, 26), Vector3.new(56, 2.2, 0.5), Color3.fromRGB(10, 20, 32), Enum.Material.Metal, { cancollide = false })
	Builder.billboard(archSign, "ELECTRIC WORLD", "POWER THE FUTURE", {
		size = UDim2.fromOffset(390, 100),
		offset = Vector3.new(0, 0, 0),
		maxDistance = 350,
		strokeColor = Color3.fromRGB(0, 200, 255)
	})

	local kioskConfigs = {
		{ name = "JOBS", action = "OpenJobsApp", position = Vector3.new(313, 0, 36), color = Color3.fromRGB(0, 160, 255) },
		{ name = "MISSIONS", action = "OpenMissionsApp", position = Vector3.new(377, 0, 36), color = Color3.fromRGB(255, 190, 60) },
		{ name = "SHOP", action = "OpenShopApp", position = Vector3.new(377, 0, 46), color = Color3.fromRGB(60, 220, 140) }
	}
	for _, config in ipairs(kioskConfigs) do
		local kiosk = Builder.model(folder, "Kiosk_" .. config.name)
		Builder.box(kiosk, CFrame.new(config.position.X, 3, config.position.Z), Vector3.new(5.4, 6, 3.2), Color3.fromRGB(24, 32, 44), Enum.Material.Metal, { cancollide = true })
		local screen = Builder.box(kiosk, CFrame.new(config.position.X, 4.4, config.position.Z + 1.68), Vector3.new(4.4, 2.8, 0.25), config.color, Enum.Material.Neon, { cancollide = false, canquery = false, castshadow = false })
		Builder.surfaceText(screen, Enum.NormalId.Back, config.name, {
			textColor = Color3.fromRGB(10, 20, 30),
			backgroundTransparency = 1,
			font = Enum.Font.GothamBlack,
			padding = 4
		})
		Builder.interact(screen, config.action, {}, "Open " .. config.name, { hold = 0.2, distance = 10, objectText = "ELECTRIC WORLD NETWORK" })
	end

	for _, offset in ipairs({ Vector3.new(-28, 0, 102), Vector3.new(28, 0, 102), Vector3.new(-28, 0, 74), Vector3.new(28, 0, 74), Vector3.new(-34, 0, 44), Vector3.new(34, 0, 44) }) do
		Landscaping.parkLamp(folder, Vector3.new(345, 0, 80) + offset)
	end
	for _, offset in ipairs({ Vector3.new(-30, 0, 86), Vector3.new(30, 0, 86), Vector3.new(-30, 0, 32), Vector3.new(30, 0, 32) }) do
		Landscaping.tree(folder, Vector3.new(345, 0, 80) + offset, 0.75, "gold")
	end
	for _, offset in ipairs({ Vector3.new(-22, 0, 106), Vector3.new(22, 0, 106), Vector3.new(-22, 0, 68), Vector3.new(22, 0, 68) }) do
		bench(folder, Vector3.new(345, 0, 80) + offset, 0)
	end
	return folder
end

local function buildStreetProps(parent)
	local folder = Builder.folder(parent, "StreetProps")
	for _, position in ipairs({
		Vector3.new(320, 0, -300),
		Vector3.new(410, 0, 12),
		Vector3.new(560, 0, 148),
		Vector3.new(720, 0, -148),
		Vector3.new(880, 0, 12),
		Vector3.new(950, 0, 290)
	}) do
		bench(folder, position, math.pi * 0.5)
	end
	for _, position in ipairs({
		Vector3.new(400, 0, 200),
		Vector3.new(560, 0, -200),
		Vector3.new(720, 0, 200),
		Vector3.new(880, 0, -200),
		Vector3.new(380, 0, 12),
		Vector3.new(920, 0, -12)
	}) do
		local bin = Builder.model(folder, "TrashBin")
		Builder.cylinder(bin, position + Vector3.new(0, 2, 0), 1.3, 4, Color3.fromRGB(44, 78, 62), {
			material = Enum.Material.Metal,
			cancollide = true
		})
		Builder.cylinder(bin, position + Vector3.new(0, 4.2, 0), 1.5, 0.4, Color3.fromRGB(30, 48, 40), {
			material = Enum.Material.Metal,
			cancollide = false
		})
	end
	for _, position in ipairs({ Vector3.new(390, 0, 30), Vector3.new(910, 0, -30), Vector3.new(650, 0, 150) }) do
		local hydrant = Builder.model(folder, "Hydrant")
		Builder.cylinder(hydrant, position + Vector3.new(0, 1.4, 0), 0.9, 2.8, Color3.fromRGB(190, 52, 52), {
			material = Enum.Material.Metal,
			cancollide = true
		})
		Builder.ball(hydrant, position + Vector3.new(0, 3, 0), 0.85, Color3.fromRGB(210, 64, 64), {
			material = Enum.Material.Metal,
			cancollide = false
		})
	end
	local busStop = Builder.model(folder, "BusStop")
	local busCenter = Vector3.new(350, 0, 16)
	Builder.box(busStop, CFrame.new(busCenter.X, 7.4, busCenter.Z), Vector3.new(18, 0.5, 5), Color3.fromRGB(36, 46, 58), Enum.Material.Metal, { cancollide = false })
	Builder.box(busStop, CFrame.new(busCenter.X, 4.4, busCenter.Z + 2.3), Vector3.new(18, 5.6, 0.25), Color3.fromRGB(60, 100, 128), Enum.Material.Glass, { transparency = 0.35, cancollide = false })
	for _, sx in ipairs({ -8.4, 8.4 }) do
		Builder.box(busStop, CFrame.new(busCenter.X + sx, 3.6, busCenter.Z), Vector3.new(0.35, 7.2, 5), Color3.fromRGB(72, 80, 90), Enum.Material.Metal, { cancollide = false })
	end
	bench(busStop, Vector3.new(busCenter.X, 0, busCenter.Z + 0.8), 0)
	local busSign = Builder.box(busStop, CFrame.new(busCenter.X + 10, 6, busCenter.Z), Vector3.new(0.4, 4, 2.6), Color3.fromRGB(14, 54, 96), Enum.Material.Metal, { cancollide = false })
	addBillboardSign(busSign, "BUS 07", "CITY LOOP", Color3.fromRGB(0, 170, 255), 80)
	return folder
end

function City.build(parent)
	local folder = Builder.folder(parent, "CentralCity")
	for _, spec in ipairs(buildingSpecs) do
		buildTower(folder, spec)
	end
	buildParkingLot(folder)
	buildSmallShops(folder)
	buildSparkPlaza(folder)
	buildPlaza(folder)
	buildStreetProps(folder)

	local landmark = Builder.model(folder, "VoltMonument")
	local position = Vector3.new(950, 0, 0)
	Builder.groundPad(landmark, position, 46, 140, Color3.fromRGB(120, 116, 108), Enum.Material.Concrete)
	for index = 0, 4 do
		local z = -56 + index * 28
		local tower = Builder.box(landmark, CFrame.new(position.X, 8, position.Z + z), Vector3.new(8, 16, 5), Color3.fromRGB(70, 76, 84), Enum.Material.Metal, {
			cancollide = true,
			castshadow = true
		})
		Builder.aviation(tower, Vector3.new(0, 8.5, 0))
	end
	Builder.billboard(Builder.box(landmark, CFrame.new(950, 4, 70), Vector3.new(4, 8, 0.6), Color3.fromRGB(10, 22, 34), Enum.Material.Metal, { cancollide = false }), "CITY LIMIT", "CENTRAL CITY", {
		size = UDim2.fromOffset(300, 90),
		maxDistance = 300,
		strokeColor = Color3.fromRGB(0, 200, 255)
	})
	return folder
end

return City
