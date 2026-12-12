# Roblox Game Plan v2: **Lasso Critters!** 🤠🐐
*Rewritten Dec 12, 2026 based on the research in roblox_research_report.md. The old Critter Ranch plan is saved as roblox_game_plan_v1_critter_ranch.md.*

> **Short version:** Critter Ranch didn't win on its own, but it lives on inside the winner. Its idle pen becomes the base layer, and a **throw-and-catch loop** goes on top. That's the same kind of loop as three of December 2026's biggest risers (Throw Food For Animals, Snipe For Animals, Throw An Egg Into Space). Lasso Critters adds its own twist: **Stampede events** and **co-op Double Lasso**.

---

## 1. GPT Astra: how you'll use it
GPT Astra is OpenAI's top GPT-6 model. GPT-6 Astra launched Sept 4, 2026, and GPT-6.2 Astra launched Nov 18, 2026. You can pick it in **Codex**. **Roblox Studio has a built-in MCP server**, which lets a connected AI read and edit scripts, run Luau, start playtests, read the Output log, and take screenshots. A third-party app, **Ropilot Studio**, also runs Astra inside Studio (it has free starter credits and is paid after that). **Don't pay for anything without the owner's approval.**
If Astra isn't connected to Studio, it can still write the code and give you exact click-by-click steps to paste in. Every prompt below works either way.

---

## 2. Concept and core loop

**Pitch:** Swing your lasso, stop the meter at the perfect moment, and rope critters from wild lands. The farther you throw, the rarer the critter. Your ranch pen earns cash, so you can upgrade your rope, train your arm, unlock new lands, and rebirth. Every 20 minutes a **STAMPEDE** of rare critters charges through the server.

**Core loop (about 30–60 seconds per cycle):**
1. **Throw:** hold or tap the throw button. A power meter swings, you release it, and better timing means a farther throw.
2. **Catch:** the lasso lands in a zone (Meadow → Forest → Desert → Snowy Peaks → Volcano → Candy Clouds). The **server** rolls a critter from that zone's list. Rare variants include Golden, Giant, Tiny, and Rainbow.
3. **Pen:** the critter goes into your pen and earns **cash per second**. Earnings keep piling up while you're away, with a limit (for example, up to 2 hours).
4. **Upgrade:** buy better **ropes** (more distance and better rarity), more **pen slots**, and a **pen multiplier**.
5. **Train:** use the **Hay Bale Toss** training post to raise **Arm Strength**, which makes your base throw distance go up.
6. **Unlock** the next land, then eventually **Rebirth**: reset your cash and ropes for a permanent cash multiplier.

