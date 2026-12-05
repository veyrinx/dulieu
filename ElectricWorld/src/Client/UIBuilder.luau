local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Theme = require(EW.Shared.Theme)
local Locale = require(EW.Shared.Locale)

local UIBuilder = {}

local COLORS = Theme.Colors
local FONTS = Theme.Fonts

function UIBuilder.corner(instance, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or Theme.Radius)
	corner.Parent = instance
	return corner
end

function UIBuilder.stroke(instance, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or COLORS.Line
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0.2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = instance
	return stroke
end

function UIBuilder.padding(instance, left, right, top, bottom)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, left or 0)
	padding.PaddingRight = UDim.new(0, right or left or 0)
	padding.PaddingTop = UDim.new(0, top or left or 0)
	padding.PaddingBottom = UDim.new(0, bottom or top or left or 0)
	padding.Parent = instance
	return padding
end

function UIBuilder.gradient(instance, from, to, rotation, transparencyFrom, transparencyTo)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(from or COLORS.Panel, to or COLORS.Panel2)
	gradient.Rotation = rotation or 90
	if transparencyFrom or transparencyTo then
		gradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, transparencyFrom or 0),
			NumberSequenceKeypoint.new(1, transparencyTo or 0)
		})
	end
	gradient.Parent = instance
	return gradient
end

function UIBuilder.panel(parent, props)
	props = props or {}
	local frame = Instance.new("Frame")
	frame.Name = props.name or "Panel"
	frame.Size = props.size or UDim2.fromOffset(200, 120)
	frame.Position = props.position or UDim2.fromOffset(0, 0)
	frame.AnchorPoint = props.anchor or Vector2.zero
	frame.BackgroundColor3 = props.color or COLORS.Panel
	frame.BackgroundTransparency = props.transparency or 0
	frame.BorderSizePixel = 0
	frame.ClipsDescendants = props.clips or false
	frame.ZIndex = props.zIndex or 1
	frame.LayoutOrder = props.layoutOrder or 0
	frame.Visible = props.visible ~= false
	frame.Parent = parent
	if props.radius ~= 0 then
		UIBuilder.corner(frame, props.radius or Theme.Radius)
	end
	if props.strokeColor then
		UIBuilder.stroke(frame, props.strokeColor, props.strokeThickness or 1, props.strokeTransparency or 0.2)
	end
	if props.gradient then
		UIBuilder.gradient(frame, props.gradient[1], props.gradient[2], props.gradientRotation)
	end
	if props.padding then
		UIBuilder.padding(frame, props.padding[1], props.padding[2], props.padding[3], props.padding[4])
	end
	return frame
end

function UIBuilder.scroll(parent, props)
	props = props or {}
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = props.name or "Scroll"
	scroll.Size = props.size or UDim2.fromScale(1, 1)
	scroll.Position = props.position or UDim2.fromOffset(0, 0)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = props.scrollBarThickness or 4
	scroll.ScrollBarImageColor3 = props.scrollBarColor or COLORS.Line
	scroll.ScrollBarImageTransparency = 0.1
	scroll.CanvasSize = UDim2.fromOffset(0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.ScrollingEnabled = true
	scroll.ClipsDescendants = true
	scroll.ZIndex = props.zIndex or 1
	scroll.Parent = parent
	return scroll
end

function UIBuilder.vlist(parent, padding, alignment)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, padding or 8)
	layout.HorizontalAlignment = alignment or Enum.HorizontalAlignment.Left
	layout.Parent = parent
	return layout
end

function UIBuilder.hlist(parent, padding, alignment)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, padding or 8)
	layout.VerticalAlignment = alignment or Enum.VerticalAlignment.Center
	layout.Parent = parent
	return layout
end

function UIBuilder.label(parent, text, props)
	props = props or {}
	local label = Instance.new("TextLabel")
	label.Name = props.name or "Label"
	label.Size = props.size or UDim2.fromOffset(160, 22)
	label.Position = props.position or UDim2.fromOffset(0, 0)
	label.AnchorPoint = props.anchor or Vector2.zero
	label.BackgroundColor3 = props.color or COLORS.Panel
	label.BackgroundTransparency = props.transparency or 1
	label.BorderSizePixel = 0
	label.Text = props.translate == false and (text or "") or Locale.tr(text or "")
	label.TextColor3 = props.textColor or COLORS.Text
	label.TextSize = props.textSize or 15
	label.Font = props.font or FONTS.Regular
	label.TextXAlignment = props.alignX or Enum.TextXAlignment.Left
	label.TextYAlignment = props.alignY or Enum.TextYAlignment.Center
	label.TextWrapped = props.wrapped or false
	label.TextTruncate = props.truncate or Enum.TextTruncate.AtEnd
	label.RichText = props.rich or false
	label.ZIndex = props.zIndex or 2
	label.LayoutOrder = props.layoutOrder or 0
	label.Parent = parent
	if props.corner then
		UIBuilder.corner(label, props.corner)
	end
	return label
end

