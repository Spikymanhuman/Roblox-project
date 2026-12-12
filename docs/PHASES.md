# PHASES: Build order for Lasso Critters!
Each phase ends with **STOP and wait for the owner's test.** Prompts live in prompts/ (the owner pastes them). Rough total: 3–5 weeks of sessions.

| # | Phase | Goal |
|---|---|---|
| 00 | Setup and skeleton | Create the project structure and GameConfig so every later phase has a home. |
| 01 | Data and networking foundation | Safe saving and secure remotes before any gameplay exists. |
| 02 | World and premium lighting | A gorgeous ranch hub, 6 plots and the 3 MVP zones that already look like the concept art. |
| 03 | Lasso throw | The core action feels amazing and can't be cheated. |
| 04 | Catching and the pen | Throws catch critters that live and bounce in your pen and earn cash. |
| 05 | Shop, upgrades, training, zone gates | The progression economy. |
| 06 | UI system and HUD polish | Every screen meets the premium bar on phone and PC. |
| 07 | Tutorial, Index, rewards | A great first 60 seconds and reasons to come back. |
| 08 | Stampede, Double Lasso, Rebirth | The social, clip-worthy moments. |
| 09 | Monetization (fair) and the Robux shop tab | Passes and products that work safely, with no random paid items. |
| 10 | Polish pass, performance, security review | Go from 'works' to 'premium'. |
| 11 | Publishing pipeline and launch | Astra can save versions by itself; the owner approves releases. |

---

## Phase 00: Setup and skeleton
**Goal:** Create the project structure and GameConfig so every later phase has a home.

**Files / places to touch:** default.project.json (Rojo mode), src/shared/GameConfig, Format, Meter, Rarity; src/server/Main.server; src/client/Main.client; empty service/controller modules with Init/Start; assets/Map.rbxm placeholder; .gitignore

**Build:**
- Ask the owner which setup mode (A MCP / B Rojo / C manual) and adapt.
- Put EVERY number from docs/GAME_SPEC.md into GameConfig, plus lookup tables (critter by id, critters by zone and rarity) and startup asserts (rarity weights sum to 100, one critter per zone and rarity).
- Write Meter (position/power/perfect/multiplier/sweet-spot bounds) and Rarity (roll tier with free luck and min rank, roll variant) exactly as the spec says.
- Main scripts that require every module, call Init(services), then Start().

**Acceptance tests (the owner runs these):**
1. Play: no errors in Output.
2. In the command bar, require GameConfig and print the critter count (30) and the CashPerSecond of SunnyGoat (50).
3. Explorer matches the AGENTS.md layout.

**Prompt to paste:** prompts/phase-00.txt

---

## Phase 01: Data and networking foundation
**Goal:** Safe saving and secure remotes before any gameplay exists.

**Files / places to touch:** Services/Net, Services/DataService, Services/PenService (state push + leaderstats only)

**Build:**
- Net: creates ReplicatedStorage.Remotes with every remote in AGENTS.md; token-bucket rate limits; argument count, type and range checks; pcall around handlers.
- DataService: everything in the AGENTS.md DataStore rules (session lock, retries, kick/Studio fallback, reconcile, autosave, release, BindToClose, double-save guards), plus OnLoaded/GetData/WaitForData/SaveNow APIs.
- leaderstats Cash and Caught; DataUpdated sends the full snapshot on load.

**Acceptance tests (the owner runs these):**
1. Enable Game Settings → Security → Studio Access to API Services.
2. Play, then use the command bar to add 500 Cash on the server; Stop; Play again: the cash is still there.
3. Turn API access off: Studio warns and says saving is disabled (no crash).
4. Fire a remote with bad arguments from the client command bar: it's ignored, and the server doesn't error.

**Prompt to paste:** prompts/phase-01.txt

---

## Phase 02: World and premium lighting
**Goal:** A gorgeous ranch hub, 6 plots and the 3 MVP zones that already look like the concept art.

