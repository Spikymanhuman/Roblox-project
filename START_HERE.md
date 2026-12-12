# Lasso Critters! · local developer setup

For current scope and release instructions, read [START_WITH_GROK.md](START_WITH_GROK.md) first.

## What’s in this build

The first playable loop is implemented: time a lasso throw, catch a critter, put it in a pen, earn cash, upgrade your rope or ranch, and reach a new zone. Six ranch plots face separate lanes in **Sunny Meadow, Whisper Forest, and Dusty Dunes**. There are 30 entries across the planned catalog, including 15 across the three launch zones. Snowy Peaks, Volcano Ridge, and Candy Clouds stay marked as later content.

It includes server-timed throws, free rarity and variants, the guaranteed starting sheep, a pen and income, shop and training, the Index, rewards, rebirth, a Stampede with a visual herd, and Double Lasso bonus catches. The Rojo kit has the original design docs, concept art, and source. Every paid product stays **Coming soon** until you supply the real Roblox IDs. No paid luck or random products are enabled.

**This is a first playable build, not a finished release.** The place builds to both Roblox formats, the scripts compile, and offline Luau checks exercise key server behavior. Roblox Studio rendering, real multiplayer, mobile controls, live saves, and payments have not been tested. Some final art, animation, accessibility and audio details remain: the critters are original built-from-parts models; there is a rope animation but no uploaded R15 animation or custom ranch soundtrack; the accessibility toggles apply for the current session. No Roblox version was saved or published.

## Open the build later, if needed

On a Windows PC or Mac, install [Roblox Studio](https://create.roblox.com/docs/studio/setup). Extract the entire ZIP, then in Studio choose **File → Open from File** and select **build/LassoCritters.rbxl**. This is a local copy. Opening it does not change the existing experience. No Rojo or publish key is needed just to open a built place. Keep a backup through **File → Save to File As**.

## Rojo setup for editing

1. Extract the whole folder. Download **Rojo 7.7.1** for your PC from [the official release](https://github.com/rojo-rbx/rojo/releases/tag/v7.7.1). Most Windows PCs use the x86_64 ZIP; use aarch64 on ARM. Extract the executable to a local tools folder.
2. Open PowerShell there. Run `.\rojo.exe --version` and `.\rojo.exe plugin install`. Restart Roblox Studio. The matching Rojo button will appear under Plugins. If you put Rojo on PATH or install it with Rokit (`rokit install` from the project folder), the command is just `rojo`.
3. Open the extracted project folder in PowerShell. Run `rojo serve` (or give the full path to your downloaded `rojo.exe`). Open the **local** built place in Studio, then **Plugins → Rojo → Connect**. Do not sync into the existing private place before backing it up.
4. Studio MCP is optional for Rojo. To enable it for a compatible assistant on the same computer, see [Roblox’s Studio MCP setup](https://create.roblox.com/docs/studio/mcp): Assistant → … → Manage MCP Servers → Enable Studio as MCP server. A green indicator confirms a connection; enabling the switch alone does not attach this chat.

## Prepare a backup and a Saved draft

- Copy the included `.env.example` to `.env` if needed. It contains only the universe and place IDs. Do not put a key in that file.
- Prefer signed-in Studio. The earlier Roblox key is disabled; do not use the old key or its Desktop copy. If using Open Cloud, load a fresh restricted key through a trusted local secret mechanism into `ROBLOX_API_KEY`. Do not show it in a command, chat, source file, or output.
- Before any upload, save a separate copy of the existing Roblox place and export the intended current map from **Workspace → Map → Save to File** to `assets/Map.rbxm`. Preserve any edits in the existing place. Rojo replaces the whole uploaded version.
- Run `python tests/run_checks.py` with Rojo 7.7.1, `luau` and `luau-compile` on PATH; check Studio play mode separately. `rojo build -o build/LassoCritters.rbxl` creates the local binary place.
- When the backup and map export are actually done, `python scripts/publish.py --backup-place "<path-to-backup.rbxl>" --studio-map-exported` defaults to **Saved**; without credentials, `python scripts/publish.py --build-only` only builds locally. Verify any Saved upload in the place’s Version History.
- Saved does not change what players get. Wait for the owner's approval of this exact version before a Published release, and verify audience eligibility separately.

## Verification notes for whoever runs Studio

You don’t have to playtest this yourself. These are handoff steps for a developer or collaborator who can use Studio:

1. Play the **local copy**. You should spawn on a ranch deck. In **View → Output**, expect `[Lasso Critters!] Server ready (13 services, 30 critters).` and `[Lasso Critters!] Client ready (13 controllers).` Report any red error. A local place uses temporary data. Studio with API access uses a separate test store rather than live player saves.
2. Try E, gamepad RT/R2, or the gold THROW button. Hold it, then release in the green. The first catch should be a Normal Puffball Sheep, producing $1/s. A Perfect should throw farther, and locked zones should stop a throw. Try the shop, the bale, and a daily claim.
3. In the Command Bar: `local c=require(game.ReplicatedStorage.Shared.GameConfig); print(#c.Critters,c.CritterById.SunnyGoat.CashPerSecond)`. Expect `30 50`.
4. In Studio’s test tools, run 2–3 clients. Check that each has a separate ranch, nearby pens render, and two simultaneous Perfects can trigger Double Lasso. Test the small-phone device layout and a Stampede. Set the private place’s player cap to 6 in Roblox before launch.
5. Back up the place and map before swapping versions. Keep the original ZIP until the new build is confirmed.

## Design choices

Income applies rarity and variant exactly once. Reaching exactly 90 or 180 studs counts toward the next zone only if it’s unlocked; otherwise the throw stops at its boundary. The reveal tells the player why. The starter sheep stays guaranteed even if the player’s first throw occurs during a Stampede. The preview avoids unsafe free models, live purchases, and off-platform links in the game.
