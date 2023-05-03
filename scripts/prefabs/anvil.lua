require "prefabutil"
require "recipe"
require "modutil"

--local ITEM_QUANTITY_CONFIG = TUNING.MOD_MODIFIER.ITEM_QUANTITY_CONFIG or 1

local assets =
{
	Asset("ANIM", "anim/anvil.zip"),
}

local prefabs = 
{
	"collapse_small",
	"collapse_big",
	"ancient_altar_broken_ruinsrespawner_inst",
	"ancient_altar_ruinsrespawner_inst",
}

local anvilitemlist = TUNING.MOD_MODIFIER.ANVILITEMLIST
local highermodifier = TUNING.MOD_MODIFIER.HIGHER_CHANCES

local attribute_list = {
	speed = 1,
	durability = 2,
	damage = 3,
	armor = 4,
	range = 5,
	coldinsulation = 6,
	heatinsulation = 7,
	waterproofer = 8,
	glowingrange = 9,
	efficiency = 10,
	space = 11,
	magic = 12,
	leech = 13,
	sanityregeneration = 14,
	hungerreduction = 15,
}

local function SetNewModifiers(item,slot,chosen_attribute,chances)
	local mod_num = chances and weighted_random_choice(chances) or nil
	--print("SetNewModifiers",item,slot,chosen_attribute,chances,mod_num)
	item.components.mod_modifier:ChangeModifier(slot,chosen_attribute,mod_num)
end


local function ReForge(inst, player, slot, attribute, recycled, realistic)
	devprint("ReForge",inst,player,slot,attribute,recycled, realistic)
	local item = inst.components.container:GetItemInSlot(1)			  	--Item that changes modifier

	if item == nil or slot == nil or item.components.mod_modifier == nil then 
		print("[Modifier] Something went wrong during the forging, an item is missing:",item,slot,attribute)
		return
	end

	local chosen_attribute_num
	if TUNING.MOD_MODIFIER.REALISTIC == 0 or realistic then
		local possible_attributes = item.components.mod_modifier:GetEquipment()
		if not table.contains(possible_attributes,attribute_list[attribute]) then
			chosen_attribute_num,attribute = item.components.mod_modifier:GiveRealisticAttribute()
		end
		devprint(chosen_attribute_num,attribute)
		devdumptable(possible_attributes)
	end
	devprint("SetNewModifiers",item,slot,attribute, recycled and highermodifier[recycled])
	SetNewModifiers(item,slot,attribute, recycled and highermodifier[recycled])

	if not TUNING.MOD_MODIFIER.DURABILITY then
		local components = {"finiteuses","fueled","perishable","armor"}
		for k,v in ipairs(components) do
			if item.components[v] then
				item.components[v]:SetPercent(1)
			end
		end
	end

	local fx = SpawnPrefab("collapse_big")
	fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
	fx:SetMaterial("stone")

	--Fling the new item with the modifier out, destroy all the remaining items and give the excess items back
	inst:DoTaskInTime(0.1, function()
		if TUNING.MOD_MODIFIER.GIVEITEM == 1 then
			player.components.inventory:GiveItem(item)
		elseif TUNING.MOD_MODIFIER.GIVEITEM == 0 then
			inst.components.container:DropItemBySlot(1)
			inst.components.lootdropper:FlingItem(item)
		end
	end)

	inst.components.container:Close()

	player:PushEvent("reforged_item",
		{	item = item,
			mod = item.components.mod_modifier.numbers[slot],
			att = item.components.mod_modifier.attributenumbers[slot], 
			slot = slot})

end

----------------------------------

local function onbuilt(inst)
	local fx = SpawnPrefab("collapse_big")
	fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
	fx:SetMaterial("stone")
end

local function onhammered(inst, worker)
    if inst.components.burnable ~= nil and inst.components.burnable:IsBurning() then
        inst.components.burnable:Extinguish()
    end
    inst.components.lootdropper:DropLoot()
    if inst.components.container ~= nil then
        inst.components.container:DropEverything()
    end
    local fx = SpawnPrefab("collapse_big")
    fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
    fx:SetMaterial("metal")
    inst:Remove()
end

local function onhit(inst, worker)
    if not inst:HasTag("burnt") then
        if inst.components.container ~= nil then
            inst.components.container:DropEverything()
            inst.components.container:Close()
        end
    end
end

----------------------------------

local function MakePrototyper(inst)

end

local function OnGetItem(inst,data)
	local item = data.item
	if item then
		for i = 9,7,-1 do
			if item:HasTag("mod_modified_"..i) then
				inst:AddTag("recyclable_item")
				return
			end
		end
	end
