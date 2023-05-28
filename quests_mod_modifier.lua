if not GLOBAL.SetQuestSystemEnv then
	return
end
GLOBAL.SetQuestSystemEnv()

local STRINGS = GLOBAL.STRINGS


--Adding strings of the different languages for the quests so that I can use GLOBAL.GetQuestString
local string = require "modifier_strings/strings_quests"
local language = GLOBAL.TUNING.QUEST_COMPONENT.LANGUAGE or "en"
if string[language] == nil then
	language = "en"
end
for k,v in pairs(string[language]) do
	STRINGS.QUEST_COMPONENT.QUESTS[k] = v
end

custom_functions["create x y times with rarity z with att a in slot b"] = function(player,amount,item,rarity,slot,attribute,quest_name)
	local amnt = GetCurrentAmount(player,quest_name)
	local function OnForged(inst,data)
		--devprint("onForged", inst, data.item, data.slot, data.mod, data.att)
		if data and data.item then
			if item == nil or item == data.item.prefab then
				if rarity == nil or rarity == data.mod then
					if attribute == nil or attribute == data.att then
						if slot == nil or slot == data.slot then
							amnt = amnt + 1
							player:PushEvent("quest_update",{quest = quest_name,amount = 1})
							if amnt >= amount then
								player:RemoveEventCallback("reforged_item",OnForged)
							end
						end
					end
				end
			end
		end
	end
	player:ListenForEvent("reforged_item",OnForged)
	local function OnForfeitedQuest(player)
		player:RemoveEventCallback("reforged_item",OnForged)
	end
	OnForfeit(player,OnForfeitedQuest,quest_name)
end


local new_goals = {

	{
		text = "Forge x items in their second modifier slot",
		counter = "Items Forged",
		fn = function(inst,amount,quest_name)
			custom_functions["create x y times with rarity z with att a in slot b"](inst,amount,nil,nil,2,nil,quest_name)
		end,
		tex = "anvil.tex", 
		atlas = "images/map_icons/anvil.xml",
		number = 1010,
	},

}

local function CreateRarityGoal(rarity,desc,color,counter)
	local tab = {
		text = "Forge x items with rarity "..desc.."("..color..")",
		counter = desc.." Items Forged",
		fn = function(inst,amount,quest_name)
			custom_functions["create x y times with rarity z with att a in slot b"](inst,amount,nil,rarity,nil,nil,quest_name)
		end,
		tex = "anvil.tex", 
		atlas = "images/map_icons/anvil.xml",
		number = 1000 + counter,
	}
	return tab
end

local rarities = {
	{1,"Worst","Grey"},
	{2,"Bad","Brown"},
	{3,"Normal","No Color"},
	{4,"Good","Green"},
	{5,"Better","Blue"},
	{6,"Very Good","Purple"},
	{7,"Best","Gold"},
	{8,"Rainbow","Rainbow"},
	{9,"Glitch","Glitch"},
}

local counter = 1
for k,v in ipairs(rarities) do
	local tab = CreateRarityGoal(v[1],v[2],v[3],counter)
	counter = counter + 1
	table.insert(new_goals,tab)
end

AddCustomGoals(new_goals,"Modifiers for Equippable Items")

