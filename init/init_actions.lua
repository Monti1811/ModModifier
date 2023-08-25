----------------------------Actions---------------------------------------------------

local MODIFIER_REPAIR = GLOBAL.Action({ mount_valid=false, encumbered_valid=false })
MODIFIER_REPAIR.id = "MODIFIER_REPAIR"
MODIFIER_REPAIR.fn =  function(act)
    if act.target.components.mod_modifier then
        act.target.components.mod_modifier:Repair(act.invobject)
        act.doer:PushEvent("modifier_repair",{item = act.target,repairitem = act.invobject})
        return true
    end
    return false
end

MODIFIER_REPAIR.str = "Repair"
MODIFIER_REPAIR.priority = 10

AddAction(MODIFIER_REPAIR)


local FORGE_BACKPACK = GLOBAL.Action({ mount_valid=false, encumbered_valid=false })
FORGE_BACKPACK.id = "FORGE_BACKPACK"
FORGE_BACKPACK.fn =  function(act)
    --devprint("FORGE_BACKPACK", act.target)
    if act.target and act.target:HasTag("anvil") then
        local backpack = GLOBAL.GetClosestInstWithTag("backpack",act.target,3)
        if backpack and backpack.components.equippable.isequipped == false then
            if backpack.components.container:IsEmpty() then
                act.target.components.container:GiveItem(backpack)
            else
                act.doer.components.talker:Say(STRINGS.MOD_MODIFIER.ANVIL.BACKPACK_NOT_EMPTY)
            end
        end
    end
end

FORGE_BACKPACK.str = "Forge Backpack"

AddAction(FORGE_BACKPACK)

local CONTROLLER_REFORGE = GetModConfigData("CONTROLLER_REFORGE")
local CONTROLLER_ACTIVATE = GetModConfigData("ACTIVATE")
if CONTROLLER_ACTIVATE == true then
    GLOBAL.TheInput:AddControlHandler(CONTROLLER_REFORGE, function()
        local doer = GLOBAL.ThePlayer
        local pos = doer:GetPosition()
        local anvils = TheSim:FindEntities(pos.x, pos.y, pos.z, 4, {"anvil"}, nil, nil)
        local inst = anvils[1]
        if doer and inst then
            if inst.components.container ~= nil then
                GLOBAL.BufferedAction(doer, inst, GLOBAL.ACTIONS.FORGE_BACKPACK):Do()
            elseif inst.replica.container ~= nil and not inst.replica.container:IsBusy() then
                GLOBAL.SendRPCToServer(GLOBAL.RPC.DoWidgetButtonAction, GLOBAL.ACTIONS.FORGE_BACKPACK.code, inst, GLOBAL.ACTIONS.FORGE_BACKPACK.mod_name)
            end
        end
    end)
end

local MODIFIER_RECYCLE = GLOBAL.Action({ mount_valid=false, encumbered_valid=false })
MODIFIER_RECYCLE.id = "MODIFIER_RECYCLE"
MODIFIER_RECYCLE.fn =  function(act)
    local target = act.invobject or (act.target and act.target.components.container and act.target.components.container:GetItemInSlot(1))
    if target then
        for i = 9,7,-1 do --go backwards from glitch to best so that you get the better recycled stuff
            if target:HasTag("mod_modified_"..i) then
                local recycled = GLOBAL.SpawnPrefab("recycled_"..i)
                if recycled then
                    act.doer.components.inventory:GiveItem(recycled)
                    target:DoTaskInTime(0,target.Remove)
                    return true
                end
            end
        end
    end
    return false
end

MODIFIER_RECYCLE.str = "Recycle"
MODIFIER_RECYCLE.priority = 10

AddAction(MODIFIER_RECYCLE)

local REFINE_WEAPON = GLOBAL.Action({ mount_valid=true, rmb=true })
REFINE_WEAPON.id = "REFINE_WEAPON_MOD_MODIFIER"
REFINE_WEAPON.priority = 5
REFINE_WEAPON.str = "Refine"
REFINE_WEAPON.fn =  function(act)
    if act.invobject ~= nil then
        if act.target and act.target.components.mod_modifier_leveler then
            act.target.components.mod_modifier_leveler:UseItemToRefine(act.invobject)
            return true
        end
    end
end
REFINE_WEAPON.priority = 15
AddAction(REFINE_WEAPON)


if GLOBAL.TUNING.MOD_MODIFIER.RETICULE then
    --castaoe action changed to run from spellcaster
    local old_CASTAOE = GLOBAL.ACTIONS.CASTAOE.fn
    GLOBAL.ACTIONS.CASTAOE.fn = function(act,...)
        local staff = act.invobject or act.doer.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        local act_pos = act:GetActionPoint()
        if staff ~= nil and staff:HasTag("reticule_targeting") and act.invobject.components.spellcaster and staff.components.spellcaster:CanCast(act.doer, act.target, act_pos) then
            staff.components.spellcaster:CastSpell(nil, act_pos, act.doer)
            return true
        end
        return GLOBAL.unpack{old_CASTAOE(act,...)}
    end

    local function getMagicNum(self)
        for k,v in ipairs(self.attributes) do
            if v:value() == "magic" then 	--magic mod
                return self.numbers[k]:value()
            end
        end
    end

    local cast_strings = {[5] = "HEAL", [7] = "HEATCOLD", [9] = "SNARE+TENTACLE", }

    local old_CASTAOE_strfn = GLOBAL.ACTIONS.CASTAOE.strfn
    GLOBAL.ACTIONS.CASTAOE.strfn = function(act)
        local modifier = act.invobject and act.invobject.replica.mod_modifier and getMagicNum(act.invobject.replica.mod_modifier)
        if modifier and cast_strings[modifier] then
            return cast_strings[modifier]
        else
            return old_CASTAOE_strfn(act)
        end
    end
