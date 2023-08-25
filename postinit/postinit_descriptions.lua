local RoundBiasedUp = GLOBAL.RoundBiasedUp

-------------------------------------Name Changes---------------------------------------

--Changes the displayed name of the item, depending on the modifier and show the values that
--were modified.

local old = GLOBAL.EntityScript["GetDisplayName"]

local function GiveString(inst,str,with_modifiers)
    local mod_modifier = inst.replica.mod_modifier
    for position,value in ipairs(mod_modifier.values_modified) do
        if value:value() ~= "" then
            local _values
            if with_modifiers then
                _values = value:value() ~= "" and value:value() or nil
                if mod_modifier.attributes[position]:value() == "leveling" then
                    local curr_exp, max_exp = RoundBiasedUp(mod_modifier.mod_modifier_leveler_curr_exp:value(), 2), RoundBiasedUp(mod_modifier.mod_modifier_leveler_max_exp:value(), 2)
                    local curr_lvl, max_lvl = mod_modifier.mod_modifier_leveler_curr_lvl:value(), mod_modifier.mod_modifier_leveler_max_lvl:value()
                    if inst:HasTag("max_level") then
                        _values = string.sub(_values, 1, -4)
                        _values = string.format(_values, curr_lvl, max_lvl, curr_exp)
                    else
                        _values = string.format(_values, curr_lvl, max_lvl, curr_exp, max_exp)
                    end
                end
            end
            local _adj = tostring(mod_modifier.modifiers[position]:value())
            local adj = _adj ~= "Unchanging" and _adj ~= "" and (STRINGS.MOD_MODIFIER.MODIFIERS[_adj] or _adj) or nil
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
