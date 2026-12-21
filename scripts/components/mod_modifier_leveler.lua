local containers = require "containers"
local refinable_items = {}

local Mod_Modifier_Leveler = Class(function(self,inst)
    self.inst = inst

    self.level = 0
    self.max_level = 10
    self.levelup_curve = function(level) return level * level * 10 + 25 end

    self.exp = 0
    self.max_exp = self.levelup_curve(self.level)
    self.equip_exp = 0.5

    self.onlevel = nil

    self.mod_modifier = self.inst.replica.mod_modifier

    self.stat_modifier = 0.04

    self.inst:AddTag("mod_modifier_leveler")

    self.onkilledfn = function(_, data)
        if data then
            if data.victim then
                local exp = math.clamp((data.victim.components.health and data.victim.components.health.maxhealth or 200)/100,0.5,10)
                self:AddExp(exp)
            end
        end
    end

    local function OnEquipKill(inst, data)
        if data.owner then
            inst:ListenForEvent("killed", self.onkilledfn, data.owner)
        end
    end

    local function OnUnequipKill(inst, data)
        if data.owner then
            inst:RemoveEventCallback("killed", self.onkilledfn, data.owner)
        end
    end

    function self:GiveKillExp()
        self.inst:ListenForEvent("equipped", OnEquipKill)
        self.inst:ListenForEvent("unequipped", OnUnequipKill)
    end

    function self:RemoveKillExp()
        self.inst:RemoveEventCallback("equipped", OnEquipKill)
        self.inst:RemoveEventCallback("unequipped", OnUnequipKill)
    end

end)

function Mod_Modifier_Leveler:Init(level, exp, max_level)
    --devprint("Mod_Modifier_Leveler:Init", level, exp, max_level)
    level = level or 0
    exp = exp or 0
    self.max_level = max_level or self.max_level
    self:SetLevel(level)
    self:AddExp(exp)
    self:ApplyStatsForLevel(self.level, true)
    self.mod_modifier.mod_modifier_leveler_max_lvl:set((self.bad_leveler and -1 or 1) * self.max_level)
    self.mod_modifier.mod_modifier_leveler_curr_lvl:set((self.bad_leveler and -1 or 1) * self.level)
    self.mod_modifier.mod_modifier_leveler_max_exp:set(self.max_exp)
end

function Mod_Modifier_Leveler:AddRefinableItem(prefab,value)
    self.inst:AddTag("refine_with_"..prefab)
    refinable_items[prefab] = value
end


local function OnEquipExp(inst)
    local self = inst.components.mod_modifier_leveler
    if self.equip_exp_task ~= nil then
        self.equip_exp_task:Cancel()
        self.equip_exp_task = nil
    end
    self.equip_exp_task = inst:DoPeriodicTask(10, function()
        self:AddExp(self.equip_exp)
    end)
end

local function OnUnequipExp(inst)
    local self = inst.components.mod_modifier_leveler
    if self.equip_exp_task ~= nil then
        self.equip_exp_task:Cancel()
        self.equip_exp_task = nil
    end
end

function Mod_Modifier_Leveler:GiveEquippingExp()
    self.inst:ListenForEvent("equipped", OnEquipExp)
    self.inst:ListenForEvent("unequipped", OnUnequipExp)
end

function Mod_Modifier_Leveler:RemoveEquippingExp()
    self.inst:RemoveEventCallback("equipped", OnEquipExp)
    self.inst:RemoveEventCallback("unequipped", OnUnequipExp)
end

function Mod_Modifier_Leveler:UseItemToRefine(item)
    if item then
        local value = refinable_items[item.prefab] or 5
        self:AddExp(value)
        if self.onrefine then
            self.onrefine(self.inst,item,value)
        end
        local stacked = item.components.stackable ~= nil and item.components.stackable:IsStack()
        local item_to_be_removed = stacked and item.components.stackable:Get() or item
        item_to_be_removed:DoTaskInTime(0,item_to_be_removed.Remove)
    end
end

function Mod_Modifier_Leveler:OnRefineFn(fn)
    self.onrefine = fn
end

function Mod_Modifier_Leveler:SetRepairFn(fn)
    self.repair = fn
end

function Mod_Modifier_Leveler:OnRepairFn(fn)
    self.onrepair = fn
