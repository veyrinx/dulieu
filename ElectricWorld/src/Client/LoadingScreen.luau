local TweenService = game:GetService("TweenService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Theme = require(EW.Shared.Theme)
local Locale = require(EW.Shared.Locale)
local UIBuilder = require(script.Parent.UIBuilder)

local LoadingScreen = {}

local COLORS = Theme.Colors
local FONTS = Theme.Fonts

function LoadingScreen.create(screenGui)
	local overlay = UIBuilder.panel(screenGui, {
		name = "LoadingScreen",
		size = UDim2.fromScale(1, 1),
		color = COLORS.Bg,
		radius = 0,
		zIndex = 100
	})
	UIBuilder.gradient(overlay, Color3.fromRGB(4, 10, 18), Color3.fromRGB(12, 30, 48), 90)
	local gridLine = UIBuilder.panel(overlay, {
		size = UDim2.fromScale(1, 1),
		color = COLORS.Bg,
		transparency = 1,
		radius = 0,
		zIndex = 101
	})
	for index = 0, 12 do
		UIBuilder.panel(gridLine, {
			size = UDim2.new(1, 0, 0, 1),
			position = UDim2.fromScale(0, index / 12),
			color = Color3.fromRGB(30, 60, 86),
			transparency = 0.82,
			radius = 0,
			zIndex = 101
		})
	end
	for index = 0, 8 do
		UIBuilder.panel(gridLine, {
			size = UDim2.new(0, 1, 1, 0),
			position = UDim2.fromScale(index / 8, 0),
			color = Color3.fromRGB(30, 60, 86),
			transparency = 0.82,
			radius = 0,
			zIndex = 101
		})
	end

	local center = UIBuilder.panel(overlay, {
		size = UDim2.fromOffset(520, 220),
		position = UDim2.fromScale(0.5, 0.5),
		anchor = Vector2.new(0.5, 0.5),
		color = COLORS.Bg,
		transparency = 1,
		radius = 0,
		zIndex = 102
	})
	local bolt = UIBuilder.panel(center, {
		size = UDim2.fromOffset(62, 62),
		position = UDim2.new(0.5, 0, 0, 4),
		anchor = Vector2.new(0.5, 0),
		color = COLORS.Blue,
		radius = 16,
		strokeColor = COLORS.Cyan,
		strokeTransparency = 0.2,
		zIndex = 103
	})
	UIBuilder.gradient(bolt, COLORS.Blue, COLORS.BlueDark, 90)
	UIBuilder.label(bolt, "EW", {
		size = UDim2.fromScale(1, 1),
		textColor = COLORS.White,
		textSize = 24,
		font = FONTS.Black,
		alignX = Enum.TextXAlignment.Center
	})
	local studio = UIBuilder.label(center, "VIETURE STUDIO PRESENTS", {
		size = UDim2.new(1, 0, 0, 14),
		position = UDim2.fromOffset(0, 68),
		textColor = COLORS.TextFaint,
		textSize = 9,
		font = FONTS.Bold,
		alignX = Enum.TextXAlignment.Center,
		zIndex = 103
	})
	local title = UIBuilder.label(center, "ELECTRIC WORLD", {
		size = UDim2.new(1, 0, 0, 42),
		position = UDim2.fromOffset(0, 80),
		textColor = COLORS.Text,
		textSize = 34,
		font = FONTS.Black,
		alignX = Enum.TextXAlignment.Center,
		zIndex = 103
	})
	local subtitle = UIBuilder.label(center, "GRID OPERATIONS SIMULATION", {
		size = UDim2.new(1, 0, 0, 18),
		position = UDim2.fromOffset(0, 122),
		textColor = COLORS.Cyan,
		textSize = 11,
		font = FONTS.Bold,
		alignX = Enum.TextXAlignment.Center,
		zIndex = 103
	})
	local statusText = "INITIALIZING GRID UPLINK..."
	local status = UIBuilder.label(center, statusText, {
		size = UDim2.new(1, 0, 0, 18),
		position = UDim2.fromOffset(0, 154),
		textColor = COLORS.TextDim,
		textSize = 11,
		font = FONTS.Mono,
		alignX = Enum.TextXAlignment.Center,
		zIndex = 103
	})
	local bar = UIBuilder.progressBar(center, {
		size = UDim2.new(0, 260, 0, 4),
		color = COLORS.Cyan,
		layoutOrder = 0
	})
	bar.track.Position = UDim2.new(0.5, -130, 0, 184)
	bar.track.Size = UDim2.fromOffset(260, 4)
	bar.track.ZIndex = 103
	bar.fill.ZIndex = 104

	local api = {}
	local finished = false
	local progress = 0

	task.spawn(function()
		while not finished do
			progress = math.min(0.92, progress + math.random() * 0.06)
			bar.set(progress)
			task.wait(0.18)
		end
	end)

	function api.finish()
		if finished then
			return
		end
		finished = true
		bar.set(1)
		statusText = "GRID ONLINE"
		status.Text = Locale.tr(statusText)
		task.wait(0.25)
		local tween = TweenService:Create(overlay, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1
		})
		tween:Play()
		for _, descendant in ipairs(overlay:GetDescendants()) do
			if descendant:IsA("TextLabel") then
				TweenService:Create(descendant, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
			elseif descendant:IsA("Frame") then
				TweenService:Create(descendant, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
			end
		end
		task.delay(0.8, function()
			overlay:Destroy()
		end)
	end

	function api.setStatus(text)
		if not finished then
			statusText = text or ""
			status.Text = Locale.tr(statusText)
		end
	end

	Locale.subscribe(function()
		studio.Text = Locale.tr("VIETURE STUDIO PRESENTS")
		subtitle.Text = Locale.tr("GRID OPERATIONS SIMULATION")
		status.Text = Locale.tr(statusText)
	end)

	return api
end

return LoadingScreen
