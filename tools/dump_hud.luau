-- luau tools/dump_hud.luau : prints HUD rects as JSON lines for tools/render_hud.py
local HudLayout = require("../src/shared/HudLayout")
local shots = {{"phone_844x390", 844, 390, "Phone"}, {"phone_667x375", 667, 375, "Phone"}, {"tablet_1180x820", 1180, 820, "Tablet"}, {"desktop_1920x1080", 1920, 1080, "Desktop"}}
for _, s in shots do
	local l = HudLayout.Compute(s[2], s[3], s[4])
	local parts = {}
	for name, r in l.Rects do table.insert(parts, string.format('"%s":[%d,%d,%d,%d]', name, r.X, r.Y, r.W, r.H)) end
	local function z(r) return if r then string.format("[%d,%d,%d,%d]", r.X, r.Y, r.W, r.H) else "null" end
	print(string.format('{"name":"%s","w":%d,"h":%d,"mode":"%s","collapsed":%s,"thumb":%s,"jump":%s,"rects":{%s},"problems":%d}',
		s[1], s[2], s[3], s[4], tostring(l.Collapsed), z(l.Thumbstick), z(l.Jump), table.concat(parts, ","), #HudLayout.Problems(l, s[2], s[3])))
end
