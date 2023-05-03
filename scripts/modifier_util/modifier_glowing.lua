local function LanternFn(inst,position,modifier)

	local function LanternLight(inst)
		if inst._light ~= nil then
			local fuelpercent = inst.components.fueled:GetPercent()
			local old_intensity = Lerp(.4, .6, fuelpercent)
			local new_intensity = old_intensity * modifier < 0.8 and old_intensity * modifier or 0.8
			inst._light.Light:SetIntensity(new_intensity)
			inst._light.Light:SetRadius(Lerp(3 * modifier, 5 * modifier, fuelpercent))
			--inst._light.Light:SetFalloff(.9)
		end
	end
	local old_turnon = inst.components.machine.turnonfn or function() end
	local function new_turnon(inst,...)
		local ret = old_turnon(inst,...)
		LanternLight(inst)
		return ret
	end

	inst.mod_modifier_equipfn[position] = function(inst,owner)
		if not inst.components.fueled:IsEmpty() then
			LanternLight(inst)
		end
	end

	local old_ontakefuel = inst.components.fueled and inst.components.fueled.ontakefuelfn or function() end
	local function new_takefuel(inst,...)
		local ret = old_ontakefuel(inst,...)
		LanternLight(inst)
		return ret
	end
	inst.components.machine.turnonfn = new_turnon
	inst.components.fueled:SetUpdateFn(LanternLight)
	inst.components.fueled:SetTakeFuelFn(new_takefuel)
	if inst.components.equippable.isequipped == true then
		LanternLight(inst)
	end
end

local function MinerHatFn(inst,position,modifier)

	local function MinerHatLight(inst) 
		if inst._light ~= nil then
			local old_intensity = 0.7 
			local old_radius = 2.5
			local new_intensity = old_intensity * modifier < 0.8 and old_intensity * modifier or 0.8
			inst._light.Light:SetIntensity(new_intensity)
			inst._light.Light:SetRadius(old_radius * modifier)
		end
	end

	inst.mod_modifier_equipfn[position] = function(inst,owner)
		if not inst.components.fueled:IsEmpty() then
			MinerHatLight(inst)
		end
	end

	local old_takefuel = inst.components.fueled and inst.components.fueled.ontakefuelfn or function() end
	local function new_takefuel(inst,...)
		local ret = old_takefuel(inst)
		inst:DoTaskInTime(0, function(inst,...)
			MinerHatLight(inst)
		end)
	end
	inst.components.fueled:SetTakeFuelFn(new_takefuel)
	if inst.components.equippable.isequipped == true then
		MinerHatLight(inst)
	end
end

local function YellowAmuletFn(inst,position,modifier)
	local function YellowAmuletLight(inst)
		if inst._light ~= nil then
    		local fuelpercent = inst.components.fueled:GetPercent()
    		local old_intensity = Lerp(.4, .6, fuelpercent)
    		local new_intensity = old_intensity * modifier < 0.8 and old_intensity * modifier or 0.8
    		inst._light.Light:SetIntensity(new_intensity)
    		inst._light.Light:SetRadius(Lerp(3 * modifier, 5 * modifier, fuelpercent))
    		--inst._light.Light:SetFalloff(.9)
		end
	end
	inst.mod_modifier_equipfn[position] = function(inst,owner)
		if not inst.components.fueled:IsEmpty() then
			YellowAmuletLight(inst)
		end
	end
	local old_ontakefuel = inst.components.fueled and inst.components.fueled.ontakefuelfn
	local function new_takefuel(inst,...)
		local ret = old_ontakefuel(inst,...)
		YellowAmuletLight(inst)
		return ret
	end

	inst.components.fueled:SetUpdateFn(YellowAmuletLight)
	inst.components.fueled:SetTakeFuelFn(new_takefuel)
	if inst.components.equippable.isequipped == true then
		YellowAmuletLight(inst)
	end
end

local function TorchFn(inst,position,modifier)
	local function TorchLight(inst) 
		if inst.fires ~= nil then
			if inst.fires[1] ~= nil and inst.fires[1]._light ~= nil then
				local old_intensity = 0.75
				local old_radius = 2
				local new_intensity = old_intensity * modifier < 0.8 and old_intensity * modifier or 0.8
				inst.fires[1]._light.Light:SetIntensity(new_intensity)
				inst.fires[1]._light.Light:SetRadius(old_radius * modifier)
			end
		end
	end

	inst.mod_modifier_equipfn[position] = TorchLight
	if inst.components.equippable.isequipped == true then
		TorchLight(inst)
	end
end

