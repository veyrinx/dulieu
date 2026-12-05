local Theme = {}

Theme.Colors = {
	Bg = Color3.fromRGB(9, 15, 23),
	BgSoft = Color3.fromRGB(13, 22, 33),
	Panel = Color3.fromRGB(17, 28, 41),
	Panel2 = Color3.fromRGB(23, 37, 53),
	Panel3 = Color3.fromRGB(30, 47, 66),
	Line = Color3.fromRGB(44, 64, 86),
	LineSoft = Color3.fromRGB(32, 48, 66),
	Text = Color3.fromRGB(236, 244, 251),
	TextDim = Color3.fromRGB(148, 167, 186),
	TextFaint = Color3.fromRGB(95, 114, 133),
	Blue = Color3.fromRGB(0, 132, 255),
	BlueDark = Color3.fromRGB(0, 88, 176),
	Cyan = Color3.fromRGB(0, 219, 255),
	Green = Color3.fromRGB(40, 208, 124),
	Lime = Color3.fromRGB(170, 255, 100),
	Yellow = Color3.fromRGB(255, 196, 45),
	Orange = Color3.fromRGB(255, 138, 52),
	Red = Color3.fromRGB(255, 77, 92),
	Purple = Color3.fromRGB(150, 120, 255),
	White = Color3.fromRGB(255, 255, 255),
	Black = Color3.fromRGB(0, 0, 0)
}

Theme.Fonts = {
	Regular = Enum.Font.Gotham,
	Medium = Enum.Font.GothamMedium,
	Bold = Enum.Font.GothamBold,
	Black = Enum.Font.GothamBlack,
	Mono = Enum.Font.Code
}

Theme.Radius = 10
Theme.RadiusSmall = 6
Theme.RadiusLarge = 16

Theme.UIScale = 1

function Theme.gradient(rotation, from, to, transparencyFrom, transparencyTo)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = rotation or 90
	local colorSequence = ColorSequence.new({
		ColorSequenceKeypoint.new(0, from),
		ColorSequenceKeypoint.new(1, to)
	})
	gradient.Color = colorSequence
	local numberSequence = NumberSequence.new({
		NumberSequenceKeypoint.new(0, transparencyFrom or 0),
		NumberSequenceKeypoint.new(1, transparencyTo or 0)
	})
	gradient.Transparency = numberSequence
	return gradient
end

function Theme.rarityColor(index)
	local palette = {
		Theme.Colors.Blue,
		Theme.Colors.Cyan,
		Theme.Colors.Green,
		Theme.Colors.Yellow,
		Theme.Colors.Orange,
		Theme.Colors.Purple
	}
	return palette[((index - 1) % #palette) + 1]
end

return Theme