end

function Mod_Modifier_Leveler:AddExp(exp)
    --devprint("Mod_Modifier_Leveler:AddExp", exp)
    exp = exp or 1
    self.exp = self.exp + exp
    local old_level = self.level
    if self.level < self.max_level then
        while self.exp >= self.max_exp do
            self:Level()
        end
    end
    -- Transmit the exp and level to the client
    self.mod_modifier.mod_modifier_leveler_curr_exp:set(self.exp)
    if old_level ~= self.level then
        self:RemoveStats(old_level)
        self:ApplyStatsForLevel(self.level)
        self.mod_modifier.mod_modifier_leveler_curr_lvl:set((self.bad_leveler and -1 or 1) * self.level)
        self.mod_modifier.mod_modifier_leveler_max_exp:set(self.max_exp)
    end

    -- Save the leveler values as mod_modifier_leveler is not saved
    local data_leveler = self.inst.components.mod_modifier.data.leveler
    data_leveler[self.bad_leveler and "bad_exp" or "exp"] = self.exp
    data_leveler[self.bad_leveler and "bad_level" or "level"]  = self.level
    --devprint(data_leveler.exp, data_leveler.level)
end

function Mod_Modifier_Leveler:Level(onload)
    --devprint("Mod_Modifier_Leveler:Level", onload)
    self.level = self.level + 1
    if not onload then
        self.exp = self.exp - self.max_exp
        if self.onlevel then
            self.onlevel(self.inst,self.level)
        end
        self.inst:PushEvent("mod_modifier_levelup", self.level)
    end
    self.max_exp = self.levelup_curve(self.level)
    if self.level == self.max_level then
        self.inst:AddTag("max_level")
    end
end

function Mod_Modifier_Leveler:SetLevel(level)
    level = level >= self.max_level and self.max_level or level
    while self.level < level do
        self:Level(true)
    end
end

function Mod_Modifier_Leveler:OnLevelUp(fn)
    self.onlevel = fn
end

function Mod_Modifier_Leveler:LevelCurveFn(fn)
    self.levelup_curve = fn
    self.max_exp = self.levelup_curve(self.level)
end

local tool_actions = {
    HAMMER = 1,
    CHOP = 1,
    DIG = 3,
    MINE = 3,
    NET = 3,
}

