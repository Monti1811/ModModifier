name = "Modifiers for Equippable Items"
description = "Inspired by Terraria, here comes the modifiers for your weapons, clothes, amulets and more!\n\nUpdate 7.0: Added new modifier \"Toxic\", which poisons your enemies (hopefully).\n\nUpdate 6.0: Now with 3 new modifier: Leveling, Critical Hit and Dodge Chance! Leveling makes your items stronger with each level, but only for those abilities they had at the beginning. Also, a bad modifier will make your items worse ;) Critical Hit will give you a chance to do 1.5x damage and dodge chance will give you the chance to dodge incoming attacks! \n\nUpdate 5.0: Revamped the treasure chases! Now in 3 difficulties, scaled to the age of the server! New and smarter enemies ! Another modifier was added, spoilage rate! Russian language was added to the possible languages!\n\nUpdate 4.0 is out!\nComplete revamp of the forging process to make it easier. Check it out by clicking on the anvil!\n\nUpdate 3.0 is out!\nThe biggest update to date! Completely revamped the forging process, now you need to craft the items by standing near the anvil.\n4 new attributes: Magic,Lifeleech,Sanityaura and Hungerreduction. Have fun trying them out!\nYou can now disable specific attributes and disable the ability to have the same attribute twice on an item.\n\nUpdate 2.2 is out!\nAdded language config option and some small improvements.\n\nUpdate 2.1 is out! \nRework of the Efficiency Attribute to make it more valuable. Now especially good for fishing rods,tools and weapons."
author = "Monti"
version = "7.2.3"

forumthread = ""
api_version = 10

dst_compatible = true

all_clients_require_mod = true 

icon_atlas = "modicon.xml"
icon = "modicon.tex"

folder_name = folder_name or "ModModifier"
if not folder_name:find("workshop-") then
    name = name.." -dev"
end

server_filter_tags = {
"modifier","rpg","enchantment","item","monti",
}

bugtracker_config = {
    email = "georgwimbledon@gmail.com",
    upload_client_log = true,
    upload_server_log = true,
    upload_other_mods_crash_log = true,
    
}

priority = -21

local empty_opts = {{description = "", data = 0}}
local function Title(title, hover)
    return {
        name = title,
        hover = hover,  
        options = empty_opts,
        default = 0,
    }
end

local function Bool(name, label, hover, default)
    return {
        name = name,
        label = label,
        hover = hover,  
        options = 
        {
            {description = "Yes", data = true, hover = label.." will be enabled"}, 
            {description = "No", data = false, hover = label.." will be disabled"},
        },
        default = default,
    }
end

local function AttributeBool(name,num)
    return {
        name = "ATTRIBUTE_"..num,
        label = name,
        hover = "Choose if the attribute "..name.." should be enabled",  
        options = 
        {
            {description = "Yes", data = true, hover = name.." will be enabled"}, 
            {description = "No", data = false, hover = name.." will be disabled"},
        },
        default = true,
    }
end

