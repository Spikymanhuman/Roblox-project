--!strict
local RunService=game:GetService("RunService")
local Config=require(game:GetService("ReplicatedStorage").Shared.GameConfig)
local Event={}
local services: any
local state="Waiting"
local endsAt=0
local records: {[Player]: any} = {}
local function current(): number return workspace:GetServerTimeNow() end

function Event.Snapshot(): {State: string,EndsAt: number}
	return {State=state,EndsAt=endsAt}
end
function Event.Active(): boolean return state=="Active" end
function Event.Record(p: Player,rank: number,name: string)
	if state~="Active" then return end
	local record=records[p] or {Count=0,Rank=0,Best=""}
	record.Count+=1
	if rank>record.Rank then record.Rank=rank;record.Best=name end
	records[p]=record
end
local function set(stage: string,duration: number)
	state=stage;endsAt=current()+duration
	services.Net.Broadcast("StampedeState", Event.Snapshot())
end
function Event.Init(registry: any) services=registry end
function Event.Start()
	local cfg=Config.Stampede
	local interval=if RunService:IsStudio() then cfg.StudioIntervalSeconds else cfg.IntervalSeconds
	game:GetService("Players").PlayerRemoving:Connect(function(p) records[p]=nil end)
	task.spawn(function()
		while true do
			set("Waiting",interval-cfg.WarningSeconds); task.wait(interval-cfg.WarningSeconds)
			set("Warning",cfg.WarningSeconds); task.wait(cfg.WarningSeconds)
			table.clear(records)
			set("Active",cfg.DurationSeconds); services.LightingService.SetStampede(true); task.wait(cfg.DurationSeconds)
			services.LightingService.SetStampede(false)
			for player,r in records do
				services.Net.Notify(player,("Stampede: %d roped! Best: %s"):format(r.Count,r.Best),"Stampede")
			end
		end
	end)
end
return Event
