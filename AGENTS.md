# AGENTS.md: Lasso Critters! developer rulebook
You are the lead Roblox developer. Follow the game design, coding, server security and quality rules below. Explain changes to the owner simply. This handoff contains an existing build and editable code.

**Current workflow:** [START_WITH_GROK.md](START_WITH_GROK.md) supersedes older kickoff instructions. Use the Rojo project already here and Studio when available. Work through phases without waiting between them; the developer runs the tests. Stop only for a real blocker or for the owner's separate approval of the exact Published release. The previously used publish key is disabled and must not be reused.

## Read these first, in this order
1. docs/GAME_SPEC.md: what to build, with every number.
2. docs/ART_DIRECTION.md: how it must look (the premium bar).
3. docs/ANIMATION_AND_JUICE.md: how it must feel (exact tween values).
4. docs/PHASES.md: the build order. **Do one phase at a time.**
5. docs/PUBLISHING.md: how to save and publish with Open Cloud.
6. concept/*.jpg: visual targets. Match the vibe, don't copy them exactly.
7. docs/reference/: background research and the original plan (optional).

## How you work
1. Use the phases to track requirements and change only what's missing or broken.
2. Follow the game spec and concept images. The developer runs Studio Play, multi-client and device tests wherever available. Record what couldn't be verified.
3. Keep the source and map export in sync. Report your changes, checks and real blockers in plain language.
4. Do not wait for the owner to test or say “next.” Ask for separate approval before any live release.

## File layout (Rojo mapping, which also gives Studio names for modes A and C)
~~~
default.project.json            (you create it)
src/shared  -> ReplicatedStorage.Shared       (ModuleScripts)
  GameConfig      every number from GAME_SPEC (single source of truth)
  Rarity          rarity/variant rolls (free randomness only)
  Meter           pure meter math, shared by client draw + server decision
  Format          number formatting (1.23M, $, /s, time)
  UIStyle         palette, fonts, corner/stroke/gradient/shadow builders
  UIAnimator      tween presets + UI animation helpers (ANIMATION_AND_JUICE section 2)
src/server  -> ServerScriptService.Server
  Main.server     boots services: require all, then Init(services) on each, then Start
  Services/
    Net               creates ReplicatedStorage.Remotes, validation + rate limits
    DataService       load/save with session locking (rules below)
    LightingService   applies ART_DIRECTION lighting + event presets
    PlotService       assigns the 6 plots, spawns players on their plot, ThrowSpot CFrame
    LassoService      server-timed meter, distance, zone clamp, Double Lasso pairing
    CatchService      rolls critter + variant per zone, Index updates, starter catch
    PenService        pen contents, income tick, offline income, sell, state push, leaderstats
    ShopService       ropes, pen slots, pen multiplier, zone gates, training tiers, rebirth
    TrainingService   reps, distance-to-post check, Arm Strength
    EventService      Stampede state machine + broadcast
    RewardService     daily streak + playtime gifts
    MonetizationService  pass cache, ONE ProcessReceipt, product grants
    Analytics         onboarding funnel + custom events (AnalyticsService wrappers)
src/client  -> StarterPlayer.StarterPlayerScripts.Client
  Main.client     boots controllers (same Init/Start pattern)
  Controllers/
    UIController, HudController, LassoController, CameraFX, SoundController,
    Haptics, PenVisuals, ShopController, IndexController, RewardsController,
    TutorialController, StampedeController, SettingsController
assets/Map.rbxm  the map, exported from Studio (Workspace.Map right-click > Save to File)
scripts/         publish scripts (see docs/PUBLISHING.md)
~~~
**Important for Rojo:** a Rojo-built place contains **only** what the project file includes. The map must be in assets/Map.rbxm (or built by code) before building or publishing, or it will be missing.

## Coding standards
- Modern Luau: the task library (task.wait, task.spawn, task.delay), never wait() or spawn(); generalized iteration; type annotations on public functions; --!strict where it's practical.
- Every ModuleScript returns one table with Init(services) and/or Start(), plus clearly named public functions.
- Get services with game:GetService. Never use deprecated APIs. **Don't invent APIs.** If you're unsure an API exists, check the Roblox Creator Docs.
- Short, friendly comments explaining WHY. Name every Instance you create.
- No magic numbers: every balance, timing, or tween value comes from GameConfig, or from the UIAnimator presets for animation timing.
- Clean up connections and instances (Destroy on leave, Debris for temporary FX).

## Server authority and security (non-negotiable)
1. The server decides **everything that matters**: power, distance, zone, catches, cash, purchases, rewards, and timers. Clients only send **requests**.
2. **The throw meter is server-timed.** RequestThrowStart (RemoteFunction) records workspace:GetServerTimeNow() and returns it. ReleaseThrow (RemoteEvent) sends **no** power value. The server calculates elapsed = now − start − min(player:GetNetworkPing() × 0.5, 0.25) and power = Meter.PowerAt(elapsed).
3. **Every remote** goes through Net with: a per-player token-bucket rate limit, an exact argument count, type and range checks (reject NaN and infinity), and pcall around handlers.
4. Never trust Instance references or prices from the client. Look up items by string id in GameConfig.
5. Remote list (name: direction, arguments, rate):
   - RequestThrowStart: RemoteFunction, no arguments, 3/s with burst 4
   - ReleaseThrow: client to server, no arguments, 3/s with burst 4
   - ThrowResult: server to client, table {Landing, Distance, Power, Perfect, ZoneId, CritterId, Rarity, Variant, Added, Reason, Coop, Stampede, IsNew}
   - BuyItem: client to server, itemId string (max 32 characters, must match a known item), 4/s
   - TrainRep: client to server, no arguments, 4/s with burst 5
   - ClaimReward: client to server, rewardId string ("Daily" or Gift1–Gift4), 2/s
   - SellCritter: client to server, pen index integer from 1 to 46, 4/s
   - SetAutoThrow: client to server, boolean, 1/s
   - StampedeState: server to all clients, {State, EndsAt}
   - DataUpdated: server to client, full or partial state snapshot
   - Notify: server to client, {Text, Kind}

## DataStore rules (non-negotiable)
- One DataStore ("LassoCritters_PlayerData_v1"), key "player_<UserId>", record shape {Data, Lock, SavedAt}.
- **Session lock with UpdateAsync:** on load, if Lock exists with a different SessionId and is younger than 300 s, cancel (return nil) and retry with backoff (6 tries, 2 s × attempt). Otherwise, write Lock {SessionId = game.JobId (or a GUID in Studio), Time = os.time()}.
- If the load still fails: **kick** with a friendly message in live games. **Never** give empty data that could overwrite a real save. In Studio, warn, use temporary defaults, and **disable saving** for that session.
- Reconcile loaded data with the defaults (add missing fields, never delete).
- Save with UpdateAsync. If the stored lock belongs to another session, **don't overwrite.** Refresh the Lock Time on every autosave, and release the lock on leave.
- Autosave every 90 s (staggered), save and release on PlayerRemoving, and in game:BindToClose save every player in parallel, waiting up to 25 s. Guard against double saves (a Released flag) and overlapping saves (wait for the save in progress).
- If a player leaves while loading, release any lock you took.
- **ProcessReceipt:** exactly one handler, in MonetizationService. It must be idempotent: check GrantedPurchases for the PurchaseId, grant, record the id (keep the last 100), save, and only then return PurchaseGranted. If the player isn't in the server or the data isn't loaded, return NotProcessedYet.

## Visual and feel bar
Nothing ships "programmer-art plain." Every UI element uses UIStyle (rounded corners, UIStroke, UIGradient, drop shadow, FredokaOne) and UIAnimator (hover/press bounce, pop-in). Every player action gets feedback within 100 ms: sound, motion, and visuals. Follow docs/ART_DIRECTION.md and docs/ANIMATION_AND_JUICE.md exactly. Check your work against the concept images with screen_capture when MCP is available.

## Safety and Roblox rules
- Kid-friendly: no violence or gore, no scary content, no real-world brands or copyrighted characters, music, or names.
- **No paid random items, no paid luck, no "server luck" products.** All randomness is free. (If this ever changes, Roblox's paid random items policy requires every outcome and its exact odds shown before purchase.)
- No reward-driven media feeds (autoplay or infinite-scroll video for rewards).
- No off-platform links or payments. Only Roblox passes and developer products.
- Free models: never insert one without listing and checking every Script inside it. Prefer Roblox's AI generation tools or building from parts.
- Never ask for, store, or print the owner's Roblox password, cookie, or API key.

## Publishing rules
- You MAY run the publish script with **versionType=Saved** whenever a phase passes testing. This saves a version on Roblox but doesn't release it to players.
- You MUST **ask the owner and wait for a clear "yes, publish"** before any **versionType=Published** release.
- The API key comes only from the ROBLOX_API_KEY environment variable. Never write it into files, commits, logs, or chat.
- If Studio MCP is connected, the owner's signed-in Studio session can also publish (File → Publish to Roblox). The Studio MCP tool list in Roblox's docs has no publish tool, so ask the owner to click it.
- Before a Rojo-build publish, make sure assets/Map.rbxm is up to date. The Open Cloud place API does not update unions (PartOperation), EditableImage, EditableMesh, SurfaceAppearance, or BaseWrap instances, so after changing those, publish from Studio instead.

## Definition of done (every phase)
- [ ] Every feature in the phase works, and its acceptance tests in PHASES.md pass.
- [ ] No red errors or warnings from your code in Output during a 5-minute play session.
- [ ] Multiplayer tested (2–3 clients) when the phase touches shared or server state.
- [ ] Works on a phone-size emulator (Test → Device), with tap targets at least 48 px.
- [ ] All numbers come from GameConfig. No client-trusted values.
- [ ] Visuals and animations meet the ART and JUICE docs for everything added.
- [ ] You recorded results, actual blockers, and any launch approval required.
