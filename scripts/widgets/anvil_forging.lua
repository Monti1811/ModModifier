local Widget = require "widgets/widget"
local TEMPLATES = require "widgets/redux/templates"
local Text = require "widgets/text"
local Image = require "widgets/image"
local Button = require "widgets/button"
local TextButton = require "widgets/textbutton"
local TextEdit = require "widgets/textedit"
local Templates = require "widgets/templates"
local Templates_R = require "widgets/redux/templates"
local ImageButton = require "widgets/imagebutton"
local ScrollableList = require "widgets/scrollablelist"
local FilterBar = require "widgets/redux/filterbar"
local ItemExplorer = require "widgets/redux/itemexplorer"
local DropDown = require("widgets/mod_modifier_dropdown")
local IngredientUI = require "widgets/ingredientui"
local ContainerWidget = require("widgets/containerwidget")
local ModifierChances = require("widgets/modifier_chances")

local function DEBUG_IMAGE(bool)
    if bool then
        return "images/White_Square.xml", "White_Square.tex"
    end

    return nil, nil
end

local equipment_modifiers = {
    hat_armor = 		{2,4,6,7,8,15},
    hat_light = 		{2,6,7,8,9,14},
    hat = 				{2,6,7,8,14,15},
    amulet_light = 		{1,2,6,7,8,9,10,14,15},
    amulet = 			{1,2,6,7,8,9,14,15},
    body_armor = 		{1,2,4,6,7,8,15},
    body = 				{1,2,6,7,8,14,15},
    backpack = 			{6,7,8,11,15},
    hand_tool = 		{2,3,5,10,12,13},
    hand_speed = 		{1,2,3,5,10,12,13},
    hand_light =		{2,3,5,9,14},
    hand = 				{2,3,5,10,12,13,14},
    something_else = 	{1,2,6,7,8,14,15},
}

local attributes_name = {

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
}

local attribute_to_num = table.invert(attributes_name)

local ingredients = {}

local string_to_item = {}

local dropdown_attributes_data = {}

local function getTabFromKey(tab, key)
    for new_key, subtab in pairs(tab) do
        if subtab[1] == key then
            return new_key, subtab
        end
    end
end

for key, attribute in ipairs(TUNING.MOD_MODIFIER.ACTIVE_ATTRIBUTES) do
    local anviltabkey, anvil_tab = getTabFromKey(TUNING.MOD_MODIFIER.ANVILITEMLIST, attribute)
    local prefab = anviltabkey
    local data = Ingredient(prefab, anvil_tab[3] * TUNING.MOD_MODIFIER.ITEM_QUANTITY_CONFIG)
    ingredients[prefab] = data
    local att_string = STRINGS.MOD_MODIFIER.ATTRIBUTES[string.upper(attribute)]
    string_to_item[att_string] = prefab
    local dropdown_data = {}
    dropdown_data.text = att_string
    dropdown_data.xml = "images/mod_modifier_images.xml"
    dropdown_data.tex = attribute..".tex"
    table.insert(dropdown_attributes_data, dropdown_data)
end

--Manually insert random mod recipe
ingredients["randommod"] = {
    Ingredient("rocks", 		math.floor(5 * TUNING.MOD_MODIFIER.ITEM_QUANTITY_CONFIG)),
    Ingredient("goldnugget", 	math.floor(3 * TUNING.MOD_MODIFIER.ITEM_QUANTITY_CONFIG)),
    Ingredient("nightmarefuel",	math.floor(5 * TUNING.MOD_MODIFIER.ITEM_QUANTITY_CONFIG)),
}

if not TUNING.MOD_MODIFIER.REALISTIC then
    string_to_item[STRINGS.MOD_MODIFIER.RECIPES.RANDOM_MOD] = "randommod"
    local dropdown_data_randommod = {
        text = STRINGS.MOD_MODIFIER.RECIPES.RANDOM_MOD,
        xml = "images/avatars.xml",
        tex = "avatar_random.tex",
    }
    table.insert(dropdown_attributes_data, dropdown_data_randommod)
end

