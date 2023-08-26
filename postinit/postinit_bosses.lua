--------------------------------------------Boss Bonus-----------------------------------------

local bosses = {
    "alterguardian_phase1",
    "alterguardian_phase2",
    "alterguardian_phase3",
    "antlion",
    "bearger",
    "beequeen",
    "crabking",
    "deerclops",
    "dragonfly",
    "eyeofterror",
    "klaus",
    "lordfruitfly",
    "malbatross",
    "moose",
    "minotaur",
    "shadow_rook",
    "shadow_knight",
    "shadow_bishop",
    "stalker_forest",
    "stalker",
    "stalker_atrium",
    "toadstool",
    "twinofterror1",
    "twinofterror2",
}

GLOBAL.TUNING.MOD_MODIFIER.ITEMBOSSES = {
    "spear","nightsword","glasscutter","ruins_bat","hambat","tentaclespike","nightstick","batbat","spear_wathgrithr","trident","whip","moonglassaxe","multitool_axe_pickaxe","malbatross_beak","axe","pickaxe","minifan","hammer","pitchfork","shovel","cane","boomerang","icestaff","firestaff","staff_tornado","backpack","wathgrithrhat","hivehat","beefalohat","beehat","armorslurper","trunkvest_summer","bugnet","bushhat","catcoonhat","spicepack","blueamulet","greenamulet","sweatervest","greenstaff","eyebrellahat","watermelonhat","featherhat","hawaiianshirt","footballhat","blue_mushroomhat","red_mushroomhat","green_mushroomhat","flowerhat","deserthat","armorgrass","beargervest","icehat","icepack","lantern","amulet","armorwood","yellowamulet","armormarble","minerhat","molehat","opalstaff","armor_sanity","purpleamulet","onemanband","piggyback","trunkvest_winter","earmuffshat","raincoat","armordragonfly","seedpouch","slurtlehat","armorsnurtleshell","spiderhat","yellowstaff","strawhat","reflectivevest","walrushat","telestaff","orangestaff","orangeamulet","ruinshat","armorruins","tophat","umbrella","winterhat","krampus_sack","eyemaskhat","shieldofterror","voidclothhat","armor_voidcloth","voidcloth_umbrella","voidcloth_scythe","armor_lunarplant","staff_lunarplant","lunarplanthat","sword_lunarplant","pickaxe_lunarplant","pickaxe_lunarplant","staff_lunarplant",
}

local function GetBossItem()
    local prefab = GLOBAL.TUNING.MOD_MODIFIER.ITEMBOSSES[math.random(1,#GLOBAL.TUNING.MOD_MODIFIER.ITEMBOSSES)]
    if prefab then
        local boss_item = GLOBAL.SpawnPrefab(prefab)
        if boss_item ~= nil and IsModifiable(boss_item) == true then
            return boss_item
        end
        return GetBossItem()
    end
    return GetBossItem()
end

local function AddToBoss(inst)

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
    for count = 1,maxhealth,2000 do
        inst.components.lootdropper:AddChanceLoot("adamantit_ore", GLOBAL.TUNING.MOD_MODIFIER.ADAMANTIT)
    end
    if GLOBAL.TUNING.MOD_MODIFIER.HUNTS_BOSSES > 0 then
        inst.components.lootdropper:AddChanceLoot("schatzkarte", GLOBAL.TUNING.MOD_MODIFIER.HUNTS_BOSSES)
    end

    if GLOBAL.TUNING.MOD_MODIFIER.MORE_MODIFIERS == 1 and inst.components.combat then
        local old_onkilledbyother = inst.components.combat.onkilledbyother
        inst.components.combat.onkilledbyother = function(inst,attacker,...)
            local chance1 = math.random() * 100
            local mod_8 = 0.16 * GLOBAL.TUNING.MOD_MODIFIER.CHANCE_8 * GLOBAL.TUNING.MOD_MODIFIER.PROB_HUNTS_BOSSES
            local mod_9 = 0.16 * GLOBAL.TUNING.MOD_MODIFIER.CHANCE_9 * GLOBAL.TUNING.MOD_MODIFIER.PROB_HUNTS_BOSSES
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
            if old_onkilledbyother ~= nil then
                return old_onkilledbyother(inst,attacker,...)
            end
        end
    end
end

for _, v in ipairs(bosses) do
    AddPrefabPostInit(v, AddToBoss)
end

--Add modded bosses if they exist
local add_bosses = {
    "frogking",
    "chester_boss",
    "glommer_boss",
    "hoodedwidow",
    "moonmaw_dragonfly",
    "mock_dragonfly",
    "mothergoose",
    "tigershark",
    "twister",
    "kraken",
    "cherry_beequeen",
}

AddSimPostInit(function()
    for _, v in ipairs(add_bosses) do
        if GLOBAL.Prefabs[v] ~= nil then
            AddPrefabPostInit(v, AddToBoss)
        end
    end
end)



--added loot chances for chlorophyte and luminite ore
local chlorophyte_boss_list = {stalker_atrium = 5,twinofterror1 = 2,twinofterror2 = 2}
if GLOBAL.TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS >= 3 then
    for prefab,amount in pairs(chlorophyte_boss_list) do
        AddPrefabPostInit(prefab,function(inst)
            if not GLOBAL.TheWorld.ismastersim then
                return inst
            end
            if inst.components.lootdropper == nil then
                return
            end
            for count = 1,amount do
                inst.components.lootdropper:AddChanceLoot("chlorophyte_ore",GLOBAL.TUNING.MOD_MODIFIER.ADAMANTIT)
            end
        end)
    end
end

local luminite_boss_list = {alterguardian_phase3 = 4,alterguardian_phase2 = 3,alterguardian_phase1 = 2}
if GLOBAL.TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS == 4 then
    for prefab,amount in pairs(luminite_boss_list) do
        AddPrefabPostInit(prefab,function(inst)
            if not GLOBAL.TheWorld.ismastersim then
                return inst
            end
            if inst.components.lootdropper == nil then
                return
            end
            for count = 1,amount do
                inst.components.lootdropper:AddChanceLoot("luminite_ore",GLOBAL.TUNING.MOD_MODIFIER.ADAMANTIT)
            end
        end)
    end
end