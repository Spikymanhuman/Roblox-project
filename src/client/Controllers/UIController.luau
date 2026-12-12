--!strict
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UserInputService=game:GetService("UserInputService")
local shared=game:GetService("ReplicatedStorage").Shared
local Style=require(shared.UIStyle)
local A=require(shared.UIAnimator)
local Config=require(shared.GameConfig)
local Format=require(shared.Format)
local HudLayout=require(shared.HudLayout)
-- Zone -> the zone that must be unlocked before its sign is worth showing.
local previousZone: {[string]: string}={}
for i,zone in Config.Zones do if i>1 then previousZone[zone.Id]=Config.Zones[i-1].Id end end
local UI={Refs={} :: any,State=nil :: any,Screen=nil :: string?,Tab=nil :: string?,PanelKey=""}
local services: any
local remotes: Folder
local panel: Frame
local title: TextLabel
local list: ScrollingFrame
local tabs: Frame
local hints: TextLabel
local tabButtons: {GuiObject}={}
local stamp: Frame
local bannerEpoch=0
local lastPending: string?
local menuButtons: {[string]: TextButton}={}
local menuOpen=false
local layoutNow: any=nil
local hudRoot: ScreenGui

-- Absolute placement from HudLayout (pixels in the safe area). Shadows follow their card.
local function place(gui: GuiObject,r: any)
	gui.AnchorPoint=Vector2.zero;gui.Position=UDim2.fromOffset(r.X,r.Y);gui.Size=UDim2.fromOffset(r.W,r.H)
	local parent=gui.Parent
	local shadow=parent and parent:FindFirstChild(gui.Name.."Shadow")
	if shadow and shadow:IsA("GuiObject") then
		shadow.AnchorPoint=Vector2.zero;shadow.Position=UDim2.fromOffset(r.X,r.Y+4);shadow.Size=UDim2.fromOffset(r.W,r.H)
	end
end

local function setMenu(open: boolean)
	local collapsed=layoutNow~=nil and layoutNow.Collapsed
	menuOpen=open and collapsed
	for _,b in menuButtons do b.Visible=(not collapsed) or menuOpen end
	local refs=UI.Refs
	if refs.MenuPanel then refs.MenuPanel.Visible=menuOpen end
	if refs.MenuToggle then
		refs.MenuToggle.Visible=collapsed
		local caption=refs.MenuToggle:FindFirstChild("Caption")
		if caption and caption:IsA("TextLabel") then caption.Text=if menuOpen then "×" else "≡" end
	end
end
UI.SetMenu=setMenu

-- Touch layout when the player is actually using touch (phones, tablets; not a touchscreen laptop on keyboard).
local function usingTouch(): boolean
	if not UserInputService.TouchEnabled then return false end
	local last=UserInputService:GetLastInputType()
	if last==Enum.UserInputType.Touch then return true end
	if string.find(last.Name,"Gamepad") then return false end
	return not UserInputService.KeyboardEnabled
end

local function applyLayout()
	if not hudRoot then return end
	local size=hudRoot.AbsoluteSize
	if size.X<50 or size.Y<50 then return end
	local mode=HudLayout.ModeFor(size.X,size.Y,usingTouch())
	local l=HudLayout.Compute(size.X,size.Y,mode)
	layoutNow=l
	local r,refs=l.Rects,UI.Refs
	place(refs.CashPill,r.Cash);place(refs.Strength,r.Strength);place(refs.PenPill,r.Pen)
	place(refs.Throw,r.Throw);place(refs.Train,r.Train);place(refs.Auto,r.Auto)
	place(refs.Meter,r.Meter);place(refs.Hint,r.Hint);place(refs.Event,r.Stampede)
	place(refs.Toasts,r.Toast);place(refs.Reveal,r.Reveal)
	for name,b in menuButtons do place(b,r[name]) end
	if l.Collapsed then place(refs.MenuToggle,r.MenuToggle);place(refs.MenuPanel,r.MenuPanel) end
	refs.Panel.Size=if mode=="Phone" then UDim2.fromScale(.82,.92) else UDim2.fromScale(.89,.79)
	setMenu(menuOpen)
