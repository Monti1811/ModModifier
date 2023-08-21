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