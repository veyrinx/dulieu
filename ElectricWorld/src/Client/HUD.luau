local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Theme = require(EW.Shared.Theme)
local Util = require(EW.Shared.Util)
local Locale = require(EW.Shared.Locale)
local UIBuilder = require(script.Parent.UIBuilder)
local ClientState = require(script.Parent.ClientState)

local HUD = {}

local COLORS = Theme.Colors
local FONTS = Theme.Fonts

local STABILITY_COLORS = {
	STABLE = COLORS.Green,
	STRAINED = COLORS.Yellow,
	CRITICAL = COLORS.Red
}

function HUD.create(screenGui, callbacks)
	local api = {}
	local root = UIBuilder.panel(screenGui, {
		name = "HUD",
		size = UDim2.fromScale(1, 1),
		color = COLORS.Bg,
		transparency = 1,
		radius = 0,
		zIndex = 5
	})

	local profileCard = UIBuilder.panel(root, {
		size = UDim2.fromOffset(330, 116),
		position = UDim2.fromOffset(18, 18),
		color = COLORS.Panel,
		radius = 14,
		strokeColor = COLORS.Line,
		strokeTransparency = 0.35,
		zIndex = 10
	})
	UIBuilder.panel(profileCard, {
		size = UDim2.new(1, 0, 0, 3),
		color = COLORS.Cyan,
		radius = 2,
		zIndex = 11
	})
	local levelTile = UIBuilder.panel(profileCard, {
		size = UDim2.fromOffset(52, 52),
		position = UDim2.fromOffset(14, 16),
		color = COLORS.BgSoft,
		radius = 10,
		strokeColor = COLORS.Cyan,
		strokeTransparency = 0.55,
		zIndex = 11
	})
	local levelLabel = UIBuilder.label(levelTile, "1", {
		size = UDim2.fromScale(1, 1),
		textColor = COLORS.Cyan,
		textSize = 22,
		font = FONTS.Black,
		alignX = Enum.TextXAlignment.Center
	})
	local nameLabel = UIBuilder.label(profileCard, "TECHNICIAN", {
		size = UDim2.new(1, -86, 0, 20),
		position = UDim2.fromOffset(78, 16),
		textColor = COLORS.Text,
		textSize = 16,
		font = FONTS.Bold,
		zIndex = 11
	})
	local jobLabel = UIBuilder.label(profileCard, "UNEMPLOYED", {
		size = UDim2.new(1, -86, 0, 16),
		position = UDim2.fromOffset(78, 37),
		textColor = COLORS.TextDim,
		textSize = 11,
		font = FONTS.Medium,
		zIndex = 11
	})
	local cashLabel = UIBuilder.label(profileCard, "$0", {
		size = UDim2.new(0, 140, 0, 24),
		position = UDim2.new(1, -154, 0, 14),
		textColor = COLORS.Green,
		textSize = 20,
		font = FONTS.Black,
		alignX = Enum.TextXAlignment.Right,
		zIndex = 11
	})
	local repLabel = UIBuilder.label(profileCard, "0 REP", {
		size = UDim2.new(0, 140, 0, 14),
		position = UDim2.new(1, -154, 0, 38),
		textColor = COLORS.TextDim,
		textSize = 10,
		font = FONTS.Bold,
		alignX = Enum.TextXAlignment.Right,
		zIndex = 11
	})
	local xpBar = UIBuilder.progressBar(profileCard, {
		size = UDim2.new(1, -28, 0, 7),
		color = COLORS.Cyan,
		layoutOrder = 0
	})
	xpBar.track.Position = UDim2.fromOffset(14, 78)
	xpBar.track.Size = UDim2.new(1, -28, 0, 7)
	xpBar.track.ZIndex = 11
	xpBar.fill.ZIndex = 12
	local xpLabel = UIBuilder.label(profileCard, "0 / 100 XP", {
		size = UDim2.new(1, -28, 0, 14),
		position = UDim2.fromOffset(14, 90),
		textColor = COLORS.TextFaint,
		textSize = 10,
		font = FONTS.Medium,
		zIndex = 11
	})
	local companyTag = UIBuilder.chip(profileCard, "NO COMPANY", COLORS.TextDim, {
		size = UDim2.fromOffset(0, 20),
		position = UDim2.new(1, -14, 0, 86),
		anchor = Vector2.new(1, 0),
		textSize = 9,
		zIndex = 12
	})
	companyTag.AnchorPoint = Vector2.new(1, 0)
	companyTag.Position = UDim2.new(1, -14, 0, 88)

	local gridCard = UIBuilder.panel(root, {
		size = UDim2.fromOffset(230, 92),
		position = UDim2.new(1, -18, 0, 18),
		anchor = Vector2.new(1, 0),
		color = COLORS.Panel,
		radius = 12,
		strokeColor = COLORS.Line,
		strokeTransparency = 0.35,
		zIndex = 10
	})
	local freqLabel = UIBuilder.label(gridCard, "50.00 HZ", {
		size = UDim2.new(0, 130, 0, 28),
		position = UDim2.fromOffset(14, 10),
		textColor = COLORS.Cyan,
		textSize = 22,
		font = FONTS.Black,
		zIndex = 11
	})
	local stabilityLabel = UIBuilder.label(gridCard, "STABLE", {
		size = UDim2.fromOffset(0, 22),
		position = UDim2.new(1, -14, 0, 14),
		anchor = Vector2.new(1, 0),
		textColor = COLORS.Green,
		textSize = 11,
		font = FONTS.Bold,
		alignX = Enum.TextXAlignment.Right,
		zIndex = 11
	})
	stabilityLabel.AutomaticSize = Enum.AutomaticSize.X
	stabilityLabel.AnchorPoint = Vector2.new(1, 0)
	local loadLabel = UIBuilder.label(gridCard, "LOAD 0 MW / GEN 0 MW", {
		size = UDim2.new(1, -28, 0, 16),
		position = UDim2.fromOffset(14, 40),
		textColor = COLORS.TextDim,
		textSize = 10,
		font = FONTS.Mono,
		zIndex = 11
	})
	local reserveBar = UIBuilder.progressBar(gridCard, {
		size = UDim2.new(1, -28, 0, 5),
		color = COLORS.Green,
		layoutOrder = 0
	})
	reserveBar.track.Position = UDim2.fromOffset(14, 64)
	reserveBar.track.Size = UDim2.new(1, -28, 0, 5)
	reserveBar.track.ZIndex = 11
	reserveBar.fill.ZIndex = 12
	local reserveLabel = UIBuilder.label(gridCard, "RESERVE 0 MW", {
		size = UDim2.new(1, -28, 0, 14),
		position = UDim2.fromOffset(14, 72),
		textColor = COLORS.TextFaint,
		textSize = 9,
		font = FONTS.Medium,
		zIndex = 11
	})

	local clockCard = UIBuilder.panel(root, {
		size = UDim2.fromOffset(190, 42),
		position = UDim2.new(0, 18, 1, -60),
		color = COLORS.Panel,
		radius = 10,
		strokeColor = COLORS.Line,
		strokeTransparency = 0.4,
		zIndex = 10
	})
	local clockLabel = UIBuilder.label(clockCard, "3:30 PM", {
		size = UDim2.new(0, 100, 1, 0),
		position = UDim2.fromOffset(12, 0),
		textColor = COLORS.Text,
		textSize = 16,
		font = FONTS.Bold,
		zIndex = 11
	})
	local periodLabel = UIBuilder.label(clockCard, "AFTERNOON", {
		size = UDim2.new(0, 70, 1, 0),
		position = UDim2.new(1, -78, 0, 0),
		textColor = COLORS.TextDim,
		textSize = 9,
		font = FONTS.Bold,
		alignX = Enum.TextXAlignment.Right,
		zIndex = 11
	})

	local phoneVisible = false
	local phoneHint = UIBuilder.label(root, "P  FIELD PHONE", {
		size = UDim2.fromOffset(160, 16),
		position = UDim2.new(1, -176, 1, -82),
		textColor = COLORS.TextFaint,
		textSize = 10,
		font = FONTS.Bold,
		alignX = Enum.TextXAlignment.Right,
		zIndex = 10
	})
	local phoneButton = UIBuilder.button(root, "FIELD PHONE", {
		size = UDim2.fromOffset(158, 46),
		position = UDim2.new(1, -176, 1, -62),
		color = COLORS.Blue,
		textColor = COLORS.White,
		textSize = 14,
		radius = 12,
		strokeColor = COLORS.Cyan,
		strokeTransparency = 0.5,
		zIndex = 11
	}, function()
		if callbacks and callbacks.onPhone then
			callbacks.onPhone()
		end
	end)
	UIBuilder.gradient(phoneButton, COLORS.Blue, COLORS.BlueDark, 90)

	local missionChip = UIBuilder.chip(root, "0 ACTIVE MISSIONS", COLORS.Cyan, {
		size = UDim2.fromOffset(0, 24),
		position = UDim2.new(0, 18, 1, -92),
		textSize = 10,
		zIndex = 10
	})
	missionChip.AnchorPoint = Vector2.zero

	local function updateProfile()
		local profile = ClientState.get("profile")
		if not profile then
			return
		end
		levelLabel.Text = tostring(profile.level)
		nameLabel.Text = Locale.tr(string.upper(profile.title or "TECHNICIAN"))
		jobLabel.Text = Locale.tr(profile.job and string.upper(profile.jobName or "") or "UNEMPLOYED - OPEN PHONE")
		jobLabel.TextColor3 = profile.job and profile.jobColor or COLORS.TextDim
		cashLabel.Text = Util.formatMoney(profile.cash)
		repLabel.Text = Locale.tr(tostring(profile.reputation or 0) .. " REP")
		xpBar.set(profile.xpProgress or 0)
		xpLabel.Text = string.format("%d / %d XP", profile.xpInLevel or 0, profile.xpNeeded or 0)
		local company = ClientState.get("company")
		if profile.companyId and company then
			companyTag.Text = company.tag .. " // " .. company.name
			companyTag.TextColor3 = COLORS.Cyan
		else
			companyTag.Text = Locale.tr("NO COMPANY")
			companyTag.TextColor3 = COLORS.TextDim
		end
		local activeCount = 0
		for _ in pairs(profile.activeMissions or {}) do
			activeCount += 1
		end
		missionChip.Text = Locale.tr(tostring(activeCount) .. " ACTIVE MISSIONS")
		missionChip.TextColor3 = activeCount > 0 and COLORS.Cyan or COLORS.TextDim
	end

	local function updateGrid()
		local grid = ClientState.get("grid")
		if not grid then
			return
		end
		freqLabel.Text = string.format("%.2f HZ", grid.frequency or 50)
		stabilityLabel.Text = Locale.tr(grid.stability or "STABLE")
		stabilityLabel.TextColor3 = STABILITY_COLORS[grid.stability] or COLORS.Cyan
		loadLabel.Text = Locale.tr(string.format("LOAD %d MW / GEN %d MW", math.floor(grid.demand or 0), math.floor(grid.generation or 0)))
		local alpha = math.clamp(0.5 + (grid.reserve or 0) / 400, 0, 1)
		reserveBar.set(alpha)
		reserveBar.fill.BackgroundColor3 = (grid.reserve or 0) < 0 and COLORS.Red or COLORS.Green
		reserveLabel.Text = Locale.tr(string.format("RESERVE %+d MW", math.floor(grid.reserve or 0)))
	end

	local function updateWorld()
		local world = ClientState.get("world")
		if not world then
			return
		end
		clockLabel.Text = world.label or "--:--"
		periodLabel.Text = Locale.tr(world.period or "")
	end

	ClientState.subscribe(function(topic)
		if topic == "Profile" then
			updateProfile()
		elseif topic == "Grid" then
			updateGrid()
		elseif topic == "World" then
			updateWorld()
		elseif topic == "Company" then
			updateProfile()
		end
	end)

	function api.setPhoneVisible(visible)
		phoneVisible = visible
		phoneButton.Text = Locale.tr(visible and "CLOSE PHONE" or "FIELD PHONE")
	end

	Locale.subscribe(function()
		phoneHint.Text = Locale.tr("P  FIELD PHONE")
		phoneButton.Text = Locale.tr(phoneVisible and "CLOSE PHONE" or "FIELD PHONE")
		updateProfile()
		updateGrid()
		updateWorld()
	end)

	updateProfile()
	updateGrid()
	updateWorld()

	return api
end

return HUD
