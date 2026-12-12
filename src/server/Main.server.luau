--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local shared = ReplicatedStorage:WaitForChild("Shared")
local Bootstrap = require(shared:WaitForChild("Bootstrap") :: ModuleScript)
local config = require(shared:WaitForChild("GameConfig") :: ModuleScript)

local serviceNames = {
	"Net", "DataService", "LightingService", "PlotService", "LassoService", "CatchService",
	"PenService", "ShopService", "TrainingService", "EventService", "RewardService",
	"MonetizationService", "Analytics",
}
Bootstrap.Run(script.Parent:WaitForChild("Services"), serviceNames)

if RunService:IsStudio() then
	print(("[Lasso Critters!] Server ready (%d services, %d critters)."):format(#serviceNames, #config.Critters))
end