function UIBuilder.button(parent, text, props, onClick)
	props = props or {}
	local button = Instance.new("TextButton")
	button.Name = props.name or "Button"
	button.Size = props.size or UDim2.fromOffset(120, 36)
	button.Position = props.position or UDim2.fromOffset(0, 0)
	button.AnchorPoint = props.anchor or Vector2.zero
	button.BackgroundColor3 = props.color or COLORS.Blue
	button.BackgroundTransparency = props.transparency or 0
	button.BorderSizePixel = 0
	button.Text = props.translate == false and (text or "") or Locale.tr(text or "")
	button.TextColor3 = props.textColor or COLORS.White
	button.TextSize = props.textSize or 14
	button.Font = props.font or FONTS.Bold
	button.AutoButtonColor = true
	button.ZIndex = props.zIndex or 3
	button.LayoutOrder = props.layoutOrder or 0
	button.Parent = parent
	if props.radius ~= 0 then
		UIBuilder.corner(button, props.radius or Theme.RadiusSmall)
	end
	if props.strokeColor then
		UIBuilder.stroke(button, props.strokeColor, props.strokeThickness or 1, props.strokeTransparency or 0.2)
	end
	if onClick then
		button.MouseButton1Click:Connect(function()
			local success, err = pcall(onClick)
			if not success then
				warn("[ElectricWorld] UI button error: " .. tostring(err))
			end
		end)
	end
	button.MouseEnter:Connect(function()
		button.BackgroundTransparency = math.max(0, button.BackgroundTransparency - 0.08)
	end)
	button.MouseLeave:Connect(function()
		button.BackgroundTransparency = props.transparency or 0
	end)
	return button
end

function UIBuilder.textBox(parent, placeholder, props)
	props = props or {}
	local box = Instance.new("TextBox")
	box.Name = props.name or "TextBox"
	box.Size = props.size or UDim2.new(1, 0, 0, 38)
	box.Position = props.position or UDim2.fromOffset(0, 0)
	box.AnchorPoint = props.anchor or Vector2.zero
	box.BackgroundColor3 = props.color or COLORS.BgSoft
	box.BackgroundTransparency = props.transparency or 0
	box.BorderSizePixel = 0
	box.Text = ""
	box.PlaceholderText = props.translate == false and (placeholder or "") or Locale.tr(placeholder or "")
	box.PlaceholderColor3 = COLORS.TextFaint
	box.TextColor3 = COLORS.Text
	box.TextSize = props.textSize or 14
	box.Font = FONTS.Regular
	box.ClearTextOnFocus = props.clearOnFocus or false
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.ZIndex = props.zIndex or 3
	box.LayoutOrder = props.layoutOrder or 0
	box.Parent = parent
	UIBuilder.corner(box, Theme.RadiusSmall)
	UIBuilder.stroke(box, COLORS.Line, 1, 0.3)
	UIBuilder.padding(box, 10, 10, 0, 0)
	return box
end

function UIBuilder.divider(parent, props)
	props = props or {}
	local line = UIBuilder.panel(parent, {
		size = props.size or UDim2.new(1, 0, 0, 1),
		color = props.color or COLORS.LineSoft,
		radius = 0,
		layoutOrder = props.layoutOrder
	})
	return line
end

function UIBuilder.progressBar(parent, props)
	props = props or {}
	local track = UIBuilder.panel(parent, {
		size = props.size or UDim2.new(1, 0, 0, 8),
		color = props.trackColor or COLORS.BgSoft,
		radius = 4,
		layoutOrder = props.layoutOrder
	})
	local fill = UIBuilder.panel(track, {
		size = UDim2.fromScale(0, 1),
		color = props.color or COLORS.Cyan,
		radius = 4
	})
	return {
		track = track,
		fill = fill,
		set = function(alpha)
			fill.Size = UDim2.fromScale(math.clamp(alpha, 0, 1), 1)
		end
	}
end

function UIBuilder.chip(parent, text, color, props)
	props = props or {}
	local chip = UIBuilder.label(parent, text, {
		size = props.size or UDim2.fromOffset(0, 24),
		position = props.position,
		textColor = props.textColor or color or COLORS.Cyan,
		textSize = props.textSize or 11,
		font = FONTS.Bold,
		backgroundTransparency = 0,
		color = props.color or COLORS.BgSoft,
		corner = 12,
		alignX = Enum.TextXAlignment.Center,
		layoutOrder = props.layoutOrder
	})
	chip.AutomaticSize = Enum.AutomaticSize.X
	UIBuilder.padding(chip, 10, 10, 0, 0)
	if props.strokeColor then
		UIBuilder.stroke(chip, props.strokeColor, 1, 0.4)
	end
	return chip
end

function UIBuilder.iconTile(parent, letter, color, props)
	props = props or {}
	local tile = UIBuilder.panel(parent, {
		size = props.size or UDim2.fromOffset(32, 32),
		color = props.color or COLORS.Panel2,
		radius = 8,
		layoutOrder = props.layoutOrder
	})
	UIBuilder.label(tile, letter, {
		size = UDim2.fromScale(1, 1),
		textColor = color or COLORS.Cyan,
		textSize = props.textSize or 14,
		font = FONTS.Black,
		alignX = Enum.TextXAlignment.Center
	})
	return tile
end

return UIBuilder
