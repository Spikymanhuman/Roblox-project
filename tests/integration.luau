server.Main.Load()
drain()

local plotService=require(services.PlotService)
local data=require(services.DataService)
local pen=require(services.PenService)
local remotes=game.ReplicatedStorage.Remotes
local player=makePlayer(341)
local d=assert(data.Get(player))
local plot=assert(plotService.GetPlot(player))
player.Character.HumanoidRootPart.Position=plot.ThrowSpot.Position
assert(d.Cash==0 and d.ArmStrength==1 and d.PenSlots==4 and #d.Pen==0)
assert(plot.Name=="Plot1" and plot:GetAttribute("OwnerUserId")==player.UserId)
assert(remotes.DataUpdated.sent[player][1].PenCount==0)

clock=clock+.1
remotes.ReleaseThrow.OnServerEvent:Fire(player)
assert(#d.Pen==0)
assert(remotes.RequestThrowStart.OnServerInvoke(player,"not an allowed argument")==nil)
local response=remotes.RequestThrowStart.OnServerInvoke(player)
assert(response.Start==clock)
clock+=1/(4*GameConfig.Throw.MeterCyclesPerSecond)
remotes.ReleaseThrow.OnServerEvent:Fire(player)
drain()
assert(#d.Pen==1 and d.Pen[1].Id=="PuffballSheep" and d.Pen[1].Variant=="Normal")
assert(d.Index.PuffballSheep_Normal and d.Caught==1)
assert(pen.Income(player,d)==1)
local catch=remotes.ThrowResult.sent[player][1]
assert(catch.Perfect==true and catch.ZoneId=="Meadow" and catch.Power>.999)
print("PASS server boots, loads a local player, rejects wrong input, and awards the starter")

local before=d.Cash
remotes.BuyItem.OnServerEvent:Fire(player,"Forest")
assert(d.Cash==before and not d.ZonesUnlocked.Forest)
remotes.BuyItem.OnServerEvent:Fire(player,"Rope")
assert(d.RopeTier==1)
d.Cash=5000
remotes.BuyItem.OnServerEvent:Fire(player,"Rope")
assert(d.RopeTier==2 and d.Cash==4500 and d.TutorialDone)
remotes.BuyItem.OnServerEvent:Fire(player,"Zone:Forest")
assert(d.ZonesUnlocked.Forest and d.Cash==2000)
remotes.SellCritter.OnServerEvent:Fire(player,0)
assert(#d.Pen==1)
remotes.SellCritter.OnServerEvent:Fire(player,1)
assert(#d.Pen==0 and d.Cash==2030)
assert(d.Index.PuffballSheep_Normal)
print("PASS server pricing, unlock order, valid selling, and persistent Index state")

local old=d.ArmStrength
player.Character.HumanoidRootPart.Position=Vector3.zero
remotes.TrainRep.OnServerEvent:Fire(player)
assert(d.ArmStrength==old)
player.Character.HumanoidRootPart.Position=plot.TrainingPost.Position
remotes.TrainRep.OnServerEvent:Fire(player)
assert(d.ArmStrength==old+1)
remotes.TrainRep.OnServerEvent:Fire(player)
assert(d.ArmStrength==old+1)
before=d.Cash
remotes.ClaimReward.OnServerEvent:Fire(player,"Daily")
assert(d.Cash==before+100)
remotes.ClaimReward.OnServerEvent:Fire(player,"Daily")
assert(d.Cash==before+100)
local second=makePlayer(342)
assert(plotService.GetPlot(second).Name~="Plot1")
assert(data.Get(second).Cash==0)
print("PASS training distance/cooldown, one-time daily reward, and separate players and plots")
