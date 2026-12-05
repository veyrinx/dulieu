local CollectionService = game:GetService("CollectionService")

local Shared = script.Parent.Parent.Shared
local Config = require(Shared.Config)
local Util = require(Shared.Util)

local Builder = {}

local DEFAULT_COLOR = Color3.fromRGB(170, 176, 184)

function Builder.folder(parent, name)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

function Builder.model(parent, name)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end

function Builder.part(parent, props)
	local part = Instance.new("Part")
	part.Anchored = props.anchored ~= false
	part.Size = props.size or Vector3.new(4, 4, 4)
	if props.cf then
		part.CFrame = props.cf
	else
		part.Position = props.pos or props.position or Vector3.zero
	end
	part.Color = props.color or DEFAULT_COLOR
	part.Material = props.material or Enum.Material.SmoothPlastic
	part.Transparency = props.transparency or 0
	part.Reflectance = props.reflectance or 0
	part.CanCollide = props.cancollide ~= false
	part.CanQuery = props.canquery ~= false
	part.CanTouch = props.cantouch ~= false
	part.CastShadow = props.castshadow ~= false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if props.shape then
		part.Shape = props.shape
	end
	if props.name then
		part.Name = props.name
	end
	if props.transparency and props.transparency > 0.5 then
		part.CastShadow = false
	end
	part.Parent = props.parent or parent
	return part
end

function Builder.box(parent, cf, size, color, material, extra)
	local props = extra or {}
	props.cf = cf
	props.size = size
	props.color = color
	props.material = material
	return Builder.part(parent, props)
end

function Builder.wedge(parent, cf, size, color, material, extra)
	local props = extra or {}
	props.cf = cf
	props.size = size
	props.color = color
	props.material = material
	props.shape = Enum.PartType.Wedge
	return Builder.part(parent, props)
end

function Builder.ball(parent, pos, radius, color, extra)
	local props = extra or {}
	props.cf = CFrame.new(pos)
	props.size = Vector3.new(radius * 2, radius * 2, radius * 2)
	props.color = color
	props.shape = Enum.PartType.Ball
	return Builder.part(parent, props)
end

function Builder.cylinder(parent, pos, radius, height, color, extra)
	local props = extra or {}
	local axis = props.axis or "y"
	local cf = props.cf or (typeof(pos) == "CFrame" and pos or CFrame.new(pos))
	if axis == "y" then
		cf = cf * CFrame.Angles(0, 0, math.rad(90))
	elseif axis == "z" then
		cf = cf * CFrame.Angles(0, math.rad(90), 0)
	end
	props.cf = cf
	props.size = Vector3.new(height, radius * 2, radius * 2)
	props.color = color
	props.shape = Enum.PartType.Cylinder
	return Builder.part(parent, props)
end

function Builder.cylinderBetween(parent, pointA, pointB, radius, color, extra)
	local props = extra or {}
	local startPoint = pointA
	local endPoint = pointB
	local delta = endPoint - startPoint
	local length = delta.Magnitude
	if length <= 0.001 then
		length = 0.001
	end
	local xAxis = delta.Unit
	local up = Vector3.new(0, 1, 0)
	if math.abs(xAxis.Y) > 0.98 then
		up = Vector3.new(0, 0, 1)
	end
	local zAxis = xAxis:Cross(up).Unit
	local yAxis = zAxis:Cross(xAxis).Unit
	local cf = CFrame.fromMatrix(startPoint + delta * 0.5, xAxis, yAxis, zAxis)
	props.cf = cf
	props.size = Vector3.new(length, radius * 2, radius * 2)
	props.color = color
	props.shape = Enum.PartType.Cylinder
	return Builder.part(parent, props)
end

