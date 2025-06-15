local function krampus_sack_fn(inst)
    local krampus_sack = GLOBAL.SpawnPrefab("krampus_sack")
    inst.components.unwrappable:WrapItems({krampus_sack})
    krampus_sack:Remove()
end



local function MoreThanXDays(x, days)
    return days > x and 1 or 0
end


TUNING.MOD_MODIFIER.HUNTS_DIFF_FN = {
    [1] = function(days) return {
        [1] = math.max(200 - days * 4,0),
        [2] = math.max(days * 2 - MoreThanXDays(50, days) * days * 4, 30),
        [3] = math.min(math.max(days - 30, 0), 70),
    } end,
    [2] = function(days) return {
        [1] = math.max(200 - days * 4, 50),
        [2] = math.min(math.max(days/2, 0), 30),
        [3] = math.min(math.max(days - 30, 0), 20),
    } end,
    [3] = function(days) return {
        [1] = math.max(100 - days * 4,5),
        [2] = math.min(math.max(days * 2, 0), 75),
        [3] = math.min(math.max(days - 30, 0), 20),
    } end,
    [4] = function(days) return {
        [1] = math.max(200 - days * 4,0),
        [2] = math.max(days * 2 - MoreThanXDays(50, days) * days * 4, 10),
        [3] = math.min(math.max(days - 30, 0), 90),
    } end,
    [5] = function() return {
        [1] = 1,
    } end,
    [6] = function() return {
        [1] = 7,
        [2] = 2,
        [3] = 1,
    } end,
    [7] = function() return {
        [2] = 1,
    } end,
    [8] = function() return {
        [1] = 1,
        [2] = 7,
        [3] = 2,
    } end,
    [9] = function() return {
        [3] = 1,
    } end,
    [10] = function() return {
        [1] = 1,
        [2] = 2,
        [3] = 7,
    } end,
}


TUNING.MOD_MODIFIER.TREASURE_LIST = {

    --easy =
    {
        {"redgem", 0.1, 10},
        {"bluegem", 0.1, 10},
        {"purplegem", 0.1, 10},
        {"livinglog", 0.1, 10},
        {"gears", 0.25, 6},
        {"marble", 0.2, 10},
        {"pigskin", 0.2, 10},
        {"multitool_axe_pickaxe", 0.05, 1},
        {"shovel_lunarplant", 0.1, 1},
        {"pickaxe_lunarplant", 0.1, 1},
        {"firestaff", 0.1, 1},
        {"icestaff", 0.1, 1},
        {"telestaff", 0.1, 1},
        {"minerhat", 0.1, 1},
        {"walrus_tusk", 0.1, 1},
        {"flotationcushion", 0.1, 1},
    },

    --medium =
    {
        {"yellowgem", 0.1, 5},
        {"greengem", 0.1, 5},
        {"orangegem", 0.1, 5},
        {"yellowamulet", 0.05, 1},
        {"orangeamulet", 0.05, 1},
        {"greenamulet", 0.05, 1},
        {"dragonfruit", 0.3, 4},
        {"butter", 0.5, 2},
        {"powcake_spice_garlic", 0.1, 3},
        {"powcake_spice_chili", 0.1, 3},
        {"powcake_spice_sugar", 0.1, 3},
        {"powcake_spice_salt", 0.1, 3},
        {"sword_lunarplant", 0.1, 1},
        {"armor_lunarplant", 0.1, 1},
        {"lunarplanthat", 0.1, 1},
        {"staff_lunarplant", 0.1, 1},
        {"gift", 0.01, 1, krampus_sack_fn},
        {"ancientfruit_nightvision", 0.1, 3},
        {"ancientfruit_gem", 0.1, 3},
        {"moon_mushroomhat", 0.05, 1},
        {"rabbitkinghorn", 0.05, 1},
    },

    --hard =
    {
        {"opalpreciousgem", 0.1, 1},
        {"greenstaff", 0.1, 1},
        {"orangestaff", 0.1, 1},
        {"yellowstaff", 0.1, 1},
        {"opalstaff", 0.05, 1},
        {"armordragonfly", 0.1, 2},
        {"eyeturret_item", 0.05, 1},
        {"mandrake", 0.1, 5},
        {"alterguardianhat", 0.03, 1},
        {"armordreadstone", 0.1, 2},
        {"dreadstonehat", 0.1, 2},
        {"beequeenhat", 0.05, 1},
        {"purebrilliance", 0.2, 10},
        {"lunarplant_husk", 0.2, 10},
        {"horrorfuel", 0.2, 10},
        {"voidcloth", 0.2, 10},
        {"soil_amender_fermented", 0.2, 5},
        {"voidclothhat", 0.1, 2},
        {"armor_voidcloth", 0.1, 2},
        {"voidcloth_scythe", 0.1, 1},
        {"voidcloth_boomerang", 0.1, 1},
        {"shadow_battleaxe", 0.05, 1},
        {"voidcloth_umbrella", 0.1, 1},
        {"chestupgrade_stacksize", 0.05, 1},
        {"gelblob_storage_kit", 0.05, 1},
    },
}


