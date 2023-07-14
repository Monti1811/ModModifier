local assets =
{
    Asset("ANIM", "anim/adamantit.zip"),
    Asset("ANIM", "anim/chlorophyte_ore.zip"),
    Asset("ANIM", "anim/luminite_ore.zip"),
}

local function make_ore(name,anim,repairvalue)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank(anim or name.."_ore")
    inst.AnimState:SetBuild(anim or name.."_ore")
    inst.AnimState:PlayAnimation("idle")

    inst.AnimState:SetScale(0.8, 0.8)

    --inst:AddTag("molebait")
    inst:AddTag(name.."_ore")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("mod_modifier_repairer")
    inst.components.mod_modifier_repairer.repair_percent = 1

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetSinks(false)

    inst:AddComponent("tradable")
    inst.components.tradable.rocktribute = 3
    inst.components.tradable.goldvalue = 3

    inst:AddComponent("bait")

    inst:AddComponent("repairer")
    inst.components.repairer.repairmaterial = MATERIALS.STONE
    inst.components.repairer.healthrepairvalue = TUNING.REPAIR_CUTSTONE_HEALTH * 10 * repairvalue

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_LARGEITEM


    MakeHauntableLaunch(inst)

    return inst
end

local function adamantit_ore()
    local inst = make_ore("adamantit","adamantit",1)
    return inst
end

local function chlorophyte_ore()
    local inst = make_ore("chlorophyte",nil,10)
    return inst
end

local function luminite_ore()
    local inst = make_ore("luminite",nil,10)
    return inst
end

-------------------------------------------------------------------------------------------------------------

local assets2 = {
    
    Asset("ANIM", "anim/recycled.zip"),
}

local function recycled_fn(num,bank)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank(bank)
    inst.AnimState:SetBuild("recycled")
    inst.AnimState:PlayAnimation("idle")

    --inst.AnimState:SetScale(0.8, 0.8)

    inst:AddTag("recycled")
    inst:AddTag("recycled_"..num)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetSinks(false)


    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_LARGEITEM


    MakeHauntableLaunch(inst)

    return inst
end

local function recycled_fn_7()
    local inst = recycled_fn(7,"gold")
    return inst
end

local function recycled_fn_8()
    local inst = recycled_fn(8,"rainbow")
    return inst
end

local function recycled_fn_9()
    local inst = recycled_fn(9,"glitch")
    return inst
end


return  Prefab("adamantit_ore", adamantit_ore, assets),
        Prefab("chlorophyte_ore", chlorophyte_ore, assets),
        Prefab("luminite_ore", luminite_ore, assets),
        Prefab("recycled_7", recycled_fn_7, assets2),
        Prefab("recycled_8", recycled_fn_8, assets2),
        Prefab("recycled_9", recycled_fn_9, assets2)