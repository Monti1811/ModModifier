local function AddWaterproofness(self,position,modifier)

	local function GiveWaterproofness(inst,owner)
		owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.moisture ~= nil and owner.sg ~= nil and owner.sg.currentstate.name ~= "shield_block_end" and owner.equip_event_casted == nil then
			owner.components.moisture.waterproofnessmodifiers:SetModifier(self.inst, modifier,"mod_modifier_"..self.inst.prefab..position)
		end
	end
	local function TakeWaterproofness(inst,owner)
		owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.moisture ~= nil then
			owner.components.moisture.waterproofnessmodifiers:RemoveModifier(self.inst,"mod_modifier_"..self.inst.prefab..position)
		end
	end

	self.inst.mod_modifier_equipfn[position] = GiveWaterproofness
	self.inst.mod_modifier_unequipfn[position] = TakeWaterproofness

	local owner = self.inst.components.inventoryitem.owner
	if self.inst.components.equippable.isequipped == true and owner ~= nil then
		GiveWaterproofness(self.inst,owner)
	end
	self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.WATERPROOFNESS,tostring(math.floor(modifier * 100)))
end

return AddWaterproofness