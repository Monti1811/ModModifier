local MIN_FUEL = 1

local function clamp_fuel(value)
	return math.max(MIN_FUEL, value or MIN_FUEL)
end

local function ChangeDurability(self,modifier,remove)
	if self.inst.components.finiteuses then
		local old_percent = self.inst.components.finiteuses:GetPercent()
		local old_max = self.inst.components.finiteuses.total
		--devprint("ChangeDurability",self.inst,modifier,self.initial_values.finiteuses.total,self.initial_values.finiteuses.total*(modifier-1),old_max + self.initial_values.finiteuses.total * (modifier-1),old_percent)
		if remove then
			self.inst.components.finiteuses:SetMaxUses(old_max + self.initial_values.finiteuses.total * modifier)
		else
			self.inst.components.finiteuses:SetMaxUses(old_max + self.initial_values.finiteuses.total * (modifier-1))
		end
		if not self.onloaded or old_percent == 1 then
			--devprint("not onloaded or 100%",not self.onloaded,old_percent == 1)
			self.inst.components.finiteuses:SetPercent(old_percent)
		end
	end
	if self.inst.components.fueled then
		local old_current = self.inst.components.fueled.currentfuel
		local old_max = self.inst.components.fueled.maxfuel
		local old_percent = self.inst.components.fueled:GetPercent()
		--devprint("ChangeDurability fueled",self.inst,modifier,self.initial_values.fueled.total,self.initial_values.fueled.total*(modifier-1),old_max + self.initial_values.fueled.total * (modifier-1),old_percent)
		local new_max = old_max + self.initial_values.fueled.total * (modifier-1)
		if remove then
			self.inst.components.fueled:InitializeFuelLevel(clamp_fuel(old_max + self.initial_values.fueled.total * modifier))
		else
			if modifier < 3 then
				self.inst.components.fueled.maxfuel = clamp_fuel(new_max)
			end
			self.inst.components.fueled:InitializeFuelLevel(clamp_fuel(new_max))
		end
		--devprint(old_current,old_max, old_max + self.initial_values.fueled.total * (modifier-1), self.inst.components.fueled.maxfuel)
		if self.onloaded and old_current ~= old_max then
			--devprint("not onloaded or 100%",not self.onloaded,old_percent == 1)
			self.inst.components.fueled.currentfuel = clamp_fuel(math.min(old_current, self.inst.components.fueled.maxfuel))
		elseif self.reforged then
			self.inst.components.fueled:SetPercent(old_percent)
		end
	end
	if self.inst.components.perishable then
		local old_max = self.inst.components.perishable.perishtime
		--local old_current = self.inst.components.perishable.perishremainingtime
		--devprint("ChangeDurability perishable",self.inst,modifier,self.initial_values.perishable.total,self.initial_values.perishable.total*(modifier-1),old_max + self.initial_values.perishable.total * (modifier-1))
		if remove then
			self.inst.components.perishable:SetNewMaxPerishTime(old_max + self.initial_values.perishable.total * modifier)
		else
			if not self.onloaded then
				--devprint("not onloaded perishable")
				self.inst.components.perishable:SetNewMaxPerishTime(old_max + self.initial_values.perishable.total * (modifier-1))
			else 
				self.inst.components.perishable.perishtime = old_max + self.initial_values.perishable.total * (modifier-1)
			end
		end
	end
	if self.inst.components.armor then
		local old_current = self.inst.components.armor.condition
		local old_armor = self.inst.components.armor.absorb_percent
		local old_max = self.inst.components.armor.maxcondition
		local old_percent = self.inst.components.armor:GetPercent()
		if remove then
			if self.inst.components.armor:IsIndestructible() then
				self.inst.components.armor:InitCondition(old_armor)
			else
				self.inst.components.armor:InitCondition(old_max + self.initial_values.armor.total * modifier,old_armor)
			end
		else			
			if self.inst.components.armor:IsIndestructible() then
				self.inst.components.armor:InitCondition(old_armor)
			else
				self.inst.components.armor:InitCondition(old_max + self.initial_values.armor.total * (modifier-1),old_armor)
			end
		end
		if self.onloaded and old_current ~= old_max then
			self.inst.components.armor:SetCondition(old_current)
		elseif self.reforged then
			self.inst.components.armor:SetPercent(old_percent)
		end
	end
end

local function AddDurability(self,position,modifier)

	ChangeDurability(self,modifier)

	self.remove_fn[position] = function(self)
		ChangeDurability(self,1-modifier,true)
	end

	self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.DURABILITY,tostring(math.floor(modifier * 100)))
end

return AddDurability