local function AddSpeed(self,position,modifier)

	local function GiveSpeed(inst,owner)
		local owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.locomotor ~= nil and owner.sg ~= nil and owner.sg.currentstate.name ~= "shield_block_end" then
			owner.components.locomotor:SetExternalSpeedMultiplier(inst,"mod_modifier_"..self.inst.GUID..position,modifier)
		end
	end
	local function TakeSpeed(inst,owner)
		local owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.locomotor ~= nil then
			owner.components.locomotor:RemoveExternalSpeedMultiplier(inst,"mod_modifier_"..self.inst.GUID..position)
		end
	end
	self.inst.mod_modifier_equipfn[position] = GiveSpeed
	self.inst.mod_modifier_unequipfn[position] = TakeSpeed

	local owner = self.inst.components.inventoryitem.owner
	if self.inst.components.equippable.isequipped == true and owner ~= nil then
		GiveSpeed(self.inst,owner)
	end

	self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.SPEED,tostring(math.floor(modifier * 100)))
end

return AddSpeed