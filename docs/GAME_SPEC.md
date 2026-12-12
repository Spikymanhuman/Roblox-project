# GAME_SPEC: Lasso Critters!
The full design with exact numbers. **Astra:** put every number here into one ModuleScript, ReplicatedStorage.Shared.GameConfig. Never hard-code balance numbers anywhere else. If a number changes, update this file too.

---

## 1. One-line pitch
Swing your lasso, stop the meter at the perfect moment, and rope cute critters from wild lands. The farther you throw, the rarer the critter. Your ranch pen earns cash, so you can upgrade your rope, train your arm, unlock new lands, and rebirth. Every 20 minutes a **STAMPEDE** of rare critters charges through the server.

## 2. Core loop (30–60 seconds)
1. **Throw:** hold the THROW button (or E / gamepad R2). A needle sweeps across the meter. Release it near the glowing centre.
2. **Distance:** the server calculates distance from power, rope, Arm Strength, and passes.
3. **Zone:** distance bands decide the zone. A throw can't pass the furthest zone you've unlocked; it stops at that zone's edge.
4. **Catch:** the server rolls rarity, then variant, from that zone's critters.
5. **Pen:** the critter walks into your pen and earns cash per second. If the pen is full, you choose to sell it or upgrade the pen.
6. **Spend:** buy ropes, pen slots, the pen multiplier, zone gates, and training tiers.
7. **Train:** reps at the training post raise Arm Strength.
8. **Rebirth:** reset most progress for permanent income.

## 3. Throwing
| Setting | Value |
|---|---|
| Cooldown between throws | 0.8 s |
| Meter speed | 0.55 cycles per second (left → right → left) |
| Needle position p | ping-pong 0→1→0: p = 1 − abs(2·frac(t·0.55) − 1) |
| Power from position | power = 1 − abs(2p − 1) (highest at the centre) |
| PERFECT band | power ≥ 0.85 (the centre 15% of the bar: p from 0.425 to 0.575) |
| Perfect distance multiplier | 1.25 |
| Non-perfect multiplier | 0.35 + 0.65 × power |
| Max hold time | 8 s (the throw is cancelled after this) |
| Ping compensation | the server subtracts min(GetNetworkPing() × 0.5, 0.25 s) |
| Base distance | 40 studs |
| Arm Strength bonus | +1% distance per point |

**Distance formula:** distance = 40 × (1 + ArmStrength × 0.01) × rope.DistanceMultiplier × powerMultiplier × (1.25 if the player owns the Long Rope pass).

**Anti-cheat rule:** the client never sends power or distance. The server records when the meter starts (workspace:GetServerTimeNow()) and calculates power from its own clock at release, minus the ping compensation. The client draws the same needle from the same start time, so what the owner sees matches what the server decides.

## 4. Zones (distance in studs from the player's ThrowSpot)
| # | Id | Name | Min–Max distance | Unlock cost | Base cash/s | Colour | In MVP |
|---|---|---|---|---|---|---|---|
| 1 | Meadow | Sunny Meadow | 0–90 | free | 1 | #7ED957 | yes |
| 2 | Forest | Whisper Forest | 90–180 | 2,500 | 12 | #2FA36B | yes |
| 3 | Desert | Dusty Dunes | 180–300 | 40,000 | 150 | #F2C14E | yes |
| 4 | Snowy | Snowy Peaks | 300–450 | 600,000 | 2,000 | #BDE6FF | update |
| 5 | Volcano | Volcano Ridge | 450–650 | 9,000,000 | 28,000 | #FF6B3D | update |
| 6 | Candy | Candy Clouds | 650–1,000 | 150,000,000 | 400,000 | #FF9BD2 | update |

## 5. Rarity and variants
| Tier | Rank | Weight (%) | Cash multiplier | Colour |
|---|---|---|---|---|
| Common | 1 | 62 | ×1 | #B8C2CC |
| Uncommon | 2 | 25 | ×2.5 | #5BD45B |
| Rare | 3 | 10 | ×6 | #3FA9F5 |
| Epic | 4 | 2.7 | ×15 | #B05CFF |
| Legendary | 5 | 0.3 | ×50 | #FFC93C |

- **Rope Luck:** the weights of Rare, Epic, and Legendary are multiplied by (1 + Luck). Luck is **free** and comes only from ropes, never from Robux.
- **Variants**, rolled after the critter and checked in this order:

| Variant | Chance | Cash multiplier | Visual |
|---|---|---|---|
| Rainbow | 0.2% | ×10 | animated rainbow UIGradient/Highlight, sparkle trail |
| Golden | 1.0% | ×5 | gold metal material, glints |
| Giant | 4.0% | ×3 | model scale ×1.8 |
| Normal | the rest | ×1 | n/a |

**Critter cash per second = zone base cash × rarity multiplier × variant multiplier.**

