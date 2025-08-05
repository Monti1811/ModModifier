local POISON_TIME = 30
local POISON_TICK_TIME = 3
local POISON_CHANCE = 0.20
local SELF_POISON_CHANCE = 0.20
local POISON_CHANCE_PERCENT = math.floor(POISON_CHANCE * 100)

local POISON_DAMAGE_RAMP =
{
    {time = POISON_TIME * 0.2,	fxlevel = 4},
    {time = POISON_TIME * 0.4, 	fxlevel = 3},
    {time = POISON_TIME * 0.6, 	fxlevel = 2},
    {time = POISON_TIME * 0.8, 	fxlevel = 1},
}

local function GetFXLevel(self)
    if not self.modifier_poison_start_time then
        return 0
    else
        local elapsed_time = GetTime() - self.modifier_poison_start_time
        local level = 1
        for i,v in pairs(POISON_DAMAGE_RAMP) do
            if elapsed_time < v.time then
                level = v.fxlevel
            else
                break
            end
        end
        return level
    end
end

local function KillFX(self)
    for k,v in pairs(self.modifier_fxchildren) do
        v:StopBubbles()
        self.modifier_fxchildren[k] = nil
    end
end

local function SpawnFX(self, bad_modifier)
    if not self.modifier_fxchildren then
        self.modifier_fxchildren = {}
    end
    KillFX(self)
    local level = GetFXLevel(self)

    local fx = SpawnPrefab("modifier_poisonbubble_level"..level.."_loop")
    if fx then
        fx.Transform:SetScale(self.Transform:GetScale())
        if bad_modifier then
            fx.AnimState:SetMultColour(1,0.03,0.03,1)
        else
            fx.AnimState:SetMultColour(1,1,1,1)
        end
        self:AddChild(fx)
        fx.Transform:SetPosition(0, 0, 0)
        table.insert(self.modifier_fxchildren, fx)
    end
end

local function OnRemove(inst)
    if inst.modifier_poison then
        inst.modifier_poison:Cancel()
        inst.modifier_poison = nil
    end
    KillFX(inst)
    inst:RemoveEventCallback("onremove", OnRemove)
    inst:RemoveEventCallback("death", OnRemove)
end

local function DoesDamage(data)
    return (data.damageresolved and data.damageresolved > 0) or (data.spdamage and data.spdamage > 0)
end

local function PoisonTarget(data, damage, bad_modifier)
    local target = data.target or data.attacker
    if target and DoesDamage(data) then
        -- Only poison if the target is not currently poisoned
        if target.modifier_poison == nil then
            target.modifier_poison = target:DoPeriodicTask(POISON_TICK_TIME, function()
                if target.components.health and target.components.health.currenthealth > 0 then
                    target.components.health:DoDelta(damage, false, "poison", true, nil, true)
                end
            end)
            target:DoTaskInTime(POISON_TIME, function()
                if target.modifier_poison then
                    target.modifier_poison:Cancel()
                    target.modifier_poison = nil
                end
                KillFX(target)
                target.modifier_poison_start_time = nil
                target:RemoveEventCallback("onremove", OnRemove)
                target:RemoveEventCallback("death", OnRemove)
            end)
            target.modifier_poison_start_time = GetTime()
            target:ListenForEvent("onremove", OnRemove)
            target:ListenForEvent("death", OnRemove)
            SpawnFX(target, bad_modifier)
        end
    end
end

local function AddToxic(self,position,modifier)
    local mod_number = self.numbers[position]

    local function GetEvent()
        local equipment = self.equipment_type or self:GetItemType()
        local weapons = {
            hand_tool = true,
            hand_speed = true,
            hand = true
        }
        return weapons[equipment] and "onhitother" or "attacked"
    end

    local function Poison(_, data)
        if math.random() < POISON_CHANCE then
            PoisonTarget(data, -modifier, mod_number < 3)
        end
    end

    local function PoisonSelf(inst)
        if math.random() < SELF_POISON_CHANCE then
            PoisonTarget({target = inst, damageresolved = 1}, modifier/3, false)
        end
    end

    local function GiveToxic(inst,owner)
        if mod_number == 3 then
            return
        end
        owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
        local event = GetEvent()
        inst:ListenForEvent(event, Poison, owner)
        if mod_number == 1 then
            inst:ListenForEvent(event, PoisonSelf, owner)
        end
    end
    local function TakeToxic(inst,owner)
        if mod_number == 3 then
            return
        end
        owner = owner or inst.components.inventoryitem:GetGrandOwner() or nil
        local event = GetEvent()
        inst:RemoveEventCallback(event, Poison, owner)
        if mod_number == 1 then
            inst:RemoveEventCallback(event, PoisonSelf, owner)
        end
    end
    self.inst.mod_modifier_equipfn[position] = GiveToxic
    self.inst.mod_modifier_unequipfn[position] = TakeToxic

    local owner = self.inst.components.inventoryitem:GetGrandOwner()
    if self.inst.components.equippable.isequipped == true and owner ~= nil then
        GiveToxic(self.inst,owner)
    end
    self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.TOXIC,tostring(math.floor(modifier * 10)), POISON_CHANCE_PERCENT)
end

return AddToxic