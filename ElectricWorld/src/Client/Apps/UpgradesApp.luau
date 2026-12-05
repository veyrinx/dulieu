local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Theme = require(EW.Shared.Theme)
local Upgrades = require(EW.Gameplay.Upgrades)
local Util = require(EW.Shared.Util)
local UIBuilder = require(script.Parent.Parent.UIBuilder)
local Common = require(script.Parent.Common)

local UpgradesApp = {}

UpgradesApp.id = "upgrades"
UpgradesApp.label = "UPGRADES"
UpgradesApp.letter = "UP"
UpgradesApp.color = Theme.Colors.Purple
UpgradesApp.order = 6

local COLORS = Theme.Colors
local FONTS = Theme.Fonts

function UpgradesApp.render(parent, ctx)
	local profile = ctx.state("profile")
	local scroll = Common.scroll(parent)
	if not profile then
		Common.empty(scroll, "Connecting to upgrade network...", 0)
		return
	end

	local order = 0
	local function nextOrder()
		order += 1
		return order
	end

	local totalLevels = 0
	local totalMax = 0
	for _, track in ipairs(Upgrades.getAll()) do
		totalLevels += Upgrades.getLevel(profile, track.id)
		totalMax += track.maxLevel
	end

	local header = Common.card(scroll, nextOrder(), COLORS.Purple)
	local headerRow = Common.row(header, 0, 26)
	UIBuilder.label(headerRow, "PERSONAL UPGRADE CENTER", {
		size = UDim2.new(0.6, 0, 1, 0),
		textColor = COLORS.Text,
		textSize = 12,
		font = FONTS.Bold,
		zIndex = 3
	})
	UIBuilder.label(headerRow, Util.formatMoney(profile.cash), {
		size = UDim2.new(0.4, 0, 1, 0),
		position = UDim2.fromScale(0.6, 0),
		textColor = COLORS.Green,
		textSize = 16,
		font = FONTS.Black,
		alignX = Enum.TextXAlignment.Right,
		zIndex = 3
	})
	Common.text(header, "Permanent improvements for your field career.", 1, {
		color = COLORS.TextDim,
		textSize = 10,
		wrapped = true
	})
	Common.text(header, string.format("TOTAL UPGRADE LEVELS %d / %d", totalLevels, totalMax), 2, {
		color = COLORS.TextFaint,
		textSize = 9,
		font = FONTS.Mono
	})
	Common.progress(header, totalMax > 0 and totalLevels / totalMax or 0, COLORS.Purple, 3, 5)

	Common.section(scroll, "SKILL TRACKS", nextOrder(), "Permanent bonuses applied to your career")

	for _, track in ipairs(Upgrades.getAll()) do
		local level = Upgrades.getLevel(profile, track.id)
		local maxed = level >= track.maxLevel
		local cost = Upgrades.costFor(track.id, level)
		local card = Common.card(scroll, nextOrder(), maxed and COLORS.Green or track.color)
		local titleRow = Common.row(card, 0, 24)
		UIBuilder.panel(titleRow, {
			size = UDim2.fromOffset(4, 18),
			position = UDim2.fromOffset(0, 3),
			color = track.color,
			radius = 2,
			zIndex = 3
		})
		UIBuilder.label(titleRow, track.name, {
			size = UDim2.new(1, -126, 1, 0),
			position = UDim2.fromOffset(12, 0),
			textColor = COLORS.Text,
			textSize = 13,
			font = FONTS.Bold,
			zIndex = 3
		})
		UIBuilder.label(titleRow, string.format("LV %d / %d", level, track.maxLevel), {
			size = UDim2.fromOffset(114, 20),
			position = UDim2.new(1, -114, 0, 2),
			textColor = maxed and COLORS.Green or COLORS.Cyan,
			textSize = 10,
			font = FONTS.Black,
			alignX = Enum.TextXAlignment.Right,
			zIndex = 3
		})
		Common.text(card, track.description, 1, {
			color = COLORS.TextDim,
			textSize = 11,
			wrapped = true
		})
		Common.text(card, "CURRENT: " .. track.effectLabel(level), 2, {
			color = maxed and COLORS.Green or COLORS.Cyan,
			textSize = 10,
			font = FONTS.Mono
		})
		if not maxed then
			Common.text(card, "NEXT: " .. track.effectLabel(level + 1), 3, {
				color = COLORS.TextFaint,
				textSize = 10,
				font = FONTS.Mono
			})
		end
		Common.progress(card, level / track.maxLevel, maxed and COLORS.Green or track.color, 4, 5)
		local footer = Common.footer(card, 5)
		UIBuilder.label(footer, maxed and "MAX LEVEL" or Util.formatMoney(cost), {
			size = UDim2.fromOffset(140, 16),
			position = UDim2.fromOffset(0, 8),
			textColor = maxed and COLORS.Green or COLORS.Yellow,
			textSize = 13,
			font = FONTS.Black,
			zIndex = 3
		})
		UIBuilder.button(footer, maxed and "MAXED" or "UPGRADE", {
			size = UDim2.fromOffset(110, 28),
			position = UDim2.new(1, -110, 0, 2),
			color = maxed and COLORS.BgSoft or COLORS.Purple,
			textColor = maxed and COLORS.TextFaint or COLORS.White,
			strokeColor = maxed and COLORS.LineSoft or COLORS.Cyan,
			strokeTransparency = 0.45,
			textSize = 10,
			radius = 6
		}, function()
			if not maxed then
				ctx.send("PurchaseUpgrade", { trackId = track.id })
			end
		end)
	end
end

return UpgradesApp
