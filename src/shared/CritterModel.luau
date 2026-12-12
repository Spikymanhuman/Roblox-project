--!strict
-- Toy-like original ranch critters. No external models, asset IDs, or embedded scripts.
local Config=require(script.Parent.GameConfig)
local Modeler={}
local function rgb(v: string): Color3 return Color3.fromHex(v) end
local profiles={
	PuffballSheep={"FFF2D6","E0A986","Wool"}, ButtonChick={"FFD55F","FF9D40","Bird"},
	HoppyBunny={"D7B0F5","F9BCD5","Bunny"}, CloverCalf={"D6A477","FFB7B1","Calf"}, SunnyGoat={"FFE189","C5906C","Goat"},
	AcornSquirrel={"D79158","FFE3A5","Squirrel"}, MossyFrog={"8DD455","D9F46D","Frog"}, BerryCub={"BE8DF1","F6C1F3","Bear"},
	TwilightFox={"A475E4","F8DDF5","Fox"}, ElderStag={"AF754D","F7DDAC","Stag"},
	DuneLizard={"8AD879","FFE890","Lizard"}, CactusTortoise={"90C66C","F1D477","Tortoise"},
	SandyFennec={"FFC88A","FFB2A4","BunnyFox"}, MirageCamel={"E7AD73","FFF0AF","Camel"}, SunstoneCat={"FFBE51","FFEEE5","Cat"},
	SnowballPenguin={"63B7EB","F4FBFF","Bird"}, FrostySeal={"C6D7E7","F8FCFF","Bear"},
	ArcticOwl={"BDD8FF","FFFFFF","Bird"}, GlacierYak={"C4BFCF","ECE9FA","Wool"}, AuroraReindeer={"A3ADD7","EEE7FA","Stag"},
	EmberGecko={"EF9B75","FCF2A7","Lizard"}, LavaPup={"F1B095","FFE0A5","Bear"}, MagmaBoar={"C77984","FFD2AE","Calf"},
	CinderPhoenixChick={"FFA66B","FFE588","Bird"}, ObsidianDragonling={"A080D4","F4D5FE","Goat"},
	GumdropDuckling={"FFC28F","FFF5BB","Bird"}, MarshmallowLamb={"FFF0F4","FEB5D3","Wool"},
	CottonCandyAlpaca={"E9B5F2","A6DBFF","Camel"}, SprinkleUnicorn={"FFF2FC","F4AFD8","Goat"}, StarlightWhale={"92C7F3","F2F9FF","Lizard"},
}
local function piece(container: Instance,name: string,scale: Vector3,color: Color3,position: Vector3,shape: Enum.PartType?,angles: Vector3?): Part
	local part=Instance.new("Part")
	part.Name=name;part.Size=scale;part.Color=color;part.Shape=shape or Enum.PartType.Ball
	part.Material=Enum.Material.SmoothPlastic;part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false
	part.CastShadow=math.min(scale.X,scale.Y,scale.Z)>=.4
	part.CFrame=CFrame.new(position)*(if angles then CFrame.Angles(math.rad(angles.X),math.rad(angles.Y),math.rad(angles.Z)) else CFrame.identity)
	part.Parent=container
	return part
end
local function at(x: number,y: number,z: number): Vector3 return Vector3.new(x,y,z) end

