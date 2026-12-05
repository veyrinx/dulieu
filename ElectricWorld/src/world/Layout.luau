local Layout = {}

Layout.Spawn = CFrame.new(345, 3.6, 112)

Layout.Roads = {
	{ from = Vector3.new(-500, 0, 0), to = Vector3.new(1050, 0, 0), width = 30, main = true, name = "ELECTRIC BOULEVARD" },
	{ from = Vector3.new(-500, 0, 0), to = Vector3.new(-500, 0, -450), width = 24 },
	{ from = Vector3.new(-500, 0, -450), to = Vector3.new(-700, 0, -450), width = 24 },
	{ from = Vector3.new(-700, 0, -450), to = Vector3.new(-700, 0, -500), width = 24 },
	{ from = Vector3.new(-250, 0, 0), to = Vector3.new(-250, 0, -80), width = 22 },
	{ from = Vector3.new(100, 0, 0), to = Vector3.new(100, 0, -520), width = 22 },
	{ from = Vector3.new(100, 0, -520), to = Vector3.new(190, 0, -520), width = 20 },
	{ from = Vector3.new(100, 0, -520), to = Vector3.new(100, 0, -650), width = 20 },
	{ from = Vector3.new(100, 0, -650), to = Vector3.new(500, 0, -650), width = 22 },
	{ from = Vector3.new(500, 0, -650), to = Vector3.new(500, 0, -900), width = 18, gravel = true },
	{ from = Vector3.new(-200, 0, 0), to = Vector3.new(-200, 0, 420), width = 24 },
	{ from = Vector3.new(-200, 0, 420), to = Vector3.new(-450, 0, 420), width = 22 },
	{ from = Vector3.new(-450, 0, 420), to = Vector3.new(-450, 0, 600), width = 22 },
	{ from = Vector3.new(-450, 0, 600), to = Vector3.new(-450, 0, 700), width = 18 },
	{ from = Vector3.new(850, 0, 0), to = Vector3.new(850, 0, 550), width = 24 },
	{ from = Vector3.new(850, 0, 550), to = Vector3.new(850, 0, 960), width = 16, gravel = true }
}

Layout.CityStreets = {
	{ from = Vector3.new(400, 0, -300), to = Vector3.new(400, 0, 300), width = 18 },
	{ from = Vector3.new(560, 0, -300), to = Vector3.new(560, 0, 300), width = 18 },
	{ from = Vector3.new(720, 0, -300), to = Vector3.new(720, 0, 300), width = 18 },
	{ from = Vector3.new(880, 0, -300), to = Vector3.new(880, 0, 300), width = 18 },
	{ from = Vector3.new(300, 0, -160), to = Vector3.new(950, 0, -160), width = 18 },
	{ from = Vector3.new(300, 0, 160), to = Vector3.new(950, 0, 160), width = 18 }
}

Layout.Zones = {
	City = { minX = 280, maxX = 960, minZ = -320, maxZ = 320, center = Vector3.new(620, 0, 0) },
	PowerPlant = { minX = -1070, maxX = -530, minZ = -1070, maxZ = -480, center = Vector3.new(-800, 0, -775) },
	Substation = { minX = -420, maxX = -80, minZ = -370, maxZ = -60, center = Vector3.new(-250, 0, -215) },
	Research = { minX = 150, maxX = 430, minZ = -620, maxZ = -430, center = Vector3.new(290, 0, -525) },
	Garage = { minX = -430, maxX = -10, minZ = 390, maxZ = 690, center = Vector3.new(-220, 0, 540) },
	Hydro = { minX = -1250, maxX = -380, minZ = 440, maxZ = 1060, center = Vector3.new(-700, 0, 750) },
	Wind = { minX = 280, maxX = 920, minZ = -1080, maxZ = -630, center = Vector3.new(600, 0, -855) },
	Solar = { minX = 530, maxX = 1120, minZ = 530, maxZ = 1020, center = Vector3.new(825, 0, 775) }
}

Layout.Pylons = {
	Vector3.new(-800, 0, -600),
	Vector3.new(-680, 0, -430),
	Vector3.new(-560, 0, -340),
	Vector3.new(-450, 0, -280),
	Vector3.new(-40, 0, -180),
	Vector3.new(120, 0, -100),
	Vector3.new(250, 0, -60),
	Vector3.new(380, 0, -40)
}

Layout.PylonInspectIds = { 1, 3, 6, 8 }

Layout.WindTurbines = {
	Vector3.new(360, 0, -760),
	Vector3.new(640, 0, -740),
	Vector3.new(790, 0, -880),
	Vector3.new(400, 0, -930),
	Vector3.new(570, 0, -1000),
	Vector3.new(730, 0, -1030)
}

