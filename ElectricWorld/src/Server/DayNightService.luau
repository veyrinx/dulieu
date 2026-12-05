local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Config = require(EW.Shared.Config)
local Util = require(EW.Shared.Util)
local StateService = require(script.Parent.StateService)

local DayNightService = {}

local clockTime = Config.DayStartClock
local isNight = false
local started = false

local function isNightClock(value)
	return value >= Config.NightStart or value < Config.NightEnd
end

local function applyLighting()
	local night = isNightClock(clockTime)
	if night ~= isNight then
		isNight = night
		for _, light in ipairs(CollectionService:GetTagged(Config.NightLightTag)) do
			if light:IsA("PointLight") or light:IsA("SpotLight") or light:IsA("SurfaceLight") then
				light.Enabled = night
			end
		end
		for _, window in ipairs(CollectionService:GetTagged(Config.WindowTag)) do
			if window:IsA("BasePart") then
				if night then
					window.Material = Enum.Material.Neon
					window.Color = Color3.fromRGB(94, 150, 196)
					window.Transparency = 0.12
				else
					window.Material = window:GetAttribute("EWDayMaterial") or Enum.Material.Glass
					window.Color = window:GetAttribute("EWDayColor") or Color3.fromRGB(30, 78, 112)
					window.Transparency = 0.18
				end
			end
		end
		Lighting.Brightness = night and 0.7 or 2.2
		StateService.pushAll("World", DayNightService.getState())
	end
	Lighting.ClockTime = clockTime
end

function DayNightService.getState()
	return {
		clockTime = Util.round(clockTime, 2),
		label = Util.formatClock(clockTime),
		period = Util.timeOfDay(clockTime),
		isNight = isNightClock(clockTime)
	}
end

function DayNightService.start()
	if started then
		return
	end
	started = true
	Lighting.ClockTime = clockTime
	isNight = isNightClock(clockTime)
	Lighting.Brightness = isNight and 0.7 or 2.2
	for _, light in ipairs(CollectionService:GetTagged(Config.NightLightTag)) do
		if light:IsA("PointLight") or light:IsA("SpotLight") or light:IsA("SurfaceLight") then
			light.Enabled = isNight
		end
	end
	StateService.pushAll("World", DayNightService.getState())
	task.spawn(function()
		local accumulator = 0
		while true do
			local delta = task.wait(1)
			local hoursPerSecond = 24 / Config.DayLengthSeconds
			clockTime = (clockTime + hoursPerSecond * (delta or 1)) % 24
			Lighting.ClockTime = clockTime
			applyLighting()
			accumulator += delta or 1
			if accumulator >= 5 then
				accumulator = 0
				StateService.pushAll("World", DayNightService.getState())
			end
		end
	end)
end

return DayNightService