--Manually insert realistic random mod recipe
ingredients["randommodrealistic"] = {
    Ingredient("rocks", 		math.floor(5 * TUNING.MOD_MODIFIER.ITEM_QUANTITY_CONFIG)),
    Ingredient("goldnugget", 	math.floor(3 * TUNING.MOD_MODIFIER.ITEM_QUANTITY_CONFIG)),
    Ingredient("nightmarefuel",	math.floor(5 * TUNING.MOD_MODIFIER.ITEM_QUANTITY_CONFIG)),
}
string_to_item[STRINGS.MOD_MODIFIER.RECIPES.RANDOM_MOD_REALISTIC] = "randommodrealistic"
local dropdown_data_randommodrealistic = {
    text = STRINGS.MOD_MODIFIER.RECIPES.RANDOM_MOD_REALISTIC,
    xml = "images/avatars.xml",
    tex = "avatar_random.tex",
}
table.insert(dropdown_attributes_data,dropdown_data_randommodrealistic)


local ingredients_bar = {
    Ingredient("recycled_7", 1),
    Ingredient("recycled_8", 1),
    Ingredient("recycled_9", 1),
}

local ingredients_slot = {
    Ingredient("hammer", TUNING.MOD_MODIFIER.HAMMER_PRICE ),
    Ingredient("adamantit_ore", 1 ),
    Ingredient("chlorophyte_ore", 1 ),
    Ingredient("luminite_ore", 1 ),
}


local function CreateIngredient(self, name, ingredient, pos)
    if self[name] ~= nil then
        if self[name].sub_ingredients ~= nil then
            self[name].sub_ingredients:Kill()
            self[name].sub_ingredients = nil
        end
        if self[name].background ~= nil then
            self[name].background:Kill()
            self[name].background = nil
        end
        self[name]:Kill()
        self[name] = nil
    end
    if ingredient == nil then
        self[name] = self.main:AddChild(IngredientUI(nil, nil, nil, nil, true))
        self[name]:SetPosition(unpack(pos))
        self[name]:SetScale(0.8)
        return
    end
    local owner = self.owner
    local builder = owner.replica.builder
    local inventory = owner.replica.inventory
    --devprint("CreateIngredient", name, ingredient, pos)
    --devdumptable(ingredient)
    local has, num_found = inventory:Has(ingredient.type, math.max(1, RoundBiasedUp(ingredient.amount * builder:IngredientMod())), true)
    local ingredient_recipe_data = owner.HUD.controls.craftingmenu:GetRecipeState(ingredient.type) or nil
    --devprint("CreateIngredient", name, ingredient.type, ingredient.amount, has, num_found, ingredient_recipe_data)
    self[name] = self.main:AddChild(IngredientUI(ingredient:GetAtlas(), ingredient:GetImage(), ingredient.amount, num_found, has, STRINGS.NAMES[string.upper(ingredient.type)], owner, ingredient.type, 1, ingredient_recipe_data))
    if ingredient.type == "hammer" then
        self[name].quant:SetString(tostring(TUNING.MOD_MODIFIER.HAMMER_PRICE*100).."%")
    end

    if self[name].ongainfocus ~= nil then
        local old_ongainfocus = self[name].ongainfocus
        self[name].ongainfocus = function()
            old_ongainfocus(self[name])
            self[name].sub_ingredients:SetPosition(pos[1], pos[2] - 75)
            self[name].sub_ingredients:MoveToFront()
        end
    end

    --[[if self[name].onclick ~= nil then
        local old_onclick = self[name].onclick
        self[name].onclick = function()
            old_onclick(self)
            if self[name].sub_ingredients ~= nil then
                self[name].sub_ingredients:Kill()
                self[name].sub_ingredients = nil
            end
            if self[name].background ~= nil then
                self[name].background:Kill()
                self[name].background = nil
            end
        end
    end]]
    if GetGameModeProperty("icons_use_cc") then
        self[name].ing:SetEffect("shaders/ui_cc.ksh")
    end
    self[name]:SetPosition(unpack(pos))
    self[name]:SetScale(0.8)
end

local dropdown_slot_data = {}

local max_amount_modifiers = TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS
for i = 1, max_amount_modifiers do
    local dropdown_data = {}
    dropdown_data.text = tostring(i)
    dropdown_data.xml = "images/mod_modifier_images.xml"
    dropdown_data.tex = "slot_"..max_amount_modifiers.."_"..i..".tex"
    table.insert(dropdown_slot_data, dropdown_data)
end