Layout.WindServiceBuilding = CFrame.new(820, 0, -690)
Layout.WindGate = Vector3.new(500, 0, -630)

Layout.Solar = {
	rows = 8,
	startZ = 610,
	rowSpacing = 44,
	westStartX = 575,
	eastStartX = 885,
	westCount = 9,
	eastCount = 8,
	panelSpacing = 23,
	panelWidth = 18,
	panelHeight = 26
}

Layout.Lake = { center = Vector3.new(-940, 0, 760), size = Vector2.new(560, 560) }
Layout.Dam = { center = Vector3.new(-630, 0, 760), size = Vector2.new(50, 560) }

Layout.HQ = { center = Vector3.new(800, 0, 235), width = 124, depth = 106, height = 168 }
Layout.PowerPlant = {
	gate = Vector3.new(-700, 0, -500),
	internalRoadStart = Vector3.new(-700, 0, -500),
	internalRoadEnd = Vector3.new(-700, 0, -900),
	turbineHall = { center = Vector3.new(-850, 0, -700), size = Vector2.new(240, 110), height = 46 },
	boilerHouse = { center = Vector3.new(-850, 0, -830), size = Vector2.new(200, 80), height = 58 },
	controlRoom = { center = Vector3.new(-590, 0, -700), size = Vector2.new(70, 80), height = 16 },
	admin = { center = Vector3.new(-1005, 0, -700), size = Vector2.new(70, 110), height = 20 },
	coolingTowers = {
		{ center = Vector3.new(-900, 0, -940), radius = 52, height = 120 },
		{ center = Vector3.new(-715, 0, -985), radius = 46, height = 110 }
	},
	stacks = {
		Vector3.new(-585, 0, -980),
		Vector3.new(-640, 0, -1035)
	},
	fuelTanks = {
		Vector3.new(-950, 0, -560),
		Vector3.new(-880, 0, -580),
		Vector3.new(-810, 0, -600)
	}
}

Layout.Substation = {
	center = Vector3.new(-250, 0, -215),
	size = Vector2.new(300, 270),
	gate = Vector3.new(-250, 0, -80)
}

Layout.Hydro = {
	damCenter = Vector3.new(-630, 0, 760),
	powerhouse = { center = Vector3.new(-500, 0, 760), size = Vector2.new(150, 100), height = 38 },
	intakePositions = { Vector3.new(-595, 0, 710), Vector3.new(-595, 0, 810) }
}

Layout.ResearchBuilding = { center = Vector3.new(295, 0, -530), size = Vector2.new(200, 150), height = 40 }

Layout.GarageBuilding = { center = Vector3.new(-245, 0, 525), size = Vector2.new(230, 150), height = 36 }

Layout.OfficeInterior = { center = Vector3.new(800, 0, 235) }

Layout.ZoneSigns = {
	{ position = Vector3.new(300, 0, 55), facing = Vector3.new(-1, 0, 0), title = "CENTRAL CITY", subtitle = "POWERED DISTRICT" },
	{ position = Vector3.new(-760, 0, -420), facing = Vector3.new(0, 0, 1), title = "POWER STATION", subtitle = "THERMAL GENERATION" },
	{ position = Vector3.new(-290, 0, -50), facing = Vector3.new(0, 0, 1), title = "SUBSTATION 07", subtitle = "DANGER HIGH VOLTAGE" },
	{ position = Vector3.new(55, 0, -455), facing = Vector3.new(0, 0, 1), title = "RESEARCH LAB", subtitle = "POWER SYSTEMS DIVISION" },
	{ position = Vector3.new(-245, 0, 390), facing = Vector3.new(0, 0, 1), title = "VEHICLE DEPOT", subtitle = "FLEET OPERATIONS" },
	{ position = Vector3.new(455, 0, -625), facing = Vector3.new(0, 0, 1), title = "AURORA WIND FARM", subtitle = "RENEWABLE ENERGY" },
	{ position = Vector3.new(810, 0, 540), facing = Vector3.new(0, 0, -1), title = "SOLARIS PV FARM", subtitle = "SOLAR GENERATION" },
	{ position = Vector3.new(-500, 0, 590), facing = Vector3.new(0, 0, 1), title = "BLUE RIVER HYDRO", subtitle = "HYDROELECTRIC DAM" }
}

function Layout.inRect(x, z, rect, margin)
	margin = margin or 0
	return x >= rect.minX - margin and x <= rect.maxX + margin and z >= rect.minZ - margin and z <= rect.maxZ + margin
end

function Layout.getPylonWorldPosition(position)
	return Vector3.new(position.X, position.Y + 92, position.Z)
end

return Layout
