local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Theme = require(EW.Shared.Theme)
local Util = require(EW.Shared.Util)
local UIBuilder = require(script.Parent.Parent.UIBuilder)
local Common = require(script.Parent.Common)

local AdminApp = {}

AdminApp.id = "admin"
AdminApp.label = "ADMIN"
AdminApp.letter = "AD"
AdminApp.color = Theme.Colors.Red
AdminApp.order = 9

local COLORS = Theme.Colors
local FONTS = Theme.Fonts

local function clean(value)
	local text = string.gsub(tostring(value or ""), "^%s+", "")
	text = string.gsub(text, "%s+$", "")
	if text == "" then
		return nil
	end
	return text
end

local function number(value)
	return math.floor(tonumber(value) or 0)
end

local function fieldRow(parent, order, specs)
	local row = Common.row(parent, order, 34)
	local total = 0
	for _, spec in ipairs(specs) do
		total += spec.weight or 1
	end
	local offset = 0
	local boxes = {}
	for _, spec in ipairs(specs) do
		local weight = spec.weight or 1
		local width = weight / total
		local box = UIBuilder.textBox(row, spec.placeholder, {
			name = spec.name,
			size = UDim2.new(width, -6, 0, 28),
			position = UDim2.new(offset, 2, 0, 3),
			textSize = 10,
			zIndex = 3
		})
		boxes[spec.name] = box
		offset += width
	end
	return boxes
end

local function actionButton(parent, text, order, color, onClick)
	local row = Common.row(parent, order, 32)
	UIBuilder.button(row, text, {
		size = UDim2.new(1, 0, 0, 28),
		position = UDim2.fromOffset(0, 2),
		color = color,
		textColor = COLORS.White,
		strokeColor = color,
		strokeTransparency = 0.45,
		textSize = 10,
		radius = 6
	}, onClick)
	return row
end

local function rewardSummary(rewards)
	local parts = {}
	if (rewards.cash or 0) > 0 then
		table.insert(parts, Util.formatMoney(rewards.cash))
	end
	if (rewards.xp or 0) > 0 then
		table.insert(parts, tostring(rewards.xp) .. " XP")
	end
	if (rewards.reputation or 0) > 0 then
		table.insert(parts, tostring(rewards.reputation) .. " REP")
	end
	if rewards.itemId then
		table.insert(parts, rewards.itemId .. " x" .. tostring(rewards.itemQty or 1))
	end
	if rewards.vehicleId then
		table.insert(parts, "VEHICLE " .. tostring(rewards.vehicleId))
	end
	return table.concat(parts, " + ")
end

