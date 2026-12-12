--!strict
-- Accessibility toggles. The server stores them in player data so they persist between sessions.
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local A=require(ReplicatedStorage.Shared.UIAnimator)
local Settings={Reduced=false,Vibration=true,Audio=true}
local applied=false
local remote: RemoteEvent?=nil

local function save(name: string, on: boolean)
	if remote then remote:FireServer(name,on) end
end
local function applyReduced(on: boolean)
	Settings.Reduced=on;A.SetReduced(on)
	for _,effect in game:GetService("Lighting"):GetChildren() do
		if effect:IsA("DepthOfFieldEffect") and effect.Name=="RanchFocus" then effect.Enabled=not on end
	end
end
function Settings.SetReduced(on: boolean) applyReduced(on);save("Reduced",on) end
function Settings.SetVibration(on: boolean) Settings.Vibration=on;save("Vibration",on) end
function Settings.SetAudio(on: boolean) Settings.Audio=on;save("Audio",on) end
-- Called with the first data snapshot; later snapshots never override a choice made this session.
function Settings.Apply(saved: any)
	if applied or type(saved)~="table" then return end
	applied=true
	if type(saved.Reduced)=="boolean" then applyReduced(saved.Reduced) end
	if type(saved.Vibration)=="boolean" then Settings.Vibration=saved.Vibration end
	if type(saved.Audio)=="boolean" then Settings.Audio=saved.Audio end
end
function Settings.Start()
	task.spawn(function()
		local folder=ReplicatedStorage:WaitForChild("Remotes")
		remote=folder:WaitForChild("SetSetting") :: RemoteEvent
	end)
end
return Settings
