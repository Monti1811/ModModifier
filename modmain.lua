PrefabFiles = {
	"modifier_ores",
	"modifier_duelist",

	"anvil",
	"schatzkarte",
	"schatztruhe",
	"treasurechasechest",
}

PreloadAssets = {
	Asset("ATLAS", "images/loadingtip_anvil.xml"),
	Asset("IMAGE", "images/loadingtip_anvil.tex"),
}

ReloadPreloadAssets()

Assets = {
	
	Asset("ANIM", "anim/anvil.zip"),
	Asset("ANIM", "anim/adamantit.zip"),
	Asset("ANIM", "anim/chlorophyte_ore.zip"),
	Asset("ANIM", "anim/luminite_ore.zip"),
	Asset("ANIM", "anim/schatztruhe.zip"),
	Asset("ANIM", "anim/schatzkarte.zip"),
	Asset("ANIM", "anim/ui_anim_modifier.zip"),
	Asset("ANIM", "anim/recycled.zip"),

	Asset("ATLAS", "images/mod_modifier_images.xml"),
	Asset("ATLAS", "images/map_icons/schatztruhe.xml"),
	Asset("ATLAS", "images/map_icons/anvil.xml"),
	Asset("ATLAS", "images/map_icons/treasurechasechest.xml"),

	Asset("ATLAS", "images/anvil.xml"),

	Asset("ATLAS", "images/loadingtip_anvil.xml"),
	Asset("IMAGE", "images/loadingtip_anvil.tex"),

}

AddMinimapAtlas("images/map_icons/anvil.xml")
AddMinimapAtlas("images/map_icons/schatztruhe.xml")
AddMinimapAtlas("images/map_icons/treasurechasechest.xml")

RegisterInventoryItemAtlas("images/mod_modifier_images.xml","adamantit_ore.tex")
RegisterInventoryItemAtlas("images/mod_modifier_images.xml","chlorophyte_ore.tex")
RegisterInventoryItemAtlas("images/mod_modifier_images.xml","luminite_ore.tex")
RegisterInventoryItemAtlas("images/mod_modifier_images.xml","schatzkarte.tex")
RegisterInventoryItemAtlas("images/mod_modifier_images.xml","recycled_7.tex")
RegisterInventoryItemAtlas("images/mod_modifier_images.xml","recycled_8.tex")
RegisterInventoryItemAtlas("images/mod_modifier_images.xml","recycled_9.tex")

local require = GLOBAL.require
local STRINGS = GLOBAL.STRINGS
local Vector3 = GLOBAL.Vector3
local containers = require "containers"
local unpack = GLOBAL.unpack
local Image = require "widgets/image"
local EQUIPSLOTS = GLOBAL.EQUIPSLOTS
local TUNING = GLOBAL.TUNING

----------------------------------Modifiable Check Function-----------------------------------------------

local function IsModifiable(inst)
	--need to check for component and replica as it's used on the client and on the server
	if (inst.components.equippable ~= nil or inst.replica.equippable ~= nil) 
		and (inst.components.inventoryitem ~= nil or inst.replica.inventoryitem ~= nil) 
		and not inst:HasTag("heavy") and not inst:HasTag("slurper") then
		if GLOBAL.TUNING.MOD_MODIFIER.BACKPACKS == 1 then 
			return true
		elseif not inst:HasTag("backpack") then
			return true
		end		
	end
	return false
end

-------------------------------Mod Configs-------------------------------------

local COLOURS_CONFIG = GetModConfigData("COLOURS")
local ANVIL_CONFIG = GetModConfigData("ANVIL")
GLOBAL.TUNING.MOD_MODIFIER = {}
GLOBAL.TUNING.MOD_MODIFIER.CHANCE_MODIFIER = GetModConfigData("CHANCE_MODIFIER") or 1
GLOBAL.TUNING.MOD_MODIFIER.CHANCE_MODIFIER2 = GetModConfigData("CHANCE_MODIFIER2") or 0.05
GLOBAL.TUNING.MOD_MODIFIER.ITEM_QUANTITY_CONFIG = GetModConfigData("ITEM_QUANTITY_CONFIG") or 1
GLOBAL.TUNING.MOD_MODIFIER.DURABILITY = GetModConfigData("durability_same") or false
GLOBAL.TUNING.MOD_MODIFIER.RANGE_MOD = GetModConfigData("MODIFIER") or 1
GLOBAL.TUNING.MOD_MODIFIER.HAMMER_PRICE = GetModConfigData("HAMMER_PRICE") or 0.25
GLOBAL.TUNING.MOD_MODIFIER.BACKPACKS = GetModConfigData("BACKPACKS") or 0
GLOBAL.TUNING.MOD_MODIFIER.REALISTIC = GetModConfigData("REALISTIC") or 1
GLOBAL.TUNING.MOD_MODIFIER.GLOWING = GetModConfigData("GLOWING") or 1
GLOBAL.TUNING.MOD_MODIFIER.ADAMANTIT = GetModConfigData("ADAMANTIT") or 0.2
GLOBAL.TUNING.MOD_MODIFIER.HUNTS = GetModConfigData("HUNTS") or 1
GLOBAL.TUNING.MOD_MODIFIER.HUNTS_DIFFICULTY = GetModConfigData("HUNTS_DIFFICULTY") or 1
GLOBAL.TUNING.MOD_MODIFIER.HUNTS_PROB = GetModConfigData("HUNTS_PROB") or 0.05
GLOBAL.TUNING.MOD_MODIFIER.HUNTS_BOSSES = GetModConfigData("HUNTS_BOSSES")
GLOBAL.TUNING.MOD_MODIFIER.FINISHED = GetModConfigData("FINISHED") or 0
GLOBAL.TUNING.MOD_MODIFIER.REPAIR = GetModConfigData("REPAIR") or 2
GLOBAL.TUNING.MOD_MODIFIER.MORE_MODIFIERS = GetModConfigData("MORE_MODIFIERS") or 1 
GLOBAL.TUNING.MOD_MODIFIER.GIVEITEM = GetModConfigData("GIVEITEM") or 0
GLOBAL.TUNING.MOD_MODIFIER.CHANCE_8 = GetModConfigData("CHANCE_8") or 12.5
GLOBAL.TUNING.MOD_MODIFIER.CHANCE_9 = GetModConfigData("CHANCE_9") or 1.25
GLOBAL.TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS = GetModConfigData("MAX_AMOUNT_MODIFIERS") or 2
GLOBAL.TUNING.MOD_MODIFIER.PROB_HUNTS_BOSSES = GetModConfigData("PROB_HUNTS_BOSSES") or 1
GLOBAL.TUNING.MOD_MODIFIER.TREASURECHASEDIST = GetModConfigData("TREASURECHASEDIST") or 0
GLOBAL.TUNING.MOD_MODIFIER.LANGUAGE = GetModConfigData("LANGUAGE") or "en"
GLOBAL.TUNING.MOD_MODIFIER.NO_SAME_MODS = GetModConfigData("NO_SAME_MODS")
GLOBAL.TUNING.MOD_MODIFIER.RETICULE = GetModConfigData("RETICULE")
GLOBAL.TUNING.MOD_MODIFIER.ANVIL_WIDGET = GetModConfigData("ANVIL_WIDGET")

for i = 1,16 do
	GLOBAL.TUNING.MOD_MODIFIER["ATTRIBUTE_"..i] = GetModConfigData("ATTRIBUTE_"..i)
end

GLOBAL.TUNING.MOD_MODIFIER.ANVILITEMLIST = {
	--item_for_forging = 	{attribute,attributenumber,amount of items needed}
	feather_robin_winter = 	{"speed",				1,	5},
	boneshard = 			{"durability",			2,	10},
	houndstooth = 			{"damage",				3,	20},
	marble = 				{"armor",				4,	12},
	twigs =					{"range",				5,	20},
	beefalowool = 			{"coldinsulation",		6,	10},
	ice =					{"heatinsulation",		7,	20},
	honey = 				{"waterproofer",		8,	20},
	lightbulb = 			{"glowingrange",		9,	20},
	flint = 				{"efficiency",			10,	20},
	rope = 					{"space",				11,	7},
	purplegem = 			{"magic",				12,	4},
	batwing = 				{"leech",				13,	10},
	petals = 				{"sanityregeneration",	14,	10},
	slurper_pelt = 			{"hungerreduction",		15,	4},
	saltrock = 				{"preservation", 		16, 6},
}

GLOBAL.TUNING.MOD_MODIFIER.ATTRIBUTES_NAMES = {

	[1] = "speed",
	[2] = "durability",
	[3] = "damage",
	[4] = "armor",
	[5] = "range",
	[6] = "coldinsulation",
	[7] = "heatinsulation",
	[8] = "waterproofer",
	[9] = "glowingrange",
	[10] = "efficiency",
	[11] = "space",
	[12] = "magic",
	[13] = "leech",
	[14] = "sanityregeneration",
	[15] = "hungerreduction",
	[16] = "preservation",
}
local attributes_name = GLOBAL.TUNING.MOD_MODIFIER.ATTRIBUTES_NAMES

GLOBAL.TUNING.MOD_MODIFIER.ACTIVE_ATTRIBUTES = {}
for i = 1,16 do
	if GLOBAL.TUNING.MOD_MODIFIER["ATTRIBUTE_"..i] then
		table.insert(GLOBAL.TUNING.MOD_MODIFIER.ACTIVE_ATTRIBUTES,attributes_name[i])
	end
end

--Chance to get a certain modifier if reforging with gold/rainbow/glitch bars
GLOBAL.TUNING.MOD_MODIFIER.HIGHER_CHANCES = {
	[7] = {[4] = 20,[5] = 30,[6] = 30,[7] = 20,[8] = 8, [9] = 1},
	[8] = {					 [6] = 20,[7] = 30,[8] = 30,[9] = 20,},
	[9] = {							  [7] = 30,[8] = 30,[9] = 30,},
}

local all_slot_items = {
	hammer = 1,
	adamantit_ore = 2,
	chlorophyte_ore = 3,
	luminite_ore = 4,
}

GLOBAL.TUNING.MOD_MODIFIER.SLOT_ITEMS = {}

for prefab,slot in pairs(all_slot_items) do
	if slot <= GLOBAL.TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS then
		GLOBAL.TUNING.MOD_MODIFIER.SLOT_ITEMS[prefab] = slot
	end
end

------------------------------------Debug helpers------------------------------------------------------

if not MODROOT:find("workshop-") then
	GLOBAL.TUNING.MOD_MODIFIER.DEV_MODE = true
end



if not GLOBAL.TUNING.QUEST_COMPONENT or not GLOBAL.TUNING.QUEST_COMPONENT.DEV_MODE then
	function GLOBAL.devprint(...)
		if GLOBAL.TUNING.MOD_MODIFIER.DEV_MODE then
			print(...)
		end
	end

	function GLOBAL.devdumptable(...)
		if GLOBAL.TUNING.MOD_MODIFIER.DEV_MODE then
			GLOBAL.dumptable(...)
		end
	end
	devprint = GLOBAL.devprint
	devdumptable = GLOBAL.devdumptable
else
	devprint = GLOBAL.devprint
	devdumptable = GLOBAL.devdumptable
end


--[[
local dont_index = {
	world = true, 
	cave = true, 
	forest = true, 
	shard_network = true, 
	world_network = true, 
	forest_network = true, 
	cave_network = true,	
	maxwellthrone = true,
	torch = true,
	lantern = true,
	quagmire_parkspike = true,
	quagmire_parkspike_short = true,
	toadling = true,
	mushdrake_red = true,
	rope_bridge_item = true,
	crabclaw = true,
	nutrients_overlay = true,
	nutrients_overlay_visual = true,
	ratgashole = true,
	quagmire_network = true,
	lavaarena_network = true,
	rnelevitator = true,
	snowball_throwable = true,
}

--Function to create an already nicely formatted list of all possible magic items

if GLOBAL.TUNING.MOD_MODIFIER.DEV_MODE then
	AddSimPostInit(function()
		if not GLOBAL.TheWorld.ismastersim then
			return 
		end
		local prefabs = GLOBAL.loadstring(GLOBAL.io.open("prefabs.txt","r"):read("*all"))()
		--local not_prefabs = GLOBAL.loadstring(GLOBAL.io.open("not_prefabs.txt","r"):read("*all"))()
		local not_prefabs_file = GLOBAL.io.open("not_prefabs.txt","w") 
		not_prefabs_file:write("local all_prefabs = {\n")
		for k, v in pairs(GLOBAL.Prefabs) do	
			if not dont_index[k] and not prefabs[k] then
				--if not GLOBAL.pcall(
					--function()
						local inst = GLOBAL.Prefabs[k] and GLOBAL.Prefabs[k].fn and GLOBAL.SpawnPrefab(k)
						if inst then
							if IsModifiable(inst) and inst.components.equippable.equipslot == GLOBAL.EQUIPSLOTS.HANDS then
								devprint("should be modifiable", inst.components.spellcaster == nil, inst.components.blinkstaff == nil,
									inst.components.finiteuses ~= nil,inst.components.fueled ~= nil,inst.components.perishable ~= nil,inst.components.armor ~= nil)
							end
							if IsModifiable(inst) and inst.components.equippable.equipslot == GLOBAL.EQUIPSLOTS.HANDS
								and inst.components.spellcaster == nil and inst.components.blinkstaff == nil
								and (inst.components.finiteuses ~= nil or inst.components.fueled ~= nil or inst.components.perishable ~= nil or inst.components.armor ~= nil)
							then			
								prefabs[inst.prefab] = true	
							else
								not_prefabs_file:write("\t"..k.." = true,\n")	
							end
							inst:Remove()
						end
					--end) 
				--then
					--devprint("error when spawning", k)
				--end	
			end
		end
		not_prefabs_file:write("}\nreturn all_prefabs")	
		print("now writing the changes")
		local a = {}
		for n in pairs(prefabs) do table.insert(a, n) end
		table.sort(a)
		local file = GLOBAL.io.open("prefabs.txt","w")
		print(file)
		file:write("local all_prefabs = {\n")
		local string = "local all_prefabs = {\n"
		for _,k in ipairs(a) do
			string = string.."\n\t"..k.." = true,"
			file:write("\t"..k.." = true,\n")	
		end
		string = string.."}\nreturn all_prefabs"
		print(string)
		file:write("}\nreturn all_prefabs")	
		file:close()
	end)
end
]]
--------------------------Strings----------------------------------------------

local strings = require("modifier_strings/strings")
STRINGS.MOD_MODIFIER = strings[GLOBAL.TUNING.MOD_MODIFIER.LANGUAGE]

