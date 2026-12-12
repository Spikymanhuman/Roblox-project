--!strict
local MarketplaceService=game:GetService("MarketplaceService")
local player=game:GetService("Players").LocalPlayer
local shared=game:GetService("ReplicatedStorage").Shared
local Config=require(shared.GameConfig)
local Format=require(shared.Format)
local Shop={}
local ui: any
function Shop.Init(registry: any) ui=registry.UIController end
local function buy(id: string): ()->() return function() ui.Send("BuyItem",id) end end

function Shop.Render(tab: string,d: any)
	if tab=="Ropes" then
		for i,r in Config.Ropes do
			local available=i==d.RopeTier+1
			local state=if i==d.RopeTier then "Equipped" elseif i<d.RopeTier then "Owned" elseif available then Format.Cash(r.Cost) else "Locked"
			ui.Row(r.Name,("×%.1f distance · %d%% free rare-tier luck"):format(r.DistanceMultiplier,math.floor(r.Luck*100+.5)),state,
				if available then buy("Rope") else nil,"Green")
		end
	elseif tab=="Pen" then
		local cfg=Config.Pen
		local upgrades=math.floor((d.BasePenSlots-cfg.StartingSlots)/cfg.SlotUpgradeAmount)
		ui.Row("More pen space",("Add %d slots · %d currently available"):format(cfg.SlotUpgradeAmount,d.PenSlots),
			if d.BasePenSlots<cfg.BaseMaxSlots then Format.Cash(Config.PenSlotUpgradeCost(upgrades)) else "Maxed",
			if d.BasePenSlots<cfg.BaseMaxSlots then buy("PenSlots") else nil)
		ui.Row("Pen income boost",("Level %d · +25%% income per level"):format(d.PenMultiplierLevel),
			if d.PenMultiplierLevel<cfg.MultiplierMaxLevel then Format.Cash(Config.PenMultiplierUpgradeCost(d.PenMultiplierLevel)) else "Maxed",
			if d.PenMultiplierLevel<cfg.MultiplierMaxLevel then buy("PenMultiplier") else nil)
		for i,r in d.Pen do
			local c=Config.CritterById[r.Id]
			if c then
				ui.Row((if r.Variant=="Normal" then "" else r.Variant.." ")..c.Name,Format.Income(Config.GetCashPerSecond(r.Id,r.Variant)),
					"Sell "..Format.Cash(math.floor(Config.GetCashPerSecond(r.Id,r.Variant)*cfg.SellIncomeSeconds)),
					function() ui.Send("SellCritter",i) end,"Coral")
			end
		end
	elseif tab=="Training" then
		for i,t in Config.Training.Tiers do
			local nextTier=i==d.TrainingTier+1
			ui.Row(t.Name,("Gain %d Arm Strength per rep at your bale."):format(t.StrengthPerRep),
				if i<=d.TrainingTier then "Owned" elseif nextTier then Format.Cash(t.Cost) else "Locked",
				if nextTier then buy("TrainingTier") else nil)
		end
	elseif tab=="Zones" then
		for i,zone in Config.Zones do
			local can=i>1 and zone.InMVP and not d.ZonesUnlocked[zone.Id] and d.ZonesUnlocked[Config.Zones[i-1].Id]
			ui.Row(zone.Name,("%d–%d studs · base %s"):format(zone.MinDistance,zone.MaxDistance,Format.Income(zone.BaseCashPerSecond)),
				if d.ZonesUnlocked[zone.Id] then "Open" elseif not zone.InMVP then "Later" elseif not can then "Locked" else Format.Cash(zone.UnlockCost),
				if can then buy("Zone:"..zone.Id) else nil,"Sky")
		end
	elseif tab=="Robux" then
		ui.TextRow("Fair upgrades only","No paid luck, random purchases, or paid spins.")
		for _,key in {"CashX2","VIP","AutoThrow","ExtraPen","LongRope"} do
			local pass=Config.Passes[key]
			ui.Row(pass.Name,"Permanent upgrade",if pass.Id>0 then "R$ "..pass.Price else "Coming soon",
				if pass.Id>0 then function() MarketplaceService:PromptGamePassPurchase(player,pass.Id) end else nil,"Grape")
		end
		for _,key in {"CashSmall","CashMedium","CashLarge","CashBoost15","InstantTraining"} do
			local product=Config.Products[key]
			ui.Row(product.Name,"Gives the listed boost, never a random reward.",if product.Id>0 then "R$ "..product.Price else "Coming soon",
				if product.Id>0 then function() MarketplaceService:PromptProductPurchase(player,product.Id) end else nil,"Grape")
		end
	end
end

function Shop.Rebirth(d: any)
	ui.TextRow(("Rebirth %d  ·  +25%% income each"):format(d.Rebirths+1),"Earn a permanent boost. Unlock Dusty Dunes and pay "..Format.Cash(Config.RebirthCost(d.Rebirths))..".")
	ui.TextRow("What resets","Cash, rope, pen contents and upgrades, zones, and Arm Strength.")
	ui.TextRow("What stays","Critter Index, training tier, catches, passes, and daily streak.")
	ui.Row("Confirm rebirth","You can’t undo the reset.",if d.ZonesUnlocked.Desert then "Rebirth" else "Locked",
		if d.ZonesUnlocked.Desert then buy("Rebirth") else nil,"Grape")
end
return Shop
