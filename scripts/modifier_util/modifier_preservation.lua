local function ChangePreservation(self, modifier, remove)
    if remove then
        if self.inst.components.preserver ~= nil and self.inst.components.preserver.old_GetPerishRateMultiplier ~= nil then
            self.inst.components.preserver.GetPerishRateMultiplier = self.inst.components.preserver.old_GetPerishRateMultiplier
            self.inst.components.preserver.old_GetPerishRateMultiplier = nil
        end
    else

        self.inst.components.preserver.perish_rate_multiplier = self.inst.components.preserver.perish_rate_multiplier or 1
        self.inst.components.preserver.old_GetPerishRateMultiplier = self.inst.components.preserver.GetPerishRateMultiplier
        self.inst.components.preserver.GetPerishRateMultiplier = function(self, item, ...)
            local rate = self.inst.components.preserver.old_GetPerishRateMultiplier(self, item, ...)
            if self.inst:HasTag("fridge") then
                if item:HasTag("frozen") and not self.inst:HasTag("nocool") and not self.inst:HasTag("lowcool") then
                    rate = rate * TUNING.PERISH_COLD_FROZEN_MULT
                else
                    rate = rate * TUNING.PERISH_FRIDGE_MULT
                end
            end
            return rate * modifier
        end

    end
end

local function AddPreservation(self,position,modifier)
    local added_preserver = false
    if self.inst.components.preserver == nil then
        added_preserver = true
        self.inst:AddComponent("preserver")
    end

    ChangePreservation(self,modifier)

    self.remove_fn[position] = function(self)
        ChangePreservation(self,modifier,true)
        if added_preserver then
            self.inst:RemoveComponent("preserver")
        end
    end

    local val = math.floor(modifier * 100)
    val = self.inst:HasTag("fridge") and val * TUNING.PERISH_FRIDGE_MULT or val

    self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.PRESERVATION,tostring(val))
end

return AddPreservation