local dropdown_bar_data = {
    {text = STRINGS.MOD_MODIFIER.WIDGET.NONE, xml = "images/global_redux.xml", tex = "close.tex",},
    {text = STRINGS.NAMES.RECYCLED_7, xml = "images/mod_modifier_images.xml", tex = "recycled_7.tex",},
    {text = STRINGS.NAMES.RECYCLED_8, xml = "images/mod_modifier_images.xml", tex = "recycled_8.tex",},
    {text = STRINGS.NAMES.RECYCLED_9, xml = "images/mod_modifier_images.xml", tex = "recycled_9.tex",},
}

local stringbar = {
    [STRINGS.NAMES.RECYCLED_7] = 1,
    [STRINGS.NAMES.RECYCLED_8] = 2,
    [STRINGS.NAMES.RECYCLED_9] = 3,
}


local AnvilForging = Class(Widget,function(self, owner, anvil)
    Widget._ctor(self, "anvil_forging")

    self.owner = owner
    self.curr_attribute = nil
    self.curr_slot = nil
    self.curr_bar = nil

    self.anvil = anvil

    self.bg = self:AddChild(Image("images/scoreboard.xml", "scoreboard_frame.tex"))
    self.bg:SetSize(720, 560) -- Original size before config: 480, 460

    self.main = self:AddChild(Image(DEBUG_IMAGE(false)))
    --self.main:SetTint(1, 1, 1, .1)
    self.main:SetSize(540-80, 460-100)

    local mainw, mainh = self.main:GetSize()

    self:SetPosition(0, 460/2 - 75)

    self.header = self.main:AddChild(Image(DEBUG_IMAGE(false)))
    self.header:SetTint(1, 1, 1, .1)
    self.header:SetSize(mainw, 60)
    self.header:SetPosition(0, 460/2 - 75)

    self.title = self.main:AddChild(Text(TITLEFONT, 50, STRINGS.MOD_MODIFIER.WIDGET.ANVIL, {unpack(GOLD)}))
    self.title:SetPosition(0, 200)

    local x_pos_ingredients = -45
    local button_positions = {
        {x_pos_ingredients, 125},
        {x_pos_ingredients, 50},
        {x_pos_ingredients, -25},

        {x_pos_ingredients + 60, 125},
        {x_pos_ingredients+  120, 125},
    }

    CreateIngredient(self, "ing_attribute", nil, button_positions[1])
    CreateIngredient(self, "ing_attribute2", nil, button_positions[4])
    CreateIngredient(self, "ing_attribute3", nil, button_positions[5])
    self.ing_attribute2:Hide()
    self.ing_attribute3:Hide()

    CreateIngredient(self, "ing_slot", nil, button_positions[2])
    CreateIngredient(self, "ing_bar", nil, button_positions[3])

    local function CheckForRandomMod()
        if self.curr_att_string and self.curr_att_string:find("randommod") then
            CreateIngredient(self, "ing_attribute", ingredients["randommodrealistic"][1], button_positions[1])
            CreateIngredient(self, "ing_attribute2", ingredients["randommodrealistic"][2], button_positions[4])
            CreateIngredient(self, "ing_attribute3", ingredients["randommodrealistic"][3], button_positions[5])
            self.ing_attribute2:Show()
            self.ing_attribute3:Show()
        else
            CreateIngredient(self, "ing_attribute", self.curr_attribute, button_positions[1])
            self.ing_attribute2:Hide()
            self.ing_attribute3:Hide()
        end
    end

    local function event_UpdateRecipes()
        CheckForRandomMod()
        CreateIngredient(self, "ing_slot", self.curr_slot, button_positions[2])
        CreateIngredient(self, "ing_bar", self.curr_bar, button_positions[3])

        self:UpdateCurrRecipe()
    end

    local function OnSelectedAttribute(text)
        devprint("OnSelectedAttribute", text, string_to_item[text])
        self.owner.attribute_dropdown = text
        self.curr_att_string = string_to_item[text] or "boneshard"
        self.curr_attribute = ingredients[self.curr_att_string]
        CheckForRandomMod()
        self:UpdateCurrRecipe()
    end

    local function OnSelectedSlot(text)
        devprint("OnSelectedSlot", text, ingredients_slot[tonumber(text)])
        self.owner.slot_dropdown = text
        self.curr_slot_num = text and tonumber(text) or 1
        self.curr_slot = ingredients_slot[self.curr_slot_num]
        CreateIngredient(self, "ing_slot", self.curr_slot, button_positions[2])
        self:UpdateCurrRecipe()
    end

    local function OnSelectedBar(text)
        devprint("OnSelectedBar", text, stringbar[text])
        self.owner.bar_dropdown = text
        self.curr_bar_num = text and stringbar[text] or 0
        self.curr_bar = ingredients_bar[self.curr_bar_num]
        CreateIngredient(self, "ing_bar", self.curr_bar, button_positions[3])
        self:UpdateCurrRecipe()
    end

    local dropdown_sizes = {
        230,
        50,
    }

    local distance_to_dropdown = 35
    local x_pos = -195
    self.attribute_dropdown = self.main:AddChild(DropDown(dropdown_sizes[1],dropdown_sizes[2],STRINGS.MOD_MODIFIER.WIDGET.CHOOSE_ATT, dropdown_attributes_data, nil, OnSelectedAttribute))
    self.attribute_dropdown:SetPosition(x_pos, button_positions[1][2])
    self.attribute_dropdown_text = self.attribute_dropdown:AddChild(Text(UIFONT,26,STRINGS.MOD_MODIFIER.WIDGET.ATTRIBUTE, GOLD))
    self.attribute_dropdown_text:SetPosition(x_pos - 15, button_positions[1][2] + distance_to_dropdown)

    self.slot_dropdown = self.main:AddChild(DropDown(dropdown_sizes[1],dropdown_sizes[2],STRINGS.MOD_MODIFIER.WIDGET.CHOOSE_SLOT, dropdown_slot_data, nil, OnSelectedSlot))
    self.slot_dropdown:SetPosition(x_pos, button_positions[2][2])
    self.slot_dropdown_text = self.slot_dropdown:AddChild(Text(UIFONT,26,STRINGS.MOD_MODIFIER.WIDGET.SLOTS, GOLD))
    self.slot_dropdown_text:SetPosition(x_pos - 15, button_positions[2][2] + distance_to_dropdown)

    self.bar_dropdown = self.main:AddChild(DropDown(dropdown_sizes[1],dropdown_sizes[2],STRINGS.MOD_MODIFIER.WIDGET.CHOOSE_BAR, dropdown_bar_data, nil, OnSelectedBar))
    self.bar_dropdown:SetPosition(x_pos, button_positions[3][2])
    self.bar_dropdown_text = self.bar_dropdown:AddChild(Text(UIFONT,26,STRINGS.MOD_MODIFIER.WIDGET.BAR, GOLD))
    self.bar_dropdown_text:SetPosition(x_pos - 15, button_positions[3][2] + distance_to_dropdown)

    self.forge_button = self.main:AddChild(ImageButton("images/global_redux.xml", "button_carny_long_normal.tex", "button_carny_long_hover.tex", "button_carny_long_disabled.tex", "button_carny_long_down.tex", nil, {0.6,0.9}))
    self.forge_button:SetPosition(150, -170, 0)
    --self.forge_button:SetScale(0.7)
    self.forge_button:SetTextSize(30)
    self.forge_button.text:SetAutoSizingString(STRINGS.MOD_MODIFIER.NAMES.RECIPEACTION_FORGE,170)
    self.forge_button.text:Show()
    self.forge_button:SetOnClick(function()
        if self.curr_recipe then
            DoRecipeClick(self.owner, self.curr_recipe)
            SendModRPCToServer(MOD_RPC["ModModifier"]["CloseAnvil"], self.anvil)
        end
    end)

    self.modifier_chances = self.main:AddChild(ModifierChances(self.owner))
    self.modifier_chances:SetPosition(-160,-105)
    self.modifier_chances:SetScale(0.66,0.66)

    self.chosen_attribute = self.main:AddChild(Text(UIFONT,27,string.format(STRINGS.MOD_MODIFIER.WIDGET.EXPECTED_ATT, "?"),{unpack(GOLD)}))
    self.chosen_attribute:SetPosition(150,20)
    self.description = self.main:AddChild(Text(UIFONT,27,string.format(STRINGS.MOD_MODIFIER.WIDGET.DESCRIPTION, "?"),{unpack(GOLD)}))
    self.description:SetPosition(150,-70)

    self.backpack_button = self:AddChild(ImageButton("images/global_redux.xml", "button_carny_square_normal.tex", "button_carny_square_hover.tex", "button_carny_square_disabled.tex", "button_carny_square_down.tex"))
    self.backpack_button_img = self.backpack_button:AddChild(Image(GetInventoryItemAtlas("backpack.tex"),"backpack.tex"))
    self.backpack_button:SetOnClick(function()
        local inst = self.anvil
        if not inst then
            return
        end
        --devprint("backpack_button", not inst.replica.container:IsBusy())
        if inst.components.container ~= nil then
            local backpack = GetClosestInstWithTag("backpack",inst,3)
            if backpack and backpack.components.equippable.isequipped == false then
                if backpack.components.container:IsEmpty() then
                    inst.components.container:GiveItem(backpack)
                else
                    self.owner.components.talker:Say(STRINGS.MOD_MODIFIER.ANVIL.BACKPACK_NOT_EMPTY)
                end
            end
        elseif inst.replica.container ~= nil and not inst.replica.container:IsBusy() then
            SendModRPCToServer(MOD_RPC["ModModifier"]["PlaceBackPackInAnvil"], inst)
        end
    end)
    self.backpack_button:SetScale(0.35)
    self.backpack_button:SetPosition(150,155)
    self.backpack_button:SetHoverText(STRINGS.MOD_MODIFIER.WIDGET.BACKPACK)
    if self.anvil and not self.anvil.replica.container:IsEmpty() then
        self.backpack_button:Disable()
    end

    self.inst:ListenForEvent("onactivateskill_client", event_UpdateRecipes, self.owner)
    self.inst:ListenForEvent("itemget", event_UpdateRecipes, self.owner)
    self.inst:ListenForEvent("itemlose", event_UpdateRecipes, self.owner)
    self.inst:ListenForEvent("newactiveitem", event_UpdateRecipes, self.owner)
    self.inst:ListenForEvent("stacksizechange", event_UpdateRecipes, self.owner)
    self.inst:ListenForEvent("refreshcrafting", event_UpdateRecipes, self.owner)
    self.inst:ListenForEvent("refreshinventory", event_UpdateRecipes, self.owner)

    self.cancel_button = self.main:AddChild(ImageButton("images/global_redux.xml", "close.tex"))
    self.cancel_button:SetPosition(295, 205, 0)
    self.cancel_button:SetScale(1)
    self.cancel_button:SetOnClick(function()
        SendModRPCToServer(MOD_RPC["ModModifier"]["CloseAnvil"], self.anvil)
    end)
    self.cancel_button:SetImageNormalColour(UICOLOURS.RED)

end)

