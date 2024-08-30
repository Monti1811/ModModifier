local UpvalueHacker = GLOBAL.kleiloadlua(MODROOT.."scripts/modifier_util/upvaluehacker.lua")()
local SpawnPrefab = GLOBAL.SpawnPrefab

local AOE_ATTACK_MUST_TAGS = {"_combat", "_health"}
local AOE_ATTACK_NO_TAGS = {"FX", "NOCLICK", "DECOR", "INLIMBO"}

AddPrefabPostInit("world", function(_)

    local CanDamage = UpvalueHacker.GetUpvalue(GLOBAL.Prefabs.dumbbell.fn,
            "OnPickup", "MakeTossable", "OnThrownHit", "CanDamage")
    local ResetPhysics = UpvalueHacker.GetUpvalue(GLOBAL.Prefabs.dumbbell.fn,
            "OnPickup", "MakeTossable", "OnThrownHit", "ResetPhysics")

    -- TODO: Check periodically if needs to be update
    local function OnThrownHit(inst, attacker, target)
        if inst.isfireattack then
            for i = 1, 3 do
                local fire = SpawnPrefab("houndfire")
                inst.components.lootdropper:FlingItem(fire)
            end
        end

        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = GLOBAL.TheSim:FindEntities(x, y, z, 2, AOE_ATTACK_MUST_TAGS, AOE_ATTACK_NO_TAGS)

        local olddamage = inst.components.weapon.damage

        inst.components.weapon.damage = function(inst, attacker, target, ...)
            local damage = GLOBAL.FunctionOrValue(olddamage, inst, attacker, target, ...)
            if attacker and attacker.components.skilltreeupdater and attacker.components.skilltreeupdater:IsActivated("wolfgang_dumbbell_throwing_2") then
                damage = damage * TUNING.SKILLS.WOLFGANG_DUMBELL_TOSS_2
            elseif attacker and attacker.components.skilltreeupdater and attacker.components.skilltreeupdater:IsActivated("wolfgang_dumbbell_throwing_1") then
                damage = damage * TUNING.SKILLS.WOLFGANG_DUMBELL_TOSS_1
            end
            return damage
        end

        for i, ent in ipairs(ents) do
            local canfreeze = false
            if CanDamage(inst, ent, attacker) then
                if attacker ~= nil and attacker:IsValid() then
                    attacker.components.combat.ignorehitrange = true
                    attacker.components.combat:DoAttack(ent, inst, inst)
                    attacker.components.combat.ignorehitrange = false
                else
                    ent.components.combat:GetAttacked(attacker, inst.components.weapon.damage(inst, inst.components.complexprojectile.attacker, ent) )
                end
                canfreeze = true
            elseif attacker == ent then
                canfreeze = true -- NOTES(JBK): Allow the thrower to still freeze themselves for cooling benefits.
            end
            if canfreeze then
                if inst.isiceattack and ent.components.freezable ~= nil then
                    ent.components.freezable:AddColdness(2)
                end
            end
        end

        inst.components.weapon.damage = olddamage


        SpawnPrefab("round_puff_fx_sm").Transform:SetPosition(inst.Transform:GetWorldPosition())
        inst.AnimState:PlayAnimation("land")
        inst.AnimState:PushAnimation("idle", true)

        inst:RemoveTag("NOCLICK")
        inst.persists = true

        inst.SoundEmitter:KillSound("spin_loop")
        inst.SoundEmitter:PlaySound(inst.impact_sound)

        inst.components.finiteuses:Use(inst.thrown_consumption)

        if inst.components.finiteuses:GetUses() > 0 then
            ResetPhysics(inst)
        end
    end

    UpvalueHacker.SetUpvalue(GLOBAL.Prefabs.dumbbell.fn, OnThrownHit, "OnPickup", "MakeTossable", "OnThrownHit")

end)