local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Remotes = require(EW.Shared.Remotes)
local Locale = require(EW.Shared.Locale)

local ClientState = {}

local data = {
	profile = nil,
	grid = nil,
	world = nil,
	company = nil,
	vehicles = nil,
	admin = nil
}

local STATE_TOPICS = {
	profile = true,
	grid = true,
	world = true,
	company = true,
	vehicles = true,
	admin = true
}

local listeners = {}
local remotes

function ClientState.bind()
	remotes = Remotes.clientInit()
	local stateEvent = remotes.State
	stateEvent.OnClientEvent:Connect(function(topic, payload)
		local key = string.lower(topic)
		if STATE_TOPICS[key] then
			data[key] = payload
			if key == "profile" and type(payload) == "table" and type(payload.settings) == "table" then
				Locale.setLanguage(payload.settings.language)
			end
			for _, listener in ipairs(listeners) do
				local success, err = pcall(listener, topic, payload)
				if not success then
					warn("[ElectricWorld] State listener error: " .. tostring(err))
				end
			end
		end
	end)
	return remotes
end

function ClientState.get(key)
	if key then
		return data[key]
	end
	return data
end

function ClientState.subscribe(listener)
	table.insert(listeners, listener)
	return function()
		for index, existing in ipairs(listeners) do
			if existing == listener then
				table.remove(listeners, index)
				break
			end
		end
	end
end

function ClientState.send(action, payload)
	if remotes then
		remotes.Action:FireServer(action, payload or {})
	end
end

function ClientState.getRemotes()
	return remotes
end

return ClientState
