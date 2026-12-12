--!strict
local Players=game:GetService("Players")
local shared=game:GetService("ReplicatedStorage").Shared
local Config=require(shared.GameConfig)
local Meter=require(shared.Meter)
local Lasso={}
local services: any
local held: {[Player]: number}={}
local lastStart: {[Player]: number}={}
local perfects: {[Player]: any}={}
local auto: {[Player]: number}={}
local function now(): number return workspace:GetServerTimeNow() end
local function able(p: Player): string?
	if not services.DataService.Get(p) then return "Your ranch is loading." end
	if services.PenService.Pending(p) then return "Choose what to do with your last catch first." end
	if not services.PlotService.IsNear(p,"ThrowSpot",Config.Throw.MaxThrowSpotDistance) then return "Stand on your throwing deck." end
	return nil
end

function Lasso.IsAuto(p: Player): boolean return auto[p]~=nil end

local function zoneFor(d: any, distance: number): (string,number,boolean)
	local zoneId="Meadow"
	local limit=Config.ZoneById.Meadow.MaxDistance
	for _, zone in Config.Zones do
		if not zone.InMVP or not d.ZonesUnlocked[zone.Id] then break end
		limit=zone.MaxDistance
		if distance>=zone.MinDistance then zoneId=zone.Id end
	end
	return zoneId,math.min(distance,limit),distance>limit
end

local function pair(p: Player,zone: string, stampede: boolean)
	local t=now()
	local partner, choice
	for other, entry in perfects do
		if t-entry.At>Config.DoubleLasso.WindowSeconds or other.Parent~=Players then
			perfects[other]=nil
		elseif other~=p and services.DataService.Get(other) and (not choice or entry.At>choice.At) then
			partner=other; choice=entry
		end
	end
	if not partner or not choice then perfects[p]={At=t,Zone=zone,Stampede=stampede};return end
	perfects[p]=nil;perfects[partner]=nil
	local ok,friends=pcall(function() return p:IsFriendsWith(partner.UserId) end)
	local luck=if ok and friends then Config.DoubleLasso.FriendLuck else 0
	for who,where in {[p]={zone,stampede},[partner]={choice.Zone,choice.Stampede}} do
		local d=services.DataService.Get(who)
		if d then
			local result=services.CatchService.Roll(who,d,where[1],where[2],luck,true)
			services.Net.Notify(who,"DOUBLE LASSO! Bonus: "..Config.CritterById[result.CritterId].Name,"Coop")
			if where[2] then services.EventService.Record(who,result.Rank,Config.CritterById[result.CritterId].Name) end
			services.PenService.Push(who)
		end
	end
end

local function release(p: Player,power: number)
	local d=services.DataService.Get(p)
	local cf=services.PlotService.GetThrowCFrame(p)
	if not d or not cf then return end
	local rope=Config.Ropes[d.RopeTier] or Config.Ropes[1]
	local distance=Config.Throw.BaseDistance*(1+d.ArmStrength*Config.Throw.DistancePerArmStrength)*rope.DistanceMultiplier*Meter.Multiplier(power)
	if services.MonetizationService.Has(p,"LongRope") then distance*=Config.Passes.LongRope.DistanceMultiplier end
	local zoneId,reach,clamped=zoneFor(d,distance)
	local stampede=services.EventService.Active()
	local result=services.CatchService.Roll(p,d,zoneId,stampede,nil,false)
	result.Landing=Vector3.new(cf.Position.X,.33,cf.Position.Z)+cf.LookVector*reach
	result.Distance=reach;result.RawDistance=distance;result.Power=power
	result.Perfect=Meter.IsPerfect(power);result.ZoneId=zoneId;result.Stampede=stampede;result.Coop=false
	result.Reason=if clamped then "ZoneLocked" else nil
	result.RopeColor=rope.Color
	services.Net.Send("ThrowResult",p,result)
	services.PenService.Push(p)
	if stampede then services.EventService.Record(p,result.Rank,Config.CritterById[result.CritterId].Name) end
	if result.Perfect then task.spawn(pair,p,zoneId,stampede) end
end

function Lasso.Init(registry: any)
	services=registry
	services.Net.Bind("RequestThrowStart",function(p)
		local t=now()
		local reason=able(p)
		if reason then return {Reason=reason} end
		if t-(lastStart[p] or -math.huge)<Config.Throw.CooldownSeconds or (held[p] and t-held[p]<=Config.Throw.MaxHoldSeconds) then
			return {Reason="Ready in a moment."}
		end
		lastStart[p]=t; held[p]=t
		services.Analytics.Step(p,"FirstThrow")
		return {Start=t}
	end)
	services.Net.Bind("ReleaseThrow",function(p)
		local started=held[p]; held[p]=nil
		if not started or able(p) then return end
		local elapsed=now()-started
		if elapsed<0 or elapsed>Config.Throw.MaxHoldSeconds then return end
		local compensated=math.max(0,elapsed-math.min(p:GetNetworkPing()*Config.Throw.PingCompensationFactor,Config.Throw.MaxPingCompensationSeconds))
		release(p,Meter.PowerAt(compensated))
	end)
	services.Net.Bind("SetAutoThrow",function(p,enabled)
		if enabled and services.MonetizationService.Has(p,"AutoThrow") then auto[p]=now() else auto[p]=nil end
		services.PenService.Push(p)
	end)
end

function Lasso.Start()
	Players.PlayerRemoving:Connect(function(p) held[p]=nil;lastStart[p]=nil;auto[p]=nil;perfects[p]=nil end)
	task.spawn(function()
		while true do
			task.wait(.25)
			local t=now()
			for p,start in held do if t-start>Config.Throw.MaxHoldSeconds then held[p]=nil end end
			for p,deadline in auto do
				if t>=deadline then
					auto[p]=t+Config.Passes.AutoThrow.IntervalSeconds
					if not held[p] and not able(p) and services.MonetizationService.Has(p,"AutoThrow") then
						lastStart[p]=t; release(p,Config.Passes.AutoThrow.Power)
					end
				end
			end
		end
	end)
end

return Lasso
