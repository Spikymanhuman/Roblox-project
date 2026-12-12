--!strict
local shared=game:GetService("ReplicatedStorage").Shared
local A=require(shared.UIAnimator)
local Config=require(shared.GameConfig)
local Tutorial={}
local ui: any
local last=""
function Tutorial.Init(registry: any) ui=registry.UIController end
function Tutorial.Update(d: any)
	local hint=if d.TutorialDone then "Good luck out there, rancher!"
		elseif d.Caught==0 then "Hold THROW. Release in the green."
		elseif d.Cash<Config.Ropes[2].Cost then "Your critters earn cash. Keep roping!"
		else "Open Shop to buy your Sturdy Rope."
	if hint~=last then last=hint;A.Typewriter(ui.Refs.Hint,hint) end
end
return Tutorial
