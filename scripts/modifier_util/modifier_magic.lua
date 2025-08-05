local function UseUses(inst,use)
    use = use or 0.1
    local components = {"finiteuses","fueled","perishable","armor"}
    for k,v in ipairs(components) do
        if inst.components[v] then
            local percent = inst.components[v]:GetPercent()
            inst.components[v]:SetPercent(math.max(0,percent-use))
            break
        end
    end
end

local function ReticuleTargetFn(radius)
    local player = ThePlayer
    local ground = TheWorld.Map
    local pos = Vector3()
    --Cast range is 8, leave room for error
    --4 is the aoe range
    --Walk a tiny distance into healing range
    for r = radius, 0, -.25 do
        pos.x, pos.y, pos.z = player.entity:LocalToWorldSpace(r, 0, 0)
        if ground:IsPassableAtPoint(pos:Get()) and not ground:IsGroundTargetBlocked(pos) then
            return pos
        end
    end
    return pos
end

--------------------------------------------------------------------------------------

local function makefire(inst,target)
    if target == nil then return end
    target.components.burnable:Ignite()
    inst:UseUses(0.2) --20%
    local caster = inst.components.inventoryitem.owner
    if caster ~= nil and caster.components.sanity ~= nil then
        caster.components.sanity:DoDelta(-TUNING.SANITY_MEDLARGE)
    end
end

local function CanSetOnFire(caster,target,pos)
    if target and target.components.burnable then
        return true
    end
    return false
end

local function AddSpellFire(inst,pos)
    inst:AddComponent("spellcaster")
    inst.components.spellcaster:SetSpellFn(makefire)
    inst.components.spellcaster.canuseontargets = true
    --inst.components.spellcaster.canuseonpoint_water = true
    inst.components.spellcaster:SetCanCastFn(CanSetOnFire)
    inst.UseUses = UseUses
    inst.mod_modifier_equipfn[pos] = function(inst,owner)
        local function DoRandomizedSpell(inst)
            if inst.randomized_spell ~= nil then
                inst.randomized_spell:Cancel()
                inst.randomized_spell = nil
            end
            if inst.components.inventoryitem and
                    inst.components.inventoryitem:IsHeldBy(owner) and
                    inst.components.equippable:IsEquipped() then
                local target = FindEntity(inst, 20, nil, {"canlight"}, nil, nil) or owner
                makefire(inst,target)
                inst.randomized_spell = inst:DoTaskInTime(math.random(20,80),DoRandomizedSpell)
            end
        end
        inst.randomized_spell = inst:DoTaskInTime(math.random(20,80),DoRandomizedSpell)
    end
    inst.mod_modifier_unequipfn[pos] = function(inst,owner)
        if inst.randomized_spell ~= nil then
            inst.randomized_spell:Cancel()
            inst.randomized_spell = nil
        end
    end
end

--------------------------------------------------------------------------------------
require "prefabs/telebase"