end

local function frame(parent: Instance,name: string,size: UDim2,position: UDim2,transparency: number?): Frame
	local f=Instance.new("Frame")
	f.Name=name;f.Size=size;f.Position=position;f.BorderSizePixel=0;f.BackgroundTransparency=transparency or 1
	f.Parent=parent;return f
end
local function layout(f: Instance,spacing: number,axis: Enum.FillDirection?): UIListLayout
	local l=Instance.new("UIListLayout")
	l.Name="Stack";l.Padding=UDim.new(0,spacing);l.FillDirection=axis or Enum.FillDirection.Vertical;l.SortOrder=Enum.SortOrder.LayoutOrder
	l.Parent=f;return l
end
local function caption(parent: Instance,name: string,value: string,size: UDim2,pos: UDim2,max: number,heading: boolean?): TextLabel
	local t=Style.Text(parent,name,value,max,nil,heading);t.Size=size;t.Position=pos;return t
end
local function button(parent: Instance,name: string,label: string,palette: string,go: ()->(),large: boolean?): TextButton
	local b=Style.Button(parent,name,label,palette,large);A.BindButton(b);b.Activated:Connect(go)
	return b
end

function UI.Remote(name: string): Instance
	return remotes:WaitForChild(name)
end
function UI.Send(name: string,...: any)
	(remotes:WaitForChild(name) :: RemoteEvent):FireServer(...)
end

function UI.TextRow(head: string,body: string,palette: string?)
	return UI.Row(head,body,nil,nil,palette)
end
function UI.Row(head: string,body: string,action: string?,call: (() -> ())?,palette: string?): Frame
	local f=Style.Card(list,"Card")
	f.Size=UDim2.new(1,-7,0,76);f.LayoutOrder=#list:GetChildren()
	local wide=if action then .65 else .92
	local heading=caption(f,"Title",head,UDim2.fromScale(wide,.43),UDim2.fromScale(.04,.07),23,true)
	heading.TextXAlignment=Enum.TextXAlignment.Left
	local description=caption(f,"Detail",body,UDim2.fromScale(wide,.42),UDim2.fromScale(.04,.48),16,false)
	description.TextXAlignment=Enum.TextXAlignment.Left
	if action then
		local buy=button(f,"Action",action,palette or "Green",call or function() end)
		buy.AnchorPoint=Vector2.new(1,.5);buy.Position=UDim2.fromScale(.97,.50);buy.Size=UDim2.new(.30,0,0,49)
		if not call then buy.Active=false;buy.Selectable=false end
	end
	return f
end

local function textColor(kind: string): Color3
	if kind=="Error" then return Style.Color.Coral end
	if kind=="Coop" or kind=="Rebirth" or kind=="Stampede" then return Style.Color.Grape end
	if kind=="Cash" or kind=="Success" then return Style.Color.Mint end
	return Style.Color.Sky
end

local tabsBy={
	Shop={"Ropes","Pen","Training","Zones","Robux"},
	Index={"Normal","Giant","Golden","Rainbow"},
}
local function clearRows()
	for _,child in list:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
