--!strict
-- All luck is earned in gameplay. These helpers do not wire a client or grant a catch.
local GameConfig = require(script.Parent.GameConfig)

type Tier = GameConfig.Tier
type Variant = GameConfig.Variant

local Rarity = {}

local function positiveFinite(value: number?, default: number): number
	if value == nil then
		return default
	end
	assert(value == value and math.abs(value) < math.huge and value >= 0, "Invalid roll parameter")
	return value
end

local function tierWeight(tier: Tier, luck: number): number
	return tier.Weight * (if tier.Rank >= GameConfig.RareLuckMinRank then 1 + luck else 1)
end

function Rarity.RollTier(rng: Random, luck: number?, minRank: number?): Tier
	local freeLuck = positiveFinite(luck, 0)
	local minimum = math.clamp(math.ceil(positiveFinite(minRank, 1)), 1, #GameConfig.Rarity)
	local total = 0
	for _, tier in GameConfig.Rarity do
		if tier.Rank >= minimum then
			total += tierWeight(tier, freeLuck)
		end
	end
	assert(total > 0 and total < math.huge, "Invalid rarity total")
	local point = rng:NextNumber() * total
	local cumulative = 0
	for _, tier in GameConfig.Rarity do
		if tier.Rank >= minimum then
			cumulative += tierWeight(tier, freeLuck)
			if point < cumulative then
				return tier
			end
		end
	end
	-- Defends the exact upper endpoint if a test generator supplies 1.
	return GameConfig.Rarity[#GameConfig.Rarity]
end

function Rarity.RollVariant(rng: Random, chanceMultiplier: number?): Variant
	local boost = positiveFinite(chanceMultiplier, 1)
	local point = rng:NextNumber()
	local cumulative = 0
	for _, variant in GameConfig.Variants do
		if variant.Id == "Normal" then
			return variant
		end
		cumulative = math.min(1, cumulative + variant.Chance * boost)
		if point < cumulative or cumulative == 1 then
			return variant
		end
	end
	error("Normal variant missing")
end

return table.freeze(Rarity)
