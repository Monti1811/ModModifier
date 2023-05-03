local function AddDamage(self,position,modifier)

	local function GiveDamage(inst,owner)
		--devprint("GiveDamage", inst, owner, owner.equip_event_casted, GetTimeReal(), position, modifier, owner.components.combat.damagebonus)
		owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.combat ~= nil and owner.sg ~= nil and owner.sg.currentstate.name ~= "shield_block_end" and owner.equip_event_casted == nil then
			local old_bonus = owner.components.combat.damagebonus or 0
			owner.components.combat.damagebonus = old_bonus + modifier
			--devprint("adding bonus", old_bonus, modifier,owner.components.combat.damagebonus)
		end

	end
	local function TakeDamage(inst,owner)
		--devprint("TakeDamage", inst, owner, owner.equip_event_casted, GetTimeReal())
		owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.combat ~= nil then
			local old_bonus = owner.components.combat.damagebonus or 0
			owner.components.combat.damagebonus = old_bonus - modifier
		end
	end
	self.inst.mod_modifier_equipfn[position] = GiveDamage
	self.inst.mod_modifier_unequipfn[position] = TakeDamage

	local owner = self.inst.components.inventoryitem.owner
	if self.inst.components.equippable.isequipped == true and owner ~= nil then
		GiveDamage(self.inst,owner)
	end
	self.values_modified[position] = STRINGS.MOD_MODIFIER.VALUES.DAMAGE..(modifier >= 0 and "+" or "")..tostring(modifier)
end

return AddDamage