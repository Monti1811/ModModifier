require = GLOBAL.require
STRINGS = GLOBAL.STRINGS
Vector3 = GLOBAL.Vector3
containers = require "containers"
unpack = GLOBAL.unpack
Image = require "widgets/image"
EQUIPSLOTS = GLOBAL.EQUIPSLOTS
TUNING = GLOBAL.TUNING

-------------------------------Mod Configs-------------------------------------

COLOURS_CONFIG = GetModConfigData("COLOURS")
ANVIL_CONFIG = GetModConfigData("ANVIL")
TUNING.MOD_MODIFIER = {}
local MOD_MODIFIER = TUNING.MOD_MODIFIER
MOD_MODIFIER.CHANCE_MODIFIER = GetModConfigData("CHANCE_MODIFIER") or 1
MOD_MODIFIER.CHANCE_MODIFIER2 = GetModConfigData("CHANCE_MODIFIER2") or 0.05
MOD_MODIFIER.ITEM_QUANTITY_CONFIG = GetModConfigData("ITEM_QUANTITY_CONFIG") or 1
MOD_MODIFIER.DURABILITY = GetModConfigData("durability_same") or false
MOD_MODIFIER.RANGE_MOD = GetModConfigData("MODIFIER") or 1
MOD_MODIFIER.HAMMER_PRICE = GetModConfigData("HAMMER_PRICE") or 0.25
MOD_MODIFIER.BACKPACKS = GetModConfigData("BACKPACKS") or 0
MOD_MODIFIER.REALISTIC = GetModConfigData("REALISTIC") or 1
MOD_MODIFIER.GLOWING = GetModConfigData("GLOWING") or 1
MOD_MODIFIER.ADAMANTIT = GetModConfigData("ADAMANTIT") or 0.2
MOD_MODIFIER.HUNTS = GetModConfigData("HUNTS") or 1
MOD_MODIFIER.HUNTS_DIFFICULTY = GetModConfigData("HUNTS_DIFFICULTY") or 1
MOD_MODIFIER.HUNTS_PROB = GetModConfigData("HUNTS_PROB") or 0.05
MOD_MODIFIER.HUNTS_BOSSES = GetModConfigData("HUNTS_BOSSES")
MOD_MODIFIER.FINISHED = GetModConfigData("FINISHED") or 0
MOD_MODIFIER.REPAIR = GetModConfigData("REPAIR") or 2
MOD_MODIFIER.MORE_MODIFIERS = GetModConfigData("MORE_MODIFIERS") or 1
MOD_MODIFIER.GIVEITEM = GetModConfigData("GIVEITEM") or 0
MOD_MODIFIER.CHANCE_8 = GetModConfigData("CHANCE_8") or 12.5
MOD_MODIFIER.CHANCE_9 = GetModConfigData("CHANCE_9") or 1.25
MOD_MODIFIER.MAX_AMOUNT_MODIFIERS = GetModConfigData("MAX_AMOUNT_MODIFIERS") or 2
MOD_MODIFIER.PROB_HUNTS_BOSSES = GetModConfigData("PROB_HUNTS_BOSSES") or 1
MOD_MODIFIER.TREASURECHASEDIST = GetModConfigData("TREASURECHASEDIST") or 0
MOD_MODIFIER.LANGUAGE = GetModConfigData("LANGUAGE") or "en"
MOD_MODIFIER.NO_SAME_MODS = GetModConfigData("NO_SAME_MODS")
MOD_MODIFIER.RETICULE = GetModConfigData("RETICULE")
MOD_MODIFIER.ANVIL_WIDGET = GetModConfigData("ANVIL_WIDGET")

local ATTRIBUTES_AMOUNT = 20

for i = 1,ATTRIBUTES_AMOUNT do
    MOD_MODIFIER["ATTRIBUTE_"..i] = GetModConfigData("ATTRIBUTE_"..i)
end

MOD_MODIFIER.ANVILITEMLIST = {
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
    adamantit_ore = 		{"leveling", 		    17, 3},
    goldnugget = 		    {"crit", 		        18, 10},
    goose_feather = 		{"dodge", 		        19, 6},
    acorn = 				{"toxic", 		        20, 15},
}

MOD_MODIFIER.ATTRIBUTES_NAMES = {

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
    [17] = "leveling",
    [18] = "crit",
    [19] = "dodge",
    [20] = "toxic",
}

MOD_MODIFIER.EQUIPMENT_MODIFIERS = {
    hat_armor = 		{2,4,6,7,8,15,17,20},
    hat_light = 		{2,6,7,8,9,14,17},
    hat = 				{2,6,7,8,14,15,17,19,20},
    amulet_light = 		{1,2,6,7,8,9,10,14,15,17},
    amulet = 			{1,2,6,7,8,9,14,15,17,19},
    body_armor = 		{1,2,4,6,7,8,15,17,20},
    body = 				{1,2,6,7,8,14,15,17,19,20},
    backpack = 			{6,7,8,11,15,16,17},
    hand_tool = 		{2,3,5,10,12,13,17,18,20},
    hand_speed = 		{1,2,3,5,10,12,13,17,18,19,20},
    hand_light =		{2,3,5,9,14,17,18},
    hand = 				{2,3,5,10,12,13,14,17,19,20},
    something_else = 	{1,2,6,7,8,14,15,17,19,20},
}

local attributes_name = MOD_MODIFIER.ATTRIBUTES_NAMES

MOD_MODIFIER.ACTIVE_ATTRIBUTES = {}
for i = 1,ATTRIBUTES_AMOUNT do
    if MOD_MODIFIER["ATTRIBUTE_"..i] then
        table.insert(MOD_MODIFIER.ACTIVE_ATTRIBUTES,attributes_name[i])
    end
end

--Chance to get a certain modifier if reforging with gold/rainbow/glitch bars
MOD_MODIFIER.HIGHER_CHANCES = {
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

MOD_MODIFIER.SLOT_ITEMS = {}

for prefab,slot in pairs(all_slot_items) do
    if slot <= MOD_MODIFIER.MAX_AMOUNT_MODIFIERS then
        MOD_MODIFIER.SLOT_ITEMS[prefab] = slot
    end
end

MOD_MODIFIER.SPELLS = {
    Fire = 1,
    Teleport = 2,
    Unchanging = 3,
    Light = 4,
    Heal = 5,
    Lightning = 6,
    HeatCold = 7,
    Summon = 8,
    ["Snare+Tentacle"] = 9,
}

MOD_MODIFIER.ITEMTYPES = {
    hat_armor = 1,
    hat_light = 2,
    hat = 3,
    amulet_light = 4,
    amulet = 5,
    body_armor = 6,
    body = 7,
    hand_speed = 8,
    hand_tool = 9,
    hand_light = 10,
    hand = 11,
    backpack = 12,
    something_else = 13,
}

MOD_MODIFIER.ITEMTYPES_INVERTED = table.invert(MOD_MODIFIER.ITEMTYPES)

MOD_MODIFIER.BODY_SLOTS = {
    [EQUIPSLOTS.BODY] = true,
}

