--!strict
local Players = game:GetService("Players")
local shared = game:GetService("ReplicatedStorage").Shared
local Config = require(shared.GameConfig)
local Format = require(shared.Format)

local PlotService = {}
local plots: {[Player]: Model} = {}
local ownership: {[Model]: Player} = {}
local connections: {[Player]: RBXScriptConnection} = {}
local titles: {[Model]: {TextLabel}} = {}
local function setTitle(plot: Model, text: string)
	for _, caption in titles[plot] do caption.Text = text end
end
local root: Folder

-- World text is painted flat onto sign planks (SurfaceGui), so labels never float in front of each other
-- or the camera. Each one fades out beyond MaxDistance to keep far lanes clean.
local function paint(part: BasePart, name: string, text: string, color: Color3, face: Enum.NormalId, maxDistance: number): TextLabel
	local surface = Instance.new("SurfaceGui")
	surface.Name = name
	surface.Face = face
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 40
	surface.LightInfluence = 0
	surface.MaxDistance = maxDistance
	surface.AlwaysOnTop = false
	surface.ClipsDescendants = true
	surface.Parent = part

	local caption = Instance.new("TextLabel")
	caption.Name = "Caption"
	caption.Position = UDim2.fromScale(.04,.11)
	caption.Size = UDim2.fromScale(.92,.78)
	caption.BackgroundColor3 = Color3.fromHex("2B1D3A")
	caption.BackgroundTransparency = 0.12
	caption.TextColor3 = color
	caption.TextScaled = true
	caption.Font = Enum.Font.FredokaOne
	caption.Text = text
	caption.Parent = surface
	local limit = Instance.new("UITextSizeConstraint")
	limit.Name = "TextSize"
	limit.MinTextSize = 14
	limit.MaxTextSize = 90
	limit.Parent = caption
	local corner = Instance.new("UICorner")
	corner.Name = "RoundedCorners"
	corner.CornerRadius = UDim.new(.22,0)
	corner.Parent = caption
	local padding = Instance.new("UIPadding")
	padding.Name = "BreathingRoom"
	padding.PaddingLeft = UDim.new(.05,0)
	padding.PaddingRight = UDim.new(.05,0)
	padding.Parent = caption
	return caption
end

-- Signs that can be seen from both sides get one painted face per side, kept in sync.
local function paintBoth(part: BasePart, name: string, text: string, color: Color3, maxDistance: number): {TextLabel}
	return {paint(part,name.."Front",text,color,Enum.NormalId.Front,maxDistance),
		paint(part,name.."Back",text,color,Enum.NormalId.Back,maxDistance)}
end

function PlotService.GetPlot(p: Player): Model?
	return plots[p]
end

function PlotService.GetThrowCFrame(p: Player): CFrame?
	local plot = plots[p]
	if not plot then return nil end
	local mark = plot:FindFirstChild("ThrowSpot") :: BasePart
	local flat = Vector3.new(mark.Position.X,0,mark.Position.Z)
	return CFrame.lookAt(mark.Position,mark.Position+flat.Unit)
end

function PlotService.IsNear(p: Player, name: string, maxDistance: number): boolean
	local plot = plots[p]
	local character = p.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local marker = plot and plot:FindFirstChild(name)
	return rootPart~=nil and rootPart:IsA("BasePart") and marker~=nil and marker:IsA("BasePart")
		and humanoid~=nil and humanoid.Health>0 and (rootPart.Position-marker.Position).Magnitude<=maxDistance
end

local function assign(p: Player)
	if plots[p] then return end
	for i=1,Config.World.PlotCount do
		local plot = root:FindFirstChild("Plot"..i)
		if plot and plot:IsA("Model") and not ownership[plot] then
			plots[p] = plot
			ownership[plot] = p
			plot:SetAttribute("OwnerUserId",p.UserId)
			p:SetAttribute("RanchPlot",plot.Name)
			setTitle(plot, p.DisplayName.."'s Ranch")
			local function move(character: Model)
				local body = character:WaitForChild("HumanoidRootPart",10)
				local target = PlotService.GetThrowCFrame(p)
				if body and target and p.Character==character then character:PivotTo(target+Vector3.new(0,3.5,0)) end
			end
			connections[p] = p.CharacterAdded:Connect(move)
			if p.Character then task.defer(move,p.Character) end
			return
		end
	end
end

function PlotService.Init()
	local map = workspace:WaitForChild("Map")
	root = map:WaitForChild("Plots") :: Folder
	local hub = map:WaitForChild("Hub")
	local welcome = hub:WaitForChild("Welcome"):WaitForChild("Title") :: BasePart
	paintBoth(welcome,"WelcomeSign","LASSO CRITTERS!",Color3.fromHex("FFC93C"),Config.World.WelcomeSignDistance)
	for _, plot in root:GetChildren() do
		if not plot:IsA("Model") then continue end
		plot.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		titles[plot] = paintBoth(plot:WaitForChild("PlotSign") :: BasePart,"OwnerSign","Open Ranch",Color3.fromHex("FFF6E5"),Config.World.PlotSignDistance)
		-- No floating TRAIN label: the HUD TRAIN button appears when you stand at your bale.
		local lane = plot:WaitForChild("Lane")
		for _, zone in Config.Zones do
			local band=lane:FindFirstChild(zone.Id)
			if band then
				local locked = zone.UnlockCost > 0
				local title = if locked then zone.Name.."  ·  "..Format.Cash(zone.UnlockCost) else zone.Name
				-- Signs face the deck (the plank's Front face points back toward the hub).
				paint(band:WaitForChild("ZoneSign") :: BasePart,"ZoneSign",title,zone.Color,Enum.NormalId.Front,
					if locked then Config.World.GateSignDistance else Config.World.ZoneSignDistance)
			end
		end
	end
end

function PlotService.Start()
	Players.PlayerAdded:Connect(assign)
	Players.PlayerRemoving:Connect(function(p)
		local connection = connections[p]
		if connection then connection:Disconnect(); connections[p]=nil end
		local plot = plots[p]
		if plot then
			plot:SetAttribute("VisibleCritters", "[]")
			plot:SetAttribute("ExtraCritters", 0)
			setTitle(plot, "Open Ranch")
			plot:SetAttribute("OwnerUserId",nil)
			ownership[plot]=nil; plots[p]=nil
		end
	end)
	for _, p in Players:GetPlayers() do assign(p) end
end

return PlotService
