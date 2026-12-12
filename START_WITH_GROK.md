# Lasso Critters! — developer handoff
Snapshot: December 12, 2026. Start from this codebase; do not make a new game or discard the existing build.

## What the owner wants now
Finish the Roblox game from the supplied specs and launch it publicly, aiming for all eligible ages. Use the phase checklist to organize work, but do not stop after each phase to ask the owner to test or say “next.” Do the implementation and testing yourself where tools permit. Keep updates short. Ask the owner only for a necessary account action, genuinely missing input, spending approval, or the final authorization to publish.

## First actions
1. Read `AGENTS.md`, then `docs/GAME_SPEC.md`, `docs/ART_DIRECTION.md` and the five `concept/` images, `docs/ANIMATION_AND_JUICE.md`, `docs/PHASES.md`, and `docs/PUBLISHING.md`. Older phase prompts are reference only; this handoff supersedes old setup and testing logistics.
2. Check whether you can actually use Roblox Studio on Windows or macOS through a desktop session or Studio MCP. If not, continue with source, offline verification, and release preparation. Report the exact missing access rather than asking the owner to paste credentials or claiming success.
3. Open `build/LassoCritters.rbxl` locally in Studio when available. This does not change Roblox. The editable Rojo project is in `src/` with `default.project.json` and `assets/Map.rbxm`. See `START_HERE.md` for commands and expected output. Use these files as the source of truth, not just the binary.
4. Compare existing code against the 12 phase acceptance checklists. Fix gaps and test outcomes, rather than rebuilding features that already work. Keep Studio-only gaps clearly separate from failures found offline.

## Starting state and remaining work
| Phases | Already implemented or verified | Next work |
|---|---|---|
| 00–01 | Rojo skeleton and 36 scripts compile; config, load/boot, remotes and a few gameplay paths passed mocked checks. | Real Studio/API integration: DataStore session locks, saves after rejoin and shutdown, failure to load, and validation. Never point tests at live player data. |
| 02–05 | Six ranch plots and three MVP zones; 30 catalog entries, 15 launch critters; timed throws, first sheep, pens, income, gear, gates, training. | Studio-play the full loop. Check mouse/keyboard, controller and mobile controls. Compare the ranch, critters and rope/reveal animation to the concept art; improve art, sound and feel per specs. |
| 06–08 | HUD, shop, tutorial, index and rewards; Stampede, Double Lasso and rebirth are in the build. | Device-safe layouts, full tutorial and co-op tests, persisted accessibility settings, and the remaining audio/animation polish. No uploaded R15 animation or original soundtrack is in this snapshot. Keep Snowy Peaks, Volcano Ridge and Candy Clouds as future content, as the launch spec directs. |
| 09–10 | Monetization code exists with every product/pass ID set to 0; no live payments. | Leave paid items off until the owner supplies approved IDs and receipt behavior is verified. Check six-player performance, saves, motion/audio settings, and zero project errors in Studio. |
| 11 | Place file and draft-upload helpers are packaged. No saved or published upload has been made. | Prepare icon, thumbnails, description, and content-rating answers for the actual release build; back up/export, verify a Saved version, and obtain live approval. |

`build/OFFLINE_CHECKS.txt` is a recorded run, not a Studio test. It covers a subset of server behavior using a mock engine and does not prove real multiplayer, mobile device rendering, production saves, marketplace receipts, or final polish.

## Upload and public launch
- Existing Roblox experience: **Lasso Critters!**, universe **3193921418**, start place **8346597761**. The Creator Dashboard was verified signed in to the right game. At handoff, the experience is **private** with only its old place version. **Do not make the old place public.** Another assistant's browser sign-in does not transfer with these files.
- Before any upload, back up the existing Roblox place and protect any existing Studio edits. Export the intended current `Workspace.Map` to `assets/Map.rbxm` before building. Preserve the original copy separately. Rojo uploads replace the whole place.
- Prefer a signed-in Studio session. The old publish key was disabled; never reuse, ask for, or re-enable it, including any old Desktop copy. Never request a Roblox password, cookie, key, or security code in chat. If Open Cloud is needed, have the owner use a new short-lived key limited to this experience, supplied only through a trusted secret mechanism to `ROBLOX_API_KEY`. Don't create or broaden a key silently.
- A **Saved** upload is authorized as a draft and can be verified in Version History. Players cannot play that Saved version in the Roblox app until it is **Published**. Show the owner the exact verified build and wait for a clear **“yes, publish”** before releasing that build live or changing public access.
- The dashboard showed the account age check complete. For players under 16, 2-step verification, a content rating, and review still need attention. Verify current eligibility in [Manage Audience](https://create.roblox.com/dashboard/creations/experiences/3193921418/audience-reach) and the [official release requirements](https://create.roblox.com/docs/production/publishing/publish-games-and-places#release-requirements). The optional Robux fee does not unblock the place upload. Do not spend anything without the owner's explicit approval.
- The server decides cash, catches, rewards and purchases. Keep the game kid-friendly; no paid luck or random rewards, off-platform links, or unreviewed free-model scripts. Turn on no live purchases as part of this handoff.

## What to return
Return the updated source and local place build, what you personally verified, any remaining blockers, and the saved version number if one was actually verified. Once approved and launched, verify the new version and audience availability before sending the play link.
