--!strict
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local FX = {}
local atmo: Atmosphere
local grade: ColorCorrectionEffect
local active: {Tween} = {}
local function color(hex: string): Color3 return Color3.fromHex(hex) end

function FX.Init()
	Lighting.Brightness = 2.6
	Lighting.ClockTime = 15.5
	Lighting.GeographicLatitude = 35
	Lighting.Ambient = color("46465A")
	Lighting.OutdoorAmbient = color("8C8296")
	Lighting.ColorShift_Top = color("FFECCD")
	Lighting.ColorShift_Bottom = color("000000")
	Lighting.EnvironmentDiffuseScale = 1
	Lighting.EnvironmentSpecularScale = 1
	Lighting.ExposureCompensation = .15
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = .25

	atmo = Instance.new("Atmosphere"); atmo.Name = "RanchAir"
	atmo.Density=.32; atmo.Offset=.15; atmo.Color=color("C7E3FF"); atmo.Decay=color("6A8FB5"); atmo.Glare=.25; atmo.Haze=1.4
	atmo.Parent=Lighting
	local sky = Instance.new("Sky"); sky.Name="RanchSky"
	sky.SunAngularSize=14; sky.MoonAngularSize=11; sky.StarCount=3000; sky.CelestialBodiesShown=true; sky.Parent=Lighting
	local bloom=Instance.new("BloomEffect"); bloom.Name="RanchBloom"; bloom.Intensity=.55; bloom.Size=24; bloom.Threshold=1.4; bloom.Parent=Lighting
	grade=Instance.new("ColorCorrectionEffect"); grade.Name="RanchGrade"; grade.Brightness=.03; grade.Contrast=.12
	grade.Saturation=.18; grade.TintColor=color("FFFAF2"); grade.Parent=Lighting
	local rays=Instance.new("SunRaysEffect"); rays.Name="RanchSunRays"; rays.Intensity=.06; rays.Spread=.75; rays.Parent=Lighting
	local focus=Instance.new("DepthOfFieldEffect"); focus.Name="RanchFocus"; focus.FarIntensity=.12; focus.FocusDistance=60
	focus.InFocusRadius=80; focus.NearIntensity=0; focus.Parent=Lighting
	local clouds=Instance.new("Clouds"); clouds.Name="RanchClouds"; clouds.Cover=.55; clouds.Density=.6; clouds.Color=color("FFFFFF"); clouds.Parent=workspace.Terrain
end

function FX.SetStampede(on: boolean)
	for _, tween in active do tween:Cancel() end
	table.clear(active)
	local eased = TweenInfo.new(1.5,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut)
	-- Tween a NumberValue because Lighting.ClockTime is a virtual property.
	local hour=Instance.new("NumberValue"); hour.Name="SunsetTransition"; hour.Value=Lighting.ClockTime
	local connection=hour.Changed:Connect(function(v) Lighting.ClockTime=v end)
	local sun=TweenService:Create(hour,eased,{Value=if on then 17.6 else 15.5})
	sun.Completed:Once(function() connection:Disconnect(); hour:Destroy() end)
	active = {sun, TweenService:Create(grade,eased,{TintColor=color(if on then "FFE3C2" else "FFFAF2"),Saturation=if on then .28 else .18}),
		TweenService:Create(atmo,eased,{Color=color(if on then "FFC8A8" else "C7E3FF"),Haze=if on then 2 else 1.4})}
	for _, tween in active do tween:Play() end
end

return FX
