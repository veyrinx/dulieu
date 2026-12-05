local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = {}

local FOLDER_NAME = "Remotes"
local EVENT_NAMES = { "Action", "State", "Notify" }

function Remotes.serverInit()
	local folder = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = FOLDER_NAME
		folder.Parent = ReplicatedStorage
	end
	for _, name in ipairs(EVENT_NAMES) do
		if not folder:FindFirstChild(name) then
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = folder
		end
	end
	return folder
end

function Remotes.clientInit()
	local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME, 30)
	if not folder then
		error("ElectricWorld remotes folder was not created by the server")
	end
	local map = {}
	for _, name in ipairs(EVENT_NAMES) do
		map[name] = folder:WaitForChild(name, 30)
	end
	return map
end

function Remotes.get(name)
	local folder = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
	if not folder then
		return nil
	end
	return folder:FindFirstChild(name)
end

return Remotes
