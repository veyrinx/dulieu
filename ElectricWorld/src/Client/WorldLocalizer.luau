local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Locale = require(EW.Shared.Locale)

local WorldLocalizer = {}

local started = false

local function translatePrompt(prompt)
	local action = prompt:GetAttribute("EWActionText")
	if type(action) ~= "string" then
		action = prompt.ActionText
		prompt:SetAttribute("EWActionText", action)
	end
	local object = prompt:GetAttribute("EWObjectText")
	if type(object) ~= "string" then
		object = prompt.ObjectText
		prompt:SetAttribute("EWObjectText", object)
	end
	prompt.ActionText = Locale.tr(action)
	prompt.ObjectText = Locale.tr(object)
end

local function refresh()
	for _, descendant in ipairs(workspace:GetDescendants()) do
		if descendant:IsA("ProximityPrompt") then
			translatePrompt(descendant)
		end
	end
end

function WorldLocalizer.start()
	if started then
		return
	end
	started = true
	refresh()
	workspace.DescendantAdded:Connect(function(descendant)
		if descendant:IsA("ProximityPrompt") then
			translatePrompt(descendant)
		end
	end)
	Locale.subscribe(refresh)
end

return WorldLocalizer
