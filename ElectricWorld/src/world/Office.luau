local CollectionService = game:GetService("CollectionService")

local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)
local Builder = require(script.Parent.Builder)
local Layout = require(script.Parent.Layout)
local Landscaping = require(script.Parent.Landscaping)

local Office = {}

local NAVY = Color3.fromRGB(22, 34, 50)
local STEEL = Color3.fromRGB(128, 136, 146)
local GLASS = Color3.fromRGB(46, 120, 156)
local CYAN = Color3.fromRGB(0, 210, 255)

local function windowStrip(parent, cf, size, color)
	local part = Builder.box(parent, cf, size, color or GLASS, Enum.Material.Glass, {
		transparency = 0.18,
		reflectance = 0.18,
		cancollide = false,
		canquery = false,
		castshadow = false,
		name = "Window"
	})
	CollectionService:AddTag(part, Config.WindowTag)
	part:SetAttribute("EWDayColor", color or GLASS)
	return part
end

local function plant(parent, position, scale)
	scale = scale or 1
	local model = Builder.model(parent, "IndoorPlant")
	Builder.cylinder(model, position + Vector3.new(0, 1.6 * scale, 0), 1.9 * scale, 3.2 * scale, Color3.fromRGB(74, 76, 82), {
		material = Enum.Material.Concrete,
		cancollide = false
	})
	Builder.ball(model, position + Vector3.new(0, 5.4 * scale, 0), 3.4 * scale, Color3.fromRGB(48, 118, 62), {
		material = Enum.Material.Grass,
		cancollide = false,
		castshadow = false
	})
	Builder.ball(model, position + Vector3.new(1.8 * scale, 7.2 * scale, 0.7 * scale), 2.2 * scale, Color3.fromRGB(62, 142, 74), {
		material = Enum.Material.Grass,
		cancollide = false,
		castshadow = false
	})
	Builder.ball(model, position + Vector3.new(-1.5 * scale, 6.5 * scale, -1.1 * scale), 2.4 * scale, Color3.fromRGB(42, 108, 58), {
		material = Enum.Material.Grass,
		cancollide = false,
		castshadow = false
	})
	return model
end

local function chair(parent, cf, color)
	local model = Builder.model(parent, "Chair")
	Builder.box(model, cf * CFrame.new(0, 1.6, 0), Vector3.new(3, 0.5, 3), color or Color3.fromRGB(42, 52, 66), Enum.Material.SmoothPlastic, {
		cancollide = false
	})
	Builder.box(model, cf * CFrame.new(0, 3.2, 1.3), Vector3.new(3, 3, 0.4), color or Color3.fromRGB(42, 52, 66), Enum.Material.SmoothPlastic, {
		cancollide = false
	})
	Builder.cylinder(model, (cf * CFrame.new(0, 0.9, 0)).Position, 0.3, 1.4, Color3.fromRGB(94, 100, 110), {
		material = Enum.Material.Metal,
		cancollide = false
	})
	Builder.cylinder(model, (cf * CFrame.new(0, 0.2, 0)).Position, 1.3, 0.3, Color3.fromRGB(54, 60, 70), {
		material = Enum.Material.Metal,
		cancollide = false
	})
	return model
end