**Files / places to touch:** Workspace.Map (built in Studio via MCP or by the owner), assets/Map.rbxm export, Services/LightingService, Services/PlotService

**Build:**
- Build the hub, a half-ring of 6 plots (each with a wooden throwing deck + ThrowSpot part facing its own lane, a fenced Pen with a bounded floor, a training post, and a nameplate sign), and zone bands (Meadow 0–90, Forest 90–180, Desert 180–300 studs from each ThrowSpot) with landmarks, signs and locked-gate barriers per ART_DIRECTION.
- LightingService applies every Lighting/Atmosphere/Bloom/ColorCorrection/SunRays/DepthOfField/Clouds value from ART_DIRECTION and exposes event presets (Stampede, Rebirth) with 1.5 s tweens.
- PlotService assigns a free plot on join, sets the owner name on the sign, spawns the player on their deck, frees the plot on leave, and exposes GetThrowCFrame(player).
- Turn StreamingEnabled on; keep the part count reasonable.

**Acceptance tests (the owner runs these):**
1. Play: you spawn on your own deck facing your lane, with your name on the sign.
2. Clients and Servers with 3 players: each gets a different plot.
3. screen_capture (or a screenshot) looks like concept/01_ranch_hub.jpg: warm, bright, soft shadows, clear zone colours.
4. Export Workspace.Map to assets/Map.rbxm (Rojo mode).

**Prompt to paste:** prompts/phase-02.txt

---

## Phase 03: Lasso throw
**Goal:** The core action feels amazing and can't be cheated.

**Files / places to touch:** Services/LassoService, Controllers/LassoController, Controllers/CameraFX, shared/UIStyle, shared/UIAnimator (first version), Controllers/SoundController (placeholders)

**Build:**
- Server-timed meter exactly as AGENTS.md security rule 2; 0.8 s cooldown; 8 s max hold; distance formula and zone clamp from GAME_SPEC section 3.
- Client: THROW button (bottom-right, 48 px+) + E key + gamepad R2, hold to show the meter (gradient bar, glowing centre sweet spot, needle drawn from server time), release to throw.
- All throw juice from ANIMATION_AND_JUICE section 3: wind-up spin, FOV 70→66, release FOV punch, camera shake, PERFECT text, parabolic rope Beam arc with flight time 0.25 + d/400 s, dust and ground ring on landing.
- For now, ThrowResult shows the zone name and distance in a toast.

**Acceptance tests (the owner runs these):**
1. Releasing in the centre shows PERFECT and throws noticeably farther.
2. Spamming the button can't throw faster than every 0.8 s.
3. Throws never pass the Meadow edge (90) while Forest is locked.
4. Studio exploit test: firing ReleaseThrow without starting does nothing.

**Prompt to paste:** prompts/phase-03.txt

---

## Phase 04: Catching and the pen
**Goal:** Throws catch critters that live and bounce in your pen and earn cash.

**Files / places to touch:** Services/CatchService, Services/PenService, Controllers/PenVisuals, critter models in ReplicatedStorage.Assets.Critters, Controllers/UIController (reveal banner)

**Build:**
- Make the 15 MVP critter models per ART_DIRECTION section 5 (AI generation or parts), each a Model with PrimaryPart Root, named by critter Id. Variants are applied by code (Golden material, Giant scale, Rainbow highlight).
- CatchService: starter catch (first throw ever = Normal PuffballSheep), rarity roll with rope luck, variant roll, Index update (IsNew flag).
- PenService: capacity (PenSlots + ExtraPen pass), AddCritter / pen-full handling, SellCritter, income tick every 1 s with the full GAME_SPEC income formula, state push.
- Full catch moment from ANIMATION_AND_JUICE section 4 (hit-stop, rarity flash, burst, critter pop, reveal banner, fly to pen, income float, coin FlyTo).
- PenVisuals (client): idle bob, wander hops, blink, happy hop; max 24 animated per pen; animate only within 120 studs.

