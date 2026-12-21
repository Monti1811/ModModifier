local MIN_FUEL = 1

AddClassPostConstruct("components/fueled", function(self)
    local old_onload = self.OnLoad
    self.OnLoad = function(self, data)
        if data and data.fuel and data.fuel <= 0 then
            -- Keep the item valid while its container is still loading it.
            -- Removing the entity here would leave an invalid item in the container slot.
            data.fuel = MIN_FUEL
            self.was_empty_loaded = true

            -- Restore the depleted state once loading is done and the item has an owner.
            self.inst:DoTaskInTime(0, function(inst)
                if inst:IsValid() and inst.components.fueled == self and self.currentfuel <= MIN_FUEL then
                    self:SetPercent(0)
                end
            end)
        end
        return old_onload(self, data)
    end
end)
