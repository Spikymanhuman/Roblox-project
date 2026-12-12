--!strict
local Players=game:GetService("Players")
local UserInputService=game:GetService("UserInputService")
local ContextActionService=game:GetService("ContextActionService")
local RunService=game:GetService("RunService")
local TweenService=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local shared=game:GetService("ReplicatedStorage").Shared
local Config=require(shared.GameConfig)
local Meter=require(shared.Meter)
local A=require(shared.UIAnimator)
local Style=require(shared.UIStyle)
local Modeler=require(shared.CritterModel)
local Lasso={}
local services: any
local ui: any
local started: number?
local waiting=false
local released=false
local epoch=0
local activeInput: InputObject?
local spinFolder: Folder?
local spinParts: {BasePart}={}
local fx: Folder

local function holder(partName: string, where: Vector3, parent: Instance): (Part,Attachment)
	local p=Instance.new("Part")
	p.Name=partName;p.Size=Vector3.new(.08,.08,.08);p.Anchored=true;p.Transparency=1;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
	p.Position=where;p.Parent=parent
	local at=Instance.new("Attachment");at.Name=partName.."Point";at.Parent=p
	return p,at
end

local function beam(where: Instance,name: string,p: Attachment,q: Attachment,color: Color3): Beam
	local b=Instance.new("Beam")
	b.Name=name;b.Attachment0=p;b.Attachment1=q;b.Width0=.35;b.Width1=.25;b.Segments=20;b.FaceCamera=true
	b.Color=ColorSequence.new(color);b.LightEmission=.2;b.Parent=where
	return b
end

local function ropeColor(): Color3
	local r=Config.Ropes[if ui.State then ui.State.RopeTier else 1] or Config.Ropes[1]
	return r.Color
end

local function handOrRoot(): BasePart?
	local character=Players.LocalPlayer.Character
	local limb=character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm") or character:FindFirstChild("HumanoidRootPart"))
	return if limb and limb:IsA("BasePart") then limb else nil
end

local function stopSpin()
	if spinFolder then spinFolder:Destroy();spinFolder=nil end
	table.clear(spinParts)
end

local function startSpin()
	stopSpin()
	if services.SettingsController.Reduced then return end
	local hand=handOrRoot()
	if not hand then return end
	local points={}
	local folder=Instance.new("Folder");folder.Name="WindUpRope";folder.Parent=fx;spinFolder=folder
	for i=1,9 do
		local p,a=holder("Spin"..i,hand.Position,folder)
		spinParts[i]=p;points[i]=a
	end
	for i=1,#points do beam(folder,"RopeSide"..i,points[i],points[i%#points+1],ropeColor()) end
end

local function stopHold()
	started=nil
	ui.Refs.Meter.Visible=false
	stopSpin()
end

local function finish()
	activeInput=nil
	if waiting then released=true;return end
	if not started then return end
	stopHold()
	ui.Send("ReleaseThrow")
	services.CameraFX.Release()
	services.Haptics.Pulse(false,.3,.08)
	services.SoundController.Click(.85)
end

local function begin(i: InputObject?)
	if waiting or started or ui.Screen then return end
	if not ui.State then return end
	activeInput=i
	waiting=true;released=false
	epoch+=1
	local id=epoch
	task.spawn(function()
		local ok, response=pcall(function() return (ui.Remote("RequestThrowStart") :: RemoteFunction):InvokeServer() end)
		if id~=epoch then return end
		waiting=false
		if not ok or type(response)~="table" or not response.Start then
			if type(response)=="table" and response.Reason then A.Toast(response.Reason,Style.Color.Cream,1.5) end
			return
		end
		started=response.Start
		if released then finish();return end
		ui.Refs.Needle.Position=UDim2.fromScale(Meter.PositionAt(workspace:GetServerTimeNow()-started),.5)
		A.PopIn(ui.Refs.Meter)
		services.CameraFX.Hold();startSpin()
	end)
end

