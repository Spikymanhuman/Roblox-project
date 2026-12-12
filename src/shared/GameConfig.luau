--!strict
-- The single source of truth for balance. Keep GAME_SPEC.md in sync with edits.

export type Zone = {
	Id: string, Name: string, MinDistance: number, MaxDistance: number,
	UnlockCost: number, BaseCashPerSecond: number, Color: Color3, InMVP: boolean,
}

export type Tier = {
	Id: string, Rank: number, Weight: number, CashMultiplier: number, Color: Color3,
}

export type Variant = {
	Id: string, Chance: number, CashMultiplier: number, ModelScale: number, Color: Color3?,
}

export type Critter = {
	Id: string, Name: string, ZoneId: string, Rarity: string, Rank: number, CashPerSecond: number,
}

local function rgb(hex: string): Color3
	return Color3.fromHex(hex)
end

local zones: { Zone } = {
	{ Id = "Meadow", Name = "Sunny Meadow", MinDistance = 0, MaxDistance = 90, UnlockCost = 0, BaseCashPerSecond = 1, Color = rgb("7ED957"), InMVP = true },
	{ Id = "Forest", Name = "Whisper Forest", MinDistance = 90, MaxDistance = 180, UnlockCost = 2500, BaseCashPerSecond = 12, Color = rgb("2FA36B"), InMVP = true },
	{ Id = "Desert", Name = "Dusty Dunes", MinDistance = 180, MaxDistance = 300, UnlockCost = 40000, BaseCashPerSecond = 150, Color = rgb("F2C14E"), InMVP = true },
	{ Id = "Snowy", Name = "Snowy Peaks", MinDistance = 300, MaxDistance = 450, UnlockCost = 600000, BaseCashPerSecond = 2000, Color = rgb("BDE6FF"), InMVP = false },
	{ Id = "Volcano", Name = "Volcano Ridge", MinDistance = 450, MaxDistance = 650, UnlockCost = 9000000, BaseCashPerSecond = 28000, Color = rgb("FF6B3D"), InMVP = false },
	{ Id = "Candy", Name = "Candy Clouds", MinDistance = 650, MaxDistance = 1000, UnlockCost = 150000000, BaseCashPerSecond = 400000, Color = rgb("FF9BD2"), InMVP = false },
}

local tiers: { Tier } = {
	{ Id = "Common", Rank = 1, Weight = 62, CashMultiplier = 1, Color = rgb("B8C2CC") },
	{ Id = "Uncommon", Rank = 2, Weight = 25, CashMultiplier = 2.5, Color = rgb("5BD45B") },
	{ Id = "Rare", Rank = 3, Weight = 10, CashMultiplier = 6, Color = rgb("3FA9F5") },
	{ Id = "Epic", Rank = 4, Weight = 2.7, CashMultiplier = 15, Color = rgb("B05CFF") },
	{ Id = "Legendary", Rank = 5, Weight = 0.3, CashMultiplier = 50, Color = rgb("FFC93C") },
}

-- The three special variants are disjoint buckets in one roll, not three independent rolls.
local variants: { Variant } = {
	{ Id = "Rainbow", Chance = 0.002, CashMultiplier = 10, ModelScale = 1, Color = nil },
	{ Id = "Golden", Chance = 0.01, CashMultiplier = 5, ModelScale = 1, Color = rgb("FFD54A") },
	{ Id = "Giant", Chance = 0.04, CashMultiplier = 3, ModelScale = 1.8, Color = rgb("FF8A3D") },
}
local specialChance = 0
for _, variant in variants do
	specialChance += variant.Chance
end
assert(specialChance < 1, "Special variants must leave room for Normal")
table.insert(variants, { Id = "Normal", Chance = 1 - specialChance, CashMultiplier = 1, ModelScale = 1 })

