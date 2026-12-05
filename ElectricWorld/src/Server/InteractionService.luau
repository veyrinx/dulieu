local ProximityPromptService = game:GetService("ProximityPromptService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Util = require(EW.Shared.Util)
local ActionRouter = require(script.Parent.ActionRouter)

local InteractionService = {}

local lastInteraction = {}

function InteractionService.init()
	ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
		if not prompt or not player then
			return
		end
		local action = prompt:GetAttribute("EWAction")
		if not action then
			return
		end
		local now = os.clock()
		local last = lastInteraction[player.UserId] or 0
		if now - last < 0.25 then
			return
		end
		lastInteraction[player.UserId] = now
		local payload = Util.jsonDecode(prompt:GetAttribute("EWPayload") or "{}") or {}
		local success, err = pcall(function()
			ActionRouter.handle(player, action, payload, "prompt")
		end)
		if not success then
			warn("[ElectricWorld] Interaction error: " .. tostring(err))
		end
	end)
end

return InteractionService
