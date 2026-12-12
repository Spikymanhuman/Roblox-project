--!strict
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local shared=game:GetService("ReplicatedStorage").Shared
local A=require(shared.UIAnimator)
local Config=require(shared.GameConfig)
local Format=require(shared.Format)
local Modeler=require(shared.CritterModel)
local Stampede={}
local services: any
local ui: any
local state="Waiting"
local endsAt=0
local herd: Folder?
local flock: {any}={}
local stopPulse: (() -> ())?
local function clear()
	table.clear(flock);if herd then herd:Destroy();herd=nil end
end
local function spawn()
	if herd then return end
	local map=workspace:FindFirstChild("Map")
	local plots=map and map:FindFirstChild("Plots")
	local id=Players.LocalPlayer:GetAttribute("RanchPlot")
	local plot=plots and type(id)=="string" and plots:FindFirstChild(id)
	local deck=plot and plot:FindFirstChild("ThrowSpot")
	if not deck or not deck:IsA("BasePart") then return end
	local pos=Vector3.new(deck.Position.X,.1,deck.Position.Z)
	local forward=Vector3.new(pos.X,0,pos.Z).Unit
	local right=Vector3.new(forward.Z,0,-forward.X)
	local container=Instance.new("Folder");container.Name="LocalStampedeHerd";container.Parent=workspace;herd=container
	local codes={"HoppyBunny","CloverCalf","TwilightFox","SunstoneCat","SunnyGoat","BerryCub"}
	local count=if services.SettingsController.Reduced then 6 else Config.Stampede.VisualHerdCapPerLane
	for i=1,count do
		local pet=Modeler.Make(codes[(i-1)%#codes+1],if i==count then "Rainbow" else "Normal")
		pet.Parent=container
		table.insert(flock,{Pet=pet,Center=pos,Forward=forward,Right=right,Phase=i*13.7,Side=(i%6-2.5)*6,Track=i*.27})
	end
end
function Stampede.Receive(info: any)
	if not info or (state==info.State and endsAt==info.EndsAt) then return end
	state=info.State;endsAt=info.EndsAt
	if stopPulse then stopPulse();stopPulse=nil end
	if state=="Waiting" then
		clear();ui.Refs.Event.Visible=false
	else
		ui.Refs.Event.Visible=true;A.PopIn(ui.Refs.Event)
		if state=="Warning" then
			local scale=ui.Refs.Event:FindFirstChildOfClass("UIScale")
			if scale then stopPulse=A.Loop(scale,{Scale=1.05}) end
		elseif state=="Active" then spawn() end
	end
end
function Stampede.Init(registry: any) services=registry;ui=registry.UIController end
function Stampede.Start()
	local events=ui.Remote("StampedeState") :: RemoteEvent
	events.OnClientEvent:Connect(Stampede.Receive)
	local tick=0
	RunService.RenderStepped:Connect(function(dt)
		local time=workspace:GetServerTimeNow()
		tick+=dt
		if state~="Waiting" and tick>.2 then
			tick=0
			ui.Refs.EventText.Text=(if state=="Warning" then "STAMPEDE INCOMING" else "STAMPEDE!").."  "..Format.Time(math.max(0,math.ceil(endsAt-time)))
			if state=="Active" and not herd then spawn() end
		end
		for _,animal in flock do
			local step=(time*24+animal.Phase)%150
			local pos=animal.Center+animal.Forward*(169-step)+animal.Right*(animal.Side+1.35*math.sin(time*2+animal.Track))
			if not services.SettingsController.Reduced then pos+=Vector3.new(0,math.abs(math.sin(time*math.pi*4+animal.Track))*.81,0) end
			animal.Pet:PivotTo(CFrame.lookAt(pos,pos-animal.Forward))
		end
	end)
end
return Stampede
