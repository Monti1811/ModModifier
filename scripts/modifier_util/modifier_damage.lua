local function AddDamage(self,position,modifier)

	local function GiveDamage(inst,owner)
		local owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.combat ~= nil and owner.sg ~= nil and owner.sg.currentstate.name ~= "shield_block_end" then
			local old_bonus = owner.components.combat.damagebonus or 0
			owner.components.combat.damagebonus = old_bonus + modifier
		end
	end
	local function TakeDamage(inst,owner)
		local owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.combat ~= nil then
			local old_bonus = owner.components.combat.damagebonus or 0
			owner.components.combat.damagebonus = math.max(old_bonus - modifier,0)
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