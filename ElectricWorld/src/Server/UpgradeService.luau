local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Config = require(EW.Shared.Config)
local Upgrades = require(EW.Gameplay.Upgrades)
local DataService = require(script.Parent.DataService)
local StateService = require(script.Parent.StateService)
local EconomyService = require(script.Parent.EconomyService)

local UpgradeService = {}

local started = false
local purchaseCooldowns = {}

local function applyWalkSpeed(player)
	local profile = DataService.get(player)
	if not profile then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local level = Upgrades.getLevel(profile, "mobility_rig")
	humanoid.WalkSpeed = Config.BaseWalkSpeed + Upgrades.walkSpeedBonus(level)
end

function UpgradeService.apply(player)
	applyWalkSpeed(player)
end

function UpgradeService.purchase(player, trackId)
	local profile = DataService.get(player)
	if not profile then
		return false
	end
	local track = Upgrades.get(trackId)
	if not track then
		StateService.notify(player, "Unknown upgrade.", "error")
		return false
	end
	local now = os.clock()
	if now - (purchaseCooldowns[player.UserId] or 0) < 0.5 then
		return false
	end
	purchaseCooldowns[player.UserId] = now
	local level = Upgrades.getLevel(profile, track.id)
	if level >= track.maxLevel then
		StateService.notify(player, track.name .. " is already at max level.", "warning")
		return false
	end
	local cost = Upgrades.costFor(track.id, level)
	if not cost then
		return false
	end
	local success = EconomyService.spendCash(player, cost, "Upgrade: " .. track.name)
	if not success then
		StateService.notify(player, "Not enough cash for " .. track.name .. ".", "error")
		return false
	end
	profile.upgrades[track.id] = level + 1
	profile.stats.upgrades = (profile.stats.upgrades or 0) + 1
	DataService.markDirty(player)
	StateService.pushProfile(player)
	StateService.notify(player, "UPGRADED " .. track.name .. " TO LEVEL " .. tostring(level + 1), "success")
	if track.id == "mobility_rig" then
		applyWalkSpeed(player)
	end
	return true
end

function UpgradeService.start()
	if started then
		return
	end
	started = true
	local function hook(player)
		player.CharacterAdded:Connect(function()
			task.delay(0.5, function()
				if player.Parent then
					applyWalkSpeed(player)
				end
			end)
		end)
		applyWalkSpeed(player)
	end
	for _, player in ipairs(Players:GetPlayers()) do
		hook(player)
	end
	Players.PlayerAdded:Connect(hook)
end

return UpgradeService
