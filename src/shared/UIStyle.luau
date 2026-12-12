--!strict
local Style={}
local function rgb(hex: string): Color3 return Color3.fromHex(hex) end
Style.Color={Ink=rgb("2B1D3A"),Cream=rgb("FFF6E5"),Sand=rgb("F3DDB3"),Sun=rgb("FFC93C"),
	Sky=rgb("6EC8FF"),Mint=rgb("4BE3AC"),Coral=rgb("FF6B6B"),Green=rgb("7ED957"),Grape=rgb("B05CFF")}
Style.Palettes={
	Sun={rgb("FFC93C"),rgb("FF9F1C")},Green={rgb("7ED957"),rgb("3DBB4E")},
	Sky={rgb("6EC8FF"),rgb("3A8DFF")},Coral={rgb("FF6B6B"),rgb("E84545")},
	Grape={rgb("B05CFF"),rgb("7B3FE4")},Cream={rgb("FFF6E5"),rgb("F3DDB3")},
}
function Style.Corner(parent: Instance,radius: number,pill: boolean?)
	local c=Instance.new("UICorner");c.Name="Corners";c.CornerRadius=if pill then UDim.new(.5,0) else UDim.new(0,radius);c.Parent=parent
	return c
end
function Style.Stroke(parent: Instance,n: number,text: boolean?,color: Color3?)
	local s=Instance.new("UIStroke");s.Name="Ink";s.Color=color or Style.Color.Ink;s.Thickness=n
	s.ApplyStrokeMode=if text then Enum.ApplyStrokeMode.Contextual else Enum.ApplyStrokeMode.Border
	s.Parent=parent;return s
end
function Style.Gradient(parent: Instance,pair: {Color3},rotate: number?)
	local g=Instance.new("UIGradient");g.Name="Finish";g.Color=ColorSequence.new(pair[1],pair[2]);g.Rotation=rotate or 90;g.Parent=parent
	return g
end
function Style.Text(parent: Instance,name: string,text: string,size: number?,ink: Color3?,title: boolean?): TextLabel
	local label=Instance.new("TextLabel")
	label.Name=name;label.BackgroundTransparency=1;label.Text=text;label.TextColor3=ink or Style.Color.Ink
	label.Font=if title then Enum.Font.FredokaOne else Enum.Font.GothamBold
	label.TextScaled=true;label.TextWrapped=true
	local limit=Instance.new("UITextSizeConstraint");limit.Name="TextSize";limit.MinTextSize=12;limit.MaxTextSize=size or 28;limit.Parent=label
	label.Parent=parent;return label
end
function Style.Button(parent: Instance,name: string,text: string,palette: string?,big: boolean?): TextButton
	local button=Instance.new("TextButton")
	button.Name=name;button.AutoButtonColor=false;button.BackgroundColor3=Color3.new(1,1,1)
	button.Text="";button.Size=UDim2.fromOffset(110,48);button.BorderSizePixel=0
	Style.Corner(button,12,big);Style.Stroke(button,if big then 4 else 3)
	Style.Gradient(button,Style.Palettes[palette or "Sun"] or Style.Palettes.Sun)
	if big then
		local shine=Instance.new("Frame");shine.Name="Glaze";shine.Size=UDim2.fromScale(.84,.33)
		shine.Position=UDim2.fromScale(.08,.09);shine.BackgroundColor3=Color3.new(1,1,1)
		shine.BackgroundTransparency=.85;shine.BorderSizePixel=0;Style.Corner(shine,12,true);shine.Parent=button
	end
	local label=Style.Text(button,"Caption",text,if big then 31 else 21,Style.Color.Ink,true)
	label.Position=UDim2.fromScale(.025,.06);label.Size=UDim2.fromScale(.95,.88)
	button.Parent=parent;return button
end
function Style.Card(parent: Instance,name: string): Frame
	local f=Instance.new("Frame");f.Name=name;f.BorderSizePixel=0;f.BackgroundColor3=Color3.new(1,1,1)
	Style.Corner(f,18);Style.Stroke(f,3);Style.Gradient(f,Style.Palettes.Cream)
	f.Parent=parent;return f
end
function Style.Shadow(gui: GuiObject): Frame
	local f=Instance.new("Frame");f.Name=gui.Name.."Shadow"
	f.BackgroundColor3=Style.Color.Ink;f.BackgroundTransparency=.65;f.BorderSizePixel=0
	f.Position=gui.Position+UDim2.fromOffset(0,4);f.AnchorPoint=gui.AnchorPoint;f.Size=gui.Size;f.ZIndex=math.max(1,gui.ZIndex-1)
	Style.Corner(f,18);f.Parent=gui.Parent;return f
end
function Style.Screen(parent: Instance,name: string,order: number): ScreenGui
	local gui=Instance.new("ScreenGui")
	gui.Name=name;gui.ResetOnSpawn=false;gui.DisplayOrder=order;gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets
	gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.Parent=parent
	return gui
end
return Style
