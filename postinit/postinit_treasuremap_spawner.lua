
local treasure_map_droppers = {
    powder_monkey = 0.5,
    prime_mate = 1,
    polly_rogers = 2,
}

for prefab, amount in pairs(treasure_map_droppers) do
    AddPrefabPostInit(prefab, function(inst)
        if not inst.ismastersim then
            return inst
        end
        if inst.components.lootdropper == nil then
            inst:AddComponent("lootdropper")
        end
        inst.components.lootdropper:AddChanceLoot("schatzkarte", GLOBAL.TUNING.MOD_MODIFIER.HUNTS_PROB*amount)
    end)
end

AddPrefabPostInit("mound", function(inst)
    if not inst.ismastersim then
        return inst
    end
    inst:ListenForEvent("workfinished", function()
        if math.random() < GLOBAL.TUNING.MOD_MODIFIER.HUNTS_PROB then
            inst.components.lootdropper:SpawnLootPrefab("schatzkarte")
        end
    end)
end)