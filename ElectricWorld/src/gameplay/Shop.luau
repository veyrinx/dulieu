local Shop = {}

Shop.Order = {
	"repair_kit",
	"coffee",
	"hard_hat",
	"insulated_gloves",
	"research_notebook",
	"diagnostic_scanner"
}

Shop.Items = {
	repair_kit = {
		id = "repair_kit",
		name = "Transformer Repair Kit",
		category = "Consumable",
		description = "Field kit that repairs the closest faulted substation transformer from anywhere on the map.",
		price = 150,
		minLevel = 1,
		kind = "consumable",
		color = Color3.fromRGB(255, 120, 64)
	},
	coffee = {
		id = "coffee",
		name = "Volt Coffee",
		category = "Consumable",
		description = "High caffeine ration. Instantly grants 60 experience.",
		price = 90,
		minLevel = 1,
		kind = "consumable",
		color = Color3.fromRGB(196, 132, 78)
	},
	hard_hat = {
		id = "hard_hat",
		name = "Company Hard Hat",
		category = "Uniform",
		description = "Standard issue Electric World safety helmet. A mark of a certified technician.",
		price = 250,
		minLevel = 1,
		kind = "cosmetic",
		color = Color3.fromRGB(255, 196, 45)
	},
	insulated_gloves = {
		id = "insulated_gloves",
		name = "Insulated Gloves",
		category = "Equipment",
		description = "Class 4 insulated gloves. Increases all job salary payments by 6%.",
		price = 450,
		minLevel = 1,
		kind = "tool",
		color = Color3.fromRGB(255, 148, 52)
	},
	research_notebook = {
		id = "research_notebook",
		name = "Research Notebook",
		category = "Equipment",
		description = "Encrypted field notes. Increases mission experience rewards by 8%.",
		price = 600,
		minLevel = 2,
		kind = "tool",
		color = Color3.fromRGB(150, 120, 255)
	},
	diagnostic_scanner = {
		id = "diagnostic_scanner",
		name = "Diagnostic Scanner",
		category = "Equipment",
		description = "Portable grid analyzer. Increases mission cash rewards by 10%.",
		price = 900,
		minLevel = 3,
		kind = "tool",
		color = Color3.fromRGB(0, 210, 255)
	}
}

function Shop.get(itemId)
	return Shop.Items[itemId]
end

function Shop.getAll()
	local list = {}
	for _, itemId in ipairs(Shop.Order) do
		table.insert(list, Shop.Items[itemId])
	end
	return list
end

return Shop
