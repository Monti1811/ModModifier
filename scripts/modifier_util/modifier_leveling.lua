local refinable_items = {
    adamantit_ore = 15,
    chlorophyte_ore = 75,
    luminite_ore = 200,
}

local function ChangeLeveling(self, position, modifier, remove)
    local mod_number = self.numbers[position]
    --devprint("ChangeLeveling", self, modifier, remove)
    if remove then
        self.inst:RemoveComponent("mod_modifier_leveler")
    elseif mod_number ~= 3 then
        local mod_modifier_leveler = self.inst:AddComponent("mod_modifier_leveler")
        local level, exp = self.data.leveler.level, self.data.leveler.exp
        if mod_number < 3 then
            mod_modifier_leveler.bad_leveler = true
            -- They are bad, they should get worse quicker!
            mod_modifier_leveler.equip_exp = mod_modifier_leveler.equip_exp * 2
            level, exp = self.data.leveler.bad_level, self.data.leveler.bad_exp
        end
        mod_modifier_leveler:Init(level, exp, modifier)
        mod_modifier_leveler:GiveEquippingExp()
        if mod_number > 6 then
            -- (mod_number - 6)/10 is just 0.1 more per higher modifier
            mod_modifier_leveler.equip_exp = mod_modifier_leveler.equip_exp + (mod_number - 6)/10
            mod_modifier_leveler:GiveKillExp()
        end

        for prefab, value in pairs(refinable_items) do
            mod_modifier_leveler:AddRefinableItem(prefab, value)
        end
    end
end

local function AddLeveling(self, position, modifier)
    if self.data.leveler == nil then
        self.data.leveler = {}
    end
    ChangeLeveling(self, position, modifier)

    self.remove_fn[position] = function(self)
        ChangeLeveling(self, position, modifier, true)
    end

    self.values_modified[position] = STRINGS.MOD_MODIFIER.VALUES.LEVELING
end

return AddLeveling