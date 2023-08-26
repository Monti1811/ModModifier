------------------------------------------Add repair materials------------------------------

local repairitem = TUNING.MOD_MODIFIER.REPAIR == 0 and "flint" or TUNING.MOD_MODIFIER.REPAIR == 1 and "goldnugget" or nil
if repairitem then
    AddPrefabPostInit(repairitem, function(inst)
        if not GLOBAL.TheWorld.ismastersim then
            return inst
        end
        inst:AddComponent("mod_modifier_repairer")
    end)
end