local names = {"ANVIL","ADAMANTIT_ORE","LUMINITE_ORE","CHLOROPHYTE_ORE","SCHATZKARTE","SCHATZTRUHE","RECYCLED_7","RECYCLED_8","RECYCLED_9", "TREASURECHASECHEST"}
for _,NAME in ipairs(names) do
	STRINGS.NAMES[NAME] = STRINGS.MOD_MODIFIER.NAMES[NAME]
	STRINGS.CHARACTERS.GENERIC.DESCRIBE[NAME] = STRINGS.MOD_MODIFIER.NAMES[NAME.."_DESC"]
end

STRINGS.RECIPE_DESC.ANVIL = STRINGS.MOD_MODIFIER.NAMES.ANVIL_REC_DESC

if STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.CASTSPELL == nil then
	STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.CASTSPELL = {}
end
STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.CASTSPELL.SUMMON = STRINGS.MOD_MODIFIER.NAMES.CASTFAIL_SUMMON

STRINGS.CHARACTERS.GENERIC.ACTIONFAIL.BUILD.HAMMER_EMTPY = STRINGS.MOD_MODIFIER.NAMES.BUILDFAIL_HAMMER
STRINGS.UI.CRAFTING.RECIPEACTION.forge = STRINGS.MOD_MODIFIER.NAMES.RECIPEACTION_FORGE

for k,v in pairs(STRINGS.MOD_MODIFIER.CASTAOE) do
	STRINGS.ACTIONS.CASTAOE[k] = v
end

STRINGS.ACTIONS.RUMMAGE.ANVIL = STRINGS.MOD_MODIFIER.ANVIL.RUMMAGE

--------------------------Recipe----------------------------------------------

local TechTree = require("techtree")
table.insert(TechTree.AVAILABLE_TECH, "ANVIL")

GLOBAL.TECH.NONE.ANVIL = 0
GLOBAL.TECH.ANVIL_ONE = {ANVIL = 1}

for k, v in pairs(GLOBAL.TUNING.PROTOTYPER_TREES) do
	v.ANVIL = 0
end

GLOBAL.TUNING.PROTOTYPER_TREES.ANVIL_ONE = TechTree.Create({ANVIL = 1})

for i, v in pairs(GLOBAL.AllRecipes) do
	if v.level.ANVIL == nil then
		v.level.ANVIL = 0
	end
end

--local ANVILTAB = AddRecipeTab("ANVIL", 100, "images/map_icons/anvil.xml", "anvil.tex",nil,true)
--second tab that is hidden so that the other recipes are not seen during normal gameplay
--local ANVILTAB_HIDDEN = AddRecipeTab("ANVIL_HIDDEN", 999, "images/map_icons/anvil.xml", "anvil.tex","this is for nobody",true)

--need to set manufacturing_station to true so that no product is given out when forging.
--ANVILTAB.manufacturing_station = true
--ANVILTAB_HIDDEN.manufacturing_station = true

--STRINGS.TABS.ANVIL = "Reforging"

local anvil_config = {placer = "anvil_placer",min_spacing = 3,atlas = "images/map_icons/anvil.xml",image = "anvil.tex"}
local ingredients = {
	[0] = {Ingredient("flint", 10 ),	Ingredient("boards", 3),	Ingredient("cutstone", 2)},
	[1] = {Ingredient("rope", 3 ),		Ingredient("cutstone", 5),	Ingredient("goldnugget", 5)},
	[2] = {Ingredient("marble", 10 ),	Ingredient("redgem", 5),	Ingredient("purplegem", 3)},
	[3] = {Ingredient("moonrocknugget", 10 ),Ingredient("thulecite", 5),Ingredient("livinglog", 5)},
}
local tech = {
	[0] = GLOBAL.TECH.SCIENCE_TWO,
	[1] = GLOBAL.TECH.SCIENCE_TWO,
	[2] = GLOBAL.TECH.MAGIC_THREE,
	[3] = GLOBAL.TECH.ANCIENT_FOUR,
}
local anvil = AddRecipe2("anvil",
	ingredients[ANVIL_CONFIG],
	tech[ANVIL_CONFIG],
	anvil_config,
	{"STRUCTURES", "PROTOTYPERS",})

local anvilitemlist = GLOBAL.TUNING.MOD_MODIFIER.ANVILITEMLIST

--Adding the anvil as a prototyper
AddPrototyperDef("anvil",{
	icon_atlas = "images/anvil.xml", 
	icon_image = "anvil.tex",
	is_crafting_station = true,
	action_str = "FORGE",	
	filter_text = "Reforging"
})


local CRAFT_ORE_DIFFICULTY = GetModConfigData("CRAFT_ORE_DIFFICULTY") or 1
if GetModConfigData("CRAFT_ORE_ADAMANTITE") then
	local recipes = {
		{ Ingredient("redgem", 1 ),		Ingredient("feather_robin", 1)}, 
		{ Ingredient("redgem", 3 ),		Ingredient("feather_robin", 1),			Ingredient("palmcone_scale", 3)}, 
		{ Ingredient("redgem", 5 ),		Ingredient("palmcone_scale", 7),	Ingredient("pomegranate", 2)}, 
		{ Ingredient("redgem", 10 ),	Ingredient("palmcone_scale", 15),	Ingredient("pomegranate", 3)}, 
	}
	AddRecipe2("adamantit_ore", 
		recipes[CRAFT_ORE_DIFFICULTY], 
		GLOBAL.TECH.MAGIC_THREE,
		{atlas = "images/mod_modifier_images.xml",image = "adamantit_ore.tex"},
		{"REFINE"})
	STRINGS.RECIPE_DESC.ADAMANTIT_ORE = STRINGS.MOD_MODIFIER.NAMES["ADAMANTIT_ORE_DESC"]
end
if GetModConfigData("CRAFT_ORE_CHLOROPHYTE") then
	local recipes = {
		{ Ingredient("plantmeat", 3 ),		Ingredient("feather_robin", 1)}, 
		{ Ingredient("plantmeat", 10 ),		Ingredient("lureplantbulb", 1),	Ingredient("greengem", 2),	Ingredient("yellowgem", 2)}, 
		{ Ingredient("plantmeat", 20 ),		Ingredient("lureplantbulb", 2),	Ingredient("greengem", 4),	Ingredient("yellowgem", 4)}, 
		{ Ingredient("plantmeat", 40 ),		Ingredient("lureplantbulb", 3),	Ingredient("greengem", 6),	Ingredient("yellowgem", 6)}, 
	}
	AddRecipe2("chlorophyte_ore", 
		recipes[CRAFT_ORE_DIFFICULTY], 
		GLOBAL.TECH.MAGIC_THREE,
		{atlas = "images/mod_modifier_images.xml",image = "chlorophyte_ore.tex"},
		{"REFINE"})
	STRINGS.RECIPE_DESC.CHLOROPHYTE_ORE = STRINGS.MOD_MODIFIER.NAMES["CHLOROPHYTE_ORE_DESC"]
end
if GetModConfigData("CRAFT_ORE_LUMINITE") then
	local recipes = {
		{ Ingredient("spider_moon", 2 ),		Ingredient("moonglass", 5), 	Ingredient("moonrocknugget", 5), 	Ingredient("moonbutterfly", 3)}, 
		{ Ingredient("spider_moon", 5 ),		Ingredient("moonglass", 10), 	Ingredient("moonrocknugget", 10),	Ingredient("moonbutterfly", 5),		Ingredient("moon_cap", 5)}, 
		{ Ingredient("spider_moon", 8 ),		Ingredient("moonglass", 15), 	Ingredient("moonrocknugget", 15),	Ingredient("moonbutterfly", 10),	Ingredient("moon_cap", 10)}, 
		{ Ingredient("spider_moon", 15 ),		Ingredient("moonglass", 20), 	Ingredient("moonrocknugget", 20),	Ingredient("moonbutterfly", 20),	Ingredient("moon_cap", 20)}, 
	}
	AddRecipe2("luminite_ore", 
		recipes[CRAFT_ORE_DIFFICULTY], 
		GLOBAL.TECH.MAGIC_THREE,
		{atlas = "images/mod_modifier_images.xml",image = "luminite_ore.tex"},
		{"REFINE"})
	STRINGS.RECIPE_DESC.LUMINITE_ORE = STRINGS.MOD_MODIFIER.NAMES["LUMINITE_ORE_DESC"]
end

local slots = {
	Ingredient("hammer", GLOBAL.TUNING.MOD_MODIFIER.HAMMER_PRICE ),
	Ingredient("adamantit_ore", 1 ),
	Ingredient("chlorophyte_ore", 1 ),
	Ingredient("luminite_ore", 1 ),
}

--Check if the hammer is empty, otherwise you can reforge with an empty hammer all day long
local function CanBuild(recipe,builder)
	local materials = builder.components.builder:GetIngredients(recipe.name)
	if materials then
		for item, ents in pairs(materials) do
			for k,v in pairs(ents) do
				if k:HasTag("hammer") and k:HasTag("usesdepleted") then
					return false, "HAMMER_EMTPY"
				end
			end
		end
	end
	return true
end

--[[Make recipes for all different ways to forge
local function MakeRecipes(name,slot)
	local forging_name = anvilitemlist[name][1].."@"..slot
	local recipe = AddRecipe(forging_name, 
	{ 	
		slots[slot],
		Ingredient(name, math.floor(anvilitemlist[name][3]*GLOBAL.TUNING.MOD_MODIFIER.ITEM_QUANTITY_CONFIG)),
	},
	slot == 1 and ANVILTAB or ANVILTAB_HIDDEN, 
	GLOBAL.TECH.ANVIL_ONE,
	nil, nil, true, nil, nil, "images/mod_modifier_images.xml", anvilitemlist[name][1]..".tex")
	recipe.isanvilrecipe = true
	recipe.product = "goldnugget" 			--this is just whatever, it won't give the product
	recipe.actionstr = "forge"				--used so that the button doesn't show craft but forge
	recipe.sortkey = anvilitemlist[name][2] 
	recipe.canbuild = CanBuild				--check if the hammer is not empty
	recipe.description = forging_name		--otherwise it check the description of the product, which we don't want
	STRINGS.RECIPE_DESC[string.upper(forging_name)] = STRINGS.MOD_MODIFIER.RECIPES[string.upper(anvilitemlist[name][1])]
	return recipe
end

for i = 7,9 do
	for k = 1,GLOBAL.TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS do
		local recipe = AddRecipe("recycled_forge_"..i..k, 
			{ 	
				slots[k],
				Ingredient("recycled_"..i, 1),
			},
			k == 1 and ANVILTAB or ANVILTAB_HIDDEN,  
			GLOBAL.TECH.ANVIL_ONE,
			nil, nil, true, nil, nil, "images/mod_modifier_images.xml", "recycled_"..i..".tex")
		recipe.isanvilrecipe = true
		recipe.product = "goldnugget" 
		recipe.actionstr = "forge"
		recipe.sortkey = i + 20
		recipe.recycled = i
		recipe.canbuild = CanBuild
		recipe.description = "recycled_forge_"..i..k
		STRINGS.RECIPE_DESC[string.upper("recycled_forge_"..i..k)] = STRINGS.MOD_MODIFIER.RECIPES[string.upper("recycled_forge_"..i)]
		STRINGS.NAMES["RECYCLED_FORGE_"..i..k] = string.format(STRINGS.MOD_MODIFIER.RECIPES.RECYCLED,STRINGS.NAMES["RECYCLED_"..i])
	end
end]]

local recycled_bars = {
	Ingredient("recycled_7", 1),
	Ingredient("recycled_8", 1),
	Ingredient("recycled_9", 1),
}

--Make recipes for all different ways to forge
local function MakeRecipes(name, slot, bar)
	--devprint("make recipe",name,slot)
	local forging_name = name.."@"..slot
	if bar then
		forging_name = forging_name.."@"..bar
	end
	local config = {nounlock = true, atlas ="images/mod_modifier_images.xml", image = anvilitemlist[name][1]..".tex"}
	local recipe = AddRecipe2(forging_name, 
	{
		Ingredient(name, math.floor(anvilitemlist[name][3]*GLOBAL.TUNING.MOD_MODIFIER.ITEM_QUANTITY_CONFIG)),
		slots[slot],
	},
	GLOBAL.TECH.ANVIL_ONE,config)
	if bar then
		table.insert(recipe.ingredients, recycled_bars[bar-6])
	end
	recipe.isanvilrecipe = true
	recipe.product = "goldnugget" 			--this is just whatever, it won't give the product
	--recipe.actionstr = "forge"				--used so that the button doesn't show craft but forge
	recipe.sortkey = anvilitemlist[name][2] 
	recipe.canbuild = CanBuild				--check if the hammer is not empty
	recipe.description = forging_name		--otherwise it check the description of the product, which we don't want
	recipe.manufactured = true
	--if slot ~= 1 then
		--AddRecipeToFilter(forging_name,"REFINE")
	RemoveRecipeFromFilter(forging_name,"CRAFTING_STATION")	--remove the other recipes from the filter so that you don't see the same ones mult times
	--end
	STRINGS.RECIPE_DESC[string.upper(forging_name)] = STRINGS.MOD_MODIFIER.RECIPES[string.upper(anvilitemlist[name][1])]
	if bar then
		STRINGS.RECIPE_DESC[string.upper(forging_name)] = STRINGS.RECIPE_DESC[string.upper(forging_name)].. " with increased chances!"
	end
	--devdumptable(recipe)
	return recipe
end


for name,list in pairs(anvilitemlist) do
	if GLOBAL.TUNING.MOD_MODIFIER["ATTRIBUTE_"..list[2]] then
		for i = 1,GLOBAL.TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS do
			MakeRecipes(name,i)
			STRINGS.NAMES[string.upper(name.."@"..i)] = string.format(STRINGS.MOD_MODIFIER.RECIPES.ATTRIBUTE,STRINGS.MOD_MODIFIER.ATTRIBUTES[string.upper(list[1])])
			for bar_num = 7, 9 do
				MakeRecipes(name,i, bar_num)
				STRINGS.NAMES[string.upper(name.."@"..i.."@"..bar_num)] = string.format(STRINGS.MOD_MODIFIER.RECIPES.ATTRIBUTE,STRINGS.MOD_MODIFIER.ATTRIBUTES[string.upper(list[1])])

			end
		end
	end
end

