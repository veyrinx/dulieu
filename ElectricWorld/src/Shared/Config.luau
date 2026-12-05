local Config = {}

Config.GameName = "ELECTRIC WORLD"
Config.Version = "0.1.0"
Config.MapSize = 2600
Config.SpawnPosition = Vector3.new(345, 3.6, 112)
Config.SpawnFacing = Vector3.new(0, 0, -1)

Config.StartingCash = 350
Config.StartingJob = "Unemployed"
Config.XpBase = 100
Config.XpGrowth = 1.32
Config.JobXpPerLevel = 500

Config.MaxActiveMissions = 3
Config.MissionCooldown = 150
Config.MissionAbandonCooldown = 60

Config.SalaryInterval = 60
Config.GridTickInterval = 5
Config.BaseWalkSpeed = 16
Config.DayLengthSeconds = 720
Config.DayStartClock = 15.5
Config.NightStart = 18.4
Config.NightEnd = 6.2

Config.DataStoreName = "ElectricWorldProfiles_v1"
Config.CompanyStoreName = "ElectricWorldCompanies_v1"
Config.DataSchemaVersion = 2
Config.AutoSaveInterval = 120
Config.DataRetries = 3

Config.CompanyCreateCost = 2500
Config.CompanyMaxMembers = 10
Config.CompanyNameMin = 3
Config.CompanyNameMax = 24
Config.CompanyInviteLifetime = 180
Config.CompanyChatLimit = 40
Config.CompanyContributionPresets = { 100, 500, 2500 }

Config.InteractionTag = "EW_Interact"
Config.NightLightTag = "EW_NightLight"
Config.AviationTag = "EW_Aviation"
Config.WindowTag = "EW_Window"
Config.RotorTag = "EW_Rotor"
Config.TransformerFaultTag = "EW_TXFault"

Config.VehicleSpawnDistance = 90
Config.VehicleHeight = 3.4
Config.VehicleMaxDistance = 900
Config.VehicleRecallDistance = 350
Config.GaragePadPositions = {
	CFrame.new(-60, 0.6, 470),
	CFrame.new(-60, 0.6, 540),
	CFrame.new(-60, 0.6, 610)
}

Config.DefaultInventory = {
	repair_kit = 1
}

Config.ActivityLogLimit = 6
Config.NotificationLifetime = 6
Config.TeleportCooldown = 1

return Config
