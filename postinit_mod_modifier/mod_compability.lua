----------------------------------Compability with Quest System Mod--------------------------------------

if (GLOBAL.KnownModIndex:IsModEnabledAny("workshop-2597204554") or GLOBAL.KnownModIndex:IsModEnabledAny("workshop-2712827532") or GLOBAL.KnownModIndex:IsModEnabledAny("Quest_System")) and GetModConfigData("QUEST_SYSTEM") == true then
    modimport("quests_mod_modifier.lua")
end