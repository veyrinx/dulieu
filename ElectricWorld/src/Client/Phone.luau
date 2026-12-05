local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Theme = require(EW.Shared.Theme)
local Util = require(EW.Shared.Util)
local Locale = require(EW.Shared.Locale)
local UIBuilder = require(script.Parent.UIBuilder)
local ClientState = require(script.Parent.ClientState)

local JobsApp = require(script.Parent.Apps.JobsApp)
local MissionsApp = require(script.Parent.Apps.MissionsApp)
local CompanyApp = require(script.Parent.Apps.CompanyApp)
local ShopApp = require(script.Parent.Apps.ShopApp)
local VehiclesApp = require(script.Parent.Apps.VehiclesApp)
local UpgradesApp = require(script.Parent.Apps.UpgradesApp)
local GridApp = require(script.Parent.Apps.GridApp)
local SettingsApp = require(script.Parent.Apps.SettingsApp)
local AdminApp = require(script.Parent.Apps.AdminApp)

local Phone = {}

local COLORS = Theme.Colors
local FONTS = Theme.Fonts

local APPS = {
	MissionsApp,
	JobsApp,
	CompanyApp,
	ShopApp,
	VehiclesApp,
	UpgradesApp,
	GridApp,
	SettingsApp,
	AdminApp
}

local appById = {}
for _, app in ipairs(APPS) do
	appById[app.id] = app
end

table.sort(APPS, function(a, b)
	return (a.order or 0) < (b.order or 0)
end)

