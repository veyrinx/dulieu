local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local Util = {}

function Util.deepCopy(value)
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, item in pairs(value) do
		copy[key] = Util.deepCopy(item)
	end
	return copy
end

function Util.mergeDefaults(defaults, data)
	if type(data) ~= "table" then
		return Util.deepCopy(defaults)
	end
	local result = Util.deepCopy(defaults)
	for key, value in pairs(data) do
		if type(value) == "table" and type(result[key]) == "table" then
			result[key] = Util.mergeDefaults(result[key], value)
		elseif value ~= nil then
			result[key] = Util.deepCopy(value)
		end
	end
	return result
end

function Util.clamp(value, minimum, maximum)
	if value < minimum then
		return minimum
	elseif value > maximum then
		return maximum
	end
	return value
end

function Util.lerp(a, b, alpha)
	return a + (b - a) * alpha
end

function Util.round(value, decimals)
	local power = 10 ^ (decimals or 0)
	return math.floor(value * power + 0.5) / power
end

function Util.formatNumber(value)
	local number = math.floor(tonumber(value) or 0)
	local formatted = tostring(number)
	while true do
		local replaced, count = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
		formatted = replaced
		if count == 0 then
			break
		end
	end
	return formatted
end

function Util.formatMoney(value)
	return "$" .. Util.formatNumber(value)
end

function Util.formatDuration(seconds)
	local total = math.max(0, math.floor(seconds + 0.5))
	local minutes = math.floor(total / 60)
	local remainder = total % 60
	return string.format("%d:%02d", minutes, remainder)
end

function Util.formatClock(hours)
	local normalized = hours % 24
	local h = math.floor(normalized)
	local m = math.floor((normalized - h) * 60)
	local suffix = "AM"
	if h >= 12 then
		suffix = "PM"
	end
	local display = h % 12
	if display == 0 then
		display = 12
	end
	return string.format("%d:%02d %s", display, m, suffix)
end

function Util.timeOfDay(clockTime)
	if clockTime >= 6 and clockTime < 12 then
		return "MORNING"
	elseif clockTime >= 12 and clockTime < 17 then
		return "AFTERNOON"
	elseif clockTime >= 17 and clockTime < 20 then
		return "EVENING"
	end
	return "NIGHT"
end

function Util.uuid()
	return HttpService:GenerateGUID(false)
end

function Util.shortId(length)
	local alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	local chars = {}
	local random = Random.new()
	for index = 1, length or 6 do
		local position = random:NextInteger(1, #alphabet)
		chars[index] = string.sub(alphabet, position, position)
	end
	return table.concat(chars)
end

function Util.getPlayerByName(name)
	if type(name) ~= "string" then
		return nil
	end
	local lowered = string.lower(name)
	for _, player in ipairs(Players:GetPlayers()) do
		if string.lower(player.Name) == lowered or string.lower(player.DisplayName) == lowered then
			return player
		end
	end
	return nil
end

function Util.getPlayerByUserId(userId)
	for _, player in ipairs(Players:GetPlayers()) do
		if player.UserId == userId then
			return player
		end
	end
	return nil
end

function Util.sanitizeText(text, maxLength)
	local cleaned = string.gsub(tostring(text or ""), "[%z\1-\31\127]", "")
	cleaned = string.sub(cleaned, 1, maxLength or 200)
	return cleaned
end

function Util.countTable(tbl)
	local count = 0
	for _ in pairs(tbl) do
		count += 1
	end
	return count
end

function Util.contains(list, target)
	for _, value in ipairs(list) do
		if value == target then
			return true
		end
	end
	return false
end

function Util.shallowCopy(tbl)
	local copy = {}
	for key, value in pairs(tbl) do
		copy[key] = value
	end
	return copy
end

function Util.distance2D(a, b)
	local delta = Vector3.new(a.X - b.X, 0, a.Z - b.Z)
	return delta.Magnitude
end

function Util.jsonEncode(value)
	local success, result = pcall(function()
		return HttpService:JSONEncode(value)
	end)
	if success then
		return result
	end
	return "{}"
end

function Util.jsonDecode(value)
	if type(value) ~= "string" then
		return nil
	end
	local success, result = pcall(function()
		return HttpService:JSONDecode(value)
	end)
	if success then
		return result
	end
	return nil
end

return Util
