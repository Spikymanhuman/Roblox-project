--!strict
local TweenService=game:GetService("TweenService")
local RunService=game:GetService("RunService")
local Style=require(script.Parent.UIStyle)
local A={}
local easing=Enum.EasingStyle
local dir=Enum.EasingDirection
A.Presets={
	Snap=TweenInfo.new(.08,easing.Quad,dir.Out),Pop=TweenInfo.new(.35,easing.Back,dir.Out),
	PopOut=TweenInfo.new(.18,easing.Quad,dir.In),Smooth=TweenInfo.new(.25,easing.Sine,dir.InOut),
	Slide=TweenInfo.new(.4,easing.Quint,dir.Out),Bounce=TweenInfo.new(.6,easing.Bounce,dir.Out),
	Elastic=TweenInfo.new(.7,easing.Elastic,dir.Out),Float=TweenInfo.new(1.6,easing.Sine,dir.InOut,-1,true),
	CountUp=TweenInfo.new(.6,easing.Quart,dir.Out),
}
local reduced=false
local stack: {GuiObject}={}
local toastLayer: Frame?
local floatLayer: GuiObject?
local click: (() -> ())?
local coinTick: ((number) -> ())?
local numberStates: {[TextLabel]:any}=setmetatable({}, {__mode="k"})
local function anim(i: Instance,t: TweenInfo,props: any): Tween
	local tween=TweenService:Create(i,if reduced and t.RepeatCount==0 then TweenInfo.new(.07,easing.Quad,dir.Out) else t,props)
	tween:Play();return tween
end
local function scale(gui: GuiObject): UIScale
	local s=gui:FindFirstChild("JuiceScale")
	if not s then s=Instance.new("UIScale");s.Name="JuiceScale";s.Parent=gui end
	return s :: UIScale
end
function A.Configure(layer: Frame, fxLayer: GuiObject, onClick: () -> (), onCoin: (number) -> ())
	toastLayer=layer;floatLayer=fxLayer;click=onClick;coinTick=onCoin
end
function A.SetReduced(on: boolean) reduced=on end
function A.IsReduced(): boolean return reduced end
function A.BindButton(button: GuiButton): () -> ()
	local zoom=scale(button)
	local hover=TweenInfo.new(.12,easing.Sine,dir.InOut)
	local tween: Tween?
	local grad=button:FindFirstChildOfClass("UIGradient")
	local initial=grad and grad.Color
	local function to(mult: number,preset: TweenInfo)
		if tween then tween:Cancel() end
		tween=anim(zoom,preset,{Scale=if button.Active and not reduced then mult else 1})
	end
	local links={
		button.MouseEnter:Connect(function() to(1.06,hover) end),
		button.MouseLeave:Connect(function() to(1,hover) end),
		button.InputBegan:Connect(function(i)
			if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 or i.KeyCode==Enum.KeyCode.ButtonA then
				to(.92,A.Presets.Snap)
			end
		end),
		button.InputEnded:Connect(function(i)
			if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 or i.KeyCode==Enum.KeyCode.ButtonA then
				to(1,A.Presets.Pop)
			end
		end),
		button.Activated:Connect(function() if button.Active and click then click() end end),
		button:GetPropertyChangedSignal("Active"):Connect(function()
			to(1,A.Presets.Smooth)
			if grad and initial then grad.Color=if button.Active then initial else ColorSequence.new(Color3.fromHex("AEB1B6"),Color3.fromHex("858991")) end
		end),
	}
	return function()
		if tween then tween:Cancel() end
		for _, link in links do link:Disconnect() end
	end
end
function A.PopIn(gui: GuiObject)
	gui.Visible=true
	local zoom=scale(gui);zoom.Scale=if reduced then 1 else .6
	if gui:IsA("CanvasGroup") then gui.GroupTransparency=1;anim(gui,A.Presets.Smooth,{GroupTransparency=0}) end
	anim(zoom,A.Presets.Pop,{Scale=1})
end
function A.PopOut(gui: GuiObject,destroyAfter: boolean?)
	if gui:IsA("CanvasGroup") then anim(gui,A.Presets.PopOut,{GroupTransparency=1}) end
	local t=anim(scale(gui),A.Presets.PopOut,{Scale=if reduced then 1 else .8})
	t.Completed:Once(function(state)
		if state~=Enum.PlaybackState.Completed then return end
		if destroyAfter then gui:Destroy() else gui.Visible=false end
	end)
end
function A.Punch(gui: GuiObject,amount: number?)
	if reduced then return end
	local s=scale(gui)
	local t=anim(s,TweenInfo.new(.06,easing.Quad,dir.Out),{Scale=1+(amount or .12)})
	t.Completed:Once(function(state)
		if state==Enum.PlaybackState.Completed and gui.Parent then anim(s,A.Presets.Pop,{Scale=1}) end
	end)
end
function A.Shake(gui: GuiObject,px: number?,seconds: number?)
	if reduced then return end
	local amount,duration=px or 6,seconds or .3
	local from=gui.Position;local start=os.clock()
	local c: RBXScriptConnection
	c=RunService.RenderStepped:Connect(function()
		local elapsed=os.clock()-start
		if elapsed>=duration or not gui.Parent then
			c:Disconnect();if gui.Parent then gui.Position=from end;return
		end
		gui.Position=from+UDim2.fromOffset(math.sin(elapsed*math.pi*24)*amount*(1-elapsed/duration),0)
	end)