local function RandomModRecipe(slot, realistic, bar)
	local config = {nounlock = true, atlas ="images/map_icons/anvil.xml", image = "anvil.tex"}
	local forging_name
	if realistic then
		forging_name = "randommodrealistic@"..slot..(bar and "@"..bar or "")
	else
		forging_name = "randommod@"..slot..(bar and "@"..bar or "")
	end
	local recipe = AddRecipe2(forging_name,
	{
		slots[slot],
		Ingredient("rocks", 		math.floor(5 * GLOBAL.TUNING.MOD_MODIFIER.ITEM_QUANTITY_CONFIG)),
		Ingredient("goldnugget", 	math.floor(3 * GLOBAL.TUNING.MOD_MODIFIER.ITEM_QUANTITY_CONFIG)),
		Ingredient("nightmarefuel",	math.floor(5 * GLOBAL.TUNING.MOD_MODIFIER.ITEM_QUANTITY_CONFIG)),
	},
	GLOBAL.TECH.ANVIL_ONE,config)
	if bar then
		table.insert(recipe.ingredients, recycled_bars[bar-6])
	end
	recipe.isanvilrecipe = true
	recipe.product = "goldnugget"
	--recipe.actionstr = "forge"
	recipe.sortkey = 25
	recipe.canbuild = CanBuild
	recipe.description = forging_name
	recipe.manufactured = true
	RemoveRecipeFromFilter(forging_name,"CRAFTING_STATION")
	STRINGS.RECIPE_DESC[string.upper(forging_name)] = STRINGS.MOD_MODIFIER.RECIPES[realistic and "RANDOM_MOD_REALISTIC_DESC" or "RANDOM_MOD_DESC"]
	STRINGS.NAMES[string.upper(forging_name)] = STRINGS.MOD_MODIFIER.RECIPES[realistic and "RANDOM_MOD_REALISTIC" or "RANDOM_MOD"]
	return recipe
end

--Random attribute
for k = 1,GLOBAL.TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS do
	--not realistic, only when you choose not realistic attributes
	if not GLOBAL.TUNING.MOD_MODIFIER.REALISTIC then
		RandomModRecipe(k, false)
		for bar_num = 7, 9 do
			RandomModRecipe(k, false, bar_num)
		end
	end
	--realistic
	RandomModRecipe(k, true)
	for bar_num = 7, 9 do
		RandomModRecipe(k, true, bar_num)
	end
end

-----------------------Container Anvil---------------------------------------

local anvil =
{
    widget =
    {
        slotpos =
        {
            Vector3(0, 0, 0),
        },
        slotbg =
        {
            { image = "item_slot.tex", atlas = "images/mod_modifier_images.xml" },
        },
        --bgscale = 0.33,
        --animbank = "ui_chest_3x3",
        --animbuild = "ui_chest_3x3",
        pos = Vector3(150, 100, 0),
        side_align_tip = 100,
        --[[buttoninfo =
        {
            text = STRINGS.MOD_MODIFIER.WIDGET.BACKPACK,
            position = Vector3(0, -65, 0),
        }]]
    },
    acceptsstacks = false,
    type = "cooker",
}

function anvil.itemtestfn(container, item, slot)
	return IsModifiable(item)
end


--[[function anvil.widget.buttoninfo.fn(inst, doer)
    if inst.components.container ~= nil then
        GLOBAL.BufferedAction(doer, inst, GLOBAL.ACTIONS.FORGE_BACKPACK):Do()
    elseif inst.replica.container ~= nil and not inst.replica.container:IsBusy() then
        GLOBAL.SendRPCToServer(GLOBAL.RPC.DoWidgetButtonAction, GLOBAL.ACTIONS.FORGE_BACKPACK.code, inst, GLOBAL.ACTIONS.FORGE_BACKPACK.mod_name)
    end
end

function anvil.widget.buttoninfo.validfn(inst)
	local isfull = inst.replica.container ~= nil and inst.replica.container:IsFull()
    return not isfull
end
]]

local function PlaceBackPackInAnvil(player, anvil)
	local backpack = GLOBAL.GetClosestInstWithTag("backpack",anvil,3)
	--devprint("PlaceBackPackInAnvil",player, anvil, backpack)
	if backpack and backpack.components.equippable.isequipped == false then
		if backpack.components.container:IsEmpty() then
			anvil.components.container:GiveItem(backpack)
		else
			player.components.talker:Say(STRINGS.MOD_MODIFIER.ANVIL.BACKPACK_NOT_EMPTY)
		end
	end
end

AddModRPCHandler("ModModifier", "PlaceBackPackInAnvil", PlaceBackPackInAnvil)

local function CloseAnvil(player, anvil)
	if anvil then
		anvil.components.container:Close(player)
	end
end

AddModRPCHandler("ModModifier", "CloseAnvil", CloseAnvil)

containers.params.anvil = anvil

containers.params.treasurechasechest = GLOBAL.deepcopy(containers.params.supertacklecontainer)
containers.params.treasurechasechest.itemtestfn = nil

containers.MAXITEMSLOTS = math.max(containers.MAXITEMSLOTS,30)

----------------------------Actions---------------------------------------------------

local MODIFIER_REPAIR = GLOBAL.Action({ mount_valid=false, encumbered_valid=false })
MODIFIER_REPAIR.id = "MODIFIER_REPAIR"
MODIFIER_REPAIR.fn =  function(act)
    if act.target.components.mod_modifier then
    	act.target.components.mod_modifier:Repair(act.invobject)
    	act.doer:PushEvent("modifier_repair",{item = act.target,repairitem = act.invobject})
    	return true
    end
    return false
end

MODIFIER_REPAIR.str = "Repair"
MODIFIER_REPAIR.priority = 10

AddAction(MODIFIER_REPAIR)


local FORGE_BACKPACK = GLOBAL.Action({ mount_valid=false, encumbered_valid=false })
FORGE_BACKPACK.id = "FORGE_BACKPACK"
FORGE_BACKPACK.fn =  function(act)
	--devprint("FORGE_BACKPACK", act.target)
    if act.target and act.target:HasTag("anvil") then
    	local backpack = GLOBAL.GetClosestInstWithTag("backpack",act.target,3)
		if backpack and backpack.components.equippable.isequipped == false then 
			if backpack.components.container:IsEmpty() then
				act.target.components.container:GiveItem(backpack)
			else
				act.doer.components.talker:Say(STRINGS.MOD_MODIFIER.ANVIL.BACKPACK_NOT_EMPTY)
			end
		end
    end
end

FORGE_BACKPACK.str = "Forge Backpack"

AddAction(FORGE_BACKPACK)

local CONTROLLER_REFORGE = GetModConfigData("CONTROLLER_REFORGE")
local CONTROLLER_ACTIVATE = GetModConfigData("ACTIVATE")
if CONTROLLER_ACTIVATE == true then
	GLOBAL.TheInput:AddControlHandler(CONTROLLER_REFORGE, function()
		local doer = GLOBAL.ThePlayer
		local pos = doer:GetPosition()
		local anvils = TheSim:FindEntities(pos.x, pos.y, pos.z, 4, {"anvil"}, nil, nil)
		local inst = anvils[1]
		if doer and inst then
			if inst.components.container ~= nil then
		        GLOBAL.BufferedAction(doer, inst, GLOBAL.ACTIONS.FORGE_BACKPACK):Do()
		    elseif inst.replica.container ~= nil and not inst.replica.container:IsBusy() then
		        GLOBAL.SendRPCToServer(GLOBAL.RPC.DoWidgetButtonAction, GLOBAL.ACTIONS.FORGE_BACKPACK.code, inst, GLOBAL.ACTIONS.FORGE_BACKPACK.mod_name)
		    end
		end
	end)
end

local MODIFIER_RECYCLE = GLOBAL.Action({ mount_valid=false, encumbered_valid=false })
MODIFIER_RECYCLE.id = "MODIFIER_RECYCLE"
MODIFIER_RECYCLE.fn =  function(act)
	local target = act.invobject or (act.target and act.target.components.container and act.target.components.container:GetItemInSlot(1))
	if target then
		for i = 9,7,-1 do --go backwards from glitch to best so that you get the better recycled stuff
			if target:HasTag("mod_modified_"..i) then
				local recycled = GLOBAL.SpawnPrefab("recycled_"..i)
				if recycled then
    				act.doer.components.inventory:GiveItem(recycled)
    				target:DoTaskInTime(0,target.Remove)
    				return true
    			end
    		end
    	end
    end
    return false
end

MODIFIER_RECYCLE.str = "Recycle"
MODIFIER_RECYCLE.priority = 10

AddAction(MODIFIER_RECYCLE)


if GLOBAL.TUNING.MOD_MODIFIER.RETICULE then
	--castaoe action changed to run from spellcaster
	local old_CASTAOE = GLOBAL.ACTIONS.CASTAOE.fn
	GLOBAL.ACTIONS.CASTAOE.fn = function(act,...)
		local staff = act.invobject or act.doer.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
		local act_pos = act:GetActionPoint()
		if staff ~= nil and staff:HasTag("reticule_targeting") and act.invobject.components.spellcaster and staff.components.spellcaster:CanCast(act.doer, act.target, act_pos) then
			staff.components.spellcaster:CastSpell(nil, act_pos, act.doer)
			return true
		end
		return GLOBAL.unpack{old_CASTAOE(act,...)}
	end

	local function getMagicNum(self)
		for k,v in ipairs(self.attributes) do
			if v:value() == "magic" then 	--magic mod
				return self.numbers[k]:value()
			end
		end
	end

	local cast_strings = {[5] = "HEAL", [7] = "HEATCOLD", [9] = "SNARE+TENTACLE", }

	local old_CASTAOE_strfn = GLOBAL.ACTIONS.CASTAOE.strfn
	GLOBAL.ACTIONS.CASTAOE.strfn = function(act)
		local modifier = act.invobject and act.invobject.replica.mod_modifier and getMagicNum(act.invobject.replica.mod_modifier)
		if modifier and cast_strings[modifier] then
			return cast_strings[modifier]
		else
			return old_CASTAOE_strfn(act)
		end
	end
end

--------------------------------------------Component Actions-------------------------------

if GLOBAL.TUNING.MOD_MODIFIER.FINISHED ~= 0 then
	AddComponentAction("USEITEM", "mod_modifier_repairer", function(inst, doer, target, actions, right)
		if right then
			if target:HasTag("mod_modified_repairable") then
				table.insert(actions, GLOBAL.ACTIONS.MODIFIER_REPAIR)
			end
		end
	end)
end

AddStategraphActionHandler("wilson", GLOBAL.ActionHandler(GLOBAL.ACTIONS.MODIFIER_REPAIR, "dolongaction"))
AddStategraphActionHandler("wilson_client", GLOBAL.ActionHandler(GLOBAL.ACTIONS.MODIFIER_REPAIR, "dolongaction"))

AddComponentAction("USEITEM", "mod_modifier", function(inst, doer, target, actions, right)
	if right then
		if inst:HasTag("mod_modified_7") or inst:HasTag("mod_modified_8") or inst:HasTag("mod_modified_9") then
			if target:HasTag("anvil") then
				table.insert(actions, GLOBAL.ACTIONS.MODIFIER_RECYCLE)
			end
		end
	end
end)

AddComponentAction("SCENE", "lootdropper", function(inst, doer, actions, right)
	if right and inst:HasTag("anvil") then
		if inst:HasTag("recyclable_item") then
			table.insert(actions, GLOBAL.ACTIONS.MODIFIER_RECYCLE)
		end
	end
end)

AddStategraphActionHandler("wilson", GLOBAL.ActionHandler(GLOBAL.ACTIONS.MODIFIER_RECYCLE, "dolongestaction"))
AddStategraphActionHandler("wilson_client", GLOBAL.ActionHandler(GLOBAL.ACTIONS.MODIFIER_RECYCLE, "dolongestaction"))

if GLOBAL.TUNING.MOD_MODIFIER.RETICULE then
	--So that items with the magic attribute can use the castaoe action
	AddComponentAction("POINT", "mod_modifier", function(inst, doer, pos, actions, right)
	    if inst:HasTag("reticule_targeting") then
	    	if right and
	        	(   inst.components.mod_modifier_aoetargeting == nil or inst.components.mod_modifier_aoetargeting:IsEnabled()
	        	) and
	        	(   inst.components.mod_modifier_aoetargeting ~= nil and inst.components.mod_modifier_aoetargeting.alwaysvalid or
	        	    (GLOBAL.TheWorld.Map:IsAboveGroundAtPoint(pos:Get()) and not GLOBAL.TheWorld.Map:IsGroundTargetBlocked(pos))
	        	) then
				GLOBAL.RemoveByValue(actions, GLOBAL.ACTIONS.CASTSPELL) -- remove the normal castspell action
	        	table.insert(actions, GLOBAL.ACTIONS.CASTAOE)
	        end
	    end
	end)
end

-----------------------------------------Anvil Widget----------------------------------------------

--modimport("scripts/modifier_util/anvil_widget.lua")

AddClassPostConstruct("widgets/containerwidget", function(self)
	local old_OnOpen = self.Open 
	self.Open = function(self,container,doer,...)
		local widget = container.replica.container:GetWidget()
		local ret = old_OnOpen(self,container,doer,...)
		if widget.bgscale ~= nil then
			self.bganim:SetScale(widget.bgscale)
		end
		return ret
	end
end)

---------------------------------------Component ModModifier-------------------------------------------

--We add a replica of the component to get access to the modifiers on the client, so that the colours are 
--properly displayed and that the name can be known.

AddReplicableComponent("mod_modifier")


--By adding a AddPrefabPostInitAny, we look for each item that is modifiable and add the component to modify them.
--The modifier is added after 0.1s, as the game takes some time to finish loading, otherwise there will be crashes.

local possible_magic_items = require("modifier_util/modifier_magic_prefabs")