## 6. Critters (5 per zone, one of each rarity: 30 in total)
| Zone | Common | Uncommon | Rare | Epic | Legendary |
|---|---|---|---|---|---|
| Meadow | Puffball Sheep | Button Chick | Hoppy Bunny | Clover Calf | Sunny Goat |
| Forest | Acorn Squirrel | Mossy Frog | Berry Bear Cub | Twilight Fox | Elder Stag |
| Desert | Dune Lizard | Cactus Tortoise | Sandy Fennec | Mirage Camel | Sunstone Cat |
| Snowy | Snowball Penguin | Frosty Seal | Arctic Owl | Glacier Yak | Aurora Reindeer |
| Volcano | Ember Gecko | Lava Pup | Magma Boar | Cinder Phoenix Chick | Obsidian Dragonling |
| Candy | Gumdrop Duckling | Marshmallow Lamb | Cotton Candy Alpaca | Sprinkle Unicorn | Starlight Whale |

Ids are PascalCase names without spaces (for example PuffballSheep and BerryCub). **The very first throw a player ever makes always catches a Normal Puffball Sheep,** so the tutorial gets a guaranteed win.

Example cash/s: Puffball Sheep 1, Clover Calf 15, Sunny Goat 50, Twilight Fox 180, Sunstone Cat 7,500, and a Golden Sunstone Cat 37,500.

## 7. Ropes (bought in order)
| Tier | Name | Cost | Distance × | Luck | Colour | Perfect throw at Arm 0 reaches |
|---|---|---|---|---|---|---|
| 1 | Frayed Rope | free | 1.0 | 0 | #C8A27A | 50 studs (Meadow) |
| 2 | Sturdy Rope | 500 | 1.8 | 0.05 | #A0704A | 90 (Forest edge) |
| 3 | Ranch Rope | 6,000 | 3.0 | 0.10 | #D9534F | 150 (Forest) |
| 4 | Silver Lasso | 75,000 | 5.0 | 0.15 | #D6DEE6 | 250 (Desert) |
| 5 | Golden Lasso | 900,000 | 8.0 | 0.25 | #FFC93C | 400 (Snowy) |
| 6 | Crystal Lasso | 12,000,000 | 12.0 | 0.35 | #7FE7FF | 600 (Volcano) |
| 7 | Rainbow Lasso | 200,000,000 | 18.0 | 0.50 | #FF7AD9 | 900 (Candy) |

## 8. Pen
| Setting | Value |
|---|---|
| Starting slots | 4 |
| Max slots | 40 (plus 6 with the +6 Pen Slots pass) |
| Slot upgrade | +2 slots; cost = floor(250 × 1.6^n), where n = upgrades bought so far |
| Pen multiplier | +25% per level, max 20; cost = floor(1,000 × 2.2^level) |
| Sell a critter | pays 30 s of its income |
| Income tick | every 1 s, on the server |
| Offline income | 50% rate, capped at 2 h (4 h with VIP) |
| Visible models per pen | max 24 (extra critters still earn; show a "+N" sign) |

**Income per second** = sum(critter cash/s × variant ×) × (1 + 0.25 × PenMultiplierLevel) × (1 + 0.25 × Rebirths) × (2 with the 2x Cash pass) × (1.2 with VIP) × (2 while a Cash Boost is active).

## 9. Training post
- Rep cooldown is 0.3 s, and the player must be within 14 studs of their post.

| Tier | Name | Cost | Strength per rep |
|---|---|---|---|
| 1 | Hay Bale | free | +1 |
| 2 | Iron Bale | 20,000 | +3 |
| 3 | Golden Bale | 2,000,000 | +10 |
| 4 | Crystal Bale | 80,000,000 | +30 |

## 10. Rebirth
- Requires the Desert zone to be unlocked. Cost = floor(1,000,000 × 3^Rebirths).
- **Reward:** +25% permanent income per rebirth (additive).
- **Resets:** Cash, RopeTier→1, Pen critters, PenSlots→4, PenMultiplierLevel→0, ZonesUnlocked→Meadow only, ArmStrength→1.
- **Keeps:** Index, Rebirths, TrainingTier, Caught, passes, and daily streak.
- Always show a confirm dialog that lists exactly what resets.

## 11. Stampede event (free, server-wide)
| Setting | Value |
|---|---|
| Interval | every 1,200 s (20 min); 90 s in Studio for testing |
| Warning | 30 s countdown banner for everyone |
| Duration | 120 s |
| Effect | every throw catches **Rare or better** (min rank 3) and variant chances are ×3 |
| Visual herd | up to 12 stampede critters running along each player's field/lane at once (visual only; catches are still rolled on the server) |
| Zone used | the zone the throw lands in (as normal) |

