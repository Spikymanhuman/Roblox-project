# ANIMATION_AND_JUICE: the polish spec
"Juice" is the extra motion, sound, and feedback that makes every action feel amazing. **Astra:** build one reusable client module, **UIAnimator** (ReplicatedStorage.Shared.UIAnimator), and one **CameraFX** controller, and use them everywhere. Don't scatter one-off tweens through the code.

All tweens use TweenService. "Back Out" means EasingStyle.Back with EasingDirection.Out, and so on.

---

## 1. Tween presets (name → TweenInfo)
| Preset | Time | Style | Direction | Used for |
|---|---|---|---|---|
| Snap | 0.08 s | Quad | Out | button press down |
| Pop | 0.35 s | Back | Out | panels and cards appearing, button release |
| PopOut | 0.18 s | Quad | In | panels closing |
| Smooth | 0.25 s | Sine | InOut | colour/transparency fades |
| Slide | 0.4 s | Quint | Out | side panels sliding in |
| Bounce | 0.6 s | Bounce | Out | landing badges, "NEW!" stamps |
| Elastic | 0.7 s | Elastic | Out | reveal banner title punch |
| Float | 1.6 s | Sine | InOut, repeat −1, reverses | idle bobbing, glowing loops |
| CountUp | 0.6 s | Quart | Out | number counters |

## 2. The UIAnimator module: required functions and exact behaviour
| Function | Behaviour |
|---|---|
| **BindButton(button)** | Adds a UIScale. Hover: scale 1.06 (Smooth, 0.12 s). Press: scale 0.92 (Snap). Release: scale 1.0 (Pop). Plays the "click" sound. Disabled state: scale 1.0, Saturation shown via greyscale gradient, no hover. Returns a cleanup function. |
| **PopIn(gui)** | Starts at UIScale 0.6 and, if it's a CanvasGroup, GroupTransparency 1. Tweens to scale 1.0 (Pop) and transparency 0 (Smooth). |
| **PopOut(gui, destroyAfter?)** | Scale 1.0 → 0.8 and transparency → 1 (PopOut), then sets Visible false (or destroys). |
| **Punch(gui, amount = 0.12)** | Scale 1 → 1 + amount (0.06 s Quad Out) → 1 (Pop). Used when a counter receives cash. |
| **Shake(gui, px = 6, time = 0.3)** | Position jitter ±px with 12 Hz decay. Used for "not enough cash." |
| **CountUp(label, from, to, formatter)** | Tweens a NumberValue (CountUp preset) and writes formatter(value) to the label on Changed. Interrupting a running count retargets smoothly from the current value. |
| **FlyTo(fromScreenPos, targetGui, iconImage, count = 8)** | Spawns count icons (36 px) at fromScreenPos with a random spread of ±60 px (0.15 s Quad Out). Then each flies to targetGui's centre over 0.45–0.6 s (Quad In), staggered 0.03 s apart. The icon shrinks to 0.6 scale on arrival, then calls Punch(target) and plays a "coin tick" sound (pitch rising 1.0→1.3 across icons). |
| **Toast(text, color, duration = 2.2)** | A pill slides down from the top (Slide, offset −80 px → 0), holds, then fades (PopOut). Max 3 stacked, each 8 px apart. |
| **Loop(gui, props, time = 1.6)** | Float-style infinite yoyo tween. Returns a stop function. |
| **Shine(gui)** | A white diagonal gradient bar sweeps across the element (UIGradient Offset −1 → 1 over 0.6 s, Quad InOut). Used on rare banners and buy buttons every 3 s when affordable. |
| **Typewriter(label, text, cps = 40)** | Uses MaxVisibleGraphemes for tutorial hints. |

