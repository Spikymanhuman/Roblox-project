--!strict
local MarketplaceService=game:GetService("MarketplaceService")
local Players=game:GetService("Players")
local Config=require(game:GetService("ReplicatedStorage").Shared.GameConfig)
local Monetization={}
local ownership: {[Player]:{[string]:boolean}}={}
local busy: {[string]:boolean}={}
local services: any

function Monetization.Has(p: Player,key: string): boolean
	return ownership[p]~=nil and ownership[p][key]==true
end

local function cache(p: Player)
	local result={}
	ownership[p]=result
	for key,pass in Config.Passes do
		if pass.Id>0 then
			local ok,owned=pcall(function() return MarketplaceService:UserOwnsGamePassAsync(p.UserId,pass.Id) end)
			if ok and owned then result[key]=true end
		end
	end
end

function Monetization.Init(registry: any) services=registry end

function Monetization.Start()
	Players.PlayerAdded:Connect(cache)
	Players.PlayerRemoving:Connect(function(p) ownership[p]=nil end)
	for _,p in Players:GetPlayers() do task.spawn(cache,p) end
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(p,passId,purchased)
		if not purchased then return end
		for key,pass in Config.Passes do
			if pass.Id>0 and pass.Id==passId and ownership[p] then ownership[p][key]=true;services.PenService.Push(p) end
		end
	end)
	MarketplaceService.ProcessReceipt=function(receipt)
		local key
		for name,product in Config.Products do if product.Id>0 and product.Id==receipt.ProductId then key=name;break end end
		local p=Players:GetPlayerByUserId(receipt.PlayerId)
		local d=p and services.DataService.Get(p)
		if not key or not p or not d or busy[receipt.PurchaseId] then return Enum.ProductPurchaseDecision.NotProcessedYet end
		busy[receipt.PurchaseId]=true
		local ok,saved=pcall(function()
			if not table.find(d.GrantedPurchases,receipt.PurchaseId) then
				local product=Config.Products[key]
				if key=="InstantTraining" then
					d.ArmStrength+=product.RepCount*Config.Training.Tiers[d.TrainingTier].StrengthPerRep
				elseif key=="CashBoost15" then
					d.Boosts.CashX2Until=math.max(d.Boosts.CashX2Until,os.time())+product.DurationSeconds
				else
					services.PenService.Credit(d,math.floor(math.max(product.MinimumCash,services.PenService.Income(p,d)*product.IncomeSeconds)))
				end
				table.insert(d.GrantedPurchases,receipt.PurchaseId)
				while #d.GrantedPurchases>Config.Data.GrantHistoryLimit do table.remove(d.GrantedPurchases,1) end
			end
			return services.DataService.Save(p,false)
		end)
		busy[receipt.PurchaseId]=nil
		if ok and saved then
			services.PenService.Push(p)
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
end

return Monetization
