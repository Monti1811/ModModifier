local function AddColdInsulation(self,position,modifier)

	local function GiveColdInsulation(inst,owner)
		owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.temperature ~= nil and owner.sg ~= nil and owner.sg.currentstate.name ~= "shield_block_end" and owner.equip_event_casted == nil then
			local old_winterinsulation = owner.components.temperature.inherentinsulation
			owner.components.temperature.inherentinsulation = old_winterinsulation + modifier
		end
	end
	local function TakeColdInsulation(inst,owner)
		owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.temperature ~= nil then
			local old_winterinsulation = owner.components.temperature.inherentinsulation
			owner.components.temperature.inherentinsulation = old_winterinsulation - modifier
		end
	end

	self.inst.mod_modifier_equipfn[position] = GiveColdInsulation
	self.inst.mod_modifier_unequipfn[position] = TakeColdInsulation

	local owner = self.inst.components.inventoryitem.owner
	if self.inst.components.equippable.isequipped == true and owner ~= nil then
		GiveColdInsulation(self.inst,owner)
	end
	self.values_modified[position] = STRINGS.MOD_MODIFIER.VALUES.COLDINSULATION..(modifier >= 0 and "+" or "")..tostring(modifier)
end

return AddColdInsulation