end
local function render()
	local name=UI.Screen
	if not name or not UI.State then return end
	clearRows()
	local d=UI.State
	if name=="Shop" then services.ShopController.Render(UI.Tab or "Ropes",d)
	elseif name=="Index" then services.IndexController.Render(UI.Tab or "Normal",d)
	elseif name=="Rewards" then services.RewardsController.Render(d)
	elseif name=="Rebirth" then services.ShopController.Rebirth(d)
	elseif name=="Full Pen" then
		if not d.Pending then UI.Close();return end
		local c=Config.CritterById[d.Pending.Id]
		UI.TextRow((if d.Pending.Variant=="Normal" then "" else d.Pending.Variant.." ")..c.Name,
			"Make room for this catch or sell it. Your Index keeps the discovery.")
		UI.Row("Sell this catch","You keep the other critters.",Format.Cash(d.Pending.SellValue),function() UI.Send("ResolvePenFull","Sell");UI.Close() end,"Sun")
		UI.Row("Add pen space","Buy two more pen slots.","Upgrade",function() UI.Send("BuyItem","PenSlots") end)
		UI.Row("Let it go","No cash from this catch.","Cancel",function() UI.Send("ResolvePenFull","Cancel");UI.Close() end,"Coral")
	elseif name=="Settings" then
		local p=services.SettingsController
		UI.Row("Reduced motion","Less motion, fewer particles, no camera shake.",if p.Reduced then "On" else "Off",function() p.SetReduced(not p.Reduced);render() end,"Sky")
		UI.Row("Gamepad vibration","Pulse on catches and perfect throws.",if p.Vibration then "On" else "Off",function() p.SetVibration(not p.Vibration);render() end,"Sky")
		UI.Row("Sound effects","Toggle the ranch’s sound effects.",if p.Audio then "On" else "Off",function() p.SetAudio(not p.Audio);render() end,"Sky")
		UI.TextRow("Controls","Hold and release the golden THROW button. Keyboard: E. Controller: RT/R2.")
	end
end

function UI.Close()
	if not UI.Screen then return end
	UI.Screen=nil;UI.Tab=nil;UI.PanelKey=""
	A.PopOut(panel)
end

