local MOD_MODIFIER = GLOBAL.TUNING.MOD_MODIFIER
local EQUIPSLOTS = GLOBAL.EQUIPSLOTS

----------------------------------Compability with Quest System Mod--------------------------------------

if (GLOBAL.KnownModIndex:IsModEnabledAny("workshop-2597204554") or GLOBAL.KnownModIndex:IsModEnabledAny("workshop-2712827532") or GLOBAL.KnownModIndex:IsModEnabledAny("Quest_System")) and GetModConfigData("QUEST_SYSTEM") == true then
    modimport("quests_mod_modifier.lua")
end

----------------------------------Compability with Extra Equip Slots (Doom)--------------------------------------

if GLOBAL.KnownModIndex:IsModEnabledAny("workshop-3026138806") then
    MOD_MODIFIER.BODY_SLOTS[EQUIPSLOTS.DOOM_ARMOR] = true
end

----------------------------------Extra Equip Slots+1/2/3 (Tell me what you want)"--------------------------------------

local name = "workshop-2950481491"
if GLOBAL.KnownModIndex:IsModEnabledAny(name) then

    local EQUIPSLOTS_MAP = {
        HEAVY    = GLOBAL.GetModConfigData("slot_heavy"   , name) or EQUIPSLOTS.BODY,
        BACKPACK = GLOBAL.GetModConfigData("slot_backpack", name) or EQUIPSLOTS.BODY,
        BAND     = GLOBAL.GetModConfigData("slot_band"    , name) or EQUIPSLOTS.BODY,
        LIFEVEST = GLOBAL.GetModConfigData("slot_lifevest", name) or EQUIPSLOTS.BODY,
        ARMOR    = GLOBAL.GetModConfigData("slot_armor"   , name) or EQUIPSLOTS.BODY,
        CLOTHING = GLOBAL.GetModConfigData("slot_clothing", name) or EQUIPSLOTS.BODY,
        AMULET   = GLOBAL.GetModConfigData("slot_amulet"  , name) or EQUIPSLOTS.BODY,
    }

    local function invert(t)
        local result = {}
        for k, v in pairs(t) do
            local values = result[v]
            if values == nil then
                values = {}
                result[v] = values
            end
            table.insert(values, k)
        end
        return result
    end

    local EQUIPSLOTS_MAP_INVERSE = invert(EQUIPSLOTS_MAP)
    local EXTRA_EQUIPSLOTS = table.getkeys(EQUIPSLOTS_MAP_INVERSE)
    table.removearrayvalue(EXTRA_EQUIPSLOTS, EQUIPSLOTS.BODY)
    table.sort(EXTRA_EQUIPSLOTS)
    local eslot_armor = EQUIPSLOTS_MAP.ARMOR ~= EQUIPSLOTS.BODY and EQUIPSLOTS_MAP.ARMOR or ""
    local eslot_clothing = EQUIPSLOTS_MAP.CLOTHING ~= EQUIPSLOTS.BODY and EQUIPSLOTS_MAP.CLOTHING or ""

    -- Add armor to body slots
    if EQUIPSLOTS_MAP_INVERSE[eslot_armor] ~= nil and #EQUIPSLOTS_MAP_INVERSE[eslot_armor] > 0 then
        MOD_MODIFIER.BODY_SLOTS[eslot_armor] = true
    end
    -- Add clothing to body slots
    if EQUIPSLOTS_MAP_INVERSE[eslot_clothing] ~= nil and #EQUIPSLOTS_MAP_INVERSE[eslot_clothing] > 0 then
        MOD_MODIFIER.BODY_SLOTS[eslot_clothing] = true
    end

end