local function burst(parent: Instance,world: Vector3,color: Color3,rank: number)
	local p,a=holder("CatchBurst",world,parent)
	local dust=Instance.new("ParticleEmitter");dust.Name="Dust";dust.Texture="rbxasset://textures/particles/smoke_main.dds"
	dust.Rate=0;dust.Color=ColorSequence.new(Color3.fromHex("D5B184"));dust.Lifetime=NumberRange.new(.5,.9)
	dust.Drag=4;dust.Size=NumberSequence.new(1.2,2.4);dust.Transparency=NumberSequence.new(.3,1)
	dust.Speed=NumberRange.new(3,7);dust.SpreadAngle=Vector2.new(180,180);dust.Parent=a
	local glints=Instance.new("ParticleEmitter");glints.Name="RarityBurst";glints.Texture="rbxasset://textures/particles/sparkles_main.dds"
	glints.Rate=0;glints.Color=ColorSequence.new(color);glints.Lifetime=NumberRange.new(.4,.8)
	glints.Speed=NumberRange.new(8,16);glints.LightEmission=1;glints.Size=NumberSequence.new(.4,0)
	glints.SpreadAngle=Vector2.new(180,180);glints.Parent=a
	local reduce=if services.SettingsController.Reduced then .5 else 1
	dust:Emit(math.floor(14*reduce));glints:Emit(math.floor(({12,18,26,36,60})[rank]*reduce))
	Debris:AddItem(p,1.2)
	if not services.SettingsController.Reduced then
		local ring=Instance.new("Part")
		ring.Name="LandingRipple";ring.Size=Vector3.new(.06,.3,.3);ring.Shape=Enum.PartType.Cylinder;ring.Anchored=true
		ring.CanCollide=false;ring.CanQuery=false;ring.CanTouch=false;ring.Material=Enum.Material.SmoothPlastic
		ring.Color=color;ring.Transparency=.2;ring.CFrame=CFrame.new(world+Vector3.new(0,.04,0))*CFrame.Angles(0,0,math.pi/2);ring.Parent=parent
		TweenService:Create(ring,TweenInfo.new(.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Transparency=1,Size=Vector3.new(.06,8,8)}):Play()
		Debris:AddItem(ring,.45)
	end
end