local function AddModifier(inst)

	--Reticule needs to be added at start of game, I tried to find a way to add it dynamically but I always
	--got crashes related to desync of client and server
	--I created a list of all prefabs that can have the magic modifier, unfortunaly it needs to be fixed as I don't
	--know of a way to to that dynamically.
	if GLOBAL.TUNING.MOD_MODIFIER.RETICULE and possible_magic_items[inst.prefab] then
		if inst.components.mod_modifier_aoetargeting == nil then
	        inst:AddComponent("mod_modifier_aoetargeting")
	    end
	    inst.components.mod_modifier_aoetargeting.range = 15
	    inst.components.mod_modifier_aoetargeting.reticule.reticuleprefab = "reticuleaoe"
	    --inst.components.mod_modifier_aoetargeting.reticule.pingprefab = "reticuleaoeping"
	    --inst.components.mod_modifier_aoetargeting.reticule.targetfn = ReticuleTargetFn
	    inst.components.mod_modifier_aoetargeting.reticule.validcolour = { 0, 1, .5, 1 }
	    inst.components.mod_modifier_aoetargeting.reticule.invalidcolour = { 0, .4, 0, 1 }
	    inst.components.mod_modifier_aoetargeting.reticule.ease = true
	    inst.components.mod_modifier_aoetargeting.reticule.mouseenabled = true
	    inst.components.mod_modifier_aoetargeting.reticule.scale = 1
	    inst.components.mod_modifier_aoetargeting:SetEnabled(false)
	end
	

	if not GLOBAL.TheWorld.ismastersim then
    	return inst
	end

	if IsModifiable(inst) ~= true then
		return 
	end

	if inst.components.mod_modifier == nil then
		inst:AddComponent("mod_modifier")
	end

	inst.mod_modifier_equipfn = {}
	inst.mod_modifier_unequipfn = {}

	inst:DoTaskInTime(0.1, function(inst) 
		if inst.components.mod_modifier.already_tried_to_add_mod ~= true then
			if inst.components.mod_modifier.hasmods[1] ~= true and math.random() <= GLOBAL.TUNING.MOD_MODIFIER.CHANCE_MODIFIER then
				inst.components.mod_modifier:AddModifier(1)
				if GLOBAL.TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS > 1 and inst.components.mod_modifier.hasmods[2] ~= true and math.random() <= GLOBAL.TUNING.MOD_MODIFIER.CHANCE_MODIFIER2 then
					inst.components.mod_modifier:AddModifier(2)
				end
			end
			inst.components.mod_modifier.already_tried_to_add_mod = true
		end
	end)

	--Run through all the equip fns when equipping the item
	local old_onequip = inst.components.equippable.onequipfn or function() end
	local function OnEquip(inst,owner,...)
		local ret = old_onequip(inst,owner,...)
		for _,fn in pairs(inst.mod_modifier_equipfn) do
			fn(inst,owner,...)
		end
		return ret
	end
	inst.components.equippable:SetOnEquip(OnEquip)

	--Run through all the unequip fns when equipping the item
	local old_onunequip = inst.components.equippable.onunequipfn or function() end
	local function OnUnEquip(inst,owner,...)
		local ret = old_onunequip(inst,owner,...)
		for _,fn in pairs(inst.mod_modifier_unequipfn) do
			fn(inst,owner,...)
		end
		return ret
	end
	inst.components.equippable:SetOnUnequip(OnUnEquip)

end

AddPrefabPostInitAny(AddModifier)

if EQUIPSLOTS.NECK or EQUIPSLOTS.BACK or EQUIPSLOTS.WAIST then
	local function FixForExtraEquipSlots(inst)
		inst:DoTaskInTime(0, function()
			if not GLOBAL.TheWorld.ismastersim then
				return inst
			end
			local function AddVar()
				inst.equip_event_casted = true
			end
			--Add the listening events in first place so that they called first thing when the equip event is run
			local function AddListener(t, event, inst, fn)
				local listeners = t[event]
				if not listeners then
					listeners = {}
					t[event] = listeners
				end

				local listener_fns = listeners[inst]
				if not listener_fns then
					listener_fns = {}
					listeners[inst] = listener_fns
				end

				--source.event_listeners[event][self][1]

				table.insert(listener_fns, 1,  fn)
			end
			if not inst.event_listeners then
				inst.event_listeners = {}
			end
			AddListener(inst.event_listeners, "equip", inst, AddVar)
			AddListener(inst.event_listeners, "unequip", inst, AddVar)
			if not inst.event_listening then
				inst.event_listening = {}
			end
			AddListener(inst.event_listening, "equip", inst, AddVar)
			AddListener(inst.event_listening, "unequip", inst, AddVar)

			--Remove the var after the equip fn have been run
			local function RemoveVar()
				inst.equip_event_casted = nil
			end
			inst:ListenForEvent("equip", RemoveVar)
			inst:ListenForEvent("unequip", RemoveVar)
		end)
	end
	AddPlayerPostInit(FixForExtraEquipSlots)
end

-----------------------------------------Component changes-----------------------------------------

AddClassPostConstruct("components/grue", function(self)
	local old_start = self.Start
	self.Start = function(self)
		local ret = old_start(self)
		if self.inst and self.inst.gruesomemod then
			local old_hittime = self.nextHitTime
			local old_soundtime = self.nextSoundTime
			if old_hittime and old_soundtime then
				self.nextHitTime = old_hittime * self.inst.gruesomemod/3
				self.nextSoundTime = old_soundtime * self.inst.gruesomemod/3
			end
		end
		return ret
	end
end)

AddClassPostConstruct("components/sewing", function(self)
	local old_sewing = self.DoSewing
	self.DoSewing = function(self,target,doer,...)
		if target and target.components.equippable then
			if target.components.equippable.restrictedtag == "this should not be equipped" then
				target.components.equippable.restrictedtag = nil
			end
		end
		if old_sewing ~= nil then
			return old_sewing(self,target,doer,...)
		end
	end
end)


if GLOBAL.TUNING.MOD_MODIFIER.FINISHED ~= 0 then
	AddClassPostConstruct("components/armor", function(self)
		local old_setcondition = self.SetCondition
		self.SetCondition = function(self,amount)
			if self.indestructible then
				return
			end
			if self.inst.components.mod_modifier then
				if GLOBAL.TUNING.MOD_MODIFIER.FINISHED == 2 or self.inst.components.mod_modifier.stays_after_being_consumed then
					self.condition = math.min(amount, self.maxcondition)
					if self.condition <= 0 then
		        		self.condition = 0
		        		if self.inst.components.equippable then
							self.inst.components.equippable.restrictedtag = "this should not be equipped"
							local owner = self.inst.components.inventoryitem.owner
							if self.inst.components.equippable.isequipped == true and owner then
								local slot = self.inst.components.equippable.equipslot
								local item = owner.components.inventory:Unequip(slot)
								owner.components.inventory:GiveItem(item)
							end
						end
						return true
					end
				end
			end
			return old_setcondition(self,amount)
		end
		local old_onload = self.OnLoad
		self.OnLoad = function(self,data)
			if data and data.condition then
				if data.condition <= 0 then
			        data.condition = 1
					self.was_empty_loaded = true
				end
			end
			return old_onload(self,data)
		end
	end)
	AddClassPostConstruct("components/finiteuses", function(self)
		local old_onload = self.OnLoad
		self.OnLoad = function(self,data)
			if data and data.uses then
				if data.uses <= 0 then
					data.uses = 1
					self.was_empty_loaded = true
				end
			end
			return old_onload(self,data)
		end
	end)
	AddClassPostConstruct("components/perishable", function(self)
		local old_onload = self.OnLoad
		self.OnLoad = function(self,data)
			if data and data.time then
				if data.time <= 0 then
			      	data.time = 5
			      	data.paused = nil
					self.was_empty_loaded = true
				end
			end
			return old_onload(self,data)
		end
	end)
else
	AddClassPostConstruct("components/perishable", function(self)
		local old_onload = self.OnLoad
		self.OnLoad = function(self,data)
			if data and data.time then
				if data.time <= 0 then
			        self.inst:DoTaskInTime(0.2, function() 
			        	self:Perish()
			        end)
			    end
			end
			return old_onload(self,data)
		end
	end)
end

--Stop playercontroller from equipping weapons that should be recycled
AddComponentPostInit("playercontroller",function(self)
	local old_DoActionAutoEquip = self.DoActionAutoEquip
	function self:DoActionAutoEquip(buffaction,...)
		if buffaction.action == GLOBAL.ACTIONS.MODIFIER_RECYCLE then
			return
		end
		return old_DoActionAutoEquip(self,buffaction,...)
	end

	if GLOBAL.TUNING.MOD_MODIFIER.RETICULE then
		--If we want reticules to work correctly, we need to overwrite all functions that check aoe with our new component
		local old_IsAOETargeting = self.IsAOETargeting
		function self:IsAOETargeting(...)
			if self.reticule ~= nil and self.reticule.inst.components.mod_modifier_aoetargeting ~= nil then
				return true
			else
				return old_IsAOETargeting(self,...)
			end
		end

		local old_HasAOETargeting = self.HasAOETargeting
		function self:HasAOETargeting(...)
			local item = self.inst.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
		    return item ~= nil
		        and item.components.mod_modifier_aoetargeting ~= nil
		        and item.components.mod_modifier_aoetargeting:IsEnabled()
				or old_HasAOETargeting(self,...)
		end

		--Helper function to check if this spell has a aoe spell and a normal target spell
		function self:HasDualAOETargeting()
			local item = self.inst.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
		    return item ~= nil
		        and item.components.mod_modifier_aoetargeting ~= nil
		        and item.components.mod_modifier_aoetargeting:IsEnabled()
				--TODO: Rewrite this to a function that checks for a specific attribute
		        and item:HasTag("mod_modified_9")
		end

		local old_TryAOETargeting = self.TryAOETargeting
		function self:TryAOETargeting(...)
		    local item = self.inst.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
		    if item ~= nil and item.components.mod_modifier_aoetargeting ~= nil and item.components.mod_modifier_aoetargeting:IsEnabled() then
		        item.components.mod_modifier_aoetargeting:StartTargeting()
		    else
		    	return old_TryAOETargeting(self,...)
		    end
		end

		local old_CancelAOETargeting = self.CancelAOETargeting
		function self:CancelAOETargeting(...)
		    if self.reticule ~= nil and self.reticule.inst.components.mod_modifier_aoetargeting ~= nil then
	        	self.reticule.inst.components.mod_modifier_aoetargeting:StopTargeting()
		    else
		    	return old_CancelAOETargeting(self,...)
		    end
		end

		-- We need to overwrite leftclick so that it checks correctly if our new component is there.
		-- The code is an exact copy of the case if aoetargeting was active
		local old_OnLeftClick = self.OnLeftClick
		function self:OnLeftClick(...)
		    if self:IsAOETargeting() and self.reticule.inst.components.mod_modifier_aoetargeting ~= nil then
		    	local canrepeatcast = self.reticule.inst.components.mod_modifier_aoetargeting:CanRepeatCast()
				if self:IsBusy() and not (canrepeatcast and self.inst:HasTag("canrepeatcast")) then
		            GLOBAL.TheFocalPoint.SoundEmitter:PlaySound("dontstarve/HUD/click_negative", nil, .4)
		            self.reticule:Blip()
		            return
		        end
		        local act = self:GetRightMouseAction()
		        if act == nil or act.action ~= GLOBAL.ACTIONS.CASTAOE then
		            return
		        end
				self.reticule:PingReticuleAt(act:GetDynamicActionPoint())
				if not (canrepeatcast and self.reticule.inst.components.mod_modifier_aoetargeting:ShouldRepeatCast(self.inst)) then
					self:CancelAOETargeting()
				end
				if self.ismastersim then
			        self.inst.components.combat:SetTarget(nil)
			    else
					local spellbook, spell_id
			        local mouseover, platform, pos_x, pos_z
		            --These actions use reticule position
					platform = act.pos.walkable_platform
					pos_x = act.pos.local_pt.x
					pos_z = act.pos.local_pt.z

					local controlmods = self:EncodeControlMods()
			        if self.locomotor == nil then
			            self.remote_controls[0] = 0
						-- NOTES(JBK): Does not call locomotor component functions needed for pre_action_cb, manual call here.
						if act.action.pre_action_cb ~= nil then
							act.action.pre_action_cb(act)
						end
			            GLOBAL.SendRPCToServer(GLOBAL.RPC.LeftClick, act.action.code, pos_x, pos_z, mouseover, nil, controlmods, act.action.canforce, act.action.mod_name, platform, platform ~= nil, spellbook, spell_id)
			        elseif self:CanLocomote() then
			            act.preview_cb = function()
			                self.remote_controls[0] = 0
			                local isreleased = not GLOBAL.TheInput:IsControlPressed(0)
			                GLOBAL.SendRPCToServer(GLOBAL.RPC.LeftClick, act.action.code, pos_x, pos_z, mouseover, isreleased, controlmods, nil, act.action.mod_name, platform, platform ~= nil, spellbook, spell_id)
			            end
			        end
			    end
			    return self:DoAction(act)
			end
			return old_OnLeftClick(self,...)
		end
	end
end)

if GLOBAL.TUNING.MOD_MODIFIER.RETICULE then

	-- We need to still to let the player do the normal castspell for a target if they also have an aoe spell, this is done here
	local function getAOEAction(all_actions)
		for index, action in ipairs(all_actions) do
			if action.action == GLOBAL.ACTIONS.CASTSPELL then
				return action
			end
		end
	end

	AddComponentPostInit("playeractionpicker", function(self)
		local old_DoGetMouseActions = self.DoGetMouseActions
		function self:DoGetMouseActions(position, target, spellbook, ...)
		    local lmb, rmb = old_DoGetMouseActions(self, position, target, spellbook, ...)
		    if rmb == nil then
		    	local isaoetargeting = self.inst.components.playercontroller:IsAOETargeting()
	        	local wantsdualaoetargeting = not isaoetargeting and self.inst.components.playercontroller:HasDualAOETargeting()
		    	if position == nil then
			        if GLOBAL.TheInput:GetHUDEntityUnderMouse() ~= nil then
			            return
			        end
			        if isaoetargeting then
						position = self.inst.components.playercontroller:GetAOETargetingPos()
					else
						position = GLOBAL.TheInput:GetWorldPosition()
						target = target or GLOBAL.TheInput:GetWorldEntityUnderMouse()
					end
		    	end
		    	local cansee
		        if target ~= nil then
		            cansee = target == self.inst or GLOBAL.CanEntitySeeTarget(self.inst, target)
			    	if cansee and wantsdualaoetargeting then
			    		local all_actions = self:GetRightClickActions(position, target, spellbook)
			    		rmb = getAOEAction(all_actions)
			    	end
			    end
		    end
		    return lmb, rmb
		end
	end)
end

--Remove only a percent of hammers instead of the entire hammer
AddComponentPostInit("builder",function(self)
	local old_RemoveIngredients = self.RemoveIngredients
	function self:RemoveIngredients(ingredients, recname,...)
		--print("RemoveIngredients",ingredients,recname)
		local recipe = GLOBAL.AllRecipes[recname]
    	if recipe and recipe.isanvilrecipe then
			for item, ents in pairs(ingredients) do
		        for k,v in pairs(ents) do
		            for i = 1, v do
		            	if k:HasTag("hammer") and k.components.finiteuses and not k:HasTag("usesdepleted") then
							local old_percent_hammer = math.min(k.components.finiteuses:GetPercent(),1)
							local percent = math.max(old_percent_hammer - TUNING.MOD_MODIFIER.HAMMER_PRICE,0)
							k.components.finiteuses:SetPercent(percent)
						else
		                	local item = self.inst.components.inventory:RemoveItem(k, false)
			                if item.components.container ~= nil then
			                    item.components.container:DropEverything(self.inst:GetPosition())
			                end
			                item:Remove()
			            end
		            end
		        end
		    end
		    return
		end
		return old_RemoveIngredients(self,ingredients,recname,...)
	end
end)