function Builder.surfaceText(part, face, text, opts)
	opts = opts or {}
	local gui = Instance.new("SurfaceGui")
	gui.Name = opts.name or "SurfaceUI"
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = opts.pixelsPerStud or 42
	gui.AlwaysOnTop = opts.alwaysOnTop or false
	gui.LightInfluence = opts.lightInfluence or 0
	gui.Adornee = part
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = opts.backgroundTransparency or 1
	label.BackgroundColor3 = opts.backgroundColor or Color3.fromRGB(12, 20, 30)
	label.Text = text
	label.TextColor3 = opts.textColor or Color3.fromRGB(245, 248, 252)
	label.Font = opts.font or Enum.Font.GothamBold
	label.TextScaled = opts.textScaled ~= false
	label.TextWrapped = opts.textWrapped ~= false
	label.TextXAlignment = opts.alignX or Enum.TextXAlignment.Center
	label.TextYAlignment = opts.alignY or Enum.TextYAlignment.Center
	label.TextSize = opts.textSize or 28
	label.Parent = gui
	if opts.padding then
		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, opts.padding)
		padding.PaddingRight = UDim.new(0, opts.padding)
		padding.PaddingTop = UDim.new(0, opts.padding)
		padding.PaddingBottom = UDim.new(0, opts.padding)
		padding.Parent = label
	end
	return gui
end

function Builder.signBoard(parent, cf, size, text, opts)
	opts = opts or {}
	local boardColor = opts.boardColor or Color3.fromRGB(14, 24, 36)
	local board = Builder.box(parent, cf, size, boardColor, opts.material or Enum.Material.Metal, {
		cancollide = false,
		castshadow = false,
		name = opts.name or "Sign"
	})
	Builder.surfaceText(board, Enum.NormalId.Front, text, {
		textColor = opts.textColor or Color3.fromRGB(240, 246, 255),
		backgroundTransparency = 1,
		font = opts.font or Enum.Font.GothamBold,
		padding = opts.padding or 12
	})
	if opts.backText then
		Builder.surfaceText(board, Enum.NormalId.Back, opts.backText, {
			textColor = opts.textColor or Color3.fromRGB(240, 246, 255),
			backgroundTransparency = 1,
			font = opts.font or Enum.Font.GothamBold,
			padding = opts.padding or 12
		})
	end
	if opts.trimColor then
		local trim = Instance.new("SurfaceGui")
		trim.Name = "Trim"
		trim.Face = Enum.NormalId.Front
		trim.AlwaysOnTop = false
		trim.LightInfluence = 0
		trim.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		trim.PixelsPerStud = 42
		trim.Adornee = board
		trim.Parent = board
		local stroke = Instance.new("UIStroke")
		stroke.Color = opts.trimColor
		stroke.Thickness = 3
		stroke.Parent = trim
	end
	return board
end

function Builder.billboard(adornee, title, subtitle, opts)
	opts = opts or {}
	local gui = Instance.new("BillboardGui")
	gui.Name = opts.name or "Billboard"
	gui.Adornee = adornee
	gui.Size = opts.size or UDim2.fromOffset(360, 110)
	gui.StudsOffset = opts.offset or Vector3.new(0, 6, 0)
	gui.MaxDistance = opts.maxDistance or 320
	gui.AlwaysOnTop = opts.alwaysOnTop or false
	gui.LightInfluence = 0
	gui.Parent = adornee
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = opts.backgroundColor or Color3.fromRGB(10, 20, 32)
	frame.BackgroundTransparency = opts.backgroundTransparency or 0.08
	frame.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Color = opts.strokeColor or Color3.fromRGB(0, 170, 255)
	stroke.Thickness = 2
	stroke.Transparency = 0.15
	stroke.Parent = frame
	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.fromScale(1, subtitle and 0.62 or 1)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = title
	titleLabel.TextColor3 = opts.textColor or Color3.fromRGB(240, 247, 255)
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextScaled = true
	titleLabel.Parent = frame
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 14)
	padding.PaddingRight = UDim.new(0, 14)
	padding.PaddingTop = UDim.new(0, 6)
	padding.Parent = titleLabel
	if subtitle then
		local subLabel = Instance.new("TextLabel")
		subLabel.Size = UDim2.fromScale(1, 0.32)
		subLabel.Position = UDim2.fromScale(0, 0.64)
		subLabel.BackgroundTransparency = 1
		subLabel.Text = subtitle
		subLabel.TextColor3 = opts.subtitleColor or Color3.fromRGB(120, 200, 255)
		subLabel.Font = Enum.Font.GothamMedium
		subLabel.TextScaled = true
		subLabel.Parent = frame
		local subPadding = Instance.new("UIPadding")
		subPadding.PaddingLeft = UDim.new(0, 16)
		subPadding.PaddingRight = UDim.new(0, 16)
		subPadding.PaddingBottom = UDim.new(0, 8)
		subPadding.Parent = subLabel
	end
	return gui
