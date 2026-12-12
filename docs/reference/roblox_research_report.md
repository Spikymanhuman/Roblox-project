# Roblox Research Report: What Should the Owner Build to Get the Most Players and Robux?
*Researched Dec 12, 2026 (America/Chicago). Built for a solo developer working with GPT Astra.*

> **How to read this:** Every number has a source, listed at the bottom. Roblox does **not** publish what individual games earn, so **any per-game revenue figure is an estimate made by an outside tracker** and is labeled as one. My scores in Section 7 are judgment calls based on the data, not measurements.

---

## TL;DR

- **Winner: "Lasso Critters!"** You throw a lasso with a timing meter, catch critters from zones that get rarer the farther out they are, keep them in a ranch pen that earns cash, then upgrade, train, unlock new zones, and rebirth. On top of that loop it adds **server-wide Stampede events** and a **co-op Double Lasso bonus**. It builds on Critter Ranch (Critter Ranch becomes its idle layer) and adds the "throw / catch animals" loop behind three of today's biggest risers: **Throw Food For Animals**, **Snipe For Animals**, and **Throw An Egg Into Space**.
- **Runners-up:** (2) a Steal-a-X base-raid game, (3) a simple tower defense game, (4) Critter Ranch as a pure idle game.
- **Why:** Simulation is the biggest genre and the biggest share of top earners. The current hits share a recipe: a short "[Verb] a [Thing]" title, base income, a stat to train, and collectibles. The throw/catch version of that recipe is less crowded than Steal-a-X clones, much easier to build than survival or tower defense games, and makes fun clips for short videos.
- **Reality check:** The **median** creator in DevEx earned about **$1,500** in a year. Most new hits keep about **8%** of their peak players after 30 days. Plan for a long game: launch fast, update every week, and keep improving retention.

---

## 1. The market right now (December 2026)

### 1.1 Platform size
- In 2025 Roblox had **$4.89B revenue**, **$6.79B bookings** (what players spent), and paid creators **$1.50B through DevEx** (up 63%). Average daily users grew from **97.8M (Q1)** to **151.5M (Q3)**. The jump came during the summer of Grow a Garden, Steal a Brainrot, and 99 Nights. *[Rolearn annual review, from Roblox filings]*
- On an average day in 2025, only about **1.8M** of 127M daily users paid anything, and average daily bookings per daily user were about **$0.15**. *[Rolearn, citing Roblox 10-K]* **So the few players who spend matter enormously.**
- Q3 2026: revenue was **$1.6B (+16%)**, but bookings fell **12%**, daily users fell **9%**, and monthly payers dropped to **30.3M** because 2025 was such an unusually huge year. Roblox says users **over 18 in the US spend 50%+ more** than under-18s, and that it is tuning discovery "cohort-by-cohort." *[GamesIndustry.biz, Q3 2026]*
- From the RDC 2026 figures, covering the 12 months to June 30, 2026: creators earned **about $1.7B**. The **top 10 creators averaged $65.7M**, the top 100 averaged **$10.8M**, and the top 1,000 averaged **$1.4M**. But the **median** across more than 42,000 DevEx creators was about **$1,500**. *[Dexerto; TweakTown]*
- In **August 2026, 28% of the top 100 games by hours played had launched in the previous 90 days**, so new games really can break in. *[TweakTown, RDC 2026]*

### 1.2 Genres by players (Statroblox live data, Dec 12, 2026; 56,452 games tracked)
| Genre | Playing now | Share | Games | Players per game | Week-over-week |
|---|---|---|---|---|---|
| Simulation | 5.3M | 36.9% | 26,525 | 200 | +1.2% |
| Survival | 2.0M | 13.7% | 5,073 | 390 | -1.8% |
| Roleplay & Avatar Sim | 1.4M | 10.0% | 2,317 | 620 | +14.7% |
| RPG | 1.3M | 8.9% | 1,041 | 1,231 | **+90.5%** |
| Action | 1.1M | 7.8% | 3,525 | 319 | +7.4% |
| Obby & Platformer | 583K | 4.1% | 5,579 | 105 | -4.0% |
| Strategy (incl. Tower Defense) | 458K | 3.2% | 1,091 | 420 | -3.9% |

