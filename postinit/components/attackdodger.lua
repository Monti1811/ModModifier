local SourceModifierList = require("util/sourcemodifierlist")

AddComponentPostInit("attackdodger",function(self)
    self.externaldodgeadditives = SourceModifierList(self.inst, 0, SourceModifierList.additive)
    --local old_CanDodge = self.CanDodge
    -- Overwrite original version of candodge as this one is wrong
    -- Will always return true even if candodgefn is set and returns false
    function self:CanDodge(attacker, ...)
        local candodge      = self.candodgefn   and self.candodgefn(self.inst, attacker) or nil
        local notincooldown = self.cooldowntime and self.oncooldown == false or nil
        devprint("AttackDodger:CanDodge", self.inst, attacker, candodge, notincooldown, self.candodgefn, self.cooldowntime)
        if self.candodgefn ~= nil and self.cooldowntime ~= nil then
            return candodge and notincooldown
        else
            return candodge or notincooldown
        end

    end
end)