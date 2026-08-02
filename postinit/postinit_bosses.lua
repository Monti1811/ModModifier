--------------------------------------------Boss Bonus-----------------------------------------

local bosses = {
    alterguardian_phase1 = true,
    alterguardian_phase2 = true,
    alterguardian_phase3 = true,
    antlion = true,
    bearger = true,
    beequeen = true,
    crabking = true,
    daywalker = false,
    daywalker2 = false,
    deerclops = true,
    dragonfly = true,
    eyeofterror = true,
    klaus = true,
    lordfruitfly = true,
    malbatross = true,
    moose = true,
    minotaur = true,
    shadow_rook = true,
    shadow_knight = true,
    shadow_bishop = true,
    sharkboi = false,
    stalker_forest = true,
    stalker = true,
    stalker_atrium = true,
    toadstool = true,
    twinofterror1 = true,
    twinofterror2 = true,
}

TUNING.MOD_MODIFIER.ITEMBOSSES = {
    "spear","nightsword","glasscutter","ruins_bat","hambat","tentaclespike","nightstick","batbat","spear_wathgrithr","trident","whip","moonglassaxe","multitool_axe_pickaxe","malbatross_beak","cane","boomerang","icestaff","firestaff","staff_tornado","wathgrithrhat","hivehat","beefalohat","beehat","armorslurper","trunkvest_summer","bushhat","catcoonhat","spicepack","blueamulet","greenamulet","sweatervest","greenstaff","eyebrellahat","watermelonhat","featherhat","hawaiianshirt","footballhat","blue_mushroomhat","red_mushroomhat","green_mushroomhat","deserthat","armorgrass","beargervest","icehat","icepack","lantern","amulet","armorwood","yellowamulet","armormarble","minerhat","molehat","opalstaff","armor_sanity","purpleamulet","piggyback","trunkvest_winter","earmuffshat","raincoat","armordragonfly","seedpouch","slurtlehat","armorsnurtleshell","spiderhat","yellowstaff","reflectivevest","walrushat","telestaff","orangestaff","orangeamulet","ruinshat","armorruins","tophat","umbrella","winterhat","krampus_sack","eyemaskhat","shieldofterror","voidclothhat","armor_voidcloth","voidcloth_umbrella","voidcloth_scythe","armor_lunarplant","staff_lunarplant","lunarplanthat","sword_lunarplant","pickaxe_lunarplant","pickaxe_lunarplant","spear_wathgrithr_lightning","spear_wathgrithr_lightning_charged", "armor_lunarplant_husk", "moon_mushroomhat",
}

local function GetBossItem()
    local prefab = TUNING.MOD_MODIFIER.ITEMBOSSES[math.random(1,#TUNING.MOD_MODIFIER.ITEMBOSSES)]
    if prefab then
        local boss_item = GLOBAL.SpawnPrefab(prefab)
        if boss_item ~= nil and IsModifiable(boss_item, true) == true then
            return boss_item
        end
        return GetBossItem()
    end
    return GetBossItem()
end

local function OnKilled(inst)
    local chance1 = math.random() * 100
    local mod_8 = 0.16 * TUNING.MOD_MODIFIER.CHANCE_8 * TUNING.MOD_MODIFIER.PROB_HUNTS_BOSSES
    local mod_9 = 0.16 * TUNING.MOD_MODIFIER.CHANCE_9 * TUNING.MOD_MODIFIER.PROB_HUNTS_BOSSES
    local mod_num
    if chance1 < mod_8 then
        mod_num = 8
    end
    local chance2 = math.random() * 100
    if chance2 < mod_9 then
        mod_num = 9
    end
    if mod_num then
        local item_boss = GetBossItem()
        if item_boss ~= nil and item_boss.components.mod_modifier then
            local slot = 1
            item_boss.components.mod_modifier:ChangeModifier(slot,nil,mod_num)
            if inst.components.lootdropper then
                inst.components.lootdropper:FlingItem(item_boss)
            else
                local pos = inst.Transform:GetWorldPosition()
                item_boss.Transform:SetPosition(pos.x,pos.y,pos.z)
            end
        end
    end
end

local function AddToBoss(inst, killable)

    if not GLOBAL.TheWorld.ismastersim then
        return inst
    end

    if inst.components.lootdropper == nil then
        inst:AddComponent("lootdropper")
    end
    local maxhealth = inst.components.health and inst.components.health.maxhealth or 100
    if maxhealth > 10000 then
        maxhealth = 10000
    end
    for _ = 1,maxhealth,2000 do
        inst.components.lootdropper:AddChanceLoot("adamantit_ore", TUNING.MOD_MODIFIER.ADAMANTIT)
    end
    if TUNING.MOD_MODIFIER.HUNTS_BOSSES > 0 then
        inst.components.lootdropper:AddChanceLoot("schatzkarte", TUNING.MOD_MODIFIER.HUNTS_BOSSES)
    end

    if TUNING.MOD_MODIFIER.MORE_MODIFIERS == 1 and inst.components.combat then
        if (killable) then
            inst:ListenForEvent("death", OnKilled)
        else
            inst:ListenForEvent("minhealth", OnKilled)
        end
    end
end

for prefab, killable in pairs(bosses) do
    AddPrefabPostInit(prefab, function(inst) AddToBoss(inst, killable) end)
end

--Add modded bosses if they exist
local add_bosses = {
    frogking = true,
    chester_boss = true,
    glommer_boss = true,
    hoodedwidow = true,
    moonmaw_dragonfly = true,
    mock_dragonfly = true,
    mothergoose = true,
    tigershark = true,
    twister = true,
    kraken = true,
    cherry_beequeen = true,
}

AddSimPostInit(function()
    for prefab, killable in ipairs(add_bosses) do
        if GLOBAL.Prefabs[prefab] ~= nil then
            AddPrefabPostInit(prefab, function(inst) AddToBoss(inst, killable) end)
        end
    end
end)


local function AddOreLoot(inst, ore, amount)
    if not GLOBAL.TheWorld.ismastersim then
        return inst
    end
    if inst.components.lootdropper == nil then
        return
    end
    for _ = 1,amount do
        inst.components.lootdropper:AddChanceLoot(ore, TUNING.MOD_MODIFIER.ADAMANTIT)
    end
end

--added loot chances for chlorophyte and luminite ore
local chlorophyte_boss_list = {stalker_atrium = 5,twinofterror1 = 2,twinofterror2 = 2}
if TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS >= 3 then
    for prefab,amount in pairs(chlorophyte_boss_list) do
        AddPrefabPostInit(prefab,function(inst) AddOreLoot(inst,"chlorophyte_ore",amount) end)
    end
end

local luminite_boss_list = {alterguardian_phase3 = 4,alterguardian_phase2 = 3,alterguardian_phase1 = 2}
if TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS == 4 then
    for prefab,amount in pairs(luminite_boss_list) do
        AddPrefabPostInit(prefab,function(inst) AddOreLoot(inst,"luminite_ore",amount) end)
    end
end