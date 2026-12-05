local Lighting = game:GetService("Lighting")

local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)
local Builder = require(script.Parent.Builder)
local Layout = require(script.Parent.Layout)

local Landscaping = {}

local function distanceToSegment(point, segmentA, segmentB)
	local delta = segmentB - segmentA
	local lengthSquared = delta:Dot(delta)
	if lengthSquared < 0.001 then
		return (point - segmentA).Magnitude
	end
	local t = math.clamp((point - segmentA):Dot(delta) / lengthSquared, 0, 1)
	return (point - (segmentA + delta * t)).Magnitude
end

local function isNearRoad(x, z, margin)
	local point = Vector3.new(x, 0, z)
	for _, road in ipairs(Layout.Roads) do
		if distanceToSegment(point, road.from, road.to) < road.width / 2 + (margin or 10) then
			return true
		end
	end
	for _, road in ipairs(Layout.CityStreets) do
		if distanceToSegment(point, road.from, road.to) < road.width / 2 + (margin or 10) then
			return true
		end
	end
	return false
end

local function isExcluded(x, z, margin)
	for _, zone in pairs(Layout.Zones) do
		if Layout.inRect(x, z, zone, margin or 12) then
			return true
		end
	end
	for _, pylon in ipairs(Layout.Pylons) do
		if (Vector3.new(x, 0, z) - pylon).Magnitude < 18 then
			return true
		end
	end
	local lakePoint = Vector3.new(x, 0, z)
	local lakeCenter = Layout.Lake.center
	local half = Layout.Lake.size / 2
	if math.abs(lakePoint.X - lakeCenter.X) < half.X + 15 and math.abs(lakePoint.Z - lakeCenter.Z) < half.Y + 15 then
		return true
	end
	if (lakePoint - Layout.Spawn.Position).Magnitude < 25 then
		return true
	end
	return false
end

function Landscaping.buildTerrain()
	local terrain = workspace.Terrain
	terrain:Clear()

	local mapSize = Config.MapSize
	terrain:FillBlock(CFrame.new(0, -2.1, 0), Vector3.new(mapSize, 4.2, mapSize), Enum.Material.Grass)

	local lakeCenter = Layout.Lake.center
	local lakeSize = Layout.Lake.size
	terrain:FillBlock(CFrame.new(lakeCenter.X, -15, lakeCenter.Z), Vector3.new(lakeSize.X, 34, lakeSize.Y), Enum.Material.Air)
	terrain:FillBlock(CFrame.new(lakeCenter.X, -6.6, lakeCenter.Z), Vector3.new(lakeSize.X - 8, 12, lakeSize.Y - 8), Enum.Material.Water)

	local hills = {
		{ position = Vector3.new(250, -45, -1130), radius = 150 },
		{ position = Vector3.new(1010, -55, -940), radius = 130 },
		{ position = Vector3.new(1150, -45, -500), radius = 120 },
		{ position = Vector3.new(1150, -50, 300), radius = 130 },
		{ position = Vector3.new(-1160, -50, 200), radius = 125 },
		{ position = Vector3.new(-1160, -45, -350), radius = 135 }
	}
	for _, hill in ipairs(hills) do
		terrain:FillBall(hill.position, hill.radius, Enum.Material.Grass)
	end

	local lakeFrame = workspace:FindFirstChild("World")
	local parent = lakeFrame or workspace
	local sand = Builder.folder(parent, "LakeShore")
	local sandColor = Color3.fromRGB(196, 178, 132)
	local halfX = lakeSize.X / 2
	local halfZ = lakeSize.Y / 2
	Builder.box(sand, CFrame.new(lakeCenter.X, 0.12, lakeCenter.Z - halfZ), Vector3.new(lakeSize.X + 24, 0.24, 22), sandColor, Enum.Material.Sand, {
		cancollide = false,
		castshadow = false
	})
	Builder.box(sand, CFrame.new(lakeCenter.X, 0.12, lakeCenter.Z + halfZ), Vector3.new(lakeSize.X + 24, 0.24, 22), sandColor, Enum.Material.Sand, {
		cancollide = false,
		castshadow = false
	})
	Builder.box(sand, CFrame.new(lakeCenter.X - halfX, 0.12, lakeCenter.Z), Vector3.new(22, 0.24, lakeSize.Y), sandColor, Enum.Material.Sand, {
		cancollide = false,
		castshadow = false
	})
end