if GLOBAL.TUNING.MOD_MODIFIER.RETICULE then
	--Add a possibility to scale the reticule
	AddComponentPostInit("reticule",function(self)
		local old_CreateReticule = self.CreateReticule
		function self:CreateReticule(...)
			local ret = old_CreateReticule(self,...)
			if self.reticule and self.scale then
				self.reticule.AnimState:SetScale(self.scale,self.scale,self.scale)
			end
			return ret
		end

		local old_PingReticuleAt = self.PingReticuleAt
		function self:PingReticuleAt(pos,...)
			if self.scale ~= nil then
			    if self.pingprefab ~= nil and pos ~= nil then
					local platform
					if pos:is_a(GLOBAL.DynamicPosition) then
						platform = pos.walkable_platform
						pos = pos:GetPosition()
					end
					if pos ~= nil then
						local ping = GLOBAL.SpawnPrefab(self.pingprefab)
						if ping ~= nil then
							ping.AnimState:SetMultColour(GLOBAL.unpack(self.validcolour))
							ping.AnimState:SetAddColour(.2, .2, .2, 0)
							ping.AnimState:SetScale(self.scale,self.scale,self.scale)
							if self.updatepositionfn ~= nil then
								self.updatepositionfn(self.inst, pos, ping)
							else
								pos.x = pos.x or 0
								pos.z = pos.z or 0
								ping.Transform:SetPosition(pos.x, 0, pos.z)
							end
							if platform ~= nil then
								--Assume valid otherwise pos would've been nil
								--assert(platform:IsValid())
								ping.Transform:SetPosition(platform.entity:WorldToLocalSpace(ping.Transform:GetWorldPosition()))
								ping.entity:SetParent(platform.entity)
								ping:ListenForEvent("onremove", function()
									ping.Transform:SetPosition(ping.Transform:GetWorldPosition())
									ping.entity:SetParent(nil)
								end, platform)
							end
						end
					end
			    end
			else
				old_PingReticuleAt(self,pos,...)
			end
		end
	end)
end

local function CheckIfEnabled(enabled)
	if enabled == "never" then
		return false
	else
		return true
	end
end

--Check if fire and/or ice hounds are enabled
AddComponentPostInit("hounded", function(self, inst)
	inst:ListenForEvent("hounded_setsummervariant", function(src, enabled) TUNING.MOD_MODIFIER.FIRE_HOUNDS_ENABLED = CheckIfEnabled(enabled) end)
	inst:ListenForEvent("hounded_setwintervariant", function(src, enabled) TUNING.MOD_MODIFIER.ICE_HOUNDS_ENABLED = CheckIfEnabled(enabled) end)
end)

-------------------------------------------Brain changes-----------------------------------
-- Not needed anymore as this was the old shadowwaxwells, I now needed to copy their files, the changes are now implemented directly in there
--[[require "behaviours/chaseandattack"
require "behaviours/runaway"

local KITING_DIST = 3
local STOP_KITING_DIST = 5
local function ShouldKite(target, inst)
    return inst.components.combat:TargetIs(target) and target.components.health ~= nil and not target.components.health:IsDead()
end

--Add our modified duelist to the maxwellbrain (is nearly the same as normal duelist)
AddBrainPostInit("shadowwaxwellbrain",function(brain)
	local LeaderInRangeGroup = nil
	for i,node in ipairs(brain.bt.root.children) do
		if node.name == "Parallel" and node.children[1].name == "Leader In Range" then 
            LeaderInRangeGroup = node.children[2] 
        end
    end
    if LeaderInRangeGroup then
    	local summon_duelistfn = GLOBAL.IfNode(function() return brain.inst.prefab == "modifier_duelist" end, "Is Modifier Duelist",
    		GLOBAL.PriorityNode({
        		GLOBAL.WhileNode(function() return brain.inst.components.combat:GetCooldown() > .5 and ShouldKite(brain.inst.components.combat.target, brain.inst) end, "Dodge2",
            		GLOBAL.RunAway(brain.inst, { fn = ShouldKite, tags = { "_combat", "_health" }, notags = { "INLIMBO" } }, KITING_DIST, STOP_KITING_DIST)),
        		GLOBAL.ChaseAndAttack(brain.inst),
    		}, .25))
    	table.insert(LeaderInRangeGroup.children,2,summon_duelistfn)
    end
end)]]

-------------------------------------------Stategraph changes-------------------------------

--Used to change the attack speed of weapons with efficiency attribute
AddStategraphPostInit("wilson_client", function(sg)
	local _attack = sg.states["attack"]
	local _onenter = _attack.onenter
	_attack.onenter = function(inst,...)
		_onenter(inst,...)
		local weapon = inst.replica.inventory and inst.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
		--devprint("on enter attack state", weapon, weapon and weapon.attack_speed_mod)
		if weapon and weapon:HasTag("faster_attacker") and weapon.replica.mod_modifier and weapon.replica.mod_modifier._attackspeed then
			local speed = weapon.replica.mod_modifier._attackspeed:value()
			--devprint("attack state", speed, inst.sg.timeout, (inst.sg.timeout or 0.5)/speed)
			inst.anim_speed_changed = true
			inst.sg:SetTimeout((inst.sg.timeout or 0.5)/speed)
			inst.AnimState:SetDeltaTimeMultiplier(speed)
			for _, v in pairs(_attack.timeline) do
				v.time = v.time/speed
			end
		end
		return
	end
	local _onexit = _attack.onexit
	_attack.onexit = function(inst,...)
		if inst.anim_speed_changed then
			inst.AnimState:SetDeltaTimeMultiplier(1)
			inst.anim_speed_changed = nil
		end
		local weapon = inst.replica.inventory and inst.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
		if weapon and weapon:HasTag("faster_attacker") and weapon.replica.mod_modifier and weapon.replica.mod_modifier._attackspeed then
			local speed = weapon.replica.mod_modifier._attackspeed:value()
			for _, v in pairs(_attack.timeline) do
				v.time = v.time*speed
			end
		end
		return _onexit(inst,...)
	end
end)


------------------------------------------Add repair materials------------------------------

local repairitem = GLOBAL.TUNING.MOD_MODIFIER.REPAIR == 0 and "flint" or GLOBAL.TUNING.MOD_MODIFIER.REPAIR == 1 and "goldnugget" or nil
if repairitem then
	AddPrefabPostInit(repairitem, function(inst)
		if not GLOBAL.TheWorld.ismastersim then
    		return inst
		end
		inst:AddComponent("mod_modifier_repairer")
	end)
end

--------------------------------------------Boss Bonus-----------------------------------------

local bosses = {
	"alterguardian_phase1",
	"alterguardian_phase2",
	"alterguardian_phase3",
	"antlion",
	"bearger",
	"beequeen",
	"crabking",
	"deerclops",
	"dragonfly",
	"eyeofterror",
	"klaus",
	"lordfruitfly",
	"malbatross",
	"moose",
	"minotaur",
	"shadow_rook",
	"shadow_knight",
	"shadow_bishop",
	"stalker_forest",
	"stalker",
	"stalker_atrium",
	"toadstool",
	"twinofterror1",
	"twinofterror2",
}

GLOBAL.TUNING.MOD_MODIFIER.ITEMBOSSES = {
	"spear","nightsword","glasscutter","ruins_bat","hambat","tentaclespike","nightstick","batbat","spear_wathgrithr","trident","whip","moonglassaxe","multitool_axe_pickaxe","malbatross_beak","axe","pickaxe","minifan","hammer","pitchfork","shovel","cane","boomerang","icestaff","firestaff","staff_tornado","backpack","wathgrithrhat","hivehat","beefalohat","beehat","armorslurper","trunkvest_summer","bugnet","bushhat","catcoonhat","spicepack","blueamulet","greenamulet","sweatervest","greenstaff","eyebrellahat","watermelonhat","featherhat","hawaiianshirt","footballhat","blue_mushroomhat","red_mushroomhat","green_mushroomhat","flowerhat","deserthat","armorgrass","beargervest","icehat","icepack","lantern","amulet","armorwood","yellowamulet","armormarble","minerhat","molehat","opalstaff","armor_sanity","purpleamulet","onemanband","piggyback","trunkvest_winter","earmuffshat","raincoat","armordragonfly","seedpouch","slurtlehat","armorsnurtleshell","spiderhat","yellowstaff","strawhat","reflectivevest","walrushat","telestaff","orangestaff","orangeamulet","ruinshat","armorruins","tophat","umbrella","winterhat","krampus_sack","eyemaskhat","shieldofterror",
}

