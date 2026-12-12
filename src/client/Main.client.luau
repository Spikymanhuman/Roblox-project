--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local shared = ReplicatedStorage:WaitForChild("Shared")
local Bootstrap = require(shared:WaitForChild("Bootstrap") :: ModuleScript)

local controllerNames = {
	"UIController", "HudController", "LassoController", "CameraFX", "SoundController",
	"Haptics", "PenVisuals", "ShopController", "IndexController", "RewardsController",
	"TutorialController", "StampedeController", "SettingsController",
}
Bootstrap.Run(script.Parent:WaitForChild("Controllers"), controllerNames)

if RunService:IsStudio() then
	print(("[Lasso Critters!] Client ready (%d controllers)."):format(#controllerNames))
end
