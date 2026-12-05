local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Theme = require(EW.Shared.Theme)
local Vehicles = require(EW.Gameplay.Vehicles)
local Util = require(EW.Shared.Util)
local UIBuilder = require(script.Parent.Parent.UIBuilder)
local Common = require(script.Parent.Common)

local VehiclesApp = {}

VehiclesApp.id = "vehicles"
VehiclesApp.label = "FLEET"
VehiclesApp.letter = "FL"
VehiclesApp.color = Theme.Colors.Yellow
VehiclesApp.order = 5

local COLORS = Theme.Colors
local FONTS = Theme.Fonts

local function ownedSet(profile)
	return (profile and profile.vehicles and profile.vehicles.owned) or {}
end

function VehiclesApp.render(parent, ctx)
	local profile = ctx.state("profile")
	local fleet = ctx.state("vehicles")
	local scroll = Common.scroll(parent)
	if not profile or not fleet then
		Common.empty(scroll, "Syncing fleet telemetry...", 0)
		ctx.send("RequestState")
		return
	end

	local order = 0
	local function nextOrder()
		order += 1
		return order
	end

	local owned = ownedSet(profile)
	local activeId = profile.vehicles and profile.vehicles.active
	local activeSpec = Vehicles.get(activeId)
	local header = Common.card(scroll, nextOrder())
	local titleRow = Common.row(header, 0, 26)
	UIBuilder.label(titleRow, "FLEET DEPOT", {
		size = UDim2.new(0.6, 0, 1, 0),
		textColor = COLORS.Yellow,
		textSize = 12,
		font = FONTS.Black,
		zIndex = 3
	})
	UIBuilder.label(titleRow, activeSpec and activeSpec.name or "NO ACTIVE VEHICLE", {
		size = UDim2.new(0.4, 0, 1, 0),
		position = UDim2.fromScale(0.6, 0),
		textColor = COLORS.Text,
		textSize = 11,
		font = FONTS.Bold,
		alignX = Enum.TextXAlignment.Right,
		zIndex = 3
	})
	local statusText = fleet.spawned and "DEPLOYED IN FIELD" or (fleet.atDepot and "READY AT DEPOT" or "DEPLOY FROM FLEET DEPOT")
	Common.text(header, statusText, 1, {
		color = fleet.spawned and COLORS.Green or (fleet.atDepot and COLORS.Cyan or COLORS.TextFaint),
		textSize = 9,
		font = FONTS.Bold
	})
	Common.text(header, "Vehicle deployment is only available while standing inside the Fleet Depot service yard.", 2, {
		color = COLORS.TextDim,
		textSize = 10,
		wrapped = true
	})
	local headerFooter = Common.footer(header, 3)
	if fleet.spawned then
		UIBuilder.button(headerFooter, "RECALL VEHICLE", {
			size = UDim2.fromOffset(130, 28),
			position = UDim2.new(1, -130, 0, 2),
			color = COLORS.BgSoft,
			textColor = COLORS.Yellow,
			strokeColor = COLORS.Yellow,
			strokeTransparency = 0.5,
			textSize = 10,
			radius = 6
		}, function()
			ctx.send("RecallVehicle")
		end)
	else
		local canSpawn = fleet.atDepot
		UIBuilder.button(headerFooter, canSpawn and "DEPLOY ACTIVE" or "TRAVEL TO DEPOT", {
			size = UDim2.fromOffset(140, 28),
			position = UDim2.new(1, -140, 0, 2),
			color = canSpawn and COLORS.Blue or COLORS.BgSoft,
			textColor = canSpawn and COLORS.White or COLORS.TextFaint,
			strokeColor = canSpawn and COLORS.Cyan or COLORS.LineSoft,
			strokeTransparency = 0.5,
			textSize = 10,
			radius = 6
		}, canSpawn and function()
			ctx.send("SpawnVehicle")
		end or nil)
	end

	Common.section(scroll, "OWNED VEHICLES", nextOrder(), "Select the active hover platform")
	for _, spec in ipairs(Vehicles.getAll()) do
		if owned[spec.id] then
			local isActive = activeId == spec.id
			local card = Common.card(scroll, nextOrder(), isActive and spec.accentColor or nil)
			local titleRow = Common.row(card, 0, 24)
			local accent = UIBuilder.panel(titleRow, {
				size = UDim2.fromOffset(4, 18),
				position = UDim2.fromOffset(0, 3),
				color = spec.accentColor,
				radius = 2,
				zIndex = 3
			})
			UIBuilder.label(titleRow, spec.name, {
				size = UDim2.new(1, -100, 1, 0),
				position = UDim2.fromOffset(12, 0),
				textColor = COLORS.Text,
				textSize = 13,
				font = FONTS.Bold,
				zIndex = 3
			})
			UIBuilder.label(titleRow, spec.className:upper(), {
				size = UDim2.fromOffset(84, 20),
				position = UDim2.new(1, -84, 0, 2),
				textColor = spec.accentColor,
				textSize = 9,
				font = FONTS.Bold,
				alignX = Enum.TextXAlignment.Right,
				zIndex = 3
			})
			Common.text(card, spec.description, 1, {
				color = COLORS.TextDim,
				textSize = 10,
				wrapped = true
			})
			local statsRow = Common.row(card, 2, 18)
			UIBuilder.label(statsRow, string.format("TOP SPEED %d  |  TURN %.2f", spec.topSpeed, spec.turnSpeed), {
				size = UDim2.new(1, 0, 1, 0),
				textColor = COLORS.TextFaint,
				textSize = 9,
				font = FONTS.Mono,
				zIndex = 3
			})
			local footer = Common.footer(card, 3)
			if isActive then
				Common.badge(card, "ACTIVE VEHICLE", COLORS.Green, 4)
				UIBuilder.label(footer, fleet.spawned and "CURRENTLY DEPLOYED" or "READY TO DEPLOY", {
					size = UDim2.new(1, 0, 1, 0),
					textColor = fleet.spawned and COLORS.Green or COLORS.TextFaint,
					textSize = 9,
					font = FONTS.Bold,
					zIndex = 3
				})
			else
				UIBuilder.button(footer, "SET ACTIVE", {
					size = UDim2.fromOffset(110, 28),
					position = UDim2.new(1, -110, 0, 2),
					color = COLORS.Blue,
					textColor = COLORS.White,
					strokeColor = COLORS.Cyan,
					strokeTransparency = 0.5,
					textSize = 10,
					radius = 6
				}, function()
					ctx.send("SetActiveVehicle", { vehicleId = spec.id })
				end)
			end
		end
	end

	Common.section(scroll, "FLEET CATALOG", nextOrder(), "Unlock additional vehicles")
	for _, spec in ipairs(Vehicles.getAll()) do
		if not owned[spec.id] then
			local unlocked = (profile.level or 1) >= spec.minLevel
			local card = Common.card(scroll, nextOrder())
			local titleRow = Common.row(card, 0, 24)
			UIBuilder.label(titleRow, spec.name, {
				size = UDim2.new(1, -100, 1, 0),
				position = UDim2.fromOffset(0, 0),
				textColor = COLORS.Text,
				textSize = 13,
				font = FONTS.Bold,
				zIndex = 3
			})
			UIBuilder.label(titleRow, Util.formatMoney(spec.price), {
				size = UDim2.fromOffset(92, 22),
				position = UDim2.new(1, -92, 0, 1),
				textColor = COLORS.Green,
				textSize = 13,
				font = FONTS.Black,
				alignX = Enum.TextXAlignment.Right,
				zIndex = 3
			})
			Common.text(card, spec.description, 1, {
				color = COLORS.TextDim,
				textSize = 10,
				wrapped = true
			})
			local meta = Common.row(card, 2, 16)
			UIBuilder.label(meta, string.format("TOP SPEED %d  |  CLASS %s", spec.topSpeed, spec.className:upper()), {
				size = UDim2.new(1, 0, 1, 0),
				textColor = COLORS.TextFaint,
				textSize = 9,
				font = FONTS.Mono,
				zIndex = 3
			})
			local footer = Common.footer(card, 3)
			local canBuy = unlocked and profile.cash >= spec.price
			UIBuilder.button(footer, not unlocked and ("LEVEL " .. tostring(spec.minLevel)) or "PURCHASE", {
				size = UDim2.fromOffset(120, 28),
				position = UDim2.new(1, -120, 0, 2),
				color = canBuy and COLORS.Blue or COLORS.BgSoft,
				textColor = canBuy and COLORS.White or COLORS.TextFaint,
				strokeColor = canBuy and COLORS.Cyan or COLORS.LineSoft,
				strokeTransparency = 0.5,
				textSize = 10,
				radius = 6
			}, canBuy and function()
				ctx.send("BuyVehicle", { vehicleId = spec.id })
			end or nil)
		end
	end
end

return VehiclesApp
