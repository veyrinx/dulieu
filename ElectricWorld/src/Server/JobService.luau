local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EW = ReplicatedStorage:WaitForChild("ElectricWorld")
local Config = require(EW.Shared.Config)
local Jobs = require(EW.Gameplay.Jobs)
local Progression = require(EW.Gameplay.Progression)
local DataService = require(script.Parent.DataService)
local StateService = require(script.Parent.StateService)
local EconomyService = require(script.Parent.EconomyService)

local JobService = {}

local salaryConnection

local function normalizeJobId(value)
	return tostring(value or ""):lower()
end

function JobService.joinJob(player, jobId)
	local profile = DataService.get(player)
	if not profile then
		return false
	end
	jobId = normalizeJobId(jobId)
	local job = Jobs.get(jobId)
	if not job then
		StateService.notify(player, "Unknown job.", "error")
		return false
	end
	local level = Progression.getLevel(profile.xp)
	if level < job.minLevel then
		StateService.notify(player, job.name .. " requires level " .. tostring(job.minLevel) .. ".", "error")
		return false
	end
	if profile.job == jobId then
		StateService.notify(player, "You already work as a " .. job.name .. ".", "warning")
		return false
	end
	profile.job = jobId
	profile.clockedIn = false
	profile.shiftStarted = 0
	EconomyService.log(profile, "Hired as " .. job.name)
	DataService.markDirty(player)
	StateService.pushProfile(player)
	StateService.notify(player, "HIRED - " .. job.name .. " ($" .. tostring(job.pay) .. "/min)", "success")
	return true
end

function JobService.quitJob(player)
	local profile = DataService.get(player)
	if not profile then
		return false
	end
	if not profile.job then
		StateService.notify(player, "You do not have a job.", "warning")
		return false
	end
	local job = Jobs.get(profile.job)
	profile.job = nil
	profile.clockedIn = false
	profile.shiftStarted = 0
	EconomyService.log(profile, "Resigned from " .. (job and job.name or "job"))
	DataService.markDirty(player)
	StateService.pushProfile(player)
	StateService.notify(player, "You resigned from your position.", "info")
	return true
end

function JobService.toggleClock(player, jobId)
	local profile = DataService.get(player)
	if not profile then
		return false
	end
	jobId = normalizeJobId(jobId)
	local job = profile.job and Jobs.get(profile.job) or nil
	if not job then
		StateService.notify(player, "You need a job before clocking in. Open the Jobs app.", "warning")
		StateService.push(player, "UI", { open = "jobs" })
		return false
	end
	if job.id ~= jobId then
		StateService.notify(player, "This station is for " .. (Jobs.get(jobId) and Jobs.get(jobId).name or "another job") .. ".", "warning")
		return false
	end
	if profile.clockedIn then
		profile.clockedIn = false
		local shiftSeconds = math.max(0, os.time() - (profile.shiftStarted or os.time()))
		profile.shiftStarted = 0
		profile.stats.shifts = (profile.stats.shifts or 0) + 1
		DataService.markDirty(player)
		StateService.pushProfile(player)
		StateService.notify(player, string.format("CLOCKED OUT - shift length %d:%02d", math.floor(shiftSeconds / 60), shiftSeconds % 60), "info")
		return true
	end
	profile.clockedIn = true
	profile.shiftStarted = os.time()
	DataService.markDirty(player)
	StateService.pushProfile(player)
	StateService.notify(player, "CLOCKED IN - " .. job.name .. " ($" .. tostring(job.pay) .. "/min)", "success")
	return true
end

local function paySalaries()
	local intervalMinutes = Config.SalaryInterval / 60
	for _, player in ipairs(Players:GetPlayers()) do
		local profile = DataService.get(player)
		if profile and profile.clockedIn and profile.job then
			local job = Jobs.get(profile.job)
			if job then
				local pay = math.floor(job.pay * intervalMinutes * EconomyService.getSalaryMultiplier(profile))
				EconomyService.addCash(player, pay, "Salary", true)
				EconomyService.addXp(player, 8, nil, true)
				StateService.pushProfile(player)
				StateService.notify(player, "SALARY +$" .. tostring(pay) .. " - " .. job.name, "success")
			end
		end
	end
end

function JobService.start()
	if salaryConnection then
		return
	end
	salaryConnection = task.spawn(function()
		while true do
			task.wait(Config.SalaryInterval)
			local success, err = pcall(paySalaries)
			if not success then
				warn("[ElectricWorld] Salary loop error: " .. tostring(err))
			end
		end
	end)
end

function JobService.onPlayerRemoving(player)
	local profile = DataService.get(player)
	if profile then
		profile.clockedIn = false
		profile.shiftStarted = 0
		DataService.markDirty(player)
	end
end

return JobService