end

function Builder.interact(part, action, payload, promptText, opts)
	opts = opts or {}
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = promptText or "Interact"
	prompt.ObjectText = opts.objectText or ""
	prompt.HoldDuration = opts.hold or 0.35
	prompt.MaxActivationDistance = opts.distance or 12
	prompt.RequiresLineOfSight = false
	prompt.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
	prompt:SetAttribute("EWAction", action)
	prompt:SetAttribute("EWPayload", payload and Util.jsonEncode(payload) or "{}")
	prompt.Parent = part
	CollectionService:AddTag(prompt, Config.InteractionTag)
	return prompt
end

function Builder.pointLight(part, color, brightness, range, opts)
	opts = opts or {}
	local light = Instance.new("PointLight")
	light.Color = color or Color3.fromRGB(255, 235, 200)
	light.Brightness = brightness or 1.6
	light.Range = range or 34
	light.Shadows = opts.shadows or false
	light.Enabled = false
	light.Parent = part
	if opts.night ~= false then
		CollectionService:AddTag(light, Config.NightLightTag)
	end
	if opts.enabled then
		light.Enabled = true
	end
	return light
end

function Builder.spotLight(part, face, color, brightness, range, angle, opts)
	opts = opts or {}
	local light = Instance.new("SpotLight")
	light.Face = face or Enum.NormalId.Front
	light.Color = color or Color3.fromRGB(255, 240, 210)
	light.Brightness = brightness or 3
	light.Range = range or 60
	light.Angle = angle or 70
	light.Shadows = opts.shadows or false
	light.Enabled = false
	light.Parent = part
	if opts.night ~= false then
		CollectionService:AddTag(light, Config.NightLightTag)
	end
	return light
end