**Acceptance tests (the owner runs these):**
1. The first throw on a fresh save catches a Puffball Sheep with a full reveal.
2. Cash goes up each second by the shown income.
3. Fill the pen: the pen-full popup appears; selling pays 30 s of income.
4. 3 clients: everyone sees everyone's pen critters bobbing.

**Prompt to paste:** prompts/phase-04.txt

---

## Phase 05: Shop, upgrades, training, zone gates
**Goal:** The progression economy.

**Files / places to touch:** Services/ShopService, Services/TrainingService, Controllers/ShopController, Controllers/HudController

**Build:**
- BuyItem ids: Rope (next tier), PenSlots, PenMultiplier, TrainingTier, Zone:Forest / Zone:Desert (later zones too), Rebirth (logic in phase 08, button hidden until then).
- Server checks: item exists, prerequisites met (in-order ropes, previous zone unlocked), enough cash, max levels; costs from GameConfig formulas.
- Training: TrainRep only within 14 studs of your post, 0.3 s cooldown, +StrengthPerRep; bale-toss animation and +N popup.
- Shop UI: tabs Ropes / Pen / Training / Zones (Robux tab later), cards with Buy/Owned/Locked states, Shine on affordable buttons, Shake + bonk when you can't afford.

**Acceptance tests (the owner runs these):**
1. Buy the Sturdy Rope at 500: cash drops by 500 and throws reach farther.
2. Buying with too little cash shakes the button; the server rejects it (check the Output log).
3. Unlock Forest at 2,500: throws now land there and catch Forest critters.
4. Training from far away does nothing.

**Prompt to paste:** prompts/phase-05.txt

---

## Phase 06: UI system and HUD polish
**Goal:** Every screen meets the premium bar on phone and PC.

**Files / places to touch:** shared/UIStyle, shared/UIAnimator (complete), Controllers/HudController, UIController, SettingsController

**Build:**
- Finish UIAnimator with every function in ANIMATION_AND_JUICE section 2.
- HUD per GAME_SPEC section 16: cash pill with CountUp + Punch, income line, critter count pill, side buttons, toasts, welcome-back popup.
- Safe areas (ScreenInsets CoreUISafeInsets), UIScale by viewport, DisplayOrder layering, max 2 panels open.
- Settings: music/SFX volume, reduced motion, vibration toggle (saved in data).

**Acceptance tests (the owner runs these):**
1. Device emulator: iPhone SE, a big phone, a tablet, and 1080p PC all look clean, with nothing under the notch.
2. Every button bounces on hover/press and makes a click sound.
3. Earning cash animates smoothly and never jumps.

**Prompt to paste:** prompts/phase-06.txt

---

## Phase 07: Tutorial, Index, rewards
**Goal:** A great first 60 seconds and reasons to come back.

**Files / places to touch:** Controllers/TutorialController, IndexController, RewardsController, Services/RewardService, Services/Analytics

**Build:**
- Tutorial: arrows + typewriter hints: throw → see the critter in the pen → open the shop → buy the Sturdy Rope. TutorialDone saved. The first catch happens in under 20 s.
- Critter Index: grid with silhouettes, variant pages, completion % per zone.
- Daily streak and playtime gifts exactly per GAME_SPEC section 13 (server-checked UTC days and session time).
- Analytics: onboarding funnel steps (Joined, FirstThrow, FirstCatch, OpenedShop, FirstPurchase, TutorialDone) and custom events (Rebirth, StampedeCatch), all wrapped in pcall.

**Acceptance tests (the owner runs these):**
1. A brand-new save goes through the whole tutorial without help in under 60 s.
2. Claim the daily reward; claiming again the same day is rejected.
3. The Index shows a NEW critter immediately after the catch.

**Prompt to paste:** prompts/phase-07.txt

---

## Phase 08: Stampede, Double Lasso, Rebirth
**Goal:** The social, clip-worthy moments.

