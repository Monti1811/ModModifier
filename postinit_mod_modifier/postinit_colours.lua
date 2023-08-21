local COLOURS_CONFIG = GetModConfigData("COLOURS")
local unpack = GLOBAL.unpack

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