function Landscaping.buildCityPark(parent)
	local park = Builder.folder(parent, "CityPark")
	local center = Vector3.new(640, 0, -80)
	Builder.groundPad(park, center, 116, 116, Color3.fromRGB(86, 126, 72), Enum.Material.Grass)
	local pathColor = Color3.fromRGB(184, 176, 158)
	Builder.box(park, CFrame.new(center.X, 0.34, center.Z), Vector3.new(18, 0.12, 110), pathColor, Enum.Material.Concrete, {
		cancollide = false,
		castshadow = false
	})
	Builder.box(park, CFrame.new(center.X, 0.34, center.Z), Vector3.new(110, 0.12, 18), pathColor, Enum.Material.Concrete, {
		cancollide = false,
		castshadow = false
	})

	local fountainCenter = Vector3.new(center.X, 0, center.Z)
	Builder.cylinder(park, fountainCenter + Vector3.new(0, 0.65, 0), 12, 1.3, Color3.fromRGB(168, 172, 178), {
		material = Enum.Material.Marble,
		cancollide = true
	})
	Builder.cylinder(park, fountainCenter + Vector3.new(0, 2.6, 0), 10.5, 0.4, Color3.fromRGB(62, 128, 176), {
		material = Enum.Material.Glass,
		transparency = 0.25,
		cancollide = false
	})
	Builder.cylinder(park, fountainCenter + Vector3.new(0, 1.4, 0), 1.1, 4.4, Color3.fromRGB(178, 184, 192), {
		material = Enum.Material.Marble,
		cancollide = false
	})

	for index = 0, 5 do
		local angle = (math.pi * 2 / 6) * index
		local radius = 42
		local position = Vector3.new(center.X + math.cos(angle) * radius, 0, center.Z + math.sin(angle) * radius)
		local tree = Landscaping.tree(park, position, 0.85, "oak")
		Builder.railing(park, CFrame.new(position + Vector3.new(4, 0, -4)) * CFrame.Angles(0, angle, 0), 7, 3, Color3.fromRGB(66, 74, 82))
		tree.Name = "ParkTree"
		for _, offset in ipairs({ Vector3.new(0, 0, 14), Vector3.new(0, 0, -14), Vector3.new(14, 0, 0), Vector3.new(-14, 0, 0) }) do
			local benchPos = center + offset
			local bench = Builder.model(park, "Bench")
			Builder.box(bench, CFrame.new(benchPos.X, 2, benchPos.Z), Vector3.new(8, 0.6, 2.4), Color3.fromRGB(96, 66, 44), Enum.Material.WoodPlanks, {
				cancollide = true
			})
			Builder.box(bench, CFrame.new(benchPos.X, 3.2, benchPos.Z), Vector3.new(8, 1.8, 0.4), Color3.fromRGB(96, 66, 44), Enum.Material.WoodPlanks, {
				cancollide = false
			})
			Builder.box(bench, CFrame.new(benchPos.X - 3, 1, benchPos.Z), Vector3.new(0.4, 2, 2.2), Color3.fromRGB(60, 64, 70), Enum.Material.Metal, {
				cancollide = false
			})
			Builder.box(bench, CFrame.new(benchPos.X + 3, 1, benchPos.Z), Vector3.new(0.4, 2, 2.2), Color3.fromRGB(60, 64, 70), Enum.Material.Metal, {
				cancollide = false
			})
		end
	end

	for index = 0, 3 do
		local angle = math.pi * 0.5 * index + 0.4
		local position = Vector3.new(center.X + math.cos(angle) * 48, 0, center.Z + math.sin(angle) * 48)
		Builder.model(park, "ParkLamp")
		Landscaping.parkLamp(park, position)
	end

	return park
end

local TREE_STYLES = {
	{ name = "oak", foliage = Color3.fromRGB(52, 118, 64), accent = Color3.fromRGB(74, 148, 82) },
	{ name = "oak", foliage = Color3.fromRGB(44, 104, 60), accent = Color3.fromRGB(66, 132, 74) },
	{ name = "pine", foliage = Color3.fromRGB(38, 94, 62), accent = Color3.fromRGB(48, 110, 70) },
	{ name = "gold", foliage = Color3.fromRGB(112, 142, 58), accent = Color3.fromRGB(142, 166, 68) }
}