**Files / places to touch:** Services/EventService, Controllers/StampedeController, LassoService (pairing), ShopService (Rebirth), LightingService presets

**Build:**
- Stampede state machine (interval 1,200 s, 90 s in Studio; 30 s warning; 120 s active), StampedeState broadcast, server catch boost (min rank 3, variants ×3), full VFX/lighting/music per ANIMATION_AND_JUICE section 6.
- Double Lasso pairing per GAME_SPEC section 12 (two PERFECT throws within 1.0 s, friend luck bonus via pcall IsFriendsWith, one pair per throw) + banner for both players.
- Rebirth: cost formula, requires Desert, exact reset/keep lists, confirm dialog, rebirth cinematic per ANIMATION_AND_JUICE section 7.

**Acceptance tests (the owner runs these):**
1. In Studio a stampede starts within about 90 s; every throw during it is Rare or better.
2. Two clients throwing PERFECT at the same time both get DOUBLE LASSO.
3. Rebirth resets exactly the listed fields, and income is 25% higher per rebirth afterwards.

**Prompt to paste:** prompts/phase-08.txt

---

## Phase 09: Monetization (fair) and the Robux shop tab
**Goal:** Passes and products that work safely, with no random paid items.

**Files / places to touch:** Services/MonetizationService, Controllers/ShopController (Robux tab), GameConfig ids

**Build:**
- Pass ownership cache (UserOwnsGamePassAsync in pcall at join), PromptGamePassPurchaseFinished updates the cache, and the effects from GAME_SPEC section 14 (2x Cash, VIP, Auto Lasso with toggle via SetAutoThrow, +6 Pen Slots, Long Rope).
- ONE ProcessReceipt following the AGENTS.md rules; products CashSmall/Medium/Large, CashBoost15 (stacking time), InstantTraining.
- Robux tab with Grape-purple premium cards. Prompts happen on the client via MarketplaceService.
- Ids stay 0 until the owner creates them; skip prompting when an id is 0 and show 'Coming soon'.

**Acceptance tests (the owner runs these):**
1. Studio test purchases grant exactly once, even when you rejoin.
2. 2x Cash doubles the income display.
3. Auto Lasso only throws while you stand on your deck with the toggle on.

**Prompt to paste:** prompts/phase-09.txt

---

## Phase 10: Polish pass, performance, security review
**Goal:** Go from 'works' to 'premium'.

**Files / places to touch:** everything

**Build:**
- Run prompts/polish-pass.txt.
- Security: list every remote, what a cheater could send, and prove the server rejects it.
- Performance: 6 clients plus a Stampede. Check part counts, script activity, memory; cap particles; client-only animations.
- DataStore edge cases: leave during load, quick rejoin into another server, server shutdown.

**Acceptance tests (the owner runs these):**
1. 10-minute session with zero errors.
2. Screenshots of the hub, throw, reveal, shop and stampede match the concept art quality.
3. The owner's friends playtest and say it feels good.

**Prompt to paste:** prompts/phase-10.txt

---

## Phase 11: Publishing pipeline and launch
**Goal:** Astra can save versions by itself; the owner approves releases.

**Files / places to touch:** scripts/publish.ps1, scripts/publish.sh (or publish.mjs), .env.example, .gitignore, docs/PUBLISHING.md

**Build:**
- Write the publish scripts exactly as specified in docs/PUBLISHING.md (rojo build → POST to the Open Cloud place versions endpoint, Saved by default, Published only with explicit confirmation).
- Do a Saved test upload and confirm the new version in Creator Hub → place → Version History.
- Prepare the launch checklist (icon, thumbnails, description, maturity questionnaire) from docs/reference/lasso_critters_game_plan.md section 9.
- ASK the owner before any Published release.

**Acceptance tests (the owner runs these):**
1. publish -Type Saved prints a version number.
2. The key never appears in any file, commit or output.
3. The owner says 'yes, publish' before a Published run.

**Prompt to paste:** prompts/phase-11.txt
