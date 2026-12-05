local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)
local Builder = require(script.Parent.Builder)
local Layout = require(script.Parent.Layout)

local Signage = {}

local function entranceSign(parent, spec)
	local position = spec.position
	local facing = spec.facing.Unit
	local right = Vector3.new(-facing.Z, 0, facing.X)
	local folder = Builder.model(parent, "ZoneSign_" .. string.gsub(spec.title, "%s+", ""))

	Builder.groundPad(folder, position, 50, 14, Color3.fromRGB(116, 118, 120), Enum.Material.Concrete)
	for _, side in ipairs({ -1, 1 }) do
		local postPosition = position + right * (side * 17)
		Builder.box(folder, CFrame.new(postPosition.X, 6.6, postPosition.Z), Vector3.new(1.2, 13.2, 1.2), Color3.fromRGB(58, 66, 78), Enum.Material.Metal, {
			cancollide = true,
			castshadow = true
		})
	end
	local boardCenter = position + Vector3.new(0, 12.4, 0)
	local boardCF = CFrame.lookAt(boardCenter, boardCenter + facing)
	Builder.box(folder, boardCF, Vector3.new(45, 12, 1.2), Color3.fromRGB(10, 20, 32), Enum.Material.Metal, {
		cancollide = true,
		castshadow = true,
		name = "Board"
	})
	Builder.box(folder, boardCF * CFrame.new(0, 0, 0.75), Vector3.new(43, 10.4, 0.2), Color3.fromRGB(18, 34, 52), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.box(folder, boardCF * CFrame.new(0, 5.3, 0.9), Vector3.new(45, 0.5, 0.25), Color3.fromRGB(0, 200, 255), Enum.Material.Neon, {
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	Builder.box(folder, boardCF * CFrame.new(0, -5.3, 0.9), Vector3.new(45, 0.5, 0.25), Color3.fromRGB(0, 200, 255), Enum.Material.Neon, {
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	local board = Builder.box(folder, boardCF * CFrame.new(0, 0, 0.9), Vector3.new(44, 11, 0.3), Color3.fromRGB(9, 18, 28), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false,
		name = "Face"
	})
	Builder.billboard(board, spec.title, spec.subtitle, {
		size = UDim2.fromOffset(460, 120),
		offset = Vector3.new(0, 0, 0),
		maxDistance = 520,
		strokeColor = Color3.fromRGB(0, 200, 255),
		backgroundColor = Color3.fromRGB(8, 18, 30),
		backgroundTransparency = 0.05,
		textColor = Color3.fromRGB(238, 248, 255),
		subtitleColor = Color3.fromRGB(0, 210, 255)
	})
	local lightBulb = Builder.ball(folder, boardCenter + Vector3.new(0, 7, 0), 0.8, Color3.fromRGB(0, 225, 255), {
		material = Enum.Material.Neon,
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	Builder.pointLight(lightBulb, Color3.fromRGB(0, 210, 255), 1.8, 34)
	return folder
end

function Signage.warning(parent, position, facing, text, opts)
	opts = opts or {}
	local folder = Builder.model(parent, "WarningSign")
	local facingUnit = facing.Unit
	local boardCenter = position + Vector3.new(0, 5.4, 0)
	local boardCF = CFrame.lookAt(boardCenter, boardCenter + facingUnit)
	Builder.cylinder(folder, position + Vector3.new(0, 2, 0), 0.18, 4, Color3.fromRGB(80, 86, 94), {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = false
	})
	local board = Builder.box(folder, boardCF, Vector3.new(6.5, 6.5, 0.3), opts.color or Color3.fromRGB(242, 192, 46), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false,
		name = "Warning"
	})
	Builder.surfaceText(board, Enum.NormalId.Front, text, {
		textColor = opts.textColor or Color3.fromRGB(24, 24, 24),
		backgroundTransparency = 1,
		font = Enum.Font.GothamBlack,
		padding = 4
	})
	return folder
end

function Signage.build(parent)
	local folder = Builder.folder(parent, "Signage")
	for _, spec in ipairs(Layout.ZoneSigns) do
		entranceSign(folder, spec)
	end

	local warnings = {
		{ position = Vector3.new(-700, 0, -505), facing = Vector3.new(0, 0, 1), text = "DANGER\nHIGH VOLTAGE" },
		{ position = Vector3.new(-760, 0, -505), facing = Vector3.new(0, 0, 1), text = "AUTHORIZED\nPERSONNEL" },
		{ position = Vector3.new(-380, 0, -85), facing = Vector3.new(0, 0, 1), text = "SUBSTATION\nKEEP OUT" },
		{ position = Vector3.new(-120, 0, -85), facing = Vector3.new(0, 0, 1), text = "DANGER\nLIVE WIRES" },
		{ position = Vector3.new(-640, 0, 690), facing = Vector3.new(0, 0, 1), text = "DAM\nNO CLIMBING" },
		{ position = Vector3.new(500, 0, -905), facing = Vector3.new(0, 0, 1), text = "TURBINE\nKEEP CLEAR" },
		{ position = Vector3.new(850, 0, 945), facing = Vector3.new(0, 0, -1), text = "SOLAR ARRAY\nHIGH VOLTAGE" }
	}
	for _, spec in ipairs(warnings) do
		Signage.warning(folder, spec.position, spec.facing, spec.text)
	end

	local junction = Builder.model(folder, "JunctionSign")
	local position = Vector3.new(-480, 0, -25)
	for _, offset in ipairs({ Vector3.new(-5, 0, 0), Vector3.new(5, 0, 0) }) do
		Builder.cylinder(junction, position + offset + Vector3.new(0, 4, 0), 0.18, 8, Color3.fromRGB(82, 88, 96), {
			material = Enum.Material.Metal,
			cancollide = false,
			castshadow = false
		})
	end
	Builder.billboard(Builder.box(junction, CFrame.new(position.X, 8.2, position.Z), Vector3.new(12, 3.4, 0.4), Color3.fromRGB(16, 74, 48), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	}), "POWER STATION", "1.2 KM NORTH", {
		size = UDim2.fromOffset(320, 80),
		maxDistance = 240,
		strokeColor = Color3.fromRGB(46, 204, 113)
	})

	return folder
end

return Signage
