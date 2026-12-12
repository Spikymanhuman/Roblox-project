--!strict
local shared=game:GetService("ReplicatedStorage").Shared
local Config=require(shared.GameConfig)
local Rarity=require(shared.Rarity)
local Catch={}
local services: any
local rng=Random.new()

function Catch.Roll(p: Player,d: any,zoneId: string,stampede: boolean,coOpLuck: number?,bonus: boolean?): any
	local id, variantId, rank
	-- The starter is guaranteed even during a Stampede. Bonus throws don't consume it.
	if d.Caught==0 and not bonus then
		id=Config.StarterCatch.Id; variantId=Config.StarterCatch.Variant
		rank=Config.CritterById[id].Rank
	else
		local rope=Config.Ropes[d.RopeTier] or Config.Ropes[1]
		local tier=Rarity.RollTier(rng,rope.Luck+(coOpLuck or 0),if stampede then Config.Stampede.MinimumRarityRank else 1)
		id=Config.CrittersByZoneAndRarity[zoneId][tier.Id].Id
		variantId=Rarity.RollVariant(rng,if stampede then Config.Stampede.VariantChanceMultiplier else 1).Id
		rank=tier.Rank
	end
	local critter=Config.CritterById[id]
	local key=id.."_"..variantId
	local isNew=not d.Index[key]
	d.Caught += 1
	d.Index[key]=true
	services.Analytics.Step(p,"FirstCatch")
	local putInPen=services.PenService.Add(p,d,id,variantId,not bonus)
	if not putInPen and bonus then
		-- Avoid discarding a co-op roll when there is already a pending regular catch.
		services.PenService.Credit(d,math.floor(Config.GetCashPerSecond(id,variantId)*Config.Pen.SellIncomeSeconds))
		services.Net.Notify(p,"Your bonus catch was sold because your pen is full.","Cash")
	end
	return {CritterId=id,Rarity=critter.Rarity,Rank=rank,Variant=variantId,Added=putInPen,IsNew=isNew}
end

function Catch.Init(registry: any) services=registry end
return Catch
