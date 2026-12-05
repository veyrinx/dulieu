local Builder = require(script.Parent.Builder)

local VehicleKit = {}

local function weld(part, root)
	local constraint = Instance.new("WeldConstraint")
	constraint.Part0 = part
	constraint.Part1 = root
	constraint.Parent = part
end

local function buildVisual(model, root, spec)
	local accent = spec.accentColor or Color3.fromRGB(0, 210, 255)
	local body = Builder.part(model, {
		size = Vector3.new(9.4, 1.6, 17),
		cf = root.CFrame * CFrame.new(0, 0.9, 0),
		color = spec.color or Color3.fromRGB(30, 44, 60),
		material = Enum.Material.SmoothPlastic,
		anchored = false,
		cancollide = false,
		castshadow = true
	})
	body.Name = "Hull"
	weld(body, root)

	local canopy = Builder.part(model, {
		size = Vector3.new(6.4, 2.6, 6.4),
		cf = root.CFrame * CFrame.new(0, 2.5, -1.2),
		color = Color3.fromRGB(26, 52, 72),
		material = Enum.Material.Glass,
		transparency = 0.22,
		reflectance = 0.25,
		anchored = false,
		cancollide = false,
		castshadow = false
	})
	canopy.Name = "Canopy"
	weld(canopy, root)

	local nose = Builder.part(model, {
		size = Vector3.new(6.6, 1.1, 5),
		cf = root.CFrame * CFrame.new(0, 0.9, -9.2),
		color = spec.color or Color3.fromRGB(30, 44, 60),
		material = Enum.Material.SmoothPlastic,
		anchored = false,
		cancollide = false,
		castshadow = false
	})
	weld(nose, root)

	local tail = Builder.part(model, {
		size = Vector3.new(8.4, 0.8, 3.6),
		cf = root.CFrame * CFrame.new(0, 2.1, 7.6),
		color = accent,
		material = Enum.Material.SmoothPlastic,
		anchored = false,
		cancollide = false,
		castshadow = false
	})
	weld(tail, root)

	for _, side in ipairs({ -1, 1 }) do
		local fin = Builder.part(model, {
			size = Vector3.new(0.7, 2.6, 5.6),
			cf = root.CFrame * CFrame.new(side * 4.4, 1.4, 5.4),
			color = spec.color or Color3.fromRGB(30, 44, 60),
			material = Enum.Material.SmoothPlastic,
			anchored = false,
			cancollide = false,
			castshadow = false
		})
		weld(fin, root)
	end

	for cornerX = -1, 1, 2 do
		for cornerZ = -1, 1, 2 do
			local thruster = Builder.part(model, {
				size = Vector3.new(2.6, 1.2, 4.4),
				cf = root.CFrame * CFrame.new(cornerX * 3.4, -1.1, cornerZ * 5.8),
				color = Color3.fromRGB(46, 54, 62),
				material = Enum.Material.Metal,
				anchored = false,
				cancollide = false,
				castshadow = false
			})
			weld(thruster, root)
			local glow = Builder.part(model, {
				size = Vector3.new(1.6, 0.35, 3.2),
				cf = root.CFrame * CFrame.new(cornerX * 3.4, -1.8, cornerZ * 5.8),
				color = accent,
				material = Enum.Material.Neon,
				anchored = false,
				cancollide = false,
				canquery = false,
				castshadow = false
			})
			glow.Name = "HoverGlow"
			weld(glow, root)
			local light = Instance.new("PointLight")
			light.Color = accent
			light.Brightness = 0.9
			light.Range = 12
			light.Parent = glow
		end
	end

	for _, side in ipairs({ -1, 1 }) do
		local headlight = Builder.part(model, {
			size = Vector3.new(1.6, 0.6, 0.4),
			cf = root.CFrame * CFrame.new(side * 2.8, 0.8, -11.4),
			color = Color3.fromRGB(230, 245, 255),
			material = Enum.Material.Neon,
			anchored = false,
			cancollide = false,
			canquery = false,
			castshadow = false
		})
		headlight.Name = "Headlight"
		weld(headlight, root)
		local light = Instance.new("SpotLight")
		light.Face = Enum.NormalId.Front
		light.Color = Color3.fromRGB(210, 235, 255)
		light.Brightness = 2.4
		light.Range = 46
		light.Angle = 60
		light.Parent = headlight
	end

	local stripe = Builder.part(model, {
		size = Vector3.new(0.8, 0.25, 14),
		cf = root.CFrame * CFrame.new(0, 1.7, 0),
		color = accent,
		material = Enum.Material.Neon,
		anchored = false,
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	weld(stripe, root)
end

function VehicleKit.build(spec)
	local model = Instance.new("Model")
	model.Name = "Vehicle_" .. spec.id

	local root = Builder.part(model, {
		size = Vector3.new(9.4, 2.2, 17),
		cf = CFrame.new(0, 500, 0),
		color = spec.color or Color3.fromRGB(30, 44, 60),
		material = Enum.Material.SmoothPlastic,
		transparency = 1,
		anchored = true,
		cancollide = false,
		canquery = true,
		castshadow = false
	})
	root.Name = "Root"
	model.PrimaryPart = root

	buildVisual(model, root, spec)

	local seat = Instance.new("VehicleSeat")
	seat.Name = "DriveSeat"
	seat.Size = Vector3.new(2.2, 0.6, 2.2)
	seat.CFrame = root.CFrame * CFrame.new(0, 3.6, -0.8)
	seat.Color = Color3.fromRGB(40, 52, 62)
	seat.Material = Enum.Material.SmoothPlastic
	seat.Anchored = false
	seat.CanCollide = false
	seat.Transparency = 0
	seat.Parent = model
	local seatWeld = Instance.new("WeldConstraint")
	seatWeld.Part0 = seat
	seatWeld.Part1 = root
	seatWeld.Parent = seat

	local velocity = Instance.new("BodyVelocity")
	velocity.Name = "HoverVelocity"
	velocity.MaxForce = Vector3.new(120000, 120000, 120000)
	velocity.P = 4200
	velocity.Velocity = Vector3.zero
	velocity.Parent = root

	local gyro = Instance.new("BodyGyro")
	gyro.Name = "HoverGyro"
	gyro.MaxTorque = Vector3.new(180000, 180000, 180000)
	gyro.P = 3200
	gyro.D = 180
	gyro.CFrame = root.CFrame
	gyro.Parent = root

	model:SetAttribute("VehicleId", spec.id)
	model:SetAttribute("HoverHeight", spec.hoverHeight or 3.4)
	model:SetAttribute("TopSpeed", spec.topSpeed or 60)
	model:SetAttribute("TurnSpeed", spec.turnSpeed or 1.4)
	model:SetAttribute("AccentColor", spec.accentColor or Color3.fromRGB(0, 210, 255))
	return model
end

return VehicleKit