function Mod_Modifier_Leveler:ApplyStatsForLevel(level, onload)
    devprint("Mod_Modifier_Leveler:ApplyStatsForLevel", self.inst, level, self.applied_stats, self.stat_modifier * level, self.bad_leveler)
    if self.applied_stats then
        return
    end
    self.applied_stats = true
    if level == 0 then
        return
    end
    local mod_modifier = self.inst.components.mod_modifier
    local modifier = self.stat_modifier * level
    if self.bad_leveler then
        modifier = modifier * -2
    end
    local components = self.inst.components
    local initial_values = components.mod_modifier.initial_values
    if components.finiteuses then
        -- Change the max amount of finiteuses
        local old_percent = components.finiteuses:GetPercent()
        local old_max = components.finiteuses.total
        components.finiteuses:SetMaxUses(old_max + initial_values.finiteuses.total * modifier)
        if not mod_modifier.onloaded or old_percent == 1 then
            components.finiteuses:SetPercent(old_percent)
        end
    end
    if components.fueled then
        local old_current = components.fueled.currentfuel
        local old_max = components.fueled.maxfuel
        local old_percent = components.fueled:GetPercent()
        components.fueled:InitializeFuelLevel(math.max(1, old_max + initial_values.fueled.total * modifier))
        if mod_modifier.onloaded and old_current ~= old_max then
            components.fueled.currentfuel = math.max(1, math.min(old_current, components.fueled.maxfuel))
        elseif mod_modifier.reforged then
            components.fueled:SetPercent(old_percent)
        end
    end
    if components.perishable then
        local old_max = components.perishable.perishtime
        if not mod_modifier.onloaded then
            components.perishable:SetNewMaxPerishTime(old_max + initial_values.perishable.total * modifier)
        else
            components.perishable.perishtime = old_max + initial_values.perishable.total * modifier
        end
    end
    if components.armor then
        local old_current = components.armor.condition
        local old_armor = components.armor.absorb_percent
        local old_max = components.armor.maxcondition
        local old_percent = components.armor:GetPercent()
        -- Only 0.25 * modifier as armor absorption is pretty strong
        if components.armor:IsIndestructible() then
            components.armor:InitIndestructible(old_armor + initial_values.armor.absorb_percent * modifier * 0.25)
        else
            components.armor:InitCondition(old_max + initial_values.armor.total * modifier, old_armor + initial_values.armor.absorb_percent * modifier * 0.25)
        end
        if mod_modifier.onloaded and old_current ~= old_max then
            components.armor:SetCondition(old_current)
        elseif mod_modifier.reforged then
            components.armor:SetPercent(old_percent)
        end
    end
    if components.insulator then
        components.insulator.insulation = components.insulator.insulation + initial_values.insulator.insulation * modifier
    end
    if components.weapon then
        self.old_damage = components.weapon.damage
        local function NewDamage(inst, attacker, target, ...)
            local dmg = FunctionOrValue(self.old_damage, inst, attacker, target, ...)
            -- We want to multiply the damage value by a percentage, so +1
            return dmg * (modifier + 1)
        end
        components.weapon:SetDamage(NewDamage)
        if initial_values.weapon.attackrange then
            local old_attackrange = components.weapon.attackrange
            components.weapon.attackrange = old_attackrange + initial_values.weapon.attackrange * modifier
        end
        if initial_values.weapon.hitrange then
            local old_hitrange = components.weapon.hitrange
            components.weapon.hitrange = old_hitrange + initial_values.weapon.hitrange * modifier
        end
    end
    --Only check backpacks, other types may make problems (see slingshot)
    if components.container and self.inst:HasTag("backpack") and TUNING.MOD_MODIFIER.BACKPACKS ~= 2 then
        self.slots = math.floor(level/2)
        if self.bad_leveler then
            self.slots = self.slots * -1
        end
        local has_space_attribute = table.contains(mod_modifier.attributenumbers, 11)
        -- We don't want to set the new backpack values it it's during the load of the game and if the backpack has also the space modifier, as then it was already loaded during Load() of Mod_Modifier component
        if not (onload and has_space_attribute) and self.slots > 0 then
            local old_count = mod_modifier.count
            if not old_count then
                old_count = containers.params[self.inst.prefab] and #containers.params[self.inst.prefab].widget.slotpos or self.inst.components.container.numslots or 0
            end
            components.container:Close()
            -- The backpack should not get no or negative amount of slots ;)
            mod_modifier.count = math.max(old_count + self.slots, 1)
            mod_modifier:SetBackpackSpace()
            -- Open the backpack again, needs to be delayed by one frame otherwise will not open
            self.inst:DoTaskInTime(0, function()
                local owner = components.inventoryitem:GetGrandOwner()
                if owner then
                    components.container:Open(owner)
                end
            end)
        end
    end
    if components.heater then
        -- If it's both exo and endothermic, it should stay at this temperature
        if not (components.heater.exothermic and components.heater.endothermic) then
            if initial_values.heater.equippedheat then
                local increase = components.heater.exothermic and 1 or -1
                local old_equippedheat = components.heater.equippedheat
                components.heater.equippedheat = old_equippedheat + initial_values.heater.equippedheat * modifier * increase * 0.25 -- *0.25 as heater has a narrower window, we don't want to overheat the person
            end
        end
    end
    if components.equippable then
        if initial_values.equippable.walkspeedmult then
            local old_walkspeedmult = components.equippable.walkspeedmult
            local value = RoundBiasedDown(modifier/2, 2)
            components.equippable.walkspeedmult = old_walkspeedmult + value
            --initial_values.equippable.walkspeedmult * modifier / 2-- probably too strong, gonna go with 1 as base value
        end
    end
    if components.tool then
        for action in pairs(tool_actions) do
            if components.tool:CanDoAction(ACTIONS[action]) then
                local old_effectiveness = components.tool.actions[ACTIONS[action]]
                if initial_values.tool.actions[action] then
                    components.tool:SetAction(ACTIONS[action], old_effectiveness + initial_values.tool.actions[action] * modifier)
                end
            end
        end
    end
    if components.cooldown then
        if initial_values.cooldown.cooldown_duration then
            local old_cooldown_duration = components.cooldown.cooldown_duration
            components.cooldown.cooldown_duration = old_cooldown_duration - initial_values.cooldown.cooldown_duration * modifier
        end
    end
    if components.waterproofer then
        local old_effectiveness = components.waterproofer.effectiveness
        components.waterproofer.effectiveness = old_effectiveness + initial_values.waterproofer.effectiveness * modifier
    end
    if components.planardamage then
        self.old_GetDamagePlanar = components.planardamage.GetDamage
        components.planardamage.GetDamage = function(planardamage, ...)
            local dmg = self.old_GetDamagePlanar(planardamage,...)
            return dmg * (modifier + 1)
        end
    end
    if components.planardefense then
        self.old_GetDefensePlanar = components.planardefense.GetDefense
        components.planardefense.GetDefense = function(planardefense, ...)
            local def = self.old_GetDefensePlanar(planardefense,...)
            return def * (modifier + 1)
        end
    end
    if components.damagereflect then
        self.old_GetReflectedDamage = components.damagereflect.GetReflectedDamage
        components.damagereflect.GetReflectedDamage = function(damagereflect, ...)
            local dmg = self.old_GetReflectedDamage(damagereflect,...)
            return dmg * (modifier + 1)
        end
    end
    if components.preserver then
        self.old_GetPerishRateMultiplier = components.preserver.GetPerishRateMultiplier
        components.preserver.GetPerishRateMultiplier = function(preserver, ...)
            local mult = self.old_GetPerishRateMultiplier(preserver,...)
            return mult * (1 - modifier)
        end
    end
    if components.damagetypebonus then
        self.old_GetBonusDamageTypeBonus = components.damagetypebonus.GetBonus
        components.damagetypebonus.GetBonus = function(damagetypebonus, ...)
            local mult = self.old_GetBonusDamageTypeBonus(damagetypebonus,...)
            return mult > 1 and mult * (modifier + 1) or mult
        end
    end
    if components.damagetyperesist then
        self.old_GetBonusDamageTypeResist = components.damagetyperesist.GetResist
        components.damagetyperesist.GetResist = function(damagetyperesist, ...)
            local mult = self.old_GetBonusDamageTypeResist(damagetyperesist,...)
            return mult > 1 and mult * (modifier + 1) or mult
        end
    end