-- Each row follows the rarity order above. BerryCub is the explicit ID in the spec.
local roster: { [string]: { { string } } } = {
	Meadow = {
		{ "PuffballSheep", "Puffball Sheep" }, { "ButtonChick", "Button Chick" },
		{ "HoppyBunny", "Hoppy Bunny" }, { "CloverCalf", "Clover Calf" }, { "SunnyGoat", "Sunny Goat" },
	},
	Forest = {
		{ "AcornSquirrel", "Acorn Squirrel" }, { "MossyFrog", "Mossy Frog" },
		{ "BerryCub", "Berry Bear Cub" }, { "TwilightFox", "Twilight Fox" }, { "ElderStag", "Elder Stag" },
	},
	Desert = {
		{ "DuneLizard", "Dune Lizard" }, { "CactusTortoise", "Cactus Tortoise" },
		{ "SandyFennec", "Sandy Fennec" }, { "MirageCamel", "Mirage Camel" }, { "SunstoneCat", "Sunstone Cat" },
	},
	Snowy = {
		{ "SnowballPenguin", "Snowball Penguin" }, { "FrostySeal", "Frosty Seal" },
		{ "ArcticOwl", "Arctic Owl" }, { "GlacierYak", "Glacier Yak" }, { "AuroraReindeer", "Aurora Reindeer" },
	},
	Volcano = {
		{ "EmberGecko", "Ember Gecko" }, { "LavaPup", "Lava Pup" },
		{ "MagmaBoar", "Magma Boar" }, { "CinderPhoenixChick", "Cinder Phoenix Chick" }, { "ObsidianDragonling", "Obsidian Dragonling" },
	},
	Candy = {
		{ "GumdropDuckling", "Gumdrop Duckling" }, { "MarshmallowLamb", "Marshmallow Lamb" },
		{ "CottonCandyAlpaca", "Cotton Candy Alpaca" }, { "SprinkleUnicorn", "Sprinkle Unicorn" }, { "StarlightWhale", "Starlight Whale" },
	},
}

local zonesById: { [string]: Zone } = {}
local tierById: { [string]: Tier } = {}
local variantById: { [string]: Variant } = {}
local critters: { Critter } = {}
local critterById: { [string]: Critter } = {}
local crittersByZoneAndRarity: { [string]: { [string]: Critter } } = {}

local totalWeight = 0
for index, tier in tiers do
	assert(tier.Rank == index and not tierById[tier.Id], "Invalid rarity rank or duplicate tier")
	assert(tier.Weight > 0 and tier.CashMultiplier > 0, "Rarity must have positive weight and cash")
	tierById[tier.Id] = tier
	totalWeight += tier.Weight
end
assert(math.abs(totalWeight - 100) < 1e-9, "Rarity weights must sum to 100")
for _, variant in variants do
	assert(not variantById[variant.Id] and variant.Chance > 0, "Invalid variant: " .. variant.Id)
	variantById[variant.Id] = variant
end