**Retention hooks (aimed at Roblox's ranking signals):**
- **Under 60 seconds to the first catch.** The first-play bounce rate is a top signal, so a new player catches a critter within 20 seconds.
- **Critter Index:** a collection book with every critter and variant. It gives a reason to come back on days 2–7 and 8–28.
- **Stampede event** every 20 minutes for 2 minutes. Everyone on the server races to rope rare critters, which keeps playtime high and makes clips.
- **Double Lasso:** friends who throw at the same spot within 1 second both get a bonus catch. This targets the **"intentional co-play days"** signal.
- **Daily reward** and **free gift timers** (like 5, 10, and 20 minutes of playtime).
- **Weekly content:** a new land or critter set every 1–2 weeks.

**Safety and rules by design:** all random catches are **free** (earned by playing), so no odds disclosure is required. There are **no paid random items, luck boosts, or eggs bought with Robux at launch**. There's no PvP stealing, and no media feeds. Keep it cute and kid-friendly.

---

## 3. MVP feature list (version 1.0, aim for about 3–4 weeks)
- [ ] A ranch hub with 6 player plots (each with a pen and a throwing spot) and 3 zones going outward: Meadow, Forest, Desert.
- [ ] A **lasso throw with a timing meter**, a **server-checked distance**, a rope VFX (Beam), and a landing marker.
- [ ] **12 critters** (4 per zone) plus 2 variants (Golden x5 cash, Giant x3 cash). Use simple blocky models or AI-generated models through Studio Assistant or the MCP tools.
- [ ] A **pen** with slots, cash/sec income, and earnings while away (with a limit).
- [ ] A **shop**: 5 rope tiers, pen slot upgrades, and a pen multiplier.
- [ ] A **training post**: Arm Strength goes up with each rep.
- [ ] **leaderstats**: Cash and Critters Caught.
- [ ] **Saving with DataStore** (safe loading and saving).
- [ ] A **tutorial** with arrows: throw → catch → pen → shop. First catch in under 20 seconds.
- [ ] **Mobile-first UI**: big buttons, scale-based sizing, and a test on a phone-sized screen in Studio.
- [ ] **Anti-cheat**: the server decides distance, catches, cash, and purchases.
- [ ] **Stampede event** (can come at the end of the MVP or in 1.1).
- [ ] Analytics custom events (funnel: joined → first throw → first catch → first purchase).

**Version 1.1+ (weekly updates):** rebirth, Critter Index rewards, Double Lasso, new zones (Snowy Peaks, Volcano, Candy Clouds), daily rewards, seasonal events (winter or holiday critters), rewarded video ads (once you have 2,000+ monthly visitors), a trading board (optional, with care), and leaderboards.

---

## 4. Roblox Studio setup
1. Install Roblox Studio and sign in. Start from **New → Baseplate**.
2. Open **View → Explorer, Properties, and Output**.
3. **Make a Roblox group** (free) and publish the game under it. 98 of the top 100 earners are group-published, and a group lets you add helpers later. Group name idea: "Lasso Ranch Studios."
4. Use **File → Publish to Roblox** under the group, and name the game "Lasso Critters!"
5. Go to **Game Settings → Security → Enable Studio Access to API Services** (needed for saving).
6. Go to **Game Settings → Avatar** and set it to **R15 only**. This keeps you eligible for the higher US 18+ DevEx rate later.
7. Keep the game **Private** while you build.
8. Before each phase, back it up with **File → Save to File As**.
9. Optional: connect Astra to Studio through **MCP**.

---

## 5. Architecture

~~~
Workspace
 ├─ Map/          Hub, fences, Zones/ (Meadow, Forest, Desert: big flat areas with ZoneId attribute)
 ├─ Plots/        Plot1..Plot6 (ThrowSpot, Pen with SlotN parts, Sign)
 ├─ TrainingPosts/
 └─ StampedeLane/ (path/waypoints the stampede runs along)

ReplicatedStorage
 ├─ Remotes/
 │   ├─ RequestThrowStart   (RemoteFunction: server returns meterStartTime + seed)
 │   ├─ ReleaseThrow        (RemoteEvent: client sends releaseTime)
 │   ├─ ThrowResult         (RemoteEvent server→client: landing point, critter caught)
 │   ├─ BuyItem             (RemoteEvent: itemId)
 │   ├─ TrainRep            (RemoteEvent)
 │   ├─ ClaimReward         (RemoteEvent: rewardId)
 │   ├─ StampedeState       (RemoteEvent server→all)
 │   └─ DataUpdated         (RemoteEvent server→client: profile snapshot for UI)
 ├─ Shared/   (ModuleScripts)
 │   ├─ Config/ Critters, Zones, Ropes, Upgrades, Training, Monetization, Events
 │   ├─ Meter        (pure math: meter value from elapsed time; same on client & server)
 │   └─ Format       (1234567 → "1.23M")
 └─ Assets/  CritterModels/, Effects/, Sounds/

ServerScriptService
 ├─ Main.server         (boots services in order)
 └─ Services/  (ModuleScripts)
     ├─ DataService         (load/save, autosave 90s, BindToClose, session lock-safe)
     ├─ PlotService         (assign/free plots)
     ├─ LassoService        (throw validation: cooldown, server-timed meter, distance calc)
     ├─ CatchService        (zone lookup → weighted roll → variant roll)
     ├─ PenService          (slots, income tick every 1s, offline earnings cap)
     ├─ ShopService         (prices from Config, checks cash, applies item)
     ├─ TrainingService     (rep cooldown, Arm Strength)
     ├─ EventService        (Stampede timer, spawns stampede critters, server-wide)
     ├─ RewardService       (daily reward, playtime gifts)
     ├─ AnalyticsService    (custom funnel events)
     └─ MonetizationService (passes + ONE ProcessReceipt handler)  [Phase 8]

ServerStorage
 └─ Templates/ (critter templates cloned by server)

StarterPlayer/StarterPlayerScripts  (LocalScripts)
 ├─ LassoController   (input, meter UI, rope Beam VFX, camera nudge, sounds)
 ├─ UIController      (HUD counters, popups "+$50/s", notifications)
 ├─ ShopController, IndexController, TutorialController, StampedeController

StarterGui
 └─ HUD, ShopFrame, IndexFrame, TutorialArrows, MeterFrame (ScreenGuis)
~~~

**Rules for Astra (rules it must follow):**
- **The server decides everything:** distance, catches, cash, purchases. Clients only send requests.
- **The server times the meter, so players can't fake a perfect throw:** the server records when the meter starts. The meter is a math function of elapsed time (Shared/Meter). The client sends only its **release time**, and the server calculates the meter value itself, checking a reasonable latency window.
- **Rate limits** on every remote (throw cooldown 0.8s, training rep 0.25s).
- **DataStore safety:** wrap calls in pcall and retry. **Never save data that failed to load.** Autosave, save on PlayerRemoving, and save on BindToClose. Use a versioned data store name (PlayerData_v1).
- All balance numbers live in **Config** modules.
- Limit the parts and critters spawned per server, and clean them up. Servers are small (**about 6 players**, like Throw Food For Animals' 5).

**Saved data (example):**
~~~lua
{
  Cash = 0, ArmStrength = 1, RopeTier = 1, PenSlots = 4, PenMultiplier = 1,
  Pen = { {id="Sheep", variant="Normal"}, ... },
  Index = { Sheep_Normal = true, ... },
  ZonesUnlocked = { Meadow = true },
  Rebirths = 0, LastOnline = 0, DailyStreak = 0, LastDaily = 0,
  TutorialDone = false, Version = 1,
}
~~~

**Distance formula (a starting point to tune):** distance = baseDistance x (1 + ArmStrength x 0.02) x ropeMultiplier[RopeTier] x meterCurve(meterValue), where meterCurve rewards the green "perfect" zone with 1.25x. The zone is chosen by distance bands.

---

## 6. Build phases and milestones

| Phase | Build | Done when… | Rough time |
|---|---|---|---|
| 0 | Project skeleton, Config, remotes, group publish | Explorer matches the architecture, and the game is published under a group | Day 1 |
| 1 | Map: hub, 6 plots, 3 zones; PlotService; leaderstats | You spawn at your plot and see Cash = 0 | Days 2–3 |
| 2 | Lasso throw: meter UI, server-timed meter, distance, rope VFX | Throws land farther with better timing; a cheater can't force a max throw | Days 4–6 |
| 3 | Catching and pen: CatchService, critters walk in your pen, income | Throwing catches a critter, it appears in your pen, and cash goes up | Days 7–9 |
| 4 | Shop, ropes, pen upgrades, training post | Upgrades change distance and rarity; prices go up; not enough cash = rejected | Days 10–12 |
| 5 | Saving, earnings while away, daily reward | Leave, rejoin: everything is back, plus away earnings | Days 13–14 |
| 6 | Tutorial, mobile UI polish, sounds, Index | A new player catches something in under 20 seconds; it works on a phone-sized screen | Days 15–18 |
| 7 | Stampede event, Double Lasso, rebirth | Everyone on the server sees the stampede, co-op bonus fires, and rebirth works | Days 19–22 |
| 8 | Monetization and analytics | Passes and products work in Studio test purchases; funnel events fire | Days 23–25 |
| 9 | Playtest, fix, publish, launch | 5+ friends playtest; no errors in Output; launch on a **Friday** | Week 4–5 |

---

## 7. Prompts for GPT Astra

### 7.1 Kickoff prompt
~~~text
Hi! I'm the owner, and I'm building my first Roblox game with you. Act as my senior Roblox developer and teacher. I'll paste the full plan below.

GAME: "Lasso Critters!" — a kid-friendly simulator. Players throw a lasso using a timing meter; farther throws reach rarer zones; the server rolls which critter is caught; critters go in the player's ranch pen and earn cash per second; players buy better ropes, pen upgrades, train Arm Strength, unlock zones, and later rebirth. Twists: a server-wide STAMPEDE event every 20 minutes and a co-op "Double Lasso" bonus with friends.

FIRST, tell me:
1. Are you connected to my Roblox Studio through MCP? If yes, list the Studio tools you can use and build things directly. If no, give me Luau code plus exact click-by-click Studio steps (where to create each Script/LocalScript/ModuleScript/RemoteEvent and its exact name).
2. A short summary of the plan in your own words and anything you'd change to make it more fun or easier to build.

RULES FOR THE WHOLE PROJECT:
- Build ONE phase at a time, starting with Phase 0. After each phase STOP and wait for me to test and say "next".
- Use modern, clean Luau with short comments explaining each part — I'm learning.
- SERVER IS THE SOURCE OF TRUTH: distance, catches, cash, purchases are all decided on the server. Validate every remote (types, ranges, ownership, prices) and rate-limit them. The throw meter must be server-timed: server records the meter start time, client only sends release time, server computes the meter value using shared math in ReplicatedStorage.Shared.Meter.
- All balance numbers go in ModuleScripts under ReplicatedStorage.Shared.Config.
- Follow the Architecture section's folder layout and names exactly. Tell me before renaming anything.
- DataStores: pcall + retries, never save data that failed to load, autosave every 90s, save on PlayerRemoving and in game:BindToClose.
- Mobile-first UI (Scale sizing, UIAspectRatioConstraint, big tap targets).
- Keep it kid-friendly and within Roblox rules: no paid random items, no paid luck boosts, no media feeds, no off-platform links, no copyrighted names/art/music.
- Performance: small servers (about 6 players), clean up spawned critters and effects, cap counts.
- After each phase give me: (a) what you built, (b) a step-by-step test checklist for Studio Play mode (and multi-client tests when relevant), (c) what errors to watch for in Output, (d) a reminder to save a backup.

Here is the full plan:
[PASTE THE WHOLE roblox_game_plan.md HERE]
~~~

### 7.2 Phase prompts

**Phase 0: Skeleton**
~~~text
Phase 0: Create the project skeleton exactly as in the Architecture section: all folders, all Remotes (with correct RemoteEvent vs RemoteFunction types), Config modules (Critters, Zones, Ropes, Upgrades, Training, Monetization, Events) filled with starter values for 3 zones, 12 critters (4 per zone, with rarity weights and cash/sec), 5 rope tiers, Golden (x5, 1%) and Giant (x3, 4%) variants. Create Shared/Meter (pure function: meter value 0..1 from elapsed seconds, ping-pong at ~1.2 cycles/sec, with a "perfect" band 0.9..1.0) and Shared/Format. Create Main.server that requires each service in order (services can be stubs). Give me an Explorer checklist.
~~~

**Phase 1: Map, plots, leaderstats**
~~~text
Phase 1: Build a bright, cartoony ranch: a central hub, 6 plots in a half-circle facing outward toward the wild, each plot with a ThrowSpot part, a fenced Pen with 12 Slot parts, and a sign showing the owner's name. Beyond the fence, make 3 big zone areas in distance bands (Meadow nearest, then Forest, then Desert) using simple parts/terrain, each with a ZoneId attribute and a big floating label. PlotService assigns a free plot on join, teleports the player to it, and frees it on leave. Create leaderstats Cash and Caught. Test steps should include Test > Clients and Servers with 3 players.
~~~

**Phase 2: Lasso throw**
~~~text
Phase 2: Build the lasso throw. LassoController (client): when the player presses the Throw button (big on mobile) or clicks, call RequestThrowStart; show the MeterFrame bar animating using Shared/Meter from the server's start time; on release, send ReleaseThrow with the release time. LassoService (server): enforce a 0.8s cooldown, compute the meter value from server time (allow up to 0.3s latency, clamp), compute distance with the formula in the plan, find the landing point along the plot's facing direction, and fire ThrowResult with the landing point and zone. Client shows a rope Beam arc to the landing point, a dust puff, and a sound; "PERFECT!" text when in the perfect band. Explain how this stops cheaters. Test steps please.
~~~

**Phase 3: Catching and pen**
~~~text
Phase 3: Catching and pen. CatchService rolls a critter from the landed zone using weighted rarity, then rolls the variant (Normal/Giant/Golden). If the pen has a free slot, add the critter to the profile and spawn its model walking around in the player's pen (simple wander, capped count). If full, show "Pen full! Upgrade or sell" and offer a Sell for cash button. PenService ticks every 1s: cash += sum of critter cash/sec x PenMultiplier. UI shows a catch popup card with critter name, rarity color, and variant, plus "+$X/s". Update Caught leaderstat. Test steps please.
~~~

**Phase 4: Shop, ropes, upgrades, training**
~~~text
Phase 4: Shop and training. ShopFrame with tabs Ropes / Pen. Ropes: 5 tiers (better distance multiplier and slight rarity bonus within zones). Pen: +2 slots per purchase (rising price), Pen Multiplier upgrades. Zone gates: Forest and Desert require reaching a distance AND buying a gate unlock with cash. BuyItem is validated on the server (item exists, affordable, prerequisites met), then DataUpdated refreshes the UI. TrainingPost: player clicks/taps the hay bale toss; each rep (0.25s cooldown) adds Arm Strength; show a little animation and number. Test including buying with too little cash and spamming buy.
~~~

**Phase 5: Saving, earnings while away, daily reward**
~~~text
Phase 5: DataService with DataStoreService using the plan's data shape and Version field. Load with pcall and 3 retries; if it still fails, kick with a friendly message (never give empty data that could overwrite a save). Track loaded players and only save those. Autosave every 90s, save on PlayerRemoving, BindToClose saves everyone. On join: rebuild pen models from saved data and award offline earnings = 50% of cash/sec x seconds away, capped at 2 hours, with a "Welcome back! +$X" popup. Add a daily reward with a streak (days 1-7 escalating cash). Remind me to enable Studio Access to API Services. Test: earn, stop, play again, verify.
~~~

**Phase 6: Tutorial, mobile polish, Index**
~~~text
Phase 6: First-time experience and polish. TutorialController: arrows and short text guide a new player through: throw (first throw always lands in Meadow and always catches a cute starter critter within 20 seconds) → see it in pen → open shop → buy first rope. Mark TutorialDone in data. Make every UI mobile-first and test in the Device emulator (phone and tablet). Add the Critter Index (grid of all critters and variants, silhouettes for undiscovered, completion % per zone with small cash rewards for completing a zone). Add satisfying sounds and number popups. Give me a "first 60 seconds" test script to run as a brand-new player.
~~~

**Phase 7: Stampede, Double Lasso, Rebirth**
~~~text
Phase 7: Social and long-term features. EventService: every 20 minutes, announce "STAMPEDE in 30s!" to all players, then for 2 minutes spawn a herd of stampede critters running along StampedeLane; any throw that lands near a stampede critter guarantees an Uncommon-or-better catch with a boosted Golden chance (all free, no Robux). Cap spawned critters. Double Lasso: if two players who are friends (or in the same party) throw and land within 10 studs of each other within 1 second, both get a bonus catch; show a "DOUBLE LASSO!" banner. Rebirth: requires a cash threshold; resets Cash, RopeTier, PenSlots, ZonesUnlocked (keep Index and Rebirths), gives +25% permanent cash per rebirth; confirm dialog first. Test with 2+ clients.
~~~

**Phase 8: Monetization and analytics**
~~~text
Phase 8: Monetization (fair, no paid random items) and analytics. Game passes (use placeholder IDs = 0 and tell me where to paste real IDs): 2x Cash (199), VIP (299: +20% cash, VIP tag, gold rope cosmetic), Auto-Throw (249: auto-throws at an average meter value while you stand on your ThrowSpot), +6 Pen Slots (99). Check ownership on the server with UserOwnsGamePassAsync (cached) and handle PromptGamePassPurchaseFinished. Developer products: Cash packs (small/medium/large, scaled to the player's current income), 15-minute 2x Cash boost, "Instant Training +100 Arm Strength". Write ONE ProcessReceipt in MonetizationService that is idempotent (track granted PurchaseIds in the profile), grants the item, saves, and only then returns PurchaseGranted. Add a simple in-game shop tab for these. Add AnalyticsService custom/funnel events: Joined, FirstThrow, FirstCatch, FirstPurchase, TutorialDone, Rebirth. Explain each piece simply.
~~~

**Phase 9: Security review and launch prep**
~~~text
Phase 9: Do a full security and bug review. For every RemoteEvent/RemoteFunction, list what a cheater could send and prove the server rejects it. Check DataStore edge cases (leave during load, server shutdown, rejoin quickly). Check performance with 6 players during a Stampede (part counts, memory). Then give me a publishing checklist and a list of 10 short gameplay clip ideas I can record for Shorts/TikTok from my own game.
~~~

**Fix-it prompt (use anytime):**
~~~text
Something's wrong: [what you saw]. Output says: [paste red errors]. Find the cause, fix only that, explain in simple words, and don't change other features.
~~~

---

## 8. Testing and publishing checklist
**Every phase:** press Play and check Output for no red errors; try to break the feature; test with 2–3 clients (**Test → Clients and Servers**); test phone-sized screens (**Test → Device**); back up.
**Before launch:**
- [ ] A 15-minute session has zero errors.
- [ ] Saving survives leaving and rejoining.
- [ ] A new player catches a critter in under 20 seconds.
- [ ] 5+ friends playtested, and you watched them play without helping. Fix wherever they got stuck.
- [ ] Fill out the content maturity questionnaire honestly (aim for Minimal/Mild).
- [ ] The title, description, icon, and thumbnails are ready (see Section 9).
- [ ] Turn on 2-Step Verification for your account.

**Publishing rules (since May 19, 2026):**
- **16+ / Trusted Friends:** needs an age check, an account in good standing, and an account at least 2 days old.
- **All ages** also needs **facial age estimation** (for creators under 18), **2FA**, a **Plus/Premium subscription held for 2+ months OR a refundable 1,000 Robux fee**, and an **evaluation**. During evaluation only age-checked 16+ players can find the game, until it gets 100 unique plays from engaged players within 60 days.
- **Plan:** first launch to 16+ and friends. Do the all-ages steps only with the owner's approval once the game is fun. The first-minute tutorial should appeal to teens too, since they'll be your first players.

---

## 9. Launch and growth plan

### 9.1 Name, icon, thumbnails
- **Title:** use a short action-verb title like the hits ("Throw Food For Animals", "Steal An Egg"). Something like **"Lasso Critters!"** works. Later you can add a tag in brackets for each update, like "[🌋 VOLCANO] Lasso Critters!" Top games put the update name in brackets in their titles.
- **Icon:** one big, cute critter (Golden Goat) caught in a glowing lasso, on a bright solid background. Readable at thumbnail size, with **no text or only 1 word**.
- **Thumbnails (3–5):** (1) a giant rare critter being roped, with "RAREST CATCH?"; (2) a stampede shot; (3) a pen full of golden critters; (4) "1 vs 1,000,000 cash" progression. Use big contrast, faces and expressions, and few words. If Creator Hub offers thumbnail or icon experiments for your game, test variations and keep the one with the higher **play-through rate** (a top ranking signal).

### 9.2 Short-video strategy (TikTok / YouTube Shorts / Roblox Moments)
- **Only with the owner's approval.** TikTok and YouTube have their own age rules, and this means posting publicly.
- Roblox said **over 30% of Moments viewers join games from the Moments feed**. Encourage players to capture Moments of rare catches, and post your own.
- **Clip ideas:** "I caught a 1-in-1,000 Golden Goat," "Perfect throw vs. bad throw," "Stampede chaos with 6 players," "Building a Roblox game with AI in 30 days (Day 1)," "Rating every critter," and "New zone reveal."
- **Format:** hook in the first second (the catch or reveal moment), 10–25 seconds long, vertical, with game audio and captions. Post 3–5 a week during launch weeks. **Nobody has public proof of which video style works best**, so try formats and keep doing what gets plays.
- **Make the game clip-friendly:** big rarity reveals with sounds and screen flashes, and a visible "RARE" announcement to the whole server.

### 9.3 Update cadence
- **Launch on a Friday** (weekend traffic is about 1.2x the average). Then put out an **update every week**, ideally on Friday or Saturday. 98 of the top 100 earners updated within the last week.
- **Week 1:** bug fixes and balance. **Week 2:** new zone (Snowy Peaks). **Week 3:** Index rewards and leaderboards. **Week 4:** a seasonal event. Repeat: **a new zone or critter set every 2 weeks, and a limited-time event every month.**
- **Track results** in Creator Analytics: retention (D1/D7), the first-session bounce rate, playtime, PTR, and spending. Fix whatever is weakest first. Roblox says to fix retention first, then monetization.

### 9.4 Monetization timeline
| When | What |
|---|---|
| Launch | 4 passes (2x Cash 199, VIP 299, Auto-Throw 249, +6 Pen Slots 99) + 5 products (3 cash packs, 15-min 2x boost, instant training) |
| Weeks 2–4 | More developer products (top-50 earners list a median of 98): zone-scaled cash packs, a "Pen Refresh," and cosmetic ropes and trails (non-random) |
| After 2,000+ monthly visitors | **Rewarded video ads** (creator must be 13+ with 2FA): "Watch to get 2x cash for 10 min," limited per day |
| Ongoing | **Creator Rewards** pays automatically when spenders play 10+ minutes; no setup needed |
| Only if you really want it | Paid eggs or luck boosts. These **require full odds disclosure** in a "Details" popup, odds that add up to 100%, live-updated odds when boosted, and PolicyService checks. Skip it for v1 |

**Expectations, honestly:** by BloxFast's model *(an estimate)*, a simulator averaging **100 players online** makes about **$364 a month**, and 1,000 players online makes about **$4.6K**. Most games never get there, and the median DevEx creator made about **$1,500 in a year**. Treat this as learning plus a real shot, not guaranteed money.

---

## 10. Safety notes for the developer
- **Ask the owner before spending money:** Plus/Premium, the 1,000 Robux publishing fee, ads, AI credits, or paid assets. **DevEx** (cashing out) needs a tax form and should be done with the owner's approval.
- **Never share your password or 2FA codes** with anyone, including AI tools, sites, or "free Robux" offers.
- **No off-platform payments:** no selling items for PayPal, gift cards, or Discord deals, and no "cheap Robux." Use only Roblox passes and developer products.
- **Follow the paid-random-items rules.** Don't make "watch videos for rewards" feeds. Keep content cute and non-violent.
- **Don't copy:** no other game's name, models, music, or code. Use original or licensed audio only.
- **Free models can hide malicious scripts.** Check any inserted model for unknown Scripts, and ask Astra to scan for suspicious require(assetId) calls.
- **Keep personal info private** in descriptions, the group page, and videos.
