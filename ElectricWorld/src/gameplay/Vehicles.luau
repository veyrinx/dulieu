local Vehicles = {}

Vehicles.StarterId = "cadet"

Vehicles.Order = {
	"cadet",
	"ranger",
	"titan",
	"volt"
}

Vehicles.Definitions = {
	cadet = {
		id = "cadet",
		name = "Cadet Hover",
		className = "Utility",
		description = "Reliable company issue hover platform. Slow, stable and easy to handle.",
		price = 0,
		minLevel = 1,
		topSpeed = 54,
		turnSpeed = 1.55,
		hoverHeight = 3.4,
		color = Color3.fromRGB(88, 102, 116),
		accentColor = Color3.fromRGB(0, 210, 255)
	},
	ranger = {
		id = "ranger",
		name = "Grid Ranger",
		className = "Field",
		description = "Rugged field response hovercraft built for transmission corridor patrols.",
		price = 2400,
		minLevel = 2,
		topSpeed = 70,
		turnSpeed = 1.35,
		hoverHeight = 3.8,
		color = Color3.fromRGB(176, 96, 44),
		accentColor = Color3.fromRGB(255, 196, 45)
	},
	titan = {
		id = "titan",
		name = "Titan Utility",
		className = "Heavy",
		description = "Heavy lift utility platform with reinforced hover pads and a wide service deck.",
		price = 5200,
		minLevel = 3,
		topSpeed = 62,
		turnSpeed = 1.7,
		hoverHeight = 4.4,
		color = Color3.fromRGB(196, 164, 48),
		accentColor = Color3.fromRGB(255, 148, 52)
	},
	volt = {
		id = "volt",
		name = "Volt GT",
		className = "Sport",
		description = "High performance electric hover coupe. Fast, agile and unmistakable on the boulevard.",
		price = 6800,
		minLevel = 4,
		topSpeed = 96,
		turnSpeed = 1.12,
		hoverHeight = 3.2,
		color = Color3.fromRGB(22, 54, 94),
		accentColor = Color3.fromRGB(0, 132, 255)
	}
}

function Vehicles.get(vehicleId)
	return Vehicles.Definitions[vehicleId]
end

function Vehicles.getAll()
	local list = {}
	for _, vehicleId in ipairs(Vehicles.Order) do
		table.insert(list, Vehicles.Definitions[vehicleId])
	end
	return list
end

return Vehicles