for index, zone in zones do
	assert(not zonesById[zone.Id] and zone.MaxDistance > zone.MinDistance, "Invalid zone: " .. zone.Id)
	if index > 1 then
		assert(zones[index - 1].MaxDistance == zone.MinDistance, "Zones must meet without gaps")
	end
	zonesById[zone.Id] = zone
	local entries = assert(roster[zone.Id], "Missing critters for " .. zone.Id)
	assert(#entries == #tiers, "Need exactly one critter per rarity in " .. zone.Id)
	local byRarity: { [string]: Critter } = {}
	crittersByZoneAndRarity[zone.Id] = byRarity
	for rank, tier in tiers do
		local entry = assert(entries[rank], "Missing " .. tier.Id .. " in " .. zone.Id)
		local id, name = entry[1], entry[2]
		assert(id:match("^[A-Z]%w+$") and #name > 0, "Bad critter ID or name")
		assert(not critterById[id] and not byRarity[tier.Id], "Duplicate critter: " .. id)
		local critter: Critter = {
			Id = id, Name = name, ZoneId = zone.Id, Rarity = tier.Id, Rank = rank,
			CashPerSecond = zone.BaseCashPerSecond * tier.CashMultiplier,
		}
		critterById[id] = critter
		byRarity[tier.Id] = critter
		table.insert(critters, critter)
	end
end
assert(#critters == 30 and #critters == #zones * #tiers, "Expected all 30 critters")
assert(critterById.PuffballSheep.CashPerSecond == 1, "Starter income changed")
assert(critterById.SunnyGoat.CashPerSecond == 50, "Sunny Goat income changed")

local GameConfig = {
	Title = "Lasso Critters!",
	World = {
		MaxPlayers = 6, PlotCount = 6, PlotArcDegrees = 180,
		-- World-text fade distances (studs). Far lanes stay uncluttered.
		WelcomeSignDistance = 160, PlotSignDistance = 70, ZoneSignDistance = 80, GateSignDistance = 230,
		PenCountDistance = 40, NeighborSignDistance = 45,
	},
	Throw = {
		CooldownSeconds = 0.8, MeterCyclesPerSecond = 0.55, PerfectPower = 0.85,
		PerfectDistanceMultiplier = 1.25, NonPerfectBase = 0.35, NonPerfectPowerScale = 0.65,
		MaxThrowSpotDistance = 12, MaxHoldSeconds = 8, PingCompensationFactor = 0.5, MaxPingCompensationSeconds = 0.25,
		BaseDistance = 40, DistancePerArmStrength = 0.01,
	},
	Zones = zones, ZoneById = zonesById,
	Rarity = tiers, RarityById = tierById, RareLuckMinRank = 3,
	Variants = variants, VariantById = variantById,
	Critters = critters, CritterById = critterById, CrittersByZoneAndRarity = crittersByZoneAndRarity,
	StarterCatch = { Id = "PuffballSheep", Variant = "Normal" },
	Visual = { PenViewDistance = 120, DefaultFOV = 70 },
	Ropes = {
		{ Id = "FrayedRope", Name = "Frayed Rope", Cost = 0, DistanceMultiplier = 1, Luck = 0, Color = rgb("C8A27A") },
		{ Id = "SturdyRope", Name = "Sturdy Rope", Cost = 500, DistanceMultiplier = 1.8, Luck = 0.05, Color = rgb("A0704A") },
		{ Id = "RanchRope", Name = "Ranch Rope", Cost = 6000, DistanceMultiplier = 3, Luck = 0.10, Color = rgb("D9534F") },
		{ Id = "SilverLasso", Name = "Silver Lasso", Cost = 75000, DistanceMultiplier = 5, Luck = 0.15, Color = rgb("D6DEE6") },
		{ Id = "GoldenLasso", Name = "Golden Lasso", Cost = 900000, DistanceMultiplier = 8, Luck = 0.25, Color = rgb("FFC93C") },
		{ Id = "CrystalLasso", Name = "Crystal Lasso", Cost = 12000000, DistanceMultiplier = 12, Luck = 0.35, Color = rgb("7FE7FF") },
		{ Id = "RainbowLasso", Name = "Rainbow Lasso", Cost = 200000000, DistanceMultiplier = 18, Luck = 0.50, Color = rgb("FF7AD9") },
	},
	Pen = {
		StartingSlots = 4, BaseMaxSlots = 40, AbsoluteMaxSlots = 46,
		SlotUpgradeAmount = 2, SlotBaseCost = 250, SlotCostGrowth = 1.6,
		MultiplierPerLevel = 0.25, MultiplierMaxLevel = 20, MultiplierBaseCost = 1000, MultiplierCostGrowth = 2.2,
		SellIncomeSeconds = 30, IncomeTickSeconds = 1, OfflineRate = 0.5, OfflineCapSeconds = 7200,
		VisibleModelCap = 24, PendingCatchSeconds = 30,
	},
	Training = {
		RepCooldownSeconds = 0.3, MaxPostDistance = 14,
		Tiers = {
			{ Id = "HayBale", Name = "Hay Bale", Cost = 0, StrengthPerRep = 1 },
			{ Id = "IronBale", Name = "Iron Bale", Cost = 20000, StrengthPerRep = 3 },
			{ Id = "GoldenBale", Name = "Golden Bale", Cost = 2000000, StrengthPerRep = 10 },
			{ Id = "CrystalBale", Name = "Crystal Bale", Cost = 80000000, StrengthPerRep = 30 },
		},
	},
	Rebirth = {
		RequiredZone = "Desert", BaseCost = 1000000, CostGrowth = 3, IncomeBonus = 0.25,
		Reset = { "Cash", "RopeTier", "Pen", "PenSlots", "PenMultiplierLevel", "ZonesUnlocked", "ArmStrength" },
		ResetValues = { Cash = 0, RopeTier = 1, Pen = {}, PenSlots = 4, PenMultiplierLevel = 0, ZonesUnlocked = { Meadow = true }, ArmStrength = 1 },
		Keep = { "Index", "Rebirths", "TrainingTier", "Caught", "Passes", "DailyStreak" },
	},
	Stampede = {
		IntervalSeconds = 1200, StudioIntervalSeconds = 90, WarningSeconds = 30,
		DurationSeconds = 120, MinimumRarityRank = 3, VariantChanceMultiplier = 3, VisualHerdCapPerLane = 12,
	},
	DoubleLasso = { WindowSeconds = 1, BonusCatchCount = 1, FriendLuck = 0.5 },
	Rewards = {
		DailyStreakDays = 7, DailyResetTimeZone = "UTC",
		Daily = {
			{ IncomeSeconds = 60, MinimumCash = 100 }, { IncomeSeconds = 120, MinimumCash = 250 },
			{ IncomeSeconds = 300, MinimumCash = 500 }, { IncomeSeconds = 600, MinimumCash = 1000 },
			{ IncomeSeconds = 900, MinimumCash = 2000 }, { IncomeSeconds = 1200, MinimumCash = 3500 },
			{ IncomeSeconds = 1800, MinimumCash = 6000 },
		},
		Playtime = {
			{ Id = "Gift1", SecondsPlayed = 300, IncomeSeconds = 120, MinimumCash = 150 },
			{ Id = "Gift2", SecondsPlayed = 600, IncomeSeconds = 300, MinimumCash = 400 },
			{ Id = "Gift3", SecondsPlayed = 1200, IncomeSeconds = 600, MinimumCash = 1000 },
			{ Id = "Gift4", SecondsPlayed = 1800, IncomeSeconds = 1200, MinimumCash = 2500 },
		},
	},
	Passes = {
		CashX2 = { Id = 0, Name = "2x Cash", Price = 199, IncomeMultiplier = 2 },
		VIP = { Id = 0, Name = "VIP Rancher", Price = 299, IncomeMultiplier = 1.2, OfflineCapSeconds = 14400 },
		AutoThrow = { Id = 0, Name = "Auto Lasso", Price = 249, IntervalSeconds = 2, Power = 0.7 },
		ExtraPen = { Id = 0, Name = "+6 Pen Slots", Price = 99, ExtraSlots = 6 },
		LongRope = { Id = 0, Name = "Long Rope", Price = 149, DistanceMultiplier = 1.25 },
	},
	Products = {
		CashSmall = { Id = 0, Name = "Pouch of Cash", Price = 49, MinimumCash = 1000, IncomeSeconds = 600 },
		CashMedium = { Id = 0, Name = "Sack of Cash", Price = 149, MinimumCash = 5000, IncomeSeconds = 2700 },
		CashLarge = { Id = 0, Name = "Wagon of Cash", Price = 399, MinimumCash = 25000, IncomeSeconds = 10800 },
		CashBoost15 = { Id = 0, Name = "2x Cash (15 min)", Price = 79, IncomeMultiplier = 2, DurationSeconds = 900 },
		InstantTraining = { Id = 0, Name = "Instant Training", Price = 99, RepCount = 200 },
	},
	-- Not included at launch. These dormant values document the original post-launch idea.
	PostLaunchRewardedVideo = {
		Enabled = false, MinimumMonthlyVisitors = 2000, MinimumCreatorAge = 13, Requires2FA = true,
		IncomeMultiplier = 2, DurationSeconds = 600, MaxPerDay = 3,
	},
	Data = {
		StoreName = "LassoCritters_PlayerData_v1", KeyPrefix = "player_", SchemaVersion = 1,
		GrantHistoryLimit = 100, LockTimeoutSeconds = 300, LoadAttempts = 6,
		RetryStepSeconds = 2, AutosaveIntervalSeconds = 90, ShutdownTimeoutSeconds = 25,
		Defaults = {
			Version = 1, Cash = 0, TotalCashEarned = 0, ArmStrength = 1, TrainingTier = 1, RopeTier = 1,
			PenSlots = 4, PenMultiplierLevel = 0, Pen = {}, Index = {}, ZonesUnlocked = { Meadow = true },
			Rebirths = 0, Caught = 0, LastOnline = 0, DailyStreak = 0, LastDailyDay = "",
			TutorialDone = false, Boosts = { CashX2Until = 0 }, GrantedPurchases = {},
			-- Accessibility choices persist across sessions (Phase 06).
			Settings = { Reduced = false, Vibration = true, Audio = true },
		},
	},
	UI = {
		CoreLoopMinSeconds = 30, CoreLoopMaxSeconds = 60,
		IndexCardsPerVariant = 30, DailyCardCount = 7, TutorialSteps = 4,
	},
}

-- CashPerSecond on the critter already includes rarity. Apply the variant only once.
function GameConfig.GetCashPerSecond(critterId: string, variantId: string?): number
	local critter = assert(critterById[critterId], "Unknown critter: " .. critterId)
	local id = variantId or GameConfig.StarterCatch.Variant
	local variant = assert(variantById[id], "Unknown variant: " .. id)
	return critter.CashPerSecond * variant.CashMultiplier
end

function GameConfig.PenSlotUpgradeCost(upgradesBought: number): number
	return math.floor(GameConfig.Pen.SlotBaseCost * GameConfig.Pen.SlotCostGrowth ^ upgradesBought)
end

function GameConfig.PenMultiplierUpgradeCost(currentLevel: number): number
	return math.floor(GameConfig.Pen.MultiplierBaseCost * GameConfig.Pen.MultiplierCostGrowth ^ currentLevel)
end

function GameConfig.RebirthCost(rebirths: number): number
	return math.floor(GameConfig.Rebirth.BaseCost * GameConfig.Rebirth.CostGrowth ^ rebirths)
end

assert(GameConfig.Pen.BaseMaxSlots + GameConfig.Passes.ExtraPen.ExtraSlots == GameConfig.Pen.AbsoluteMaxSlots, "Pen slot limits disagree")
assert(#GameConfig.Rewards.Daily == GameConfig.Rewards.DailyStreakDays, "Daily reward table length must match streak days")
assert(GameConfig.Data.Defaults.PenSlots == GameConfig.Pen.StartingSlots, "Default pen slots must match StartingSlots")
assert(GameConfig.Data.Defaults.Version == GameConfig.Data.SchemaVersion, "Default data version must match SchemaVersion")

-- These tables are read-only on both sides. Phase 01 copies Defaults for each player.
local function freezeTree(value: any)
	if type(value) ~= "table" or table.isfrozen(value) then
		return
	end
	for _, child in value do
		freezeTree(child)
	end
	table.freeze(value)
end

freezeTree(GameConfig)
return GameConfig
