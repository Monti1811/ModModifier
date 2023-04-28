local function AddHungerReduction(self,position,modifier)

	local function GiveHungerReduction(inst,owner)
		local owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.hunger ~= nil and owner.sg ~= nil and owner.sg.currentstate.name ~= "shield_block_end" then
			owner.components.hunger.burnratemodifiers:SetModifier(inst,modifier,"mod_modifier_"..self.inst.GUID..position)
		end
	end
	local function TakeHungerReduction(inst,owner)
		local owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.hunger ~= nil then
			owner.components.hunger.burnratemodifiers:RemoveModifier(inst,"mod_modifier_"..self.inst.GUID..position)
		end
	end
	self.inst.mod_modifier_equipfn[position] = GiveHungerReduction
	self.inst.mod_modifier_unequipfn[position] = TakeHungerReduction

	local owner = self.inst.components.inventoryitem.owner
	if self.inst.components.equippable.isequipped == true and owner ~= nil then
		GiveHungerReduction(self.inst,owner)
	end

	self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.HUNGERREDUCTION,tostring(math.floor(modifier*100)))
end

return AddHungerReduction