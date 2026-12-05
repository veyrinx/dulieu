local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Theme = require(EW.Shared.Theme)
local UIBuilder = require(script.Parent.Parent.UIBuilder)
local Common = require(script.Parent.Common)

local SettingsApp = {}

SettingsApp.id = "settings"
SettingsApp.label = "SYSTEM"
SettingsApp.letter = "SY"
SettingsApp.color = Theme.Colors.TextDim
SettingsApp.order = 8

local COLORS = Theme.Colors
local FONTS = Theme.Fonts

local function toggleRow(parent, label, key, value, order, ctx)
	local row = Common.row(parent, order, 30)
	UIBuilder.label(row, label, {
		size = UDim2.new(0.65, 0, 1, 0),
		textColor = COLORS.Text,
		textSize = 11,
		font = FONTS.Medium,
		zIndex = 3
	})
	UIBuilder.button(row, value and "ON" or "OFF", {
		size = UDim2.fromOffset(64, 24),
		position = UDim2.new(1, -64, 0, 3),
		color = value and COLORS.Green or COLORS.BgSoft,
		textColor = value and COLORS.Bg or COLORS.TextDim,
		strokeColor = value and COLORS.Green or COLORS.LineSoft,
		strokeTransparency = 0.5,
		textSize = 9,
		radius = 6
	}, function()
		ctx.send("SetSetting", { key = key, value = not value })
	end)
end

