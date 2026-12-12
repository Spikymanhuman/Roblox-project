--!strict
local Players=game:GetService("Players")
local Config=require(game:GetService("ReplicatedStorage").Shared.GameConfig)
local Rewards={}
local joined: {[Player]:number}={}
local claims: {[Player]:{[string]:boolean}}={}
local services: any

function Rewards.Elapsed(p: Player): number
	return math.floor(os.clock()-(joined[p] or os.clock()))
end
function Rewards.Claimed(p: Player): {[string]:boolean}
	return claims[p] or {}
end

local function claim(p: Player,id: string)
	local d=services.DataService.Get(p)
	if not d or not joined[p] then return end
	local reward
	if id=="Daily" then
		local now=os.time()
		local today=os.date("!%Y-%m-%d",now)
		if d.LastDailyDay==today then services.Net.Notify(p,"Daily gift already claimed.","Info");return end
		local yesterday=os.date("!%Y-%m-%d",now-86400)
		local day=if d.LastDailyDay==yesterday then d.DailyStreak%Config.Rewards.DailyStreakDays+1 else 1
		reward=Config.Rewards.Daily[day]
		d.DailyStreak=day;d.LastDailyDay=today
	else
		for _,gift in Config.Rewards.Playtime do
			if gift.Id==id and Rewards.Elapsed(p)>=gift.SecondsPlayed and not claims[p][id] then
				reward=gift;claims[p][id]=true;break
			end
		end
	end
	if reward then
		local amount=math.floor(math.max(reward.MinimumCash,services.PenService.Income(p,d)*reward.IncomeSeconds))
		services.PenService.Credit(d,amount);services.PenService.Push(p)
		services.Net.Notify(p,"Gift opened! +$"..amount,"Cash")
	end
end

function Rewards.Init(registry: any) services=registry;services.Net.Bind("ClaimReward",claim) end
function Rewards.Start()
	local function join(p: Player) joined[p]=os.clock();claims[p]={} end
	Players.PlayerAdded:Connect(join)
	Players.PlayerRemoving:Connect(function(p) joined[p]=nil;claims[p]=nil end)
	for _,p in Players:GetPlayers() do join(p) end
end
return Rewards
