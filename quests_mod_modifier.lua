if not GLOBAL.SetQuestSystemEnv then
	return
end
GLOBAL.SetQuestSystemEnv()

local STRINGS = GLOBAL.STRINGS


--Adding strings of the different languages for the quests so that I can use GLOBAL.GetQuestString
local string = require "modifier_strings/strings_quests"
local language = TUNING.QUEST_COMPONENT.LANGUAGE or "en"
if string[language] == nil then
	language = "en"
end
for k,v in pairs(string[language]) do
	STRINGS.QUEST_COMPONENT.QUESTS[k] = v
end

custom_functions["create x y times with rarity z with att a in slot b"] = function(player,amount,item,rarity,slot,attribute,quest_name)
	rarity = type(rarity) == "number" and {[rarity] = true} or rarity
	devprint("custom_functions[\"create x y times with rarity z with att a in slot b\"]", player,amount,item,rarity,slot,attribute,quest_name)
	local amnt = GetCurrentAmount(player,quest_name)
	local function OnForged(inst,data)
		--devprint("onForged", inst, data.item, data.slot, data.mod, data.att)
		if data and data.item then
			if item == nil or item == data.item.prefab then
				if rarity == nil or rarity[data.mod] then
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

local function MakeQuest(name, victim, amount, rewards, points, start_fn, end_fn, difficulty, tex, atlas, variable, custom_vars)
	local quest = {
		{
			name = name,
			victim = victim,
			counter_name = GetQuestString(name, "COUNTER"),
			description = GetQuestString(name, "DESCRIPTION"),
			amount = amount,
			rewards = rewards,
			points = points,
			start_fn = start_fn,
			onfinished = end_fn,
			difficulty = difficulty,
			tex = tex,
			atlas = atlas or "images/mod_modifier_images.xml",
			custom_vars_fn = custom_vars,
		}
	}
	if variable then
		quest.variable_fn = function(inst,var_quest,data)
			if data and data.scale and GLOBAL.tonumber(data.scale) > 1 then
				local scale = math.max(math.min(5,GLOBAL.tonumber(data.scale)),2)
				local vars = variable[1]
				local var_rewards = variable[2]
				var_quest.amount = vars[scale][1]
				var_quest.points = vars[scale][2]
				var_quest.rewards = var_rewards[scale]
				var_quest.hovertext = GetQuestString(name,"HOVER",vars[scale][1])
				var_quest.scale = {scale}
				var_quest.difficulty = scale
			end
			return var_quest
		end
	end
end

local function customUnpack(tab)
	local i, v = GLOBAL.next(tab)
	if not i or not v then
		return
	end
	tab[i] = nil
	return v, customUnpack(tab)
end

