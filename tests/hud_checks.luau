-- HUD layout rules on real device sizes (pure math; see shared/HudLayout).
local HudLayout=require(shared.HudLayout)
local devices={
	{"Phone",667,375},{"Phone",844,390},{"Phone",932,430},{"Phone",740,360},{"Phone",800,360},
	{"Tablet",1024,768},{"Tablet",1180,820},{"Tablet",1366,1024},
	{"Desktop",1366,768},{"Desktop",1920,1080},{"Desktop",1280,720},
}
for _,d in devices do
	local mode,w,h=d[1],d[2],d[3]
	assert(HudLayout.ModeFor(w,h,mode~="Desktop")==mode,"mode for "..w.."x"..h)
	local layout=HudLayout.Compute(w,h,mode)
	local problems=HudLayout.Problems(layout,w,h)
	assert(#problems==0,mode.." "..w.."x"..h..": "..table.concat(problems,"; "))
end
print("PASS HUD keeps the thumbstick and jump zones clear, no overlaps, 40-96 px tap targets on 11 screen sizes")
