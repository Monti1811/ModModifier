local function AddCrit(self,position,modifier)
    local function GiveCrit(inst,owner)
        owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
        if owner ~= nil and owner.components.combat ~= nil then
            owner.components.combat.externalcritadditives:SetModifier(self.inst, modifier,"mod_modifier_"..self.inst.prefab..position)
        end
    end
    local function TakeCrit(inst,owner)
        owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
        if owner ~= nil and owner.components.combat ~= nil then
            owner.components.combat.externalcritadditives:RemoveModifier(self.inst,"mod_modifier_"..self.inst.prefab..position)
        end
    end
    self.inst.mod_modifier_equipfn[position] = GiveCrit
    self.inst.mod_modifier_unequipfn[position] = TakeCrit

    local owner = self.inst.components.inventoryitem:GetGrandOwner()
    if self.inst.components.equippable.isequipped == true and owner ~= nil then
        GiveCrit(self.inst,owner)
    end
    self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.CRIT,tostring(math.floor(modifier * 100)))
end

return AddCrit