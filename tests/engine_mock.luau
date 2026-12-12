-- Minimal in-process engine substitutes for server integration tests. No Roblox connection is made.
local clock=100
local queue={}
local task={}
function task.spawn(fn,...)
	table.insert(queue,{fn,table.pack(...)})
end
task.defer=task.spawn
task.delay=function(_,fn,...) task.spawn(fn,...) end
task.wait=function(seconds) return coroutine.yield(seconds) end
local function drain()
	while #queue>0 do
		local q=table.remove(queue,1)
		local ok,err=coroutine.resume(coroutine.create(q[1]),table.unpack(q[2],1,q[2].n))
		assert(ok,err)
	end
end

local function event()
	local s={items={}}
	function s:Connect(fn)
		local signed={Fn=fn,Live=true}
		table.insert(self.items,signed)
		return {Disconnect=function() signed.Live=false end}
	end
	function s:Once(fn)
		local token
		token=self:Connect(function(...) token:Disconnect();fn(...) end)
		return token
	end
	function s:Fire(...)
		for _,holder in table.clone(self.items) do if holder.Live then holder.Fn(...) end end
	end
	return s
end

local Vector3={}
local vmeta={}
function Vector3.new(x,y,z) return setmetatable({X=x,Y=y,Z=z},vmeta) end
vmeta.__add=function(a,b) return Vector3.new(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
vmeta.__sub=function(a,b) return Vector3.new(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
vmeta.__mul=function(a,b) return Vector3.new(a.X*b,a.Y*b,a.Z*b) end
vmeta.__index=function(t,k)
	local m=math.sqrt(t.X*t.X+t.Y*t.Y+t.Z*t.Z)
	if k=="Magnitude" then return m end
	if k=="Unit" then return Vector3.new(t.X/m,t.Y/m,t.Z/m) end
end
Vector3.zero=Vector3.new(0,0,0)

local CFrame={}
function CFrame.lookAt(from,to)
	return setmetatable({Position=from,LookVector=(to-from).Unit},{
		__add=function(cf,v) return CFrame.lookAt(cf.Position+v,cf.Position+v+cf.LookVector) end})
end
local Color3={fromHex=function(hex) return {Hex=hex} end}
local ColorSequence={new=function(...) return table.pack(...) end}
local Enum=setmetatable({}, {__index=function(_,group)
	return setmetatable({}, {__index=function(_,member) return group.."."..member end})
end})
local TweenInfo={new=function(...) return table.pack(...) end}
local UDim={new=function(...) return table.pack(...) end}
local UDim2={fromScale=function(...) return table.pack(...) end}

local inst={}
local Instance={}
function inst:IsA(t)
	return self.ClassName==t or (t=="BasePart" and (self.ClassName=="Part" or self.ClassName=="SpawnLocation"))
end
function inst:GetChildren()
	local children={}
	for _,n in self.kids do table.insert(children,n) end
	table.sort(children,function(a,b) return a.Name<b.Name end)
	return children
end
function inst:FindFirstChild(k) return self.kids[k] end
function inst:WaitForChild(k) return assert(self.kids[k],self.Name.." missing "..k) end
function inst:FindFirstChildOfClass(k)
	for _,child in self.kids do if child:IsA(k) then return child end end
	return nil
end
function inst:GetFullName() return self.Name end
function inst:SetAttribute(k,v) self.attrs[k]=v end
function inst:GetAttribute(k) return self.attrs[k] end
function inst:Destroy() self.Parent=nil end
function inst:PivotTo(cf) self.Pivot=cf end
function inst:FireClient(player,out)
	local perPlayer=self.sent[player] or {}
	self.sent[player]=perPlayer;table.insert(perPlayer,out)
end
function inst:FireAllClients(value) self.broadcast=value end

function Instance.new(class)
	local initial={Name=class,ClassName=class}
	local i=setmetatable({p=initial,kids={},attrs={},sent={}},{
		__index=function(self,k) local v=self.p[k];if v~=nil then return v end;return inst[k] or self.kids[k] end,
		__newindex=function(self,k,v)
			if k=="Parent" then
				if self.p.Parent then self.p.Parent.kids[self.Name]=nil end
				if v then v.kids[self.Name]=self end
			end
			self.p[k]=v
		end,
	})
	if class=="RemoteEvent" then i.OnServerEvent=event() end
	if class=="BindableEvent" then i.Event=event();i.Fire=function(self,...) self.Event:Fire(...) end end
	return i
end
local function child(parent,name,class)
	local n=Instance.new(class);n.Name=name;n.Parent=parent;return n
end
local function require(n)
	if n.cached==nil then n.cached=n.Load() end
	return n.cached
end
local game=Instance.new("DataModel")
game.Name="Lasso Critters!"
game.JobId="";game.GameId=1 -- a fake universe so DataService uses the in-memory store below
function game:GetService(key) return assert(self:FindFirstChild(key),key) end
function game:BindToClose(fn) self.close=fn end
local world=child(game,"Workspace","Workspace")
local workspace=world
function workspace:GetServerTimeNow() return clock end
child(workspace,"Terrain","Terrain")
local map=child(workspace,"Map","Model")
local shared=child(child(game,"ReplicatedStorage","ReplicatedStorage"),"Shared","Folder")
local server=child(child(game,"ServerScriptService","ServerScriptService"),"Server","Folder")
local services=child(server,"Services","Folder")
local runs=child(game,"RunService","RunService")
function runs:IsStudio() return true end
local players=child(game,"Players","Players")
players.PlayerAdded=event();players.PlayerRemoving=event();players.all={}
function players:GetPlayers() return self.all end
local dss=child(game,"DataStoreService","DataStoreService")
-- In-memory DataStore: UpdateAsync semantics (nil from the transform cancels the write). Never touches Roblox.
local function deep(t) if type(t)~="table" then return t end local c={} for k,v in t do c[k]=deep(v) end return c end
local stores={}
local warnings={}
local function warn(message) table.insert(warnings,tostring(message)) end
function dss:GetDataStore(name)
	local st=stores[name]
	if not st then
		st={records={}}
		function st:UpdateAsync(key,fn)
			local new=fn(deep(self.records[key]))
			if new==nil then return nil end
			self.records[key]=deep(new)
			return deep(new)
		end
		stores[name]=st
	end
	return st
end
local http=child(game,"HttpService","HttpService")
function http:GenerateGUID() return "test-session" end
function http:JSONEncode(x) return "mock:"..tostring(#x) end
local market=child(game,"MarketplaceService","MarketplaceService")
market.PromptGamePassPurchaseFinished=event()
local tw=child(game,"TweenService","TweenService")
function tw:Create() return {Completed=event(),Play=function() end,Cancel=function() end} end
child(game,"Lighting","Lighting")
child(game,"AnalyticsService","AnalyticsService")
local seed=1571
local Random={}
function Random.new()
	return {NextNumber=function()
		seed=(seed*48271)%2147483647
		return seed/2147483647
	end}
end
local function makePlayer(userId)
	local p=child(players,"Player"..userId,"Player")
	p.UserId=userId;p.DisplayName=p.Name;p.CharacterAdded=event()
	function p:GetNetworkPing() return 0 end
	function p:IsFriendsWith() return false end
	function p:Kick(message) error(message) end
	p.Character=child(p,"Character","Model")
	child(p.Character,"Humanoid","Humanoid").Health=100
	child(p.Character,"HumanoidRootPart","Part").Position=Vector3.zero
	table.insert(players.all,p);players.PlayerAdded:Fire(p);drain()
	return p
end