local function reveal(r: any)
	local critter=Config.CritterById[r.CritterId]
	if not critter then return end
	local hand=handOrRoot()
	local goal=r.Landing
	if typeof(goal)~="Vector3" then ui.ShowCatch(r);return end
	local distance=r.Distance
	local reduced=services.SettingsController.Reduced
	local flight=if reduced or not hand then .13 else math.clamp(.25+distance/400,.3,.9)
	local folder=Instance.new("Folder");folder.Name="LassoCatchFX";folder.Parent=fx;Debris:AddItem(folder,4)
	local origin=if hand then hand.Position else goal
	local launch,from=holder("Hand",origin,folder)
	local tip,to=holder("RopeTip",origin,folder)
	local line=beam(folder,"ThrownRope",from,to,r.RopeColor or ropeColor())
	local ropeTier=if ui.State then ui.State.RopeTier else 1
	line.LightEmission=if ropeTier>=5 then .6 else .2
	local second=Instance.new("Attachment");second.Name="TrailEdge";second.Position=Vector3.new(0,.29,0);second.Parent=tip
	local trail=Instance.new("Trail");trail.Name="FlyingTip";trail.Attachment0=to;trail.Attachment1=second;trail.Lifetime=.25
	trail.Color=line.Color;trail.FaceCamera=true;trail.Transparency=NumberSequence.new(.2,1);trail.Enabled=not reduced;trail.Parent=tip
	local tick=os.clock()
	local connection: RBXScriptConnection
	connection=RunService.RenderStepped:Connect(function()
		local t=math.clamp((os.clock()-tick)/flight,0,1)
		if hand and hand.Parent then launch.Position=hand.Position end
		local apex=if reduced then 0 else distance*.25
		tip.Position=origin:Lerp(goal,t)+Vector3.new(0,4*apex*t*(1-t),0)
		line.CurveSize0=-math.sin(math.pi*t)*distance*.15;line.CurveSize1=-line.CurveSize0*.5
		if t<1 then return end
		connection:Disconnect()
		task.delay(if reduced then 0 else .06,function()
			if not folder.Parent then return end
			burst(folder,goal,Config.RarityById[critter.Rarity].Color,critter.Rank)
			ui.ShowCatch(r)
			services.SoundController.Click(if r.Perfect then 1.20 else .95+critter.Rank*.08)
			services.CameraFX.Shake(.10,.10,.045)
			if r.Perfect then services.Haptics.Pulse(true,.5,.12) end
			if critter.Rank==5 then services.Haptics.Pulse(true,1,.30) end
			line.Enabled=false
			local pet=Modeler.Make(r.CritterId,r.Variant)
			local scale=if r.Variant=="Giant" then Config.VariantById.Giant.ModelScale else 1
			pet:PivotTo(CFrame.lookAt(goal,Vector3.new(origin.X,goal.Y,origin.Z)))
			pet:ScaleTo(if reduced then scale else scale*.2);pet.Parent=folder
			local began=os.clock()
			local step: RBXScriptConnection
			step=RunService.RenderStepped:Connect(function()
				local s=os.clock()-began
				if s>.90 or not pet.Parent then step:Disconnect();pet:Destroy();return end
				if not reduced then
					local f=math.clamp(s/.25,0,1)
					local spring=TweenService:GetValue(f,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
					local fade=if s>.25 then math.clamp((s-.25)/.15,0,1) else 0
					pet:ScaleTo(scale*(.2+spring*.95-fade*.15))
					local leap=math.sin(math.pi*math.clamp((s-.26)/.35,0,1))*2
					local tug=math.clamp((s-.41)/.49,0,1)^2
					local pos=goal:Lerp(origin,tug)+Vector3.new(0,leap,0)
					local toward=origin-pos
					if toward.Magnitude>.02 then pet:PivotTo(CFrame.lookAt(pos,pos+toward)) else pet:PivotTo(CFrame.new(pos)) end
				end
			end)
		end)
	end)
end

function Lasso.Init(registry: any) services=registry;ui=registry.UIController end
function Lasso.Start()
	fx=Instance.new("Folder");fx.Name="LocalLassoFX";fx.Parent=workspace
	local button=ui.Refs.Throw
	button.InputBegan:Connect(function(i: InputObject)
		if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then begin(i) end
	end)
	UserInputService.InputEnded:Connect(function(i)
		if i==activeInput then finish() end
	end)
	ContextActionService:BindAction("RanchLassoHold",function(_,phase,input)
		if phase==Enum.UserInputState.Begin then begin(input)
		elseif phase==Enum.UserInputState.End then finish()
		elseif phase==Enum.UserInputState.Cancel then epoch+=1;waiting=false;activeInput=nil;stopHold();services.CameraFX.Reset() end
		return Enum.ContextActionResult.Sink
	end,false,Enum.KeyCode.E,Enum.KeyCode.ButtonR2)
	Players.LocalPlayer.CharacterRemoving:Connect(function()
		epoch+=1;waiting=false;activeInput=nil;stopHold();services.CameraFX.Reset()
	end)
	local result=ui.Remote("ThrowResult") :: RemoteEvent
	result.OnClientEvent:Connect(reveal)
	RunService.RenderStepped:Connect(function()
		if not started then return end
		local elapsed=workspace:GetServerTimeNow()-started
		if elapsed>Config.Throw.MaxHoldSeconds then
			stopHold();services.CameraFX.Reset();A.Toast("Hold expired. Try again.",Style.Color.Cream,1.2);return
		end
		ui.Refs.Needle.Position=UDim2.fromScale(Meter.PositionAt(elapsed),.5)
		local hand=handOrRoot()
		if hand then
			for i,p in spinParts do
				local a=math.pi*2*(i/#spinParts+elapsed*2)
				p.Position=hand.Position+Vector3.new(math.cos(a)*1.88,2.65+.18*math.sin(a*2),math.sin(a)*1.88)
			end
		end
	end)
end
return Lasso
