local function AddPreFn(tab, fn, pre_fn)
    local old_fn = tab[fn]
    tab[fn] = function(...)
        if not pre_fn(...) then
            return
        end
        return old_fn(...)
    end
end

local function AddPostFn(tab, fn, post_fn)
    local old_fn = tab[fn]
    tab[fn] = function(...)
        local res = old_fn(...)
        return post_fn(res, ...)
    end
end

local function Scale(inst, scale)
    inst.Transform:SetScale(scale,scale,scale)
end

local function RemoveLoot(enemy, tab)
    local lootdropper = enemy.components.lootdropper
    for _, prefab in ipairs(tab) do
        table.removearrayvalue(lootdropper.loot, prefab)
    end
end


local function RemoveLootTableVal(enemy, tab, only_one)
    local lootdropper = enemy.components.lootdropper
    if lootdropper == nil then return end
    local old_GenerateLoot = lootdropper.GenerateLoot
    lootdropper.GenerateLoot = function(self, ...)
        local loot = old_GenerateLoot(self, ...)
        for _, prefab in ipairs(tab) do
            if only_one then
                table.removearrayvalue(loot, prefab)
            else
                while table.contains(loot, prefab) do
                    table.removearrayvalue(loot, prefab)
                end
            end
        end
        return loot
    end
end

local function RemoveLootSafe(enemy, tab, only_one)
    if LootTables[enemy.prefab] ~= nil then
        RemoveLootTableVal(enemy, tab, only_one)
    elseif enemy.components.lootdropper and enemy.components.lootdropper.loot then
        RemoveLoot(enemy, tab)
    end
end

local function ReplaceDoAttack(enemy)
    --[[local function PreAttack(res, self, targ)
        local t = targ or self.target
        if t and t:HasTag("enemy_ally") then
            return false
        end
    end
    AddPreFn(enemy.components.combat, "DoAttack", PreAttack)]]
    local old_DoAttack = enemy.components.combat.DoAttack
    enemy.components.combat.DoAttack = function(self, targ, ...)
        local t = targ or self.target
        if t and t:HasTag("enemy_ally") then
            return
        end
        return old_DoAttack(self, targ, ...)
    end
end


local function lightninggoat(enemy)
    enemy:PushEvent("lightningstrike")
end

local function daywalker(enemy)
    Scale(enemy, 0.7)
    enemy:ListenForEvent("minhealth", function()
        if not POPULATING then
            enemy:DoTaskInTime(2, function()
                SpawnPrefab("shadow_puff_large_front").Transform:SetPosition(enemy:GetPosition():Get())
                enemy:Remove()
            end)
        end
    end)
    enemy.components.health:SetMaxHealth(4000)
end

local function deerclops(enemy)
    Scale(enemy, 0.8)
    RemoveLootSafe(enemy, {"deerclops_eyeball", "chesspiece_deerclops_sketch"})
    --enemy.components.combat:SetDefaultDamage(150)
end

local function bearger(enemy)
    Scale(enemy, 0.7)
    enemy:DoTaskInTime(0, function()
        enemy:RemoveTag("hibernation")
    end)
    if enemy.worldstatewatching and enemy.worldstatewatching.season then
        enemy:StopWatchingWorldState("season",enemy.worldstatewatching.season[1])
    end
    enemy.components.sleeper:SetSleepTest(function() return false end)
    RemoveLootSafe(enemy, {"bearger_fur", "chesspiece_bearger_sketch"})
    table.insert(enemy.components.groundpounder.noTags, "enemy_ally")
    enemy.components.health:SetMaxHealth(4000)
    if enemy.components.timer:TimerExists("Yawn") then
        enemy.components.timer:SetTimeLeft("Yawn", 10000000)
    else
        enemy.components.timer:StartTimer("Yawn", 10000000)
    end
end

local function moose(enemy)
    Scale(enemy, 0.7)
    if enemy.worldstatewatching and enemy.worldstatewatching.isspring then
        enemy:StopWatchingWorldState("ispring",enemy.worldstatewatching.isspring[1])
    end
    if enemy.shouldGoAway then
        enemy.shouldGoAway = nil
    end
