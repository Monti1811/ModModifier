AddPrefabPostInitAny(function(inst)
    if inst:HasTag("epic") == false then
        return
    end
    if not GLOBAL.TheWorld.ismastersim then
        return inst
    end
    if inst.components.lootdropper == nil then
        inst:AddComponent("lootdropper")
    end
    inst.components.lootdropper:AddChanceLoot("adamantit_ore",GLOBAL.TUNING.MOD_MODIFIER.ADAMANTIT/4)
end)