for i = 2, TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS do
    if i == 2 then
        table.insert(TUNING.MOD_MODIFIER.TREASURE_LIST[1],{"adamantit_ore", TUNING.MOD_MODIFIER.ADAMANTIT, 7})
        table.insert(TUNING.MOD_MODIFIER.TREASURE_LIST[2],{"adamantit_ore", TUNING.MOD_MODIFIER.ADAMANTIT, 15})
        table.insert(TUNING.MOD_MODIFIER.TREASURE_LIST[3],{"adamantit_ore", TUNING.MOD_MODIFIER.ADAMANTIT, 30})
    elseif i == 3 then
        table.insert(TUNING.MOD_MODIFIER.TREASURE_LIST[2],{"chlorophyte_ore", TUNING.MOD_MODIFIER.ADAMANTIT, 2})
        table.insert(TUNING.MOD_MODIFIER.TREASURE_LIST[3],{"chlorophyte_ore", TUNING.MOD_MODIFIER.ADAMANTIT, 4})
    elseif i == 4 then
        table.insert(TUNING.MOD_MODIFIER.TREASURE_LIST[3],{"luminite_ore", TUNING.MOD_MODIFIER.ADAMANTIT, 1})
    end
end


TUNING.MOD_MODIFIER.TREASURECHASE_OPPONENT_LIST = {

    --easy =
    {

        bosses = {

            "spiderqueen",
            "warg",
            "leif",

        },

        epics = {

            "koalefant_summer",
            "rook",
            "bishop",
            "knight",
            "pigguard",
            "slurtle",

        },

        opponents = {

            "spider",
            "spider_warrior",
            "spider_spitter",
            "hound",
            "frog",
            "killerbee",
            "powder_monkey",
            "slurper",
            "bat",
            "molebat",
            "squid",
            "monkey",
            "crabking_mob",
        },

    },

    --medium =
    {

        bosses = {

            "deerclops",
            "spat",
            "minotaur",
            "moose",
            "bearger",

        },

        epics = {

            "spiderqueen",
            "leif",
            "rook",
            "bishop",
            "knight",
            "koalefant_summer",
            "warg",
            "worm",
            "lightninggoat",
            "grassgator",
            "moonpig",
            "mossling",
            "lavae",
            "shadowthrall_wings",
            "shadowthrall_horns",
            "shadowthrall_hands",
            "fused_shadeling",
            "mermguard_lunar",
            "mermguard_shadow",
            "crabking_mob_knight",
            "ruinsnightmare",
            "shadowthrall_mouth",
        },

        opponents = {

            "spider_warrior",
            "spider_spitter",
            "spider_hider",
            "spider_dropper",
            "spider_moon",
            "merm",
            "mermguard",
            "tentacle",
            "tallbird",
            "walrus",
            "bunnyman",
            "beeguard",
            "mushgnome",
            "pigman",
            "pigguard",
            "ghost",
            "slurper",
            "otter",
        },

    },

    --hard =
    {

        bosses = {

            "stalker",
            "gingerbreadwarg",
            "daywalker",
            "deerclops",
            "bearger",
            "dragonfly",
            "beequeen",
            "worm_boss",
            "alterguardian_phase1_lunarrift",
            --"alterguardian_phase1", --TODO
            --"alterguardian_phase2", --TODO
            --"alterguardian_phase3", --TODO

        },

        epics = {

            "spiderqueen",
            "leif",
            "rook",
            "bishop",
            "knight",
            "koalefant_winter",
            "warg",
            "worm",
            "shadow_knight",
            "shadow_bishop",
            "shadow_rook",
            "shadowthrall_wings",
            "shadowthrall_horns",
            "shadowthrall_hands",
            "fused_shadeling",
            "crabking_mob_knight",
            "ruinsnightmare",
            "shadowthrall_mouth",
            "chest_mimic_revealed",
        },

        opponents = {

            "spider_warrior",
            "spider_spitter",
            "spider_hider",
            "spider_dropper",
            "spider_moon",
            "spider_healer",
            "merm",
            "mermguard",
            "tentacle",
            "tallbird",
            "pigman",
            "walrus",
            "bunnyman",
            "mushgnome",
            "lightninggoat",
            "krampus",
            "mermguard_lunar",
            "mermguard_shadow",
        },

    },
}