end


--------------------------------------------Component Actions-------------------------------

if GLOBAL.TUNING.MOD_MODIFIER.FINISHED ~= 0 then
    AddComponentAction("USEITEM", "mod_modifier_repairer", function(inst, doer, target, actions, right)
        if right then
            if target:HasTag("mod_modified_repairable") then
                table.insert(actions, GLOBAL.ACTIONS.MODIFIER_REPAIR)
            end
        end
    end)
end

AddStategraphActionHandler("wilson", GLOBAL.ActionHandler(GLOBAL.ACTIONS.MODIFIER_REPAIR, "dolongaction"))
AddStategraphActionHandler("wilson_client", GLOBAL.ActionHandler(GLOBAL.ACTIONS.MODIFIER_REPAIR, "dolongaction"))

AddComponentAction("USEITEM", "mod_modifier", function(inst, doer, target, actions, right)
    if right then
        if inst:HasTag("mod_modified_7") or inst:HasTag("mod_modified_8") or inst:HasTag("mod_modified_9") then
            if target:HasTag("anvil") then
                table.insert(actions, GLOBAL.ACTIONS.MODIFIER_RECYCLE)
            end
        end
    end
end)

AddComponentAction("SCENE", "lootdropper", function(inst, doer, actions, right)
    if right and inst:HasTag("anvil") then
        if inst:HasTag("recyclable_item") then
            table.insert(actions, GLOBAL.ACTIONS.MODIFIER_RECYCLE)
        end
    end
end)

AddStategraphActionHandler("wilson", GLOBAL.ActionHandler(GLOBAL.ACTIONS.MODIFIER_RECYCLE, "dolongestaction"))
AddStategraphActionHandler("wilson_client", GLOBAL.ActionHandler(GLOBAL.ACTIONS.MODIFIER_RECYCLE, "dolongestaction"))

if GLOBAL.TUNING.MOD_MODIFIER.RETICULE then
    --So that items with the magic attribute can use the castaoe action
    AddComponentAction("POINT", "mod_modifier", function(inst, doer, pos, actions, right)
        if inst:HasTag("reticule_targeting") then
            if right and
                    (   inst.components.mod_modifier_aoetargeting == nil or inst.components.mod_modifier_aoetargeting:IsEnabled()
                    ) and
                    (   inst.components.mod_modifier_aoetargeting ~= nil and inst.components.mod_modifier_aoetargeting.alwaysvalid or
                            (GLOBAL.TheWorld.Map:IsAboveGroundAtPoint(pos:Get()) and not GLOBAL.TheWorld.Map:IsGroundTargetBlocked(pos))
                    ) then
                GLOBAL.RemoveByValue(actions, GLOBAL.ACTIONS.CASTSPELL) -- remove the normal castspell action
                table.insert(actions, GLOBAL.ACTIONS.CASTAOE)
            end
        end
    end)
end

--Remove prototyper action appearing
AddComponentAction("SCENE", "prototyper", function(inst, doer, actions, right)
    if not right and inst.prefab == "anvil" then
        GLOBAL.RemoveByValue(actions, GLOBAL.ACTIONS.OPEN_CRAFTING)
    end
end)

-- Check for compability with repairable items, need to press inspect to level it up
AddComponentAction("USEITEM","inventoryitem",function(inst, doer, target, actions, right)
    if target:HasTag("mod_modifier_leveler") and target:HasTag("refine_with_"..inst.prefab) and not target:HasTag("max_level") then
        if target:HasTag("mod_modified_repairable") then
            if not doer.components.playercontroller.isclientcontrollerattached and
                    (
                            doer.components.playercontroller:IsControlPressed(GLOBAL.CONTROL_FORCE_INSPECT)
                    ) then
                table.insert(actions, REFINE_WEAPON)
            end
        else
            table.insert(actions, REFINE_WEAPON)
        end
    end
end)

AddStategraphActionHandler("wilson", GLOBAL.ActionHandler(REFINE_WEAPON, "doshortaction"))
AddStategraphActionHandler("wilson_client", GLOBAL.ActionHandler(REFINE_WEAPON, "doshortaction"))

-------------------------------------------- Action Strings -----------------------------------

--Add new string to show forge instead of open
local old_RUMMAGE_strfn = GLOBAL.ACTIONS.RUMMAGE.strfn
GLOBAL.ACTIONS.RUMMAGE.strfn = function(act, ...)
    if act.target ~= nil and act.target.prefab == "anvil" then
        return "ANVIL"
    end
    return old_RUMMAGE_strfn(act, ...)
end
