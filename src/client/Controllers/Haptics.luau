--!strict
local HapticService=game:GetService("HapticService")
local Haptics={}
local services: any
function Haptics.Init(registry: any) services=registry end
function Haptics.Pulse(large: boolean,intensity: number,seconds: number)
	if not services.SettingsController.Vibration then return end
	local input=Enum.UserInputType.Gamepad1
	local motor=if large then Enum.VibrationMotor.Large else Enum.VibrationMotor.Small
	if HapticService:IsVibrationSupported(input) and HapticService:IsMotorSupported(input,motor) then
		HapticService:SetMotor(input,motor,intensity)
		task.delay(seconds,function() HapticService:SetMotor(input,motor,0) end)
	end
end
return Haptics