function Builder.nightLamp(parent, pos, color, opts)
	opts = opts or {}
	local head = Builder.part(parent, {
		size = Vector3.new(2.2, 0.8, 1.2),
		pos = pos,
		color = color or Color3.fromRGB(255, 196, 80),
		material = Enum.Material.Neon,
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	Builder.pointLight(head, color, opts.brightness or 1.8, opts.range or 38, { shadows = opts.shadows })
	return head
end

function Builder.aviation(part, offset)
	local pos = part.Position + (offset or Vector3.new(0, 0, 0))
	local bulb = Builder.part(part.Parent, {
		size = Vector3.new(1.2, 1.2, 1.2),
		pos = pos,
		color = Color3.fromRGB(255, 40, 40),
		material = Enum.Material.Neon,
		cancollide = false,
		canquery = false,
		castshadow = false,
		name = "AviationLight"
	})
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 30, 30)
	light.Brightness = 3
	light.Range = 22
	light.Shadows = false
	light.Parent = bulb
	CollectionService:AddTag(light, Config.AviationTag)
	return bulb
end

function Builder.cable(parent, pointA, pointB, color, thickness, opts)
	opts = opts or {}
	local sag = opts.sag or math.min(10, (pointB - pointA).Magnitude * 0.035)
	local mid = pointA:Lerp(pointB, 0.5) - Vector3.new(0, sag, 0)
	local parts = {}

	local function makeNode(position)
		local node = Builder.part(parent, {
			size = Vector3.new(0.2, 0.2, 0.2),
			pos = position,
			transparency = 1,
			cancollide = false,
			canquery = false,
			cantouch = false,
			castshadow = false,
			name = "CableNode"
		})
		local attachment = Instance.new("Attachment")
		attachment.Name = "CableAttachment"
		attachment.Parent = node
		table.insert(parts, node)
		return attachment
	end

	local attachmentA = makeNode(pointA)
	local attachmentMid = makeNode(mid)
	local attachmentB = makeNode(pointB)

	local function makeBeam(attachment0, attachment1)
		local beam = Instance.new("Beam")
		beam.Attachment0 = attachment0
		beam.Attachment1 = attachment1
		beam.Color = ColorSequence.new(color or Color3.fromRGB(55, 60, 68))
		beam.Transparency = NumberSequence.new(opts.transparency or 0)
		beam.Width0 = thickness or 0.18
		beam.Width1 = thickness or 0.18
		beam.LightEmission = opts.lightEmission or 0
		beam.LightInfluence = opts.lightInfluence or 0.6
		beam.FaceCamera = true
		beam.Segments = 1
		beam.Texture = ""
		beam.TextureLength = 1
		beam.TextureSpeed = 0
		beam.Parent = attachment0.Parent
		return beam
	end

	makeBeam(attachmentA, attachmentMid)
	makeBeam(attachmentMid, attachmentB)
	return parts
end

function Builder.pipe(parent, pointA, pointB, radius, color, opts)
	opts = opts or {}
	local pipe = Builder.cylinderBetween(parent, pointA, pointB, radius, color, {
		material = opts.material or Enum.Material.Metal,
		reflectance = opts.reflectance or 0.08,
		canquery = opts.canquery ~= false,
		cancollide = opts.cancollide ~= false
	})
	if opts.flanges ~= false then
		local delta = pointB - pointA
		if delta.Magnitude > 3 then
			local xAxis = delta.Unit
			Builder.cylinderBetween(parent, pointA + xAxis * 0.5, pointA + xAxis * 1.1, radius * 1.35, color, {
				material = opts.material or Enum.Material.Metal,
				cancollide = false,
				canquery = false,
				castshadow = false
			})
		end
	end
	return pipe
end

function Builder.railing(parent, cf, length, height, color, opts)
	opts = opts or {}
	local spacing = opts.spacing or 10
	local postSize = opts.postSize or 0.3
	local railColor = color or Color3.fromRGB(120, 130, 142)
	local count = math.max(2, math.floor(length / spacing))
	for index = 0, count do
		local offset = -length / 2 + (length / count) * index
		Builder.box(parent, cf * CFrame.new(offset, height / 2, 0), Vector3.new(postSize, height, postSize), railColor, Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
	end
	Builder.box(parent, cf * CFrame.new(0, height, 0), Vector3.new(length, 0.26, 0.26), railColor, Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
	Builder.box(parent, cf * CFrame.new(0, height * 0.55, 0), Vector3.new(length, 0.18, 0.18), railColor, Enum.Material.Metal, {
		cancollide = false,
		castshadow = false
	})
end

function Builder.fence(parent, center, sizeX, sizeZ, height, opts)
	opts = opts or {}
	local color = opts.color or Color3.fromRGB(92, 102, 114)
	local postSpacing = opts.postSpacing or 12
	local gateGap = opts.gateGap or 0
	local gateSide = opts.gateSide or "South"
	local gateOffset = opts.gateOffset or 0
	local halfX = sizeX / 2
	local halfZ = sizeZ / 2
	local panelHeight = height - 1.2

	local function addPost(worldX, worldZ)
		Builder.box(parent, CFrame.new(worldX, center.Y + height / 2, worldZ), Vector3.new(0.4, height, 0.4), color, Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
	end

	local function addSpan(cf, startOffset, endOffset)
		local length = endOffset - startOffset
		if length <= 0.5 then
			return
		end
		local centerOffset = (startOffset + endOffset) / 2
		Builder.box(parent, cf * CFrame.new(centerOffset, panelHeight / 2, 0), Vector3.new(length, panelHeight, 0.18), color, Enum.Material.Metal, {
			transparency = opts.panelTransparency or 0.72,
			cancollide = true,
			castshadow = false
		})
		Builder.box(parent, cf * CFrame.new(centerOffset, height - 0.4, 0), Vector3.new(length, 0.25, 0.25), color, Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
		Builder.box(parent, cf * CFrame.new(centerOffset, 1.4, 0), Vector3.new(length, 0.2, 0.2), color, Enum.Material.Metal, {
			cancollide = false,
			castshadow = false
		})
	end

	local function sidePanel(cf, length, hasGate)
		if hasGate then
			addSpan(cf, -length / 2, gateOffset - gateGap / 2)
			addSpan(cf, gateOffset + gateGap / 2, length / 2)
		else
			addSpan(cf, -length / 2, length / 2)
		end
	end

	local northCf = CFrame.new(center.X, center.Y, center.Z - halfZ)
	local southCf = CFrame.new(center.X, center.Y, center.Z + halfZ)
	local westCf = CFrame.new(center.X - halfX, center.Y, center.Z) * CFrame.Angles(0, math.rad(-90), 0)
	local eastCf = CFrame.new(center.X + halfX, center.Y, center.Z) * CFrame.Angles(0, math.rad(-90), 0)

	sidePanel(northCf, sizeX, gateSide == "North")
	sidePanel(southCf, sizeX, gateSide == "South")
	sidePanel(westCf, sizeZ, gateSide == "West")
	sidePanel(eastCf, sizeZ, gateSide == "East")

	local function shouldSkipPost(worldX, worldZ, side)
		if gateGap <= 0 or side ~= gateSide then
			return false
		end
		if side == "South" or side == "North" then
			return math.abs(worldX - (center.X + gateOffset)) < gateGap / 2 + 2
		end
		return math.abs(worldZ - (center.Z + gateOffset)) < gateGap / 2 + 2
	end

	local postsX = math.max(1, math.floor(sizeX / postSpacing))
	for index = 0, postsX do
		local x = -halfX + (sizeX / postsX) * index
		if not shouldSkipPost(center.X + x, center.Z - halfZ, "North") then
			addPost(center.X + x, center.Z - halfZ)
		end
		if not shouldSkipPost(center.X + x, center.Z + halfZ, "South") then
			addPost(center.X + x, center.Z + halfZ)
		end
	end
	local postsZ = math.max(1, math.floor(sizeZ / postSpacing))
	for index = 0, postsZ do
		local z = -halfZ + (sizeZ / postsZ) * index
		if not shouldSkipPost(center.X - halfX, center.Z + z, "West") then
			addPost(center.X - halfX, center.Z + z)
		end
		if not shouldSkipPost(center.X + halfX, center.Z + z, "East") then
			addPost(center.X + halfX, center.Z + z)
		end
	end
end

function Builder.groundPad(parent, center, sizeX, sizeZ, color, material)
	return Builder.box(parent, CFrame.new(center.X, center.Y + 0.2, center.Z), Vector3.new(sizeX, 0.4, sizeZ), color or Color3.fromRGB(120, 124, 130), material or Enum.Material.Concrete, {
		cancollide = true,
		castshadow = false
	})
end

function Builder.hazardStripes(parent, cf, width, depth, colorA, colorB, count)
	local colors = { colorA or Color3.fromRGB(255, 196, 45), colorB or Color3.fromRGB(24, 26, 30) }
	local stripeWidth = width / count
	for index = 1, count do
		local offset = -width / 2 + stripeWidth * (index - 0.5)
		Builder.box(parent, cf * CFrame.new(offset, 0, 0), Vector3.new(stripeWidth, 0.1, depth), colors[(index % 2) + 1], Enum.Material.SmoothPlastic, {
			cancollide = false,
			canquery = false,
			castshadow = false
		})
	end
end

function Builder.tag(instance, tagName)
	CollectionService:AddTag(instance, tagName)
	return instance
end

function Builder.windowBand(parent, cf, width, depth, y, height, color, opts)
	opts = opts or {}
	local bandColor = color or Color3.fromRGB(30, 78, 112)
	local transparency = opts.transparency or 0.15
	local thickness = opts.thickness or 0.25
	local band = Builder.part(parent, {
		cf = cf * CFrame.new(0, y, 0),
		size = Vector3.new(width, height, depth),
		color = bandColor,
		material = opts.material or Enum.Material.Glass,
		transparency = transparency,
		reflectance = opts.reflectance or 0.2,
		cancollide = false,
		canquery = false,
		castshadow = false
	})
	CollectionService:AddTag(band, Config.WindowTag)
	band:SetAttribute("EWDayMaterial", Enum.Material.Glass)
	band:SetAttribute("EWDayColor", bandColor)
	return band
end

return Builder
