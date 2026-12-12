--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Config = require(game:GetService("ReplicatedStorage").Shared.GameConfig)
local rules = Config.Data
local DataService = {}
local ready = Instance.new("BindableEvent")
ready.Name = "LassoDataReady"
DataService.OnLoaded = ready.Event

local studio = RunService:IsStudio()
local sessionId = if #game.JobId > 0 then game.JobId else HttpService:GenerateGUID(false)
local store: GlobalDataStore? = nil
local states: {[Player]: any} = {}
local closing = false

local function copy(t: any): any
	if type(t) ~= "table" then return t end
	local result = {}
	for key, value in t do result[key] = copy(value) end
	return result
end

local function fill(t: any, defaults: any)
	for key, value in defaults do
		if t[key] == nil or type(t[key]) ~= type(value) then t[key] = copy(value)
		elseif type(value) == "table" and key ~= "ZonesUnlocked" then fill(t[key], value) end
	end
end

-- Add missing fields (never delete). The Meadow fix-up runs once at the top level only:
-- running it inside the recursion broke every real DataStore load (nested tables have no ZonesUnlocked).
local function reconcile(t: any, defaults: any)
	fill(t, defaults)
	t.ZonesUnlocked.Meadow = true
end

function DataService.Get(player: Player): any
	local s = states[player]
	return s and not s.Leaving and not s.LockLost and s.Data or nil
end

function DataService.Save(player: Player, release: boolean?): boolean
	local s = states[player]
	if not s or not s.Data then return false end
	if s.Released then return true end
	if release then s.ReleaseRequested = true end
	local waitUntil = os.clock() + rules.ShutdownTimeoutSeconds
	while s.Saving and os.clock() < waitUntil do task.wait(.05) end
	if s.Released then return true end
	if s.Saving then return false end
	if s.Temporary then
		if release then s.Released = true end
		return true
	end
	if s.LockLost then return false end
	if s.ReleaseRequested and not release then return false end
	local liveStore = store
	if not liveStore then return false end
	s.Saving = true
	local snapshot = copy(s.Data)
	local now = os.time()
	snapshot.LastOnline = now
	local key = rules.KeyPrefix..player.UserId
	local ok, result = pcall(function()
		return liveStore:UpdateAsync(key, function(record)
			if type(record) ~= "table" or type(record.Lock) ~= "table" or record.Lock.SessionId ~= sessionId then return nil end
			return {Data = snapshot, Lock = if release then nil else {SessionId=sessionId,Time=now}, SavedAt=now}
		end)
	end)
	s.Saving = false
	if ok and result then
		if release then s.Released = true end
		return true
	end
	if ok then
		-- Another session owns the record. Never overwrite it or keep granting progress.
		s.LockLost = true
		if not release and player.Parent == Players then
			player:Kick("Your ranch opened in another server. Please rejoin to keep playing.")
		end
	else
		warn("[Lasso Critters!] Could not save ranch data. The last saved version is unchanged.")
	end
	return false
end

local function saveWithRetries(player: Player, release: boolean)
	for i=1,3 do
		if DataService.Save(player, release) then return true end
		if i < 3 then task.wait(i) end
	end
	return false
end

local function load(player: Player)
	if states[player] or closing then return end
	local s = {Loading=true,Data=nil,Temporary=false,Saving=false,Released=false,Leaving=false,LockLost=false,ReleaseRequested=false,
		NextSave=os.clock()+rules.AutosaveIntervalSeconds+(player.UserId%13)}
	states[player] = s
	local result
	local liveStore = store
	if liveStore then
		for i=1,(if studio then 1 else rules.LoadAttempts) do
			if s.Leaving or closing then break end
			local now = os.time()
			local ok, data = pcall(function()
				return liveStore:UpdateAsync(rules.KeyPrefix..player.UserId,function(old)
					if type(old) == "table" and type(old.Lock) == "table"
						and old.Lock.SessionId ~= sessionId and type(old.Lock.Time)=="number"
						and now-old.Lock.Time < rules.LockTimeoutSeconds then return nil end
					local playerData = if type(old) == "table" and type(old.Data) == "table" then copy(old.Data) else copy(rules.Defaults)
					reconcile(playerData, rules.Defaults)
					return {Data=playerData, Lock={SessionId=sessionId,Time=now}, SavedAt=if old then old.SavedAt else 0}
				end)
			end)
			if ok and data then result=data.Data; break end
			if not studio and i < rules.LoadAttempts and not s.Leaving then task.wait(rules.RetryStepSeconds*i) end
		end
	end
	s.Loading = false
	if not result then
		if studio and not s.Leaving and not closing then
			if liveStore then warn("[Lasso Critters!] Studio DataStore unavailable; progress is temporary.") end
			result = copy(rules.Defaults)
			s.Temporary = true
		else
			states[player] = nil
			if not s.Leaving and not closing and player.Parent == Players then
				player:Kick("Your ranch is still busy or couldn’t load. Please wait a moment and rejoin.")
			end
			return
		end
	end
	s.Data = result
	if s.Leaving or closing or player.Parent ~= Players then
		saveWithRetries(player, true)
		states[player] = nil
		return
	end
	ready:Fire(player, result)
end

function DataService.Init()
	-- A packaged local test place has no universe. Never point Studio at live player records.
	if game.GameId > 0 then
		local ok, value = pcall(function() return DataStoreService:GetDataStore(rules.StoreName..(if studio then "_Studio" else "")) end)
		if ok then store = value end
	end
end

function DataService.Start()
	Players.PlayerAdded:Connect(function(p) task.spawn(load,p) end)
	Players.PlayerRemoving:Connect(function(p)
		local s = states[p]
		if not s or s.Leaving then return end
		s.Leaving = true
		if not s.Loading then saveWithRetries(p,true); states[p] = nil end
	end)
	for _, p in Players:GetPlayers() do task.defer(load,p) end
	task.spawn(function()
		while not closing do
			task.wait(1)
			for p,s in states do
				if s.Data and not s.Leaving and os.clock()>=s.NextSave then
					s.NextSave = os.clock()+rules.AutosaveIntervalSeconds
					task.spawn(DataService.Save,p,false)
				end
			end
		end
	end)
	game:BindToClose(function()
		closing = true
		local pending = 0
		for p,s in states do
			if s.Loading then s.Leaving = true
			elseif s.Data and not s.Released then
				pending += 1
				task.spawn(function() saveWithRetries(p,true); pending -= 1 end)
			end
		end
		local untilTime = os.clock()+rules.ShutdownTimeoutSeconds
		while os.clock()<untilTime do
			local loading = false
			for _, state in states do
				if state.Loading or (state.Data and state.Leaving and not state.Released and state.Saving) then loading=true; break end
			end
			if pending==0 and not loading then break end
			task.wait(.05)
		end
	end)
end

return DataService
