--!strict
local Players=game:GetService("Players")
local Config=require(game:GetService("ReplicatedStorage").Shared.GameConfig)
local Training={}
local cooldown: {[Player]:number}={}
function Training.Init(services: any)
	services.Net.Bind("TrainRep",function(p)
		local d=services.DataService.Get(p)
		local t=os.clock()
		if not d or t-(cooldown[p] or -math.huge)<Config.Training.RepCooldownSeconds then return end
		if not services.PlotService.IsNear(p,"TrainingPost",Config.Training.MaxPostDistance) then
			services.Net.Notify(p,"Move closer to your training bale.","Info");return
		end
		cooldown[p]=t
		local strength=Config.Training.Tiers[d.TrainingTier].StrengthPerRep
		d.ArmStrength+=strength
		services.PenService.Push(p)
		services.Net.Notify(p,"+"..strength.." Arm Strength","Success")
	end)
end
function Training.Start() Players.PlayerRemoving:Connect(function(p) cooldown[p]=nil end) end
return Training