function UI.Open(name: string,tab: string?)
	setMenu(false)
	if not UI.State then A.Toast("Getting your ranch ready…",Style.Color.Sky);return end
	UI.Screen=name;UI.Tab=tab;UI.PanelKey=""
	title.Text=string.upper(name)
	for _,b in tabButtons do b:Destroy() end
	table.clear(tabButtons)
	local options=tabsBy[name]
	tabs.Visible=options~=nil
	if options then
		UI.Tab=tab or options[1]
		for i,option in options do
			local b=button(tabs,"Tab"..option,option,if option==UI.Tab then "Sun" else "Cream",function() UI.Open(name,option) end)
			b.Size=UDim2.new(1/#options,-5,0,48);b.LayoutOrder=i;table.insert(tabButtons,b)
		end
		list.Position=UDim2.new(.04,0,0,124);list.Size=UDim2.new(.93,0,1,-139)
	else
		list.Position=UDim2.new(.04,0,0,69);list.Size=UDim2.new(.93,0,1,-84)
	end
	list.CanvasPosition=Vector2.zero
	render()
	A.PopIn(panel)
end

function UI.ShowCatch(r: any)
	local critter=Config.CritterById[r.CritterId]
	if not critter then return end
	bannerEpoch+=1;local generation=bannerEpoch
	local f=UI.Refs.Reveal
	local bg=f:FindFirstChildOfClass("UIGradient")
	local tier=Config.RarityById[critter.Rarity]
	if bg then bg.Color=ColorSequence.new(tier.Color:Lerp(Style.Color.Cream,.34),tier.Color) end
	UI.Refs.RevealTitle.Text=(if r.Variant=="Normal" then "" else string.upper(r.Variant).." ")..critter.Name
	UI.Refs.RevealBody.Text=(if r.Perfect then "PERFECT  •  " else "")..string.upper(critter.Rarity)..
		"  •  "..Format.Income(Config.GetCashPerSecond(critter.Id,r.Variant))..(if r.IsNew then "  •  NEW!" else "")
	UI.Refs.RevealSmall.Text=Config.ZoneById[r.ZoneId].Name.." · "..tostring(math.floor(r.Distance+.5)).." studs"..
		(if r.Reason=="ZoneLocked" then " · unlock the next zone to throw farther" else "")
	A.PopIn(f);A.Punch(UI.Refs.RevealTitle,.18)
	if r.Variant~="Normal" or critter.Rank>=4 then A.Shine(f) end
	if r.Added then A.FlyTo(f.AbsolutePosition+f.AbsoluteSize/2,UI.Refs.CashPill,nil,6) end
	task.delay(if critter.Rank>=4 then 3 else 2.2,function() if generation==bannerEpoch then A.PopOut(f) end end)
end

function UI.Init(registry: any)
	services=registry
	remotes=game:GetService("ReplicatedStorage"):WaitForChild("Remotes") :: Folder
	local player=Players.LocalPlayer
	local root=player:WaitForChild("PlayerGui")
	local hud=Style.Screen(root,"RanchHUD",1)
	local panels=Style.Screen(root,"RanchPanels",5)
	local popups=Style.Screen(root,"RanchPopups",10)
	local fx=Style.Screen(root,"RanchFX",20)
	local fxRoot=frame(fx,"Feedback",UDim2.fromScale(1,1),UDim2.fromScale(0,0))
	local toast=frame(fxRoot,"Toasts",UDim2.new(.64,0,0,46),UDim2.fromScale(.50,.15))
	toast.AnchorPoint=Vector2.new(.5,0);local limit=Instance.new("UISizeConstraint");limit.Name="ToastSize";limit.MaxSize=Vector2.new(430,46);limit.Parent=toast
	A.Configure(toast,fxRoot,function() services.SoundController.Click() end,function(pitch) services.SoundController.Click(pitch) end)

	local cash=Style.Card(hud,"CashPill")
	cash.Size=UDim2.fromOffset(136,48);cash.Position=UDim2.fromOffset(10,10);Style.Shadow(cash)
	local coin=caption(cash,"Coin","$",UDim2.fromScale(.22,.68),UDim2.fromScale(.05,.16),25,true)
	coin.BackgroundTransparency=0;coin.BackgroundColor3=Style.Color.Sun;Style.Corner(coin,12,true);Style.Stroke(coin,2)
	local aspect=Instance.new("UIAspectRatioConstraint");aspect.Name="Round";aspect.AspectRatio=1;aspect.Parent=coin
	local money=caption(cash,"Cash","$0",UDim2.fromScale(.64,.52),UDim2.fromScale(.32,.04),25,true)
	money.TextXAlignment=Enum.TextXAlignment.Left
	local income=caption(cash,"Rate","+$0/s",UDim2.fromScale(.64,.34),UDim2.fromScale(.32,.58),15)
	income.TextColor3=Color3.fromHex("167E56");income.TextXAlignment=Enum.TextXAlignment.Left
	local capacity=Style.Card(hud,"PenPill")
	capacity.Size=UDim2.fromOffset(124,49);capacity.AnchorPoint=Vector2.new(1,0);capacity.Position=UDim2.new(1,-13,0,10)
	local capLabel=caption(capacity,"Capacity","PEN  0 / 4",UDim2.fromScale(.95,.88),UDim2.fromScale(.025,.06),20,true)
	Style.Shadow(capacity)
	-- Secondary screens. On touch they collapse behind one small MENU button (HudLayout decides).
	local menuPanel=frame(hud,"MenuPanel",UDim2.fromOffset(10,10),UDim2.fromOffset(0,0),.45)
	menuPanel.BackgroundColor3=Style.Color.Ink;menuPanel.ZIndex=1;menuPanel.Visible=false;Style.Corner(menuPanel,14)
	local menu={{"Shop","Coral","SHOP"},{"Index","Sky","INDEX"},{"Rewards","Green","REWARDS"},{"Rebirth","Grape","REBIRTH"},{"Settings","Cream","⚙"}}
	for _,group in menu do
		local name=group[1]
		local b=button(hud,name,group[3],group[2],function() UI.Open(name) end)
		b.ZIndex=2;menuButtons[name]=b
	end
	local toggle=button(hud,"MenuToggle","≡","Cream",function() setMenu(not menuOpen) end)
	toggle.ZIndex=2;toggle.Visible=false

	local throw=Style.Button(hud,"Throw","THROW","Sun",true)
	throw.AnchorPoint=Vector2.new(1,1);throw.Position=UDim2.new(1,-17,1,-18);throw.Size=UDim2.fromOffset(104,104)
	Style.Shadow(throw);A.BindButton(throw)
	throw.InputBegan:Connect(function() setMenu(false) end)
	local train=Style.Button(hud,"Train","TRAIN","Green")
	train.AnchorPoint=Vector2.new(1,1);train.Size=UDim2.fromOffset(104,48)
	train.Position=UDim2.new(1,-17,1,-131);train.Visible=false;A.BindButton(train)
	train.Activated:Connect(function() UI.Send("TrainRep") end)
	local auto=Style.Button(hud,"Auto","AUTO OFF","Sky")
	auto.AnchorPoint=Vector2.new(1,1);auto.Size=UDim2.fromOffset(104,48)
	auto.Position=UDim2.new(1,-132,1,-18);auto.Visible=false;A.BindButton(auto)
	auto.Activated:Connect(function() if UI.State then UI.Send("SetAutoThrow",not UI.State.AutoOn) end end)
	local meter=Style.Card(hud,"PowerMeter")
	meter.AnchorPoint=Vector2.new(.5,1);meter.Position=UDim2.new(.53,0,1,-135);meter.Size=UDim2.new(.59,0,0,35);meter.Visible=false
	local bar=frame(meter,"MeterGradient",UDim2.fromScale(.96,.72),UDim2.fromScale(.02,.14),0)
	bar.BackgroundColor3=Color3.new(1,1,1);Style.Corner(bar,8,true)
	local finish=Style.Gradient(bar,{Style.Color.Coral,Style.Color.Grape},0)
	finish.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Style.Color.Coral),ColorSequenceKeypoint.new(.32,Style.Color.Sun),
		ColorSequenceKeypoint.new(.5,Style.Color.Green),ColorSequenceKeypoint.new(.68,Style.Color.Sky),ColorSequenceKeypoint.new(1,Style.Color.Grape)})
	local good=frame(bar,"PerfectBand",UDim2.fromScale(.15,1.11),UDim2.fromScale(.425,-.055),0)
	good.BackgroundColor3=Style.Color.Green;Style.Corner(good,6)
	local goodStroke=Style.Stroke(good,2,false,Color3.fromHex("E9FFA9"))
	A.Loop(goodStroke,{Transparency=.6})
	local marker=frame(bar,"Needle",UDim2.new(0,5,1,6),UDim2.fromScale(0,.5),0)
	marker.AnchorPoint=Vector2.new(.5,.5);marker.BackgroundColor3=Color3.new(1,1,1);Style.Corner(marker,5);Style.Stroke(marker,1)

	hints=caption(hud,"Hint","Loading your ranch…",UDim2.new(.56,0,0,39),UDim2.new(.51,0,1,-168),19,true)
	hints.AnchorPoint=Vector2.new(.5,1);hints.TextColor3=Style.Color.Cream;Style.Stroke(hints,2,true)
	local statLine=caption(hud,"StrengthText","ARM  1",UDim2.fromOffset(100,25),UDim2.fromOffset(13,72),17,true)
	statLine.TextColor3=Style.Color.Cream;statLine.TextXAlignment=Enum.TextXAlignment.Left;Style.Stroke(statLine,2,true)

	panel=Style.Card(panels,"RanchPanel")
	panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5);panel.Size=UDim2.fromScale(.89,.79);panel.Visible=false
	local boxLimit=Instance.new("UISizeConstraint");boxLimit.Name="PanelSize";boxLimit.MaxSize=Vector2.new(695,575);boxLimit.Parent=panel
	title=caption(panel,"Heading","RANCH",UDim2.new(1,-100,0,52),UDim2.fromOffset(22,7),36,true)
	title.TextXAlignment=Enum.TextXAlignment.Left
	local close=button(panel,"Close","×","Coral",UI.Close)
	close.AnchorPoint=Vector2.new(1,0);close.Position=UDim2.new(1,-11,0,9);close.Size=UDim2.fromOffset(48,48)
	tabs=frame(panel,"Tabs",UDim2.new(.93,0,0,48),UDim2.new(.04,0,0,66));layout(tabs,5,Enum.FillDirection.Horizontal)
	list=Instance.new("ScrollingFrame");list.Name="Cards";list.BackgroundTransparency=1;list.BorderSizePixel=0
	list.ScrollBarThickness=5;list.ScrollBarImageColor3=Style.Color.Ink;list.AutomaticCanvasSize=Enum.AutomaticSize.Y
	list.CanvasSize=UDim2.new();list.Parent=panel;layout(list,8)

	local reveal=Style.Card(popups,"CatchReveal")
	reveal.Size=UDim2.new(.63,0,0,120);reveal.AnchorPoint=Vector2.new(.5,0);reveal.Position=UDim2.fromScale(.5,.18);reveal.Visible=false
	local revealMax=Instance.new("UISizeConstraint");revealMax.Name="RevealWidth";revealMax.MaxSize=Vector2.new(560,120);revealMax.Parent=reveal
	local rTitle=caption(reveal,"CritterName","Puffball Sheep",UDim2.fromScale(.96,.36),UDim2.fromScale(.02,.08),34,true)
	local rBody=caption(reveal,"Rarity","COMMON",UDim2.fromScale(.96,.26),UDim2.fromScale(.02,.47),21,true)
	local rSmall=caption(reveal,"Location","Sunny Meadow",UDim2.fromScale(.94,.20),UDim2.fromScale(.03,.74),14)
	stamp=Style.Card(popups,"StampedeBanner")
	stamp.Size=UDim2.new(.49,0,0,43);stamp.AnchorPoint=Vector2.new(.5,0);stamp.Position=UDim2.fromScale(.5,.06);stamp.Visible=false
	local clock=caption(stamp,"StampedeTime","",UDim2.fromScale(.95,.87),UDim2.fromScale(.025,.065),23,true)

	UI.Refs={Cash=money,Income=income,CashPill=cash,Capacity=capLabel,Strength=statLine,Throw=throw,Train=train,Auto=auto,
		Meter=meter,Needle=marker,Hint=hints,Reveal=reveal,RevealTitle=rTitle,RevealBody=rBody,RevealSmall=rSmall,
		Event=stamp,EventText=clock,Panel=panel,PenPill=capacity,Toasts=toast,MenuPanel=menuPanel,MenuToggle=toggle}
	hudRoot=hud
	hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyLayout)
	UserInputService.LastInputTypeChanged:Connect(applyLayout)
	task.defer(applyLayout)