local function AddBossesSafe(tab)
    for prefab, pos in pairs(tab) do
        if GLOBAL.Prefabs[prefab] ~= nil then
            table.insert(TUNING.MOD_MODIFIER.TREASURECHASE_OPPONENT_LIST[pos[1]][pos[2]], prefab)
        end
    end
end


AddSimPostInit(function()
    local bosses_to_add = {
        --Quest System
        frogking = {3, "bosses"},
        chester_boss = {3, "bosses"},
        glommer_boss = {3, "bosses"},

        --Uncompromising Mod
        aphid = {1, "opponents"},
        bushcrab = {1, "opponents"},
        snowmong = {1, "epics"},
        spider_trapdoor = {2, "opponents"},
        magmahound = {2, "opponents"},
        lightninghound = {2, "opponents"},
        sporehound = {2, "opponents"},
        scorpion = {2, "opponents"},
        snapdragon = {2, "epics"},
        knook = {2, "epics"},
        bight = {2, "epics"},
        roship = {2, "epics"},
        knook = {3, "epics"},
        bight = {3, "epics"},
        roship = {3, "epics"},
        hoodedwidow = {3, "bosses"},
        --moonmaw_dragonfly = {3, "bosses"},

        --Island Adventures
        crocodog = {1, "opponents"},
        poisoncrocodog = {1, "opponents"},
        watercrocodog = {1, "opponents"},
        snake = {1, "opponents"},
        snake_poison = {2, "opponents"},
        wildbore = {2, "opponents"},
        dragoon = {1, "epics"},
        dragoon = {2, "epics"},
        ox = {1, "epics"},
        ox = {2, "epics"},
        tigershark = {2, "bosses"},
        leif_palm = {2, "epics"},
        leif_jungle = {3, "epics"},
        mermfisher = {2, "opponents"},
        mermfisher = {3, "opponents"},
        tropical_spider_warrior = {1, "opponents"},
        tropical_spider_warrior = {2, "opponents"},
    }
    AddBossesSafe(bosses_to_add)
    if TUNING.MOD_MODIFIER.FIRE_HOUNDS_ENABLED then
        table.insert(TUNING.MOD_MODIFIER.TREASURECHASE_OPPONENT_LIST[1].opponents, "firehound")
        table.insert(TUNING.MOD_MODIFIER.TREASURECHASE_OPPONENT_LIST[2].opponents, "firehound")
    end

    if TUNING.MOD_MODIFIER.ICE_HOUNDS_ENABLED then
        table.insert(TUNING.MOD_MODIFIER.TREASURECHASE_OPPONENT_LIST[1].opponents, "icehound")
        table.insert(TUNING.MOD_MODIFIER.TREASURECHASE_OPPONENT_LIST[2].opponents, "icehound")
    end
end)