end

function Mod_Modifier_Leveler:RemoveStats(old_level)
    devprint("Mod_Modifier_Leveler:RemoveStats", self.applied_stats, self.level, self.stat_modifier * self.level, self.bad_leveler)
    local level = old_level or self.level - 1
    if not self.applied_stats then
        return
    end
    self.applied_stats = nil
    if level == 0 then
        return
    end
    local mod_modifier = self.inst.components.mod_modifier
    local modifier = self.stat_modifier * level
    if self.bad_leveler then
        modifier = modifier * -2
    end
    local components = self.inst.components
    local initial_values = components.mod_modifier.initial_values
    if components.finiteuses then
        -- Change the max amount of finiteuses
        local old_percent = components.finiteuses:GetPercent()
        local old_max = components.finiteuses.total
        components.finiteuses:SetMaxUses(old_max - initial_values.finiteuses.total * modifier)
        if not mod_modifier.onloaded or old_percent == 1 then
            components.finiteuses:SetPercent(old_percent)
        end
    end
    if components.fueled then
        local old_current = components.fueled.currentfuel
        local old_max = components.fueled.maxfuel
        local old_percent = components.fueled:GetPercent()
        components.fueled:InitializeFuelLevel(math.max(1, old_max - initial_values.fueled.total * modifier))
        if mod_modifier.onloaded and old_current ~= old_max then
            components.fueled.currentfuel = math.max(1, math.min(old_current, components.fueled.maxfuel))
        elseif mod_modifier.reforged then
            components.fueled:SetPercent(old_percent)
        end
    end
    if components.perishable then
        local old_max = components.perishable.perishtime
        if not mod_modifier.onloaded then
            components.perishable:SetNewMaxPerishTime(old_max - initial_values.perishable.total * modifier)
        else
            components.perishable.perishtime = old_max - initial_values.perishable.total * modifier
        end
    end
    if components.armor then
        local old_current = components.armor.condition
        local old_armor = components.armor.absorb_percent
        local old_max = components.armor.maxcondition
        local old_percent = components.armor:GetPercent()
        if components.armor:IsIndestructible() then
            components.armor:InitCondition(old_armor - initial_values.armor.absorb_percent * modifier)
        else
            components.armor:InitCondition(old_max - initial_values.armor.total * modifier, old_armor - initial_values.armor.absorb_percent * modifier * 0.25)
        end
        if mod_modifier.onloaded and old_current ~= old_max then
            components.armor:SetCondition(old_current)
        elseif mod_modifier.reforged then
            components.armor:SetPercent(old_percent)
        end
    end
    if components.insulator then
        components.insulator.insulation = components.insulator.insulation - initial_values.insulator.insulation * modifier
    end
    if components.weapon then
        if self.old_damage then
            components.weapon:SetDamage(self.old_damage)
        end
        if initial_values.weapon.attackrange then
            local old_attackrange = components.weapon.attackrange
            components.weapon.attackrange = old_attackrange - initial_values.weapon.attackrange * modifier
        end
        if initial_values.weapon.hitrange then
            local old_hitrange = components.weapon.hitrange
            components.weapon.hitrange = old_hitrange - initial_values.weapon.hitrange * modifier
        end
    end
    --Only check backpacks, other types may make problems (see slingshot)
    if components.container and self.inst:HasTag("backpack") then
        if self.slots and self.slots > 0 then
            mod_modifier.count = mod_modifier.count - self.slots
            mod_modifier:SetBackpackSpace()
        end
    end
    if components.heater then
        if not (components.heater.exothermic and components.heater.endothermic) then
            if initial_values.heater.equippedheat then
                local increase = components.heater.exothermic and 1 or -1
                local old_equippedheat = components.heater.equippedheat
                components.heater.equippedheat = old_equippedheat - initial_values.heater.equippedheat * modifier * increase * 0.25 -- *0.25 as heater has a narrower window, we don't want to overheat the person
            end
        end
    end
    if components.equippable then
        if initial_values.equippable.walkspeedmult then
            local old_walkspeedmult = components.equippable.walkspeedmult
            local value = RoundBiasedDown(modifier/2, 2)
            components.equippable.walkspeedmult = old_walkspeedmult - value
        end
    end
    if components.tool then
        for action in pairs(tool_actions) do
            if components.tool:CanDoAction(ACTIONS[action]) then
                local old_effectiveness = components.tool.actions[ACTIONS[action]]
                if initial_values.tool.actions[action] then
                    components.tool:SetAction(ACTIONS[action], old_effectiveness - initial_values.tool.actions[action] * modifier)
                end
            end
        end
    end
    if components.cooldown then
        if initial_values.cooldown.cooldown_duration then
            local old_cooldown_duration = components.cooldown.cooldown_duration
            components.cooldown.cooldown_duration = old_cooldown_duration + initial_values.cooldown.cooldown_duration * modifier
        end
    end
    if components.waterproofer then
        local old_effectiveness = components.waterproofer.effectiveness
        components.waterproofer.effectiveness = old_effectiveness - initial_values.waterproofer.effectiveness * modifier
    end
    if components.planardamage and self.old_GetDamagePlanar then
        components.planardamage.GetDamage = self.old_GetDamagePlanar
    end
    if components.planardefense and self.old_GetDefensePlanar then
        components.planardefense.GetDefense = self.old_GetDefensePlanar
    end
    if components.damagereflect and self.old_GetReflectedDamage then
        components.damagereflect.GetReflectedDamage = self.old_GetReflectedDamage
    end
    if components.preserver and self.old_GetPerishRateMultiplier then
        components.preserver.GetPerishRateMultiplier = self.old_GetPerishRateMultiplier
    end
    if components.damagetypebonus and self.old_GetBonusDamageTypeBonus then
        components.damagetypebonus.GetBonus = self.old_GetBonusDamageTypeBonus
    end
    if components.damagetyperesist and self.old_GetBonusDamageTypeResist then
        components.damagetyperesist.GetResist = self.old_GetBonusDamageTypeResist
    end
end

function Mod_Modifier_Leveler:OnRemoveFromEntity()
    self:RemoveStats(self.level)
    self:RemoveEquippingExp()
    self:RemoveKillExp()
end


return Mod_Modifier_Leveler