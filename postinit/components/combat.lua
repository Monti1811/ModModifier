local SourceModifierList = require("util/sourcemodifierlist")

AddComponentPostInit("combat",function(self)
    self.externalcritadditives = SourceModifierList(self.inst, 0, SourceModifierList.additive)
    local old_CalcDamage = self.CalcDamage
    function self:CalcDamage(target, weapon, multiplier, ...)
        local ret = {old_CalcDamage(self, target, weapon, multiplier, ...)}
        local crit_chance = self.externalcritadditives:Get()
        if crit_chance ~= 0 then
            if crit_chance > 0 then
                if math.random() < crit_chance then
                    devprint("crit!", target, target and target:IsValid(), target and target:IsValid() and target:GetPosition())
                    ret[1] = ret[1] * 1.5
                    if target and target:IsValid() then
                        local target_pos = target:GetPosition()
                        if target_pos then
                            GLOBAL.SpawnPrefab("explode_small").Transform:SetPosition(target_pos.x, target_pos.y, target_pos.z)
                        end
                    end
                end
                -- Need to make it positive again if it's negative
            elseif math.random() < -crit_chance then
                devprint("missed crit!", target, target and target:IsValid(), target and target:IsValid() and target:GetPosition())
                ret[1] = ret[1] * 0.2
                if target and target:IsValid() then
                    local target_pos = target:GetPosition()
                    if target_pos then
                        GLOBAL.SpawnPrefab("waterballoon_splash").Transform:SetPosition(target_pos.x, target_pos.y, target_pos.z)
                    end
                end
            end
        end
        return unpack(ret)
    end
end)