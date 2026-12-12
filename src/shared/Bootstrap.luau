--!strict
-- Two-pass startup: every module is required before any Init, and all Init calls finish before Start.
type Registry = { [string]: Lifecycle }
type Lifecycle = { Init: ((Registry) -> ())?, Start: (() -> ())? }

local Bootstrap = {}

function Bootstrap.Run(container: Instance, orderedNames: { string }): Registry
	local registry: Registry = {}
	for _, name in orderedNames do
		assert(not registry[name], "Duplicate startup entry: " .. name)
		local child = container:FindFirstChild(name)
		assert(child and child:IsA("ModuleScript"), ("Missing ModuleScript %s.%s"):format(container:GetFullName(), name))
		local module = require(child) :: Lifecycle
		assert(type(module) == "table", name .. " must return a table")
		assert(module.Init or module.Start, name .. " must declare Init or Start")
		registry[name] = module
	end
	for _, name in orderedNames do
		local init = registry[name].Init
		if init then
			init(registry)
		end
	end
	for _, name in orderedNames do
		local start = registry[name].Start
		if start then
			start()
		end
	end
	return registry
end

return table.freeze(Bootstrap)
