local function AddRange(self,position,modifier)

	local function GiveRange(inst,owner)
		local owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.combat ~= nil and owner.sg ~= nil and owner.sg.currentstate.name ~= "shield_block_end" then
			local old_attackrange = owner.components.combat.attackrange
			local old_hitrange = owner.components.combat.hitrange
			owner.components.combat.attackrange = old_attackrange * modifier
			owner.components.combat.hitrange = old_hitrange * modifier
		end
	end
	local function TakeRange(inst,owner)
		local owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		if owner ~= nil and owner.components.combat ~= nil then
			local old_attackrange = owner.components.combat.attackrange
			local old_hitrange = owner.components.combat.hitrange
			owner.components.combat.attackrange = old_attackrange / modifier
			owner.components.combat.hitrange = old_hitrange / modifier
		end
	end

	self.inst.mod_modifier_equipfn[position] = GiveRange
	self.inst.mod_modifier_unequipfn[position] = TakeRange

	local owner = self.inst.components.inventoryitem.owner
	if self.inst.components.equippable.isequipped == true and owner ~= nil then
		GiveRange(self.inst,owner)
	end
	if TUNING.MOD_MODIFIER.SCALE_WEAPON == true then
		self.inst.replica.mod_modifier._scale:set(modifier)
	end
	self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.RANGE,tostring(math.floor(modifier * 10000)/100))
end

return AddRange