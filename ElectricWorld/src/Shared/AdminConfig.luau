local RunService = game:GetService("RunService")

local AdminConfig = {}

AdminConfig.StudioName = "VIETURE STUDIO"

AdminConfig.OwnerUserIds = {}
AdminConfig.AdminUserIds = {}
AdminConfig.SupportUserIds = {}

AdminConfig.GroupId = 0
AdminConfig.GroupOwnerRank = 255
AdminConfig.GroupAdminRank = 250
AdminConfig.GroupSupportRank = 100

AdminConfig.MaxCashGrant = 1000000
AdminConfig.MaxXpGrant = 1000000
AdminConfig.MaxItemGrant = 100
AdminConfig.MaxGiftCash = 1000000
AdminConfig.MaxGiftXp = 1000000
AdminConfig.MaxGiftReputation = 100000
AdminConfig.MaxGiftUses = 100000
AdminConfig.MaxGiftDays = 3650
AdminConfig.CodeCooldown = 2

AdminConfig.GiftCodeStoreName = "ElectricWorldGiftCodes_v1"
AdminConfig.AuditStoreName = "ElectricWorldAudit_v1"

AdminConfig.RoleRanks = {
	support = 1,
	admin = 2,
	owner = 3
}

AdminConfig.RoleLabels = {
	support = "SUPPORT",
	admin = "ADMIN",
	owner = "OWNER"
}

local function groupRank(player, groupId)
	if not groupId or groupId <= 0 then
		return 0
	end
	local success, rank = pcall(function()
		return player:GetRankInGroup(groupId)
	end)
	if success and type(rank) == "number" then
		return rank
	end
	return 0
end

function AdminConfig.roleFor(player)
	if not player or not player.Parent then
		return nil
	end
	local userId = player.UserId
	if AdminConfig.OwnerUserIds[userId] then
		return "owner"
	end
	if AdminConfig.AdminUserIds[userId] then
		return "admin"
	end
	if AdminConfig.SupportUserIds[userId] then
		return "support"
	end
	if RunService:IsStudio() then
		return "owner"
	end
	local creatorType = game.CreatorType
	local creatorId = game.CreatorId
	if creatorType == Enum.CreatorType.User and creatorId == userId then
		return "owner"
	end
	if AdminConfig.GroupId > 0 then
		local rank = groupRank(player, AdminConfig.GroupId)
		if rank >= AdminConfig.GroupOwnerRank then
			return "owner"
		elseif rank >= AdminConfig.GroupAdminRank then
			return "admin"
		elseif rank >= AdminConfig.GroupSupportRank then
			return "support"
		end
	end
	if creatorType == Enum.CreatorType.Group and creatorId > 0 then
		local rank = groupRank(player, creatorId)
		if rank >= AdminConfig.GroupOwnerRank then
			return "owner"
		elseif rank >= AdminConfig.GroupAdminRank then
			return "admin"
		elseif rank >= AdminConfig.GroupSupportRank then
			return "support"
		end
	end
	return nil
end

function AdminConfig.rank(role)
	return AdminConfig.RoleRanks[role] or 0
end

function AdminConfig.hasRole(role, required)
	return AdminConfig.rank(role) >= AdminConfig.rank(required)
end

return AdminConfig