local function GetBossItem()
	local prefab = GLOBAL.TUNING.MOD_MODIFIER.ITEMBOSSES[math.random(1,#GLOBAL.TUNING.MOD_MODIFIER.ITEMBOSSES)]
	if prefab then
		local boss_item = GLOBAL.SpawnPrefab(prefab)
		if boss_item ~= nil and IsModifiable(boss_item) == true then
			return boss_item 
		end
		return GetBossItem()
	end
	return GetBossItem()
end

local function AddToBoss(inst)

	if not GLOBAL.TheWorld.ismastersim then
		return inst
	end

	if inst.components.lootdropper == nil then
		inst:AddComponent("lootdropper")
	end
	local maxhealth = inst.components.health and inst.components.health.maxhealth or 100
	if maxhealth > 10000 then
		maxhealth = 10000
	end
	for count = 1,maxhealth,2000 do
		inst.components.lootdropper:AddChanceLoot("adamantit_ore", GLOBAL.TUNING.MOD_MODIFIER.ADAMANTIT)
	end
	if GLOBAL.TUNING.MOD_MODIFIER.HUNTS_BOSSES > 0 then
		inst.components.lootdropper:AddChanceLoot("schatzkarte", GLOBAL.TUNING.MOD_MODIFIER.HUNTS_BOSSES)
	end

	if GLOBAL.TUNING.MOD_MODIFIER.MORE_MODIFIERS == 1 and inst.components.combat then
		local old_onkilledbyother = inst.components.combat.onkilledbyother
		inst.components.combat.onkilledbyother = function(inst,attacker,...)
			local chance1 = math.random() * 100
			local mod_8 = 0.16 * GLOBAL.TUNING.MOD_MODIFIER.CHANCE_8 * GLOBAL.TUNING.MOD_MODIFIER.PROB_HUNTS_BOSSES
			local mod_9 = 0.16 * GLOBAL.TUNING.MOD_MODIFIER.CHANCE_9 * GLOBAL.TUNING.MOD_MODIFIER.PROB_HUNTS_BOSSES
			local mod_num
			if chance1 < mod_8 then
				mod_num = 8
			end
			local chance2 = math.random() * 100
			if chance2 < mod_9 then
				mod_num = 9
			end
			if mod_num then
				local item_boss = GetBossItem()
				if item_boss ~= nil and item_boss.components.mod_modifier then
					local slot = 1
					item_boss.components.mod_modifier:ChangeModifier(slot,nil,mod_num)
					if inst.components.lootdropper then
						inst.components.lootdropper:FlingItem(item_boss)
					else
						local pos = inst.Transform:GetWorldPosition()
						item_boss.Transform:SetPosition(pos.x,pos.y,pos.z)
					end
				end
			end
			if old_onkilledbyother ~= nil then
				return old_onkilledbyother(inst,attacker,...)
			end
		end
	end
end

for _, v in ipairs(bosses) do
	AddPrefabPostInit(v, AddToBoss)
end

--Add modded bosses if they exist
local add_bosses = {
	"frogking",
	"chester_boss",
	"glommer_boss",
	"hoodedwidow",
	"moonmaw_dragonfly",
	"mock_dragonfly",
	"mothergoose",
	"tigershark",
	"twister",
	"kraken",
	"cherry_beequeen",
}

AddSimPostInit(function()
	for _, v in ipairs(add_bosses) do
		if GLOBAL.Prefabs[v] ~= nil then
			AddPrefabPostInit(v, AddToBoss)
		end
	end
end)



--added loot chances for chlorophyte and luminite ore
local chlorophyte_boss_list = {stalker_atrium = 5,twinofterror1 = 2,twinofterror2 = 2}
if GLOBAL.TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS >= 3 then
	for prefab,amount in pairs(chlorophyte_boss_list) do
		AddPrefabPostInit(prefab,function(inst)
			if not GLOBAL.TheWorld.ismastersim then
    			return inst
			end
			if inst.components.lootdropper == nil then
				return 
			end
			for count = 1,amount do
				inst.components.lootdropper:AddChanceLoot("chlorophyte_ore",GLOBAL.TUNING.MOD_MODIFIER.ADAMANTIT)
			end
		end)
	end
end

local luminite_boss_list = {alterguardian_phase3 = 4,alterguardian_phase2 = 3,alterguardian_phase1 = 2}
if GLOBAL.TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS == 4 then
	for prefab,amount in pairs(luminite_boss_list) do
		AddPrefabPostInit(prefab,function(inst)
			if not GLOBAL.TheWorld.ismastersim then
    			return inst
			end
			if inst.components.lootdropper == nil then
				return 
			end
			for count = 1,amount do
				inst.components.lootdropper:AddChanceLoot("luminite_ore",GLOBAL.TUNING.MOD_MODIFIER.ADAMANTIT)
			end
		end)
	end
end

AddPrefabPostInitAny(function(inst)
	if inst:HasTag("epic") == false then
		return
	end
	if not GLOBAL.TheWorld.ismastersim then
    	return inst
	end
	if inst.components.lootdropper == nil then
		inst:AddComponent("lootdropper")
	end
	inst.components.lootdropper:AddChanceLoot("adamantit_ore",GLOBAL.TUNING.MOD_MODIFIER.ADAMANTIT/4)
end)

----------------------------Treasure Map Code---------------------------------

local function NoHoles(pt)
	return not GLOBAL.TheWorld.Map:IsPointNearHole(pt)
end

local function TryTreasureMapSpawn(inst)
	if not inst.ismastersim then
		return
	end
	if inst.schatzkarten_zahl and inst.schatzkarten_zahl > 10 then
		return
	end
	local players = GLOBAL.AllPlayers
	for k,v in ipairs(players) do
		local luck = math.random()
		if luck < GLOBAL.TUNING.MOD_MODIFIER.HUNTS_PROB then
			local polly = GLOBAL.SpawnPrefab("polly_rogers")
			local x,y,z = v:GetPosition():Get()
			local offset = GLOBAL.FindWalkableOffset(GLOBAL.Vector3(x,y,z), 2 * GLOBAL.PI * math.random(), math.random(3,7), 8, true, false, NoHoles)
			polly:StopBrain()
			polly.Transform:SetPosition(x + offset.x, 25, z + offset.z)
			polly.sg:GoToState("fall_to_death")
		end
	end
end

--Add falling polly rogers state that spawns a treasure map
AddStategraphState("polly_rogers",
	GLOBAL.State{
		name = "fall_to_death",
		tags = { "flight", "notarget", "noattack", "busy" },

		onenter = function(inst)
			if inst.components.locomotor ~= nil then
				inst.components.locomotor:StopMoving()
			end
			inst.AnimState:PlayAnimation("fall_loop",true)
			inst.Physics:SetMotorVelOverride(math.random(-2,2), -12, math.random(-2,2))
		end,

		onupdate = function(inst,dt)
			local x, y, z = inst.Transform:GetWorldPosition()
			if y < 0.5 and not inst.finished_falling then
				inst.finished_falling = true
				inst.Physics:ClearMotorVelOverride()
				inst.Physics:Stop()
				inst.Physics:Teleport(x, 0, z)
				local fx = GLOBAL.SpawnPrefab("small_puff")
				fx.Transform:SetPosition(inst:GetPosition():Get())
				inst.AnimState:PlayAnimation("death")
				inst.SoundEmitter:PlaySound("monkeyisland/pollyroger/death")
				GLOBAL.RemovePhysicsColliders(inst)
				inst.components.lootdropper:FlingItem(GLOBAL.SpawnPrefab("schatzkarte"))
				inst:DoTaskInTime(22*GLOBAL.FRAMES, inst.Remove)
			end
		end,

		timeline = {
			GLOBAL.TimeEvent(6 * GLOBAL.FRAMES, function(inst) inst.SoundEmitter:PlaySound(inst.sounds.flyin) end),
		},

		onexit = function(inst)
			local x, y, z = inst.Transform:GetWorldPosition()
			if y > 0 then
				inst.Transform:SetPosition(x, 0, z)
			end
			inst.Physics:ClearMotorVelOverride()
			inst.AnimState:PlayAnimation("death")
			inst:DoTaskInTime(22*GLOBAL.FRAMES, inst.Remove)
		end,
	}
)

AddPrefabPostInit("world", function(inst)
	if not inst.ismastersim then
		return inst
	end
	inst:WatchWorldState("cycles", TryTreasureMapSpawn)
	inst:WatchWorldState("season", TryTreasureMapSpawn)
	return inst
end)

local treasure_map_droppers = {
	powder_monkey = 0.5,
	prime_mate = 1,
	polly_rogers = 2,
}

for prefab, amount in pairs(treasure_map_droppers) do
	AddPrefabPostInit(prefab, function(inst)
		if not inst.ismastersim then
			return inst
		end
		if inst.components.lootdropper == nil then
			inst:AddComponent("lootdropper")
		end
		inst.components.lootdropper:AddChanceLoot("schatzkarte", GLOBAL.TUNING.MOD_MODIFIER.HUNTS_PROB*amount)
	end)
end

AddPrefabPostInit("mound", function(inst)
	if not inst.ismastersim then
		return inst
	end
	inst:ListenForEvent("workfinished", function()
		if math.random() < GLOBAL.TUNING.MOD_MODIFIER.HUNTS_PROB then
			inst.components.lootdropper:SpawnLootPrefab("schatzkarte")
		end
	end)
end)

local function krampus_sack_fn(inst)
	local krampus_sack = GLOBAL.SpawnPrefab("krampus_sack")
	inst.components.unwrappable:WrapItems({krampus_sack})
	krampus_sack:Remove()
end



local function MoreThanXDays(x, days)
	return days > x and 1 or 0
end


TUNING.MOD_MODIFIER.HUNTS_DIFF_FN = {
	[1] = function(days) return {
		[1] = math.max(200 - days * 4,0),
		[2] = math.max(days * 2 - MoreThanXDays(50, days) * days * 4, 30),
		[3] = math.min(math.max(days - 30, 0), 70),
	} end,
	[2] = function(days) return {
		[1] = math.max(200 - days * 4, 50),
		[2] = math.min(math.max(days/2, 0), 30),
		[3] = math.min(math.max(days - 30, 0), 20),
	} end,
	[3] = function(days) return {
		[1] = math.max(100 - days * 4,5),
		[2] = math.min(math.max(days * 2, 0), 75),
		[3] = math.min(math.max(days - 30, 0), 20),
	} end,
	[4] = function(days) return {
		[1] = math.max(200 - days * 4,0),
		[2] = math.max(days * 2 - MoreThanXDays(50, days) * days * 4, 10),
		[3] = math.min(math.max(days - 30, 0), 90),
	} end,
	[5] = function() return {
		[1] = 1,
	} end,
	[6] = function() return {
		[1] = 7,
		[2] = 2,
		[3] = 1,
	} end,
	[7] = function() return {
		[2] = 1,
	} end,
	[8] = function() return {
		[1] = 1,
		[2] = 7,
		[3] = 2,
	} end,
	[9] = function() return {
		[3] = 1,
	} end,
	[10] = function() return {
		[1] = 1,
		[2] = 2,
		[3] = 7,
	} end,
}

TUNING.MOD_MODIFIER.TREASURE_LIST = {

	--easy =
	{
		{"redgem", 0.1, 10},
		{"bluegem", 0.1, 10},
		{"purplegem", 0.1, 10},
		{"livinglog", 0.1, 10},
		{"gears", 0.25, 6},
		{"marble", 0.2, 10},
		{"pigskin", 0.2, 10},
		{"multitool_axe_pickaxe", 0.05, 1},
		{"shovel_lunarplant", 0.1, 1},
		{"pickaxe_lunarplant", 0.1, 1},
		{"firestaff", 0.1, 1},
		{"icestaff", 0.1, 1},
		{"telestaff", 0.1, 1},
		{"minerhat", 0.1, 1},
		{"walrus_tusk", 0.1, 1},
	},

	--medium =
	{
		{"yellowgem", 0.1, 5},
		{"greengem", 0.1, 5},
		{"orangegem", 0.1, 5},
		{"yellowamulet", 0.05, 1},
		{"orangeamulet", 0.05, 1},
		{"greenamulet", 0.05, 1},
		{"dragonfruit", 0.3, 4},
		{"butter", 0.5, 2},
		{"powcake_spice_garlic", 0.1, 3},
		{"powcake_spice_chili", 0.1, 3},
		{"powcake_spice_sugar", 0.1, 3},
		{"powcake_spice_salt", 0.1, 3},
		{"sword_lunarplant", 0.1, 1},
		{"armor_lunarplant", 0.1, 1},
		{"lunarplanthat", 0.1, 1},
		{"staff_lunarplant", 0.1, 1},
		{"gift", 0.01, 1, krampus_sack_fn}
	},

	--hard =
	{
		{"opalpreciousgem", 0.1, 1},
		{"greenstaff", 0.1, 1},
		{"orangestaff", 0.1, 1},
		{"yellowstaff", 0.1, 1},
		{"opalstaff", 0.05, 1},
		{"armordragonfly", 0.1, 2},
		{"eyeturret_item", 0.05, 1},
		{"mandrake", 0.1, 5},
		{"alterguardianhat", 0.03, 1},
		{"armordreadstone", 0.1, 2},
		{"dreadstonehat", 0.1, 2},
		{"beequeenhat", 0.05, 1},
		{"purebrilliance", 0.2, 10},
		{"lunarplant_husk", 0.2, 10},
		{"horrorfuel", 0.2, 10},
		{"voidcloth", 0.2, 10},
		{"soil_amender_fermented", 0.2, 5},
		{"voidclothhat", 0.1, 2},
		{"armor_voidcloth", 0.1, 2},
		{"voidcloth_scythe", 0.1, 1},
		{"voidcloth_umbrella", 0.1, 1},
	},
}


for i = 2, TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS do
	if i == 2 then
		table.insert(TUNING.MOD_MODIFIER.TREASURE_LIST[1],{"adamantit_ore", TUNING.MOD_MODIFIER.ADAMANTIT, 7})
		table.insert(TUNING.MOD_MODIFIER.TREASURE_LIST[2],{"adamantit_ore", TUNING.MOD_MODIFIER.ADAMANTIT, 15})
		table.insert(TUNING.MOD_MODIFIER.TREASURE_LIST[3],{"adamantit_ore", TUNING.MOD_MODIFIER.ADAMANTIT, 30})
	elseif i == 3 then
		table.insert(TUNING.MOD_MODIFIER.TREASURE_LIST[2],{"chlorophyte_ore", TUNING.MOD_MODIFIER.ADAMANTIT, 2})
		table.insert(TUNING.MOD_MODIFIER.TREASURE_LIST[3],{"chlorophyte_ore", TUNING.MOD_MODIFIER.ADAMANTIT, 4})
	elseif i == 4 then
		table.insert(TUNING.MOD_MODIFIER.TREASURE_LIST[3],{"luminite_ore", TUNING.MOD_MODIFIER.ADAMANTIT, 1})
	end
end


TUNING.MOD_MODIFIER.TREASURECHASE_OPPONENT_LIST = {

	--easy =
	{

		bosses = {

			"spiderqueen",
			"warg",

		},

		epics = {

			"koalefant_summer",
			"rook",
			"bishop",
			"knight",
			"pigguard",
			"slurtle",

		},

		opponents = {

			"spider",
			"spider_warrior",
			"spider_spitter",
			"hound",
			"frog",
			"killerbee",
			"powder_monkey",
			"slurper",
			"bat",
			"molebat",
			"squid",
			"monkey",
		},

	},

	--medium =
	{

		bosses = {

			"deerclops",
			"spat",
			"minotaur",
			"moose",
			"bearger",

		},

		epics = {

			"spiderqueen",
			"leif",
			"rook",
			"bishop",
			"knight",
			"koalefant_summer",
			"warg",
			"worm",
			"lightninggoat",
			"grassgator",
			"moonpig",
			"mossling",
			"lavae",
			"shadowthrall_wings",
			"shadowthrall_horns",
			"shadowthrall_hands",
			"fused_shadeling",
		},

		opponents = {

			"spider_warrior",
			"spider_spitter",
			"spider_hider",
			"spider_dropper",
			"spider_moon",
			"merm",
			"mermguard",
			"tentacle",
			"tallbird",
			"walrus",
			"bunnyman",
			"beeguard",
			"mushgnome",
			"pigman",
			"pigguard",
			"ghost",
			"slurper",
		},

	},

	--hard =
	{

		bosses = {

			"stalker",
			"gingerbreadwarg",
			"daywalker",
			"deerclops",
			"bearger",
			"dragonfly",
			"beequeen",
			--"alterguardian_phase1", --TODO
			--"alterguardian_phase2", --TODO
			--"alterguardian_phase3", --TODO

		},

		epics = {

			"spiderqueen",
			"leif",
			"rook",
			"bishop",
			"knight",
			"koalefant_winter",
			"warg",
			"worm",
			"shadow_knight",
			"shadow_bishop",
			"shadow_rook",
			"shadowthrall_wings",
			"shadowthrall_horns",
			"shadowthrall_hands",
			"fused_shadeling",
		},

		opponents = {

			"spider_warrior",
			"spider_spitter",
			"spider_hider",
			"spider_dropper",
			"spider_moon",
			"spider_healer",
			"merm",
			"mermguard",
			"tentacle",
			"tallbird",
			"pigman",
			"walrus",
			"bunnyman",
			"mushgnome",
			"lightninggoat",
			"krampus",
		},

	},
}


local function AddBossesSafe(tab)
	for prefab, pos in pairs(tab) do
		if GLOBAL.Prefabs[prefab] ~= nil then
			table.insert(TUNING.MOD_MODIFIER.TREASURECHASE_OPPONENT_LIST[pos[1]][pos[2]], prefab)
		end
	end
end

AddSimPostInit(function()
	local bosses_to_add = {
		--Quest System
		frogking = {3, "bosses"},
		chester_boss = {3, "bosses"},
		glommer_boss = {3, "bosses"},

		--Uncompromising Mod
		aphid = {1, "opponents"},
		bushcrab = {1, "opponents"},
		snowmong = {1, "epics"},
		spider_trapdoor = {2, "opponents"},
		magmahound = {2, "opponents"},
		lightninghound = {2, "opponents"},
		sporehound = {2, "opponents"},
		scorpion = {2, "opponents"},
		snapdragon = {2, "epics"},
		knook = {2, "epics"},
		bight = {2, "epics"},
		roship = {2, "epics"},
		knook = {3, "epics"},
		bight = {3, "epics"},
		roship = {3, "epics"},
		hoodedwidow = {3, "bosses"},
		--moonmaw_dragonfly = {3, "bosses"},

		--Island Adventures
		crocodog = {1, "opponents"},
		poisoncrocodog = {1, "opponents"},
		watercrocodog = {1, "opponents"},
		snake = {1, "opponents"},
		snake_poison = {2, "opponents"},
		wildbore = {2, "opponents"},
		dragoon = {1, "epics"},
		dragoon = {2, "epics"},
		ox = {1, "epics"},
		ox = {2, "epics"},
		tigershark = {2, "bosses"},
		leif_palm = {2, "epics"},
		leif_jungle = {3, "epics"},
		mermfisher = {2, "opponents"},
		mermfisher = {3, "opponents"},
		tropical_spider_warrior = {1, "opponents"},
		tropical_spider_warrior = {2, "opponents"},
	}
	AddBossesSafe(bosses_to_add)
	if TUNING.MOD_MODIFIER.FIRE_HOUNDS_ENABLED then
		table.insert(TUNING.MOD_MODIFIER.TREASURECHASE_OPPONENT_LIST[1].opponents, "firehound")
		table.insert(TUNING.MOD_MODIFIER.TREASURECHASE_OPPONENT_LIST[1].opponents, "firehound")
	end

	if TUNING.MOD_MODIFIER.ICE_HOUNDS_ENABLED then
		table.insert(TUNING.MOD_MODIFIER.TREASURECHASE_OPPONENT_LIST[1].opponents, "icehound")
		table.insert(TUNING.MOD_MODIFIER.TREASURECHASE_OPPONENT_LIST[1].opponents, "icehound")
	end
end)


TUNING.MOD_MODIFIER.TREASURECHASE_DIFF_ENEMIES = {
	--easy
	{
		--wave 1
		{
			opponents = {math.floor(TUNING.MOD_MODIFIER.HUNTS*4),math.ceil(TUNING.MOD_MODIFIER.HUNTS*6)},
			epics = false,
			bosses = false,
		},
		--wave 2
		{
			opponents = {math.floor(TUNING.MOD_MODIFIER.HUNTS * 4), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 5)},
			epics = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 1), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 2) },
			bosses = false,
		},
	},
	--medium
	{
		--wave 1
		{
			opponents = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 4), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 6) },
			epics = false,
			bosses = false,
		},
		--wave 2
		{
			opponents = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 4), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 5) },
			epics = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 1), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 2) },
			bosses = false,
		},
		--wave 3
		{
			opponents = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 4), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 5) },
			epics = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 1), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 2) },
			bosses = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 0), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 1) },
		},
	},
	--hard
	{
		--wave 1
		{
			opponents = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 6), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 10) },
			epics = false,
			bosses = false,
		},
		--wave 2
		{
			opponents = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 6), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 10) },
			epics = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 2), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 3) },
			bosses = false,
		},
		--wave 3
		{
			opponents = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 6), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 10) },
			epics = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 2), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 3) },
			bosses = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 1), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 1) },
		},
		--wave 4
		{
			opponents = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 6), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 8) },
			epics = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 2), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 3) },
			bosses = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 2), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 3) },
		},
	},
}
--TODO: Fix alterguardian killing everything in their way...
--[[
--Stop laser and spikes from damaging other enemies
local UpvalueHacker = require("modifier_util/upvaluehacker")
AddSimPostInit(function()
	if not GLOBAL.TheWorld.ismastersim then
		return
	end
	--Laser
	local DAMAGE_CANT_TAGS_LASER = UpvalueHacker.GetUpvalue(GLOBAL.Prefabs.alterguardian_laser.fn, "common_fn", "Trigger", "DoDamage", "DAMAGE_CANT_TAGS")
	table.insert(DAMAGE_CANT_TAGS_LASER, "enemy_ally")
	--Spikes
	local DAMAGE_CANT_TAGS_SPIKES = UpvalueHacker.GetUpvalue(GLOBAL.Prefabs.alterguardian_phase2spiketrail.fn, "emerge", "try_spawn_spike", "DoAttack", "SPIKE_CANT_TAGS")
	table.insert(DAMAGE_CANT_TAGS_SPIKES, "enemy_ally")

end)

AddStategraphPostInit("alterguardian_phase1", function(sg)
	local DAMAGE_CANT_TAGS_ROLL = UpvalueHacker.GetUpvalue(sg.states["roll_stop"].timeline[3].fn, "DoAOEAttack", "TARGET_CANT_TAGS")
	table.insert(DAMAGE_CANT_TAGS_ROLL, "enemy_ally")
	local ROLL_CANT_TAGS = UpvalueHacker.GetUpvalue(sg.states["roll"].onupdate, "ROLL_CANT_TAGS")
	table.insert(ROLL_CANT_TAGS, "enemy_ally")
end)

]]
---------------------------------------------Colours----------------------------------------------

