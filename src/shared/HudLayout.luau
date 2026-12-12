--!strict
-- Pure HUD layout math (no Roblox APIs) so it can be unit-tested and previewed offline.
-- Coordinates are pixels inside the HUD's safe area (ScreenInsets = CoreUISafeInsets), origin top-left.
--
-- Touch rules (Roblox default touch controls):
--   * the dynamic thumbstick lives in the bottom-left: keep the left 40% x bottom 45% completely clear;
--   * the jump button sits bottom-right: small screens (short side <= 500) ~70 px at (W-95, H-90),
--     large screens ~120 px at (W-170, H-210). We keep a margin around it.
--   * secondary screens (Shop, Index, Rewards, Rebirth, Settings) collapse behind one MENU button.
local HudLayout = {}

export type Rect = {X: number, Y: number, W: number, H: number}
export type Mode = "Phone" | "Tablet" | "Desktop"
export type Layout = {
	Mode: Mode,
	Scale: number,
	Collapsed: boolean, -- true: menu items live in the MENU dropdown
	Rects: {[string]: Rect},
	Thumbstick: Rect?, -- keep-out zones (touch only)
	Jump: Rect?,
}

HudLayout.MenuItems = {"Shop", "Index", "Rewards", "Rebirth", "Settings"}
-- Always-on HUD pieces that must never overlap each other.
HudLayout.Persistent = {"Cash", "Strength", "Pen", "Hint", "Throw", "Train", "Auto", "Meter", "Stampede"}

local function rect(x: number, y: number, w: number, h: number): Rect
	return {X = math.floor(x + .5), Y = math.floor(y + .5), W = math.floor(w + .5), H = math.floor(h + .5)}
end

function HudLayout.ModeFor(width: number, height: number, touch: boolean): Mode
	if not touch then return "Desktop" end
	return if math.min(width, height) <= 500 then "Phone" else "Tablet"
end

function HudLayout.Compute(width: number, height: number, mode: Mode): Layout
	local W, H = width, height
	local short = math.min(W, H)
	local r: {[string]: Rect} = {}
	local u: number
	local thumb: Rect? = nil
	local jump: Rect? = nil
	if mode == "Phone" then
		u = math.clamp(short / 390, .85, 1.1)
		jump = rect(W - 95 - 8, H - 90 - 8, 70 + 16, 70 + 16)
	elseif mode == "Tablet" then
		u = math.clamp(short / 640, 1, 1.3)
		jump = rect(W - 170 - 10, H - 210 - 10, 120 + 20, 120 + 20)
	else
		u = math.clamp(short / 720, .85, 1.25)
	end
	if mode ~= "Desktop" then
		thumb = rect(0, H * .55, W * .40, H * .45)
	end
	local m = math.floor(10 * u)
	local touch = mode ~= "Desktop"
	local tap = if mode == "Phone" then 44 * u else 50 * u -- tappable height, ~44-56 px

	-- Top-left: cash + arm strength.
	r.Cash = rect(m, m, 136 * u, 48 * u)
	r.Strength = rect(m + 4, m + 48 * u + 4, 104 * u, 20 * u)

	-- Top-right: pen capacity (+ the MENU button on touch).
	if touch then
		r.MenuToggle = rect(W - m - tap, m, tap, tap)
		r.Pen = rect(W - m - tap - 8 - 112 * u, m + 2, 112 * u, tap - 4)
		-- Dropdown: two columns under the MENU button, right-aligned, top half of the screen only.
		local cw, gap = 108 * u, 6
		local top = m + tap + 8
		for i, name in HudLayout.MenuItems do
			local row = (i - 1) // 2
			local col = (i - 1) % 2 -- 0 = left column, 1 = right column
			local x = W - m - (2 - col) * cw - (1 - col) * gap
			r[name] = rect(x, top + row * (tap + gap), cw, tap)
		end
		r.MenuPanel = rect(W - m - 2 * cw - gap - 6, top - 6, 2 * cw + gap + 12, 3 * (tap + gap) + 6)
	else
		r.Pen = rect(W - m - 128 * u, m, 128 * u, 48 * u)
		r.Settings = rect(W - m - 48 * u, m + 48 * u + 8, 48 * u, 48 * u)
		-- Desktop/console: a tidy vertical stack on the left edge, vertically centred.
		local count, bh, gap = 4, 48 * u, 8
		local top = H * .5 - (count * bh + (count - 1) * gap) / 2
		for i, name in {"Shop", "Index", "Rewards", "Rebirth"} do
			r[name] = rect(m, top + (i - 1) * (bh + gap), 124 * u, bh)
		end
	end

	-- Bottom-right action cluster: THROW sits just left of the jump button on touch.
	if mode == "Phone" then
		local size = 80 * u
		local j = jump :: Rect
		r.Throw = rect(j.X - 6 - size, H - 14 - size, size, size)
		r.Train = rect(W - m - 100 * u, j.Y - 8 - tap, 100 * u, tap)
		r.Auto = rect(r.Throw.X - 8 - 100 * u, H - 14 - tap, 100 * u, tap)
	elseif mode == "Tablet" then
		local size = 104 * u
		local j = jump :: Rect
		r.Throw = rect(j.X - 8 - size, H - 36 - size, size, size)
		r.Train = rect(j.X + j.W - 120 * u, j.Y - 10 - tap, 120 * u, tap)
		r.Auto = rect(r.Throw.X - 10 - 112 * u, H - 36 - tap, 112 * u, tap)
	else
		local size = 108 * u
		r.Throw = rect(W - m - 8 - size, H - m - 8 - size, size, size)
		r.Train = rect(r.Throw.X, r.Throw.Y - 10 - 48 * u, size, 48 * u)
		r.Auto = rect(r.Throw.X - 12 - 112 * u, H - m - 8 - 48 * u, 112 * u, 48 * u)
	end

	-- Centre column: hint, event banner, power meter.
	if touch then
		-- Centre column never reaches the cash pill or the MENU dropdown column.
		local menuLeft = r.MenuPanel.X
		local room = 2 * math.min(W * .5 - (r.Cash.X + r.Cash.W) - 10, menuLeft - 8 - W * .5)
		local hw = math.min(W * .40, 380 * u, room)
		r.Hint = rect(W * .5 - hw / 2, m, hw, 30 * u)
		local sw = math.min(W * .40, 340 * u, room)
		r.Stampede = rect(W * .5 - sw / 2, m + 30 * u + 6, sw, 34 * u)
		-- Meter: just above-left of THROW, right of the thumbstick zone, below the MENU dropdown.
		local left, right = W * .42, r.Throw.X - 10
		r.Meter = rect(left, math.max(H * .58, r.MenuPanel.Y + r.MenuPanel.H + 8), right - left, 32 * u)
	else
		local mw = math.min(W * .42, 620 * u)
		r.Meter = rect(W * .5 - mw / 2, H - m - 8 - 40 * u, mw, 34 * u)
		local hw = math.min(W * .40, 520 * u)
		r.Hint = rect(W * .5 - hw / 2, r.Meter.Y - 10 - 34 * u, hw, 34 * u)
		local sw = math.min(W * .36, 420 * u)
		r.Stampede = rect(W * .5 - sw / 2, m, sw, 40 * u)
	end
	-- Transient popups (may cover the HUD briefly, but never the thumbstick or jump).
	local tw = math.min(W * .5, 430)
	r.Toast = rect(W * .5 - tw / 2, r.Stampede.Y + r.Stampede.H + 8, tw, 46)
	local rw = math.min(W * .56, 540 * u)
	local rh = if mode == "Phone" then 92 * u else 116 * u
	r.Reveal = rect(W * .5 - rw / 2, math.max(r.Toast.Y + 4, H * .2), rw, rh)

	return {Mode = mode, Scale = u, Collapsed = touch, Rects = r, Thumbstick = thumb, Jump = jump}