local quests = {
	--1
	{
	name = "The Legendary Weapon",		
	victim = "stalker_atrium", 		
	counter_name = nil, 
	description = GetQuestString("The Legendary Weapon","DESCRIPTION"),
	amount = 1,		
	rewards = {
		glasscutter = 1, 
		}, 
	points = 2200, 
	start_fn = nil, 
	onfinished = function(inst,items) 
		if items then
			for k,v in pairs(items) do
				if v.prefab == "glasscutter" and v.components.mod_modifier ~= nil then
					v.components.mod_modifier:ChangeModifier(1,nil,9)
				end
			end
		end
	end, 
	difficulty = 5,	
	tex = "stalker_atrium.tex",
	atlas = "images/victims.xml",
	hovertext = GetKillString("stalker_atrium",1),
	},
	--2
	{
	name = "The Blacksmith",		
	victim = "", 		
	counter_name = GetQuestString("The Blacksmith","COUNTER"),
	description = GetQuestString("The Blacksmith","DESCRIPTION"),
	amount = 1,		
	rewards = {
		adamantit_ore = 2, 
		hammer = 2
		}, 
	points = 200, 
	start_fn = function(inst) 
		custom_functions["build x y times"](inst,1,"anvil","The Blacksmith")
	end, 
	onfinished = nil, 
	difficulty = 2,	
	tex = "anvil.tex",
	atlas = "images/map_icons/anvil.xml",
	hovertext = GetQuestString("The Blacksmith","HOVER"),
	},
	--3
	{
	name = "The Unfathomable Lucky One",		
	victim = "", 		
	counter_name = GetQuestString("The Unfathomable Lucky One","COUNTER"),
	description = GetQuestString("The Unfathomable Lucky One","DESCRIPTION"),
	amount = 2,		
	rewards = {
		adamantit_ore = 40,
		}, 
	points = 2500, 
	start_fn = function(inst,amount,quest_name) 
		custom_functions["create x y times with rarity z with att a in slot b"](inst,amount,nil,9,nil,nil,quest_name)
	end, 
	onfinished = nil, 
	difficulty = 5,	
	tex = "anvil.tex",
	atlas = "images/map_icons/anvil.xml",
	hovertext = GetQuestString("The Unfathomable Lucky One","HOVER"),
	},
	--4
	{
	name = "The Unfathomable Unlucky One",		
	victim = "", 		
	counter_name = GetQuestString("The Unfathomable Unlucky One","COUNTER"),
	description = GetQuestString("The Unfathomable Unlucky One","DESCRIPTION"),
	amount = 5,		
	rewards = {
		adamantit_ore = 5, 
		dragonheadhat = 1,
		dragonbodyhat = 1,
		dragontailhat = 1,
		}, 
	points = 500, 
	start_fn = function(inst,amount,quest_name) 
		custom_functions["create x y times with rarity z with att a in slot b"](inst,amount,nil,1,nil,nil,quest_name)
	end, 
	onfinished = nil, 
	difficulty = 3,	
	tex = "anvil.tex",
	atlas = "images/map_icons/anvil.xml",
	hovertext = GetQuestString("The Unfathomable Unlucky One","HOVER"),
	},
	--5
	{
	name = "The Forging Apprentice",		
	victim = "", 		
	counter_name = GetQuestString("The Forging Apprentice","COUNTER"),
	description = GetQuestString("The Forging Apprentice","DESCRIPTION"),
	amount = 3,		
	rewards = {
		adamantit_ore = 1, 
		hammer = 1,
		}, 
	points = 125, 
	start_fn = function(inst,amount,quest_name) 
		custom_functions["create x y times with rarity z with att a in slot b"](inst,amount,nil,nil,nil,nil,quest_name)
	end, 
	onfinished = ScaleEnd, 
	difficulty = 1,	
	tex = "anvil.tex",
	atlas = "images/map_icons/anvil.xml",
	hovertext = GetQuestString("The Forging Apprentice","HOVER",3),
	custom_vars_fn = MakeScalable,
	variable_fn = function(inst,quest,data)
		if data and data.scale and GLOBAL.tonumber(data.scale) > 1 then
			local scale = math.max(math.min(5,GLOBAL.tonumber(data.scale)),2)
			local vars = {{3,125},{7,250},{15,500},{30,750},{50,1250}}
			quest.amount = vars[scale][1]
			quest.points = vars[scale][2]
			quest.rewards = {adamantit_ore = 2 * scale,hammer = 1 * scale}
			quest.hovertext = GetQuestString(quest.name,"HOVER",vars[scale][1])
			quest.scale = {scale}
			quest.difficulty = scale
		end
		return quest
	end,
	},
	--6
	{
	name = "The Prepared Adventurer",		
	victim = "", 		
	counter_name = GetQuestString("The Prepared Adventurer","COUNTER"),
	description = GetQuestString("The Prepared Adventurer","DESCRIPTION"),
	amount = 3,		
	rewards = {
		adamantit_ore = 5, 
		trident = 1,
		}, 
	points = 500, 
	start_fn = function(inst) 
		local function GetModifier(item)
			if item and item.components.mod_modifier and item.components.mod_modifier.numbers and GLOBAL.next(item.components.mod_modifier.numbers) ~= nil then
				local ret = math.max(GLOBAL.unpack(item.components.mod_modifier.numbers)) >= 7 and 1 or 0
				return ret
			end
			return 0
		end
		local function OnEquip(inst,data)
			if inst.components.inventory then
				local head = inst.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HEAD)
				local body = inst.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.BODY)
				local hands = inst.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
				local amount = GetModifier(head) + GetModifier(body) + GetModifier(hands)
				inst:PushEvent("quest_update",{quest = "The Prepared Adventurer",set_amount = amount})
				if amount >= 3 then
					inst:RemoveEventCallback("equip",OnEquip)
				end
			end
		end
		local function _OnEquip(inst,data)
			inst:DoTaskInTime(0.1,function() 
				OnEquip(inst,data) 
			end)
		end
		inst:ListenForEvent("equip",_OnEquip)
		local function OnForfeitedQuest(inst)
			inst:RemoveEventCallback("equip",_OnEquip)
		end
		OnForfeit(inst,OnForfeitedQuest,quest_name)
	end, 
	onfinished = nil, 
	difficulty = 4,	
	tex = "anvil.tex",
	atlas = "images/map_icons/anvil.xml",
	hovertext = GetQuestString("The Prepared Adventurer","HOVER"),
	},
	--7
	{
	name = "The Unprepared Adventurer",		
	victim = "", 		
	counter_name = GetQuestString("The Unprepared Adventurer","COUNTER"),
	description = GetQuestString("The Unprepared Adventurer","DESCRIPTION"),
	amount = 3,		
	rewards = {
		adamantit_ore = 1, 
		["Random Item"] = "",
		}, 
	points = 125, 
	start_fn = function(inst) 
		local function GetModifier(item)
			if item and item.components.mod_modifier and item.components.mod_modifier.numbers and GLOBAL.next(item.components.mod_modifier.numbers) ~= nil then
				local ret = math.min(GLOBAL.unpack(item.components.mod_modifier.numbers)) == 1 and 1 or 0
				return ret
			end
			return 0
		end
		local function OnEquip(inst,data)
			if inst.components.inventory then
				local head = inst.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HEAD)
				local body = inst.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.BODY)
				local hands = inst.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
				local amount = GetModifier(head) + GetModifier(body) + GetModifier(hands)
				inst:PushEvent("quest_update",{quest = "The Unprepared Adventurer",set_amount = amount})
				if amount >= 3 then
					inst:RemoveEventCallback("equip",OnEquip)
				end
			end
		end
		local function _OnEquip(inst,data)
			inst:DoTaskInTime(0.1,function() 
				OnEquip(inst,data) 
			end)
		end
		inst:ListenForEvent("equip",_OnEquip)
		local function OnForfeitedQuest(inst)
			inst:RemoveEventCallback("equip",_OnEquip)
		end
		OnForfeit(inst,OnForfeitedQuest,quest_name)
	end, 
	onfinished = function(inst,items)
		local items = {armorwood = {"armor",6},armormarble = {"armor",6},spear = {"damage",6},tentaclespike = {"damage",6},footballhat = {"durability",6},trunkvest_winter = {"coldinsulation",6},hawaiianshirt = {"heatinsulation",6},backpack = {"space",6},}
		local prefab,item = GLOBAL.GetRandomItemWithIndex(items)
		local new_item = GLOBAL.SpawnPrefab(prefab)
		if new_item.components.mod_modifier ~= nil then
			new_item.components.mod_modifier:ChangeModifier(1,item[1],item[2])
		end
		inst.components.inventory:GiveItem(new_item)
	end, 
	difficulty = 1,	
	tex = "anvil.tex",
	atlas = "images/map_icons/anvil.xml",
	hovertext = GetQuestString("The Unprepared Adventurer","HOVER"),
	["reward_Random Item_tex"] = "avatar_random.tex", -- use this to add a reward picture for some that aren't able to be gotten by GetInventoryItemAtlas
	["reward_Random Item_atlas"] = "images/avatars.xml",
	},
	--8
	{
	name = "The Treasure Hunter",		
	victim = "", 		
	counter_name = GetQuestString("The Treasure Hunter","COUNTER"),
	description = GetQuestString("The Treasure Hunter","DESCRIPTION"),
	amount = 1,		
	rewards = {
		adamantit_ore = 1, 
		}, 
	points = 125, 
	start_fn = function(inst,amount,quest_name) 
		local current = GetCurrentAmount(inst,quest_name)
		local function OnWin(inst)
			current = current + 1
			inst:PushEvent("quest_update",{quest = quest_name,amount = 1})
			if current >= amount then
				inst:RemoveEventCallback("won_treasurechase",OnWin)
			end
		end
		inst:ListenForEvent("won_treasurechase",OnWin)
		local function OnForfeitedQuest(inst)
			inst:RemoveEventCallback("won_treasurechase",OnWin)
		end
		OnForfeit(inst,OnForfeitedQuest,quest_name)
	end, 
	onfinished = ScaleEnd, 
	difficulty = 1,	
	tex = "schatzkarte.tex",
	atlas = "images/mod_modifier_images.xml",
	hovertext = GetQuestString("The Treasure Hunter","HOVER",1),
	custom_vars_fn = MakeScalable,
	variable_fn = function(inst,quest,data)
		if data and data.scale and GLOBAL.tonumber(data.scale) > 1 then
			local scale = math.max(math.min(5,GLOBAL.tonumber(data.scale)),2)
			local vars = {{1,125},{2,250},{3,500},{5,1000},{7,2000}}
			local rewards = {
					{adamantit_ore = 2},
					{adamantit_ore = 4, recycled_7 = 1},
					{adamantit_ore = 6, recycled_7 = 1, recycled_8 = 1},
					{adamantit_ore = 8, recycled_7 = 2, recycled_8 = 1},
					{adamantit_ore = 12, recycled_7 = 3, recycled_8 = 2, recycled_9 = 1},
				}
			quest.amount = vars[scale][1]
			quest.points = vars[scale][2]
			quest.rewards = rewards[scale]
			quest.hovertext = GetQuestString(quest.name,"HOVER",vars[scale][1])
			quest.scale = {scale}
			quest.difficulty = scale
		end
		return quest
	end,
	},
	--9
	{
	name = "The Forging Specialist",		
	victim = "", 		
	counter_name = GetQuestString("The Forging Specialist","COUNTER"),
	description = GetQuestString("The Forging Specialist","DESCRIPTION"),
	amount = 3,		
	rewards = {
		adamantit_ore = 5, 
	},
	points = 500, 
	start_fn = function(inst,amount,quest_name) 
		local data = inst.components.quest_component.quests[quest_name] and inst.components.quest_component.quests[quest_name].custom_vars
		local att = data and data.att or "damage"
		custom_functions["create x y times with rarity z with att a in slot b"](inst,amount,nil,nil,nil,att,quest_name)
	end, 
	onfinished = nil, 
	difficulty = 3,	
	tex = "damage.tex",
	atlas = "images/mod_modifier_images.xml",
	hovertext = GetQuestString("The Forging Specialist","HOVER"),
	custom_vars_fn = function(inst)
		local attributes = TUNING.MOD_MODIFIER.ACTIVE_ATTRIBUTES
		local att = attributes[math.random(#attributes)]
		return {att = att}
	end,
	variable_fn = function(inst,quest,data)
		if data then
			local attribute_name = data.att and STRINGS.MOD_MODIFIER.ATTRIBUTES[GLOBAL.string.upper(data.att)] or data.att or "nil"
			quest.counter_name = GetQuestString("The Forging Specialist","COUNTER",attribute_name)
			quest.description = GetQuestString("The Forging Specialist","DESCRIPTION",attribute_name)
			quest.hovertext = GetQuestString("The Forging Specialist","HOVER",attribute_name)
			quest.tex = data.att and data.att..".tex" or quest.tex
			quest.scale = {attribute_name}
		end
		return quest
	end,
	},
	--10
	{
	name = "The Fixer",		
	victim = "", 		
	counter_name = GetQuestString("The Fixer","COUNTER"),
	description = GetQuestString("The Fixer","DESCRIPTION"),
	amount = 5,		
	rewards = {
		schatzkarte = 1,
		recycled_7 = 1,
		}, 
	points = 500, 
	start_fn = function(inst,amount,quest_name) 
		local current = GetCurrentAmount(inst,quest_name)
		local function OnRepair(inst,data)
			if data then
				if data.repairitem and data.repairitem.prefab == "adamantit_ore" then
					current = current + 1
					inst:PushEvent("quest_update",{quest = quest_name,amount = 1})
					if current >= amount then
						inst:RemoveEventCallback("modifier_repair",OnRepair)
					end
				end
			end
		end
		inst:ListenForEvent("modifier_repair",OnRepair)
		local function OnForfeitedQuest(inst)
			inst:RemoveEventCallback("modifier_repair",OnRepair)
		end
		OnForfeit(inst,OnForfeitedQuest,quest_name)
	end, 
	onfinished = nil, 
	difficulty = 3,	
	tex = "adamantit_ore.tex",
	atlas = "images/mod_modifier_images.xml",
	hovertext = GetQuestString("The Fixer","HOVER"),
	},

}

AddQuests(quests)