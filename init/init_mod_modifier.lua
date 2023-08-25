---------------------------------------Component ModModifier-------------------------------------------

--We add a replica of the component to get access to the modifiers on the client, so that the colours are
--properly displayed and that the name can be known.

AddReplicableComponent("mod_modifier")


--By adding a AddPrefabPostInitAny, we look for each item that is modifiable and add the component to modify them.
--The modifier is added after 0.1s, as the game takes some time to finish loading, otherwise there will be crashes.

local possible_magic_items = require("modifier_util/modifier_magic_prefabs")

local function AddModifier(inst)

    --Reticule needs to be added at start of game, I tried to find a way to add it dynamically but I always
    --got crashes related to desync of client and server
    --I created a list of all prefabs that can have the magic modifier, unfortunately it needs to be fixed as I don't
    --know of a way to to that dynamically.
    if GLOBAL.TUNING.MOD_MODIFIER.RETICULE and possible_magic_items[inst.prefab] then
        if inst.components.mod_modifier_aoetargeting == nil then
            inst:AddComponent("mod_modifier_aoetargeting")
        end
        inst.components.mod_modifier_aoetargeting.range = 15
        inst.components.mod_modifier_aoetargeting.reticule.reticuleprefab = "reticuleaoe"
        --inst.components.mod_modifier_aoetargeting.reticule.pingprefab = "reticuleaoeping"
        --inst.components.mod_modifier_aoetargeting.reticule.targetfn = ReticuleTargetFn
        inst.components.mod_modifier_aoetargeting.reticule.validcolour = { 0, 1, .5, 1 }
        inst.components.mod_modifier_aoetargeting.reticule.invalidcolour = { 0, .4, 0, 1 }
        inst.components.mod_modifier_aoetargeting.reticule.ease = true
        inst.components.mod_modifier_aoetargeting.reticule.mouseenabled = true
        inst.components.mod_modifier_aoetargeting.reticule.scale = 1
        inst.components.mod_modifier_aoetargeting:SetEnabled(false)
    end


    if not GLOBAL.TheWorld.ismastersim then
        return inst
    end

    if IsModifiable(inst) ~= true then
        return
    end

    if inst.components.mod_modifier == nil then
        inst:AddComponent("mod_modifier")
    end

    inst.mod_modifier_equipfn = {}
    inst.mod_modifier_unequipfn = {}
    inst.mod_modifier_active = {}

    inst:DoTaskInTime(0.1, function(inst)
        if inst.components.mod_modifier.already_tried_to_add_mod ~= true then
            if inst.components.mod_modifier.hasmods[1] ~= true and math.random() <= TUNING.MOD_MODIFIER.CHANCE_MODIFIER then
                inst.components.mod_modifier:AddModifier(1)
                if TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS > 1 and inst.components.mod_modifier.hasmods[2] ~= true and math.random() <= TUNING.MOD_MODIFIER.CHANCE_MODIFIER2 then
                    inst.components.mod_modifier:AddModifier(2)
                end
            end
            inst.components.mod_modifier.already_tried_to_add_mod = true
        end
    end)

    --Run through all the equip fns when equipping the item
    local old_onequip = inst.components.equippable.onequipfn or function() end
    local function OnEquip(inst,owner,...)
        local ret = old_onequip(inst,owner,...)
        for position,fn in pairs(inst.mod_modifier_equipfn) do
            if not inst.mod_modifier_active[position] then
                fn(inst,owner,...)
                inst.mod_modifier_active[position] = true
            end
        end
        return ret
    end
    inst.components.equippable:SetOnEquip(OnEquip)

    --Run through all the unequip fns when equipping the item
    local old_onunequip = inst.components.equippable.onunequipfn or function() end
    local function OnUnEquip(inst,owner,...)
        local ret = old_onunequip(inst,owner,...)
        for position,fn in pairs(inst.mod_modifier_unequipfn) do
            if inst.mod_modifier_active[position] then
                fn(inst,owner,...)
                inst.mod_modifier_active[position] = nil
            end
        end
        return ret
    end
    inst.components.equippable:SetOnUnequip(OnUnEquip)

end

AddPrefabPostInitAny(AddModifier)
