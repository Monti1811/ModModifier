local FRAMES = GLOBAL.FRAMES
--Add falling polly rogers state that spawns a treasure map
AddStategraphState("polly_rogers",
        GLOBAL.State{
            name = "fall_to_death",
            tags = { "flight", "notarget", "noattack", "busy" },

            onenter = function(inst)
                if inst.components.locomotor ~= nil then
                    inst.components.locomotor:StopMoving()
                end
                inst.SoundEmitter:PlaySound("monkeyisland/pollyroger/hit")
                inst.AnimState:PlayAnimation("fall_loop",true)
                inst.Physics:SetMotorVelOverride(math.random(-2,2), -12, math.random(-2,2))
            end,

            onupdate = function(inst,dt)
                local x, y, z = inst.Transform:GetWorldPosition()
                if y < 0.5 and not inst.finished_falling then
                    inst.finished_falling = true
                    inst.Physics:ClearMotorVelOverride()
                    inst.Physics:Stop()
                    inst.Physics:Teleport(x, 0, z)
                    local fx = GLOBAL.SpawnPrefab("small_puff")
                    fx.Transform:SetPosition(inst:GetPosition():Get())
                    inst.AnimState:PlayAnimation("death")
                    inst.SoundEmitter:PlaySound("monkeyisland/pollyroger/death")
                    GLOBAL.RemovePhysicsColliders(inst)
                    inst.components.lootdropper:FlingItem(GLOBAL.SpawnPrefab("schatzkarte"))
                    inst:DoTaskInTime(22*FRAMES, inst.Remove)
                end
            end,

            timeline = {
                GLOBAL.TimeEvent(6 * FRAMES, function(inst) inst.SoundEmitter:PlaySound(inst.sounds.flyin) end),
            },

            onexit = function(inst)
                local x, y, z = inst.Transform:GetWorldPosition()
                if y > 0 then
                    inst.Transform:SetPosition(x, 0, z)
                end
                inst.Physics:ClearMotorVelOverride()
                inst.AnimState:PlayAnimation("death")
                inst:DoTaskInTime(22*FRAMES, inst.Remove)
            end,
        }
)