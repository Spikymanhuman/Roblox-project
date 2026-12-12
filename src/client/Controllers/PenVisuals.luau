--!strict
local RunService=game:GetService("RunService")
local HttpService=game:GetService("HttpService")
local shared=game:GetService("ReplicatedStorage").Shared
local Config=require(shared.GameConfig)
local Modeler=require(shared.CritterModel)
local Pen={}
local services: any
local seen: {[Model]: any}={}
local fx: Folder
local rng=Random.new()

local function discard(plot: Model)
	local state=seen[plot]
	if state then state.Folder:Destroy();seen[plot]=nil end
end

local function spawn(plot: Model,floor: BasePart,body: string)
	local old=seen[plot]
	if old and old.Body==body then return end
	discard(plot)
	local ok,list=pcall(function() return HttpService:JSONDecode(body) end)
	if not ok or type(list)~="table" then return end
	local f=Instance.new("Folder");f.Name=plot.Name.."PenCritters";f.Parent=fx
	local state={Body=body,Folder=f,Critters={}}
	seen[plot]=state
	for i,record in list do
		if i>Config.Pen.VisibleModelCap or not Config.CritterById[record.Id] then break end
		local critter=Modeler.Make(record.Id,record.Variant)
		local stride=if #list>12 then 6 else 4
		local r,c=math.floor((i-1)/stride),(i-1)%stride
		local sx,sz=(c-(stride-1)/2)*(if stride==6 then 2.24 else 3.1), (r-(math.ceil(#list/stride)-1)/2)*3.25
		local pivot=floor.CFrame*CFrame.new(sx,.13,sz)*CFrame.Angles(0,rng:NextNumber(0,math.pi*2),0)
		critter:PivotTo(pivot);critter.Parent=f
		table.insert(state.Critters,{Model=critter,Base=pivot,Phase=rng:NextNumber(0,math.pi*2),Id=record.Id,Variant=record.Variant,Floor=floor,
			NextHop=os.clock()+rng:NextNumber(3,7),HopTime=nil,HopDir=0})
	end
	if (plot:GetAttribute("ExtraCritters") or 0)>0 then
		-- Small, near-only count bubble (studs-sized so it shrinks with distance; never drawn on top of the world).
		local sign=Instance.new("BillboardGui");sign.Name="ExtraCrittersCount";sign.Adornee=floor;sign.Size=UDim2.fromScale(3.2,1.2)
		sign.StudsOffsetWorldSpace=Vector3.new(0,3.2,0);sign.MaxDistance=Config.World.PenCountDistance;sign.AlwaysOnTop=false;sign.Parent=f
		local label=Instance.new("TextLabel");label.Name="Count";label.BackgroundColor3=Color3.fromHex("2B1D3A");label.BackgroundTransparency=.15
		label.Size=UDim2.fromScale(1,1);label.Text="+"..tostring(plot:GetAttribute("ExtraCritters")).." more";label.TextColor3=Color3.fromHex("FFF6E5")
		label.Font=Enum.Font.FredokaOne;label.TextScaled=true;label.Parent=sign
		local corner=Instance.new("UICorner");corner.Name="Pill";corner.CornerRadius=UDim.new(.5,0);corner.Parent=label
		local limit=Instance.new("UITextSizeConstraint");limit.Name="TextSize";limit.MinTextSize=10;limit.MaxTextSize=28;limit.Parent=label
	end
end

function Pen.Init(registry: any)
	services=registry
	fx=Instance.new("Folder");fx.Name="LocalRanchCritters";fx.Parent=workspace
end
function Pen.Start()
	local tick=0
	RunService.RenderStepped:Connect(function(dt)
		tick+=dt
		local camera=workspace.CurrentCamera
		if not camera then return end
		local time=os.clock()
		if tick>=.4 then
			tick=0
			local map=workspace:FindFirstChild("Map")
			local plots=map and map:FindFirstChild("Plots")
			if plots then
				for _,plot in plots:GetChildren() do
					local pen=plot:FindFirstChild("Pen")
					local floor=pen and pen:FindFirstChild("Floor") :: BasePart?
					local body=plot:GetAttribute("VisibleCritters")
					if plot:IsA("Model") and floor and type(body)=="string" and (floor.Position-camera.CFrame.Position).Magnitude<=Config.Visual.PenViewDistance then
						spawn(plot,floor,body)
					elseif plot:IsA("Model") then discard(plot) end
				end
			end
			for plot in seen do if not plot.Parent then discard(plot) end end
		end
		for _,state in seen do
			for _,c in state.Critters do
				local pop=0
				if not services.SettingsController.Reduced then
					pop=(math.sin(time*math.pi/1.6+c.Phase)+1)*.125
					if time>=c.NextHop and not c.HopTime then c.HopTime=time;c.HopDir=rng:NextNumber(-math.pi,math.pi) end
					if c.HopTime then
						local f=(time-c.HopTime)/.35
						if f>=1 then c.HopTime=nil;c.NextHop=time+rng:NextNumber(3,7)
						else pop+=math.sin(f*math.pi)*1.2 end
					end
				end
				local stride=if c.HopTime then math.sin(math.pi*math.clamp((time-c.HopTime)/.35,0,1))*.64 else 0
				c.Model:PivotTo(c.Base+Vector3.new(math.cos(c.HopDir)*stride,pop,math.sin(c.HopDir)*stride))
				if c.Variant=="Rainbow" then
					local outline=c.Model:FindFirstChildOfClass("Highlight")
					if outline then outline.OutlineColor=Color3.fromHSV((time/2)%1,.66,1) end
				end
			end
		end
	end)
end
return Pen