local quests = {
	--1
	{
		name = "The Legendary Weapon",
		victim = "stalker_atrium",
		counter_name = nil,
		description = GetQuestString("The Legendary Weapon","DESCRIPTION"),
		amount = 1,
		rewards = {
			voidcloth_scythe = 1,
		},
		points = 2200,
		start_fn = nil,
		onfinished = function(inst,items)
			if items then
				for k,v in pairs(items) do
					if v.prefab == "voidcloth_scythe" and v.components.mod_modifier ~= nil then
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
		start_fn = function(inst, amount, quest_name)
			custom_functions["build x y times"](inst, amount, "anvil", quest_name)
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
			adamantit_ore = 2,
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
		start_fn = function(inst, amount, quest_name)
			local function GetModifier(item)
				if item and item.components.mod_modifier and item.components.mod_modifier.numbers and GLOBAL.next(item.components.mod_modifier.numbers) ~= nil then
					local ret = math.max(customUnpack(GLOBAL.shallowcopy(item.components.mod_modifier.numbers))) >= 7 and 1 or 0
					return ret
				end
				return 0
			end
			local function OnEquip(inst,data)
				if inst.components.inventory then
					local head = inst.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HEAD)
					local body = inst.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.BODY)
					local hands = inst.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
					local num = GetModifier(head) + GetModifier(body) + GetModifier(hands)
					inst:PushEvent("quest_update",{quest = "The Prepared Adventurer",set_amount = num})
					if num >= 3 then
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
		start_fn = function(inst, amount, quest_name)
			local function GetModifier(item)
				if item and item.components.mod_modifier and item.components.mod_modifier.numbers and GLOBAL.next(item.components.mod_modifier.numbers) ~= nil then
					local ret = math.min(customUnpack(GLOBAL.shallowcopy(item.components.mod_modifier.numbers))) == 1 and 1 or 0
					return ret
				end
				return 0
			end
			local function OnEquip(inst,data)
				if inst.components.inventory then
					local head = inst.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HEAD)
					local body = inst.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.BODY)
					local hands = inst.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
					local num = GetModifier(head) + GetModifier(body) + GetModifier(hands)
					inst:PushEvent("quest_update",{quest = "The Unprepared Adventurer",set_amount = num})
					if num >= 3 then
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
			_OnEquip(inst)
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
		custom_vars_fn = function(inst, amount, quest_name)
			--Make quest only scalable such that it returns either the max or one before
			return MakeScalable(inst, amount, quest_name, function(max_scale)
				return math.random(math.max(max_scale-1, 1), max_scale)
			end)
		end,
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
	--11
	{
		name = "A Specific Treasure",
		victim = "",
		counter_name = GetQuestString("A Specific Treasure","COUNTER", string[language]["A Specific Treasure"][1]),
		description = GetQuestString("A Specific Treasure","DESCRIPTION", string[language]["A Specific Treasure"][1]),
		amount = 1,
		rewards = {
			adamantit_ore = 1,
		},
		points = 125,
		start_fn = function(inst,amount,quest_name)
			local current = GetCurrentAmount(inst,quest_name)
			local data = inst.components.quest_component.quests[quest_name] and inst.components.quest_component.quests[quest_name].custom_vars
			local chase_diff = data and data.scale or 1
			local function OnWin(inst, diff)
				if diff == chase_diff then
					current = current + 1
					inst:PushEvent("quest_update",{quest = quest_name,amount = 1})
					if current >= amount then
						inst:RemoveEventCallback("won_treasurechase",OnWin)
					end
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
		hovertext = GetQuestString("A Specific Treasure","HOVER", string[language]["A Specific Treasure"][1]),
		custom_vars_fn = function(inst, amount, quest_name)
			return {scale = math.random(1,3)}
		end,
		variable_fn = function(inst,quest,data)
			if data and data.scale and GLOBAL.tonumber(data.scale) > 1 then
				local scale = GLOBAL.tonumber(data.scale)
				local vars = {{1,125},{3,500},{5,1500}}
				local rewards = {
					{adamantit_ore = 2},
					{adamantit_ore = 4, recycled_7 = 1},
					{adamantit_ore = 8, recycled_7 = 2, recycled_8 = 1},
				}
				if TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS > 2 then
					rewards[2].chlorophyte_ore = 1
					if TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS > 3 then
						rewards[3].luminite_ore = 1
					else
						rewards[3].chlorophyte_ore = 1
					end
				end
				quest.difficulty = vars[scale][1]
				quest.points = vars[scale][2]
				quest.rewards = rewards[scale]
				quest.hovertext = GetQuestString(quest.name,"HOVER",string[language]["A Specific Treasure"][scale])
				quest.description = GetQuestString(quest.name,"DESCRIPTION",string[language]["A Specific Treasure"][scale])
				quest.counter_name = GetQuestString(quest.name,"COUNTER",string[language]["A Specific Treasure"][scale])
				quest.scale = {scale}
			end
			return quest
		end,
	},
	--12
	{
		name = "The Ore Trader",
		victim = "",
		counter_name = GetQuestString("The Ore Trader","COUNTER", string[language]["The Ore Trader"][1]),
		description = GetQuestString("The Ore Trader","DESCRIPTION", string[language]["The Ore Trader"][1]),
		amount = 5,
		rewards = {
			adamantit_ore = 1,
		},
		points = 125,
		start_fn = function(inst,amount,quest_name)
			local data = inst.components.quest_component.quests[quest_name] and inst.components.quest_component.quests[quest_name].custom_vars
			local scale = data and data.scale or 2
			local ore = {
				"goldnugget",
				"adamantit_ore",
				"chlorophyte_ore",
			}
			custom_functions["trade x amount of item y with pigking"](inst, amount, ore[scale], quest_name)
		end,
		difficulty = 3,
		tex = "goldnugget.tex",
		atlas = "images/mod_modifier_images.xml",
		hovertext = GetQuestString("The Ore Trader","HOVER", string[language]["The Ore Trader"][1]),
		custom_vars_fn = function(inst, amount, quest_name)
			--TODO maybe add a way to trade something such that you can receive adamantite ore
			return {scale = math.random(2,TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS - 1)}
		end,
		variable_fn = function(inst,quest,data)
			if data and data.scale and GLOBAL.tonumber(data.scale) > 1 then
				local scale = GLOBAL.tonumber(data.scale)
				local vars = {{1,125},{3,500},{5,1500}}
				local rewards = {
					{adamantit_ore = 1},
					{chlorophyte_ore = 1, recycled_7 = 1},
					{luminite_ore = 1, recycled_8 = 1},
				}
				quest.difficulty = vars[scale][1]
				quest.points = vars[scale][2]
				quest.rewards = rewards[scale]
				quest.hovertext = GetQuestString(quest.name,"HOVER",string[language]["The Ore Trader"][scale])
				quest.description = GetQuestString(quest.name,"DESCRIPTION",string[language]["The Ore Trader"][scale])
				quest.counter_name = GetQuestString(quest.name,"COUNTER",string[language]["The Ore Trader"][scale])
				local texes = {"adamantit_ore.tex", "chlorophyte_ore.tex"}
				quest.tex = texes[scale-1]
				quest.atlas = "images/mod_modifier_images.xml"
			end
			return quest
		end,
	},
	--13
	{
		name = "Lucky Guy",
		victim = "",
		counter_name = GetQuestString("Lucky Guy","COUNTER"),
		description = GetQuestString("Lucky Guy","DESCRIPTION", 3, 3),
		amount = 3,
		rewards = {
			recycled_8 = 1,
			adamantit_ore = 4,
		},
		points = 2500,
		start_fn = function(inst,amount,quest_name)
			custom_functions["create x y times with rarity z with att a in slot b"](inst,amount,nil,
					{[7] = true, [8] = true, [9] = true},
					nil,nil,quest_name)
		end,
		onfinished = nil,
		difficulty = 4,
		tex = "anvil.tex",
		atlas = "images/map_icons/anvil.xml",
		hovertext = GetQuestString("Lucky Guy","HOVER", 3),
	},
}


local function RemoveQuest(tab,quest_name)
	for k,v in ipairs(tab) do
		if v.name == quest_name then
			table.remove(tab,k)
		end
	end
end

if TUNING.MOD_MODIFIER.FINISHED == 0 then
	RemoveQuest(quests, "The Fixer")
end

if TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS < 3 then
	RemoveQuest(quests, "The Ore Trader")
end

AddQuests(quests, "Modifiers for Equippable Items")
RegisterQuestModIcon("Modifiers for Equippable Items", "images/anvil.xml", "anvil.tex")