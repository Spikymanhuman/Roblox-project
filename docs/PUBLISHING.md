# PUBLISHING: Let Astra save and publish without your password
**Start with [START_WITH_GROK.md](../START_WITH_GROK.md).** The game already exists; do not recreate it. Prefer signed-in Studio. The old key is disabled. Never give an assistant or anyone else your Roblox password, cookie, or key in chat.

Verified against Roblox's official docs on Dec 12, 2026:
- Places API reference: https://create.roblox.com/docs/cloud/reference/features/places
- Manage API keys: https://create.roblox.com/docs/cloud/auth/api-keys
- Place publishing guide: https://create.roblox.com/docs/cloud/guides/usage-place-publishing

---

## Part 1: The owner's one-time setup (about 10 minutes)
1. **Use the existing experience:** Lasso Critters!, universe `3193921418`, place `8346597761`. Do not create another experience.
2. **Get the IDs:**
   - **Universe ID (experience ID):** Creator Hub → Creations → your experience. It's the number in the URL, .../experiences/**1234567**/... (or use the "Copy Universe ID" menu).
   - **Place ID:** in that experience, open **Places** and click the place. It's the number after /places/ in the URL, for example .../places/**111111**/configure.
3. **Create the API key** at **https://create.roblox.com/dashboard/credentials** (API Keys tab) → **Create API Key**:
   - Name: LASSO_CRITTERS_PLACE_PUBLISH
   - Access Permissions → Select API System → **universe-places** → select **only this experience** → operation **write**. This lets the key upload new place versions, both Saved and Published, through the endpoint below.
   - Leave **Restrict by Experience** ON, so the key works on Lasso Critters only.
   - Security: if your home internet has a fixed IP, add it under **Accepted IP Addresses** (CIDR, for example 203.0.113.5/32). If you don't know or it changes, leave this off; Roblox's docs say that's fine for keys only used locally.
   - Set an **expiration date** (for example 90 days) for extra safety. Make a new key when it expires.
   - Click **Save & Generate key** and **copy the key once**. Roblox's docs say: "The API key string is equivalent to a password for your application."
4. **Store the key as an environment variable on your PC, never in the project folder.** Use a fresh key supplied through a trusted local secret mechanism only. Don't paste the key itself into a terminal command or chat, and don't use the old Desktop copy.
5. **Put the non-secret IDs in .env** (copy .env.example to .env): ROBLOX_UNIVERSE_ID and ROBLOX_PLACE_ID. The .env file is in .gitignore anyway, but **keep the key out of it.**
6. If the key ever leaks (pasted in chat, committed, or screenshotted), **delete it right away** on the API Keys page and make a new one.

**Age or verification requirements for API keys:** I didn't find any in Roblox's API key docs, so none are confirmed. Remember the separate **publishing requirements** for who can see your game: age check for 16+, plus ID or facial verification, 2FA, and Plus or a fee for all ages. See docs/reference/roblox_research_report.md.

---

## Part 2: Publish scripts
The handoff contains `scripts/publish.py` and a PowerShell wrapper `scripts/publish.ps1`. Prefer these existing scripts to running the historical examples below; they enforce backup, map export, the target IDs and live confirmation. The original specification for the workflow follows:

**Inputs**
- ROBLOX_API_KEY: environment variable only. If it's missing, print how to set it and exit with code 1. **Never print the key.**
- ROBLOX_UNIVERSE_ID and ROBLOX_PLACE_ID: read from the environment or from .env in the repo root. Both must be positive integers.
- A type argument (-Type / --type): **Saved** (default) or **Published**.
- **Published requires a confirmation:** the user must type PUBLISH at a prompt, or pass an explicit -Confirm flag that Astra may only use after the owner said yes in chat.

**Steps**
1. Check that rojo is installed (rojo --version). If not, explain how to install it.
2. Check that assets/Map.rbxm exists. Warn if it's older than the last change to the map in Studio (if known).
3. Build: **rojo build -o build/LassoCritters.rbxl** (create build/ if needed; build/ is gitignored).
4. Check the file exists and is larger than 10 KB.
5. Upload with **POST https://apis.roblox.com/universes/v1/{universeId}/places/{placeId}/versions?versionType=Saved** (or Published).
   - Header **x-api-key: <ROBLOX_API_KEY>**
   - Header **Content-Type: application/octet-stream** for a binary .rbxl. Roblox's reference lists the body type as application/xml, which matches an .rbxlx (XML) file. If .rbxl upload returns 400 "Invalid file content," build an .rbxlx instead and send it with Content-Type: application/xml.
   - The body is the raw file bytes. PowerShell: Invoke-RestMethod -Method Post -InFile. curl: --data-binary @build/LassoCritters.rbxl.
6. On **200**, the response is {"versionNumber": N}. Print "Saved version N" or "PUBLISHED version N," plus the Creator Hub link.
7. Friendly errors, by status code from the docs:
   - 400: invalid request or file content
   - 401: API key invalid or expired, or not authorized
   - 403: publish not allowed on this place (check the key's permissions or experience)
   - 404: place or universe doesn't exist (check the IDs)
   - 409: place isn't part of that universe
   - 500: Roblox server error (try again later)
   - Rate limit: 30 requests per minute per key owner.
8. Exit code 0 on success and non-zero on failure. Log to the console only, never to files containing the key.

**Reference curl from the docs** (for testing):
~~~
curl -X POST "https://apis.roblox.com/universes/v1/$ROBLOX_UNIVERSE_ID/places/$ROBLOX_PLACE_ID/versions?versionType=Saved" \
  -H "x-api-key: $ROBLOX_API_KEY" \
  -H "Content-Type: application/octet-stream" \
  --data-binary @build/LassoCritters.rbxl
~~~

**Alternative endpoint (Roblox's newer guide):** PATCH https://apis.roblox.com/assets/v1/assets/{placeId} as multipart form. The request field is {"assetId": placeId, "assetType": "Place", "published": true/false}, and fileContent is the place file. It returns an operation that you poll at GET /assets/v1/operations/{operationId} until done is true. Publishing through this route needs the **universe:publish** permission (save-only needs universe-places:write), and per the docs, **group-owned API keys can't be granted publish**: create the key under your user account. Use this only if the versions endpoint stops working.

---

## Part 3: Rules for Astra (also in AGENTS.md)
- **Saved** uploads: allowed anytime after a phase passes testing. They create a version you can see in Version History but don't change what players get.
- **Published** uploads: **only after the owner says "yes, publish"** in chat for that specific release.
- Never commit, print, or paste the key. Never ask for the owner's password.

## Part 4: Things to know
- **A Rojo build replaces the whole place** with what's in the repo. If the map was changed in Studio but not exported to assets/Map.rbxm, the upload will **lose those changes**. Always export the map first (Workspace.Map → right-click → Save to File → assets/Map.rbxm).
- Per Roblox's publishing guide, the place publishing API doesn't update **EditableImage, EditableMesh, PartOperation (unions), SurfaceAppearance, or BaseWrap** instances. Avoid unions in the map (use regular parts or MeshParts), or publish from Studio after changing them.
- **Group-owned game:** the key is owned by **your** account and works for group games where your role has permission. Keep the key restricted to this experience.
- **Studio is always a backup:** if Studio is open and signed in, File → Publish to Roblox works too. With the Studio MCP connected, Astra can prepare everything, but the Studio MCP tool list in Roblox's docs has no publish button, so you click Publish yourself.
- **Version History:** Creator Hub → your experience → Places → the place → **Version History** lets you roll back a bad publish.
