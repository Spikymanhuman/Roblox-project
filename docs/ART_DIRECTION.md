# ART_DIRECTION: the "extremely premium" bar
**Target look:** a stylized, bright, chunky, toy-like world with soft lighting and juicy colour, polished like today's top simulators. Every frame should look good in a TikTok clip.

**Visual targets** (in /concept, generated with AI as mood references; match the vibe, don't copy them exactly):
- concept/01_ranch_hub.jpg: the ranch hub at golden hour with zone bands fading into the distance
- concept/02_lasso_throw.jpg: the throw moment, with a glowing rope arc, motion, and dust
- concept/03_rarity_critters.jpg: critter style and rarity pedestals (Common → Legendary)
- concept/04_ui_mockup.jpg: HUD style, with chunky rounded buttons, thick outlines, and gradients
- concept/05_stampede.jpg: stampede event energy

---

## 1. Style rules
1. **Chunky and readable:** big simple shapes, rounded edges, and no tiny detail. Everything must read on a phone at 6 inches.
2. **Bright but not neon soup:** saturated base colours, soft shadows, and **only rare things glow**. Glow means value.
3. **Rarity always reads by colour:** grey, green, blue, purple, gold, and rainbow. Use it everywhere: banners, card borders, particles, and pen nameplates.
4. **Motion everywhere, subtle:** critters bob, grass sways, clouds drift, and UI breathes. Nothing is ever perfectly still.
5. **Consistent outlines:** UI uses thick dark outlines (#2B1D3A). The 3D world has no outlines, except a Highlight on rare critters.

## 2. Colour palette
| Role | Name | Hex |
|---|---|---|
| Outline / ink | Ink | #2B1D3A |
| Panel base | Cream | #FFF6E5 |
| Panel shade | Sand | #F3DDB3 |
| Primary action | Sunflower | #FFC93C → #FF9F1C (gradient) |
| Positive / buy | Meadow | #7ED957 → #3DBB4E |
| Info / secondary | Sky | #6EC8FF → #3A8DFF |
| Danger / close | Coral | #FF6B6B → #E84545 |
| Premium / Robux | Grape | #B05CFF → #7B3FE4 |
| Cash text | Mint | #4BE3AC |
| Wood | Ranch Wood | #B9804B, dark #7A4E2D |
| Grass | Grass | #8BD45E, dark #5FAE3E |
| Rarity | Common / Uncommon / Rare / Epic / Legendary | #B8C2CC / #5BD45B / #3FA9F5 / #B05CFF / #FFC93C |
| Variants | Giant / Golden / Rainbow | #FF8A3D / #FFD54A / rainbow gradient (#FF5E5E, #FFC93C, #7ED957, #3FA9F5, #B05CFF) |

## 3. Lighting (apply in Studio AND from a server LightingService so it's reproducible)
**Lighting:** Technology = **Future** (set it in Studio Properties; Technology may not be settable from a script, so wrap any script attempt in pcall). Brightness 2.6, ClockTime 15.5, GeographicLatitude 35, Ambient #46465A (70,70,90), OutdoorAmbient #8C8296 (140,130,150), ColorShift_Top #FFECCD (255,236,205), ColorShift_Bottom #000000, EnvironmentDiffuseScale 1, EnvironmentSpecularScale 1, ExposureCompensation 0.15, GlobalShadows true, ShadowSoftness 0.25.

| Effect (child of Lighting) | Properties |
|---|---|
| **Atmosphere** | Density 0.32, Offset 0.15, Color #C7E3FF, Decay #6A8FB5, Glare 0.25, Haze 1.4 |
| **Sky** | SunAngularSize 14, MoonAngularSize 11, StarCount 3000, CelestialBodiesShown true (use a soft stylized skybox from the Creator Store made by Roblox or a trusted creator, or keep the default) |
| **BloomEffect** | Intensity 0.55, Size 24, Threshold 1.4 |
| **ColorCorrectionEffect** "Base" | Brightness 0.03, Contrast 0.12, Saturation 0.18, TintColor #FFFAF2 |
| **SunRaysEffect** | Intensity 0.06, Spread 0.75 |
| **DepthOfFieldEffect** | Enabled true, FarIntensity 0.12, FocusDistance 60, InFocusRadius 80, NearIntensity 0 (turn off for players with "reduced effects" in Settings) |
| **Clouds** (child of Workspace.Terrain) | Cover 0.55, Density 0.6, Color #FFFFFF |

**Event lighting presets** (tween these over 1.5 s with Sine InOut when the event starts and ends):
- **Stampede:** ClockTime 17.6, ColorCorrection TintColor #FFE3C2, Saturation 0.28, Atmosphere Color #FFC8A8, Haze 2.0.
- **Rebirth cinematic:** ColorCorrection Brightness 0.25 → 0, Saturation −1 → 0.18 over 1.2 s.

## 4. World and materials
- **Terrain:** Grass (painted Grass colour #8BD45E), Ground/Sand for paths, and LeafyGrass at the forest edge. Use Terrain decoration (grass) turned ON for that sway. Water only as small ponds.
- **Parts:** SmoothPlastic for toy-like props, **Wood/WoodPlanks** for fences, pens, signs, and the throwing deck, **Slate/Basalt** for Volcano, **Ice/Glacier** for Snowy, and **Neon only for glowing rare FX** (small amounts).
- **Shapes:** bevel edges with wedge or rounded parts. Fences are chunky (0.8-stud posts), with rails slightly irregular for charm.
- **Zone bands:** each zone gets a clear colour shift on the ground plus 3–5 landmark props (Meadow: giant flowers, haybales; Forest: big round trees; Desert: cacti and mesas; Snowy: pines and igloos; Volcano: glowing cracks; Candy: lollipop trees and cloud puffs). Put big floating zone signs at each band edge, with the unlock price on locked gates.
- **Locked zones:** a translucent coloured barrier (ForceField material, Transparency 0.6) with a lock icon BillboardGui and the price.
- **Performance:** turn StreamingEnabled ON, reuse models (clone templates), keep parts per plot under about 400, use MeshParts where possible, and set CastShadow off on tiny props.

## 5. Critters (the stars of the game)
- **Look:** low-poly cute, as in concept/03_rarity_critters.jpg. Round bodies, big head-to-body ratio (1:1), big shiny eyes, tiny legs, pastel or saturated colours, and a soft flat-shaded look.
- **How to make them** (in order of preference):
  1. **Roblox's built-in AI tools:** Studio Assistant / the Studio MCP tools generate_mesh, generate_procedural_model, and generate_material. Prompt with "cute low-poly round [animal], chibi proportions, big eyes, flat pastel colors, game-ready." Keep each critter under about 2–5k triangles.
  2. **Build from parts:** a sphere body, sphere head, cylinder legs, wedge ears, then group into a Model with a PrimaryPart "Root". This is good enough for the MVP.
  3. Creator Store models **only from Roblox or well-known creators**, and **only after checking every child for Scripts** (free models can hide malicious scripts). Never insert a model whose scripts you don't understand.
- **Rig for animation:** each critter Model has a PrimaryPart "Root" (invisible, anchored for pen idle), with the body welded to it. Bobbing and hopping are done by tweening a body offset (see ANIMATION_AND_JUICE). No Humanoid needed.
- **Rarity dressing:** Common has none. Uncommon gets a small sparkle at catch. Rare gets a soft blue Highlight (FillTransparency 1, OutlineTransparency 0.4). Epic gets a purple Highlight plus a slow sparkle ParticleEmitter (Rate 2). Legendary gets a gold Highlight, a halo ring, and a sparkle Rate of 5.
- **Variants:** Golden uses Metal material in #FFD54A (Reflectance 0.15). Giant is Model:ScaleTo(1.8). Rainbow cycles the Highlight colour through the rainbow every 2 s.
- **Nameplate:** a BillboardGui above each pen critter (on hover/near only, to limit clutter) showing the name and the "$X/s" in rarity colour.

## 6. UI style (see concept/04_ui_mockup.jpg)
- **Shapes:** everything rounded. UICorner radius is 12 px for small elements, 18 px for panels, and 0.5 scale for pills and round buttons.
- **Outlines:** UIStroke Thickness 3 (4 on big buttons), Color #2B1D3A, ApplyStrokeMode Border. On text, use UIStroke Thickness 2, Color #2B1D3A, ApplyStrokeMode Contextual.
- **Gradients:** every button and panel header uses a UIGradient, top colour → bottom colour from the palette, Rotation 90.
- **Drop shadow:** a sibling Frame behind each card, Ink #2B1D3A, BackgroundTransparency 0.65, offset +4 px down, same corner radius.
- **Shine:** primary buttons get a white top-half overlay Frame at BackgroundTransparency 0.85 (glassy toy look).
- **Fonts:** titles, numbers, and buttons use **Enum.Font.FredokaOne**. Small labels use **Enum.Font.GothamBold** (or BuilderSans Bold). Use TextScaled with a UITextSizeConstraint (MinTextSize 12, MaxTextSize 48).
- **Icons:** chunky filled icons with a thick dark outline (shop stall, paw book, gift, heart-wings for rebirth, coin with a paw). Make them in an image editor or with an AI image tool, upload them as Decals/Images through Creator Hub, and keep a consistent style. Optional: icon images 256×256 PNG with transparency.
- **Layout and scaling:** design for **phone first** with Scale sizes, UIAspectRatioConstraint on square buttons, and UIScale driven by screen size (for example UIScale = clamp(viewportMinAxis / 720, 0.75, 1.25)). Use **ScreenGui.ScreenInsets = CoreUISafeInsets**, so nothing sits under the notch or the Roblox top bar. Make tap targets at least 48×48 px.
- **Hierarchy:** one ScreenGui per surface (HUD, Panels, Popups, FX) with explicit DisplayOrder (HUD 1, Panels 5, Popups 10, FX 20).
- **Never:** walls of text, tiny fonts, or more than 2 panels open at once.

## 7. VFX language
- **Sparkles:** ParticleEmitter Texture "rbxasset://textures/particles/sparkles_main.dds", LightEmission 1, Size 0.4→0, Lifetime 0.4–0.8, Speed 8–16, SpreadAngle 180,180.
- **Dust:** grey-brown puffs, Size 1.2→2.4, Transparency 0.3→1, Lifetime 0.5–0.9, Drag 4.
- **Rarity burst:** Emit counts of Common 12, Uncommon 18, Rare 26, Epic 36, and Legendary 60 plus a shockwave ring. The colour is the rarity colour.
- **Rope:** a Beam with Width0 0.35, Width1 0.25, Segments 20, FaceCamera true, Texture a rope-like texture if available, colour = rope tier colour, LightEmission 0.2 (0.6 for tier ≥ 5, which glow).

## 8. Audio direction
Upbeat country-pop or ukulele background music with soft volume (0.3), plus "pop" and "boing" foley. All audio must come from **Roblox's licensed audio in the Creator Store** (or audio you made yourself). Don't use copyrighted songs.