local modifier_colours = {
	{112/ 255, 128/ 255, 144/ 255,1},	-- SlateGray 1
	{210/ 255, 105/ 255, 30/ 255,1},	-- Chocolate 2
	{255/ 255, 255/ 255, 255/ 255,1},	-- White 3
	{0/ 255, 100/ 255, 0/ 255,1}, 		-- DarkGreen 4
	{0/ 255, 191/ 255, 255/ 255,1}, 	-- DeepSkyBlue 5
	{255/ 255, 0/ 255, 255/ 255,1}, 	-- Fuchsia 6
	{255/ 255, 215/ 255, 0/ 255,1}, 	-- Gold 7
	{128/ 255, 128/ 255, 128/ 255,1}, 	-- Grey 8
	{0/ 255, 0/ 255, 0/ 255,1}, 		-- Black 9
}

local modifier_colours2 = {
	{112/ 255, 128/ 255, 144/ 255, 0.3},	-- SlateGray 1
	{210/ 255, 105/ 255, 30/ 255, 0.3},		-- Chocolate 2
	{255/ 255, 255/ 255, 255/ 255, 0.3},	-- White 3
	{0/ 255, 100/ 255, 0/ 255, 0.3}, 		-- DarkGreen 4
	{0/ 255, 191/ 255, 255/ 255, 0.3}, 		-- DeepSkyBlue 5
	{255/ 255, 0/ 255, 255/ 255, 0.3}, 		-- Fuchsia 6
	{255/ 255, 215/ 255, 0/ 255, 0.3}, 		-- Gold 7
	{128/ 255, 128/ 255, 128/ 255, 0.3}, 	-- Grey 8
	{0/ 255, 0/ 255, 0/ 255, 0.3}, 			-- Black 9
}

local function mixcolours(table1,table2,...)
	if table1 == nil then
		return {1,1,1,1}
	end
	if not table2 then
		return table1
	end
	local table3 = {}
	for k,v in ipairs(table1) do 
		table.insert(table3, math.min((table1[k]+table2[k])/2,1))
	end
	return mixcolours(table3,...)
end

local function GiveColourTable(num,...)
	if num == nil then 
		return 
	else
		return modifier_colours[num:value()],GiveColourTable(...) 
	end
end

local colour_table_rainbow = {}

for count = 0,255,8 do
	table.insert(colour_table_rainbow,{ 255 / 255, count / 255, 0 / 255, 1 })
end
for count = 0,255,8 do
	table.insert(colour_table_rainbow,{ 255 - count / 255, 255 / 255, 0 / 255, 1 })
end
for count = 0,255,8 do
	table.insert(colour_table_rainbow,{ 0 / 255, 255 / 255, count / 255, 1 })
end
for count = 0,255,8 do
	table.insert(colour_table_rainbow,{ 0 / 255, 255 - count / 255, 255 / 255, 1 })
end
for count = 0,255,8 do
	table.insert(colour_table_rainbow,{ count / 255, 0 / 255, 255 / 255, 1 })
end
for count = 0,255,8 do
	table.insert(colour_table_rainbow,{ 255 / 255, 0 / 255, 255 - count/ 255, 1 })
end

local function rainbowcolor(self,step)
	step = step or 1
	local colour = colour_table_rainbow[self.colourtablepos]
	if self.colourtablepos >= #colour_table_rainbow then
		self.colourtablepos = 1
	end
	self.colourtablepos = self.colourtablepos + step
	return colour
end

-----------------------------------------ItemTile Colour Changes---------------------------------

--This means changing the colour of the string when looking at the items in your inventory 
--and changing the colour of the background of the item, depending on the modifier.


local function GiveIndexOfBiggestValue(tab)
	local count = 1
	local max_pos = 1
	local function max(x,y,...)
		if y == nil then
			return x
		end
		count = count + 1 
		if x >= y then
			return max(x,...)
		else
			max_pos = count
			return max(y,...)
		end
	end
	local ret = max(unpack(tab))
	return max_pos,ret
end


local amount_of_mods = {
	[1] = {{1,1},},
	[2] = {{0.5,1},{0.5,1},},
	[3] = {{0.5,1,},{0.5,0.5},{0.5,0.5},},
	[4] = {{0.5,0.5},{0.5,0.5},{0.5,0.5},{0.5,0.5},},
}

local anim_to_play = {
	"grey",
	"brown",
	"empty",
	"green",
	"blue",
	"pink",
	"gold",
	"rainbow",
	"glitch",
}

local point = 15.75

local slot_pos = {
	[1] = {{0,0},},

	[2] = {{-point,0},
		{point,0},},

	[3] = {{-point,0},
		{point,-point},
		{point,point},},

	[4] = {{-point,point},
		{-point,-point},
		{point,point},
		{point,-point},},
}

local should_hide = {[3] = true,[8] = true,[9] = true,}

local UIAnim = require "widgets/uianim"

local change_bg_type = COLOURS_CONFIG == 4 or COLOURS_CONFIG == 5

