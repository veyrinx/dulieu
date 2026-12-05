local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Theme = require(EW.Shared.Theme)
local Missions = require(EW.Gameplay.Missions)
local Upgrades = require(EW.Gameplay.Upgrades)
local Util = require(EW.Shared.Util)
local UIBuilder = require(script.Parent.Parent.UIBuilder)
local Common = require(script.Parent.Common)

local MissionsApp = {}

MissionsApp.id = "missions"
MissionsApp.label = "MISSIONS"
MissionsApp.letter = "MS"
MissionsApp.color = Theme.Colors.Cyan
MissionsApp.order = 1

local COLORS = Theme.Colors
local FONTS = Theme.Fonts

local function humanizeJob(jobId)
	if not jobId then
		return "ANY CREW"
	end
	return string.upper((jobId:gsub("_", " ")))
end

function MissionsApp.render(parent, ctx)
	local profile = ctx.state("profile")
	local scroll = Common.scroll(parent)
	if not profile then
		Common.empty(scroll, "Loading mission network...", 0)
		return
	end

	local order = 0
	local function nextOrder()
		order += 1
		return order
	end

	local activeCount = Util.countTable(profile.activeMissions or {})
	local maxSlots = Upgrades.maxMissionSlots(Upgrades.getLevel(profile, "mission_logistics"))
	local activeHeader = Common.card(scroll, nextOrder())
	Common.text(activeHeader, "ACTIVE CONTRACTS", 0, {
		color = COLORS.Cyan,
		textSize = 11,
		font = FONTS.Black
	})
	Common.text(activeHeader, string.format("%d OF %d SLOTS IN USE", activeCount, maxSlots), 1, {
		color = COLORS.TextDim,
		textSize = 10,
		font = FONTS.Mono
	})

	if activeCount == 0 then
		Common.empty(scroll, "No missions accepted. Pick a contract below to dispatch.", nextOrder())
	end

	for _, template in ipairs(Missions.getAll()) do
		local active = profile.activeMissions and profile.activeMissions[template.id]
		if active then
			local completed = active.completed
			local card = Common.card(scroll, nextOrder(), completed and COLORS.Green or COLORS.Cyan)
			local titleRow = Common.row(card, 0, 22)
			UIBuilder.label(titleRow, template.title, {
				size = UDim2.new(1, -100, 1, 0),
				textColor = COLORS.Text,
				textSize = 13,
				font = FONTS.Bold,
				zIndex = 3
			})
			local stateLabel = UIBuilder.label(titleRow, completed and "READY" or "IN PROGRESS", {
				size = UDim2.fromOffset(90, 20),
				position = UDim2.new(1, -90, 0, 1),
				textColor = completed and COLORS.Green or COLORS.Cyan,
				textSize = 9,
				font = FONTS.Black,
				alignX = Enum.TextXAlignment.Right,
				zIndex = 3
			})
			Common.text(card, template.brief, 1, {
				color = COLORS.TextDim,
				textSize = 11,
				wrapped = true
			})
			for stepIndex, step in ipairs(template.steps) do
				local progress = active.steps[stepIndex] or { count = 0 }
				local count = math.min(step.count, progress.count or 0)
				local stepRow = Common.row(card, 1 + stepIndex, 16)
				UIBuilder.label(stepRow, step.label, {
					size = UDim2.new(1, -56, 1, 0),
					textColor = count >= step.count and COLORS.Green or COLORS.TextDim,
					textSize = 10,
					font = FONTS.Medium,
					zIndex = 3
				})
				UIBuilder.label(stepRow, string.format("%d/%d", count, step.count), {
					size = UDim2.fromOffset(52, 16),
					position = UDim2.new(1, -52, 0, 0),
					textColor = count >= step.count and COLORS.Green or COLORS.TextFaint,
					textSize = 9,
					font = FONTS.Bold,
					alignX = Enum.TextXAlignment.Right,
					zIndex = 3
				})
				Common.progress(card, count / math.max(1, step.count), count >= step.count and COLORS.Green or COLORS.Cyan, 6 + stepIndex)
			end
			local footer = Common.footer(card, 20)
			local claim = UIBuilder.button(footer, completed and "CLAIM REWARD" or "ABANDON", {
				size = UDim2.fromOffset(completed and 150 or 100, 28),
				position = UDim2.new(1, completed and -150 or -100, 0, 2),
				color = completed and COLORS.Green or COLORS.BgSoft,
				textColor = completed and COLORS.Bg or COLORS.Red,
				strokeColor = completed and COLORS.Green or COLORS.Red,
				strokeTransparency = 0.45,
				textSize = 10,
				radius = 6
			}, function()
				if completed then
					ctx.send("ClaimMission", { missionId = template.id })
				else
					ctx.send("AbandonMission", { missionId = template.id })
				end
			end)
			Common.text(footer, string.format("$%d  |  %d XP  |  %d REP", template.cash, template.xp, template.reputation), 0, {
				size = UDim2.new(1, -160, 1, 0),
				color = COLORS.TextFaint,
				textSize = 9,
				font = FONTS.Mono
			})
		end
	end

	Common.section(scroll, "AVAILABLE CONTRACTS", nextOrder(), "Job and level requirements apply")
	for _, template in ipairs(Missions.getAll()) do
		local active = profile.activeMissions and profile.activeMissions[template.id]
		if not active then
			local cooldownUntil = profile.missionCooldowns and profile.missionCooldowns[template.id] or 0
			local cooldownLeft = math.max(0, cooldownUntil - os.time())
			local levelOk = (profile.level or 1) >= template.minLevel
			local jobOk = not template.job or profile.job == template.job
			local available = levelOk and jobOk and cooldownLeft <= 0 and activeCount < maxSlots
			local card = Common.card(scroll, nextOrder())
			local titleRow = Common.row(card, 0, 22)
			UIBuilder.label(titleRow, template.title, {
				size = UDim2.new(1, -72, 1, 0),
				textColor = available and COLORS.Text or COLORS.TextDim,
				textSize = 13,
				font = FONTS.Bold,
				zIndex = 3
			})
			UIBuilder.label(titleRow, string.format("$%d", template.cash), {
				size = UDim2.fromOffset(66, 20),
				position = UDim2.new(1, -66, 0, 1),
				textColor = available and COLORS.Green or COLORS.TextFaint,
				textSize = 11,
				font = FONTS.Black,
				alignX = Enum.TextXAlignment.Right,
				zIndex = 3
			})
			Common.text(card, template.brief, 1, {
				color = COLORS.TextDim,
				textSize = 11,
				wrapped = true
			})
			local meta = string.format("%s  |  LVL %d  |  %d XP", humanizeJob(template.job), template.minLevel, template.xp)
			Common.text(card, meta, 2, {
				color = COLORS.TextFaint,
				textSize = 9,
				font = FONTS.Mono
			})
			local footer = Common.footer(card, 3)
			local reason
			if cooldownLeft > 0 then
				reason = "COOLDOWN " .. Util.formatDuration(cooldownLeft)
			elseif not levelOk then
				reason = "REQUIRES LEVEL " .. tostring(template.minLevel)
			elseif not jobOk then
				reason = "REQUIRES " .. humanizeJob(template.job)
			elseif activeCount >= maxSlots then
				reason = "MISSION LOG FULL"
			end
			if reason then
				UIBuilder.label(footer, reason, {
					size = UDim2.new(0.55, 0, 1, 0),
					textColor = COLORS.Yellow,
					textSize = 9,
					font = FONTS.Bold,
					zIndex = 3
				})
			end
			UIBuilder.button(footer, available and "ACCEPT" or "LOCKED", {
				size = UDim2.fromOffset(110, 28),
				position = UDim2.new(1, -110, 0, 2),
				color = available and COLORS.Blue or COLORS.BgSoft,
				textColor = available and COLORS.White or COLORS.TextFaint,
				strokeColor = available and COLORS.Cyan or COLORS.LineSoft,
				strokeTransparency = 0.45,
				textSize = 10,
				radius = 6
			}, available and function()
				ctx.send("AcceptMission", { missionId = template.id })
			end or nil)
		end
	end
end

return MissionsApp
