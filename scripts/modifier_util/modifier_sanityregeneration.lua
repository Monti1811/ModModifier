local function AddSanityRegeneration(self,position,modifier)

	local function GiveSanityAura(inst,owner)
		owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.sanity ~= nil and owner.sg ~= nil and owner.sg.currentstate.name ~= "shield_block_end" and owner.equip_event_casted == nil then
			owner.components.sanity.externalmodifiers:SetModifier(inst,modifier,"mod_modifier_"..self.inst.prefab..position)
		end
	end
	local function TakeSanityAura(inst,owner)
		owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.sanity ~= nil then
			owner.components.sanity.externalmodifiers:RemoveModifier(inst,"mod_modifier_"..self.inst.prefab..position)
		end
	end
	self.inst.mod_modifier_equipfn[position] = GiveSanityAura
	self.inst.mod_modifier_unequipfn[position] = TakeSanityAura

	local owner = self.inst.components.inventoryitem.owner
	if self.inst.components.equippable.isequipped == true and owner ~= nil then
		GiveSanityAura(self.inst,owner)
	end

	self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.SANITYREGENERATION,tostring((modifier >= 0 and "+" or "")..math.floor(modifier * 60 * 100)/100))
end

return AddSanityRegeneration