local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Theme = require(EW.Shared.Theme)
local UIBuilder = require(script.Parent.Parent.UIBuilder)

local Common = {}

local COLORS = Theme.Colors
local FONTS = Theme.Fonts

function Common.scroll(parent)
	local scroll = UIBuilder.scroll(parent, {
		size = UDim2.fromScale(1, 1),
		scrollBarThickness = 4
	})
	UIBuilder.padding(scroll, 2, 8, 2, 12)
	UIBuilder.vlist(scroll, 8)
	return scroll
end

function Common.section(parent, text, order, subtitle)
	local holder = Instance.new("Frame")
	holder.Name = "Section"
	holder.Size = UDim2.new(1, 0, 0, subtitle and 40 or 26)
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.LayoutOrder = order or 0
	holder.Parent = parent
	UIBuilder.label(holder, text, {
		size = UDim2.new(1, 0, 0, 20),
		position = UDim2.fromOffset(2, 0),
		textColor = COLORS.Text,
		textSize = 13,
		font = FONTS.Black,
		zIndex = 3
	})
	UIBuilder.label(holder, subtitle or "", {
		size = UDim2.new(1, 0, 0, 14),
		position = UDim2.fromOffset(2, 21),
		textColor = COLORS.TextFaint,
		textSize = 10,
		font = FONTS.Medium,
		zIndex = 3
	})
	return holder
end

function Common.card(parent, order, accent)
	local card = UIBuilder.panel(parent, {
		size = UDim2.new(1, 0, 0, 0),
		color = accent and COLORS.Panel2 or COLORS.Panel,
		radius = 10,
		strokeColor = accent or COLORS.LineSoft,
		strokeTransparency = accent and 0.45 or 0.55,
		zIndex = 2,
		layoutOrder = order or 0
	})
	card.AutomaticSize = Enum.AutomaticSize.Y
	UIBuilder.padding(card, 12, 12, 10, 10)
	UIBuilder.vlist(card, 6)
	return card
end

function Common.text(parent, text, order, props)
	props = props or {}
	local label = UIBuilder.label(parent, text, {
		size = props.size or UDim2.new(1, 0, 0, props.height or 18),
		position = props.position,
		textColor = props.color or COLORS.Text,
		textSize = props.textSize or 13,
		font = props.font or FONTS.Regular,
		wrapped = props.wrapped or false,
		alignX = props.alignX,
		zIndex = props.zIndex or 3,
		layoutOrder = order or 0
	})
	if props.wrapped then
		label.AutomaticSize = Enum.AutomaticSize.Y
		label.Size = UDim2.new(1, 0, 0, 0)
	end
	return label
end

function Common.row(parent, order, height)
	local row = Instance.new("Frame")
	row.Name = "Row"
	row.Size = UDim2.new(1, 0, 0, height or 18)
	row.BackgroundTransparency = 1
	row.BorderSizePixel = 0
	row.LayoutOrder = order or 0
	row.Parent = parent
	return row
end

function Common.stat(parent, label, value, order, valueColor)
	local row = Common.row(parent, order, 18)
	UIBuilder.label(row, label, {
		size = UDim2.new(0.55, 0, 1, 0),
		textColor = COLORS.TextDim,
		textSize = 10,
		font = FONTS.Medium,
		zIndex = 3
	})
	UIBuilder.label(row, value, {
		size = UDim2.new(0.45, 0, 1, 0),
		position = UDim2.fromScale(0.55, 0),
		textColor = valueColor or COLORS.Text,
		textSize = 10,
		font = FONTS.Bold,
		alignX = Enum.TextXAlignment.Right,
		zIndex = 3
	})
	return row
end

function Common.footer(parent, order)
	local row = Instance.new("Frame")
	row.Name = "Footer"
	row.Size = UDim2.new(1, 0, 0, 32)
	row.BackgroundTransparency = 1
	row.BorderSizePixel = 0
	row.LayoutOrder = order or 0
	row.Parent = parent
	return row
end

function Common.empty(parent, text, order)
	local card = Common.card(parent, order)
	local label = Common.text(card, text, 0, {
		color = COLORS.TextFaint,
		textSize = 12,
		wrapped = true,
		height = 34
	})
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.Size = UDim2.new(1, 0, 0, 34)
	return card
end

function Common.badge(parent, text, color, order)
	local chip = UIBuilder.chip(parent, text, color, {
		size = UDim2.fromOffset(0, 20),
		textSize = 9,
		layoutOrder = order or 0
	})
	return chip
end

function Common.progress(parent, alpha, color, order, height)
	local bar = UIBuilder.progressBar(parent, {
		size = UDim2.new(1, 0, 0, height or 5),
		color = color,
		layoutOrder = order or 0
	})
	bar.set(alpha)
	return bar
end

return Common
