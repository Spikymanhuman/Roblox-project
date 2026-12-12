--!strict
local AnalyticsService=game:GetService("AnalyticsService")
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Analytics={}
local steps={Joined=1,FirstThrow=2,FirstCatch=3,OpenedShop=4,FirstPurchase=5,TutorialDone=6}
local last: {[Player]: number}={}
function Analytics.Step(player: Player,name: string)
	if RunService:IsStudio() then return end
	local n=steps[name]
	if not n or n<=(last[player] or 0) then return end
	last[player]=n
	pcall(function() AnalyticsService:LogOnboardingFunnelStepEvent(player,n,name) end)
end
function Analytics.Start()
	Players.PlayerAdded:Connect(function(p) Analytics.Step(p,"Joined") end)
	Players.PlayerRemoving:Connect(function(p) last[p]=nil end)
	for _,p in Players:GetPlayers() do Analytics.Step(p,"Joined") end
end
return Analytics
