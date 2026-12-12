--!strict
local Config=require(game:GetService("ReplicatedStorage").Shared.GameConfig)
local Index={}
local ui: any
function Index.Init(registry: any) ui=registry.UIController end
function Index.Render(variant: string,d: any)
	for _,zone in Config.Zones do
		local count=0;local entries={}
		for _,tier in Config.Rarity do
			local c=Config.CrittersByZoneAndRarity[zone.Id][tier.Id]
			local known=d.Index[c.Id.."_"..variant]
			if known then count+=1 end
			table.insert(entries,(if known then c.Name else "???").."  ·  "..tier.Id)
		end
		ui.TextRow(("%s   %d / %d"):format(zone.Name,count,#Config.Rarity),table.concat(entries,"   |   "))
	end
end
return Index