- **Subgenres with the most players per game:** Turn-based RPG (5,605), Pet Care (3,839), Life RP (1,169), Action RPG (953), Tower Defense (675). *[Statroblox]*
- RPG's big jump comes mostly from **one new game**: Anime Pixel Legends had about 549K players on Statroblox and about 763K on Rolimons, and it is only about 1 month old. In RPG the **top game holds 43% of the genre's players** and the top 5 hold 82%, so the genre is "owned" by a few games. *[Statroblox; Rolimons]*
- Statroblox's risk index for new games (higher = harder) puts **Action (27)** and **Roleplay (31)** as the easiest genres and **Simulation (49)** and **Obby (50)** in the middle. Simulation has **3,015 competing games** but also **1,195 players per game outside its top 5**. *[Statroblox genres page]*

### 1.3 Top Simulation games right now (Statroblox, Dec 12, 2026)
| # | Game | Playing | Note |
|---|---|---|---|
| 1 | Steal An Egg | 829K | Created Jul 25, 2026 |
| 2 | Snipe For Animals | 235K | +44.6% in 24h |
| 3 | Fisch | 106K | |
| 5 | Steal a Brainrot | 82K | 74.8B visits, down from a 25.4M peak |
| 7 | Throw An Egg Into Space | 80K | 95% likes |
| 10 | Throw Food For Animals | 56K | Created Sep 18, 2026 |
| 14 | Chop a Tree and Grow an Egg | 42K | 97% likes |
| 15 | Build a Bakery | 40K | **98% likes** |
| 27 | Grow a Garden | 24K | 36.1B visits, down from a 22.3M peak |

**Pattern:** Most of today's top simulators have a **simple action-verb title** ("Steal / Throw / Snipe / Chop / Build / Grow / Clean / Flood a ___"), a **personal base that earns money over time**, **collectible creatures**, and often a **stat you train** (a treadmill or pull-up bar). Clones spread quickly: Steal a Balut (+123% in 24h), Melt & Steal an Egg, Steal an Anime Pack, and Steal with Spider Arms are all in the top 35. *[Statroblox; SpawnScope]*

### 1.4 Fastest growers this week (SpawnScope, Dec 12, 2026; 7-day change)
Burn Every Pixel (+734%, 13.5K), Bubble Gum Simulator INFINITY (+199%, 29K), +1 DMG FPS (+192%), Ragdoll Streets (+149%), Merge a Nuke! (+82%), Ragdoll Restaurant (+349% in 24h). Roblox's own New & Trending chart is led by **Road to Area 51, Build an AI, and DONT SLIP**. *[SpawnScope; BloxRant]* Big themes: **ragdoll physics, merge games, "+1 per action" games, and verb-titled simulators.**

---

## 2. Breakout case studies

