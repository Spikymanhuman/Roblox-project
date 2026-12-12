--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.GameConfig)

local Net = {}
local definitions = {
	RequestThrowStart = {Rate=3, Burst=4, Kind="RemoteFunction"},
	ReleaseThrow = {Rate=3, Burst=4},
	BuyItem = {Rate=4, Argument="item"},
	TrainRep = {Rate=4, Burst=5},
	ClaimReward = {Rate=2, Argument="reward"},
	SellCritter = {Rate=4, Argument="index"},
	SetAutoThrow = {Rate=1, Argument="boolean"},
	-- The choice concerns only the player's server-held pending catch.
	ResolvePenFull = {Rate=2, Argument="resolve"},
	-- Saves one accessibility toggle: (settingName, on).
	SetSetting = {Rate=4, Burst=6, Argument="setting"},
}
local items = {Rope=true,PenSlots=true,PenMultiplier=true,TrainingTier=true,Rebirth=true}
for _, zone in Config.Zones do items["Zone:"..zone.Id] = true end
local gifts = {Daily=true}
for _, gift in Config.Rewards.Playtime do gifts[gift.Id] = true end
local settingNames = {Reduced=true,Vibration=true,Audio=true}
local responses = {"ThrowResult","StampedeState","DataUpdated","Notify"}
local folder: Folder
local rateByPlayer: {[Player]: {[string]: {Tokens:number, Last:number}}} = {}
local handlers: {[string]: boolean} = {}

function Net.Init()
	folder = Instance.new("Folder")
	folder.Name = "Remotes"
	for name, settings in definitions do
		local remote = Instance.new(settings.Kind or "RemoteEvent")
		remote.Name = name
		remote.Parent = folder
	end
	for _, name in responses do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
	end
	-- Publish only after the complete schema exists.
	folder.Parent = ReplicatedStorage
end

function Net.Start()
	Players.PlayerRemoving:Connect(function(player) rateByPlayer[player] = nil end)
end

local function valid(kind: string?, ...: any): boolean
	local n = select("#", ...)
	if not kind then return n == 0 end
	if kind == "setting" then
		local name, on = ...
		return n == 2 and type(name) == "string" and settingNames[name] == true and type(on) == "boolean"
	end
	if n ~= 1 then return false end
	local v = ...
	if kind == "index" then
		return type(v) == "number" and v >= 1 and v <= Config.Pen.AbsoluteMaxSlots and v % 1 == 0
	elseif kind == "boolean" then
		return type(v) == "boolean"
	elseif type(v) ~= "string" or #v > 32 or #v == 0 then
		return false
	end
	if kind == "item" then return items[v] == true end
	if kind == "reward" then return gifts[v] == true end
	return kind == "resolve" and (v == "Sell" or v == "Cancel")
end

function Net.Bind(name: string, fn: (Player, ...any) -> any)
	local rule = definitions[name]
	assert(rule and not handlers[name], "Unrecognized or duplicate handler: "..name)
	handlers[name] = true
	local remote = assert(folder:FindFirstChild(name))
	local function checked(player: Player, ...: any): any
		local now = os.clock()
		local burst = rule.Burst or rule.Rate
		local playerBuckets = rateByPlayer[player]
		if not playerBuckets then playerBuckets = {}; rateByPlayer[player] = playerBuckets end
		local bucket = playerBuckets[name]
		if not bucket then bucket = {Tokens=burst,Last=now}; playerBuckets[name] = bucket end
		bucket.Tokens = math.min(burst, bucket.Tokens + math.max(0,now-bucket.Last)*rule.Rate)
		bucket.Last = now
		if bucket.Tokens < 1 then return nil end
		bucket.Tokens -= 1
		if not valid(rule.Argument, ...) then return nil end
		local ok, result = pcall(fn, player, ...)
		if not ok then
			warn("[Lasso Critters!] "..name.." handler: "..tostring(result))
			return nil
		end
		return result
	end
	if remote:IsA("RemoteFunction") then remote.OnServerInvoke = checked
	else (remote :: RemoteEvent).OnServerEvent:Connect(checked) end
end

function Net.Send(name: string, player: Player, value: any)
	if player.Parent == Players then (folder:FindFirstChild(name) :: RemoteEvent):FireClient(player, value) end
end
function Net.Broadcast(name: string, value: any)
	(folder:FindFirstChild(name) :: RemoteEvent):FireAllClients(value)
end
function Net.Notify(player: Player, msg: string, kind: string?)
	Net.Send("Notify", player, {Text = msg, Kind = kind or "Info"})
end

return Net