function Modeler.Make(id: string,variantId: string): Model
	local data=assert(profiles[id],"Missing critter appearance")
	local critter=Config.CritterById[id]
	local base,light,kind=rgb(data[1]),rgb(data[2]),data[3]
	local model=Instance.new("Model");model.Name=id
	local root=piece(model,"Root",at(.2,.2,.2),base,Vector3.zero,Enum.PartType.Block)
	root.Transparency=1;root.CastShadow=false;model.PrimaryPart=root
	local low=kind=="Lizard" or kind=="Tortoise"
	local headHeight=if low then .78 elseif kind=="Camel" then 1.97 elseif kind=="Frog" then 1.02 else 1.32
	piece(model,"Body",at(1.47,if low then 1.02 else 1.49,1.83),base,at(0,if low then .71 else 1.03,.36))
	piece(model,"Head",at(1.37,1.22,1.27),base,at(0,headHeight,-.58))
	local belly=if kind=="Bird" then at(1.11,1.08,.38) else at(1.03,.55,.55)
	piece(model,"Chest",belly,light,at(0,if low then .48 else .73,-.37))
	if kind=="Camel" then
		piece(model,"Neck",at(.72,1.35,.76),base,at(0,1.42,-.39))
		piece(model,"Hump",at(1.03,1.14,1.15),light,at(0,1.48,.43))
	elseif kind=="Tortoise" then
		piece(model,"Shell",at(1.66,1.10,1.70),rgb("5CA57A"),at(0,.95,.3))
		for i=-1,1 do piece(model,"ShellSpot"..i,at(.36,.16,.39),light,at(.35*i,1.46,.21)) end
	elseif kind=="Wool" then
		for i=1,7 do
			local a=i*math.pi*2/7
			piece(model,"Fleece"..i,at(.78,.61,.73),base:Lerp(Color3.new(1,1,1),i*.021),at(math.cos(a)*.53,1.42,.40+math.sin(a)*.65))
		end
		piece(model,"WoolCap",at(1.33,.5,1.18),base:Lerp(Color3.new(1,1,1),.22),at(0,headHeight+.56,-.54))
	elseif kind=="Squirrel" or kind=="Fox" or kind=="BunnyFox" then
		piece(model,"Tail",at(.7,if kind=="Squirrel" then 1.65 else .78,1.30),base,at(0,1.14,1.19),nil,at(-28,0,0))
		piece(model,"TailTip",at(.54,.58,.58),light,at(0,1.51,1.60))
	elseif kind=="Lizard" then
		piece(model,"Tail",at(.55,.53,1.65),base,at(0,.56,1.42),nil,at(-12,0,0))
	end
	for x=-1,1,2 do
		local eyeX=.335*x
		piece(model,"Eye"..x,at(.25,.33,.11),rgb("2B1D3A"),at(eyeX,headHeight+.12,-1.14))
		piece(model,"Shine"..x,at(.078,.078,.058),Color3.new(1,1,1),at(eyeX-.036,headHeight+.18,-1.19))
		piece(model,"Cheek"..x,at(.24,.11,.10),base:Lerp(rgb("FF8B96"),.62),at(.47*x,headHeight-.13,-1.09))
		if kind~="Frog" and kind~="Bird" and kind~="Lizard" and kind~="Tortoise" then
			local long=(kind=="Bunny" or kind=="BunnyFox" or kind=="Fox")
			local earHeight=if long then 1.0 else .53
			local angle=at(0,0,-20*x)
			piece(model,"Ear"..x,at(.42,earHeight,.31),base,at(.41*x,headHeight+.50+earHeight*.25,-.56),nil,angle)
			piece(model,"EarSoft"..x,at(.23,earHeight*.64,.14),light,at(.43*x,headHeight+.51+earHeight*.27,-.69),nil,angle)
		end
		if kind=="Goat" or kind=="Stag" or kind=="Calf" then
			local tall=if kind=="Stag" then .95 elseif kind=="Goat" then .70 else .36
			piece(model,"Horn"..x,at(.25,tall,.27),light,at(.26*x,headHeight+.59+tall*.30,-.42),nil,at(-20,0,x*-18))
			if kind=="Stag" then piece(model,"HornBranch"..x,at(.18,.44,.20),light,at(.41*x,headHeight+1.06,-.39),nil,at(0,0,-42*x)) end
		elseif kind=="Bird" then
			piece(model,"Wing"..x,at(.38,.63,.83),base:Lerp(light,.26),at(.68*x,1.02,.34))
		end
		local footHeight=if kind=="Camel" then .56 elseif low then .18 else .31
		for z=-1,1,2 do
			if kind=="Bird" and z==1 then continue end
			piece(model,"Paw"..x.."_"..z,at(.35,footHeight+.19,.42),if kind=="Bird" then rgb("E69B45") else base:Lerp(rgb("855464"),.31),
				at(.43*x,footHeight*.55,.24+z*.49))
		end
	end
	local beak=kind=="Bird"
	piece(model,"Snout",at(.60,if beak then .22 else .39,.36),if beak then rgb("FFA746") else light,at(0,headHeight-.16,-1.14))
	if not beak then piece(model,"Nose",at(.19,.12,.11),rgb("775164"),at(0,headHeight-.10,-1.32)) end
	if variantId=="Golden" then
		for _,item in model:GetChildren() do
			if item:IsA("BasePart") and item~=root and not item.Name:find("Eye") and not item.Name:find("Shine") then
				item.Color=item.Color:Lerp(rgb("FFD54A"),.82);item.Material=Enum.Material.Metal;item.Reflectance=.15
			end
		end
	elseif variantId=="Giant" then model:ScaleTo(Config.VariantById.Giant.ModelScale) end
	if critter.Rank>=3 or variantId=="Rainbow" or variantId=="Golden" then
		local halo=Instance.new("Highlight");halo.Name="RarityOutline";halo.Adornee=model
		halo.FillTransparency=1;halo.OutlineTransparency=.4;halo.OutlineColor=Config.RarityById[critter.Rarity].Color
		halo.DepthMode=Enum.HighlightDepthMode.Occluded;halo.Parent=model
	end
	if critter.Rank>=4 then
		local sparks=Instance.new("ParticleEmitter");sparks.Name="RarityGlints";sparks.Texture="rbxasset://textures/particles/sparkles_main.dds"
		sparks.Color=ColorSequence.new(Config.RarityById[critter.Rarity].Color);sparks.LightEmission=1
		sparks.Rate=if critter.Rank==5 then 5 else 2;sparks.Speed=NumberRange.new(.6,1.2);sparks.Lifetime=NumberRange.new(.4,.8)
		sparks.Size=NumberSequence.new(.25,0);sparks.SpreadAngle=Vector2.new(180,180);sparks.Parent=root
		if critter.Rank==5 then
			local ring=piece(model,"PawHalo",at(.055,1.34,1.34),rgb("FFC93C"),at(0,headHeight+1.49,-.48),Enum.PartType.Cylinder,at(0,0,90))
			ring.Material=Enum.Material.Neon;ring.Transparency=.41
		end
	end
	return model
end
return Modeler