function Landscaping.tree(parent, position, scale, styleName)
	scale = scale or 1
	local style = TREE_STYLES[1]
	for _, candidate in ipairs(TREE_STYLES) do
		if candidate.name == styleName then
			style = candidate
			break
		end
	end
	local model = Builder.model(parent, "Tree")
	local trunkHeight = 12 * scale
	local trunkRadius = 1.2 * scale
	local trunk = Builder.cylinder(model, position + Vector3.new(0, trunkHeight / 2, 0), trunkRadius, trunkHeight, Color3.fromRGB(82, 58, 38), {
		material = Enum.Material.Wood,
		cancollide = false,
		castshadow = false
	})
	trunk.Name = "Trunk"

	local foliageHeight = trunkHeight + 6 * scale
	if style.name == "pine" then
		for index = 0, 3 do
			local radius = (7.5 - index * 1.4) * scale
			local y = trunkHeight * 0.55 + index * 4.2 * scale
			local cone = Builder.cylinder(model, position + Vector3.new(0, y + 2, 0), radius, 1.2 * scale, style.foliage, {
				material = Enum.Material.Grass,
				cancollide = false,
				castshadow = false
			})
			cone.Shape = Enum.PartType.Ball
			cone.Size = Vector3.new(radius * 2, 1.2 * scale, radius * 2)
		end
		local top = Builder.ball(model, position + Vector3.new(0, trunkHeight + 10 * scale, 0), 3.2 * scale, style.accent, {
			material = Enum.Material.Grass,
			cancollide = false,
			castshadow = false
		})
		top.Name = "Foliage"
	else
		local main = Builder.ball(model, position + Vector3.new(0, foliageHeight, 0), 8.5 * scale, style.foliage, {
			material = Enum.Material.Grass,
			cancollide = false,
			castshadow = false
		})
		main.Name = "Foliage"
		local offsets = {
			Vector3.new(4.6, -2.6, 1.6),
			Vector3.new(-4.2, -1.8, -2.2),
			Vector3.new(1.2, 4.2, -1.8),
			Vector3.new(-1.6, 3.4, 2.4)
		}
		for _, offset in ipairs(offsets) do
			Builder.ball(model, position + Vector3.new(0, foliageHeight, 0) + offset * scale, (4.4 + math.random() * 2) * scale, style.accent, {
				material = Enum.Material.Grass,
				cancollide = false,
				castshadow = false
			})
		end
	end
	return model
end

function Landscaping.parkLamp(parent, position)
	local model = Builder.model(parent, "ParkLamp")
	Builder.cylinder(model, position + Vector3.new(0, 7, 0), 0.22, 14, Color3.fromRGB(58, 64, 72), {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = false
	})
	local head = Builder.ball(model, position + Vector3.new(0, 14.4, 0), 1.1, Color3.fromRGB(255, 224, 160), {
		material = Enum.Material.Neon,
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	Builder.pointLight(head, Color3.fromRGB(255, 214, 150), 1.8, 32)
	return model
end

function Landscaping.build(parent, layout)
	local random = Random.new(92731)
	local folder = Builder.folder(parent, "Landscaping")
	Landscaping.buildCityPark(folder)

	local treeCount = 0
	local attempts = 0
	while treeCount < 260 and attempts < 4200 do
		attempts += 1
		local x = random:NextNumber(-1240, 1240)
		local z = random:NextNumber(-1240, 1240)
		if not isExcluded(x, z, 16) and not isNearRoad(x, z, 12) then
			local scale = random:NextNumber(0.7, 1.55)
			local style = TREE_STYLES[random:NextInteger(1, #TREE_STYLES)].name
			Landscaping.tree(folder, Vector3.new(x, 0, z), scale, style)
			treeCount += 1
		end
	end

	local rockColors = {
		Color3.fromRGB(96, 100, 106),
		Color3.fromRGB(116, 118, 122),
		Color3.fromRGB(84, 88, 96)
	}
	for _ = 1, 90 do
		local x = random:NextNumber(-1200, 1200)
		local z = random:NextNumber(-1200, 1200)
		if not isExcluded(x, z, 10) and not isNearRoad(x, z, 12) then
			local radius = random:NextNumber(2, 6.5)
			local rock = Builder.ball(folder, Vector3.new(x, radius * 0.25, z), radius, rockColors[random:NextInteger(1, #rockColors)], {
				material = Enum.Material.Slate,
				cancollide = true,
				castshadow = false
			})
			rock.Name = "Rock"
			rock.Size = Vector3.new(radius * 2, radius * 1.2, radius * 1.7)
			rock.CFrame = rock.CFrame * CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
		end
	end

	for _ = 1, 140 do
		local x = random:NextNumber(-1220, 1220)
		local z = random:NextNumber(-1220, 1220)
		if not isExcluded(x, z, 8) and not isNearRoad(x, z, 10) then
			local radius = random:NextNumber(1.6, 3.6)
			Builder.ball(folder, Vector3.new(x, radius * 0.55, z), radius, Color3.fromRGB(54, 112, 62), {
				material = Enum.Material.Grass,
				cancollide = false,
				castshadow = false
			})
		end
	end

	local flowerColors = {
		Color3.fromRGB(240, 96, 120),
		Color3.fromRGB(250, 220, 90),
		Color3.fromRGB(170, 120, 240),
		Color3.fromRGB(255, 150, 70)
	}
	for _ = 1, 70 do
		local x = random:NextNumber(-1100, 1100)
		local z = random:NextNumber(-1100, 1100)
		if not isExcluded(x, z, 8) and not isNearRoad(x, z, 10) then
			for index = 1, 3 do
				Builder.ball(folder, Vector3.new(x + index * 1.4, 0.7, z + (index % 2) * 1.2), 0.45, flowerColors[random:NextInteger(1, #flowerColors)], {
					material = Enum.Material.Neon,
					cancollide = false,
					canquery = false,
					castshadow = false
				})
			end
		end
	end

	return folder
end

return Landscaping