local function SetExpectedAttribute(self, att, isRandomMod, slot)
    devprint("SetExpectedAttribute", self, att, isRandomMod, slot)
    local item = self.anvil.replica.container:GetItemInSlot(1)
    if item and item.replica.mod_modifier then
        item.replica.mod_modifier:UpdateAttributeCache()
    end
    if TUNING.MOD_MODIFIER.REALISTIC == 0 and not isRandomMod then
        if item and item.replica.mod_modifier then
            local possible_attributes = equipment_modifiers[item.replica.mod_modifier._realistic_attributes:value()]
            if possible_attributes then
                local att_num = attribute_to_num[TUNING.MOD_MODIFIER.ANVILITEMLIST[att][1]]
                if not table.contains(possible_attributes, att_num) then
                    self.chosen_attribute:SetSize(27)
                    self.chosen_attribute:SetAutoSizingString(string.format(STRINGS.MOD_MODIFIER.WIDGET.EXPECTED_ATT, STRINGS.MOD_MODIFIER.WIDGET.NOT_REALISTIC), 320)
                    return
                end
            end
        end
    end
    if TUNING.MOD_MODIFIER.NO_SAME_MODS and not isRandomMod then
        if item and item.replica.mod_modifier then
            if item.replica.mod_modifier:HasSameAttribute(TUNING.MOD_MODIFIER.ANVILITEMLIST[att][1], slot) then
                self.chosen_attribute:SetSize(27)
                self.chosen_attribute:SetMultilineTruncatedString(string.format(STRINGS.MOD_MODIFIER.WIDGET.EXPECTED_ATT, STRINGS.MOD_MODIFIER.WIDGET.SAME_MOD), 2, 320, nil, nil, true)
                return
            end
        end
    end
    if isRandomMod then
        if att:find("randommodrealistic") then
            --devprint("randommodrealistic")
            local attributes = ""
            if item and item.replica.mod_modifier then
                local possible_attributes = equipment_modifiers[item.replica.mod_modifier._realistic_attributes:value()]
                if possible_attributes then
                    --devdumptable(possible_attributes)
                    local first = true
                    for _, attribute_num in ipairs(possible_attributes) do
                        local attribute = attributes_name[attribute_num]
                        --devprint("attribute", attribute, item.replica.mod_modifier:HasSameAttribute(attribute, slot))
                        if not item.replica.mod_modifier:HasSameAttribute(attribute, slot) then
                            if first then
                                first = false
                                attributes = attributes..STRINGS.MOD_MODIFIER.ATTRIBUTES[string.upper(attribute)]
                            else
                                attributes = attributes..", "..STRINGS.MOD_MODIFIER.ATTRIBUTES[string.upper(attribute)]
                            end
                        end
                    end
                    self.chosen_attribute:SetSize(27)
                    self.chosen_attribute:SetMultilineTruncatedString(string.format(STRINGS.MOD_MODIFIER.WIDGET.EXPECTED_ATT, attributes), 3, 320, nil, nil, true)
                    return
                end
            end
        end
        --devprint("no possible attributes found")
        self.chosen_attribute:SetSize(27)
        self.chosen_attribute:SetAutoSizingString(string.format(STRINGS.MOD_MODIFIER.WIDGET.EXPECTED_ATT, "?"), 320)
    else
        local attribute = STRINGS.MOD_MODIFIER.ATTRIBUTES[string.upper(TUNING.MOD_MODIFIER.ANVILITEMLIST[att][1])]
        self.chosen_attribute:SetSize(27)
        self.chosen_attribute:SetAutoSizingString(string.format(STRINGS.MOD_MODIFIER.WIDGET.EXPECTED_ATT, attribute), 320)
    end

