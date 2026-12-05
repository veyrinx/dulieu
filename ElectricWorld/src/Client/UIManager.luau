local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local ClientState = require(script.Parent.ClientState)
local Notifications = require(script.Parent.Notifications)
local LoadingScreen = require(script.Parent.LoadingScreen)
local HUD = require(script.Parent.HUD)
local Phone = require(script.Parent.Phone)
local WorldLocalizer = require(script.Parent.WorldLocalizer)

local UIManager = {}

local started = false

function UIManager.start(remotes)
	if started then
		return
	end
	started = true

	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ElectricWorldUI"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = 10
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = playerGui

	WorldLocalizer.start()

	local hudApi
	local phone = Phone.create(screenGui, {
		onVisibilityChanged = function(visible)
			if hudApi then
				hudApi.setPhoneVisible(visible)
			end
		end
	})
	local loading = LoadingScreen.create(screenGui)
	local notifications = Notifications.create(screenGui)
	hudApi = HUD.create(screenGui, {
		onPhone = function()
			phone.toggle()
		end
	})
	notifications.connect(remotes)

	local finishedLoading = false
	local function finishLoading()
		if finishedLoading then
			return
		end
		finishedLoading = true
		loading.finish()
	end

	remotes.State.OnClientEvent:Connect(function(topic, payload)
		if topic == "UI" and payload and payload.open then
			phone.open(payload.open)
		elseif topic == "World" then
			loading.setStatus("GRID CLOCK ONLINE")
		elseif topic == "Grid" then
			loading.setStatus("GRID TELEMETRY LINKED")
		end
	end)

	ClientState.subscribe(function(topic)
		if topic == "Profile" then
			task.defer(finishLoading)
		elseif topic == "Grid" then
			loading.setStatus("SYNCING GENERATION DATA")
		elseif topic == "World" then
			loading.setStatus("CALIBRATING DAYLIGHT CYCLE")
		end
	end)

	if ClientState.get("profile") then
		task.defer(finishLoading)
	end
	task.delay(8, finishLoading)

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end
		if input.KeyCode == Enum.KeyCode.P then
			phone.toggle()
		elseif input.KeyCode == Enum.KeyCode.Escape and phone.isOpen() then
			phone.close()
		end
	end)

	return {
		screenGui = screenGui,
		phone = phone,
		hud = hudApi,
		loading = loading,
		notifications = notifications
	}
end

return UIManager
