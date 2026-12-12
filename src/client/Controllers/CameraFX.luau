--!strict
local TweenService=game:GetService("TweenService")
local RunService=game:GetService("RunService")
local CameraFX={}
local settings: any
local current: Tween?
local shakeId=0
local function zoom(value: number,seconds: number,style: Enum.EasingStyle)
	local camera=workspace.CurrentCamera
	if not camera then return end
	if current then current:Cancel() end
	current=TweenService:Create(camera,TweenInfo.new(seconds,style,Enum.EasingDirection.Out),{FieldOfView=value})
	current:Play()
	return current
end
function CameraFX.Init(services: any) settings=services.SettingsController end
function CameraFX.Hold()
	if not settings.Reduced then zoom(66,.5,Enum.EasingStyle.Sine) end
end
function CameraFX.Reset() zoom(70,.25,Enum.EasingStyle.Sine) end
function CameraFX.Shake(seconds: number,angle: number,offset: number)
	if settings.Reduced then return end
	shakeId+=1
	local id=shakeId
	local name="RanchShake"..id
	local started=os.clock()
	RunService:BindToRenderStep(name,Enum.RenderPriority.Camera.Value+1,function()
		local elapsed=os.clock()-started
		local camera=workspace.CurrentCamera
		if not camera or elapsed>=seconds or settings.Reduced or id~=shakeId then RunService:UnbindFromRenderStep(name);return end
		local wave=math.sin(elapsed*math.pi*36)*(1-elapsed/seconds)
		camera.CFrame=camera.CFrame*CFrame.new(wave*offset,0,0)*CFrame.Angles(0,math.rad(angle*wave),0)
	end)
end
function CameraFX.Release()
	if settings.Reduced then CameraFX.Reset();return end
	CameraFX.Shake(.15,.25,.1)
	local t=zoom(78,.08,Enum.EasingStyle.Quad)
	if t then t.Completed:Once(function(state)
		if state==Enum.PlaybackState.Completed then zoom(70,.35,Enum.EasingStyle.Back) end
	end) end
end
return CameraFX
