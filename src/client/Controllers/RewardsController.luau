--!strict
local shared=game:GetService("ReplicatedStorage").Shared
local Config=require(shared.GameConfig)
local Format=require(shared.Format)
local Rewards={}
local ui: any
function Rewards.Init(registry: any) ui=registry.UIController end
function Rewards.Render(d: any)
	local today=os.date("!%Y-%m-%d",os.time())
	local yesterday=os.date("!%Y-%m-%d",os.time()-86400)
	local done=d.LastDailyDay==today
	local streak=if done then d.DailyStreak elseif d.LastDailyDay==yesterday then d.DailyStreak%#Config.Rewards.Daily+1 else 1
	local daily=Config.Rewards.Daily[streak]
	ui.Row("Daily ranch gift  ·  Day "..streak,"At least "..Format.Cash(daily.MinimumCash).." · resets at midnight UTC.",
		if done then "Claimed" else "Claim",if not done then function() ui.Send("ClaimReward","Daily") end else nil,"Sun")
	for _,gift in Config.Rewards.Playtime do
		local wait=math.max(0,gift.SecondsPlayed-d.SessionSeconds)
		local claimed=d.GiftsClaimed[gift.Id]
		ui.Row(("%d-minute gift"):format(gift.SecondsPlayed/60),"At least "..Format.Cash(gift.MinimumCash),
			if claimed then "Claimed" elseif wait>0 then Format.Time(wait) else "Claim",
			if not claimed and wait==0 then function() ui.Send("ClaimReward",gift.Id) end else nil)
	end
end
return Rewards
