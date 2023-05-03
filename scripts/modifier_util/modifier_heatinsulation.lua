local function AddHeatInsulation(self,position,modifier)

	local function GiveHeatInsulation(inst,owner)
		owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.temperature ~= nil and owner.sg ~= nil and owner.sg.currentstate.name ~= "shield_block_end" and owner.equip_event_casted == nil then
			local old_summerinsulation = owner.components.temperature.inherentsummerinsulation
			owner.components.temperature.inherentsummerinsulation = old_summerinsulation + modifier
		end
	end
	local function TakeHeatInsulation(inst,owner)
		owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.temperature ~= nil then
			local old_summerinsulation = owner.components.temperature.inherentsummerinsulation
			owner.components.temperature.inherentsummerinsulation = old_summerinsulation - modifier
		end
	end

	self.inst.mod_modifier_equipfn[position] = GiveHeatInsulation
	self.inst.mod_modifier_unequipfn[position] = TakeHeatInsulation

	local owner = self.inst.components.inventoryitem.owner
	if self.inst.components.equippable.isequipped == true and owner ~= nil then
		GiveHeatInsulation(self.inst,owner)
	end
	self.values_modified[position] = STRINGS.MOD_MODIFIER.VALUES.HEATINSULATION..(modifier >= 0 and "+" or "")..tostring(modifier)
end

return AddHeatInsulation