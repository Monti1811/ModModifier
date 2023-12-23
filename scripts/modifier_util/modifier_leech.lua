local damage = 34

local function AddLeechLife(self,position,modifier)

	local function LeechLife(inst,data)
		if data and data.target and data.damageresolved then
			local target = data.target
			if inst.components.health ~= nil and not (target:HasTag("wall") or target:HasTag("engineering")) then
				local leech = modifier * damage --data.damageresolved
	        	local healed_amount = inst.components.health:DoDelta(leech, false, "batbat") or 0
				if inst.components.sanity ~= nil then
		        	inst.components.sanity:DoDelta(-.25 * healed_amount)
				end
	   		end
	   	end
	end

	local function GiveLeechLife(inst,owner)
		owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		inst:ListenForEvent("onhitother", LeechLife, owner)
	end
	local function TakeLeechLife(inst,owner)
		owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
		inst:RemoveEventCallback("onhitother", LeechLife, owner)
	end

	self.inst.mod_modifier_equipfn[position] = GiveLeechLife
	self.inst.mod_modifier_unequipfn[position] = TakeLeechLife

	local owner = self.inst.components.inventoryitem:GetGrandOwner()
	if self.inst.components.equippable.isequipped == true and owner ~= nil then
		GiveLeechLife(self.inst,owner)
	end
	local value_heal = (math.floor(modifier * damage * 10))/10
	local value_sanity = -(math.floor(modifier * damage * 2.5))/10
	self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.LEECH,(modifier >= 0 and "+" or "")..tostring(value_heal), (modifier < 0 and "+" or "")..tostring(value_sanity))
end

return AddLeechLife