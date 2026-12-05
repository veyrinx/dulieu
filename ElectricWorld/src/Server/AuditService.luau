local DataStoreService = game:GetService("DataStoreService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local AdminConfig = require(EW.Shared.AdminConfig)
local Util = require(EW.Shared.Util)

local AuditService = {}

local STORE_KEY = "recent"
local MAX_ENTRIES = 200

local store
local storeAvailable = false
local entries = {}

do
	local success, result = pcall(function()
		return DataStoreService:GetDataStore(AdminConfig.AuditStoreName)
	end)
	if success then
		store = result
		storeAvailable = true
	else
		warn("[ElectricWorld] Audit DataStore unavailable; using memory log: " .. tostring(result))
	end
end

local function normalizeEntry(entry)
	if type(entry) ~= "table" then
		return nil
	end
	return {
		actor = tostring(entry.actor or "SYSTEM"),
		userId = tonumber(entry.userId) or 0,
		action = tostring(entry.action or "UNKNOWN"),
		detail = tostring(entry.detail or ""),
		timestamp = tonumber(entry.timestamp) or os.time()
	}
end

local function trim()
	while #entries > MAX_ENTRIES do
		table.remove(entries)
	end
end

function AuditService.init()
	if not storeAvailable then
		return
	end
	local success, result = pcall(function()
		return store:GetAsync(STORE_KEY)
	end)
	if success and type(result) == "table" then
		entries = {}
		for _, entry in ipairs(result) do
			local normalized = normalizeEntry(entry)
			if normalized then
				table.insert(entries, normalized)
			end
		end
		trim()
	end
end

function AuditService.record(actor, action, detail)
	local entry = {
		actor = actor and actor.Name or "SYSTEM",
		userId = actor and actor.UserId or 0,
		action = tostring(action or "UNKNOWN"),
		detail = tostring(detail or ""),
		timestamp = os.time()
	}
	table.insert(entries, 1, entry)
	trim()
	warn(string.format("[EW_AUDIT] %s (%d) %s // %s", entry.actor, entry.userId, entry.action, entry.detail))
	if not storeAvailable then
		return entry
	end
	task.spawn(function()
		local success, err = pcall(function()
			store:UpdateAsync(STORE_KEY, function(current)
				local list = type(current) == "table" and current or {}
				table.insert(list, 1, entry)
				while #list > MAX_ENTRIES do
					table.remove(list)
				end
				return list
			end)
		end)
		if not success then
			warn("[ElectricWorld] Audit save failed: " .. tostring(err))
		end
	end)
	return entry
end

function AuditService.getRecent(limit)
	local result = {}
	for index, entry in ipairs(entries) do
		if index > (limit or 10) then
			break
		end
		table.insert(result, Util.deepCopy(entry))
	end
	return result
end

return AuditService
