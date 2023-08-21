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
