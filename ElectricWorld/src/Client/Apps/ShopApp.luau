local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Theme = require(EW.Shared.Theme)
local Shop = require(EW.Gameplay.Shop)
local Util = require(EW.Shared.Util)
local Locale = require(EW.Shared.Locale)
local UIBuilder = require(script.Parent.Parent.UIBuilder)
local Common = require(script.Parent.Common)

local ShopApp = {}

ShopApp.id = "shop"
ShopApp.label = "SUPPLY"
ShopApp.letter = "SP"
ShopApp.color = Theme.Colors.Green
ShopApp.order = 4

local COLORS = Theme.Colors
local FONTS = Theme.Fonts

local function ownedCount(profile, itemId)
	return (profile.inventory and profile.inventory[itemId]) or 0
end

function ShopApp.render(parent, ctx)
	local profile = ctx.state("profile")
	local scroll = Common.scroll(parent)
	if not profile then
		Common.empty(scroll, "Connecting to supply network...", 0)
		return
	end

	local order = 0
	local function nextOrder()
		order += 1
		return order
	end

	local wallet = Common.card(scroll, nextOrder())
	local walletRow = Common.row(wallet, 0, 26)
	UIBuilder.label(walletRow, "AUTHORIZED FIELD SUPPLIES", {
		size = UDim2.new(0.62, 0, 1, 0),
		textColor = COLORS.Text,
		textSize = 12,
		font = FONTS.Bold,
		zIndex = 3
	})
	UIBuilder.label(walletRow, Util.formatMoney(profile.cash), {
		size = UDim2.new(0.38, 0, 1, 0),
		position = UDim2.fromScale(0.62, 0),
		textColor = COLORS.Green,
		textSize = 16,
		font = FONTS.Black,
		alignX = Enum.TextXAlignment.Right,
		zIndex = 3
	})
	Common.text(wallet, "Purchased equipment is delivered instantly to your field inventory.", 1, {
		color = COLORS.TextDim,
		textSize = 10,
		wrapped = true
	})

	for _, item in ipairs(Shop.getAll()) do
		local count = ownedCount(profile, item.id)
		local equippedOnly = item.kind ~= "consumable"
		local unlocked = (profile.level or 1) >= item.minLevel
		local card = Common.card(scroll, nextOrder())
		local titleRow = Common.row(card, 0, 24)
		local accent = UIBuilder.panel(titleRow, {
			size = UDim2.fromOffset(4, 18),
			position = UDim2.fromOffset(0, 3),
			color = item.color,
			radius = 2,
			zIndex = 3
		})
		UIBuilder.label(titleRow, item.name, {
			size = UDim2.new(1, -100, 1, 0),
			position = UDim2.fromOffset(12, 0),
			textColor = COLORS.Text,
			textSize = 13,
			font = FONTS.Bold,
			zIndex = 3
		})
		UIBuilder.label(titleRow, string.upper(item.category), {
			size = UDim2.fromOffset(84, 20),
			position = UDim2.new(1, -84, 0, 2),
			textColor = COLORS.TextFaint,
			textSize = 9,
			font = FONTS.Bold,
			alignX = Enum.TextXAlignment.Right,
			zIndex = 3
		})
		Common.text(card, item.description, 1, {
			color = COLORS.TextDim,
			textSize = 11,
			wrapped = true
		})
		local footer = Common.footer(card, 2)
		local priceLabel = UIBuilder.label(footer, Util.formatMoney(item.price), {
			size = UDim2.new(0, 90, 1, 0),
			textColor = COLORS.Green,
			textSize = 14,
			font = FONTS.Black,
			zIndex = 3
		})
		local ownedLabel = UIBuilder.label(footer, count > 0 and ("OWNED x" .. tostring(count)) or ("LEVEL " .. tostring(item.minLevel)), {
			size = UDim2.fromOffset(100, 16),
			position = UDim2.fromOffset(95, 8),
			textColor = count > 0 and COLORS.Cyan or COLORS.TextFaint,
			textSize = 9,
			font = FONTS.Bold,
			zIndex = 3
		})
		local canBuy = unlocked and (count == 0 or item.kind == "consumable")
		local canUse = item.kind == "consumable" and count > 0
		local buttonText = "BUY"
		local buttonColor = COLORS.Blue
		if count > 0 and not canUse then
			buttonText = "OWNED"
			buttonColor = COLORS.BgSoft
		elseif count > 0 and canUse then
			buttonText = "USE"
			buttonColor = COLORS.Green
		end
		local button = UIBuilder.button(footer, buttonText, {
			size = UDim2.fromOffset(96, 28),
			position = UDim2.new(1, -96, 0, 2),
			color = buttonColor,
			textColor = buttonText == "OWNED" and COLORS.TextDim or COLORS.White,
			strokeColor = buttonText == "USE" and COLORS.Green or COLORS.Cyan,
			strokeTransparency = 0.5,
			textSize = 10,
			radius = 6
		}, function()
			if canUse then
				ctx.send("UseItem", { itemId = item.id })
			elseif canBuy then
				ctx.send("BuyItem", { itemId = item.id })
			end
		end)
		if not unlocked then
			button.Text = Locale.tr("LEVEL " .. tostring(item.minLevel))
			button.TextColor3 = COLORS.TextFaint
		end
	end
end

return ShopApp