end

local function dragonfly(enemy)
    Scale(enemy, 0.7)
    RemoveLootSafe(enemy, {"lavae_egg", "dragon_scales", "orangegem", "yellowgem", "greengem", "dragonflyfurnace_blueprint", "chesspiece_dragonfly_sketch",})
    enemy:DoTaskInTime(2,function()
        for _, node in ipairs(enemy.brain.bt.root.children) do
            --Stop dragonfly from leaving fight
            if node.name == "Parallel" and node.children[1].name == "Reset Fight" then
                node.children[1].fn = function() return false end
            end
            --Stop dragonfly from spawning lavae
            if node.name == "Parallel" and node.children[1].name == "Spawn Lavae" then
                node.children[1].fn = function() return false end
            end
        end
    end)
    table.insert(enemy.components.groundpounder.noTags, "enemy_ally")

    enemy.components.health:SetMaxHealth(4000)
end

local function beequeen(enemy)
    Scale(enemy, 0.8)
    RemoveLootSafe(enemy, {"royal_jelly", "hivehat", "bundlewrap_blueprint", "chesspiece_beequeen_sketch",})
    enemy:DoTaskInTime(2,function()
        local flee_node
        local pos
        if enemy.brain then
            for i,node in ipairs(enemy.brain.bt.root.children) do
                if node.name == "FaceEntity" then
                    pos = i+1
                    flee_node = enemy.brain.bt.root.children[pos] and enemy.brain.bt.root.children[pos].children[1]
                end
            end
        end
        if flee_node then
            table.remove(enemy.brain.bt.root.children[pos].children, 1)
        end
    end)

    enemy.components.health:SetMaxHealth(4000)
end

local function minotaur(enemy)
    Scale(enemy, 0.7)
    RemoveLootSafe(enemy, {"minotaurhorn", "chesspiece_minotaur_sketch",})
    local function OnDeath()
        TheWorld:DoTaskInTime(0,function()
            if enemy:IsValid() then
                local pos = enemy:GetPosition()
                local minotaurchest = TheSim:FindEntities(pos.x,pos.y,pos.z,3, {"CLASSIFIED"})
                for _,v in ipairs(minotaurchest) do
                    if v.prefab == "minotaurchestspawner" and v:IsValid() then
                        v:Remove()
                    end
                end
            end
        end)
    end
    enemy:ListenForEvent("death",OnDeath)
    enemy.components.health:SetMaxHealth(5000)
end

local function alterguardian_phase1(enemy)
    Scale(enemy, 0.8)
    enemy.event_listeners["phasetransition"] = nil
    enemy.event_listening["phasetransition"] = nil
    enemy.components.health:SetMaxHealth(4000)
end

local function alterguardian_phase2(enemy)
    Scale(enemy, 0.8)
    enemy.event_listeners["phasetransition"] = nil
    enemy.event_listening["phasetransition"] = nil
    enemy.components.health:SetMaxHealth(4000)
    ReplaceDoAttack(enemy)
end

local function alterguardian_phase3(enemy)
    --TODO: Laser attacks other enemies
    Scale(enemy, 0.8)
    RemoveLootSafe(enemy, {"alterguardianhatshard", "chesspiece_guardianphase3_sketch", "moonglass_charged",})
    enemy.event_listeners["phasetransition"] = nil
    enemy.event_listening["phasetransition"] = nil
    enemy.components.health:SetMaxHealth(4000)
    enemy:ListenForEvent("death", function()
        enemy:DoTaskInTime(0, function()
            if enemy:IsValid() then
                local pos = enemy:GetPosition()
                local orb = TheSim:FindEntities(pos.x,pos.y,pos.z,3)
                for _,v in ipairs(orb) do
                    if v.prefab == "alterguardian_phase3deadorb" and v:IsValid() then
                        v:Remove()
                    end
                end
            end
        end)
    end)
end

local function OnDeathMonkey(inst)
    local pos = inst:GetPosition()
    TheWorld:DoTaskInTime(0, function()
        local ents = TheSim:FindEntities(pos.x, pos.y, pos.z, 3, { "monkey_token" }, nil, nil)
        if ents[1] and ents[1].prefab == "cursed_monkey_token" then
            ents[1]:Remove()
        end
    end)
