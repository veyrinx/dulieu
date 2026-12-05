local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Theme = require(EW.Shared.Theme)
local Config = require(EW.Shared.Config)
local Util = require(EW.Shared.Util)
local Locale = require(EW.Shared.Locale)
local UIBuilder = require(script.Parent.Parent.UIBuilder)
local Common = require(script.Parent.Common)

local CompanyApp = {}

CompanyApp.id = "company"
CompanyApp.label = "COMPANY"
CompanyApp.letter = "CO"
CompanyApp.color = Theme.Colors.Purple
CompanyApp.order = 3

local COLORS = Theme.Colors
local FONTS = Theme.Fonts

local createName = ""
local createTag = ""
local joinName = ""
local chatDraft = ""
local leaveArmedAt = 0

local function formatChatTime(timestamp)
	local date = os.date("*t", timestamp or os.time())
	local hour = date.hour % 12
	if hour == 0 then
		hour = 12
	end
	return string.format("%d:%02d", hour, date.min)
end

function CompanyApp.render(parent, ctx)
	local profile = ctx.state("profile")
	local company = ctx.state("company")
	local scroll = Common.scroll(parent)
	if not profile then
		Common.empty(scroll, "Connecting to company registry...", 0)
		return
	end

	local order = 0
	local function nextOrder()
		order += 1
		return order
	end

	if not profile.companyId then
		local intro = Common.card(scroll, nextOrder(), COLORS.Purple)
		Common.text(intro, "COMPANY REGISTRY", 0, {
			color = COLORS.Purple,
			textSize = 11,
			font = FONTS.Black
		})
		Common.text(intro, "Found a power company or join an existing one. Companies share a treasury, fund infrastructure projects and coordinate through company chat.", 1, {
			color = COLORS.TextDim,
			textSize = 10,
			wrapped = true
		})
		Common.stat(intro, "REGISTRATION FEE", Util.formatMoney(Config.CompanyCreateCost), 2, COLORS.Yellow)
		Common.stat(intro, "MAX MEMBERS", tostring(Config.CompanyMaxMembers), 3)
		Common.stat(intro, "YOUR CASH", Util.formatMoney(profile.cash), 4, COLORS.Green)

		local createCard = Common.card(scroll, nextOrder())
		Common.text(createCard, "FOUND A COMPANY", 0, {
			color = COLORS.Text,
			textSize = 11,
			font = FONTS.Black
		})
		local createRow = Common.row(createCard, 1, 34)
		local nameBox = UIBuilder.textBox(createRow, "Company name", {
			size = UDim2.new(1, -140, 0, 34)
		})
		nameBox.Text = createName
		nameBox:GetPropertyChangedSignal("Text"):Connect(function()
			createName = nameBox.Text
		end)
		local tagBox = UIBuilder.textBox(createRow, "TAG", {
			size = UDim2.fromOffset(126, 34),
			position = UDim2.new(1, -126, 0, 0)
		})
		tagBox.Text = createTag
		tagBox:GetPropertyChangedSignal("Text"):Connect(function()
			createTag = tagBox.Text
		end)
		local createFooter = Common.footer(createCard, 2)
		local createButton = UIBuilder.button(createFooter, "FOUND COMPANY  -  " .. Util.formatMoney(Config.CompanyCreateCost), {
			size = UDim2.new(1, 0, 0, 30),
			position = UDim2.fromOffset(0, 1),
			color = COLORS.Purple,
			textColor = COLORS.White,
			strokeColor = COLORS.Purple,
			strokeTransparency = 0.5,
			textSize = 10,
			radius = 6
		}, function()
			ctx.send("CreateCompany", { name = createName, tag = createTag })
		end)
		if profile.cash < Config.CompanyCreateCost then
			createButton.TextColor3 = COLORS.TextFaint
		end

		local joinCard = Common.card(scroll, nextOrder())
		Common.text(joinCard, "JOIN AN EXISTING COMPANY", 0, {
			color = COLORS.Text,
			textSize = 11,
			font = FONTS.Black
		})
		local joinRow = Common.row(joinCard, 1, 34)
		local joinBox = UIBuilder.textBox(joinRow, "Exact company name", {
			size = UDim2.new(1, -110, 0, 34)
		})
		joinBox.Text = joinName
		joinBox:GetPropertyChangedSignal("Text"):Connect(function()
			joinName = joinBox.Text
		end)
		UIBuilder.button(joinRow, "JOIN", {
			size = UDim2.fromOffset(100, 34),
			position = UDim2.new(1, -100, 0, 0),
			color = COLORS.Blue,
			textColor = COLORS.White,
			strokeColor = COLORS.Cyan,
			strokeTransparency = 0.5,
			textSize = 10,
			radius = 6
		}, function()
			ctx.send("JoinCompany", { name = joinName })
		end)
		return
	end

	if not company then
		Common.empty(scroll, "Syncing company record...", 0)
		ctx.send("RequestState")
		return
	end

	local memberCount = #(company.members or {})
	local header = Common.card(scroll, nextOrder(), COLORS.Purple)
	local titleRow = Common.row(header, 0, 28)
	UIBuilder.label(titleRow, "[" .. tostring(company.tag or "---") .. "]", {
		size = UDim2.fromOffset(60, 28),
		textColor = COLORS.Purple,
		textSize = 14,
		font = FONTS.Black,
		zIndex = 3
	})
	UIBuilder.label(titleRow, company.name, {
		size = UDim2.new(1, -120, 1, 0),
		position = UDim2.fromOffset(64, 0),
		textColor = COLORS.Text,
		textSize = 14,
		font = FONTS.Bold,
		zIndex = 3
	})
	UIBuilder.label(titleRow, company.myRank or "MEMBER", {
		size = UDim2.fromOffset(56, 22),
		position = UDim2.new(1, -56, 0, 3),
		textColor = COLORS.Cyan,
		textSize = 9,
		font = FONTS.Black,
		alignX = Enum.TextXAlignment.Right,
		zIndex = 3
	})
	Common.text(header, string.format("TREASURY %s   |   REPUTATION %d   |   MEMBERS %d/%d", Util.formatMoney(company.treasury or 0), company.reputation or 0, memberCount, company.maxMembers or Config.CompanyMaxMembers), 1, {
		color = COLORS.TextDim,
		textSize = 9,
		font = FONTS.Mono
	})

	local contributeCard = Common.card(scroll, nextOrder())
	Common.text(contributeCard, "COMPANY TREASURY", 0, {
		color = COLORS.Text,
		textSize = 10,
		font = FONTS.Black
	})
	Common.text(contributeCard, "Contribute cash to fund infrastructure projects. Contributions increase your company standing.", 1, {
		color = COLORS.TextDim,
		textSize = 9,
		wrapped = true
	})
	local contributeRow = Common.row(contributeCard, 2, 32)
	for index, amount in ipairs(Config.CompanyContributionPresets) do
		UIBuilder.button(contributeRow, "+" .. Util.formatNumber(amount), {
			size = UDim2.fromOffset(86, 28),
			position = UDim2.fromOffset((index - 1) * 94, 2),
			color = COLORS.BgSoft,
			textColor = COLORS.Green,
			strokeColor = COLORS.Green,
			strokeTransparency = 0.6,
			textSize = 10,
			radius = 6
		}, function()
			ctx.send("ContributeCompany", { amount = amount })
		end)
	end

	Common.section(scroll, "MEMBERS", nextOrder(), tostring(memberCount) .. " registered operators")
	for index, member in ipairs(company.members or {}) do
		local row = Common.row(scroll, nextOrder(), 24)
		UIBuilder.label(row, member.name .. (member.online and "  ONLINE" or ""), {
			size = UDim2.new(0.55, 0, 1, 0),
			textColor = member.online and COLORS.Text or COLORS.TextDim,
			textSize = 10,
			font = FONTS.Medium,
			zIndex = 3
		})
		UIBuilder.label(row, string.format("%s  |  %s", member.rank or "MEMBER", Util.formatMoney(member.contribution or 0)), {
			size = UDim2.new(0.45, 0, 1, 0),
			position = UDim2.fromScale(0.55, 0),
			textColor = member.rank == "CEO" and COLORS.Yellow or COLORS.TextFaint,
			textSize = 9,
			font = FONTS.Bold,
			alignX = Enum.TextXAlignment.Right,
			zIndex = 3
		})
	end

	Common.section(scroll, "INFRASTRUCTURE PROJECTS", nextOrder(), "Company funded grid upgrades")
	for _, project in ipairs(company.projects or {}) do
		local card = Common.card(scroll, nextOrder(), project.completed and COLORS.Green or nil)
		local titleRow = Common.row(card, 0, 22)
		UIBuilder.label(titleRow, project.name, {
			size = UDim2.new(1, -110, 1, 0),
			textColor = COLORS.Text,
			textSize = 12,
			font = FONTS.Bold,
			zIndex = 3
		})
		UIBuilder.label(titleRow, project.completed and "COMPLETE" or string.format("%d%%", math.floor((project.progress / math.max(1, project.required)) * 100)), {
			size = UDim2.fromOffset(100, 22),
			position = UDim2.new(1, -100, 0, 0),
			textColor = project.completed and COLORS.Green or COLORS.Cyan,
			textSize = 10,
			font = FONTS.Black,
			alignX = Enum.TextXAlignment.Right,
			zIndex = 3
		})
		Common.text(card, project.description, 1, {
			color = COLORS.TextDim,
			textSize = 9,
			wrapped = true
		})
		Common.progress(card, project.progress / math.max(1, project.required), project.completed and COLORS.Green or COLORS.Purple, 2, 5)
		Common.text(card, string.format("FUNDED %s OF %s  |  REWARD %s + %d XP", Util.formatMoney(project.progress), Util.formatMoney(project.required), Util.formatMoney(project.rewardCash), project.rewardXp), 3, {
			color = COLORS.TextFaint,
			textSize = 9,
			font = FONTS.Mono
		})
		if not project.completed then
			local footer = Common.footer(card, 4)
			for index, amount in ipairs(Config.CompanyContributionPresets) do
				UIBuilder.button(footer, "FUND " .. Util.formatNumber(amount), {
					size = UDim2.fromOffset(94, 26),
					position = UDim2.new(1, -94 * (4 - index) - 6 * (3 - index), 0, 2),
					color = COLORS.BgSoft,
					textColor = COLORS.Purple,
					strokeColor = COLORS.Purple,
					strokeTransparency = 0.55,
					textSize = 9,
					radius = 6
				}, function()
					ctx.send("FundProject", { projectId = project.id, amount = amount })
				end)
			end
		end
	end

	Common.section(scroll, "COMPANY CHAT", nextOrder(), "Messages are shared with online members")
	local chatCard = Common.card(scroll, nextOrder())
	local messages = company.chat or {}
	if #messages == 0 then
		Common.text(chatCard, "No messages yet. Coordinate a dispatch with your crew.", 0, {
			color = COLORS.TextFaint,
			textSize = 10,
			wrapped = true
		})
	else
		for index, message in ipairs(messages) do
			local messageRow = Common.row(chatCard, index, 30)
			UIBuilder.label(messageRow, string.format("%s  %s", message.name, formatChatTime(message.timestamp)), {
				size = UDim2.new(0.45, 0, 0, 13),
				textColor = message.userId == profile.userId and COLORS.Cyan or COLORS.TextDim,
				textSize = 9,
				font = FONTS.Bold,
				zIndex = 3
			})
			UIBuilder.label(messageRow, message.text, {
				size = UDim2.new(1, -8, 0, 14),
				position = UDim2.fromOffset(0, 13),
				textColor = COLORS.Text,
				textSize = 10,
				zIndex = 3
			})
		end
	end
	local chatInputRow = Common.row(chatCard, #messages + 2, 36)
	local chatBox = UIBuilder.textBox(chatInputRow, "Message your company...", {
		size = UDim2.new(1, -78, 0, 32),
		position = UDim2.fromOffset(0, 2)
	})
	chatBox.Text = chatDraft
	chatBox:GetPropertyChangedSignal("Text"):Connect(function()
		chatDraft = chatBox.Text
	end)
	UIBuilder.button(chatInputRow, "SEND", {
		size = UDim2.fromOffset(70, 30),
		position = UDim2.new(1, -70, 0, 2),
		color = COLORS.Purple,
		textColor = COLORS.White,
		strokeColor = COLORS.Purple,
		strokeTransparency = 0.5,
		textSize = 10,
		radius = 6
	}, function()
		local message = chatDraft
		chatDraft = ""
		chatBox.Text = ""
		ctx.send("CompanyChat", { message = message })
	end)

	local danger = Common.card(scroll, nextOrder())
	local dangerRow = Common.row(danger, 0, 32)
	UIBuilder.label(dangerRow, "Leave or dissolve your company. The CEO role transfers automatically.", {
		size = UDim2.new(0.6, 0, 1, 0),
		textColor = COLORS.TextFaint,
		textSize = 9,
		wrapped = true,
		zIndex = 3
	})
	local leaveButton
	leaveButton = UIBuilder.button(dangerRow, "LEAVE COMPANY", {
		size = UDim2.fromOffset(130, 28),
		position = UDim2.new(1, -130, 0, 2),
		color = COLORS.BgSoft,
		textColor = COLORS.Red,
		strokeColor = COLORS.Red,
		strokeTransparency = 0.5,
		textSize = 9,
		radius = 6
	}, function()
		if os.clock() - leaveArmedAt < 5 then
			leaveArmedAt = 0
			leaveButton.Text = Locale.tr("LEAVE COMPANY")
			ctx.send("LeaveCompany")
		else
			leaveArmedAt = os.clock()
			leaveButton.Text = Locale.tr("CONFIRM LEAVE")
		end
	end)
end

return CompanyApp
