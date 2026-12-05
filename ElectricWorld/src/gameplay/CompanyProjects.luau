local CompanyProjects = {}

CompanyProjects.Order = {
	"substation_expansion",
	"renewable_initiative",
	"grid_modernization",
	"research_grant"
}

CompanyProjects.Definitions = {
	substation_expansion = {
		id = "substation_expansion",
		name = "Substation Expansion",
		description = "Fund a second transformer bay and additional switchgear at Substation 07.",
		required = 5000,
		minLevel = 1,
		rewardCash = 1200,
		rewardXp = 400,
		rewardReputation = 25
	},
	renewable_initiative = {
		id = "renewable_initiative",
		name = "Renewable Initiative",
		description = "Upgrade inverter firmware and turbine diagnostics across the renewable sites.",
		required = 8000,
		minLevel = 2,
		rewardCash = 2000,
		rewardXp = 650,
		rewardReputation = 35
	},
	grid_modernization = {
		id = "grid_modernization",
		name = "Grid Modernization",
		description = "Deploy automated frequency response controls and modernize the SCADA network.",
		required = 12000,
		minLevel = 3,
		rewardCash = 3200,
		rewardXp = 900,
		rewardReputation = 50
	},
	research_grant = {
		id = "research_grant",
		name = "Research Grant",
		description = "Sponsor the Power Systems Lab next generation storage research program.",
		required = 15000,
		minLevel = 4,
		rewardCash = 4200,
		rewardXp = 1200,
		rewardReputation = 70
	}
}

function CompanyProjects.get(projectId)
	return CompanyProjects.Definitions[projectId]
end

function CompanyProjects.getAll()
	local list = {}
	for _, projectId in ipairs(CompanyProjects.Order) do
		table.insert(list, CompanyProjects.Definitions[projectId])
	end
	return list
end

return CompanyProjects