end

local function powder_monkey(enemy)
    enemy:ListenForEvent("death", OnDeathMonkey)
end

local function prime_mate(enemy)
    local oar = SpawnPrefab("oar_monkey")
    oar:AddTag("personal_possession")
    enemy.components.inventory:GiveItem(oar)
    enemy.components.inventory:Equip(oar)
    enemy:ListenForEvent("death", OnDeathMonkey)
end

local function frogking(enemy)
    Scale(enemy, 0.5)
    enemy.components.health:SetMaxHealth(4000)
    table.insert(enemy.components.groundpounder.noTags, "enemy_ally")
end

local function chester_boss(enemy)
    Scale(enemy, 0.7)
    enemy.components.health:SetMaxHealth(400)
    table.insert(enemy.components.groundpounder.noTags, "enemy_ally")
    -- Remove nightmarechester_eyebone from the possible loot
    enemy:ListenForEvent("death", function()
        TheWorld:DoTaskInTime(0, function()
            if enemy:IsValid() then
                local pos = enemy:GetPosition()
                local minotaurchest = TheSim:FindEntities(pos.x,pos.y,pos.z,3, {"nightmarechester_eyebone"})
                for _,v in ipairs(minotaurchest) do
                    if v.prefab == "nightmarechester_eyebone" and v:IsValid() then
                        v:Remove()
                    end
                end
            end
        end)
    end)
end

local function glommer_boss(enemy)
    Scale(enemy, 0.7)
    enemy.components.health:SetMaxHealth(400)
    -- Remove glommerfuelmachine_item from the possible loot
    enemy:ListenForEvent("death", function()
        TheWorld:DoTaskInTime(0, function()
            if enemy:IsValid() then
                local pos = enemy:GetPosition()
                local minotaurchest = TheSim:FindEntities(pos.x,pos.y,pos.z,3, {"godly_item", "glommerfuelmachine"})
                for _,v in ipairs(minotaurchest) do
                    if v.prefab == "glommerfuelmachine_item" and v:IsValid() then
                        v:Remove()
                    end
                end
            end
        end)
    end)
end

local function hoodedwidow(enemy)
    Scale(enemy, 0.8)
    enemy.components.health:SetMaxHealth(4000)
    RemoveLootSafe(enemy, {"widowsgrasp", "widowshead"})
end


local function rook(enemy)
    ReplaceDoAttack(enemy)
end

local function moonmaw_dragonfly(enemy)
    Scale(enemy, 0.8)
    enemy.components.health:SetMaxHealth(4000)
end

local function moonpig(enemy)
    enemy:DoTaskInTime(2,function()
        for _, node in ipairs(enemy.brain.bt.root.children) do
            --Stop werepigs from dying
            if node.name == "Parallel" and node.children[1].name == "Lost Moonbase" then
                node.children[1].fn = function() return false end
            end
            --Stop werepigs from petrifying
            if node.name == "Parallel" and node.children[1].name == "Petrify" then
                node.children[1].fn = function() return false end
            end
            --Stop werepigs from attacking moon base
            if node.name == "Parallel" and node.children[1].name == "MoonCharge" then
                node.children[1].fn = function() return false end
            end
        end
    end)
end

local function mossling(enemy)
    enemy.mother_dead = true
    if enemy.components.herdmember.task then
        enemy.components.herdmember.task:Cancel()
        enemy.components.herdmember.task = nil
    end
    if enemy.worldstatewatching and enemy.worldstatewatching.isspring then
        enemy:StopWatchingWorldState("ispring",enemy.worldstatewatching.isspring[1])
    end
    if enemy.shouldGoAway then
        enemy.shouldGoAway = nil
    end
end

