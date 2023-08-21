local TUNING = GLOBAL.TUNING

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