local dodge_cooldowns = {
    30,
    30,
    30,
    25,
    20,
    15,
    12,
    7,
    5,
}

local function GetMin(tab)
    local min = 31
    for _, val in ipairs(tab) do
        if val < min then
            min = val
        end
    end
    return min
end

local function AddDodge(self,position,modifier)

    local mod_number = self.numbers[position]
    local had_dodge = true

    local old_attackdodger

    local function AddKnockback(owner, attacker, chance)
        devprint("AddKnockback", owner, attacker, chance)
        local negative = chance < 0
        if negative and math.random() < -chance then
            if owner ~= nil and owner.components.inventory ~= nil and not owner:HasTag("fat_gang") and
                    not owner:HasTag("foodknockbackimmune") and
                    not (owner.components.rider ~= nil and owner.components.rider:IsRiding()) and
                    --Don't knockback if you wear marble
                    (
                            owner.components.inventory:GetEquippedItem(EQUIPSLOTS.BODY) == nil or not owner.components.inventory:GetEquippedItem(EQUIPSLOTS.BODY):HasTag("marble") and not owner.components.inventory:GetEquippedItem(EQUIPSLOTS.BODY):HasTag("knockback_protection")
                    ) then
                owner:PushEvent("knockback", { knocker = attacker, radius = 150, strengthmult = 1 })
                return true
            end
        end
        return false
    end

    local function AddKnockbackOrDodge(owner, attacker)
        local chance = owner.components.attackdodger.externaldodgeadditives:Get()
        devprint("AddKnockbackOrDodge", owner, attacker, chance)
        if AddKnockback(owner, attacker, chance) then
            return false
        end
        return math.random() < chance
    end

    -- TODO: maybe only add dodge if player didn't have attackdodger
    local function GiveDodge(inst,owner)
        owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
        if owner ~= nil then
            local attackdodger = owner.components.attackdodger
            old_attackdodger = attackdodger
            if attackdodger == nil then
                attackdodger = owner:AddComponent("attackdodger")
                had_dodge = false
            end
            if attackdodger.mod_modifier_stack == nil then
                attackdodger.mod_modifier_stack = 1
            else
                attackdodger.mod_modifier_stack = attackdodger.mod_modifier_stack + 1
            end
            if attackdodger.mod_modifier_cooldowns == nil then
                attackdodger.mod_modifier_cooldowns = {}
            end
            table.insert(attackdodger.mod_modifier_cooldowns, dodge_cooldowns[mod_number])

            attackdodger.externaldodgeadditives:SetModifier(self.inst, modifier,"mod_modifier_"..self.inst.prefab..position)
            local cooldowntime = attackdodger.cooldowntime
            if cooldowntime and dodge_cooldowns[mod_number] < cooldowntime then
                attackdodger:SetCooldownTime(dodge_cooldowns[mod_number])
            end
            if not had_dodge then
                attackdodger:SetCanDodgeFn(AddKnockbackOrDodge)
                attackdodger:SetCooldownTime(dodge_cooldowns[mod_number])
                attackdodger:SetOnDodgeFn(function()
                    local fx = SpawnPrefab("weregoose_transform_fx")
                    fx.Transform:SetPosition(owner.Transform:GetWorldPosition())
                    fx.Transform:SetScale(1.3, 1.3, 1.3)
                end)
            end
        end
    end
    local function TakeDodge(inst,owner)
        owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
        if owner ~= nil then
            local attackdodger = owner.components.attackdodger
            if attackdodger ~= nil and attackdodger.mod_modifier_stack then
                attackdodger.mod_modifier_stack = attackdodger.mod_modifier_stack - 1
                if attackdodger.mod_modifier_stack > 0 then
                    attackdodger.externaldodgeadditives:RemoveModifier(self.inst,"mod_modifier_"..self.inst.prefab..position)
                    RemoveByValue(attackdodger.mod_modifier_cooldowns, dodge_cooldowns[mod_number])
                    if dodge_cooldowns[mod_number] == attackdodger.cooldowntime then
                        attackdodger:SetCooldownTime(GetMin(attackdodger.mod_modifier_cooldowns))
                    end
                else
                    if old_attackdodger then
                        attackdodger = old_attackdodger
                    else
                        owner:RemoveComponent("attackdodger")
                    end
                end
            end
        end
    end
    if modifier ~= 0 then
        self.inst.mod_modifier_equipfn[position] = GiveDodge
        self.inst.mod_modifier_unequipfn[position] = TakeDodge

        local owner = self.inst.components.inventoryitem:GetGrandOwner()
        if self.inst.components.equippable.isequipped == true and owner ~= nil then
            GiveDodge(self.inst,owner)
        end
    end
    self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.DODGE,tostring(math.floor(modifier * 100)))
end

return AddDodge