| Game | Launched | Team | How it grew | Core loop | Money model |
|---|---|---|---|---|---|
| **Grow a Garden** | Mar 26, 2025 | Made by a **16-year-old** (BMWLux); the **first version took 3 days**. Jandel's Splitting Point Studios bought in at about **1,000 players online** in April 2025, and DoBig Studios later took a minority share | 5M players online at once (May 18) → 11.7M (May 31) → 16M+ (June) → 21.3M (June 21) → **22.3M (Aug 23)**. Every big jump came on an **update day** | Buy seeds → plant → crops grow even offline → harvest and sell → buy rarer seeds. **Rotating seed stock and weekly limited items** bring players back | Robux to skip waiting, perks, steal crops; pets from loot-box-style eggs. **Estimates:** Calcalist reported **$12M in May 2025**. Profitable.app's model puts lifetime earnings around **$287.7M** and the **last 30 days at $316K**, with players online now around **14K–32K** |
| **Steal a Brainrot** | May 16, 2025 | SpyderSammy, owned by DoBig Studios | 5M players online in July → **20M in August** (passing Fortnite's 15.3M record) → 24M (Sept 13 event) → **25.4M (Oct)**. "Admin abuse" live events and a staged "admin war" with Grow a Garden on Aug 23 helped push the **whole platform to a 47.4M record**. Clips of kids upset about losing Brainrots spread on social media | Buy Brainrots from a conveyor belt → they earn passive income → **steal from other players / defend your base with a shield** → rebirth | Robux for traps and gear, plus events. **Estimate:** about $2.7M in the last 30 days (Profitable.app via Grey Journal), with about 82K players online now |
| **99 Nights in the Forest** | June 2025 | **3 core devs** (design/art, programming, building) plus an artist and an animator. It started as a **one-week game jam** and took **3 months** to build | Peak of **14M players online**. Its own mascot (a deer that stands on two legs) became the face of the game | Survive with friends; the idea mixes the "survive # days" trend with **Dead Rails** and a cozy forest theme | Not covered in sources I could open |
| **Dead Rails** | Jan 1, 2025 | RCM Games | **6.7B visits**, 6.2M favorites, still about 30K players online in Dec 2026 | 16-player train run through a zombie desert in 1899 | (The GameAnalytics breakdown wouldn't load for me: 403) |
| **Steal An Egg** | Jul 25, 2026 | "Collect Rare Pets" group; nothing else public | Flagged as a breakout Aug 21. **Averaged 1.8M players online in September 2026**, and still held **44%** of that in November (most hits keep far less). Was **briefly removed** at #1, around the time Roblox banned "reward-driven media feeds" (a treadmill that played videos for rewards) for Kids/Select accounts | Steal eggs → hatch at your base → pets earn money → train Speed on a treadmill → raid again | **2 passes (R$299–467) plus about 124–127 developer products.** **Estimate:** about **$3.5M/month** (BloxFast, from its Top Earning chart rank) |
| **Throw Food For Animals** | Sep 18, 2026 | "Goofy Chupacabra" group | #1 on Top Trending by mid-November, about **239K–270K players online** within 2 months, **5-player servers** | Throw food (stop a 0–20 meter) → an animal takes it → collect it → it earns cash at your base → buy better food → train Throw Power on a pull-up bar → reach farther, rarer areas | **2 passes (R$99–149), 49 developer products**; the main loop uses free in-game cash. **Estimate:** about **$1M/month** (BloxFast) |
| **DONT SPLASH** | Oct 17, 2026 | Bacon Theory | Breakout in 6 days; about 65K average players online in October | A horror obby where a blind monster hunts you by sound; short, very shareable sessions | 13 passes from R$30–150, 61 products |

**Lessons:**
1. **The first version can be tiny.** Grow a Garden's first version took 3 days, and 99 Nights took 3 months. Polish comes after players show up.
2. **Growth comes in steps, and each step is an update or live event.** Weekly updates and scheduled events ("admin abuse," seasonal events) drove the record spikes.
3. **Most hits fade fast.** Of games created since Apr 15, 2026, **2,940** reached 2,000 players online on average, **714** reached 10,000, and **13** reached 100,000. Hits at 10K+ were at a median of **34% / 8% / 3%** of their peak at 14 / 30 / 60 days later. *[Rolearn]*
4. **AI-built games can make it.** In Q3 2026, Break and Steal an Egg and Huss Valley were built "almost entirely with AI" and both reached the **top 20 by players online**. More than **80% of the top 100 games** used AI tools. *[Roblox Q3 2026 shareholder letter via PC Gamer]* The catch is that it's now easier for everyone to make games: **70,000+ games** were published with Roblox's Build tool alone in about 5 months.

---

## 3. How the money works

| Source | How it works | Facts |
|---|---|---|
| **Developer Products** (buy again and again) | Cash packs, boosts, skips | Top-50 earners list a **median of 98 products vs 23** for other chart games, with about the same number of passes (6.5 vs 5). *[BloxFast, 2,905 games, Nov 9, 2026]* Steal An Egg sells about 125. |
| **Game Passes** (buy once) | 2x, VIP, auto features | The most common prices are **99 and 199**, and **66%** of pass prices end in 9. **52%** of games that sell passes sell a 2x pass, and 46% sell a VIP pass. The typical number of passes is **6**. The typical range runs from **79 to 499 Robux**. *[BloxFast]* |
| **Creator Rewards** (replaced Premium Payouts in July 2025) | Roblox pays automatically when "Active Spenders" (people who spent $9.99+) spend **10+ minutes** in your game. You get credit if you're one of the **first three games** they play that day. Payouts are held for 60 days | *[Roblox DevForum]* |
| **Rewarded Video Ads** | The player chooses to watch an ad for an in-game reward | Requires **2,000+ unique monthly visitors**, a creator who is **13+ with 2FA**, a public game with no free-form user creation, and an updated maturity questionnaire. *[Roblox DevForum, Nov 2025]* |
| **Paid Access / Subscriptions** | Pay to enter / pay monthly | Only **2.5%** of chart games are paid access (median price 80 Robux). *[BloxFast]* Not a good idea for a first game. |
| **DevEx** | Turn Earned Robux into money | **$0.0038 per Robux** standard, **$0.0054** for some purchases by verified US adults 18+ (the game must be R15-only). You need 30,000 Earned Robux, to be 13+, and a tax form. *[BrickByteLab]* |

**What earnings look like by players online (BloxFast model estimate, Simulator, "likely" value per month):** 100 average players online ≈ **$364**, 1,000 ≈ **$4,588**, 10,000 ≈ **$57,760**. Two games with the same player count can earn **10x apart**. RPG, Strategy, Shooter, and Action games earn about **2.63x** the base rate, Simulation earns the base rate, and Obby/Survival earn about 0.92x. *[BloxFast]*

**Other money-related facts:**
- **98 of the top 100 earners are published under a group**, and **98 of 100 updated within the last week**. *[BloxFast]*
- **34 of the top 100 earners are less than a year old.** *[BloxFast]*
- Simulators are **33.5% of chart games but 38.2% of the Top Earning chart.** *[BloxFast]*

**What actually gets players to pay:** a cheap first purchase (99 Robux), 2x/VIP passes, lots of small developer products for impatient players, server-wide events, and limited-time items. Monetization also feeds the algorithm, because "spend days per user" and "Robux spent per user" are recommendation signals. *[Roblox Discovery docs]*

**Rules you can't skip (paid random items):** If players can pay Robux, **or in-game currency bought with Robux**, for anything random (eggs, spins, chests), **luck boosts, or pity systems**, you **must show every possible outcome and its exact odds** before purchase. Showing only an (i) icon isn't enough, and odds must add up to 100%. Some countries also have per-user rules that you check with **PolicyService**. Free random rewards (earned by playing) don't need odds shown. *[Roblox paid random items policy]* **Simplest safe option for a first game: no paid random items at launch.** Also, since Aug 2026, **reward-driven media feeds** (autoplay video plus rewards for watching) are banned from Kids/Select. *[GamesIndustry.biz]*

---

## 4. How Roblox decides who sees your game

From Roblox's own Discovery docs (updated Dec 11, 2026):
- **Most important signals**, measured only on players who found you through "Recommended For You" on Home:
  1. **Play-through rate (PTR):** how many people click your game after seeing it.
  2. **First-play bounce rate:** players leaving in **under 60 seconds** or within **61–180 seconds**.
  3. **Play days per user**, measured over Day 1, Days 2–7, and Days 8–28.
  4. **Playtime per user**, capped at 60 minutes per day.
- **Also important:** **intentional co-play days** (coming back to play *with friends*), qualified play sessions, **spend days**, and **Robux spent per user**.
- How it works: the game is first selected as a candidate, then ranked. Ads, search, charts, friends, and social media sharing can help your game get *considered*, but **ranking only uses players who came from Recommended For You.** Players from ads don't count toward ranking.
- **Explore → expand:** after an update, Roblox tests your game on new users. If those users stick around and spend, it shows the game to more people.
- **Seasonality:** traffic usually **peaks on Saturday** and dips on weekdays, plus summer and holiday peaks. Rolearn measured a typical Saturday at **1.18x** and Sunday at **1.20x** average, vs **0.80–0.81x** Tuesday–Thursday.
- **Oct 12, 2026:** Roblox moved discovery tracking to a new system. Counts went up and PTR dipped slightly for all games. *[Fuecor; Roblox DevForum]*

**Social video:** Roblox said that **"over 30% of Moments viewers join games from the Moments feed"** (Q3 2025 shareholder letter, via Rolearn). There is **no reliable public data** on which TikTok or Shorts videos cause breakouts. Rolearn removed a made-up TikTok case study from its own site for that reason, so be skeptical of "go viral" guides. **Update cadence:** games that published updates every day kept a median 60% of their September players in November, and weekly publishers kept 56%. **Updating more often alone didn't hold players; the updates have to be good.** *[Rolearn]*

---

## 5. Rules that affect the developer (2026)

- Since **May 19, 2026**, Roblox has had new publishing rules:
  - Publishing for **personal use** is open to anyone.
  - Publishing for **16+ / Trusted Friends** needs an age check, an account in good standing, and an account at least 2 days old.
  - Publishing for **all ages** also needs **facial age estimation** (for creators under 18), **2FA**, a **Roblox Plus/Premium subscription held for 2+ months OR a one-time refundable 1,000 Robux fee**, and passing an **evaluation**. During evaluation the game is shown only to age-checked users 16+, until it gets **100 unique plays from highly engaged players within 60 days**. *[Roblox Creator Hub; DevForum]*
  - **What this means:** at launch your first players will be **16+**, and older players spend more. Design the first minutes to appeal to teens too, not just little kids.
- Rewarded video ads, DevEx, and paid features all need the creator to be **13+**, and most need **2FA**. Do money steps with the owner's approval.

---

## 6. What a solo developer plus AI can realistically build

**Easy to build, with AI's help:** simulator/idle loops, shops, leaderstats, DataStores, simple UI, timing meters, spawn tables, rebirths, and passes/developer products. These are common patterns AI tools handle well, and Roblox's built-in MCP server lets Astra edit scripts and run playtests inside Studio.
**Hard:** combat AI and enemies (survival/horror), PvP balance and anti-exploit for stealing, tower defense pathing and unit balance, large hand-built maps, and custom animations at a polished level.
**Risky for a beginner:** competing with paid ads and big studios in already-crowded copies of one hit (Steal-a-X), and anything that relies on licensed characters (anime).

---

## 7. Candidate concepts, scored

Each criterion is scored 1–10, higher is better. Weights: Popularity potential 25%, Money potential 25%, Build ease 20%, Low competition 15%, Virality 15%. **The scores are my judgment, based on the data above.**

| # | Concept | Popularity | Money | Build ease | Low competition | Virality | **Weighted** |
|---|---|---|---|---|---|---|---|
| 1 | **Lasso Critters!** (throw/catch animals + ranch + Stampede events) | 8 | 7 | 7 | 6 | 8 | **7.25** |
| 2 | Steal-a-X base raid (buy/steal/defend collectibles) | 9 | 8 | 4 | 3 | 9 | 6.85 |
| 3 | Simple tower defense (original critters, not anime IP) | 7 | 9 | 3 | 5 | 5 | 6.10 |
| 4 | Critter Ranch (pure idle eggs and coops, the old plan) | 6 | 6 | 8 | 5 | 4 | 5.95 |
| 5 | Cozy "Build a ___" shop tycoon (like Build a Bakery) | 6 | 6 | 6 | 6 | 5 | 5.85 |
| 6 | Horror "DON'T ___" obby (like DONT SPLASH) | 6 | 3 | 8 | 5 | 8 | 5.80 |
| 7 | Survive-X-nights co-op (like 99 Nights) | 7 | 6 | 3 | 5 | 7 | 5.65 |
| 8 | Grow-a-Garden-style farm idle | 6 | 6 | 7 | 3 | 5 | 5.60 |

**Why the scores:**
- **#2 Steal-a-X** has the biggest proven numbers (two of the largest games ever), but there's a flood of clones right now, PvP stealing is hard to make fair and secure, and losing your collection makes younger players upset.
- **#3 Tower defense** earns about 2.6x per player online *(BloxFast estimate)*, but units, waves, pathing, and balance are a lot for a first game.
- **#6 Horror obbies** spread well in clips but earn the least per player, and sessions are short.
- **#7 Survival co-op** is popular, but enemy AI and combat are hard.
- **#8 Farm idle** is copying a game that's fading: Grow a Garden is down from 22.3M to about 24K players online.

---

## 8. The winner: **Lasso Critters!**

**The pitch:** Swing your lasso, stop the power meter at the perfect moment, and fling it into the wild. Farther throws reach rarer critters, like Golden Goats, Giant Ducks, and Lava Lizards. Your pen fills up with critters that earn cash, so you can buy better ropes, train your arm, unlock new lands, and rebirth. Every 20 minutes, a **STAMPEDE** of rare critters thunders across the server, and everyone races to rope one.

**Why it wins:**
1. **The loop is proven.** Throw Food For Animals (about 239K players online within 2 months), Snipe For Animals (235K and rising), and Throw An Egg Into Space (80K) all use the same "skill action → distance → rarer creature → base income → train stat" loop. Simulation is the biggest genre (36.9% of players) and the biggest share of top earners (38.2%).
2. **The twist is original.** It uses a lasso instead of food or a sniper, adds **server-wide Stampede events** like the live events that drove Grow a Garden's and Steal a Brainrot's records, and gives a **co-op Double Lasso bonus**. The co-op bonus aims straight at Roblox's "intentional co-play days" signal.
3. **It's buildable** for a solo developer with GPT Astra: a meter, a server-checked throw, spawn tables, pens, a shop, saving, and events. There's no combat AI and no PvP stealing.
4. **It makes good clips:** giant or golden catches, perfect-meter throws, and stampede chaos all work for Shorts and TikTok.
5. **It's safe and follows the rules:** catches use free in-game randomness, there are **no paid random items at launch**, it's kid-friendly, and there are no media feeds.
6. **It keeps the Critter Ranch work.** The idle pen and egg ideas become the base layer.

**Honest risks:** a lot of games already copy this loop (watch for new "Throw a ___" clones), most hits fade, and **the median creator earns very little**. The plan fights this with a fast MVP, weekly updates, live events, a strong first 60 seconds (bounce rate is a top-ranking signal), and a deep collection to complete (play days per user).

---

## Sources
- Statroblox, genre guide (live data Dec 12, 2026): https://statroblox.com/guides/most-popular-roblox-genres
- Statroblox, genres page: https://statroblox.com/genres
- Statroblox, Simulation top 50: https://statroblox.com/genres/simulation
- SpawnScope, fastest-growing games (Dec 12, 2026): https://spawnscope.com/trending/
- BloxRant, New & Trending (Dec 2026): https://bloxrant.com/roblox-trending-games
- Rolimons, Anime Pixel Legends: https://www.rolimons.com/game/127888232241302 · Steal An Egg: https://www.rolimons.com/game/107778070777162
- Rolearn, 2025 Annual Review (from Roblox filings): https://rolearn.dev/trend-reports/2025-annual-review/
- Rolearn, Monetization Trends 2026: https://rolearn.dev/trend-reports/roblox-monetization-trends-devex-creator-rewards/
- Rolearn, Going Viral case study (breakout and decay data): https://rolearn.dev/case-studies/tiktok-roblox-viral-growth-case-study/
- GamesIndustry.biz, Roblox Q3 2026 results: https://www.gamesindustry.biz/roblox-q3-results-beat-expectations-despite-bookings-falling-12-to-17bn
- PC Gamer, Roblox Q3 2026 letter on AI games: https://www.pcgamer.com/software/ai/ai-powered-game-development-is-leading-to-an-explosion-of-content-roblox-says-as-it-brags-about-70-000-games-published-on-its-platform-in-the-last-5-months-alone/
- Dexerto, RDC 2026 creator earnings: https://www.dexerto.com/roblox/robloxs-top-creators-average-65-7-million-a-year-but-most-make-far-less-3408675/
- TweakTown, RDC 2026 earnings and the 28% stat: https://www.tweaktown.com/news/113585/robloxs-top-10-creators-averaged-dollars65-7-million-each-while-the-median-made-dollars1500-and-roblox-everywhere-is-the-fix/index.html
- Wikipedia, Grow a Garden: https://en.wikipedia.org/wiki/Grow_a_Garden
- Wikipedia, Steal a Brainrot: https://en.wikipedia.org/wiki/Steal_a_Brainrot
- Grey Journal, Grow a Garden revenue estimates (Profitable.app model, Calcalist): https://greyjournal.net/hustle/how-much-does-grow-a-garden-make/
- Roblox DevForum, Creator Spotlight: 99 Nights in the Forest: https://devforum.roblox.com/t/creator-spotlight-the-story-behind-99-nights-in-the-forest/4036940
- DeadRails.org (Roblox API facts): https://deadrails.org/ · BLOXG Dead Rails: https://bloxg.com/games/dead-rails
- RobloxTools.net, Nov 2026 breakouts: https://www.robloxtools.net/blog/three-breakout-roblox-games-november-2026
- FarmRBX, Throw Food For Animals guide: https://farmrbx.com/blog/throw-food-for-animals-beginners-guide
- RBXpedia, Steal an Egg: https://rbxpedia.com/steal-an-egg/guides/what-happened/
- GamesIndustry.biz, reward-driven media feeds policy: https://www.gamesindustry.biz/roblox-applies-restrictions-to-games-featuring-reward-driven-media-feeds-available-in-roblox-kids-and-select
- BloxFast, earnings by player count (estimates): https://bloxfa.st/guides/how-much-do-roblox-games-make
- BloxFast, 2,905-game monetization study: https://bloxfa.st/research
- Roblox Docs, Discovery: https://create.roblox.com/docs/discovery · Discovery FAQ: https://create.roblox.com/docs/discovery-faq
- Roblox Docs, Paid random items policy: https://create.roblox.com/docs/production/monetization/paid-random-items
- Roblox Docs, Developer Products: https://create.roblox.com/docs/production/monetization/developer-products
- Roblox Docs, Kids and Select publishing: https://create.roblox.com/docs/production/publishing/kids-and-select
- Roblox DevForum, New publishing requirements: https://devforum.roblox.com/t/new-publishing-requirements-evaluation-process-for-games/4573166
- Roblox DevForum, Creator Rewards: https://devforum.roblox.com/t/introducing-creator-rewards-earn-more-by-growing-the-community/3777628
- Roblox DevForum, Rewarded Video for all eligible creators: https://devforum.roblox.com/t/rewarded-video-ads-are-now-available-to-all-ads-eligible-creators/4063278
- Fuecor, Oct 12, 2026 discovery analytics change: https://fuecor.com/news/roblox-overhauls-discovery-analytics-pipeline-what-creators-need-to-know-about
- BrickByteLab, DevEx rates 2026: https://brickbytelab.com/roblox/roblox-devex-rate-explained/
- Ropilot, GPT-6 Astra in Roblox Studio: https://ropilot.ai/blog/how-to-use-gpt-6-astra-in-roblox-studio
- Roblox Docs, Studio MCP server: https://create.roblox.com/docs/studio/mcp

*Couldn't load: GameAnalytics' Dead Rails breakdown (the fetch got a 403) and RoMonetize's rewarded video guide (the fetch timed out). I used other sources for those topics.*