end
function A.CountUp(label: TextLabel,from: number,destination: number,formatter: (number)->string)
	local state=numberStates[label]
	if state and state.Target==destination then return end
	if not state then
		local value=Instance.new("NumberValue");value.Name="CountProgress";value.Value=from;value.Parent=label
		value.Changed:Connect(function(n) label.Text=formatter(n) end)
		state={Value=value,Tween=nil,Target=nil};numberStates[label]=state
	end
	if state.Tween then state.Tween:Cancel() end
	state.Target=destination
	label.Text=formatter(state.Value.Value)
	state.Tween=anim(state.Value,A.Presets.CountUp,{Value=destination})
end
function A.Loop(object: Instance,props: any,seconds: number?): () -> ()
	if reduced then return function() end end
	local t=anim(object,TweenInfo.new(seconds or 1.6,easing.Sine,dir.InOut,-1,true),props)
	return function() t:Cancel() end
end
function A.Shine(gui: GuiObject)
	if reduced then return end
	local sweep=Instance.new("Frame");sweep.Name="SunGlint";sweep.Size=UDim2.fromScale(1,1)
	sweep.BackgroundColor3=Color3.new(1,1,1);sweep.BackgroundTransparency=.44;sweep.BorderSizePixel=0
	Style.Corner(sweep,12);sweep.Parent=gui
	local grad=Instance.new("UIGradient");grad.Name="Glint";grad.Rotation=25;grad.Offset=Vector2.new(-1,0)
	grad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.44,1),
		NumberSequenceKeypoint.new(.50,0),NumberSequenceKeypoint.new(.56,1),NumberSequenceKeypoint.new(1,1)})
	grad.Parent=sweep
	anim(grad,TweenInfo.new(.6,easing.Quad,dir.InOut),{Offset=Vector2.new(1,0)}).Completed:Once(function() sweep:Destroy() end)
end
function A.Typewriter(label: TextLabel,text: string,cps: number?)
	label.Text=text
	if reduced then label.MaxVisibleGraphemes=-1;return end
	label.MaxVisibleGraphemes=0
	local total=0
	for _ in utf8.graphemes(text) do total+=1 end
	task.spawn(function()
		for n=1,total do
			if not label.Parent or label.Text~=text then return end
			label.MaxVisibleGraphemes=n;task.wait(1/(cps or 40))
		end
	end)
end
function A.Toast(text: string,color: Color3,seconds: number?)
	local layer=toastLayer
	if not layer then return end
	if #stack>=3 then local old=table.remove(stack,1);if old then old:Destroy() end end
	local card=Instance.new("CanvasGroup");card.Name="RanchToast";card.Size=UDim2.fromScale(1,1)
	card.BackgroundColor3=color;card.BorderSizePixel=0;Style.Corner(card,12,true);Style.Stroke(card,3)
	local label=Style.Text(card,"Message",text,22,Style.Color.Ink,true);label.Size=UDim2.fromScale(.94,.95);label.Position=UDim2.fromScale(.03,.025)
	card.Parent=layer;table.insert(stack,card)
	local function position()
		for i,entry in stack do
			if entry.Parent then anim(entry,A.Presets.Slide,{Position=UDim2.fromOffset(0,(i-1)*(46+8))}) end
		end
	end
	card.Position=UDim2.fromOffset(0,-80);position()
	task.delay(seconds or 2.2,function()
		local i=table.find(stack,card)
		if i then table.remove(stack,i);A.PopOut(card,true);position() end
	end)
end
function A.FlyTo(from: Vector2,target: GuiObject,iconImage: string?,count: number?)
	local layer=floatLayer
	if not layer then return end
	local n=if reduced then math.ceil((count or 8)/2) else (count or 8)
	for i=1,n do
		task.delay((i-1)*.03,function()
			if not layer.Parent or not target.Parent then return end
			local origin=from-layer.AbsolutePosition
			local icon=Instance.new("ImageLabel");icon.Name="FlyingCoin";icon.AnchorPoint=Vector2.new(.5,.5)
			icon.Position=UDim2.fromOffset(origin.X,origin.Y);icon.Size=UDim2.fromOffset(36,36);icon.BorderSizePixel=0
			if iconImage and #iconImage>0 then icon.BackgroundTransparency=1;icon.Image=iconImage
			else
				icon.BackgroundColor3=Style.Color.Sun;Style.Corner(icon,12,true);Style.Stroke(icon,2)
				local glyph=Style.Text(icon,"PawCoin","$",22,Style.Color.Ink,true);glyph.Size=UDim2.fromScale(1,1)
			end
			icon.Parent=layer
			local spread=origin+Vector2.new(math.random(-60,60),math.random(-60,60))
			local t=anim(icon,TweenInfo.new(.15,easing.Quad,dir.Out),{Position=UDim2.fromOffset(spread.X,spread.Y)})
			t.Completed:Once(function()
				if not icon.Parent then return end
				local finish=target.AbsolutePosition+target.AbsoluteSize/2-layer.AbsolutePosition
				anim(icon,TweenInfo.new(.45+math.random()*.15,easing.Quad,dir.In),{
					Position=UDim2.fromOffset(finish.X,finish.Y),Size=UDim2.fromOffset(22,22),
				}).Completed:Once(function()
					icon:Destroy()
					if target.Parent then A.Punch(target);if coinTick then coinTick(1+.3*i/n) end end
				end)
			end)
		end)
	end
end
return A
