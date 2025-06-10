local actions = {
		"HAMMER",		
		"CHOP",
		"DIG",
		"MINE",
		"NET",
		"BRUSH",
		"TILL",
		"TERRAFORM",
}

local tool_actions = {
	HAMMER = 1,
	CHOP = 1,
	DIG = 3,
	MINE = 3,
	NET = 3,
}

local function HasHighConsumptionAction(self)
	local high_consump_actions = {"DIG", "MINE", "NET"}
	for _,action in pairs(high_consump_actions) do
		if self.inst.components.finiteuses.consumption[ACTIONS[action]] then
			return ACTIONS[action]
		end
	end
end

local function AddEfficiency(self,position,modifier)
	local remove_fns = {}
	local curr_actions = {}
	self.old_consumption = {}
	self.old_eff = {}
	if self.inst.components.finiteuses then
		if self.inst.components.finiteuses.consumption then
			for _,v in pairs(actions) do
				if self.inst.components.finiteuses.consumption[ACTIONS[v]] then
					table.insert(curr_actions,v)
					self.old_consumption[v] = self.old_consumption[ACTIONS[v]] or self.initial_values.finiteuses.consumption[v]
					self.inst.components.finiteuses.consumption[ACTIONS[v]] = self.old_consumption[v] * (1/modifier)
				end
			end
		end
		remove_fns.finiteuses = function(self)
			for _,v in ipairs(curr_actions) do
				self.old_consumption[v] = self.old_consumption[v] or self.initial_values.finiteuses.consumption[v]
				self.inst.components.finiteuses.consumption[ACTIONS[v]] = self.old_consumption[v] * modifier
			end
		end

		self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.EFFICIENCY1,tostring(math.floor(modifier * 100)),"")
	end
	if self.inst.components.weapon then
		self.inst.components.weapon.attackwearmultipliers:SetModifier(self.inst, (1/modifier),"mod_modifier_"..self.inst.prefab..position)
		self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.EFFICIENCY2,tostring(math.floor(modifier * 100)))
		self.inst.attack_speed_mod = modifier
		self.inst:AddTag("faster_attacker")
		self.inst.replica.mod_modifier._attackspeed:set(modifier)
		local origin_state
		local function GiveAttackSpeed(inst, owner)
			--Override the attack state of the owner such that the attackspeed is higher by making animations faster and setting the attackperiod
			owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
			if owner ~= nil and owner.components.combat ~= nil and owner.sg and owner:HasTag("player") then
				origin_state = owner.sg.sg.states["attack"]
				if origin_state == nil then
					dprint("[Mod Modifier] WARNING: No attack state found for",owner.prefab)
					return
				end
				owner.components.combat:SetAttackPeriod(owner.components.combat.min_attack_period / modifier)
				local new_state = deepcopy(origin_state)
				local _onenter = new_state.onenter
				new_state.onenter = function(inst,...)
					_onenter(inst,...)
					inst.sg:SetTimeout((inst.sg.timeout or 0.5)/modifier)
					inst.AnimState:SetDeltaTimeMultiplier(modifier)
					inst.anim_speed_changed = true
				end
				for _, v in pairs(new_state.timeline) do
					v.time = v.time/modifier
				end
				local _onexit = new_state.onexit
				new_state.onexit = function(inst,...)
					_onexit(inst,...)
					if inst.anim_speed_changed then
						inst.AnimState:SetDeltaTimeMultiplier(1)
						inst.anim_speed_changed = nil
					end
				end
				if new_state ~= nil then
					owner.sg.sg.states["attack"] = new_state
				end
			end
		end
		self.inst.mod_modifier_equipfn[position] = GiveAttackSpeed
		self.inst.mod_modifier_unequipfn[position] = function(inst, owner)
			owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
			if owner ~= nil and owner.components.combat ~= nil and owner.sg and owner:HasTag("player") then
				owner.components.combat:SetAttackPeriod(owner.components.combat.min_attack_period * modifier)
				inst.AnimState:SetDeltaTimeMultiplier(1)
				owner.sg.sg.states["attack"] = origin_state
			end
		end
		local owner = self.inst.components.inventoryitem:GetGrandOwner()
		if self.inst.components.equippable.isequipped == true and owner ~= nil then
			GiveAttackSpeed(self.inst,owner)
		end
		remove_fns.weapon = function(self)
			self.inst.components.weapon.attackwearmultipliers:RemoveModifier(self.inst,"mod_modifier_"..self.inst.prefab..position)
			self.inst:RemoveTag("faster_attacker")
		end
	end
	if self.inst.components.tool then
		if self.data.actions == nil then
			self.data.actions = {}
		end
		local remaining_actions = deepcopy(tool_actions)
		for action in pairs(tool_actions) do
			if self.inst.components.tool:CanDoAction(ACTIONS[action]) then
				self.old_eff[action] = self.old_eff[action] or self.initial_values.tool.actions[action]
				devprint("setting action effectivity",self.old_eff[action], (modifier), self.initial_values.tool.actions[action], self.old_eff[action] * (modifier))
				if self.old_eff[action] then
					local old_effectiveness = self.inst.components.tool.actions[ACTIONS[action]]
					self.inst.components.tool:SetAction(ACTIONS[action], old_effectiveness + self.old_eff[action] * (modifier - 1))
				end
				remaining_actions[action] = nil
			end
		end
		if self.numbers[position] >= 7 then
			local function AddNewAction(inst, action)
				if inst.components.finiteuses then
					local amount = tool_actions[action.id] or 1
					local high_consump_action = HasHighConsumptionAction(self)
					if high_consump_action then
						inst.components.finiteuses:SetConsumption(action, inst.components.finiteuses.consumption[high_consump_action] * amount / tool_actions[high_consump_action.id])
					else
						inst.components.finiteuses:SetConsumption(action, amount * (1/modifier) )
					end
					self.initial_values.finiteuses.consumption[action.id] = amount
				end
				self.inst.components.tool:SetAction(action,1 * modifier)
				self.initial_values.tool.actions[action.id] = 1
			end

			if self.data.actions[1] ~= nil then
				AddNewAction(self.inst, ACTIONS[self.data.actions[1]])
			else
				if next(remaining_actions) ~= nil then
					local action1 = GetRandomKey(remaining_actions)
					remaining_actions[action1] = nil
					table.insert(self.data.actions,action1)
					AddNewAction(self.inst, ACTIONS[action1])
				end
			end
			if self.numbers[position] == 9 then
				if self.data.actions[2] ~= nil then
					AddNewAction(self.inst, ACTIONS[self.data.actions[2]])
				else
					if next(remaining_actions) ~= nil then
						local action2 = GetRandomKey(remaining_actions)
						remaining_actions[action2] = nil
						table.insert(self.data.actions,action2)
						AddNewAction(self.inst, ACTIONS[action2])
					end
				end
			end
		end

		remove_fns.tool = function(self)
			local table = self.inst.components.tool and self.inst.components.tool.actions or self.toolsave
			if table and type(table) == "table" then
				for _,v in ipairs(self.data.actions) do
					if table[ACTIONS[v]] ~= nil then
						table[ACTIONS[v]] = nil
						self.inst:RemoveTag(ACTIONS[v].id.."_tool")
					end
					if self.inst.components.finiteuses then
						self.inst.components.finiteuses.consumption[ACTIONS[v]] = nil
						self.initial_values.finiteuses.consumption[v] = nil
					end
					self.initial_values.tool.actions[v] = nil
				end
			end
			self.data.actions = nil
			if self.inst.components.weapon then
				self.inst.components.weapon.attackwearmultipliers:RemoveModifier(self.inst,"mod_modifier_"..self.inst.prefab..position)
			end
			if self.inst.components.tool then
				for action in pairs(tool_actions) do
					if self.inst.components.tool:CanDoAction(ACTIONS[action]) then
						--devprint("reset action effectivity",self.old_eff, (1/modifier), self.inst.components.tool.actions[ACTIONS[action]] * (1/modifier))
						self.old_eff[ACTIONS[action]] = self.old_eff[ACTIONS[action]] or self.inst.components.tool.actions[ACTIONS[action]] * (1/modifier)
						if self.old_eff then
							self.inst.components.tool:SetAction(ACTIONS[action], self.old_eff[ACTIONS[action]])
						end
					end
				end
			end
		end

		local action_string = ""
		if self.data.actions ~= nil and next(self.data.actions) ~= nil then
			action_string = STRINGS.MOD_MODIFIER.VALUES.ACTIONS
			for _,v in ipairs(self.data.actions) do
				action_string = action_string.." "..ACTIONS[v].str or ""
			end
		end
		self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.EFFICIENCY1,tostring(math.floor(modifier * 100)),action_string)
	end
	if self.inst.components.oceanfishingrod then
		--copy tuning values of the tackle
		local new_stats = deepcopy(TUNING.OCEANFISHING_TACKLE.BASE)
		new_stats.dist_max = new_stats.dist_max * modifier
		new_stats.dist_max_accuracy = new_stats.dist_max_accuracy / modifier --seems like lower distance between dist_max_accuracy is better
		new_stats.dist_min_accuracy = new_stats.dist_min_accuracy * modifier --and dist_min_accuracy is better
		new_stats.max_angle_offset = new_stats.max_angle_offset / modifier --seems like lower max_angle_offset is better
		self.inst.components.oceanfishingrod.casting_base = new_stats

		local new_stats2 = deepcopy(TUNING.OCEANFISHING_LURE.HOOK)
		new_stats2.charm = math.max(0.1,math.min(1,new_stats2.charm + (modifier-1)/2))
		new_stats2.reel_charm = math.min(1,math.max(-1,(modifier-1)/2)) 
		new_stats2.radius = math.max(0.5,new_stats2.radius + (modifier-1)*3)
		self.inst.components.oceanfishingrod.lure_base = new_stats2

		self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.EFFICIENCY3,tostring(math.floor(modifier * 100)))

		remove_fns.oceanfishingrod = function(self)
			self.inst.components.oceanfishingrod.casting_base = TUNING.OCEANFISHING_TACKLE.BASE
			self.inst.components.oceanfishingrod.lure_base = TUNING.OCEANFISHING_LURE.HOOK
		end	
	end
	if self.inst.components.fishingrod then
		self.old_minwait = self.old_minwait or self.inst.components.fishingrod.minwaittime
		self.old_maxwait = self.old_maxwait or self.inst.components.fishingrod.maxwaittime
		self.inst.components.fishingrod:SetWaitTimes(self.old_minwait * (1/modifier), self.old_maxwait * (1/modifier))
		self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.EFFICIENCY4,tostring(math.floor(1/modifier * 100)))

		remove_fns.fishingrod = function(self)
			self.inst.components.fishingrod:SetWaitTimes(self.old_minwait * modifier, self.old_maxwait * modifier)
		end	
	end

	self.remove_fn[position] = function(self)
		for _,fn in pairs(remove_fns) do
			fn(self)
		end
	end
end

return AddEfficiency