local function AlterGuardianHatFn(inst,position,modifier)
	local function AlterGuardianHatLight(inst,owner) 
		if inst._light ~= nil then
			local old_intensity = 0.8
			local old_radius = 4
			inst._light.Light:SetIntensity(old_intensity)
			inst._light.Light:SetRadius(old_radius * modifier)
		end
	end
	local function onsanitydelta2(inst,owner)
		local sanity = owner.components.sanity ~= nil and owner.components.sanity:GetPercent() or 0
		if sanity > TUNING.SANITY_BECOME_ENLIGHTENED_THRESH then
			AlterGuardianHatLight(inst,owner)
		end
	end
	inst.mod_modifier_equipfn[position] = function(inst,owner)
		AlterGuardianHatLight(inst,owner)
		inst._onsanitydelta2 = function() onsanitydelta2(inst, owner) end
		inst:ListenForEvent("sanitydelta", inst._onsanitydelta2, owner)
	end
	inst.mod_modifier_unequipfn[position] = function(inst,owner)
		inst:RemoveEventCallback("sanitydelta", inst._onsanitydelta2, owner)
	end

	if inst.components.equippable.isequipped == true then
		local owner = inst.components.inventoryitem.owner
		onsanitydelta2(inst, owner)
	end
end

local lightsources = {
	lantern = LanternFn,
	minerhat = MinerHatFn,
	yellowamulet = YellowAmuletFn,
	torch = TorchFn,
	alterguardianhat = AlterGuardianHatFn,
}

local function AddGlowing(self,position,modifier)
	local owner = self.inst.components.inventoryitem.owner
	if TUNING.MOD_MODIFIER.GLOWING == 0 then
		local function HeatRockLightOn(inst,owner,from_ground)
			local owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
			if owner ~= nil and owner.sg ~= nil and owner.sg.currentstate.name ~= "shield_block_end" and owner.equip_event_casted == nil then
				inst._modlight = SpawnPrefab("heatrocklight")
				inst._modlight.entity:SetParent(owner.entity)
				inst._modlight.Light:Enable(true)
				inst._modlight.Light:SetIntensity(0.2 * modifier)
				inst._modlight.Light:SetRadius(0.2 * modifier)
			end
		end
		local function HeatRockLightOff(inst,owner)
			if inst._modlight ~= nil then
				if inst._modlight:IsValid() then
		        	inst._modlight:Remove()
		    	end
		    	inst._modlight = nil
			end
		end
		local suff = ""
		if lightsources[self.inst.prefab] then
			lightsources[self.inst.prefab](self.inst,position,modifier)
		else
			self.inst.mod_modifier_equipfn[position] = HeatRockLightOn
			self.inst.mod_modifier_unequipfn[position] = HeatRockLightOff
			if self.inst.components.equippable.isequipped == true and owner then
	   			HeatRockLightOn(self.inst,owner)
	   		end
	   		suff = STRINGS.MOD_MODIFIER.VALUES.GLOWING
		end
		self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.GLOWINGRANGE,tostring(math.floor(modifier * 10000)/100),suff)
   	else
		local function GruesomeEquip(inst,owner,from_ground)
			owner = owner or inst.components.inventoryitem:GetGrandOwner()
			local num = inst.components.mod_modifier and inst.components.mod_modifier.numbers[position] or 3
			if owner then
				owner.gruesomemod = num
				if num >= 4 then
					if owner.components.grue then
						local resist = num - 3
						local old_resist = owner.components.grue.resistance or 0
						owner.components.grue:SetResistance(resist + old_resist)
					end
				end
			end
		end
		local function GruesomeUnequip(inst,owner)
			owner = owner or inst.components.inventoryitem:GetGrandOwner()
			local num = inst.components.mod_modifier and inst.components.mod_modifier.numbers[position] or 3
			if owner then
				owner.gruesomemod = nil
				if owner.components.grue then
					local old_resist = owner.components.grue.resistance or 0
					local new_resist = (old_resist - num) >= 0 and old_resist - num or 0
					owner.components.grue:SetResistance(new_resist)
				end
			end
		end
	   	self.inst.mod_modifier_equipfn[position] = GruesomeEquip
		self.inst.mod_modifier_unequipfn[position] = GruesomeUnequip

	   	if self.inst.components.equippable.isequipped == true and owner then
	   		GruesomeEquip(self.inst,owner)
	   	end
	   	local suff = self.numbers[position] >= 4 and  "+ "..tostring(self.numbers[position] - 3)..STRINGS.MOD_MODIFIER.VALUES.HITS or ""
	   	self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.TIME,tostring(math.floor(self.numbers[position]/3*100)),suff)
	end
end

return AddGlowing