TUNING.MOD_MODIFIER.TREASURECHASE_DIFF_ENEMIES = {
    --easy
    {
        --wave 1
        {
            opponents = {math.floor(TUNING.MOD_MODIFIER.HUNTS*4),math.ceil(TUNING.MOD_MODIFIER.HUNTS*6)},
            epics = false,
            bosses = false,
        },
        --wave 2
        {
            opponents = {math.floor(TUNING.MOD_MODIFIER.HUNTS * 4), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 5)},
            epics = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 1), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 2) },
            bosses = false,
        },
    },
    --medium
    {
        --wave 1
        {
            opponents = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 4), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 6) },
            epics = false,
            bosses = false,
        },
        --wave 2
        {
            opponents = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 4), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 5) },
            epics = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 1), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 2) },
            bosses = false,
        },
        --wave 3
        {
            opponents = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 4), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 5) },
            epics = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 1), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 2) },
            bosses = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 0), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 1) },
        },
    },
    --hard
    {
        --wave 1
        {
            opponents = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 6), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 10) },
            epics = false,
            bosses = false,
        },
        --wave 2
        {
            opponents = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 6), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 10) },
            epics = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 2), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 3) },
            bosses = false,
        },
        --wave 3
        {
            opponents = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 6), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 10) },
            epics = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 2), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 3) },
            bosses = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 1), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 1) },
        },
        --wave 4
        {
            opponents = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 6), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 8) },
            epics = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 2), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 3) },
            bosses = { math.floor(TUNING.MOD_MODIFIER.HUNTS * 2), math.ceil(TUNING.MOD_MODIFIER.HUNTS * 3) },
        },
    },
}

--TODO: Fix alterguardian killing everything in their way...
local UpvalueHacker = require("modifier_util/upvaluehacker")
--[[
--Stop laser and spikes from damaging other enemies
local UpvalueHacker = require("modifier_util/upvaluehacker")
AddSimPostInit(function()
	if not GLOBAL.TheWorld.ismastersim then
		return
	end
	--Laser
	local DAMAGE_CANT_TAGS_LASER = UpvalueHacker.GetUpvalue(GLOBAL.Prefabs.alterguardian_laser.fn, "common_fn", "Trigger", "DoDamage", "DAMAGE_CANT_TAGS")
	table.insert(DAMAGE_CANT_TAGS_LASER, "enemy_ally")
	--Spikes
	local DAMAGE_CANT_TAGS_SPIKES = UpvalueHacker.GetUpvalue(GLOBAL.Prefabs.alterguardian_phase2spiketrail.fn, "emerge", "try_spawn_spike", "DoAttack", "SPIKE_CANT_TAGS")
	table.insert(DAMAGE_CANT_TAGS_SPIKES, "enemy_ally")

end)
]]

AddStategraphPostInit("alterguardian_phase1", function(sg)
	local DAMAGE_CANT_TAGS_ROLL = UpvalueHacker.GetUpvalue(sg.states["roll_stop"].timeline[3].fn, "DoAOEAttack", "TARGET_CANT_TAGS")
	table.insert(DAMAGE_CANT_TAGS_ROLL, "enemy_ally")
	local ROLL_CANT_TAGS = UpvalueHacker.GetUpvalue(sg.states["roll"].onupdate, "ROLL_CANT_TAGS")
	table.insert(ROLL_CANT_TAGS, "enemy_ally")
end)