function Phone.create(screenGui, options)
	options = options or {}
	local api = {}
	local visible = false
	local activeAppId = "missions"
	local appButtons = {}
	local refreshQueued = false
	local lastStateRequest = 0

	local scrim = Instance.new("TextButton")
	scrim.Name = "PhoneScrim"
	scrim.Size = UDim2.fromScale(1, 1)
	scrim.BackgroundColor3 = Color3.fromRGB(2, 5, 9)
	scrim.BackgroundTransparency = 0.42
	scrim.BorderSizePixel = 0
	scrim.Text = ""
	scrim.AutoButtonColor = false
	scrim.Visible = false
	scrim.ZIndex = 50
	scrim.Parent = screenGui

	local phone = UIBuilder.panel(screenGui, {
		name = "FieldPhone",
		size = UDim2.fromOffset(560, 680),
		position = UDim2.fromScale(0.5, 0.5),
		anchor = Vector2.new(0.5, 0.5),
		color = COLORS.Bg,
		radius = 18,
		strokeColor = COLORS.Cyan,
		strokeTransparency = 0.55,
		zIndex = 70,
		clips = true,
		visible = false
	})
	local scaleObject = Instance.new("UIScale")
	scaleObject.Parent = phone
	UIBuilder.gradient(phone, Color3.fromRGB(12, 20, 30), Color3.fromRGB(9, 15, 23), 90)

	local topStrip = UIBuilder.panel(phone, {
		size = UDim2.new(1, 0, 0, 3),
		color = COLORS.Cyan,
		radius = 2,
		zIndex = 72
	})

	local brand = UIBuilder.panel(phone, {
		size = UDim2.fromOffset(42, 42),
		position = UDim2.fromOffset(16, 14),
		color = COLORS.Blue,
		radius = 10,
		strokeColor = COLORS.Cyan,
		strokeTransparency = 0.4,
		zIndex = 72
	})
	UIBuilder.gradient(brand, COLORS.Blue, COLORS.BlueDark, 90)
	UIBuilder.label(brand, "EW", {
		size = UDim2.fromScale(1, 1),
		textColor = COLORS.White,
		textSize = 17,
		font = FONTS.Black,
		alignX = Enum.TextXAlignment.Center
	})
	local titleLabel = UIBuilder.label(phone, "FIELD OPERATING SYSTEM", {
		size = UDim2.new(1, -280, 0, 18),
		position = UDim2.fromOffset(68, 15),
		textColor = COLORS.Text,
		textSize = 14,
		font = FONTS.Black,
		zIndex = 72
	})
	local subtitle = UIBuilder.label(phone, "GRID LINK // ONLINE", {
		size = UDim2.new(1, -280, 0, 14),
		position = UDim2.fromOffset(68, 33),
		textColor = COLORS.Cyan,
		textSize = 9,
		font = FONTS.Mono,
		zIndex = 72
	})
	local cashLabel = UIBuilder.label(phone, "$0", {
		size = UDim2.fromOffset(120, 26),
		position = UDim2.new(1, -184, 0, 18),
		textColor = COLORS.Green,
		textSize = 17,
		font = FONTS.Black,
		alignX = Enum.TextXAlignment.Right,
		zIndex = 72
	})
	local closeButton = UIBuilder.button(phone, "X", {
		size = UDim2.fromOffset(32, 32),
		position = UDim2.new(1, -48, 0, 18),
		color = COLORS.BgSoft,
		textColor = COLORS.TextDim,
		strokeColor = COLORS.Line,
		strokeTransparency = 0.4,
		textSize = 13,
		radius = 8,
		zIndex = 72
	}, function()
		api.close()
	end)
	UIBuilder.label(phone, "", {
		size = UDim2.new(1, -32, 0, 1),
		position = UDim2.fromOffset(16, 64),
		color = COLORS.LineSoft,
		transparency = 0.4,
		text = "",
		zIndex = 71
	})

	local appBar = UIBuilder.scroll(phone, {
		name = "AppBar",
		size = UDim2.new(1, -24, 0, 64),
		position = UDim2.fromOffset(12, 70),
		scrollBarThickness = 0,
		zIndex = 71
	})
	appBar.ScrollingDirection = Enum.ScrollingDirection.X
	appBar.AutomaticCanvasSize = Enum.AutomaticSize.X
	UIBuilder.hlist(appBar, 8)
	UIBuilder.padding(appBar, 4, 4, 2, 2)

	local content = UIBuilder.panel(phone, {
		name = "AppContent",
		size = UDim2.new(1, -24, 1, -146),
		position = UDim2.fromOffset(12, 140),
		color = COLORS.BgSoft,
		transparency = 0.35,
		radius = 12,
		strokeColor = COLORS.LineSoft,
		strokeTransparency = 0.55,
		zIndex = 71,
		clips = true
	})
	UIBuilder.padding(content, 10, 6, 8, 8)

	local function computeScale()
		local camera = Workspace.CurrentCamera
		if not camera then
			return 1
		end
		local viewport = camera.ViewportSize
		return math.max(0.48, math.min(1, (viewport.X - 28) / 560, (viewport.Y - 28) / 680))
	end

	local function updateScale()
		scaleObject.Scale = computeScale()
	end

	local function updateHeader()
		local profile = ClientState.get("profile")
		if profile then
			cashLabel.Text = Util.formatMoney(profile.cash)
			subtitle.Text = Locale.tr(profile.job and ("ON DUTY // " .. profile.jobName) or "GRID LINK // ONLINE")
			subtitle.TextColor3 = profile.job and COLORS.Green or COLORS.Cyan
		else
			cashLabel.Text = "$---"
			subtitle.Text = Locale.tr("CONNECTING TO GRID...")
			subtitle.TextColor3 = COLORS.TextFaint
		end
	end

	local function setActiveStyles()
		for appId, record in pairs(appButtons) do
			local active = appId == activeAppId
			record.button.BackgroundColor3 = active and COLORS.Blue or COLORS.Panel2
			record.button.BackgroundTransparency = active and 0.05 or 0.1
			record.letter.TextColor3 = active and COLORS.White or record.color
			record.label.TextColor3 = active and COLORS.White or COLORS.TextDim
			record.stroke.Color = active and COLORS.Cyan or COLORS.LineSoft
			record.stroke.Transparency = active and 0.2 or 0.65
		end
	end

	local function renderActive()
		if not visible then
			return
		end
		local app = appById[activeAppId]
		local focusedPlaceholder
		local focusedCursor
		local focusedSelection
		for _, child in ipairs(content:GetDescendants()) do
			if child:IsA("TextBox") and child:IsFocused() then
				focusedPlaceholder = child.PlaceholderText
				focusedCursor = child.CursorPosition
				focusedSelection = child.SelectionStart
				break
			end
		end
		for _, child in ipairs(content:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		if not app then
			return
		end
		local context = {
			send = ClientState.send,
			state = ClientState.get,
			openApp = function(appId)
				api.open(appId)
			end,
			close = function()
				api.close()
			end,
			refresh = renderActive
		}
		local success, err = pcall(app.render, content, context)
		if not success then
			warn("[ElectricWorld] Phone app error (" .. tostring(activeAppId) .. "): " .. tostring(err))
			local errorLabel = UIBuilder.label(content, "APP FAULT // " .. tostring(activeAppId):upper() .. "\n" .. tostring(err), {
				size = UDim2.fromScale(1, 1),
				textColor = COLORS.Red,
				textSize = 11,
				font = FONTS.Mono,
				wrapped = true,
				alignX = Enum.TextXAlignment.Center,
				zIndex = 73
			})
			errorLabel.TextYAlignment = Enum.TextYAlignment.Center
		end
		updateHeader()
		if focusedPlaceholder and focusedPlaceholder ~= "" then
			for _, child in ipairs(content:GetDescendants()) do
				if child:IsA("TextBox") and child.PlaceholderText == focusedPlaceholder then
					child:CaptureFocus()
					child.CursorPosition = math.clamp(focusedCursor or -1, -1, #child.Text + 1)
					child.SelectionStart = math.clamp(focusedSelection or -1, -1, #child.Text + 1)
					break
				end
			end
		end
	end

	local function queueRefresh()
		if not visible or refreshQueued then
			return
		end
		refreshQueued = true
		task.delay(0.15, function()
			refreshQueued = false
			if visible then
				renderActive()
			end
		end)
	end

	local function hasAdminAccess()
		local admin = ClientState.get("admin")
		return type(admin) == "table" and type(admin.role) == "string" and admin.role ~= ""
	end

	local function updateAdminAccess()
		local record = appButtons.admin
		if record then
			record.button.Visible = hasAdminAccess()
		end
		if not hasAdminAccess() and activeAppId == "admin" then
			activeAppId = "missions"
			if visible then
				setActiveStyles()
				renderActive()
			end
		end
	end

	for _, app in ipairs(APPS) do
		local button = UIBuilder.button(appBar, "", {
			size = UDim2.fromOffset(88, 54),
			color = COLORS.Panel2,
			textColor = COLORS.White,
			transparency = 0.1,
			strokeColor = COLORS.LineSoft,
			strokeTransparency = 0.65,
			radius = 8,
			zIndex = 72
		}, function()
			api.open(app.id)
		end)
		button.AutoButtonColor = true
		button.Text = ""
		local letter = UIBuilder.label(button, app.letter, {
			size = UDim2.new(1, 0, 0, 24),
			position = UDim2.fromOffset(0, 7),
			textColor = app.color,
			textSize = 15,
			font = FONTS.Black,
			alignX = Enum.TextXAlignment.Center,
			zIndex = 73
		})
		local label = UIBuilder.label(button, app.label, {
			size = UDim2.new(1, 0, 0, 12),
			position = UDim2.fromOffset(0, 34),
			textColor = COLORS.TextDim,
			textSize = 8,
			font = FONTS.Bold,
			alignX = Enum.TextXAlignment.Center,
			zIndex = 73
		})
		appButtons[app.id] = {
			button = button,
			app = app,
			letter = letter,
			label = label,
			color = app.color,
			stroke = button:FindFirstChildOfClass("UIStroke")
		}
	end

	updateAdminAccess()

	local function setVisible(nextVisible)
		visible = nextVisible
		phone.Visible = visible
		scrim.Visible = visible
		if visible then
			updateScale()
			setActiveStyles()
			updateHeader()
			renderActive()
			local now = os.clock()
			if now - lastStateRequest > 2 then
				lastStateRequest = now
				ClientState.send("RequestState")
			end
			local targetScale = computeScale()
			scaleObject.Scale = targetScale * 0.94
			TweenService:Create(scaleObject, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Scale = targetScale
			}):Play()
		end
		if options.onVisibilityChanged then
			options.onVisibilityChanged(visible)
		end
	end

	function api.open(appId)
		if appId == "admin" and not hasAdminAccess() then
			appId = nil
		end
		if appId and appById[appId] then
			activeAppId = appId
		end
		if not visible then
			setVisible(true)
		else
			setActiveStyles()
			renderActive()
		end
	end

	function api.close()
		if visible then
			setVisible(false)
		end
	end

	function api.toggle()
		if visible then
			api.close()
		else
			api.open(activeAppId)
		end
	end

	function api.isOpen()
		return visible
	end

	scrim.MouseButton1Click:Connect(function()
		api.close()
	end)

	updateScale()
	updateHeader()
	setActiveStyles()

	ClientState.subscribe(function(topic)
		if topic == "Admin" then
			updateAdminAccess()
		end
		if topic == "Profile" or topic == "Admin" or topic == "Company" or topic == "Grid" or topic == "Vehicles" or topic == "World" then
			updateHeader()
			queueRefresh()
		end
	end)

	Locale.subscribe(function()
		titleLabel.Text = Locale.tr("FIELD OPERATING SYSTEM")
		for _, record in pairs(appButtons) do
			record.label.Text = Locale.tr(record.app.label)
		end
		updateHeader()
		queueRefresh()
	end)

	local camera = Workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
	end

	return api
end

return Phone