local function desk(parent, cf)
	local model = Builder.model(parent, "Desk")
	Builder.box(model, cf * CFrame.new(0, 3, 0), Vector3.new(9, 0.4, 5), Color3.fromRGB(214, 208, 196), Enum.Material.Marble, {
		cancollide = true
	})
	Builder.box(model, cf * CFrame.new(-4, 1.6, 0), Vector3.new(0.5, 3, 4.6), Color3.fromRGB(88, 94, 104), Enum.Material.Metal, {
		cancollide = false
	})
	Builder.box(model, cf * CFrame.new(4, 1.6, 0), Vector3.new(0.5, 3, 4.6), Color3.fromRGB(88, 94, 104), Enum.Material.Metal, {
		cancollide = false
	})
	local screen = Builder.box(model, cf * CFrame.new(0, 5.2, -1.6), Vector3.new(4.4, 2.6, 0.25), Color3.fromRGB(24, 48, 68), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(screen, Enum.NormalId.Back, "GRID CONTROL", {
		textColor = Color3.fromRGB(0, 220, 255),
		backgroundTransparency = 0.25,
		backgroundColor = Color3.fromRGB(8, 16, 26),
		font = Enum.Font.Code,
		padding = 2
	})
	Builder.pointLight(screen, Color3.fromRGB(0, 190, 255), 0.6, 8, { night = false, enabled = true })
	chair(model, cf * CFrame.new(0, 0, 4.4))
	return model
end

local function buildLobby(parent)
	local folder = Builder.model(parent, "CompanyLobby")
	local center = Vector3.new(800, 0, 235)
	Builder.box(folder, CFrame.new(center.X, 0.7, center.Z), Vector3.new(118, 0.6, 100), Color3.fromRGB(170, 164, 152), Enum.Material.Marble, {
		cancollide = true,
		castshadow = false
	})
	Builder.box(folder, CFrame.new(center.X, 11.7, center.Z), Vector3.new(118, 0.5, 100), Color3.fromRGB(34, 44, 58), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	for _, offset in ipairs({ -30, 0, 30 }) do
		local strip = Builder.box(folder, CFrame.new(center.X + offset, 11.35, center.Z), Vector3.new(2.6, 0.15, 88), Color3.fromRGB(214, 240, 255), Enum.Material.Neon, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		Builder.pointLight(strip, Color3.fromRGB(200, 232, 255), 1.6, 36, { night = false, enabled = true })
	end

	local logoWall = Builder.box(folder, CFrame.new(center.X, 6.6, center.Z + 49), Vector3.new(74, 10, 0.4), Color3.fromRGB(14, 24, 38), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false,
		name = "LogoWall"
	})
	Builder.surfaceText(logoWall, Enum.NormalId.Front, "ELECTRIC WORLD", {
		textColor = CYAN,
		backgroundTransparency = 1,
		font = Enum.Font.GothamBlack,
		padding = 5
	})
	local boltColor = Color3.fromRGB(0, 218, 255)
	Builder.box(folder, CFrame.new(center.X - 32, 6.4, center.Z + 48.5) * CFrame.Angles(0, 0, math.rad(18)), Vector3.new(1.6, 7, 0.5), boltColor, Enum.Material.Neon, {
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	Builder.box(folder, CFrame.new(center.X - 29, 8.6, center.Z + 48.5) * CFrame.Angles(0, 0, math.rad(-26)), Vector3.new(1.4, 5.4, 0.5), boltColor, Enum.Material.Neon, {
		cancollide = false,
		canquery = false,
		castshadow = false
	})

	local reception = Builder.model(folder, "Reception")
	local deskCF = CFrame.new(center.X, 0, center.Z + 20)
	Builder.box(reception, deskCF * CFrame.new(0, 2.8, 0), Vector3.new(34, 0.5, 8), Color3.fromRGB(212, 206, 192), Enum.Material.Marble, {
		cancollide = true
	})
	Builder.box(reception, deskCF * CFrame.new(0, 1.4, 3.4), Vector3.new(34, 2.8, 1), Color3.fromRGB(36, 48, 64), Enum.Material.Metal, {
		cancollide = false
	})
	Builder.box(reception, deskCF * CFrame.new(0, 1.4, -3.4), Vector3.new(34, 2.8, 1), Color3.fromRGB(36, 48, 64), Enum.Material.Metal, {
		cancollide = false
	})
	Builder.box(reception, deskCF * CFrame.new(0, 6, -4.4), Vector3.new(30, 3.6, 1.4), Color3.fromRGB(18, 30, 44), Enum.Material.Metal, {
		cancollide = false,
		castshadow = true
	})
	local logoBoard = Builder.box(reception, deskCF * CFrame.new(0, 6, -5.15), Vector3.new(27, 2.8, 0.2), Color3.fromRGB(12, 22, 34), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false,
		name = "ReceptionScreen"
	})
	Builder.surfaceText(logoBoard, Enum.NormalId.Back, "ELECTRIC WORLD CO.\nGRID OPERATIONS", {
		textColor = CYAN,
		backgroundTransparency = 1,
		font = Enum.Font.GothamBold,
		padding = 3
	})
	local terminal = Builder.box(reception, deskCF * CFrame.new(0, 4.1, 1.2), Vector3.new(4.6, 2.1, 1.2), Color3.fromRGB(26, 38, 52), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false,
		name = "CompanyTerminal"
	})
	Builder.surfaceText(terminal, Enum.NormalId.Top, "COMPANY", {
		textColor = Color3.fromRGB(0, 225, 255),
		backgroundTransparency = 0.35,
		backgroundColor = Color3.fromRGB(6, 14, 24),
		font = Enum.Font.GothamBold,
		padding = 2
	})
	Builder.interact(terminal, "OpenCompanyApp", {}, "Open Company Hub", { hold = 0.2, distance = 10, objectText = "ELECTRIC WORLD COMPANY" })
	chair(reception, deskCF * CFrame.new(-7, 0, 5))
	chair(reception, deskCF * CFrame.new(7, 0, 5))

	local clockStand = Builder.model(folder, "EngineerClockStation")
	local clockCF = CFrame.new(center.X + 34, 0, center.Z + 16)
	Builder.box(clockStand, clockCF * CFrame.new(0, 1.5, 0), Vector3.new(4, 3, 3), Color3.fromRGB(34, 46, 62), Enum.Material.Metal, {
		cancollide = true
	})
	local clockScreen = Builder.box(clockStand, clockCF * CFrame.new(0, 5.4, 0), Vector3.new(5, 3.4, 0.4), Color3.fromRGB(18, 40, 58), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(clockScreen, Enum.NormalId.Back, "ENGINEER\nCLOCK STATION", {
		textColor = Color3.fromRGB(120, 230, 255),
		backgroundTransparency = 0.2,
		backgroundColor = Color3.fromRGB(8, 18, 30),
		font = Enum.Font.GothamBold,
		padding = 3
	})
	Builder.interact(clockScreen, "ClockStation", { jobId = "engineer" }, "Clock In / Out", { hold = 0.5, distance = 10, objectText = "ELECTRICAL ENGINEER" })

	local gridKiosk = Builder.model(folder, "GridKiosk")
	local gridCF = CFrame.new(center.X - 34, 0, center.Z + 14)
	Builder.box(gridKiosk, gridCF * CFrame.new(0, 3, 0), Vector3.new(3, 6, 2.4), Color3.fromRGB(20, 30, 44), Enum.Material.Metal, {
		cancollide = true
	})
	local gridScreen = Builder.box(gridKiosk, gridCF * CFrame.new(0, 5.2, 1.25), Vector3.new(2.6, 3, 0.25), Color3.fromRGB(12, 32, 48), Enum.Material.Neon, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(gridScreen, Enum.NormalId.Back, "GRID", {
		textColor = Color3.fromRGB(0, 40, 60),
		backgroundTransparency = 1,
		font = Enum.Font.GothamBlack,
		padding = 2
	})
	Builder.interact(gridScreen, "OpenGridApp", {}, "Open Power Grid", { hold = 0.2, distance = 10, objectText = "SCADA TERMINAL" })

	local elevatorWall = Builder.model(folder, "Elevators")
	local elevatorX = center.X - 56
	for index = 0, 2 do
		local doorZ = center.Z - 40 + index * 26
		Builder.box(elevatorWall, CFrame.new(elevatorX, 5.4, doorZ), Vector3.new(0.6, 10, 10), Color3.fromRGB(84, 92, 104), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
		Builder.box(elevatorWall, CFrame.new(elevatorX + 0.4, 5.4, doorZ - 2.6), Vector3.new(0.3, 9.2, 4.4), Color3.fromRGB(148, 158, 168), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
		Builder.box(elevatorWall, CFrame.new(elevatorX + 0.4, 5.4, doorZ + 2.6), Vector3.new(0.3, 9.2, 4.4), Color3.fromRGB(148, 158, 168), Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
		local indicator = Builder.box(elevatorWall, CFrame.new(elevatorX + 0.4, 11.4, doorZ), Vector3.new(0.3, 0.8, 2.4), Color3.fromRGB(255, 172, 60), Enum.Material.Neon, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		Builder.surfaceText(indicator, Enum.NormalId.Right, tostring(index + 1), {
			textColor = Color3.fromRGB(30, 20, 4),
			backgroundTransparency = 1,
			font = Enum.Font.GothamBlack
		})
	end

	local meeting = Builder.model(folder, "MeetingRoom")
	local meetingCF = CFrame.new(center.X + 32, 0, center.Z - 22)
	Builder.box(meeting, meetingCF * CFrame.new(0, 5.4, 0), Vector3.new(0.2, 9, 28), Color3.fromRGB(98, 168, 198), Enum.Material.Glass, {
		transparency = 0.45,
		cancollide = false,
		castshadow = false
	})
	Builder.box(meeting, meetingCF * CFrame.new(-8, 5.4, 14), Vector3.new(16, 9, 0.2), Color3.fromRGB(98, 168, 198), Enum.Material.Glass, {
		transparency = 0.45,
		cancollide = false,
		castshadow = false
	})
	Builder.box(meeting, meetingCF * CFrame.new(0, 3, 0), Vector3.new(16, 0.5, 7), Color3.fromRGB(60, 48, 40), Enum.Material.WoodPlanks, {
		cancollide = false
	})
	for _, offset in ipairs({ Vector3.new(-4, 0, -3.4), Vector3.new(0, 0, -3.4), Vector3.new(4, 0, -3.4), Vector3.new(-4, 0, 3.4), Vector3.new(0, 0, 3.4), Vector3.new(4, 0, 3.4) }) do
		chair(meeting, meetingCF * CFrame.new(offset.X, 0, offset.Z) * CFrame.Angles(0, offset.Z > 0 and math.pi or 0, 0), Color3.fromRGB(44, 58, 76))
	end
	local meetingScreen = Builder.box(meeting, meetingCF * CFrame.new(0, 6.4, -13.8), Vector3.new(12, 4.6, 0.3), Color3.fromRGB(10, 24, 38), Enum.Material.SmoothPlastic, {
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(meetingScreen, Enum.NormalId.Back, "POWERING TOMORROW", {
		textColor = Color3.fromRGB(0, 220, 255),
		backgroundTransparency = 1,
		font = Enum.Font.GothamBlack
	})

	for _, position in ipairs({
		Vector3.new(744, 0, 190),
		Vector3.new(856, 0, 190),
		Vector3.new(744, 0, 282),
		Vector3.new(856, 0, 282),
		Vector3.new(770, 0, 232),
		Vector3.new(830, 0, 232)
	}) do
		plant(folder, position, 0.9)
	end

	for _, position in ipairs({
		Vector3.new(752, 0, 214),
		Vector3.new(848, 0, 214),
		Vector3.new(752, 0, 252),
		Vector3.new(848, 0, 252)
	}) do
		local seat = Builder.model(folder, "LobbySeat")
		Builder.box(seat, CFrame.new(position.X, 1.7, position.Z), Vector3.new(7, 0.5, 2.6), Color3.fromRGB(48, 64, 84), Enum.Material.SmoothPlastic, { cancollide = false })
		Builder.box(seat, CFrame.new(position.X, 3, position.Z + 1.2), Vector3.new(7, 2.2, 0.4), Color3.fromRGB(48, 64, 84), Enum.Material.SmoothPlastic, { cancollide = false })
	end
	return folder
end

local function buildExterior(parent)
	local folder = Builder.model(parent, "HeadquartersTower")
	local spec = Layout.HQ
	local center = spec.center
	local width = spec.width
	local depth = spec.depth
	local height = spec.height

	Builder.groundPad(folder, center, width + 34, depth + 30, Color3.fromRGB(134, 132, 126), Enum.Material.Concrete)

	local bodyColor = Color3.fromRGB(32, 42, 56)
	Builder.box(folder, CFrame.new(center.X, 90, center.Z), Vector3.new(width - 8, 156, depth - 8), bodyColor, Enum.Material.Concrete, {
		cancollide = false,
		castshadow = true,
		name = "TowerCore"
	})

	local wallColor = Color3.fromRGB(54, 68, 86)
	local frontZ = center.Z - depth / 2
	local backZ = center.Z + depth / 2
	local leftX = center.X - width / 2
	local rightX = center.X + width / 2
	Builder.box(folder, CFrame.new(center.X, 90, backZ), Vector3.new(width, 168, 2), wallColor, Enum.Material.Concrete, { cancollide = true, castshadow = true })
	Builder.box(folder, CFrame.new(leftX, 90, center.Z), Vector3.new(2, 168, depth), wallColor, Enum.Material.Concrete, { cancollide = true, castshadow = true })
	Builder.box(folder, CFrame.new(rightX, 90, center.Z), Vector3.new(2, 168, depth), wallColor, Enum.Material.Concrete, { cancollide = true, castshadow = true })
	Builder.box(folder, CFrame.new(center.X, 90, frontZ), Vector3.new(width, 156, 2), wallColor, Enum.Material.Concrete, { cancollide = true, castshadow = true })
	Builder.box(folder, CFrame.new(center.X - 25.5, 6, frontZ), Vector3.new(51, 12, 2), wallColor, Enum.Material.Concrete, { cancollide = true, castshadow = true })
	Builder.box(folder, CFrame.new(center.X + 25.5, 6, frontZ), Vector3.new(51, 12, 2), wallColor, Enum.Material.Concrete, { cancollide = true, castshadow = true })

	Builder.box(folder, CFrame.new(center.X, height + 2, center.Z), Vector3.new(width + 6, 4, depth + 6), Color3.fromRGB(42, 52, 66), Enum.Material.Concrete, {
		cancollide = true,
		castshadow = true,
		name = "Roof"
	})

	for floor = 2, 17 do
		local y = floor * 9.2
		windowStrip(folder, CFrame.new(center.X, y, frontZ - 1.05), Vector3.new(width - 12, 5.8, 0.35))
		windowStrip(folder, CFrame.new(center.X, y, backZ + 1.05), Vector3.new(width - 12, 5.8, 0.35))
		windowStrip(folder, CFrame.new(leftX - 1.05, y, center.Z), Vector3.new(0.35, 5.8, depth - 12))
		windowStrip(folder, CFrame.new(rightX + 1.05, y, center.Z), Vector3.new(0.35, 5.8, depth - 12))
	end

	for index = 0, 10 do
		local offset = -width / 2 + 10 + index * 11
		if offset < width / 2 - 8 then
			Builder.box(folder, CFrame.new(center.X + offset, 90, frontZ - 1.4), Vector3.new(0.5, 150, 0.6), CYAN, Enum.Material.Metal, {
				cancollide = false,
				castshadow = false,
				transparency = 0.2
			})
		end
	end

	local doorCF = CFrame.new(center.X, 6, frontZ + 0.2)
	for _, side in ipairs({ -1, 1 }) do
		Builder.box(folder, doorCF * CFrame.new(side * 5, 0, -0.8), Vector3.new(9.6, 10.5, 0.4), Color3.fromRGB(88, 172, 204), Enum.Material.Glass, {
			transparency = 0.35,
			reflectance = 0.2,
			cancollide = false,
			castshadow = false
		})
		Builder.box(folder, doorCF * CFrame.new(side * 5, 0, -0.55), Vector3.new(0.3, 10.6, 0.5), Color3.fromRGB(54, 64, 76), Enum.Material.Metal, { cancollide = false })
	end
	Builder.box(folder, doorCF * CFrame.new(0, 5.6, -0.6), Vector3.new(20, 0.6, 0.6), Color3.fromRGB(54, 64, 76), Enum.Material.Metal, { cancollide = false })
	Builder.box(folder, doorCF * CFrame.new(0, 10.8, -0.4), Vector3.new(26, 1.2, 1.2), Color3.fromRGB(32, 44, 60), Enum.Material.Metal, { cancollide = false })

	local canopy = Builder.box(folder, CFrame.new(center.X, 12.6, frontZ - 5.4), Vector3.new(38, 0.9, 10), Color3.fromRGB(36, 48, 64), Enum.Material.Metal, {
		cancollide = false,
		castshadow = true
	})
	for _, side in ipairs({ -1, 1 }) do
		local lamp = Builder.box(folder, CFrame.new(center.X + side * 14, 12, frontZ - 8.6), Vector3.new(3, 0.3, 3), Color3.fromRGB(230, 244, 255), Enum.Material.Neon, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		Builder.pointLight(lamp, Color3.fromRGB(220, 240, 255), 1.8, 24)
	end

	local signPart = Builder.box(folder, CFrame.new(center.X, 17.4, frontZ - 1.6), Vector3.new(52, 5.4, 0.6), Color3.fromRGB(10, 20, 32), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false,
		name = "HQSign"
	})
	Builder.billboard(signPart, "ELECTRIC WORLD", "POWER COMPANY HQ", {
		size = UDim2.fromOffset(440, 116),
		offset = Vector3.new(0, 0, 0),
		maxDistance = 620,
		strokeColor = CYAN
	})

	for _, side in ipairs({ -1, 1 }) do
		Builder.box(folder, CFrame.new(center.X + side * 34, 0.7, frontZ - 12), Vector3.new(10, 1.4, 8), Color3.fromRGB(142, 140, 134), Enum.Material.Concrete, {
			cancollide = false,
			castshadow = false
		})
		plant(folder, Vector3.new(center.X + side * 42, 0, frontZ - 11), 1.5)
	end

	local crown = Builder.model(folder, "RoofCrown")
	Builder.cylinder(crown, Vector3.new(center.X, height + 5, center.Z), 20, 2, Color3.fromRGB(54, 64, 78), {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = false
	})
	for _, offset in ipairs({ Vector3.new(-3.6, 6, 8), Vector3.new(-2.2, 6, 9.2), Vector3.new(-0.7, 6, 8.4) }) do
		Builder.box(crown, CFrame.new(center.X + offset.X, height + offset.Y, center.Z + offset.Z), Vector3.new(2, 12, 2), Color3.fromRGB(70, 78, 90), Enum.Material.Metal, {
			cancollide = false,
			castshadow = true
		})
	end
	local mast = Builder.cylinder(crown, Vector3.new(center.X, height + 18, center.Z), 0.6, 26, Color3.fromRGB(190, 198, 208), {
		material = Enum.Material.Metal,
		cancollide = false,
		castshadow = false
	})
	Builder.aviation(mast, Vector3.new(0, 13.5, 0))
	local roofSign = Builder.box(crown, CFrame.new(center.X, height + 11, center.Z + depth / 2 - 5), Vector3.new(width * 0.72, 7, 1), Color3.fromRGB(8, 16, 26), Enum.Material.Metal, {
		cancollide = false,
		castshadow = false,
		name = "RoofSign"
	})
	Builder.billboard(roofSign, "ELECTRIC WORLD", "POWERING THE NATION", {
		size = UDim2.fromOffset(520, 120),
		offset = Vector3.new(0, 0, 0),
		maxDistance = 900,
		strokeColor = CYAN
	})

	local helipad = Builder.cylinder(crown, Vector3.new(center.X, height + 4.4, center.Z - 24), 16, 0.4, Color3.fromRGB(44, 52, 64), {
		material = Enum.Material.Concrete,
		cancollide = false,
		castshadow = false
	})
	Builder.surfaceText(helipad, Enum.NormalId.Top, "H", {
		textColor = Color3.fromRGB(230, 240, 250),
		backgroundTransparency = 1,
		font = Enum.Font.GothamBlack
	})

	for _, offset in ipairs({ Vector3.new(-52, 0, -66), Vector3.new(52, 0, -66), Vector3.new(-52, 0, 66), Vector3.new(52, 0, 66) }) do
		Landscaping.tree(folder, center + offset, 0.9, "oak")
	end
	return folder
end

function Office.build(parent)
	local folder = Builder.folder(parent, "ElectricWorldHQ")
	buildExterior(folder)
	buildLobby(folder)
	return folder
end

return Office
