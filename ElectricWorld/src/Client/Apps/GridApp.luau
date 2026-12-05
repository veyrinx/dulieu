local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Theme = require(EW.Shared.Theme)
local UIBuilder = require(script.Parent.Parent.UIBuilder)
local Common = require(script.Parent.Common)

local GridApp = {}

GridApp.id = "grid"
GridApp.label = "GRID"
GridApp.letter = "GR"
GridApp.color = Theme.Colors.Cyan
GridApp.order = 7

local COLORS = Theme.Colors
local FONTS = Theme.Fonts

local STABILITY_COLORS = {
	STABLE = COLORS.Green,
	STRAINED = COLORS.Yellow,
	CRITICAL = COLORS.Red
}

function GridApp.render(parent, ctx)
	local grid = ctx.state("grid")
	local scroll = Common.scroll(parent)
	if not grid then
		Common.empty(scroll, "Awaiting grid control telemetry...", 0)
		ctx.send("RequestState")
		return
	end

	local order = 0
	local function nextOrder()
		order += 1
		return order
	end

	local stabilityColor = STABILITY_COLORS[grid.stability] or COLORS.Cyan
	local header = Common.card(scroll, nextOrder(), stabilityColor)
	local topRow = Common.row(header, 0, 40)
	UIBuilder.label(topRow, string.format("%.2f", grid.frequency or 50), {
		size = UDim2.fromOffset(150, 40),
		textColor = stabilityColor,
		textSize = 32,
		font = FONTS.Black,
		zIndex = 3
	})
	UIBuilder.label(topRow, "HZ", {
		size = UDim2.fromOffset(40, 40),
		position = UDim2.fromOffset(136, 4),
		textColor = COLORS.TextDim,
		textSize = 12,
		font = FONTS.Bold,
		zIndex = 3
	})
	UIBuilder.label(topRow, grid.stability or "STABLE", {
		size = UDim2.fromOffset(130, 24),
		position = UDim2.new(1, -130, 0, 8),
		textColor = stabilityColor,
		textSize = 13,
		font = FONTS.Black,
		alignX = Enum.TextXAlignment.Right,
		zIndex = 3
	})
	Common.text(header, string.format("DEMAND %d MW  |  GENERATION %.1f MW  |  DELIVERED %.1f MW", math.floor(grid.demand or 0), grid.generation or 0, grid.delivered or 0), 1, {
		color = COLORS.TextDim,
		textSize = 9,
		font = FONTS.Mono
	})
	local reserveColor = (grid.reserve or 0) < 0 and COLORS.Red or COLORS.Green
	Common.stat(header, "SPINNING RESERVE", string.format("%+.1f MW", grid.reserve or 0), 2, reserveColor)
	local reserveAlpha = math.clamp(0.5 + (grid.reserve or 0) / 400, 0, 1)
	Common.progress(header, reserveAlpha, reserveColor, 3, 6)
	Common.text(header, string.format("WIND FACTOR %d%%  |  SOLAR FACTOR %d%%", math.floor((grid.windFactor or 0) * 100), math.floor((grid.solarFactor or 0) * 100)), 4, {
		color = COLORS.TextFaint,
		textSize = 9,
		font = FONTS.Mono
	})

	Common.section(scroll, "GENERATION PLANTS", nextOrder(), "Live unit output and online status")
	for _, plant in ipairs(grid.plants or {}) do
		local card = Common.card(scroll, nextOrder())
		local titleRow = Common.row(card, 0, 22)
		local plantColor = plant.color or COLORS.Cyan
		UIBuilder.label(titleRow, plant.name, {
			size = UDim2.new(1, -110, 1, 0),
			textColor = COLORS.Text,
			textSize = 12,
			font = FONTS.Bold,
			zIndex = 3
		})
		UIBuilder.label(titleRow, string.format("%.1f MW", plant.output or 0), {
			size = UDim2.fromOffset(104, 22),
			position = UDim2.new(1, -104, 0, 0),
			textColor = plantColor,
			textSize = 12,
			font = FONTS.Black,
			alignX = Enum.TextXAlignment.Right,
			zIndex = 3
		})
		local onlineCount = 0
		local totalCapacity = 0
		local unitText = {}
		for _, unit in ipairs(plant.units or {}) do
			if unit.online then
				onlineCount += 1
			end
			totalCapacity += unit.capacity or 0
			table.insert(unitText, string.format("%s %s", unit.label, unit.online and "ON" or "OFF"))
		end
		local units = plant.units or {}
		Common.text(card, string.format("%d/%d UNITS ONLINE  |  FACTOR %d%%  |  CAPACITY %.0f MW", onlineCount, #units, math.floor((plant.factor or 0) * 100), totalCapacity), 1, {
			color = COLORS.TextDim,
			textSize = 9,
			font = FONTS.Mono
		})
		Common.progress(card, totalCapacity > 0 and (plant.output or 0) / totalCapacity or 0, plantColor, 2, 5)
		Common.text(card, table.concat(unitText, "   "), 3, {
			color = COLORS.TextFaint,
			textSize = 9,
			font = FONTS.Mono,
			wrapped = true
		})
	end

	Common.section(scroll, "TRANSMISSION STATUS", nextOrder(), "Substation transformer health")
	local faultCard = Common.card(scroll, nextOrder())
	for index, fault in ipairs(grid.faults or {}) do
		local row = Common.row(faultCard, index, 24)
		UIBuilder.label(row, "TRANSFORMER " .. fault.id, {
			size = UDim2.new(0.55, 0, 1, 0),
			textColor = COLORS.Text,
			textSize = 11,
			font = FONTS.Bold,
			zIndex = 3
		})
		UIBuilder.label(row, fault.repaired and "ONLINE" or "FAULTED", {
			size = UDim2.new(0.45, 0, 1, 0),
			position = UDim2.fromScale(0.55, 0),
			textColor = fault.repaired and COLORS.Green or COLORS.Red,
			textSize = 10,
			font = FONTS.Black,
			alignX = Enum.TextXAlignment.Right,
			zIndex = 3
		})
	end
	Common.text(faultCard, "Dispatch a line technician to repair faulted transformers at Substation 07.", #(grid.faults or {}) + 1, {
		color = COLORS.TextDim,
		textSize = 10,
		wrapped = true
	})
end

return GridApp
