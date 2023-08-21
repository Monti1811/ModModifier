local function AddLeveling(self,position,modifier)

    local function GiveLeveling(inst,owner)
        owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
        if owner ~= nil and owner.components.combat ~= nil and owner.sg ~= nil and owner.sg.currentstate.name ~= "shield_block_end" and owner.equip_event_casted == nil then
            owner.components.combat.externaldamagetakenmultipliers:SetModifier(self.inst, modifier,"mod_modifier_"..self.inst.prefab..position)
        end
    end
    local function TakeArmor(inst,owner)
        owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
        if owner ~= nil and owner.components.combat ~= nil then
            owner.components.combat.externaldamagetakenmultipliers:RemoveModifier(self.inst,"mod_modifier_"..self.inst.prefab..position)
        end
    end
    self.inst.mod_modifier_equipfn[position] = GiveArmor
    self.inst.mod_modifier_unequipfn[position] = TakeArmor

    local owner = self.inst.components.inventoryitem.owner
    if self.inst.components.equippable.isequipped == true and owner ~= nil then
        GiveArmor(self.inst,owner)
    end
    self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.ARMOR,tostring(math.floor((1 - modifier) * 100)))
end

return AddLeveling