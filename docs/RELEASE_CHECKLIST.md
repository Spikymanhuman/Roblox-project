# Lasso Critters! release checklist (prepared Dec 12, 2026)

Build: build/LassoCritters.rbxl (binary) / build/LassoCritters-upload.rbxlx (what scripts/publish.py uploads). Offline checks: 14/14 PASS (build/OFFLINE_CHECKS.txt).

## Changes this pass
- FIX (launch-blocking): DataService.reconcile ran `t.ZonesUnlocked.Meadow = true` inside its recursion, so every real DataStore load errored -> in live servers every player would be kicked ("couldn't load"). Moved to top level. The old mock tests never touched a DataStore (GameId=0), so they missed it.
- Accessibility settings (Reduced motion, Vibration, Sound) now persist: Data.Defaults.Settings, new validated remote SetSetting(name, bool), sent in DataUpdated, applied once on join.
- New tests/datastore_checks.luau with an in-memory UpdateAsync store: save+release on leave, rejoin restore, foreign fresh lock respected (Studio temp data, no overwrite), stale lock takeover + reconcile, lost lock refuses save + kicks, BindToClose saves all.
- selene.toml (roblox std); selene: 0 errors, 0 warnings. GameConfig asserts now carry messages.
- tools/export_map.luau: offline (Lune) replacement for Studio "Save to File" of Workspace.Map. Re-exported assets/Map.rbxm (byte-identical to handoff map; 868 instances, 6 plots, no scripts/unions).

## Upload (needs ROBLOX_API_KEY — not present on the box)
1. Back up the current place: Studio > open place 8346597761 > File > Save to File As (backups/). (Old versions also stay restorable in Version History.)
2. `python3 scripts/publish.py --backup-place backups/<file>.rbxl --studio-map-exported` -> Saved version N. Verify in Version History.
3. Published release only after the owner's "yes, publish": `--type Published` (types PUBLISH at the prompt).

## Creator Dashboard (no Open Cloud API can do these; Universe.visibility is output-only)
- Maturity & Compliance questionnaire, target "Minimal": violence none (lasso only catches cute critters, no damage/death/blood); no blood/gore; no fear/horror; no crude humor; no romantic/sexual content; no alcohol/drugs/tobacco; no gambling (all randomness free; no paid random items; no real-money or Robux wagering); no strong language; no references to real-world religion/politics/sensitive events; social: free-form chat only via Roblox's built-in TextChatService (no custom text inputs, no off-platform links); no paid random items; no in-experience purchases enabled at launch (all IDs 0).
- Audience: Manage Audience -> all eligible ages; resolve any listed requirements (2-step verification, content rating, ID/age checks). Don't pay any optional Robux fee without the owner's OK.
- Privacy: Configure -> Privacy/Audience -> Public (only after a Published version exists).
- Server size: 6 players max.
- Icon 512x512 and 3–10 thumbnails 1920x1080 (screenshots of hub, throw, reveal, shop, stampede; original art only — concept/ images can guide).
- Description (draft): "Swing your lasso, time the PERFECT throw and catch adorable critters! Fill your pen, earn cash, upgrade ropes, unlock Whisper Forest and Dusty Dunes, and team up with friends for a Double Lasso during the wild Stampede! Collect every critter in the Index."
- Genre: Simulation. Devices: Computer, Phone, Tablet, Console.

## Still needs Studio (not verifiable offline)
Real play session (0 errors in Output), 2–3 client multiplayer/Double Lasso, phone/tablet/console layouts, live DataStore rejoin test, visual match to concept art, performance with 6 players + Stampede.

## v3 fix pass (Dec 12, 2026, ~9:12 AM CT) — Saved & Published as version 3
- Mobile HUD: new shared/HudLayout (pure, unit-tested). On touch, nothing sits in the left 40% x bottom 45% (thumbstick) or near the jump button. THROW is 80 px and sits left of jump. Shop/Index/Rewards/Rebirth/Settings collapse behind one MENU button (a 2-column dropdown in the top half). Buttons are 44-56 px. Desktop/console keeps a left-edge stack. Re-layout runs when the screen size or input type changes.
- World text: signs use SurfaceGuis painted on planks (no floating billboards) with MaxDistance fades. Gate arches carry the zone name and price. You see only your own lane's signs, and only the next locked gate. The floating TRAIN label is gone. The pen "+N more" bubble is small and only shows near the pen.
- Map: tools/build_map.py v3 adds continuous concentric ground rings (no void), clean throw lanes, decor in the gaps, a toy palette, a barn, pond, windmill, yard and paths, and hills/mesas that sit on the ground. Lighting Technology = Future. Previous map: backups/Map.v2-published.rbxm.
- Previews: release/previews (tools/render_map.py, tools/render_hud.py).
