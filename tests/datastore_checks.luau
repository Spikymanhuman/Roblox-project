-- DataStore session-lock checks against the in-memory store in engine_mock. No live data is used.
local data=require(services.DataService)
local remotes=game.ReplicatedStorage.Remotes
local store=stores[GameConfig.Data.StoreName.."_Studio"]
assert(store and stores[GameConfig.Data.StoreName]==nil,"Studio must never open the live player store")
local function leave(p)
	for i,x in players.all do if x==p then table.remove(players.all,i) break end end
	players.PlayerRemoving:Fire(p);p.Parent=nil;drain()
end

-- Fresh save: load writes our lock; settings validate; leaving saves and releases; rejoin restores.
local p=makePlayer(351)
assert(store.records.player_351.Lock.SessionId=="test-session")
local d=assert(data.Get(p))
d.Cash=500
remotes.SetSetting.OnServerEvent:Fire(p,"Reduced",true)
remotes.SetSetting.OnServerEvent:Fire(p,"Audio","off")
remotes.SetSetting.OnServerEvent:Fire(p,"Bogus",true)
remotes.SetSetting.OnServerEvent:Fire(p,"Vibration")
assert(d.Settings.Reduced==true and d.Settings.Audio==true and d.Settings.Vibration==true and d.Settings.Bogus==nil)
leave(p)
local rec=store.records.player_351
assert(rec.Lock==nil and rec.Data.Cash==500 and rec.Data.Settings.Reduced==true)
local back=makePlayer(351)
local bd=assert(data.Get(back))
assert(bd.Cash>=500 and bd.Settings.Reduced==true)
local snaps=remotes.DataUpdated.sent[back]
assert(snaps and snaps[#snaps].Settings.Reduced==true)
leave(back)
print("PASS save on leave releases the lock; rejoin restores cash and persisted settings")

-- Another live server holds a fresh lock: Studio uses temporary data and never overwrites it.
store.records.player_352={Data={Cash=999},Lock={SessionId="other-server",Time=os.time()},SavedAt=1}
local q=makePlayer(352)
local qd=assert(data.Get(q))
assert(string.find(warnings[#warnings],"temporary",1,true))
assert(qd.Cash==0)
qd.Cash=5
leave(q)
assert(store.records.player_352.Data.Cash==999 and store.records.player_352.Lock.SessionId=="other-server")

-- A stale lock (older than LockTimeoutSeconds) is taken over and old data is reconciled, not wiped.
store.records.player_353={Data={Cash=42,Version=1},Lock={SessionId="dead-server",Time=os.time()-GameConfig.Data.LockTimeoutSeconds-1},SavedAt=1}
local s=makePlayer(353)
local sd=assert(data.Get(s))
assert(sd.Cash==42 and sd.PenSlots==GameConfig.Pen.StartingSlots and sd.Settings.Audio==true)
assert(store.records.player_353.Lock.SessionId=="test-session")

-- Lock lost mid-session: the save is refused, the player is kicked, and progress stops being granted.
local kicked=false
function s:Kick() kicked=true end
store.records.player_353.Lock={SessionId="other-server",Time=os.time()}
store.records.player_353.Data.Cash=7
assert(data.Save(s,false)==false and kicked and data.Get(s)==nil)
assert(store.records.player_353.Data.Cash==7)
print("PASS foreign fresh locks are respected, stale locks are taken over, lost locks never overwrite")

-- Shutdown: BindToClose saves every loaded player and releases their locks.
local t=makePlayer(354)
data.Get(t).Cash=1234
task.spawn(game.close)
drain()
assert(store.records.player_354.Lock==nil and store.records.player_354.Data.Cash==1234)
print("PASS BindToClose saves and releases every loaded player")
