local assets =
{
    Asset("ANIM", "anim/waxwell_shadow_mod.zip"),
    Asset("SOUND", "sound/maxwell.fsb"),
    Asset("ANIM", "anim/swap_nightmaresword_shadow.zip"),
}

local brain = require "brains/modifier_duelistbrain"

local function nodebrisdmg(inst, amount, overtime, cause, ignore_invincible, afflicter, ignore_absorb)
    return afflicter ~= nil and afflicter:HasTag("quakedebris")
end

local function OnAttacked(inst, data)
    if data.attacker ~= nil then
        if data.attacker.components.combat ~= nil then
            inst.components.combat:SuggestTarget(data.attacker)
        end
    end
end

local RETARGET_MUST_TAGS = { "_combat" }
local RETARGET_CANT_TAGS = { "playerghost", "INLIMBO" }
local function retargetfn(inst)
    --Find things attacking leader
    local leader = inst.components.follower:GetLeader()
    return leader ~= nil
        and FindEntity(
            leader,
            TUNING.SHADOWWAXWELL_TARGET_DIST,
            function(guy)
                return guy ~= inst
                    and (guy.components.combat:TargetIs(leader) or
                        guy.components.combat:TargetIs(inst))
                    and inst.components.combat:CanTarget(guy)
            end,
            RETARGET_MUST_TAGS, -- see entityreplica.lua
            RETARGET_CANT_TAGS
        )
        or nil
end

local function keeptargetfn(inst, target)
    --Is your leader nearby and your target not dead? Stay on it.
    --Match KEEP_WORKING_DIST in brain
    return inst.components.follower:IsNearLeader(14)
        and inst.components.combat:CanTarget(target)
        and target.components.minigame_participator == nil
end

local function OnTimerDone(inst,data)
    if data and data.name == "despawn" then
        inst.components.health:Kill()
    end
end

local function ShouldAcceptItem(inst, item)
    return inst.components.eater:CanEat(item)
        and not inst.components.combat:HasTarget()
end

local function OnGetItemFromPlayer(inst, giver, item)
    if inst.components.eater:CanEat(item) then
        inst.components.eater:Eat(item, giver)
    end
end

local function DropAggro(inst)
    local leader = inst.components.follower:GetLeader()
    if leader ~= nil and
        (   (leader.components.health ~= nil and leader.components.health:IsDead()) or
            (leader.sg ~= nil and leader.sg:HasStateTag("hiding")) or
            not inst:IsNear(leader, TUNING.SHADOWWAXWELL_PROTECTOR_TRANSFER_AGGRO_RANGE) or
            not leader.entity:IsVisible() or
            leader:HasTag("playerghost")
        ) then
        --dead, hiding, or too far
        leader = nil
    end
    --nil leader will just drop target
    inst:PushEvent("transfercombattarget", leader)
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst:SetPhysicsRadiusOverride(.5)
    MakeGhostPhysics(inst, 1, 0.5)

    inst.Transform:SetFourFaced(inst)

    inst.AnimState:SetBank("wilson")
    inst.AnimState:SetBuild("wes")
    inst.AnimState:PlayAnimation("idle")
    inst.AnimState:SetMultColour(0.3, 0.3, 0.3, 1)

    inst.AnimState:OverrideSymbol("swap_object", "swap_ruins_bat", "swap_ruins_bat")
    inst.AnimState:Hide("ARM_normal")

    inst.AnimState:OverrideSymbol("swap_hat", "hat_football", "swap_hat")
    inst.AnimState:Hide("HAIR_NOHAT")
    inst.AnimState:Hide("HAIR")


    inst:AddTag("scarytoprey")
    inst:AddTag("shadowminion")
    inst:AddTag("NOBLOCK")
    inst:AddTag("fedbyall")
    inst:AddTag("handfed")

    --inst:SetPrefabNameOverride("shadowwaxwell")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("locomotor")
    inst.components.locomotor.runspeed = TUNING.SHADOWWAXWELL_SPEED
    inst.components.locomotor:SetTriggersCreep(false)
    inst.components.locomotor.pathcaps = { ignorecreep = true }
    inst.components.locomotor:SetSlowMultiplier(.6)

    inst:AddComponent("health")
    inst.components.health:SetMaxHealth(300)
    inst.components.health.nofadeout = true
    inst.components.health.redirect = nodebrisdmg
    inst.components.health:StartRegen(TUNING.SHADOWWAXWELL_HEALTH_REGEN, 5)
    inst.components.health.externalabsorbmodifiers:SetModifier(inst, 0.8,"footballhat")

    inst:AddComponent("eater")

    inst:AddComponent("trader")
    inst.components.trader:SetAcceptTest(ShouldAcceptItem)
    inst.components.trader.onaccept = OnGetItemFromPlayer
    inst.components.trader.deleteitemonaccept = false

    inst:AddComponent("combat")
    inst.components.combat.hiteffectsymbol = "torso"
    inst.components.combat:SetRange(2)
    inst.components.combat:SetDefaultDamage(59.5)
    inst.components.combat:SetAttackPeriod(TUNING.SHADOWWAXWELL_ATTACK_PERIOD)
    inst.components.combat:SetRetargetFunction(2, retargetfn) --Look for leader's target.
    inst.components.combat:SetKeepTargetFunction(keeptargetfn) --Keep attacking while leader is near.

    inst:AddComponent("follower")
    inst.components.follower:KeepLeaderOnAttacked()
    inst.components.follower.keepleaderduringminigame = true

    -- Causes problems with the skinner, removed for now, shouldn't also matter
    --inst:AddComponent("skinner")

    inst:AddComponent("timer")
    inst:ListenForEvent("timerdone",OnTimerDone)

    inst:SetBrain(brain)
    inst:SetStateGraph("SGmodifier_duelist")

    inst:ListenForEvent("attacked", OnAttacked)

    inst.DropAggro = DropAggro

    return inst
end

return Prefab("modifier_duelist", fn, assets)