## 3. The lasso throw
**Hold (wind-up):**
- The meter appears with PopIn. The needle position is drawn every RenderStepped frame from the shared meter math and server start time.
- The sweet spot glows: a Loop on its UIStroke Transparency 0.6 ↔ 0 and its UIScale 1.0 ↔ 1.08.
- While held, the character plays a lasso spin animation over the head (an R15 animation; make it with Studio's Animation Editor or the MCP generate_animation tool: "cowboy spinning lasso overhead, loop"). Show a looping rope ring Beam above the hand spinning at 2 revolutions per second.
- The camera FOV eases from 70 to 66 over 0.5 s (Sine Out), giving a focused feel.

**Release:**
- FOV punch: 66 → 78 in 0.08 s (Quad Out), then → 70 over 0.35 s (Back Out).
- Camera shake: 0.15 s, amplitude 0.25° rotation and 0.1 studs, frequency 18 Hz, with linear decay.
- The meter flashes. If the power is PERFECT, show "PERFECT!" text (Elastic punch, scale 0 → 1.2 → 1) in Sunflower gold, play a chime with pitch 1.2, and spawn 20 gold sparkles at the needle. Otherwise show "Good" or "Weak" in white or grey.
- Rope arc: a Beam from the right hand attachment to a moving tip attachment. The tip travels along a parabola from the hand to the landing point. Flight time = 0.25 + distance / 400 s (clamped to 0.3–0.9 s), with apex height = distance × 0.25. Beam CurveSize0 and CurveSize1 are set dynamically so the rope sags behind the tip. A Trail on the tip uses the rope colour with Lifetime 0.25.

**Land:**
- Dust puff (Emit 14) plus a ground ring: a flat cylinder that scales 0 → 8 studs over 0.3 s (Quad Out) while transparency goes 0.2 → 1.
- A small camera shake: 0.1 s, amplitude 0.1°.

## 4. The catch moment (the most important 2 seconds)
1. **Hit-stop:** freeze the rope tip for 0.06 s. For Epic+ catches, also briefly ease the camera FOV 70 → 64 over 0.2 s. This gives a slow-mo feel; Roblox can't slow time, so you fake it with the camera and tweens.
2. **Rarity flash:** a full-screen Frame in the rarity colour goes from transparency 0.75 to 1 over 0.35 s (Quad Out). Epic adds a ColorCorrection Brightness pulse of +0.08. Legendary adds +0.15 and a 0.3 s shake at 0.35°.
3. **Burst particles** at the critter, using the emit counts from ART_DIRECTION. Rare+ also gets a shockwave ring.
4. **Critter pop:** the critter model appears at the landing point at scale 0.2, scales to 1.15 (0.25 s Back Out), then settles to 1.0 (0.15 s). A happy hop follows: up 2 studs and down over 0.35 s.
5. **Reveal banner** (top-centre): it slides down (Slide), then the title punches with Elastic. The rarity ribbon colour wipes in left to right over 0.3 s. "NEW!" stamps with Bounce if it's a new Index entry. Variant tag: Golden shines, and Rainbow gets an animated UIGradient rotating 0 → 360 over 2 s. The banner auto-hides after 2.2 s (3.0 s for Epic+).
6. **Fly to pen:** the critter is pulled along the rope back to the player (0.5 s Quad In), then teleports into the pen with a "poof" puff. In the pen it lands with a squash: Y scale 0.8 → 1.0 (0.2 s Back Out).
7. **Income feedback:** a "+$X/s" floating text rises 40 px and fades over 1.0 s. FlyTo sends 6 coin icons into the cash pill.
8. **Sound:** a whoosh on throw, a thud on land, then a rarity stinger (Common pop → Legendary fanfare).
9. **Haptics:** see section 9.

## 5. Pen life (idle animations)
- **Bob:** each critter's body offset tweens Y 0 ↔ 0.25 studs on the Float preset, with a random phase (start delay 0–1.6 s) so they never sync.
- **Wander:** every 3–7 s (random), pick a point inside the pen bounds and turn toward it (0.3 s), then hop there. Each hop is 0.35 s, 1.2 studs high, covering 3 studs, with a squash on landing.
- **Blink:** every 2–5 s, scale the eyes' Y 1 → 0.1 → 1 over 0.12 s (if the eyes are separate parts).
- **Happy:** when the player walks within 10 studs, the nearest critter does a double hop and shows a heart particle (Emit 3).
- **Performance:** run pen animations **on the client only** (the server only stores data). Animate only critters within 120 studs of the camera, and max 24 animated per pen.

## 6. Stampede event
- **Warning (T−30 s):** a banner reading "🐾 STAMPEDE INCOMING! 0:30" with a pulsing scale Loop 1.0 ↔ 1.05. Drums rise in the music, and a distant rumble camera shake (0.05° continuous, ramping up) plays for the last 5 s.
- **Start:** the lighting preset tweens in (ART_DIRECTION §3). The banner turns into a timer. Dust walls spawn at the field edges.
- **Herd:** up to 12 stampede critters run along each lane at 24 studs/s with a fast hop cycle (0.25 s). Each has a coloured Trail (rarity colour), dust kicks (Rate 10), and a Highlight. They are visual only; catches are still rolled on the server.
- **End:** the lighting tweens back. A summary card pops in: "You roped 7 critters! Best: Epic Twilight Fox."

## 7. Rebirth cinematic (about 3 s, skippable after 1 s)
1. The screen goes greyscale (Saturation → −1, 0.4 s) as the camera pulls up and back over the ranch (0.8 s, Quint InOut).
2. A golden light pillar spawns at the player: a Neon cylinder scaling Y 0 → 60 studs with transparency 0.2 → 1, plus 80 gold sparkles.
3. A white flash fades over 0.25 s and colour returns. "REBIRTH x2!" punches in with Elastic, and the new multiplier text counts up.
4. The camera returns (0.6 s Back Out). Pen critters "poof" away, then the first new starter critter pops in.

## 8. Sound design list
Use **only** Roblox-licensed audio from the Creator Store (Audio tab, made by Roblox or licensed), or sounds you made. Keep one SoundService folder and a SoundGroup per category (Music 0.3, SFX 0.7, UI 0.5).
| Event | Sound idea | Pitch / notes |
|---|---|---|
| UI click | soft pop | pitch random 0.95–1.05 |
| Panel open / close | whoosh up / down | |
| Lasso spin | looping rope swish | pitch rises 1.0→1.2 while held |
| Throw | whip whoosh | |
| Perfect | bright chime | 1.2 |
| Land | soft thud + dust | |
| Catch Common → Legendary | pop / sparkle / harp gliss / magic swell / orchestral fanfare | |
| Coin tick | coin clink | rising 1.0→1.3 |
| Not enough cash | soft "bonk" | with the Shake animation |
| Buy | cash register "ka-ching" | |
| Stampede warning | drum roll + horn | |
| Rebirth | choir swell + boom | |
| Music | upbeat country-pop / ukulele loop | volume 0.3, ducks to 0.15 during reveals |

## 9. Haptics
- **Gamepad:** use HapticService. Check IsVibrationSupported and IsMotorSupported(Gamepad1, Large/Small), then SetMotor and reset to 0 after the duration.
  - Throw: Small 0.3 for 0.08 s.
  - Perfect: Large 0.5 for 0.12 s.
  - Legendary catch: Large 1.0 for 0.3 s.
- **Mobile phones:** check the current Roblox docs for mobile haptics support (HapticService / HapticEffect). Use it only if it's officially supported; otherwise skip it. Never fake an API.
- **Settings:** add a "Vibration" toggle that is on by default.

## 10. Accessibility and comfort
Include a "Reduced motion" setting: no camera shake, no FOV punch, half the particles, and no DepthOfField. Respect it in CameraFX and UIAnimator.
