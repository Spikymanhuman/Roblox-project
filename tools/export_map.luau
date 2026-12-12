-- Extracts Workspace.Map from a built place file into assets/Map.rbxm (Lune; offline replacement for Studio "Save to File").
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")
local source = process.args[1] or "build/LassoCritters.rbxl"
local target = process.args[2] or "assets/Map.rbxm"
local game = roblox.deserializePlace(fs.readFile(source))
local map = game:GetService("Workspace"):FindFirstChild("Map")
assert(map and map:IsA("Model"), "Workspace.Map missing in " .. source)
local count = #map:GetDescendants()
for _, d in map:GetDescendants() do
	assert(not d:IsA("UnionOperation") and not d:IsA("SurfaceAppearance") and not d:IsA("BaseScript"), "Unsupported or scripted instance in map: " .. d:GetFullName())
end
fs.writeFile(target, roblox.serializeModel({ map }))
print(("Exported Workspace.Map (%d descendants, no scripts, no unions) to %s"):format(count, target))
