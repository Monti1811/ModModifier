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