## 12. Co-op "Double Lasso"
- If **two different players** land **PERFECT** throws within **1.0 s** of each other, **both get a bonus catch** (an extra free roll in their own landing zones).
- If the two players are Roblox friends (Player:IsFriendsWith, wrapped in pcall), the bonus roll gets **+0.5 free luck**.
- Each throw can only pair once. Show a "DOUBLE LASSO!" banner to both players.

## 13. Rewards
- **Daily streak**, days 1–7, then it repeats. Reward = max(MinimumCash, income × IncomeSeconds).

| Day | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|
| Income seconds | 60 | 120 | 300 | 600 | 900 | 1,200 | 1,800 |
| Minimum cash | 100 | 250 | 500 | 1,000 | 2,000 | 3,500 | 6,000 |

Claimable once per UTC day. Missing a day resets the streak to day 1.

- **Playtime gifts** (count time in the current session):

| Gift | Minutes played | Income seconds | Minimum cash |
|---|---|---|---|
| Gift1 | 5 | 120 | 150 |
| Gift2 | 10 | 300 | 400 |
| Gift3 | 20 | 600 | 1,000 |
| Gift4 | 30 | 1,200 | 2,500 |

## 14. Monetization (fair; **no paid random items, no paid luck**)
**Game passes** (IDs stay 0 until the owner creates them in Creator Hub):
| Key | Name | Price (R$) | Effect |
|---|---|---|---|
| CashX2 | 2x Cash | 199 | ×2 pen income forever |
| VIP | VIP Rancher | 299 | +20% income, VIP chat/overhead tag, gold rope trail, 4 h offline cap |
| AutoThrow | Auto Lasso | 249 | auto-throws every 2.0 s at power 0.7 while standing on your ThrowSpot (toggle) |
| ExtraPen | +6 Pen Slots | 99 | +6 slots forever |
| LongRope | Long Rope | 149 | +25% throw distance forever |

**Developer products:**
| Key | Name | Price (R$) | Effect |
|---|---|---|---|
| CashSmall | Pouch of Cash | 49 | max(1,000, income × 600 s) |
| CashMedium | Sack of Cash | 149 | max(5,000, income × 2,700 s) |
| CashLarge | Wagon of Cash | 399 | max(25,000, income × 10,800 s) |
| CashBoost15 | 2x Cash (15 min) | 79 | ×2 income for 900 s (stacks by adding time) |
| InstantTraining | Instant Training | 99 | +200 reps at your current training tier |

**Later (only after 2,000+ monthly visitors, creator 13+ with 2FA):** a Rewarded Video "Watch for 2x cash, 10 min," max 3 per day.
**Never:** paid eggs, paid spins, paid luck potions, or "server luck" products. If one is ever added, follow Roblox's paid random items policy (full odds shown before purchase, with a "Details" button).

## 15. Saved data (one record per player, versioned)
Fields: Version, Cash, TotalCashEarned, ArmStrength, TrainingTier, RopeTier, PenSlots, PenMultiplierLevel, Pen (array of {Id, Variant}), Index (set of "CritterId_Variant"), ZonesUnlocked (set), Rebirths, Caught, LastOnline, DailyStreak, LastDailyDay, TutorialDone, Boosts {CashX2Until}, GrantedPurchases (array of the last 100 receipt PurchaseIds).

## 16. UI screens
1. **HUD:** cash pill with a count-up (top-left), income "+$X/s" under it, critter count "12/16" pill (top-right), side buttons Shop / Index / Rewards / Rebirth (left, stacked), big round THROW button (bottom-right), Auto Lasso toggle (if owned).
2. **Throw meter:** a wide bar above the THROW button with a gradient, a glowing centre sweet spot, and a needle.
3. **Catch reveal banner:** critter name, rarity ribbon in rarity colour, variant tag, "+$X/s," and a NEW! badge for first-time Index entries.
4. **Shop:** tabs Ropes / Pen / Training / Zones / Robux. Each card shows icon, name, effect, and price, with Buy/Owned/Locked states.
5. **Critter Index:** a grid of 30 cards per variant page; silhouettes until caught; completion % per zone.
6. **Rewards:** a daily streak row of 7 cards plus playtime gift timers.
7. **Rebirth:** confirm dialog with cost, reward, and a reset list.
8. **Pen full popup:** Sell (show value) / Upgrade Pen / Cancel.
9. **Stampede:** countdown banner, active timer, end summary.
10. **Toasts:** small notifications at top-centre.
11. **Welcome back:** an offline-earnings popup.
12. **Tutorial:** arrows plus 1-line hints. Steps: throw → see critter → open shop → buy Sturdy Rope.
13. **Settings:** music/SFX volume and reduced camera shake.

## 17. Server and world size
6 players per server. Six plots in a half-ring; each plot faces its own field lane outward so throws never overlap.