function AdminApp.render(parent, ctx)
	local admin = ctx.state("admin")
	local scroll = Common.scroll(parent)
	if not admin then
		Common.empty(scroll, "Admin access is being verified...", 0)
		return
	end

	local order = 0
	local function nextOrder()
		order += 1
		return order
	end

	local header = Common.card(scroll, nextOrder(), COLORS.Red)
	Common.text(header, "VIETURE STUDIO // ADMIN CONSOLE", 0, {
		color = COLORS.Red,
		textSize = 11,
		font = FONTS.Black
	})
	Common.stat(header, "ROLE", tostring(admin.roleLabel or admin.role or "SUPPORT"), 1, COLORS.Yellow)
	Common.stat(header, "GIFTCODE STORE", admin.storeAvailable and "ONLINE" or "LOCAL CACHE", 2, admin.storeAvailable and COLORS.Green or COLORS.Orange)
	Common.stat(header, "ACTIONS", admin.mutating and "READ / WRITE" or "READ ONLY", 3)

	if admin.mutating then
	local create = Common.card(scroll, nextOrder())
	Common.text(create, "CREATE GIFTCODE", 0, {
		color = COLORS.Text,
		textSize = 10,
		font = FONTS.Black
	})
	Common.text(create, "Rewards are validated and stored by the server.", 1, {
		color = COLORS.TextFaint,
		textSize = 9,
		font = FONTS.Mono,
		wrapped = true,
		height = 16
	})
	local createRowA = fieldRow(create, 2, {
		{ name = "code", placeholder = "CODE", weight = 2 },
		{ name = "cash", placeholder = "CASH" },
		{ name = "xp", placeholder = "XP" }
	})
	local createRowB = fieldRow(create, 3, {
		{ name = "uses", placeholder = "USES" },
		{ name = "days", placeholder = "DAYS" },
		{ name = "item", placeholder = "ITEM ID" },
		{ name = "qty", placeholder = "QTY" }
	})
	local createRowC = fieldRow(create, 4, {
		{ name = "vehicle", placeholder = "VEHICLE ID", weight = 3 }
	})
	actionButton(create, "CREATE GIFTCODE", 5, COLORS.Blue, function()
		ctx.send("AdminCreateCode", {
			code = createRowA.code.Text,
			cash = number(createRowA.cash.Text),
			xp = number(createRowA.xp.Text),
			uses = number(createRowB.uses.Text) > 0 and number(createRowB.uses.Text) or 100,
			days = number(createRowB.days.Text),
			itemId = clean(createRowB.item.Text),
			itemQty = number(createRowB.qty.Text) > 0 and number(createRowB.qty.Text) or 1,
			vehicleId = clean(createRowC.vehicle.Text)
		})
	end)
	end

	if admin.mutating then
	local grant = Common.card(scroll, nextOrder())
	Common.text(grant, "GRANT REWARDS", 0, {
		color = COLORS.Text,
		textSize = 10,
		font = FONTS.Black
	})
	local grantRowA = fieldRow(grant, 1, {
		{ name = "target", placeholder = "PLAYER NAME", weight = 2 },
		{ name = "cash", placeholder = "CASH" },
		{ name = "xp", placeholder = "XP" }
	})
	local grantRowB = fieldRow(grant, 2, {
		{ name = "rep", placeholder = "REP" },
		{ name = "item", placeholder = "ITEM ID", weight = 2 },
		{ name = "qty", placeholder = "QTY" },
		{ name = "vehicle", placeholder = "VEHICLE ID", weight = 2 }
	})
	actionButton(grant, "SEND GRANT", 3, COLORS.Green, function()
		local payload = {
			target = clean(grantRowA.target.Text),
			cash = number(grantRowA.cash.Text),
			xp = number(grantRowA.xp.Text),
			reputation = number(grantRowB.rep.Text),
			itemId = clean(grantRowB.item.Text),
			itemQty = number(grantRowB.qty.Text) > 0 and number(grantRowB.qty.Text) or 1,
			vehicleId = clean(grantRowB.vehicle.Text)
		}
		if not payload.target then
			return
		end
		ctx.send("AdminGrant", payload)
	end)
	end

	if admin.mutating then
	local announce = Common.card(scroll, nextOrder())
	Common.text(announce, "GLOBAL ANNOUNCEMENT", 0, {
		color = COLORS.Text,
		textSize = 10,
		font = FONTS.Black
	})
	local announceRow = Common.row(announce, 1, 34)
	local announceBox = UIBuilder.textBox(announceRow, "ANNOUNCEMENT MESSAGE", {
		name = "Announcement",
		size = UDim2.new(1, 0, 0, 28),
		position = UDim2.fromOffset(0, 3),
		textSize = 10,
		zIndex = 3
	})
	actionButton(announce, "SEND ANNOUNCEMENT", 2, COLORS.Orange, function()
		ctx.send("AdminAnnounce", { message = announceBox.Text })
	end)
	end

	local codes = Common.card(scroll, nextOrder())
	Common.text(codes, "GIFTCODES", 0, {
		color = COLORS.Text,
		textSize = 10,
		font = FONTS.Black
	})
	if #admin.codes == 0 then
		Common.text(codes, "No giftcodes created yet.", 1, {
			color = COLORS.TextFaint,
			textSize = 10
		})
	else
		for index, entry in ipairs(admin.codes) do
			if index > 8 then
				break
			end
			local row = Common.row(codes, index, 28)
			UIBuilder.label(row, entry.code, {
				size = UDim2.new(0.32, 0, 1, 0),
				textColor = entry.active and COLORS.Text or COLORS.TextFaint,
				textSize = 10,
				font = FONTS.Bold,
				zIndex = 3
			})
			UIBuilder.label(row, tostring(entry.uses) .. "/" .. tostring(entry.maxUses), {
				size = UDim2.new(0.16, 0, 1, 0),
				position = UDim2.fromScale(0.32, 0),
				textColor = COLORS.TextDim,
				textSize = 9,
				font = FONTS.Mono,
				zIndex = 3
			})
			UIBuilder.label(row, entry.active and "ACTIVE" or "REVOKED", {
				size = UDim2.new(0.2, 0, 1, 0),
				position = UDim2.fromScale(0.48, 0),
				textColor = entry.active and COLORS.Green or COLORS.Red,
				textSize = 9,
				font = FONTS.Bold,
				zIndex = 3
			})
			local revoke = UIBuilder.button(row, "REVOKE", {
				size = UDim2.new(0.2, 0, 0, 22),
				position = UDim2.new(0.8, 0, 0, 3),
				color = entry.active and COLORS.BgSoft or COLORS.LineSoft,
				textColor = entry.active and COLORS.Red or COLORS.TextFaint,
				strokeColor = COLORS.LineSoft,
				strokeTransparency = 0.45,
				textSize = 8,
				radius = 5
			}, function()
				if entry.active then
					ctx.send("AdminRevokeCode", { code = entry.code })
				end
			end)
			revoke.Visible = admin.mutating
		end
	end

	local players = Common.card(scroll, nextOrder())
	Common.text(players, "ONLINE PLAYERS", 0, {
		color = COLORS.Text,
		textSize = 10,
		font = FONTS.Black
	})
	for index, player in ipairs(admin.players) do
		if index > 12 then
			break
		end
		local row = Common.row(players, index, 24)
		UIBuilder.label(row, player.name, {
			size = UDim2.new(0.38, 0, 1, 0),
			textColor = COLORS.Text,
			textSize = 10,
			font = FONTS.Bold,
			zIndex = 3
		})
		UIBuilder.label(row, tostring(player.job) .. "  L" .. tostring(player.level), {
			size = UDim2.new(0.34, 0, 1, 0),
			position = UDim2.fromScale(0.38, 0),
			textColor = COLORS.TextDim,
			textSize = 9,
			zIndex = 3
		})
		UIBuilder.label(row, Util.formatMoney(player.cash), {
			size = UDim2.new(0.16, 0, 1, 0),
			position = UDim2.fromScale(0.72, 0),
			textColor = COLORS.Green,
			textSize = 9,
			font = FONTS.Mono,
			alignX = Enum.TextXAlignment.Right,
			zIndex = 3
		})
		local kick = UIBuilder.button(row, "KICK", {
			size = UDim2.fromOffset(46, 20),
			position = UDim2.new(1, -46, 0, 2),
			color = COLORS.BgSoft,
			textColor = COLORS.Red,
			strokeColor = COLORS.LineSoft,
			strokeTransparency = 0.45,
			textSize = 8,
			radius = 5
		}, function()
			ctx.send("AdminKick", { target = player.name, reason = "Removed by Vieture Studio staff" })
		end)
		kick.Visible = admin.mutating
	end

	local audit = Common.card(scroll, nextOrder())
	Common.text(audit, "RECENT AUDIT LOG", 0, {
		color = COLORS.Text,
		textSize = 10,
		font = FONTS.Black
	})
	for index, entry in ipairs(admin.audit) do
		if index > 5 then
			break
		end
		local line = string.format("%s // %s // %s // %s", os.date("%H:%M", entry.timestamp), entry.actor, entry.action, entry.detail)
		Common.text(audit, line, index, {
			color = COLORS.TextFaint,
			textSize = 8,
			font = FONTS.Mono,
			wrapped = true,
			height = 14
		})
	end

	local footer = Common.card(scroll, nextOrder())
	Common.text(footer, "Vieture Studio // Electric World Operations", 0, {
		color = COLORS.TextFaint,
		textSize = 9,
		font = FONTS.Mono
	})
end

return AdminApp