configuration_options = {
Title("Modifiers options",""),
    {   
        name = "LANGUAGE",
        label = "Language",
        hover = "Set the language you want to use",
        options = 
        {
            {description = "English", data = "en"}, 
            {description = "Chinese", data = "ch"},
            {description = "Russian", data = "ru"},
            {description = "German", data = "de"},
        },
        default = "en",
    }, 
    {   
        name = "NO_SAME_MODS",
        label = "Multiple same Attributes",
        hover = "Choose if you want to be able to have the same attribute on one item multiple times or only once",
        options = 
        {
            {description = "Multiple", data = false, hover = "Items can have the same attribute multiple times"}, 
            {description = "Once", data = true, hover = "Items can have an attribute only once"},
        },
        default = true,
    },
    {   
        name = "CHANCE_MODIFIER",
        label = "Attributes",
        hover = "Define if every item should have an attribute, only a chance of an attribute or only an attribute after forging.",
        options = 
        {
            {description = "Only forging", data = 0, hover = "Only items that were forged will have an attribute"}, 
            {description = "All items", data = 1, hover = "Every item will have an attribute"},
            {description = "10%", data = 0.1, hover = "10% of all items will have an attribute"},
            {description = "20%", data = 0.2, hover = "20% of all items will have an attribute"},
            {description = "30%", data = 0.3, hover = "30% of all items will have an attribute"},
            {description = "40%", data = 0.4, hover = "40% of all items will have an attribute"},
            {description = "50%", data = 0.5, hover = "50% of all items will have an attribute"},
            {description = "60%", data = 0.6, hover = "60% of all items will have an attribute"},
            {description = "70%", data = 0.7, hover = "70% of all items will have an attribute"},
            {description = "80%", data = 0.8, hover = "80% of all items will have an attribute"},
            {description = "90%", data = 0.9, hover = "90% of all items will have an attribute"},
        },
        default = 1,
    },
    {   
        name = "CHANCE_MODIFIER2",
        label = "Second Attribute",
        hover = "Define the chance of an item to get a second attribute if they get a first attribute on creation",
        options = 
        {
            {description = "0%", data = 0, hover = "No item will get a second attribute without forging"}, 
            {description = "1%", data = 0.01, hover = "1% of items will get a second attribute without forging"},
            {description = "2%", data = 0.02, hover = "2% of items will get a second attribute without forging"},
            {description = "3%", data = 0.03, hover = "3% of items will get a second attribute without forging"},
            {description = "5%", data = 0.05, hover = "5% of items will get a second attribute without forging"},
            {description = "7%", data = 0.07, hover = "7% of items will get a second attribute without forging"},
            {description = "10%", data = 0.1, hover = "10% of items will get a second attribute without forging"},
            {description = "15%", data = 0.15, hover = "15% of items will get a second attribute without forging"},
            {description = "20%", data = 0.2, hover = "20% of items will get a second attribute without forging"},
            {description = "25%", data = 0.25, hover = "25% of items will get a second attribute without forging"},
            {description = "30%", data = 0.3, hover = "30% of items will get a second attribute without forging"},
        },
        default = 0.05,
    },
    {
        name = "MAX_AMOUNT_MODIFIERS",
        label = "Amount of possible modifiers",
        hover = "Define how many modifiers should be possible on a single item.",
        options = 
        {
            {description = "1", data = 1}, 
            {description = "2", data = 2},
            {description = "3", data = 3}, 
            {description = "4", data = 4},
        },
        default = 2,
    },
    {
        name = "durability_same",
        label = "Durability",
        hover = "Define if durability/fueled/perishable items will keep their values as they were or be replenished when forged",
        options = 
        {
        	{description = "Not replenished", data = true, hover = "Item will have the same percents as before forging"}, 
        	{description = "Replenished", data = false, hover = "Item will have 100% durability after forging"},
        },
        default = false,
    },
    {
        name = "RETICULE",
        label = "Reticule Magic",
        hover = "Define if some spells should have a reticule to show where the spell will spawn, may be more taxing for your pc",
        options = 
        {
            {description = "Enabled", data = true, hover = "Items with some specific magic modifiers will have a reticule"}, 
            {description = "Disabled", data = false, hover = "No additional reticule will be added"},
        },
        default = true,
    },
    {
        name = "MODIFIER",
        label = "Range of modifiers",
        hover = "Adjust the range of values that the modifiers can reach.",
        options = 
        {
            {description = "Very Small", data = 0.5, hover = "50% of normal values"}, 
        	{description = "Small", data = 0.75, hover = "75% of normal values"}, 
        	{description = "Normal", data = 1, hover = "100% of normal values"},
        	{description = "Big", data = 1.2, hover = "120% of normal values"},
        	{description = "Great", data = 1.3, hover = "130% of normal values"},
        	{description = "Enormous", data = 1.5, hover = "150% of normal values"},
        	{description = "Don't do this...", data = 2, hover = "200% of normal values"},
        },
        default = 1,
    },
    {
        name = "REALISTIC",
        label = "Realistic distribution of Attributes",
        hover = "If all attributes can be had on every item or only on those where it makes sense.",
        options = 
        {
            {description = "Realistic", data = 0, hover = "Items can only get attributes that make sense"}, 
            {description = "On all items", data = 1, hover = "Every item can get every attribute (if it's possible)"},
        },
        default = 1,
    },
    {
        name = "GLOWING",
        label = "Glowing attribute options",
        hover = "If the attribute Glowing should give light or give more time before Charlie.",
        options = 
        {
            {description = "Light", data = 0, hover = "Light range and brightness changes"}, 
            {description = "More time", data = 1, hover = "Delay between Charlie's attacks changes"},
        },
        default = 0,
    },
    {
        name = "MORE_MODIFIERS",
        label = "More Modifiers",
        hover = "Define if you want 2 higher modifiers that are very rare to obtain, but are much stronger.",
        options = 
        {
            {description = "7 Modifiers", data = 0, hover = "Modifiers from worst to best"}, 
            {description = "9 Modifiers", data = 1, hover = "Modifiers from worst to best + rainbow + glitch"},
        },
        default = 1,
    },
    {
        name = "CHANCE_8",
        label = "Chance of Modifier Rainbow",
        hover = "Define the chances of getting a modifier of level Rainbow.",
        options = 
        {
            {description = "0.1%", data = 2.5}, 
            {description = "0.2%", data = 5}, 
            {description = "0.3%", data = 7.5}, 
            {description = "0.4%", data = 10}, 
            {description = "0.5%", data = 12.5}, 
            {description = "0.6%", data = 15}, 
            {description = "0.7%", data = 17.5}, 
            {description = "0.8%", data = 20}, 
            {description = "0.9%", data = 22.5}, 
            {description = "1%", data = 25}, 
        },
        default = 12.5,
    },
    {
        name = "CHANCE_9",
        label = "Chance of Modifier Glitch",
        hover = "Define the chances of getting a modifier of level Glitch.",
        options = 
        {
            {description = "0.01%", data = 0.25}, 
            {description = "0.02%", data = 0.5}, 
            {description = "0.03%", data = 0.75}, 
            {description = "0.04%", data = 1}, 
            {description = "0.05%", data = 1.25}, 
            {description = "0.06%", data = 1.5}, 
            {description = "0.07%", data = 1.75}, 
            {description = "0.08%", data = 2}, 
            {description = "0.09%", data = 2.25}, 
            {description = "0.1%", data = 2.5}, 
        },
        default = 1.25,
    },
    {
        name = "BACKPACKS",
        label = "Attributes on Backpacks",
        hover = "Enable or disable attributes on backpacks.",
        options = 
        {
            {description = "No modifiers", data = 0, hover = "Backpacks can't be modified and reforged"}, 
            {description = "With modifiers", data = 1, hover = "Backpacks can be modified and reforged"},
            {description = "No space modifier", data = 2, hover = "Backpacks can be modified, but not with space modifier"},
        },
        default = 1,
    },
    {
        name = "FINISHED",
        label = "Depleted Items",
        hover = "Adjust how you want items to behave and if they disappear when empty.",
        options = 
        {
            {description = "Like normal", data = 0, hover = "Items will behave like in the base game, i.e will disappear if depleted"}, 
            {description = "Repairable", data = 3, hover = "Items will disappear if depleted. Can be repaired."},
            {description = "Repairable+", data = 1, hover = "Items will disappear except if gold,rainbow or glitch modifier. Can be repaired."},
            {description = "Repairable/unbreakable", data = 2,hover = "Items won't disappear. Can be repaired."},
        },
        default = 1,
    },
    {
        name = "REPAIR",
        label = "Cost of repair",
        hover = "Adjust how much it costs to repair items",
        options = 
        {
            {description = "Flint", data = 0, hover = "Can use flint to repair 10% of item"}, 
            {description = "Gold", data = 1, hover = "Can use goldnuggets to repair 10% of item"},
            {description = "Adamantite", data = 2, hover = "Can use adamantite or better ore to repair 100% of item"},
        },
        default = 2,
    },
Title("Anvil Options", ""),
    {
        name = "HAMMER_PRICE",
        label = "Hammer Price",
        hover = "Define if the hammer should be consumed entirely or only lose durability",
        options =
        {
            {description = "Use 1/16 Hammer", data = 0.0625},
            {description = "Use 1/8 Hammer", data = 0.125},
            {description = "Use 1/4 Hammer", data = 0.25},
            {description = "Use 1/2 Hammer", data = 0.5},
            {description = "Use 1 Hammer", data = 1},
        },
        default = 0.25,
    },
    {
        name = "ITEM_QUANTITY_CONFIG",
        label = "Reforge Price",
        hover = "How difficult the Reforging should be",
        options =
        {
            {description = "Easy", data = 0.3, hover = "50% of normal costs"},
            {description = "Normal", data = 0.6, hover = "100% of normal costs"},
            {description = "Difficult", data = 1, hover = "166% of normal costs"},
            {description = "Very Difficult", data = 1.5, hover = " 250% of normal costs"},
        },
        default = 0.6,
    },

    {
        name = "ANVIL",
        label = "Anvil Price",
        hover = "How difficult the anvil should be to make",
        options =
        {
            {description = "Easy", data = 0, hover = "󰀝: 10 Flint/3 Boards/2 Cut Stones"},
            {description = "Normal", data = 1, hover = "󰀝: 3 Ropes/5 Goldnugget/5 Cut Stones"},
            {description = "Difficult", data = 2, hover = "󰀩: 10 Marmor/5 Red Gems/3 Purple Gems",},
            {description = "Very Difficult", data = 3, hover = "󰀀Ancient Psendoscience Station: 10 Moonrocks/5 Thulecite/5 Living Logs"},
        },
        default = 1,
    },
    {
        name = "GIVEITEM",
        label = "Forging Item Spawning",
        hover = "Choose if the item should be thrown out of the anvil/should be given to you directly/stay in the anvil.",
        options =
        {
            {description = "Thrown", data = 0, hover = "The item will be thrown after forging"},
            {description = "Given", data = 1, hover = "The item will be given directly to you after forging"},
            {description = "Stay", data = 2, hover = "The item will stay in the anvil after forging"},
        },
        default = 0,
    },
Title("Ore Options", ""),    
    {
        name = "ADAMANTIT",
        label = "Adamantite Ore probability,",
        hover = "Adjust the droprate for Adamantite/Chlorophyte/Luminite Ore.",
        options = 
        {
            {description = "1%", data = 0.01}, 
            {description = "5%", data = 0.05},
            {description = "10%", data = 0.1},
            {description = "15%", data = 0.15},
            {description = "20%", data = 0.2},
            {description = "25%", data = 0.25},
            {description = "30%", data = 0.30},
            {description = "40%", data = 0.4},
            {description = "60%", data = 0.6},
            {description = "80%", data = 0.8},
            {description = "100%", data = 1, hover = "Well duh!!!"},
        },
        default = 0.2,
    },
    Bool("CRAFT_ORE_ADAMANTITE", "Craftable Adamantite Ore", "Define if Adamantite Ore should be craftable", false),
    Bool("CRAFT_ORE_CHLOROPHYTE", "Craftable Chlorophyte Ore", "Define if Chlorophyte Ore should be craftable", false),
    Bool("CRAFT_ORE_LUMINITE", "Craftable Luminite Ore", "Define if Luminite Ore should be craftable", false),
    {
        name = "CRAFT_ORE_DIFFICULTY",
        label = "Craftable Ores price",
        hover = "How difficult the craftable ores should be to make",
        options = 
        {
            {description = "Easy", data = 1, hover = ""}, 
            {description = "Normal", data = 2, hover = ""},
            {description = "Difficult", data = 3, hover = "",},
            {description = "Very Difficult", data = 4, hover = ""},
        },
        default = 2,
    },
Title("Hunts options", ""),
    {
        name = "HUNTS_DIFFICULTY",
        label = "Difficulty of treasure chases",
        hover = "Adjust which difficulty of treasure maps is found, percentages shown are when the server is old (E = Easy, M = Medium, D = Difficult).",
        options =
        {
            {description = "Balanced", data = 1, hover = "Adjusted to age of server (E=0,M=30,D=70), will reach these gradually"},
            {description = "Balanced Easy", data = 2, hover = "Adjusted to age of server, trend easy (E=50,M=30,D=20), will reach these gradually"},
            {description = "Balanced Medium", data = 3, hover = "Adjusted to age of server, trend medium (E=5,M=75,D=20), will reach these gradually"},
            {description = "Balanced Difficult", data = 4, hover = "Adjusted to age of server, trend difficult (E=0,M=10,D=90), will reach these gradually"},
            {description = "Only Easy", data = 5, hover = "Only easy treasure chases"},
            {description = "Mostly Easy", data = 6, hover = "Mostly easy treasure chases (E=70,M=20,D=10)"},
            {description = "Only Medium", data = 7, hover = "Only medium treasure chases"},
            {description = "Mostly Medium", data = 8, hover = "Mostly medium treasure chases (E=10,M=70,D=20)"},
            {description = "Only Difficult", data = 9, hover = "Only difficult treasure chases"},
            {description = "Mostly Difficult", data = 10, hover = "Mostly difficult treasure chases (E=10,M=20,D=70)"},
        },
        default = 1,
    },
    {
        name = "HUNTS",
        label = "Amount of enemies of treasure chases",
        hover = "Adjust the amount of enemies of the treasure chases.",
        options = 
        {
            {description = "Too Easy", data = 0.1, hover = "10% of enemies"},
            {description = "Very Easy", data = 0.3, hover = "30% of enemies"},
            {description = "Easy", data = 0.6, hover = "60% of enemies"},
            {description = "Normal", data = 1, hover = "100% of enemies "},
            {description = "Difficult", data = 1.5, hover = "150% of enemies"},
            {description = "Very Difficult", data = 2, hover = "200% of enemies"},
        },
        default = 1,
    },
    {
        name = "HUNTS_PROB",
        label = "Probability of treasure chases",
        hover = "Adjust the probability of the treasure chases.",
        options = 
        {
            {description = "1%", data = 0.01}, 
            {description = "3%", data = 0.03},
            {description = "5%", data = 0.05},
            {description = "10%", data = 0.1},
            {description = "20%", data = 0.2},
            {description = "30%", data = 0.3},
            {description = "40%", data = 0.4},
            {description = "50%", data = 0.5},
            {description = "60%", data = 0.6},
            {description = "70%", data = 0.7},
            {description = "80%", data = 0.8},
            {description = "90%", data = 0.9},
            {description = "100%", data = 1},
        },
        default = 0.05,
    },
    {
        name = "HUNTS_BOSSES",
        label = "Treasure Map Drops from Bosses",
        hover = "Adjust if treasure maps should drop from bosses and with which probability.",
        options =
        {
            {description = "No Drop", data = 0, hover = "Bosses will drop no treasure maps"},
            {description = "1%", data = 0.01},
            {description = "3%", data = 0.03},
            {description = "5%", data = 0.05},
            {description = "10%", data = 0.1},
            {description = "20%", data = 0.2},
            {description = "30%", data = 0.3},
            {description = "40%", data = 0.4},
            {description = "50%", data = 0.5},
            {description = "60%", data = 0.6},
            {description = "70%", data = 0.7},
            {description = "80%", data = 0.8},
            {description = "90%", data = 0.9},
            {description = "100%", data = 1},
        },
        default = 0.05,
    },
    {
        name = "TREASURECHASEDIST",
        label = "Allowed distance of enemies during chase",
        hover = "Adjust the distance that enemies are allowed to move from the treasure chase before they are teleported back. Useful if you have problems to find the last ones.",
        options = 
        {
            {description = "No teleport", data = 0,hover = "Enemies are not teleported back"}, 
            {description = "30 Units", data = 900,hover = "Enemies are teleported back after moving 30 units from the treasure chase"},
            {description = "40 Units", data = 1600,hover = "Enemies are teleported back after moving 40 units from the treasure chase"},
            {description = "50 Units", data = 2500,hover = "Enemies are teleported back after moving 50 units from the treasure chase"},
            {description = "70 Units", data = 4900,hover = "Enemies are teleported back after moving 70 units from the treasure chase"},
            {description = "90 Units", data = 8100,hover = "Enemies are teleported back after moving 90 units from the treasure chase"},
            {description = "120 Units", data = 14400,hover = "Enemies are teleported back after moving 120 units from the treasure chase"},
        },
        default = 4900,
    },
    {
        name = "PROB_HUNTS_BOSSES",
        label = "Probability of rainbow/glitch items from hunts/bosses",
        hover = "Adjust the probability of getting a rainbow or glitch item from a hunt or boss. Values are for 0.5% Rainbow and 0.05% Glitch",
        options = 
        {
            {description = "0.2%/0.02%", data = 0.1,hover = "The probabilities are linked to your chosen rainbow/glitch probabilities"}, 
            {description = "0.5%/0.05%", data = 0.25,hover = "The probabilities are linked to your chosen rainbow/glitch probabilities"}, 
            {description = "1%/0.1%", data = 0.5,hover = "The probabilities are linked to your chosen rainbow/glitch probabilities"},
            {description = "2%/0.2%", data = 1,hover = "The probabilities are linked to your chosen rainbow/glitch probabilities"},
            {description = "3%/0.3%", data = 1.5,hover = "The probabilities are linked to your chosen rainbow/glitch probabilities"},
            {description = "5%/0.5%", data = 2.5,hover = "The probabilities are linked to your chosen rainbow/glitch probabilities"},
            {description = "10%/1%", data = 5,hover = "The probabilities are linked to your chosen rainbow/glitch probabilities"},
            {description = "20%/2%", data = 10,hover = "The probabilities are linked to your chosen rainbow/glitch probabilities"},
            {description = "30%/3%", data = 15,hover = "The probabilities are linked to your chosen rainbow/glitch probabilities"},
        },
        default = 1,
    },
Title("HUD settings", ""),
    {
        name = "DESCRIPTION",
        label = "Description of the modifiers",
        hover = "Adjust if the modifier should be seen when mousing over the item, if pressing Left Alt, or not at all.",
        options = 
        {
            {description = "Not at all", data = 0, hover = "You won't see additional details"}, 
            {description = "Only with left alt", data = 1, hover = "You will see additional details when holding left Alt"},
            {description = "Always", data = 2, hover = "You will see additional details every time"},
        },
        default = 2,
    },
    {
        name = "COLOURS",
        label = "Colour/Animation Configurations",
        hover = "Should there be colours/animations, and if yes, where?",
        options = 
        {
            {description = "No colours", data = 0, hover = "No animations and no changes in the colour of the names"}, 
            {description = "Color background", data = 4, hover = "Only a colored background is shown, no changes in the colour of the names"},
            {description = "Only animations", data = 1, hover = "Only animations are shown, no changes in the colour of the names"},
            {description = "Only the names", data = 2, hover = "Only the colour of the name changes, no animations"},
            {description = "Names and animations", data = 3, hover = "Animations are shown and the colour of the name changes"},
            {description = "Names and Color", data = 5, hover = "A colored background is shown and the colour of the name changes"},
        },
        default = 3,
    },
    {
    name = "ANVIL_WIDGET",
    label = "Size of anvil widget",
    hover = "Adjust the size of the anvil widget that opens if you reforge an item.",
    options =
    {
        {description = "Very small", data = 0.25, hover = "25% of normal size"},
        {description = "Small", data = 0.5, hover = "50% of normal size"},
        {description = "Smaller", data = 0.75, hover = "75% of normal size"},
        {description = "Normal", data = 1, hover = "100% of normal size"},
        {description = "Bigger", data = 1.25, hover = "125% of normal size"},
        {description = "Big", data = 1.5, hover = "150% of normal size"},
        {description = "Very big", data = 1.75, hover = "175% of normal size"},
    },
    default = 1,
    },
    {
    name = "ANVIL_WIDGET_POS_Y",
    label = "Position of anvil widget",
    hover = "Adjust the position of the y axis of the anvil widget that opens if you reforge an item.",
    options =
    {
        {description = "-100", data = 0.25, hover = "Move the screen 100 pixels to the bottom"},
        {description = "-50", data = 0.5, hover = "Move the screen 50 pixels to the bottom"},
        {description = "-25", data = 0.75, hover = "Move the screen 25 pixels to the bottom"},
        {description = "0", data = 0, hover = "Initial position"},
        {description = "25", data = 1.25, hover = "Move the screen 25 pixels to the top"},
        {description = "50", data = 1.5, hover = "Move the screen 50 pixels to the top"},
        {description = "100", data = 1.75, hover = "Move the screen 100 pixels to the top"},
    },
    default = 0,
    },
Title("Mod Compability Options", ""),
    {
        name = "QUEST_SYSTEM",
        label = "Quest System",
        hover = "Choose if you want to have new quests if Quest System is enabled.",
        options = 
        {
            {description = "Yes", data = true}, 
            {description = "No", data = false},
        },
        default = true,
    },
Title("Controller settings", ""),
    {
        name = "ACTIVATE",
        label = "Controller Buttons for Anvil",
        hover = "Activate or deactivate controller buttons for the anvil. Used if you are using a controller and can't reforge without using the mouse.",
        options = 
        {
            {description = "On", data = true, hover = "A controller can now be used to forge"}, 
            {description = "Off", data = false, hover = "It's now not possible to forge with a controller"},
        },
        default = true,
    },
    {
        name = "CONTROLLER_REFORGE",
        label = "Controller Buttons for Reforging",
        hover = "Choose the button that should be used to put a backback into the anvil. Used by pressing the left or right stick down.",
        options = 
        {
            {description = "L-Stick", data = 70}, 
            {description = "R-Stick", data = 71},
        },
        default = 70,
    },

Title("Attribute Settings", ""),
    AttributeBool("Speed",1),
    AttributeBool("Durability",2),
    AttributeBool("Damage",3),
    AttributeBool("Armor",4),
    AttributeBool("Range",5),
    AttributeBool("Cold Insulation",6),
    AttributeBool("Heat Insulation",7),
    AttributeBool("Waterproofness",8),
    AttributeBool("Glowingrange",9),
    AttributeBool("Efficiency",10),
    AttributeBool("Space",11),
    AttributeBool("Magic",12),
    AttributeBool("Leech",13),
    AttributeBool("Sanity Aura",14),
    AttributeBool("Hunger Reduction",15),
    AttributeBool("Preservation",16),
    AttributeBool("Leveling",17),
    AttributeBool("Critical Hit",18),
    AttributeBool("Dodge",19),
    AttributeBool("Toxic",20),
}
