local Missions = {}

Missions.Order = {
	"transformer_triage",
	"line_patrol",
	"thermal_startup",
	"fleet_sweep",
	"wind_service",
	"solar_calibration",
	"grid_analysis",
	"hydro_inspection",
	"transformer_overhaul",
	"research_uplink",
	"renewable_sweep",
	"emergency_response",
	"night_dispatch"
}

Missions.Definitions = {
	transformer_triage = {
		id = "transformer_triage",
		title = "Transformer Triage",
		brief = "Restore substation transformer capacity",
		description = "Substation 07 has a faulted transformer. Travel to the substation and repair the unit before the evening load peak.",
		job = "line_technician",
		minLevel = 1,
		cash = 220,
		xp = 120,
		reputation = 4,
		steps = {
			{ action = "RepairTransformer", count = 1, label = "Repair a substation transformer" }
		}
	},
	line_patrol = {
		id = "line_patrol",
		title = "Transmission Line Patrol",
		brief = "Inspect three transmission towers",
		description = "Walk the transmission corridor and inspect three towers along the main line. Report any damaged insulators or conductors.",
		job = "line_technician",
		minLevel = 1,
		cash = 260,
		xp = 140,
		reputation = 5,
		steps = {
			{ action = "InspectPylon", unique = true, count = 3, label = "Inspect transmission towers" }
		}
	},
	thermal_startup = {
		id = "thermal_startup",
		title = "Thermal Startup",
		brief = "Bring two thermal generating units online",
		description = "Grid demand is climbing. Start two thermal generator units at the power station and confirm stable output.",
		job = "plant_operator",
		minLevel = 1,
		cash = 240,
		xp = 140,
		reputation = 5,
		steps = {
			{ action = "ToggleUnit", plant = "thermal", count = 2, label = "Toggle thermal generator units" }
		}
	},
	fleet_sweep = {
		id = "fleet_sweep",
		title = "Depot Safety Sweep",
		brief = "Inspect two field assets for the depot",
		description = "The fleet office needs a safety sweep of field equipment. Inspect two transmission assets and log the results.",
		job = "maintenance_technician",
		minLevel = 1,
		cash = 200,
		xp = 110,
		reputation = 4,
		steps = {
			{ action = "InspectPylon", unique = true, count = 2, label = "Inspect field equipment" }
		}
	},
	wind_service = {
		id = "wind_service",
		title = "Wind Turbine Service",
		brief = "Service two turbines at Aurora Wind Farm",
		description = "Two turbines are running below rated output. Travel to Aurora Wind Farm and complete service checks on two units.",
		job = "renewable_technician",
		minLevel = 2,
		cash = 300,
		xp = 170,
		reputation = 6,
		steps = {
			{ action = "ServiceTurbine", plant = "wind", count = 2, label = "Service wind turbines" }
		}
	},
	solar_calibration = {
		id = "solar_calibration",
		title = "Solar Inverter Calibration",
		brief = "Calibrate three solar inverters",
		description = "Inverter efficiency is drifting at Solaris PV Farm. Calibrate three inverter cabinets during daylight hours.",
		job = "renewable_technician",
		minLevel = 2,
		cash = 280,
		xp = 160,
		reputation = 6,
		steps = {
			{ action = "CalibrateInverter", plant = "solar", count = 3, label = "Calibrate solar inverters" }
		}
	},
	grid_analysis = {
		id = "grid_analysis",
		title = "Grid Stability Analysis",
		brief = "Inspect four towers for the engineering team",
		description = "The engineering team needs fresh inspection data from four towers before approving the new dispatch schedule.",
		job = "engineer",
		minLevel = 3,
		cash = 420,
		xp = 260,
		reputation = 10,
		steps = {
			{ action = "InspectPylon", unique = true, count = 4, label = "Inspect towers for analysis" }
		}
	},
	hydro_inspection = {
		id = "hydro_inspection",
		title = "Hydro Unit Inspection",
		brief = "Inspect both hydro turbine units",
		description = "Blue River Hydro reports vibration on the generating units. Inspect both turbines and confirm they are safe to operate.",
		job = "renewable_technician",
		minLevel = 3,
		cash = 340,
		xp = 200,
		reputation = 8,
		steps = {
			{ action = "ServiceTurbine", plant = "hydro", count = 2, label = "Inspect hydro units" }
		}
	},
	transformer_overhaul = {
		id = "transformer_overhaul",
		title = "Transformer Overhaul",
		brief = "Repair two transformers",
		description = "Aging transformer hardware is causing grid instability. Complete two repair operations at substations.",
		job = "engineer",
		minLevel = 4,
		cash = 480,
		xp = 300,
		reputation = 12,
		steps = {
			{ action = "RepairTransformer", count = 2, label = "Repair transformers" }
		}
	},
	research_uplink = {
		id = "research_uplink",
		title = "Research Uplink",
		brief = "Run three grid simulation sessions",
		description = "Run three simulation sessions at the research terminal and upload the results to the engineering team.",
		job = "researcher",
		minLevel = 4,
		cash = 500,
		xp = 320,
		reputation = 12,
		steps = {
			{ action = "ResearchTerminal", count = 3, label = "Run research simulations" }
		}
	},
	renewable_sweep = {
		id = "renewable_sweep",
		title = "Renewable Asset Sweep",
		brief = "Calibrate inverters and service a turbine",
		description = "Perform a combined renewable asset sweep: calibrate two solar inverters and service one wind turbine.",
		job = "renewable_technician",
		minLevel = 3,
		cash = 460,
		xp = 280,
		reputation = 10,
		steps = {
			{ action = "CalibrateInverter", plant = "solar", count = 2, label = "Calibrate solar inverters" },
			{ action = "ServiceTurbine", plant = "wind", count = 1, label = "Service a wind turbine" }
		}
	},
	emergency_response = {
		id = "emergency_response",
		title = "Emergency Response",
		brief = "Repair a transformer and inspect two towers",
		description = "A storm has damaged the transmission corridor. Repair a transformer and inspect two towers immediately.",
		job = "line_technician",
		minLevel = 4,
		cash = 620,
		xp = 360,
		reputation = 14,
		steps = {
			{ action = "RepairTransformer", count = 1, label = "Repair the damaged transformer" },
			{ action = "InspectPylon", unique = true, count = 2, label = "Inspect storm damaged towers" }
		}
	},
	night_dispatch = {
		id = "night_dispatch",
		title = "Night Dispatch",
		brief = "Cycle three thermal units for the night load",
		description = "Night demand is unusually high. Cycle three thermal generator units and hold the grid at fifty hertz.",
		job = "plant_operator",
		minLevel = 5,
		cash = 700,
		xp = 420,
		reputation = 16,
		steps = {
			{ action = "ToggleUnit", plant = "thermal", count = 3, label = "Cycle thermal generator units" }
		}
	}
}

function Missions.get(missionId)
	return Missions.Definitions[missionId]
end

function Missions.getAll()
	local list = {}
	for _, missionId in ipairs(Missions.Order) do
		table.insert(list, Missions.Definitions[missionId])
	end
	return list
end

function Missions.payloadMatches(step, payload)
	payload = payload or {}
	if step.plant and string.lower(tostring(payload.plant or "")) ~= string.lower(step.plant) then
		return false
	end
	if step.id and tostring(payload.id or "") ~= tostring(step.id) then
		return false
	end
	if step.unit and tonumber(payload.unit or 0) ~= tonumber(step.unit) then
		return false
	end
	return true
end

return Missions
