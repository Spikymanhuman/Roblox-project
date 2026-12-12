--!strict
-- Pure meter math; the future server supplies its own elapsed time.
local settings = require(script.Parent.GameConfig).Throw

local Meter = {}
local EPSILON = 1e-9 -- Keeps floating-point rounding from shifting the exact sweet-spot boundary.

function Meter.PositionAt(elapsedSeconds: number): number
	assert(elapsedSeconds == elapsedSeconds and math.abs(elapsedSeconds) < math.huge, "Elapsed time must be finite")
	local cycles = math.max(0, elapsedSeconds) * settings.MeterCyclesPerSecond
	return 1 - math.abs(2 * (cycles % 1) - 1)
end

function Meter.PowerFromPosition(position: number): number
	assert(position == position and math.abs(position) < math.huge, "Position must be finite")
	return 1 - math.abs(2 * math.clamp(position, 0, 1) - 1)
end

function Meter.PowerAt(elapsedSeconds: number): number
	return Meter.PowerFromPosition(Meter.PositionAt(elapsedSeconds))
end

function Meter.IsPerfect(power: number): boolean
	return power >= settings.PerfectPower - EPSILON and power <= 1
end

function Meter.Multiplier(power: number): number
	assert(power == power and math.abs(power) < math.huge, "Power must be finite")
	local bounded = math.clamp(power, 0, 1)
	if Meter.IsPerfect(bounded) then
		return settings.PerfectDistanceMultiplier
	end
	return settings.NonPerfectBase + settings.NonPerfectPowerScale * bounded
end

function Meter.SweetSpotBounds(): (number, number)
	return settings.PerfectPower / 2, 1 - settings.PerfectPower / 2
end

return table.freeze(Meter)
