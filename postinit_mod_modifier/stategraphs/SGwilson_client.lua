-------------------------------------------Stategraph changes-------------------------------

--Used to change the attack speed of weapons with efficiency attribute
AddStategraphPostInit("wilson_client", function(sg)
    local _attack = sg.states["attack"]
    local _onenter = _attack.onenter
    _attack.onenter = function(inst,...)
        _onenter(inst,...)
        local weapon = inst.replica.inventory and inst.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
        --devprint("on enter attack state", weapon, weapon and weapon.attack_speed_mod)
        if weapon and weapon:HasTag("faster_attacker") and weapon.replica.mod_modifier and weapon.replica.mod_modifier._attackspeed then
            local speed = weapon.replica.mod_modifier._attackspeed:value()
            --devprint("attack state", speed, inst.sg.timeout, (inst.sg.timeout or 0.5)/speed)
            inst.anim_speed_changed = true
            inst.sg:SetTimeout((inst.sg.timeout or 0.5)/speed)
            inst.AnimState:SetDeltaTimeMultiplier(speed)
            for _, v in pairs(_attack.timeline) do
                v.time = v.time/speed
            end
        end
        return
    end
    local _onexit = _attack.onexit
    _attack.onexit = function(inst,...)
        if inst.anim_speed_changed then
            inst.AnimState:SetDeltaTimeMultiplier(1)
            inst.anim_speed_changed = nil
        end
        local weapon = inst.replica.inventory and inst.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
        if weapon and weapon:HasTag("faster_attacker") and weapon.replica.mod_modifier and weapon.replica.mod_modifier._attackspeed then
            local speed = weapon.replica.mod_modifier._attackspeed:value()
            for _, v in pairs(_attack.timeline) do
                v.time = v.time*speed
            end
        end
        return _onexit(inst,...)
    end
end)