end

local function windowKey(d: any): string
	if UI.Screen=="Shop" then return tostring(d.RopeTier).."/"..d.BasePenSlots.."/"..d.PenMultiplierLevel.."/"..d.TrainingTier.."/"..tostring(d.ZonesUnlocked.Forest)..tostring(d.ZonesUnlocked.Desert).."/"..d.PenCount
	elseif UI.Screen=="Index" then return tostring(d.Caught)
	elseif UI.Screen=="Rewards" then return tostring(math.floor(d.SessionSeconds/10))..d.LastDailyDay..tostring(d.GiftsClaimed.Gift1)..tostring(d.GiftsClaimed.Gift2)..tostring(d.GiftsClaimed.Gift3)..tostring(d.GiftsClaimed.Gift4)
	elseif UI.Screen=="Rebirth" then return tostring(d.Rebirths)..tostring(d.ZonesUnlocked.Desert)
	elseif UI.Screen=="Full Pen" then return if d.Pending then tostring(d.Pending.Id) else "none" end
	return ""
end

function UI.Start()
	local dataEvent=remotes:WaitForChild("DataUpdated") :: RemoteEvent
	local notifyEvent=remotes:WaitForChild("Notify") :: RemoteEvent
	dataEvent.OnClientEvent:Connect(function(d)
		local prev=UI.State
		UI.State=d
		services.SettingsController.Apply(d.Settings)
		if not d.Pending and UI.Screen=="Full Pen" then UI.Close() end
		services.HudController.Update(d,prev)
		services.TutorialController.Update(d)
		services.StampedeController.Receive(d.Event)
		local pendingKey=if d.Pending then d.Pending.Id..d.Pending.Variant else nil
		if pendingKey and pendingKey~=lastPending then
			task.delay(.78,function() if UI.State and UI.State.Pending then UI.Open("Full Pen") end end)
		end
		lastPending=pendingKey
		local key=windowKey(d)
		if UI.Screen and UI.PanelKey~=key then
			local oldPos=list.CanvasPosition
			UI.PanelKey=key;render();list.CanvasPosition=oldPos
		end
	end)
	notifyEvent.OnClientEvent:Connect(function(m)
		A.Toast(m.Text,textColor(m.Kind),if m.Kind=="Rebirth" then 3 else nil)
		if m.Kind=="Error" and panel.Visible then A.Shake(panel) end
		if m.Kind=="Coop" or m.Kind=="Success" then services.SoundController.Click(1.22) end
	end)
	local tick=0
	RunService.RenderStepped:Connect(function(dt)
		tick+=dt
		if tick<.25 then return end
		tick=0
		local plotId=Players.LocalPlayer:GetAttribute("RanchPlot")
		local map=workspace:FindFirstChild("Map")
		local plots=map and map:FindFirstChild("Plots")
		local plot=plots and type(plotId)=="string" and plots:FindFirstChild(plotId)
		local post=plot and plot:FindFirstChild("TrainingPost")
		local avatar=Players.LocalPlayer.Character
		local body=avatar and avatar:FindFirstChild("HumanoidRootPart")
		UI.Refs.Train.Visible=post~=nil and post:IsA("BasePart") and body~=nil and body:IsA("BasePart")
			and (post.Position-body.Position).Magnitude<Config.Training.MaxPostDistance
		-- Only your own lane's zone signs are shown (plus any sign you walk right up to), so the
		-- neighbours' signs never stack up behind yours.
		if plots then
			local here=if body and body:IsA("BasePart") then body.Position else nil
			for _,other in plots:GetChildren() do
				local otherLanes=other:FindFirstChild("Lane")
				if not otherLanes then continue end
				for _,band in otherLanes:GetChildren() do
					local board=band:FindFirstChild("ZoneSign")
					local surface=board and board:FindFirstChild("ZoneSign")
					if board and board:IsA("BasePart") and surface and surface:IsA("SurfaceGui") then
						local near=here~=nil and (board.Position-here).Magnitude<Config.World.NeighborSignDistance
						if other==plot then
							-- Show your next gate's price, not every gate stacked down the lane.
							local before=previousZone[band.Name]
							local unlocked=UI.State and UI.State.ZonesUnlocked
							surface.Enabled=near or before==nil or (unlocked~=nil and unlocked[before]==true)
						else
							surface.Enabled=near or not plot
						end
					end
				end
			end
		end
		if plot and UI.State then
			local lanes=plot:FindFirstChild("Lane")
			if lanes then for _,band in lanes:GetChildren() do
				local gate=band:FindFirstChild("Gate")
				if gate and gate:IsA("BasePart") then gate.LocalTransparencyModifier=if UI.State.ZonesUnlocked[band.Name] then 1 else 0 end
			end end
		end
	end)
end

return UI
