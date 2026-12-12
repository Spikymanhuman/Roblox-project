--!strict
local SoundService=game:GetService("SoundService")
local Debris=game:GetService("Debris")
local Sounds={}
local services: any
local group: SoundGroup
-- Local Roblox-bundled files only. No third-party IDs or outgoing asset requests.
local builtInClick="rbxasset://sounds/electronicpingshort.wav"
function Sounds.Init(registry: any)
	services=registry
	group=Instance.new("SoundGroup");group.Name="RanchUIAudio";group.Volume=.5;group.Parent=SoundService
end
function Sounds.Click(pitch: number?)
	if not services.SettingsController.Audio then return end
	local chime=Instance.new("Sound");chime.Name="RanchChime";chime.SoundId=builtInClick;chime.SoundGroup=group
	chime.PlaybackSpeed=pitch or (.95+math.random()*.10);chime.Volume=.44;chime.Parent=SoundService
	chime:Play();Debris:AddItem(chime,2)
end
return Sounds
