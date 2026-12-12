--!strict
local Config=require(game:GetService("ReplicatedStorage").Shared.GameConfig)
local Shop={}
local services: any

local function buy(p: Player,id: string)
	local d=services.DataService.Get(p)
	if not d then return end
	local price, apply
	if id=="Rope" then
		local tier=Config.Ropes[d.RopeTier+1]
		if tier then price=tier.Cost; apply=function()
			d.RopeTier+=1
			if d.RopeTier==2 and not d.TutorialDone then
				d.TutorialDone=true
				services.Analytics.Step(p,"FirstPurchase");services.Analytics.Step(p,"TutorialDone")
			end
		end end
	elseif id=="PenSlots" and d.PenSlots<Config.Pen.BaseMaxSlots then
		price=Config.PenSlotUpgradeCost(math.floor((d.PenSlots-Config.Pen.StartingSlots)/Config.Pen.SlotUpgradeAmount))
		apply=function()
			d.PenSlots=math.min(Config.Pen.BaseMaxSlots,d.PenSlots+Config.Pen.SlotUpgradeAmount)
			services.PenService.TryPending(p,d)
		end
	elseif id=="PenMultiplier" and d.PenMultiplierLevel<Config.Pen.MultiplierMaxLevel then
		price=Config.PenMultiplierUpgradeCost(d.PenMultiplierLevel)
		apply=function() d.PenMultiplierLevel+=1 end
	elseif id=="TrainingTier" then
		local tier=Config.Training.Tiers[d.TrainingTier+1]
		if tier then price=tier.Cost;apply=function() d.TrainingTier+=1 end end
	elseif id=="Rebirth" and d.ZonesUnlocked[Config.Rebirth.RequiredZone] then
		price=Config.RebirthCost(d.Rebirths)
		apply=function()
			local reset=Config.Rebirth.ResetValues
			d.Cash=reset.Cash;d.RopeTier=reset.RopeTier;d.Pen={};d.PenSlots=reset.PenSlots
			d.PenMultiplierLevel=reset.PenMultiplierLevel;d.ZonesUnlocked=table.clone(reset.ZonesUnlocked)
			d.ArmStrength=reset.ArmStrength;d.Rebirths+=1;services.PenService.ClearPending(p)
		end
	else
		for i,zone in Config.Zones do
			if i>1 and zone.InMVP and id=="Zone:"..zone.Id and not d.ZonesUnlocked[zone.Id] and d.ZonesUnlocked[Config.Zones[i-1].Id] then
				price=zone.UnlockCost;apply=function() d.ZonesUnlocked[zone.Id]=true end;break
			end
		end
	end
	if price==nil or not apply then services.Net.Notify(p,"That upgrade isn’t available yet.","Locked");return end
	if d.Cash<price then services.Net.Notify(p,"Not enough cash yet.","Error");return end
	d.Cash-=price
	apply()
	services.PenService.Push(p)
	services.Net.Notify(p,if id=="Rebirth" then "REBIRTH ×"..d.Rebirths.."!" else "Upgrade unlocked!",if id=="Rebirth" then "Rebirth" else "Success")
end

function Shop.Init(registry: any)
	services=registry
	services.Net.Bind("BuyItem",buy)
end
return Shop
