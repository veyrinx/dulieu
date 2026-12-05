local TweenService = game:GetService("TweenService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Theme = require(EW.Shared.Theme)
local Locale = require(EW.Shared.Locale)
local UIBuilder = require(script.Parent.UIBuilder)

local Notifications = {}

local COLORS = Theme.Colors
local FONTS = Theme.Fonts
local MAX_TOASTS = 5

local KIND_COLORS = {
	success = COLORS.Green,
	info = COLORS.Cyan,
	warning = COLORS.Yellow,
	error = COLORS.Red
}

function Notifications.create(screenGui)
	local container = UIBuilder.panel(screenGui, {
		name = "NotificationStack",
		size = UDim2.fromOffset(320, 0),
		position = UDim2.new(1, -18, 0, 92),
		anchor = Vector2.new(1, 0),
		color = COLORS.Bg,
		transparency = 1,
		radius = 0,
		zIndex = 40
	})
	container.AutomaticSize = Enum.AutomaticSize.Y
	UIBuilder.vlist(container, 8)

	local toasts = {}
	local api = {}

	local function removeToast(toast, instant)
		local index = table.find(toasts, toast)
		if index then
			table.remove(toasts, index)
		end
		if instant then
			toast.frame:Destroy()
			return
		end
		local tween = TweenService:Create(toast.frame, TweenInfo.new(0.22), {
			BackgroundTransparency = 1
		})
		tween:Play()
		task.delay(0.25, function()
			if toast.frame then
				toast.frame:Destroy()
			end
		end)
	end

	function api.push(payload)
		if type(payload) ~= "table" then
			return
		end
		local message = tostring(payload.message or "")
		if #message == 0 then
			return
		end
		local kind = payload.kind or "info"
		local accent = KIND_COLORS[kind] or COLORS.Cyan
		local frame = UIBuilder.panel(container, {
			name = "Toast",
			size = UDim2.new(1, 0, 0, 0),
			color = COLORS.Panel,
			radius = 10,
			strokeColor = accent,
			strokeTransparency = 0.55,
			zIndex = 41
		})
		frame.AutomaticSize = Enum.AutomaticSize.Y
		UIBuilder.padding(frame, 12, 12, 10, 10)
		local bar = UIBuilder.panel(frame, {
			size = UDim2.new(0, 3, 1, 0),
			position = UDim2.fromOffset(0, 0),
			color = accent,
			radius = 2,
			zIndex = 42
		})
		bar.AnchorPoint = Vector2.zero
		local title = UIBuilder.label(frame, tostring(kind):upper(), {
			size = UDim2.new(1, -12, 0, 14),
			position = UDim2.fromOffset(10, 0),
			textColor = accent,
			textSize = 10,
			font = FONTS.Bold,
			zIndex = 42
		})
		local body = UIBuilder.label(frame, message, {
			size = UDim2.new(1, -12, 0, 0),
			position = UDim2.fromOffset(10, 16),
			textColor = COLORS.Text,
			textSize = 13,
			wrapped = true,
			zIndex = 42
		})
		body.AutomaticSize = Enum.AutomaticSize.Y
		body.Size = UDim2.new(1, -12, 0, 0)
		title.Text = Locale.tr(tostring(kind):upper())
		frame.BackgroundTransparency = 1
		local tween = TweenService:Create(frame, TweenInfo.new(0.2), { BackgroundTransparency = 0.02 })
		tween:Play()
		local toast = {
			frame = frame,
			expiresAt = os.clock() + (payload.lifetime or 6)
		}
		table.insert(toasts, toast)
		while #toasts > MAX_TOASTS do
			removeToast(toasts[1], true)
		end
		local bodyText = body
		task.delay(0.01, function()
			if bodyText and bodyText.Parent then
				bodyText.Size = UDim2.new(1, -12, 0, bodyText.TextBounds.Y + 4)
			end
			frame.Size = UDim2.new(1, 0, 0, 42 + (bodyText and bodyText.TextBounds.Y or 16))
		end)
		task.delay(payload.lifetime or 6, function()
			if frame and frame.Parent then
				removeToast(toast, false)
			end
		end)
	end

	function api.connect(remotes)
		remotes.Notify.OnClientEvent:Connect(function(payload)
			api.push(payload)
		end)
	end

	return api
end

return Notifications