end

local function SetDescription(self, att, isRandomMod)
    if isRandomMod then
        self.description:SetSize(27)
        self.description:SetAutoSizingString(string.format(STRINGS.MOD_MODIFIER.WIDGET.DESCRIPTION, "?"), 300)
    else
        local description_str = STRINGS.MOD_MODIFIER.RECIPES[string.upper(TUNING.MOD_MODIFIER.ANVILITEMLIST[att][1])]
        --SetMultilineTruncatedString(str, maxlines, maxwidth, maxcharsperline, ellipses, shrink_to_fit, min_shrink_font_size, linebreak_string)
        self.description:SetSize(27)
        self.description:SetMultilineTruncatedString(string.format(STRINGS.MOD_MODIFIER.WIDGET.DESCRIPTION,description_str), 4, 320, nil, nil, true)
    end
end

function AnvilForging:UpdateCurrRecipe()
    local att = self.curr_att_string
    local slot = self.curr_slot_num or 1
    local bar = self.curr_bar_num and self.curr_bar_num > 0 and self.curr_bar_num + 6 or nil
    if att and slot and self.anvil and self.anvil:IsValid() then
        self.curr_recipe = AllRecipes[att.."@"..slot..(bar and "@"..bar or "")]
        local isRandomMod = att:find("randommod")
        SetExpectedAttribute(self, att, isRandomMod, slot)
        SetDescription(self, att, isRandomMod)
        local has_item = self.anvil and not self.anvil.replica.container:IsEmpty()
        self.modifier_chances.recipe = self.curr_recipe
        self.modifier_chances:ShowChances(att, slot, bar)
        self.modifier_chances:Show()
        if self.curr_recipe and self.owner.replica.builder:HasIngredients(self.curr_recipe) and has_item and self.curr_slot_num then
            self.forge_button:Enable()
        else
            self.forge_button:Disable()
        end
    else
        self.curr_recipe = nil
        self.forge_button:Disable()
        self.modifier_chances:Hide()
    end
end

function AnvilForging:SetPreviousDropdowns()
    self.attribute_dropdown:SetDropDown(self.owner.attribute_dropdown)
    self.slot_dropdown:SetDropDown(self.owner.slot_dropdown)
    self.bar_dropdown:SetDropDown(self.owner.bar_dropdown)
end

return AnvilForging