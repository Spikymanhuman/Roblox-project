-- Runs inside the offline harness. The modules below come from the Rojo-built place.
local function near(actual, expected)
	assert(math.abs(actual - expected) < 1e-8, ("%s should be %s"):format(actual, expected))
end

assert(#GameConfig.Critters == 30)
assert(#GameConfig.Zones == 6)
assert(#GameConfig.Ropes == 7)
assert(#GameConfig.Training.Tiers == 4)
assert(GameConfig.World.MaxPlayers == 6)
assert(table.isfrozen(GameConfig.CrittersByZoneAndRarity.Meadow.Legendary))
for _, zone in GameConfig.Zones do
	for _, tier in GameConfig.Rarity do
		local critter = GameConfig.CrittersByZoneAndRarity[zone.Id][tier.Id]
		assert(critter == GameConfig.CritterById[critter.Id] and critter.Rank == tier.Rank)
		near(critter.CashPerSecond, zone.BaseCashPerSecond * tier.CashMultiplier)
	end
end
assert(GameConfig.GetCashPerSecond("PuffballSheep") == 1)
assert(GameConfig.GetCashPerSecond("CloverCalf") == 15)
assert(GameConfig.GetCashPerSecond("SunnyGoat") == 50)
assert(GameConfig.GetCashPerSecond("TwilightFox") == 180)
assert(GameConfig.GetCashPerSecond("SunstoneCat") == 7500)
assert(GameConfig.GetCashPerSecond("SunstoneCat", "Golden") == 37500)
assert(not pcall(GameConfig.GetCashPerSecond, "MadeUp"))
assert(GameConfig.PenSlotUpgradeCost(0) == 250)
assert(GameConfig.PenSlotUpgradeCost(3) == 1024)
assert(GameConfig.PenMultiplierUpgradeCost(2) == 4840)
assert(GameConfig.RebirthCost(2) == 9000000)
assert(GameConfig.Rewards.Playtime[4].SecondsPlayed == 1800)
assert(GameConfig.Products.CashLarge.IncomeSeconds == 10800)
assert(GameConfig.PostLaunchRewardedVideo.Enabled == false)
print("PASS catalog, rank/zone lookups, immutable settings, and economy examples")

local cycle = 1 / GameConfig.Throw.MeterCyclesPerSecond
near(Meter.PositionAt(-1), 0)
near(Meter.PositionAt(0), 0)
near(Meter.PositionAt(cycle / 4), 0.5)
near(Meter.PositionAt(cycle / 2), 1)
near(Meter.PositionAt(cycle * 3 / 4), 0.5)
near(Meter.PositionAt(cycle), 0)
near(Meter.PowerAt(cycle / 4), 1)
near(Meter.PowerAt(cycle / 2), 0)
local left, right = Meter.SweetSpotBounds()
near(left, 0.425)
near(right, 0.575)
assert(Meter.IsPerfect(Meter.PowerFromPosition(left)))
assert(Meter.IsPerfect(Meter.PowerFromPosition(right)))
assert(not Meter.IsPerfect(Meter.PowerFromPosition(left - 0.001)))
assert(not Meter.IsPerfect(Meter.PowerFromPosition(right + 0.001)))
near(Meter.Multiplier(1), 1.25)
near(Meter.Multiplier(0.85), 1.25)
near(Meter.Multiplier(0.5), 0.675)
near(Meter.Multiplier(0), 0.35)
assert(not pcall(Meter.PositionAt, math.huge))
assert(not pcall(Meter.PowerFromPosition, 0/0))
print("PASS meter period, both sweet-spot edges, distance multipliers, and invalid inputs")

local rng = { sample = 0 }
function rng:NextNumber()
	return self.sample
end
local function rollCounts(roll)
	local counts = {}
	for i = 0, 9999 do
		rng.sample = (i + 0.5) / 10000
		local id = roll(rng).Id
		counts[id] = (counts[id] or 0) + 1
	end
	return counts
end
local base = rollCounts(Rarity.RollTier)
assert(base.Common == 6200 and base.Uncommon == 2500 and base.Rare == 1000 and base.Epic == 270 and base.Legendary == 30)
local boosted = rollCounts(function(r)
	return Rarity.RollTier(r, 0.50)
end)
assert(boosted.Common < base.Common and boosted.Uncommon < base.Uncommon)
assert(boosted.Rare > base.Rare and boosted.Epic > base.Epic and boosted.Legendary > base.Legendary)
for i = 0, 999 do
	rng.sample = i / 1000
	assert(Rarity.RollTier(rng, 0.5, 3).Rank >= 3)
	assert(Rarity.RollTier(rng, 0, 5).Id == "Legendary")
end
local variants = rollCounts(Rarity.RollVariant)
assert(variants.Rainbow == 20 and variants.Golden == 100 and variants.Giant == 400 and variants.Normal == 9480)
local stampede = rollCounts(function(r)
	return Rarity.RollVariant(r, 3)
end)
assert(stampede.Rainbow == 60 and stampede.Golden == 300 and stampede.Giant == 1200 and stampede.Normal == 8440)
assert(not pcall(Rarity.RollTier, rng, -1))
assert(not pcall(Rarity.RollVariant, rng, math.huge))
print("PASS rarity weights, free luck, Stampede floor, and exact variant buckets")

assert(Format.Compact(1230000) == "1.23M")
assert(Format.Compact(999999) == "1M")
assert(Format.Cash(-1250) == "-$1.25K")
assert(Format.Income(2.5) == "+$2.5/s")
assert(Format.Time(9) == "0:09")
assert(Format.Time(93) == "1:33")
assert(Format.Time(3661) == "1:01:01")
assert(Format.Compact(math.huge) == "—")
print("PASS cash, income, timer, and boundary formatting")

local events = {}
local demo = { Name = "Demo" }
function demo:GetFullName()
	return self.Name
end
function demo:FindFirstChild(name)
	if name == "Missing" then
		return nil
	end
	return {
		Name = name,
		IsA = function(_, class)
			return class == "ModuleScript"
		end,
		Load = function()
			table.insert(events, "require:" .. name)
			return {
				Init = function(all)
					assert(all.A and all.B)
					table.insert(events, "init:" .. name)
				end,
				Start = function()
					table.insert(events, "start:" .. name)
				end,
			}
		end,
	}
end
Bootstrap.Run(demo, {"A", "B"})
assert(table.concat(events, ",") == "require:A,require:B,init:A,init:B,start:A,start:B")
assert(not pcall(Bootstrap.Run, demo, {"Missing"}))
assert(not pcall(Bootstrap.Run, demo, {"A", "A"}))
print("PASS two-pass module startup ordering")