local function GiveBGColour(itemtile)
	--devprint("GiveBGColour", itemtile, itemtile.is_currently_dragged, itemtile.item)
	local drag = itemtile.is_currently_dragged
	if itemtile.item and itemtile.item.replica.mod_modifier and itemtile.item.replica.mod_modifier.numbers then
		local values = {}
		for k,v in ipairs(itemtile.item.replica.mod_modifier.numbers) do
			local val = v:value() ~= 0 and v:value()
			if val then
				table.insert(values,val)
			end
		end
		if #values > 0 then
			local amount = math.min(#values,4)
			if change_bg_type then
				if drag == true then
					for count = 1,amount do
						if itemtile["mod_bg_colour_bg_color"..count] ~= nil then
							itemtile["mod_bg_colour_bg_color"..count]:Hide()
						end

					end
				else
					for count = 1,amount do
						if values[count] == 8 then
							itemtile["mod_bg_colour_bg_color"..count] = itemtile:AddChild(Image("images/mod_modifier_images.xml", "rainbow.tex"))
						elseif values[count] == 9 then
							itemtile["mod_bg_colour_bg_color"..count] = itemtile:AddChild(Image("images/mod_modifier_images.xml", "glitch.tex"))
						else
							itemtile["mod_bg_colour_bg_color"..count] = itemtile:AddChild(Image("images/global.xml", "square.tex"))
							local tint = modifier_colours2[values [count] ] or {0/ 255, 0/ 255, 0/ 255, 0.3}
							tint[4] = 0.5
							itemtile["mod_bg_colour_bg_color"..count]:SetTint(unpack(tint))
						end
						itemtile["mod_bg_colour_bg_color"..count]:MoveToBack()
						itemtile["mod_bg_colour_bg_color"..count]:SetClickable(false)
						itemtile["mod_bg_colour_bg_color"..count]:SetPosition(unpack(slot_pos[amount][count]))
					end
				end
				for position in ipairs(values) do
					local anim_scale = amount_of_mods[amount][position]
					if drag ~= true then
						itemtile["mod_bg_colour_bg_color"..position]:SetScale(anim_scale[1],anim_scale[2],1)
					end
				end
			else
				if drag == true then
					if itemtile["mod_bg_colour_bg"] ~= nil then
						itemtile["mod_bg_colour_bg"]:Hide()
					end
				else
					itemtile["mod_bg_colour_bg"] = itemtile:AddChild(Image("images/mod_modifier_images.xml", "empty_border.tex"))
					itemtile["mod_bg_colour_bg"]:SetClickable(false)
					itemtile["mod_bg_colour_bg"]:MoveToBack()
				end
				for count = 1,amount do
					itemtile["mod_bg_colour"..count] = itemtile:AddChild(UIAnim())
					itemtile["mod_bg_colour"..count]:GetAnimState():SetBank("ui_anim_modifier")
					itemtile["mod_bg_colour"..count]:GetAnimState():SetBuild("ui_anim_modifier")
					itemtile["mod_bg_colour"..count]:SetClickable(false)
					itemtile["mod_bg_colour"..count]:MoveToBack()
					itemtile["mod_bg_colour"..count]:SetPosition(unpack(slot_pos[amount][count]))
				end
				if drag == true then
					for count = 1,amount do
						if itemtile["mod_bg_colour_bg_color"..count] ~= nil then
							itemtile["mod_bg_colour_bg_color"..count]:Hide()
						end

					end
				else
					for count = 1,amount do
						itemtile["mod_bg_colour_bg_color"..count] = itemtile:AddChild(Image("images/global.xml", "square.tex"))
						local tint = modifier_colours2[values [count] ] or {0/ 255, 0/ 255, 0/ 255, 0.3}
						itemtile["mod_bg_colour_bg_color"..count]:SetTint(unpack(tint))
						itemtile["mod_bg_colour_bg_color"..count]:SetClickable(false)
						itemtile["mod_bg_colour_bg_color"..count]:MoveToBack()
						itemtile["mod_bg_colour_bg_color"..count]:SetPosition(unpack(slot_pos[amount][count]))
					end
				end
				for position,value in ipairs(values) do
					local anim_scale = amount_of_mods[amount][position]
					if drag ~= true then
						if should_hide[value] == true then
							itemtile["mod_bg_colour_bg_color"..position]:Hide()
						end
						itemtile["mod_bg_colour_bg_color"..position]:SetScale(anim_scale[1],anim_scale[2],1)
					end
					if anim_to_play[value] then
						itemtile["mod_bg_colour"..position]:GetAnimState():PushAnimation(anim_to_play[value])
					end
					itemtile["mod_bg_colour"..position]:SetScale(anim_scale[1],anim_scale[2],1)
				end
			end
			return
		end
	end
	itemtile.inst:DoSimTaskInTime(1*GLOBAL.FRAMES,function()
		GiveBGColour(itemtile)
	end)
end

local change_name_color = COLOURS_CONFIG ~= 0 and COLOURS_CONFIG ~= 1 and COLOURS_CONFIG ~= 4

if COLOURS_CONFIG ~= 0 then
	AddClassPostConstruct("widgets/itemtile",function(itemtile) --itemtile=self
		--Change color of name
		if change_name_color then
			itemtile.colourtablepos = 1
			itemtile.random_colour = 1

			local old_ongainfocus = itemtile.OnGainFocus or function() end
			itemtile.OnGainFocus = function(self,...)
				self.change_mod_colour = self.inst:DoPeriodicTask(0,function()
					itemtile:SetTooltipColour(1,1,1,1)
				end)
				self.change_mod_colour_glitch = self.inst:DoPeriodicTask(1,function()
					itemtile.random_colour = math.random(1,#colour_table_rainbow)
				end)
				return old_ongainfocus(self,...)
			end
			local old_onlosefocus = itemtile.OnLoseFocus or function() end
			itemtile.OnLoseFocus = function(self,...)
				if self.change_mod_colour ~= nil then
					 self.change_mod_colour:Cancel()
					 self.change_mod_colour = nil
				end
				if self.change_mod_colour_glitch ~= nil then
					 self.change_mod_colour_glitch:Cancel()
					 self.change_mod_colour_glitch = nil
				end
				return old_onlosefocus(self,...)
			end

			local old_SetTooltipColour = itemtile.SetTooltipColour

			--First we change the tooltip colour by intercepting the SetToolTipColour function and changing
			--the colour if the item is modified.

			itemtile.SetTooltipColour = function(self, colour1, colour2, colour3, colour4)
				local colour = { colour1, colour2, colour3, colour4 }
				local old_colour = colour
				local target = GLOBAL.TheInput:GetHUDEntityUnderMouse()
				if target ~= nil then
					target = target.widget ~= nil and target.widget.parent ~= nil and target.widget.parent.item 
				else
					target = GLOBAL.TheInput:GetWorldEntityUnderMouse()
				end
				if target ~= nil and target.replica.mod_modifier ~= nil then
					if target.replica.mod_modifier.numbers then	
						local tabs = {0,0,0}		
						for k,v in ipairs(target.replica.mod_modifier.numbers) do
							local val = v:value()
							if val ~= 0 then
								if val == 8 then
									tabs[2] = tabs[2] + 1 --rainbow
								elseif val == 9 then
									tabs[3] = tabs[3] + 1 --glitch
								else
									tabs[1] = tabs[1] + 1 --normal
								end
							end
						end
						local winner,val = GiveIndexOfBiggestValue(table.reverse(tabs)) --reverse so that if there are equal values glitch > rainbow > normal
						winner = #tabs-winner+1
						if val ~= 0 then
							if winner == 3 then
								colour =  colour_table_rainbow[itemtile.random_colour]
							elseif winner == 2 then
								colour = rainbowcolor(itemtile)
							elseif winner == 1 then
								colour = mixcolours(GiveColourTable(unpack(target.replica.mod_modifier.numbers)))
							end
						end
					end
				end
				if type(colour) == "table" then
					return old_SetTooltipColour(self, unpack(colour))
				else
					return old_SetTooltipColour(self, unpack(old_colour))
				end
			end
		end

		--Then we change the background of the item by adding a new background that we put to the back.

		if COLOURS_CONFIG ~= 2 then
			local old_StartDrag = itemtile.StartDrag
			itemtile.StartDrag = function(itemtile,...)
				itemtile.is_currently_dragged = true
				return old_StartDrag(itemtile,...)
			end
			--DoSimTaskInTime as otherwise the values are not yet transmitted if the game is paused
			--itemtile.inst:DoSimTaskInTime(1*GLOBAL.FRAMES,function()
				GiveBGColour(itemtile)
			--end)
		end
	end)
end

local function InventoryBarPostInit(self)
	local old_OnNewActiveItem = self.OnNewActiveItem
	function self:OnNewActiveItem(item,...)
		old_OnNewActiveItem(self, item, ...)
		if self.hovertile ~= nil and self.hovertile.isactivetile then
			--devprint("OnNewActiveItem hovertile", self, item, self.hovertile,self.hovertile.is_currently_dragged)
			GiveBGColour(self.hovertile)
		end
	end
end

AddClassPostConstruct("widgets/inventorybar", InventoryBarPostInit)

-------------------------------------Hoverer Colour Changes-------------------------------

--This means changing the colour of items laying on the ground or somewhere else that 
--are not in your inventory.

if change_name_color then
	AddClassPostConstruct("widgets/hoverer",function(hoverer) --hoverer=self
		--devprint("hoverer", hoverer, hoverer.owner,hoverer.inst)
		hoverer.colourtablepos = 1
		hoverer.random_colour = 1
		hoverer.fn_change_random_colour = function()
			hoverer.random_colour = math.random(1,#colour_table_rainbow)
			hoverer.inst:DoTaskInTime(1,hoverer.fn_change_random_colour)
		end
		hoverer.inst:DoTaskInTime(1,hoverer.fn_change_random_colour)
		local old_SetColour = hoverer.text.SetColour
		hoverer.text.SetColour = function(self, colour1, colour2, colour3, colour4)
			local colour = { colour1, colour2, colour3, colour4 }
			local target = GLOBAL.TheInput:GetWorldEntityUnderMouse()		
			if target ~= nil and target.replica.mod_modifier then
				if target.replica.mod_modifier.numbers then	
					local tabs = {0,0,0}
					for k,v in ipairs(target.replica.mod_modifier.numbers) do
						local val = v:value()
						if val ~= 0 then
							if val== 8 then
								tabs[2] = tabs[2] + 1
							elseif val == 9 then
								tabs[3] = tabs[3] + 1
							else
								tabs[1] = tabs[1] + 1
							end
						end
					end
					local winner,val = GiveIndexOfBiggestValue(table.reverse(tabs))
					winner = #tabs-winner+1
					if val ~= 0 then
						if winner == 3 then
							colour = colour_table_rainbow[hoverer.random_colour]
						elseif winner == 2 then
							colour = rainbowcolor(hoverer)
						elseif winner == 1 then
							colour = mixcolours(GiveColourTable(unpack(target.replica.mod_modifier.numbers)))
						end
					end
				end
			end
			if colour == nil then
				colour = {1,1,1,1}
			end
			return old_SetColour(self, unpack(colour))
		end
	end)
end

-------------------------------------Name Changes---------------------------------------

--Changes the displayed name of the item, depending on the modifier and show the values that
--were modified.

local old = GLOBAL.EntityScript["GetDisplayName"]
	
local function GiveString(inst,str,with_modifiers)
	for position,value in ipairs(inst.replica.mod_modifier.values_modified) do 
		if value:value() ~= "" then
			local _values
			if with_modifiers then
		    	_values = value:value() ~= "" and value:value() or nil
		    end
		    local _adj = tostring(inst.replica.mod_modifier.modifiers[position]:value())
		    local adj = _adj ~= "Unchanging" and _adj ~= "" and (GLOBAL.STRINGS.MOD_MODIFIER.MODIFIERS[_adj] or _adj) or nil
		    str = (adj and adj.." " or "")..str..(_values and "\n".._values or "")
		end
	end
	return str
end


if GetModConfigData("DESCRIPTION") == 2 then
	GLOBAL.EntityScript["GetDisplayName"] = function(inst, ...)
	    local res = old(inst, ...)    
	    if inst.replica.mod_modifier ~= nil and inst.replica.mod_modifier.modifiers ~= nil and inst.replica.mod_modifier.values_modified ~= nil then
	    	return GiveString(inst,res,true)
	    end
	    return res
	end
elseif GetModConfigData("DESCRIPTION") == 1 then
	GLOBAL.EntityScript["GetDisplayName"] = function(inst, ...)
	    local res = old(inst, ...)    
	    if inst.replica.mod_modifier ~= nil and inst.replica.mod_modifier.modifiers ~= nil and inst.replica.mod_modifier.values_modified ~= nil then
	    	local str = res	
	    	if GLOBAL.TheInput:IsControlPressed(38) then
	    		return GiveString(inst,res,true)
	    	else
	    		return GiveString(inst,res,false)
	    	end
	    end
	    return res
	end
else
	GLOBAL.EntityScript["GetDisplayName"] = function(inst, ...)
	    local res = old(inst, ...)    
	    if inst.replica.mod_modifier ~= nil and inst.replica.mod_modifier.modifiers ~= nil then
	    	return GiveString(inst,res,false)
	    end
	    return res
	end
end

--------------------------------------Console commands---------------------------------------------------

function GLOBAL.c_changemodifier(pos,att,mod,inst)
	if not inst then
        inst = GLOBAL.ConsoleWorldEntityUnderMouse()
    end
    if inst.components.mod_modifier == nil then
    	print("[Modifier]",inst,"is not modifiable!")
    	return
    end
    local before = inst.components.mod_modifier:GetAllValues()
    inst.components.mod_modifier:ChangeModifier(pos,att,mod)
    local after = inst.components.mod_modifier:GetAllValues()
    for k,v in pairs(after) do 
    	local prev_val = (before[k][pos]) or "nil"
    	print("[Modifier] Changed "..tostring(k).." from value "..prev_val.." to value "..tostring(after[k][pos]))
    end
end

----------------------------------Compability with Quest System Mod--------------------------------------

if (GLOBAL.KnownModIndex:IsModEnabledAny("workshop-2597204554") or GLOBAL.KnownModIndex:IsModEnabledAny("workshop-2712827532") or GLOBAL.KnownModIndex:IsModEnabledAny("Quest_System")) and GetModConfigData("QUEST_SYSTEM") == true then
	modimport("quests_mod_modifier.lua")
end

---------------------------------------------------------------------------------------------------------
local ContainerWidget = require("widgets/containerwidget")
local AnvilForging = require("widgets/anvil_forging")
local Y_AXIS = GetModConfigData("ANVIL_WIDGET_POS_Y")
Y_AXIS = 100

-- We hook the OpenContainer function to open the entire widget when opening the anvil
AddClassPostConstruct("screens/playerhud", function(self)
	local old_OpenContainer = self.OpenContainer
	function self:OpenContainer(container, side, ...)
		if container ~= nil and container.prefab == "anvil" then
			if self.controls.anvil_forging ~= nil then
				self.controls.anvil_forging:Kill()
				self.controls.anvil_forging = nil
			end
			self.controls.anvil_forging = self.controls.top_root:AddChild(AnvilForging(self.owner, container))
			self.controls.anvil_forging:SetPreviousDropdowns()
			self.controls.anvil_forging:SetScale(GLOBAL.TUNING.MOD_MODIFIER.ANVIL_WIDGET)
			self.controls.anvil_forging:SetPosition(0, -450 + Y_AXIS)
			--Compability with UI Drag Zoom MirrorFlip[Client]
			if GLOBAL.TUNING.DRAGZOOMUIMOD and GLOBAL.TUNING.DRAGZOOMUIMOD.processUI then
				--self.controls.anvil_forging._DragZoomUIMod = {}
				--self.controls.anvil_forging._DragZoomUIMod.disablezoom = true
				GLOBAL.TUNING.DRAGZOOMUIMOD.processUI(self.controls.anvil_forging, "anvil_forging")
			end
			-- Set backpack button (necessary after reforging)
			if container and container.replica.container:IsEmpty() then
				self.controls.anvil_forging.backpack_button:Enable()
			else
				self.controls.anvil_forging.backpack_button:Disable()
			end
			-- Do the thing with the container widget
			self.controls.anvil_forging.containerwidget = self.controls.anvil_forging:AddChild(ContainerWidget(self.owner))
			local containerwidget = self.controls.anvil_forging.containerwidget
			containerwidget:SetScale(1)
			containerwidget:Open(container, self.owner)
			local old_Close = containerwidget.Close
			containerwidget.Close = function(widget, ...)
				if self.controls.anvil_forging ~= nil then
					self.controls.anvil_forging:Kill()
					self.controls.anvil_forging = nil
				end
				return old_Close(widget, ...)
			end
			self.controls.containers[container] = self.controls.anvil_forging.containerwidget
			self:CloseSpellWheel()
			if container.replica.container:IsEmpty() then
				self.controls.anvil_forging.forge_button:Disable()
			end
			local old_OnItemGet = containerwidget.OnItemGet
			containerwidget.OnItemGet = function(widget, ...)
				self.controls.anvil_forging:UpdateCurrRecipe()
				self.controls.anvil_forging.backpack_button:Disable()
				return old_OnItemGet(widget, ...)
			end
			local old_OnItemLose = containerwidget.OnItemLose
			containerwidget.OnItemLose = function(widget, ...)
				self.controls.anvil_forging.forge_button:Disable()
				self.controls.anvil_forging.backpack_button:Enable()
				return old_OnItemLose(widget, ...)
			end
		else
			return old_OpenContainer(self, container, side, ...)
		end
	end
end)

--Remove prototyper action appearing
AddComponentAction("SCENE", "prototyper", function(inst, doer, actions, right)
	if not right and inst.prefab == "anvil" then
		GLOBAL.RemoveByValue(actions, GLOBAL.ACTIONS.OPEN_CRAFTING)
	end
end)

--Add new string to show forge instead of open
local old_RUMMAGE_strfn = GLOBAL.ACTIONS.RUMMAGE.strfn
GLOBAL.ACTIONS.RUMMAGE.strfn = function(act, ...)
	if act.target ~= nil and act.target.prefab == "anvil" then
		return "ANVIL"
	end
	return old_RUMMAGE_strfn(act, ...)
end

--Remove zooming when scrolling on dropdowns
local function IsCursorOnHUD()
	local input = GLOBAL.TheInput
	return input.hoverinst and input.hoverinst.Transform == nil and input.hoverinst.entity:IsVisible()
end

local function playercontroller_postinit(self)
	local old_DoCameraControl = self.DoCameraControl
	function self:DoCameraControl()
		if not ((GLOBAL.TheInput:IsControlPressed(9--[[CONTROL_ZOOM_IN]]) or GLOBAL.TheInput:IsControlPressed(10--[[CONTROL_ZOOM_OUT]])) and IsCursorOnHUD() ) then
			if old_DoCameraControl ~= nil then
				old_DoCameraControl(self)
			end
		end

	end

end

AddComponentPostInit("playercontroller", playercontroller_postinit)

---------------------------------------------------------------------------------------------------------

--Set the icon for your new category
SetLoadingTipCategoryIcon("MODIFIERS","images/loadingtip_anvil.xml","loadingtip_anvil.tex")
--Add an own category for the tips
GLOBAL.LOADING_SCREEN_TIP_CATEGORIES["MODIFIERS"] = 2503437364

local start_tab = 
	{
	    MODIFIERS = 0.5,
	}

local end_tab = 
{
    LOADING_SCREEN = 2,
    MODIFIERS = 0.5,
}

--Add custom weights for this category
SetLoadingTipCategoryWeights(GLOBAL.LOADING_SCREEN_TIP_CATEGORY_WEIGHTS_START,start_tab)
SetLoadingTipCategoryWeights(GLOBAL.LOADING_SCREEN_TIP_CATEGORY_WEIGHTS_END,end_tab)

--Make a new strings table and add the strings to them
STRINGS.UI.LOADING_SCREEN_MODIFIERS_TIPS = {}
for key,tip in pairs(STRINGS.MOD_MODIFIER.LOADING_TIPS) do
	AddLoadingTip(STRINGS.UI.LOADING_SCREEN_MODIFIERS_TIPS,key,tip)
	AddLoadingTip(STRINGS.UI.LOADING_SCREEN_OTHER_TIPS,key,tip)
end

--Change the PickLoadingTip and CalculateLoadingTipWeights fn so that they also calculate the new category and choose the correct text for them
AddClassPostConstruct("loadingtipsdata",function(self)
	local old_PickLoadingTip = self.PickLoadingTip
	self.PickLoadingTip = function(self,loadingscreen,...)
		local tipdata = old_PickLoadingTip(self,loadingscreen,...)

		if tipdata and tipdata.icon == "loadingtip_anvil.tex" then
			tipdata.text = self:GenerateControlTipText(tipdata.id)
			--GLOBAL.dumptable(tipdata)
		end
		return tipdata
	end

	local old_CalculateLoadingTipWeights = self.CalculateLoadingTipWeights
	self.CalculateLoadingTipWeights = function(self,...)
		local loadingtipweights = old_CalculateLoadingTipWeights(self,...)
		loadingtipweights[GLOBAL.LOADING_SCREEN_TIP_CATEGORIES.MODIFIERS] = self:GenerateLoadingTipWeights(STRINGS.UI.LOADING_SCREEN_MODIFIERS_TIPS)
		return loadingtipweights
	end
end)

GLOBAL.TheLoadingTips = require("loadingtipsdata")()

-- Recalculate loading tip & category weights.
local TheLoadingTips = GLOBAL.TheLoadingTips
TheLoadingTips.loadingtipweights = TheLoadingTips:CalculateLoadingTipWeights()
TheLoadingTips.categoryweights = TheLoadingTips:CalculateCategoryWeights()

TheLoadingTips:Load()

