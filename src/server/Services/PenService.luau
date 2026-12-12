--!strict
local Players = game:GetService("Players")
local Config = require(game:GetService("ReplicatedStorage").Shared.GameConfig)
local Pen = {}
local services: any
local pending: {[Player]: any} = {}

local function has(p: Player, pass: string): boolean
	return services.MonetizationService.Has(p,pass)
end

function Pen.Capacity(p: Player, d: any): number
	return math.min(Config.Pen.AbsoluteMaxSlots,d.PenSlots+(if has(p,"ExtraPen") then Config.Passes.ExtraPen.ExtraSlots else 0))
end

function Pen.Income(p: Player, d: any): number
	local total = 0
	for _, entry in d.Pen do
		if Config.CritterById[entry.Id] and Config.VariantById[entry.Variant] then
			total += Config.GetCashPerSecond(entry.Id,entry.Variant)
		end
	end
	total *= (1+Config.Pen.MultiplierPerLevel*d.PenMultiplierLevel)*(1+Config.Rebirth.IncomeBonus*d.Rebirths)
	if has(p,"CashX2") then total *= Config.Passes.CashX2.IncomeMultiplier end
	if has(p,"VIP") then total *= Config.Passes.VIP.IncomeMultiplier end
	if d.Boosts.CashX2Until>os.time() then total *= Config.Products.CashBoost15.IncomeMultiplier end
	return total
end

function Pen.Pending(p: Player): any
	local value = pending[p]
	if value and os.clock()>=value.Expires then pending[p] = nil; return nil end
	return value
end

function Pen.ClearPending(p: Player)
	pending[p] = nil
end

function Pen.Credit(d: any, amount: number)
	d.Cash += amount
	d.TotalCashEarned += amount
end

local function stat(p: Player, name: string, value: number)
	local stats = p:FindFirstChild("leaderstats")
	if not stats then stats=Instance.new("Folder");stats.Name="leaderstats";stats.Parent=p end
	local n = stats:FindFirstChild(name)
	if not n then n=Instance.new("NumberValue");n.Name=name;n.Parent=stats end
	(n :: NumberValue).Value = math.floor(value)
end

function Pen.Push(p: Player)
	local d = services.DataService.Get(p)
	if not d then return end
	stat(p,"Cash",d.Cash); stat(p,"Caught",d.Caught)
	local visible={}
	for i, entry in d.Pen do
		if i>Config.Pen.VisibleModelCap then break end
		visible[i]={Id=entry.Id,Variant=entry.Variant}
	end
	local plot=services.PlotService.GetPlot(p)
	local purchase=Pen.Pending(p)
	services.Net.Send("DataUpdated",p,{
		Cash=d.Cash,Income=Pen.Income(p,d),Caught=d.Caught,PenCount=#d.Pen,PenSlots=Pen.Capacity(p,d),
		Pen=d.Pen,Index=d.Index,RopeTier=d.RopeTier,ArmStrength=d.ArmStrength,TrainingTier=d.TrainingTier,
		PenMultiplierLevel=d.PenMultiplierLevel,BasePenSlots=d.PenSlots,ZonesUnlocked=d.ZonesUnlocked,Rebirths=d.Rebirths,
		SessionSeconds=services.RewardService.Elapsed(p),DailyStreak=d.DailyStreak,LastDailyDay=d.LastDailyDay,
		GiftsClaimed=services.RewardService.Claimed(p),Event=services.EventService.Snapshot(),
		TutorialDone=d.TutorialDone,Settings=d.Settings,AutoOwned=has(p,"AutoThrow"),AutoOn=services.LassoService.IsAuto(p),
		Pending=if purchase then {Id=purchase.Id,Variant=purchase.Variant,SellValue=purchase.SellValue} else nil,
	})
	if plot then
		local value=game:GetService("HttpService"):JSONEncode(visible)
		if plot:GetAttribute("VisibleCritters")~=value then plot:SetAttribute("VisibleCritters",value) end
		plot:SetAttribute("ExtraCritters",math.max(0,#d.Pen-Config.Pen.VisibleModelCap))
	end
end

function Pen.Add(p: Player, d: any, id: string, variant: string, allowPending: boolean): boolean
	if #d.Pen<Pen.Capacity(p,d) then table.insert(d.Pen,{Id=id,Variant=variant});return true end
	if allowPending and not Pen.Pending(p) then
		pending[p]={Id=id,Variant=variant,Expires=os.clock()+Config.Pen.PendingCatchSeconds,
			SellValue=math.floor(Config.GetCashPerSecond(id,variant)*Config.Pen.SellIncomeSeconds)}
	end
	return false
end

function Pen.TryPending(p: Player, d: any)
	local value=Pen.Pending(p)
	if value and Pen.Add(p,d,value.Id,value.Variant,false) then pending[p]=nil end
end

function Pen.Init(registry: any)
	services=registry
	services.Net.Bind("SellCritter",function(p,index)
		local d=services.DataService.Get(p)
		local record=d and d.Pen[index]
		if not record then return end
		Pen.Credit(d,math.floor(Config.GetCashPerSecond(record.Id,record.Variant)*Config.Pen.SellIncomeSeconds))
		table.remove(d.Pen,index); Pen.TryPending(p,d); Pen.Push(p)
	end)
	services.Net.Bind("SetSetting",function(p,name,on)
		local d=services.DataService.Get(p)
		if not d then return end
		d.Settings[name]=on
	end)
	services.Net.Bind("ResolvePenFull",function(p,action)
		local d=services.DataService.Get(p)
		local value=Pen.Pending(p)
		if not d or not value then return end
		pending[p]=nil
		if action=="Sell" then Pen.Credit(d,value.SellValue) end
		Pen.Push(p)
	end)
end

function Pen.Start()
	services.DataService.OnLoaded:Connect(function(p,d)
		local cap=if has(p,"VIP") then Config.Passes.VIP.OfflineCapSeconds else Config.Pen.OfflineCapSeconds
		if d.LastOnline>0 then
			local elapsed=math.clamp(os.time()-d.LastOnline,0,cap)
			local payout=math.floor(Pen.Income(p,d)*elapsed*Config.Pen.OfflineRate)
			if payout>0 then Pen.Credit(d,payout); services.Net.Notify(p,"Welcome back! Your pen earned $"..payout,"Cash") end
		end
		Pen.Push(p)
	end)
	Players.PlayerRemoving:Connect(function(p) pending[p]=nil end)
	task.spawn(function()
		while true do
			task.wait(Config.Pen.IncomeTickSeconds)
			for _, p in Players:GetPlayers() do
				local d=services.DataService.Get(p)
				if d then Pen.Credit(d,Pen.Income(p,d)*Config.Pen.IncomeTickSeconds); Pen.Push(p) end
			end
		end
	end)
end

return Pen