local function getrandomposition(caster, teleportee, target_in_ocean)
    if target_in_ocean then
        local pt = TheWorld.Map:FindRandomPointInOcean(20)
        if pt ~= nil then
            return pt
        end
        local from_pt = teleportee:GetPosition()
        local offset = FindSwimmableOffset(from_pt, math.random() * 2 * PI, 90, 16)
                        or FindSwimmableOffset(from_pt, math.random() * 2 * PI, 60, 16)
                        or FindSwimmableOffset(from_pt, math.random() * 2 * PI, 30, 16)
                        or FindSwimmableOffset(from_pt, math.random() * 2 * PI, 15, 16)
        if offset ~= nil then
            return from_pt + offset
        end
        return teleportee:GetPosition()
    else
        local centers = {}
        for i, node in ipairs(TheWorld.topology.nodes) do
            if TheWorld.Map:IsPassableAtPoint(node.x, 0, node.y) and node.type ~= NODE_TYPE.SeparatedRoom then
                table.insert(centers, {x = node.x, z = node.y})
            end
        end
        if #centers > 0 then
            local pos = centers[math.random(#centers)]
            return Point(pos.x, 0, pos.z)
        else
            return caster:GetPosition()
        end
    end
end

local function teleport_end(teleportee, locpos, loctarget, staff)
    if loctarget ~= nil and loctarget:IsValid() and loctarget.onteleto ~= nil then
        loctarget:onteleto()
    end

    if teleportee.components.inventory ~= nil and teleportee.components.inventory:IsHeavyLifting() then
        teleportee.components.inventory:DropItem(
            teleportee.components.inventory:Unequip(EQUIPSLOTS.BODY),
            true,
            true
        )
    end

    --#v2c hacky way to prevent lightning from igniting us
    local preventburning = teleportee.components.burnable ~= nil and not teleportee.components.burnable.burning
    if preventburning then
        teleportee.components.burnable.burning = true
    end
    TheWorld:PushEvent("ms_sendlightningstrike", locpos)
    if preventburning then
        teleportee.components.burnable.burning = false
    end

    if teleportee:HasTag("player") then
        teleportee.sg.statemem.teleport_task = nil
        teleportee.sg:GoToState(teleportee:HasTag("playerghost") and "appear" or "wakeup")
        teleportee.SoundEmitter:PlaySound(staff.skin_castsound or "dontstarve/common/staffteleport")
    else
        teleportee:Show()
        if teleportee.DynamicShadow ~= nil then
            teleportee.DynamicShadow:Enable(true)
        end
        if teleportee.components.health ~= nil then
            teleportee.components.health:SetInvincible(false)
        end
        teleportee:PushEvent("teleported")
    end
end

local function teleport_continue(teleportee, locpos, loctarget, staff)
    if teleportee.Physics ~= nil then
        teleportee.Physics:Teleport(locpos.x, 0, locpos.z)
    else
        teleportee.Transform:SetPosition(locpos.x, 0, locpos.z)
    end

    if teleportee:HasTag("player") then
        teleportee:SnapCamera()
        teleportee:ScreenFade(true, 1)
        teleportee.sg.statemem.teleport_task = teleportee:DoTaskInTime(1, teleport_end, locpos, loctarget, staff)
    else
        teleport_end(teleportee, locpos, loctarget, staff)
    end
end

local function teleport_start(teleportee, staff, caster, loctarget, target_in_ocean)
    local ground = TheWorld

    --V2C: Gotta do this RIGHT AWAY in case anything happens to loctarget or caster
    local locpos = teleportee.components.teleportedoverride ~= nil and teleportee.components.teleportedoverride:GetDestPosition()
                or loctarget == nil and getrandomposition(caster, teleportee, target_in_ocean)
                or loctarget.teletopos ~= nil and loctarget:teletopos()
                or loctarget:GetPosition()

    if teleportee.components.locomotor ~= nil then
        teleportee.components.locomotor:StopMoving()
    end

    staff:UseUses(0.4)

    if ground:HasTag("cave") then
        -- There's a roof over your head, magic lightning can't strike!
        ground:PushEvent("ms_miniquake", { rad = 3, num = 5, duration = 1.5, target = teleportee })
        return
    end

    local isplayer = teleportee:HasTag("player")
    if isplayer then
        teleportee.sg:GoToState("forcetele")
    else
        if teleportee.components.health ~= nil then
            teleportee.components.health:SetInvincible(true)
        end
        if teleportee.DynamicShadow ~= nil then
            teleportee.DynamicShadow:Enable(false)
        end
        teleportee:Hide()
    end

    local preventburning = teleportee.components.burnable ~= nil and not teleportee.components.burnable.burning
    if preventburning then
        teleportee.components.burnable.burning = true
    end
    ground:PushEvent("ms_sendlightningstrike", teleportee:GetPosition())
    if preventburning then
        teleportee.components.burnable.burning = false
    end

    if caster ~= nil then
        if caster.components.staffsanity then
            caster.components.staffsanity:DoCastingDelta(-TUNING.SANITY_HUGE)
        elseif caster.components.sanity ~= nil then
            caster.components.sanity:DoDelta(-TUNING.SANITY_HUGE)
        end
    end

    ground:PushEvent("ms_deltamoisture", TUNING.TELESTAFF_MOISTURE)

    if isplayer then
        teleportee.sg.statemem.teleport_task = teleportee:DoTaskInTime(3, teleport_continue, locpos, loctarget, staff)
    else
        teleport_continue(teleportee, locpos, loctarget, staff)
    end
end

local function teleport_func(inst, target)
    local caster = inst.components.inventoryitem.owner or target
    if target == nil then
        target = caster
    end
    if target == nil or not inst:IsValid() then return end
    local x, y, z = target.Transform:GetWorldPosition()
    local target_in_ocean = target.components.locomotor ~= nil and target.components.locomotor:IsAquatic()

    local loctarget = target.components.minigame_participator ~= nil and target.components.minigame_participator:GetMinigame()
                        or target.components.teleportedoverride ~= nil and target.components.teleportedoverride:GetDestTarget()
                        or target.components.hitchable ~= nil and target:HasTag("hitched") and target.components.hitchable.hitched
                        or nil

    teleport_start(target, inst, caster, loctarget, target_in_ocean)
end

local function AddSpellTeleport(inst,pos)
    inst:AddComponent("spellcaster")
    inst.components.spellcaster:SetSpellFn(teleport_func)
    inst.components.spellcaster.canuseontargets = true
    inst.components.spellcaster.canusefrominventory = true
    inst.components.spellcaster.canonlyuseonlocomotorspvp = true
    inst.UseUses = UseUses
    inst.mod_modifier_equipfn[pos] = function(inst,owner)
        local function DoRandomizedSpell(inst)
            if inst.randomized_spell ~= nil then
                inst.randomized_spell:Cancel()
                inst.randomized_spell = nil
            end
            if inst.components.inventoryitem and
                    inst.components.inventoryitem:IsHeldBy(owner) and
                    inst.components.equippable:IsEquipped() then

                teleport_func(inst)
                inst.randomized_spell = inst:DoTaskInTime(math.random(40,160),DoRandomizedSpell)
            end
        end
        inst.randomized_spell = inst:DoTaskInTime(math.random(40,160),DoRandomizedSpell)
    end
    inst.mod_modifier_unequipfn[pos] = function(inst,owner)
        if inst.randomized_spell ~= nil then
            inst.randomized_spell:Cancel()
            inst.randomized_spell = nil
        end
    end
end

--------------------------------------------------------------------------------------

local function createlight(staff, target, pos)
    if pos == nil then
        return
    end
    local prefab = (TheWorld.state.season == "winter" or TheWorld.state.season == "spring") and "stafflight" or "staffcoldlight"
    local light = SpawnPrefab(prefab)
    light.Transform:SetPosition(pos:Get())
    staff:UseUses(0.4) --40%

    local caster = staff.components.inventoryitem.owner
    if caster ~= nil then
        if caster.components.staffsanity then
            caster.components.staffsanity:DoCastingDelta(-TUNING.SANITY_MEDLARGE)
        elseif caster.components.sanity ~= nil then
            caster.components.sanity:DoDelta(-TUNING.SANITY_MEDLARGE)
        end
    end
end

local function AddSpellLight(inst)
    inst:AddComponent("spellcaster")
    inst.components.spellcaster:SetSpellFn(createlight)
    inst.components.spellcaster.canuseonpoint = true
    inst.components.spellcaster.canuseonpoint_water = true
    inst.UseUses = UseUses
end

--------------------------------------------------------------------------------------

local function AddReticuleHeal(inst)
    devprint("AddReticuleHeal",inst)
    if inst.components.mod_modifier_aoetargeting then
        inst.components.mod_modifier_aoetargeting.range = 15
        inst.components.mod_modifier_aoetargeting.reticule.reticuleprefab = "reticuleaoe"
        --inst.components.mod_modifier_aoetargeting.reticule.pingprefab = "reticuleaoeping"
        --inst.components.mod_modifier_aoetargeting.reticule.targetfn = ReticuleTargetFn
        inst.components.mod_modifier_aoetargeting.reticule.validcolour = { 0, 1, .5, 1 }
        inst.components.mod_modifier_aoetargeting.reticule.invalidcolour = { 0, .4, 0, 1 }
        inst.components.mod_modifier_aoetargeting.reticule.ease = true
        inst.components.mod_modifier_aoetargeting.reticule.mouseenabled = true
        inst.components.mod_modifier_aoetargeting.reticule.scale = 2.6
    end
end

local function SpawnHeart(inst,target)
    local pos = target and target:GetPosition() or Vector3(0,0,0)
    local fx = SpawnPrefab("battlesong_healthgain_fx")
    fx.Transform:SetPosition(pos:Get())
end

local function healSpell(inst, target)
    if target and target.components.health then
        SpawnHeart(inst,target)
        inst:DoTaskInTime(0.4,SpawnHeart,target)
        inst:DoTaskInTime(0.8,SpawnHeart,target)
        target.components.health:DoDelta(30)
    end
end

local function aoeSpell(inst, pos)
    local ents = TheSim:FindEntities(pos.x, pos.y, pos.z, 8, {"player"})
    for k, v in pairs(ents) do
        healSpell(inst, v)
    end
end

local function HealPlayers(inst,doer,pos)
    if pos == nil then
        return
    end
    aoeSpell(inst, pos)
    inst:UseUses(0.2)
end

local function AddSpellHeal(inst)
    if TUNING.MOD_MODIFIER.RETICULE and inst.components.mod_modifier_aoetargeting then
        --Add the reticule to server and client
        AddReticuleHeal(inst)
        inst.replica.mod_modifier._reticule:set("SpellHeal")
        inst:AddTag("reticule_targeting")
        inst.components.mod_modifier_aoetargeting:SetEnabled(true)
    end
    inst:AddComponent("aoespell")
    inst.components.aoespell:SetSpellFn(HealPlayers)
    inst.UseUses = UseUses
end

--------------------------------------------------------------------------------------

local function createlightning(inst,target,pos)
    pos = pos or (target and Vector3(target.Transform:GetWorldPosition())) or Vector3(0,0,0)
    TheWorld:PushEvent("ms_sendlightningstrike",pos)
    if target and target.components.health and target.prefab ~= "wx78" then
        target.components.health:DoDelta(-100)
    end
    inst:UseUses(0.15)
end

local function AddSpellLightning(inst)
    inst:AddComponent("spellcaster")
    inst.components.spellcaster:SetSpellFn(createlightning)
    inst.components.spellcaster.canuseontargets = true
    inst.components.spellcaster.canonlyuseonlocomotorspvp = true
    
    inst.UseUses = UseUses
end

--------------------------------------------------------------------------------------

local function AddReticuleHeatCold(inst)
    devprint("AddReticuleHeatCold",inst)
    if inst.components.mod_modifier_aoetargeting then
        inst.components.mod_modifier_aoetargeting.range = 9
        inst.components.mod_modifier_aoetargeting.reticule.reticuleprefab = "reticuleaoe"
        inst.components.mod_modifier_aoetargeting.reticule.pingprefab = "reticuleaoeping"
        inst.components.mod_modifier_aoetargeting.reticule.targetfn = function() return ReticuleTargetFn(6) end
        inst.components.mod_modifier_aoetargeting.reticule.validcolour = { 0, 1, .5, 1 }
        inst.components.mod_modifier_aoetargeting.reticule.invalidcolour = { 0, .4, 0, 1 }
        inst.components.mod_modifier_aoetargeting.reticule.scale = 1
    end
end

local function SpawnSpell(inst,target,pos)
    if pos == nil then
        return
    end
    local chance = math.random() 
    local prefab = chance < 0.5 and "deer_fire_circle" or "deer_ice_circle"
    local spell = SpawnPrefab(prefab)
    spell.Transform:SetPosition(pos.x, 0, pos.z)
    spell:DoTaskInTime(2, spell.TriggerFX)
    spell:DoTaskInTime(10, spell.KillFX)
    inst:UseUses(0.25)
end

local function AddSpellHeatCold(inst)
    if TUNING.MOD_MODIFIER.RETICULE and inst.components.mod_modifier_aoetargeting then
        AddReticuleHeatCold(inst)
        inst.replica.mod_modifier._reticule:set("SpellHeatCold")
        inst:AddTag("reticule_targeting")
        inst.components.mod_modifier_aoetargeting:SetEnabled(true)
    end

    inst:AddComponent("aoespell")
    inst.components.aoespell:SetSpellFn(SpawnSpell)
    inst.UseUses = UseUses
end

--------------------------------------------------------------------------------------
local function SummonDuelist(inst,target,pos)
    --devprint("SummonDuelist",inst,target,pos)
    if pos == nil then
        return
    end
    local caster = inst.components.inventoryitem.owner
    --devprint("caster",caster)
    if caster ~= nil then
        local has_duelist = caster.components.petleash:HasPetWithTag("modifier_duelist")
        if not has_duelist then
            local pet = caster.components.petleash and caster.components.petleash:SpawnPetAt(pos.x, 0, pos.z, "modifier_duelist")
            if pet then
                pet.components.timer:StartTimer("despawn",240)
                inst:UseUses(0.4)
            else
                caster.components.talker:Say("I already have too many followers!")
            end
        else
            caster.components.talker:Say("I already have an active follower!")
        end
    end
end

local function CanCastSummonDuelist(caster,target,pos)
    if caster and caster.components.petleash then
        if caster.components.petleash.numpets < caster.components.petleash.maxpets then
            return true
        end
    end
    return false, "SUMMON"
end

local function AddSpellSummon(inst)
    inst:AddComponent("spellcaster")
    inst.components.spellcaster:SetSpellFn(SummonDuelist)
    inst.components.spellcaster:SetCanCastFn(CanCastSummonDuelist)
    inst.components.spellcaster.canuseonpoint = true
    inst.UseUses = UseUses
end

--------------------------------------------------------------------------------------

local SNARE_OVERLAP_MIN = 1
local SNARE_OVERLAP_MAX = 3
local SNAREOVERLAP_TAGS = { "fossilspike", "groundspike" }
local function NoSnareOverlap(x, z, r)
    return #TheSim:FindEntities(x, 0, z, r or SNARE_OVERLAP_MIN, SNAREOVERLAP_TAGS) <= 0
end

local function SpawnSnare(inst, x, z, r, num, target)
    local vars = { 1, 2, 3, 4, 5, 6, 7 }
    local used = {}
    local queued = {}
    local count = 0
    local dtheta = PI * 2 / num
    local thetaoffset = math.random() * PI * 2
    local delaytoggle = 0
    local map = TheWorld.Map
    for theta = math.random() * dtheta, PI * 2, dtheta do
        local x1 = x + r * math.cos(theta)
        local z1 = z + r * math.sin(theta)
        if map:IsPassableAtPoint(x1, 0, z1) and not map:IsPointNearHole(Vector3(x1, 0, z1)) then
            local spike = SpawnPrefab("fossilspike")
            spike.Transform:SetPosition(x1, 0, z1)

            local delay = delaytoggle == 0 and 0 or .2 + delaytoggle * math.random() * .2
            delaytoggle = delaytoggle == 1 and -1 or 1

            local duration = GetRandomWithVariance(TUNING.STALKER_SNARE_TIME + 4, TUNING.STALKER_SNARE_TIME_VARIANCE)

            local variation = table.remove(vars, math.random(#vars))
            table.insert(used, variation)
            if #used > 3 then
                table.insert(queued, table.remove(used, 1))
            end
            if #vars <= 0 then
                local swap = vars
                vars = queued
                queued = swap
            end

            spike:RestartSpike(delay, duration, variation)
            count = count + 1
        end
    end
    if count <= 0 then
        return false
    elseif target:IsValid() then
        target:PushEvent("snared", { attacker = inst })
    end
    return true
end

local RETARGET_MUST_TAGS = { "_combat", "_health" }
local RETARGET_CANT_TAGS = { "player"}
local function retargetfn(inst)
    return FindEntity(
        inst,
        TUNING.TENTACLE_ATTACK_DIST,
        function(guy)
            return guy.prefab ~= inst.prefab
                and guy.entity:IsVisible()
                and not guy.components.health:IsDead()
                and (guy.components.combat.target == inst or
                    guy:HasTag("character") or
                    guy:HasTag("monster") or
                    guy:HasTag("animal"))
        end,
        RETARGET_MUST_TAGS,
        RETARGET_CANT_TAGS)
end

local function SpawnTentacle(pt)
    local tent = SpawnPrefab("tentacle")--"bigshadowtentacle")
    if tent then
        tent.components.combat:SetRetargetFunction(GetRandomWithVariance(2, 0.5), retargetfn)
        tent.Transform:SetPosition(pt.x,pt.y,pt.z)
        --tent:PushEvent("arrive")
        tent.sg:GoToState("attack_pre")
        tent.persists = false
        tent.components.lootdropper:SetChanceLootTable(nil)
        tent:DoTaskInTime(60,tent.Remove)

    end
end

local function GetTentaclePoint(pos)
    local count = 0
    local radius = 8
    while count < 8 do
        local alpha = 2 * math.pi * math.random()
        local r = radius * math.sqrt(math.random())
        local x = r * math.cos(alpha) + pos.x
        local z = r * math.sin(alpha) + pos.z
        local tent_pos = Vector3(x,0,z)
        if TheWorld.Map:IsPassableAtPoint(tent_pos:Get()) then
            return tent_pos
        end
        count = count + 1
    end
end

local function SnareSpell(inst, target, pos, doer)
    if target then
        local x, y, z = target.Transform:GetWorldPosition()
        local islarge = target:HasTag("largecreature")
        local r = target:GetPhysicsRadius(0) + (islarge and 1.5 or .5)
        local num = islarge and 12 or 6
        if NoSnareOverlap(x, z, r + SNARE_OVERLAP_MAX) then
            if SpawnSnare(inst, x, z, r, num, target) then
                inst:UseUses(0.2)
                if target.components.health then
                    target.components.health:DoDelta(-150)
                end
                return
            end
        end
    end
end

local function TentacleSpell(inst, doer, pos)
    --perhaps shadow tentacles that dont attack players
    if pos == nil then
        return
    end
    for _ = 1,30 do
        local tent_pos = GetTentaclePoint(pos)
        if tent_pos then
            SpawnTentacle(tent_pos)
        end
    end
    inst:UseUses(0.4)
end

local function AddReticuleTentacle(inst)
    devprint("AddReticuleTentacle",inst)
    if inst.components.mod_modifier_aoetargeting then
        inst.components.mod_modifier_aoetargeting.range = 9
        inst.components.mod_modifier_aoetargeting.reticule.reticuleprefab = "reticuleaoe"
        inst.components.mod_modifier_aoetargeting.reticule.pingprefab = "reticuleaoeping"
        inst.components.mod_modifier_aoetargeting.reticule.targetfn = function() return ReticuleTargetFn(8) end
        inst.components.mod_modifier_aoetargeting.reticule.validcolour =  {1, .75, 0, 1 }
        inst.components.mod_modifier_aoetargeting.reticule.invalidcolour = { .5, 0, 0, 1 }
        inst.components.mod_modifier_aoetargeting.reticule.scale = 3
    end
end

local function AddSpellMulti(inst)
    if TUNING.MOD_MODIFIER.RETICULE and inst.components.mod_modifier_aoetargeting then
        AddReticuleTentacle(inst)
        inst.replica.mod_modifier._reticule:set("SpellTentacle")
        inst:AddTag("reticule_targeting")
        inst.components.mod_modifier_aoetargeting:SetEnabled(true)
    end
    inst:AddComponent("aoespell")
    inst.components.aoespell:SetSpellFn(TentacleSpell)
    inst:AddComponent("spellcaster")
    inst.components.spellcaster:SetSpellFn(SnareSpell)
    inst.components.spellcaster.canuseontargets = true
    inst.components.spellcaster.canonlyuseoncombat = true
    inst.UseUses = UseUses
end

--------------------------------------------------------------------------------------

local spell_tab = {
    Fire = AddSpellFire,                   --Set something on fire
    Teleport = AddSpellTeleport,           --Teleport something away
    Spell3 = function() end,                    --nothing
    Light = AddSpellLight,                 --A heating/freezing light
    Heal = AddSpellHeal,                   --A heal spell
    Lightning = AddSpellLightning,         --A lighning bolt
    HeatCold = AddSpellHeatCold,           --Like deers from klaus fight
    Summon = AddSpellSummon,               --Summon Spell for a better duelist like maxwell
    ["Snare+Tentacle"] = AddSpellMulti,    --Multi Spell: Snare from Stalker, shadow tentacle from ancient guardian
}

local function AddMagic(self,position,modifier)
    if spell_tab[modifier] then
        spell_tab[modifier](self.inst,position)
    end
    self.remove_fn[position] = function(self)
        if TUNING.MOD_MODIFIER.RETICULE and self.inst.components.mod_modifier_aoetargeting then
            self.inst.replica.mod_modifier._reticule:set("")
            self.inst:RemoveTag("reticule_targeting")
            if self.inst.components.mod_modifier_aoetargeting then
                self.inst.components.mod_modifier_aoetargeting:SetEnabled(false)
            end
        end
        self.inst:RemoveComponent("spellcaster")
        self.inst:RemoveComponent("aoespell")
    end
    local string_modified = string.format(STRINGS.MOD_MODIFIER.VALUES.MAGIC,STRINGS.MOD_MODIFIER.MAGIC[string.upper(modifier)] or modifier or "")
    local string_to_add
    if TUNING.MOD_MODIFIER.RETICULE 
            and self.inst.components.mod_modifier_aoetargeting 
            and self.inst.components.mod_modifier_aoetargeting.enabled:value() == true then
        string_to_add = " \238\132\129"
    end
    self.values_modified[position] = string_to_add and string_modified..string_to_add or string_modified
end

return {    
    AddMagic = AddMagic,
    reticule = {
        SpellHeal = AddReticuleHeal,
        SpellHeatCold = AddReticuleHeatCold,
        SpellTentacle = AddReticuleTentacle,
    },

}