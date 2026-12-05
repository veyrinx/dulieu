local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Theme = require(EW.Shared.Theme)
local Jobs = require(EW.Gameplay.Jobs)
local UIBuilder = require(script.Parent.Parent.UIBuilder)
local Common = require(script.Parent.Common)

local JobsApp = {}

JobsApp.id = "jobs"
JobsApp.label = "JOBS"
JobsApp.letter = "JB"
JobsApp.color = Theme.Colors.Orange
JobsApp.order = 2

local COLORS = Theme.Colors
local FONTS = Theme.Fonts

function JobsApp.render(parent, ctx)
	local profile = ctx.state("profile")
	local scroll = Common.scroll(parent)
	if not profile then
		Common.empty(scroll, "Loading employment records...", 0)
		return
	end

	local order = 0
	local function nextOrder()
		order += 1
		return order
	end

	local header = Common.card(scroll, nextOrder())
	Common.text(header, "EMPLOYMENT BOARD", 0, {
		color = COLORS.Orange,
		textSize = 11,
		font = FONTS.Black
	})
	Common.text(header, "Join a utility crew to earn a salary. Clock in at a job station in the world before your shift begins.", 1, {
		color = COLORS.TextDim,
		textSize = 11,
		wrapped = true
	})
	local statusRow = Common.row(header, 2, 18)
	UIBuilder.label(statusRow, profile.job and ("CURRENT: " .. profile.jobName) or "CURRENT: UNEMPLOYED", {
		size = UDim2.new(0.7, 0, 1, 0),
		textColor = profile.job and COLORS.Text or COLORS.TextFaint,
		textSize = 10,
		font = FONTS.Bold,
		zIndex = 3
	})
	UIBuilder.label(statusRow, profile.clockedIn and "CLOCKED IN" or "OFF SHIFT", {
		size = UDim2.new(0.3, 0, 1, 0),
		position = UDim2.fromScale(0.7, 0),
		textColor = profile.clockedIn and COLORS.Green or COLORS.TextFaint,
		textSize = 10,
		font = FONTS.Bold,
		alignX = Enum.TextXAlignment.Right,
		zIndex = 3
	})

	for _, job in ipairs(Jobs.getAll()) do
		local isCurrent = profile.job == job.id
		local unlocked = (profile.level or 1) >= job.minLevel
		local card = Common.card(scroll, nextOrder(), isCurrent and job.color or nil)
		local titleRow = Common.row(card, 0, 24)
		local accent = UIBuilder.panel(titleRow, {
			size = UDim2.fromOffset(4, 18),
			position = UDim2.fromOffset(0, 3),
			color = job.color,
			radius = 2,
			zIndex = 3
		})
		accent.AnchorPoint = Vector2.zero
		UIBuilder.label(titleRow, job.name, {
			size = UDim2.new(1, -110, 1, 0),
			position = UDim2.fromOffset(12, 0),
			textColor = COLORS.Text,
			textSize = 13,
			font = FONTS.Bold,
			zIndex = 3
		})
		local payChip = UIBuilder.label(titleRow, string.format("$%d / MIN", job.pay), {
			size = UDim2.fromOffset(88, 20),
			position = UDim2.new(1, -90, 0, 2),
			textColor = COLORS.Green,
			textSize = 10,
			font = FONTS.Black,
			alignX = Enum.TextXAlignment.Right,
			zIndex = 3
		})
		payChip.AutomaticSize = Enum.AutomaticSize.X
		Common.text(card, job.description, 1, {
			color = COLORS.TextDim,
			textSize = 11,
			wrapped = true
		})
		for dutyIndex, duty in ipairs(job.duties) do
			Common.text(card, "- " .. duty, 1 + dutyIndex, {
				color = COLORS.TextFaint,
				textSize = 10,
				height = 14
			})
		end
		local footer = Common.footer(card, 10)
		if isCurrent then
			Common.badge(card, "ACTIVE ASSIGNMENT", COLORS.Green, 9)
			local quit = UIBuilder.button(footer, "RESIGN", {
				size = UDim2.fromOffset(100, 28),
				position = UDim2.new(1, -100, 0, 2),
				color = COLORS.BgSoft,
				textColor = COLORS.Red,
				strokeColor = COLORS.Red,
				strokeTransparency = 0.55,
				textSize = 11,
				radius = 6
			}, function()
				ctx.send("QuitJob")
			end)
			local clockHint = UIBuilder.label(footer, profile.clockedIn and "SHIFT ACTIVE" or "CLOCK IN AT SITE STATION", {
				size = UDim2.new(1, -110, 1, 0),
				textColor = profile.clockedIn and COLORS.Green or COLORS.TextFaint,
				textSize = 9,
				font = FONTS.Bold,
				zIndex = 3
			})
		else
			local levelText = unlocked and "JOIN CREW" or ("LEVEL " .. tostring(job.minLevel) .. " REQUIRED")
			local join = UIBuilder.button(footer, levelText, {
				size = UDim2.fromOffset(140, 28),
				position = UDim2.new(1, -140, 0, 2),
				color = unlocked and COLORS.Blue or COLORS.BgSoft,
				textColor = unlocked and COLORS.White or COLORS.TextFaint,
				strokeColor = unlocked and COLORS.Cyan or COLORS.LineSoft,
				strokeTransparency = 0.45,
				textSize = 10,
				radius = 6
			}, unlocked and function()
				ctx.send("JoinJob", { jobId = job.id })
			end or nil)
		end
	end
end

return JobsApp
