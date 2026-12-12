--!strict
-- Shared display helpers. Formatting never changes any saved cash values.
local Format = {}
local suffixes = { "", "K", "M", "B", "T", "Qa", "Qi" }

local function finite(value: number): boolean
	return value == value and math.abs(value) < math.huge
end

local function magnitude(value: number): string
	local suffix = 1
	while value >= 1000 and suffix < #suffixes do
		value /= 1000
		suffix += 1
	end
	local places = if suffix == 1 and value >= 10 then 0 else 2
	local factor = 10 ^ places
	value = math.floor(value * factor + 0.5) / factor
	if value >= 1000 and suffix < #suffixes then
		value /= 1000
		suffix += 1
		places = 2
	end
	local formatted = string.format("%." .. places .. "f", value)
	if places > 0 then
		formatted = formatted:gsub("0+$", ""):gsub("%.$", "")
	end
	return formatted .. suffixes[suffix]
end

function Format.Compact(value: number): string
	if not finite(value) then
		return "—"
	end
	return (if value < 0 then "-" else "") .. magnitude(math.abs(value))
end

function Format.Cash(value: number): string
	if not finite(value) then
		return "—"
	end
	return (if value < 0 then "-$" else "$") .. magnitude(math.abs(value))
end

function Format.Income(value: number): string
	if not finite(value) then
		return "—"
	end
	return (if value >= 0 then "+" else "") .. Format.Cash(value) .. "/s"
end

function Format.Time(seconds: number): string
	if not finite(seconds) then
		return "—"
	end
	local whole = math.floor(math.max(0, seconds))
	local hours = math.floor(whole / 3600)
	local minutes = math.floor(whole / 60)
	if hours > 0 then
		return string.format("%d:%02d:%02d", hours, minutes % 60, whole % 60)
	end
	return string.format("%d:%02d", minutes, whole % 60)
end

return table.freeze(Format)