local function lavae(enemy)
    enemy:DoTaskInTime(2,function()
        for _, node in ipairs(enemy.brain.bt.root.children) do
            --Stop lavae from going home
            if node.name == "Parallel" and node.children[1].name == "Reset Fight" then
                node.children[1].fn = function() return false end
            end
        end
    end)
    enemy.components.combat:SetKeepTargetFunction(function(inst, target)
        return inst.components.combat:CanTarget(target) and target:HasTag("player")
    end)
    enemy.components.combat:SetRetargetFunction(3, function(inst)
        return FindEntity(
                inst, TUNING.HOUND_TARGET_DIST,
                function(guy)
                    return inst.components.combat:CanTarget(guy)
                end, { "player" }) or nil
    end)
    if enemy.components.timer:TimerExists("selfdestruct") then
        enemy.components.timer:SetTimeLeft("selfdestruct", 10000000)
    else
        enemy.components.timer:StartTimer("selfdestruct", 10000000)
    end
end

local function monkey(enemy)
    enemy:PushEvent("ms_forcenightmarestate", { duration = 10000000 })
end

local function mermguard(enemy)
    -- Upgrade as if mermking is there
    local guard_on_mermking_created_anywhere_fn = enemy.event_listening["onmermkingcreated_anywhere"][TheWorld][1]
    if guard_on_mermking_created_anywhere_fn then
        guard_on_mermking_created_anywhere_fn()
    end
    TheWorld.event_listeners["onmermkingcreated_anywhere"][enemy] = nil
    TheWorld.event_listeners["onmermkingdestroyed_anywhere"][enemy] = nil
    enemy.event_listening["onmermkingcreated_anywhere"][TheWorld] = nil
    enemy.event_listening["onmermkingdestroyed_anywhere"][TheWorld] = nil
    for task in pairs(enemy.pendingtasks) do
        if task.period == 0 then
            task:Cancel()
        end
    end
end

local function shadowthrall_mouth(enemy)
    enemy:DoTaskInTime(2,function()
        for _, node in ipairs(enemy.brain.bt.root.children) do
            --Remove automatic stealthing
            if node.name == "Sequence" and node.children[1].name == "combatstealth" then
                node.children[1].fn = function() return false end
            end
        end
        enemy.sg:GoToState("idle")
    end)
end

local function daywalker2(enemy)
    enemy.OnItemUsed = function() return true  end
    enemy:DoTaskInTime(0, function()
        enemy:SetEquip("swing", "object")
        enemy:SetEquip("tackle", "spike")
        enemy:SetEquip("cannon", "cannon")
    end)
    daywalker(enemy)
end

local function worm_boss(enemy)
    Scale(enemy, 0.8)
    enemy.components.health:SetMaxHealth(4000)
end

local function alterguardian_phase1_lunarrift(enemy)
    Scale(enemy, 0.7)
    enemy:ListenForEvent("minhealth", function()
        if not POPULATING then
            enemy:DoTaskInTime(2, function()
                SpawnPrefab("shadow_puff_large_front").Transform:SetPosition(enemy:GetPosition():Get())
                enemy:Remove()
            end)
        end
    end)
    enemy.components.health:SetMaxHealth(4000)
    enemy.event_listeners["phasetransition"] = nil
    enemy.event_listening["phasetransition"] = nil
end

return {
    lightninggoat = lightninggoat,
    daywalker = daywalker,
    deerclops = deerclops,
    bearger = bearger,
    dragonfly = dragonfly,
    moose = moose,
    beequeen = beequeen,
    minotaur = minotaur,
    alterguardian_phase1 = alterguardian_phase1,
    alterguardian_phase2 = alterguardian_phase2,
    alterguardian_phase3 = alterguardian_phase3,
    powder_monkey = powder_monkey,
    prime_mate = prime_mate,
    frogking = frogking,
    chester_boss = chester_boss,
    glommer_boss = glommer_boss,
    hoodedwidow = hoodedwidow,
    rook = rook,
    moonmaw_dragonfly = moonmaw_dragonfly,
    moonpig = moonpig,
    mossling = mossling,
    lavae = lavae,
    monkey = monkey,
    mermguard_lunar = mermguard,
    mermguard_shadow = mermguard,
    shadowthrall_mouth = shadowthrall_mouth,
    daywalker2 = daywalker2,
    worm_boss = worm_boss,
    alterguardian_phase1_lunarrift = alterguardian_phase1_lunarrift,
}