function SettingsApp.render(parent, ctx)
	local profile = ctx.state("profile")
	local scroll = Common.scroll(parent)
	if not profile then
		Common.empty(scroll, "Loading field operating system...", 0)
		return
	end

	local order = 0
	local function nextOrder()
		order += 1
		return order
	end

	local header = Common.card(scroll, nextOrder())
	Common.text(header, "FIELD OPERATING SYSTEM", 0, {
		color = COLORS.Cyan,
		textSize = 11,
		font = FONTS.Black
	})
	Common.text(header, "Electric World // Grid Operations Client", 1, {
		color = COLORS.TextDim,
		textSize = 10,
		font = FONTS.Mono
	})
	Common.text(header, "Build 1.0.0  |  Network online", 2, {
		color = COLORS.TextFaint,
		textSize = 9,
		font = FONTS.Mono
	})

	local settings = profile.settings or {}
	local preferences = Common.card(scroll, nextOrder())
	Common.text(preferences, "PREFERENCES", 0, {
		color = COLORS.Text,
		textSize = 10,
		font = FONTS.Black
	})
	toggleRow(preferences, "Mission notifications", "notifications", settings.notifications ~= false, 1, ctx)
	toggleRow(preferences, "Interface sound effects", "sfx", settings.sfx ~= false, 2, ctx)
	toggleRow(preferences, "Ambient music", "music", settings.music ~= false, 3, ctx)

	local language = Common.card(scroll, nextOrder())
	Common.text(language, "LANGUAGE", 0, {
		color = COLORS.Text,
		textSize = 10,
		font = FONTS.Black
	})
	local currentLanguage = settings.language or "auto"
	local languageRow = Common.row(language, 1, 30)
	local languageOptions = {
		{ label = "AUTOMATIC", value = "auto" },
		{ label = "ENGLISH", value = "en" },
		{ label = "TIẾNG VIỆT", value = "vi" }
	}
	local languageWidth = 1 / #languageOptions
	for index, option in ipairs(languageOptions) do
		local active = currentLanguage == option.value
		UIBuilder.button(languageRow, option.label, {
			size = UDim2.new(languageWidth, -6, 0, 26),
			position = UDim2.new((index - 1) * languageWidth, 2, 0, 2),
			color = active and COLORS.Blue or COLORS.BgSoft,
			textColor = active and COLORS.White or COLORS.TextDim,
			strokeColor = active and COLORS.Cyan or COLORS.LineSoft,
			strokeTransparency = active and 0.35 or 0.55,
			textSize = 9,
			radius = 6
		}, function()
			ctx.send("SetSetting", { key = "language", value = option.value })
		end)
	end
	Common.text(language, "Automatic uses your Roblox language setting.", 2, {
		color = COLORS.TextFaint,
		textSize = 9,
		font = FONTS.Mono
	})

	local giftcode = Common.card(scroll, nextOrder())
	Common.text(giftcode, "REDEEM GIFTCODE", 0, {
		color = COLORS.Text,
		textSize = 10,
		font = FONTS.Black
	})
	Common.text(giftcode, "Enter a code from Vieture Studio to claim rewards.", 1, {
		color = COLORS.TextFaint,
		textSize = 9,
		font = FONTS.Mono,
		wrapped = true,
		height = 16
	})
	local redeemRow = Common.row(giftcode, 2, 32)
	local codeBox = UIBuilder.textBox(redeemRow, "GIFTCODE", {
		name = "Giftcode",
		size = UDim2.new(1, -96, 0, 28),
		position = UDim2.fromOffset(0, 2),
		textSize = 10,
		zIndex = 3
	})
	UIBuilder.button(redeemRow, "REDEEM", {
		size = UDim2.fromOffset(88, 28),
		position = UDim2.new(1, -88, 0, 2),
		color = COLORS.Green,
		textColor = COLORS.Bg,
		strokeColor = COLORS.Green,
		strokeTransparency = 0.4,
		textSize = 9,
		radius = 6
	}, function()
		local code = string.gsub(codeBox.Text, "^%s+", "")
		code = string.gsub(code, "%s+$", "")
		if code ~= "" then
			ctx.send("RedeemGiftCode", { code = code })
			codeBox.Text = ""
		end
	end)

	local actions = Common.card(scroll, nextOrder())
	Common.text(actions, "SYSTEM ACTIONS", 0, {
		color = COLORS.Text,
		textSize = 10,
		font = FONTS.Black
	})
	local stateRow = Common.row(actions, 1, 32)
	UIBuilder.button(stateRow, "SYNC FIELD DATA", {
		size = UDim2.fromOffset(150, 28),
		position = UDim2.fromOffset(0, 2),
		color = COLORS.Blue,
		textColor = COLORS.White,
		strokeColor = COLORS.Cyan,
		strokeTransparency = 0.5,
		textSize = 10,
		radius = 6
	}, function()
		ctx.send("RequestState")
	end)
	UIBuilder.button(stateRow, "RESPAWN", {
		size = UDim2.fromOffset(110, 28),
		position = UDim2.new(1, -110, 0, 2),
		color = COLORS.BgSoft,
		textColor = COLORS.Yellow,
		strokeColor = COLORS.Yellow,
		strokeTransparency = 0.55,
		textSize = 10,
		radius = 6
	}, function()
		ctx.send("RequestRespawn")
	end)

	local controls = Common.card(scroll, nextOrder())
	Common.text(controls, "FIELD CONTROLS", 0, {
		color = COLORS.Text,
		textSize = 10,
		font = FONTS.Black
	})
	local controlLines = {
		"P - Open or close the field phone",
		"WASD - Move  |  Space - Jump",
		"E - Interact with equipment and stations",
		"Drive - Sit in a deployed vehicle seat"
	}
	for index, line in ipairs(controlLines) do
		Common.text(controls, line, index, {
			color = COLORS.TextDim,
			textSize = 10,
			height = 15
		})
	end

	local profileCard = Common.card(scroll, nextOrder())
	Common.text(profileCard, "OPERATOR RECORD", 0, {
		color = COLORS.Text,
		textSize = 10,
		font = FONTS.Black
	})
	Common.stat(profileCard, "LEVEL", tostring(profile.level or 1) .. " - " .. tostring(profile.title or "TRAINEE"), 1)
	Common.stat(profileCard, "REPUTATION", tostring(profile.reputation or 0), 2)
	Common.stat(profileCard, "MISSIONS COMPLETED", tostring((profile.stats and profile.stats.missions) or 0), 3)
	Common.stat(profileCard, "REPAIRS LOGGED", tostring((profile.stats and profile.stats.repairs) or 0), 4)
	Common.stat(profileCard, "TOWER INSPECTIONS", tostring((profile.stats and profile.stats.inspections) or 0), 5)
end

return SettingsApp