end

function HudLayout.Overlaps(a: Rect, b: Rect): boolean
	return a.X < b.X + b.W and b.X < a.X + a.W and a.Y < b.Y + b.H and b.Y < a.Y + a.H
end

-- Returns a list of human-readable problems (empty = clean).
function HudLayout.Problems(layout: Layout, width: number, height: number): {string}
	local out = {}
	local r = layout.Rects
	local interactive = {"Throw", "Train", "Auto"}
	for _, name in HudLayout.MenuItems do table.insert(interactive, name) end
	if layout.Collapsed then table.insert(interactive, "MenuToggle") end
	local everything = table.clone(HudLayout.Persistent)
	for _, name in interactive do if not table.find(everything, name) then table.insert(everything, name) end end
	if layout.Collapsed then table.insert(everything, "MenuPanel") end
	table.insert(everything, "Toast"); table.insert(everything, "Reveal")
	for _, name in everything do
		local a = r[name]
		if not a then table.insert(out, name .. " missing"); continue end
		if a.X < 0 or a.Y < 0 or a.X + a.W > width or a.Y + a.H > height then table.insert(out, name .. " off-screen") end
		if layout.Thumbstick and HudLayout.Overlaps(a, layout.Thumbstick :: Rect) then table.insert(out, name .. " covers the thumbstick zone") end
		if layout.Jump and HudLayout.Overlaps(a, layout.Jump :: Rect) then table.insert(out, name .. " covers the jump button") end
	end
	local solid = table.clone(HudLayout.Persistent)
	table.insert(solid, if layout.Collapsed then "MenuToggle" else "Settings")
	if not layout.Collapsed then for _, n in {"Shop", "Index", "Rewards", "Rebirth"} do table.insert(solid, n) end end
	for i = 1, #solid do
		for j = i + 1, #solid do
			if HudLayout.Overlaps(r[solid[i]], r[solid[j]]) then table.insert(out, solid[i] .. " overlaps " .. solid[j]) end
		end
	end
	if layout.Collapsed then
		-- The open dropdown must not collide with the action cluster or the meter.
		for _, name in HudLayout.MenuItems do
			for _, other in {"Throw", "Train", "Auto", "Meter", "Pen", "MenuToggle", "Hint", "Stampede"} do
				if HudLayout.Overlaps(r[name], r[other]) then table.insert(out, name .. " (menu) overlaps " .. other) end
			end
		end
	end
	local minTap = if layout.Mode == "Desktop" then 36 else 40
	for _, name in interactive do
		local a = r[name]
		if a and math.min(a.W, a.H) < minTap then table.insert(out, name .. " tap target too small") end
		if a and layout.Mode == "Phone" and a.H > 96 then table.insert(out, name .. " too large for a phone") end
	end
	return out
end

return HudLayout