end

local function OnLoseItem(inst)
	inst:RemoveTag("recyclable_item")
end

----------------------------------


local function onsave(inst, data)
	 if inst:HasTag("burnt") or (inst.components.burnable ~= nil and inst.components.burnable:IsBurning()) then
         data.burnt = true
     end
end

local function onload(inst, data)
	 if data ~= nil and data.burnt then
        inst.components.burnable.onburnt(inst)
    end
end
----------------------------------

local function fn()
	local inst = CreateEntity()

	inst.entity:AddTransform()
	inst.entity:AddAnimState()
	inst.entity:AddMiniMapEntity()
	inst.entity:AddSoundEmitter()
	inst.entity:AddNetwork()

	MakeObstaclePhysics(inst, 0.8, 1.2)

	
	inst.MiniMapEntity:SetPriority(5)
	inst.MiniMapEntity:SetIcon("anvil.tex")

	inst.AnimState:SetBank("anvil")
	inst.AnimState:SetBuild("anvil")
	inst.AnimState:PlayAnimation("idle")
	inst.Transform:SetScale(0.4, 0.4, 0.4)
	
	inst:AddTag("structure")
	inst:AddTag("anvil")

	inst.entity:SetPristine()
	
	if not TheWorld.ismastersim then
		return inst
	end
	
	inst:AddComponent("container")
    inst.components.container:WidgetSetup("anvil")
    inst.components.container.CanTakeItemInSlot = function(self,item,slot)
    	local bool = item and item.components.inventoryitem ~= nil and (slot == nil or (slot >= 1 and slot <= self.numslots)) 
    		and not (GetGameModeProperty("non_item_equips") and item.components.equippable ~= nil)
    		and (self.itemtestfn == nil or self:itemtestfn(item, slot))
    	return bool
	end
	inst.components.container.skipopensnd = true
	inst.components.container.skipclosesnd = true

	inst:AddComponent("inspectable")

	inst:AddComponent("lootdropper")
	
	inst:AddComponent("workable")
	inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
	inst.components.workable:SetWorkLeft(7)
	inst.components.workable:SetOnFinishCallback(onhammered)
	inst.components.workable:SetOnWorkCallback(onhit)

	if inst.components.prototyper == nil then
		inst:AddComponent("prototyper")
	end
	inst.components.prototyper.trees = TUNING.PROTOTYPER_TREES.ANVIL_ONE
	inst.components.prototyper.onactivate = function(inst, doer, recipe)
		devprint("onactivate", inst, doer, recipe)
		if recipe then
			local recipe_values = string.split(recipe.name, "@")
			devdumptable(recipe_values)
			local slot = tonumber(recipe_values[2])
			local recycled = tonumber(recipe_values[3])
			if recipe_values[1] == "randommodrealistic" then
				local item = inst.components.container:GetItemInSlot(1)
				if item == nil then
					return
				end
				local possible_attributes = item.components.mod_modifier:GetEquipment()
				local attribute = possible_attributes[math.random(#possible_attributes)]
				--devprint("random_mod_realistic", inst,doer,slot,attribute)
				ReForge(inst,doer,slot,attribute,recycled,true)
			elseif recipe_values[1] == "randommod" then
				local attribute = GetRandomItemWithIndex(attribute_list)
				--devprint("random_mod", inst,doer,slot,attribute)
				ReForge(inst,doer,slot,attribute,recycled)
			else

				local attribute = TUNING.MOD_MODIFIER.ANVILITEMLIST[recipe_values[1]] and TUNING.MOD_MODIFIER.ANVILITEMLIST[recipe_values[1]][1]
				devprint(recipe.name,slot,attribute,recipe.recycled)
				ReForge(inst,doer,slot,attribute,recycled)
			end
		end
	end

	inst:ListenForEvent("onbuilt", onbuilt)
	
	MakeHauntableWork(inst)
	
	inst.ReForge = ReForge
	
	inst.OnSave = onsave 
	inst.OnLoad = onload

	inst:ListenForEvent("itemget",OnGetItem)
	inst:ListenForEvent("itemlose",OnLoseItem)

	inst:DoTaskInTime(0,function(inst)
		if not inst.components.container:IsEmpty() then
			MakePrototyper(inst)
		end
	end)

	return inst
end

return Prefab( "anvil", fn, assets, prefabs),
		MakePlacer( "anvil_placer", "anvil", "anvil", "idle", nil, nil, nil, 0.4) 
