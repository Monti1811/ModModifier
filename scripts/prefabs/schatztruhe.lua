local treasurechase_fns = require("modifier_util/treasurechase_fns")

local assets =
{
	Asset("ANIM", "anim/schatztruhe.zip"),

}

local prefabs =
{
	"collapse_small",
	"treasurechasechest",
	"redgem",
	"bluegem",
	"purplegem",
	"gears",
	"marble",
	"pigskin",
	"multitool_axe_pickaxe",
	"shovel_lunarplant",
	"pickaxe_lunarplant",
	"firestaff",
	"icestaff",
	"telestaff",
	"minerhat",
	"walrus_tusk",
	"yellowgem",
	"greengem",
	"orangegem",
	"yellowamulet",
	"orangeamulet",
	"greenamulet",
	"dragonfruit",
	"butter",
	"powcake_spice_garlic",
	"powcake_spice_sugar",
	"powcake_spice_chili",
	"powcake_spice_salt",
	"sword_lunarplant",
	"armor_lunarplant",
	"lunarplanthat",
	"staff_lunarplant",
	"gift",
	"opalpreciousgem",
	"greenstaff",
	"orangestaff",
	"yellowstaff",
	"opalstaff",
	"armordragonfly",
	"eyeturret_item",
	"mandrake",
	"alterguardianhat",
	"armordreadstone",
	"dreadstonehat",
	"beequeenhat",
	"purebrilliance",
	"lunarplant_husk",
	"soil_amender_fermented",

}

local function NoHoles(pt)
	local ents = TheSim:FindEntities(pt.x, pt.y, pt.z, 1, {"structure"})
	if next(ents) == nil then
		return not TheWorld.Map:IsPointNearHole(pt)
	else
		return false
	end
end


local function GetSpawnPoint(pt)
	--devprint("GetSpawnPoint",pt)
	if not TheWorld.Map:IsAboveGroundAtPoint(pt:Get()) then
		pt = FindNearbyLand(pt, 1) or pt
	end
	local offset = FindWalkableOffset(pt, math.random() * 2 * PI,  math.random(5,12), 50, nil, true, NoHoles)
	if offset ~= nil then
		offset.x = offset.x + pt.x
		offset.z = offset.z + pt.z
		return offset
	end
end


local treasure_list = TUNING.MOD_MODIFIER.TREASURE_LIST
local opponents_list = TUNING.MOD_MODIFIER.TREASURECHASE_OPPONENT_LIST
local diff_enemies = TUNING.MOD_MODIFIER.TREASURECHASE_DIFF_ENEMIES

local function getRandomDiff()
	local days = TheWorld.state.cycles
	local difficulties = TUNING.MOD_MODIFIER.HUNTS_DIFF_FN[TUNING.MOD_MODIFIER.HUNTS_DIFFICULTY](days)
	local res = weighted_random_choice(difficulties)
	return res
end

local function SetDifficulty(inst, diff)
	inst.diff = diff or getRandomDiff()
	inst.components.named:SetName(string.format("%s (%s)", STRINGS.NAMES.SCHATZTRUHE, STRINGS.MOD_MODIFIER.NAMES["SCHATZKARTE_DIFF_"..inst.diff]))
end

local function ChangeCombat(enemy)
	enemy:AddTag("enemy_ally")
	local old_CanTarget = enemy.replica.combat.CanTarget
	enemy.replica.combat.CanTarget = function(self, target)
		if target:HasTag("enemy_ally") then
			return false
		end
		return old_CanTarget(self, target)
	end
	local old_DoAreaAttack = enemy.components.combat.DoAreaAttack
	enemy.components.combat.DoAreaAttack = function(self, target, range, weapon, validfn, stimuli, excludetags, ...)
		excludetags = excludetags or {}
		table.insert(excludetags, "enemy_ally")
		return old_DoAreaAttack(self, target, range, weapon, validfn, stimuli, excludetags, ...)
	end
	local old_targetfn = enemy.components.combat.targetfn
	enemy.components.combat.targetfn = function(inst, ...)
		local res = { old_targetfn(inst, ...) }
		if res[1] and res[1]:HasTag("enemy_ally") then
			return nil
		end
		return unpack(res)
	end
end

local function MakeEnemyKind(enemy)
	ChangeCombat(enemy)
	if enemy.components.commander then
		local old_AddSoldier = enemy.components.commander.AddSoldier
		enemy.components.commander.AddSoldier = function(self, ent, ...)
			old_AddSoldier(self, ent, ...)
			ChangeCombat(ent)
		end
	end
	if enemy.components.leader then
		local old_AddFollower = enemy.components.leader.AddFollower
		enemy.components.leader.AddFollower = function(self, follower, ...)
			if self.followers[follower] == nil and follower.components.follower ~= nil then
				ChangeCombat(follower)
			end
			old_AddFollower(self, follower, ...)
		end
	end
end

local function DebugMakeEnemies(inst, enemy_table)
	local pos = Vector3(inst.Transform:GetWorldPosition())
	local function SpawnEnemy(prefab)
		local enemy = SpawnPrefab(prefab)
		if treasurechase_fns[prefab] ~= nil then
			treasurechase_fns[prefab](enemy)
		end
		enemy.persists = false
		enemy.treasurechase_loc = pos
		MakeEnemyKind(enemy)
		local pos_spawn = GetSpawnPoint(inst:GetPosition()) or inst:GetPosition()
		enemy.Transform:SetPosition(pos_spawn:Get())
		enemy.components.combat:SetTarget(FindClosestPlayerToInst(enemy, 30, true))
	end
	if enemy_table then
		for _, prefab in ipairs(enemy_table) do
			SpawnEnemy(prefab)
		end
	else
		for _, diff in ipairs(opponents_list) do
			for type, enemies in pairs(diff) do
				for _, prefab in ipairs(enemies) do
					SpawnEnemy(prefab)
				end
			end
		end
	end
end

local function SpawnEnemies(inst,quantity,tab,wave)
	if quantity == 0 then
		return
	end
	local pos = Vector3(inst.Transform:GetWorldPosition())
	for _ = 1,quantity do
		local enemy_prefab = tab[math.random(1,#tab)]
		local enemy = SpawnPrefab(enemy_prefab)
		if enemy == nil then
			devprint("SpawnEnemies: failed to spawn", enemy_prefab)
			return
		end
		if treasurechase_fns[enemy_prefab] ~= nil then
			treasurechase_fns[enemy_prefab](enemy)
		end
   		enemy.persists = false
		enemy.treasurechase_loc = pos
		MakeEnemyKind(enemy)
		table.insert(wave,enemy)
	end
end

local function Win(inst)
	TheNet:Announce(STRINGS.MOD_MODIFIER.TREASURECHASE.ANNOUNCE_WIN)
	if inst["check_wave"..inst.diff] ~= nil then
		inst["check_wave"..inst.diff]:Cancel()
		inst["check_wave"..inst.diff] = nil
	end
	local pos = inst:GetPosition()
	SpawnPrefab("shadow_puff_large_front").Transform:SetPosition(pos:Get())
	SpawnPrefab("collapse_small").Transform:SetPosition(pos:Get())
	local chest = SpawnPrefab("treasurechasechest")
	chest.Transform:SetPosition(pos:Get())
	if chest.components.container then
		local list = treasure_list[inst.diff]
		for _, v in pairs(list) do
			for _ = 1, v[3] do
				if math.random() < v[2] then
					local item = SpawnPrefab(v[1])
					if v[4] ~= nil then
						v[4](item)
					end
					chest.components.container:GiveItem(item)
				end
			end
		end
		if TUNING.MOD_MODIFIER.MORE_MODIFIERS == 1 then
			local chance1 = math.random() * 100
			local mod_8 = 0.16 * TUNING.MOD_MODIFIER.CHANCE_8 * TUNING.MOD_MODIFIER.PROB_HUNTS_BOSSES * inst.diff/2
			local mod_9 = 0.16 * TUNING.MOD_MODIFIER.CHANCE_9 * TUNING.MOD_MODIFIER.PROB_HUNTS_BOSSES * inst.diff/2
			local mod_num 
			if chance1 < mod_8 then
				mod_num = 8
			end
			local chance2 = math.random() * 100
			if chance2 < mod_9 then
				mod_num = 9
			end
			if mod_num then
				local item_boss = SpawnPrefab(TUNING.MOD_MODIFIER.ITEMBOSSES[math.random(1,#TUNING.MOD_MODIFIER.ITEMBOSSES)])
				if item_boss ~= nil and item_boss.components.mod_modifier then
					local slot = 1
					item_boss.components.mod_modifier:ChangeModifier(slot,nil,mod_num)
					local bundle = SpawnPrefab("gift")
					bundle.components.unwrappable:WrapItems({ item_boss })
					item_boss:Remove()
					chest.components.container:GiveItem(bundle)
				end
			end
		end
	end

	for _, player in ipairs(AllPlayers) do
		if inst:IsNear(player, 70) then
			if player.components.talker then
				player.components.talker:Say(STRINGS.MOD_MODIFIER.TREASURECHASE.WIN)
			end
			player:PushEvent("won_treasurechase", inst.diff)
		end
	end
	inst:Remove()
end

local dig_up_fn = function() end

local function CheckWave(inst,num,digger)
	devprint("CheckWave", inst, num, digger)
	for _,v in ipairs(inst["wave"..num]) do
		if v:IsValid() then
			local pos = GetSpawnPoint(inst:GetPosition()) or inst:GetPosition()
			v.Transform:SetPosition(pos:Get())
			if digger and v.components.combat then
				v.components.combat:SetTarget(digger)
			end
		end
	end

	inst["check_wave"..num] = inst:DoPeriodicTask(3, function(inst)

		digger = digger or FindClosestPlayerToInst(inst, 40, true)
		local isdead = 0
		for _,v in ipairs(inst["wave"..num]) do
			if v:IsValid() and v.components.combat and v.components.health and not v.components.health:IsDead() then
				if digger then
					v.components.combat:SetTarget(digger)
				end
				if TUNING.MOD_MODIFIER.TREASURECHASEDIST > 0 and v.treasurechase_loc and v:GetDistanceSqToPoint(v.treasurechase_loc:Get()) > TUNING.MOD_MODIFIER.TREASURECHASEDIST then
					SpawnPrefab("small_puff").Transform:SetPosition(v.Transform:GetWorldPosition())
					v.Transform:SetPosition(v.treasurechase_loc:Get())
				end
			else
				isdead = isdead + 1
			end
		end
		--[[for k,v in ipairs(inst["wave"..num]) do
			print(k,v)
			if v.components.health then
				print("is dead:",v.components.health:IsDead())
			end
		end
		print(isdead,#inst["wave"..num])]]
		if isdead == #inst["wave"..num] then
			if num == inst.diff + 1 then
				inst:DoTaskInTime(5, Win)
			else
				inst:DoTaskInTime(5, dig_up_fn, num + 1, digger)
			end
			if inst["check_wave"..num] ~= nil then
				inst["check_wave"..num]:Cancel()
				inst["check_wave"..num] = nil
			end
			inst["wave"..num] = {}
		end

	end)
end

dig_up_fn = function(inst, num, digger)
	devprint("dig_up_fn", inst, num, digger)
	inst.waves_started = true
	inst.current_wave = num
	if num == inst.diff + 1 then
		TheNet:Announce(STRINGS.MOD_MODIFIER.TREASURECHASE.FINAL_WAVE)
	else
		TheNet:Announce(string.format(STRINGS.MOD_MODIFIER.TREASURECHASE.WAVE, num))
	end

	SpawnPrefab("shadow_puff_large_front").Transform:SetPosition(inst:GetPosition():Get())
	inst.AnimState:PlayAnimation("wave"..num.."_loop")

	digger = digger or FindClosestPlayerToInst(inst, 40, true)

	for k, v in pairs(opponents_list[inst.diff]) do
		local amount = diff_enemies[inst.diff][num] and diff_enemies[inst.diff][num][k]
		if amount then
			local count = math.random(amount[1],amount[2])
			SpawnEnemies(inst,count, v, inst["wave"..num])
		end
	end

	CheckWave(inst, num, digger)
end

local function init(inst)
    if inst.icon == nil  then
        inst.icon = SpawnPrefab("globalmapicon")
        inst.icon.MiniMapEntity:SetIsFogRevealer(true)
        inst.icon:TrackEntity(inst)
    end
	if inst.diff == nil then
		SetDifficulty(inst)
	end
end


local function onsave(inst, data)
	data.wave_num = inst.current_wave
	data.difficulty = inst.diff
end

local function onload (inst,data)
	if data ~= nil then
		if data.difficulty ~= nil then
			inst.diff = data.difficulty
			if data.wave_num ~= nil then
				inst:DoTaskInTime(5, function()
					local digger = FindClosestPlayerToInst(inst, 20, true)
					if digger then
						dig_up_fn(inst, data.wave_num, digger)
					end
				end)
			end
		end
	end
end

local function fn(Sim)
	local inst = CreateEntity()
	
	inst.entity:AddTransform()
    inst.entity:AddAnimState()
	inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

	
	inst:AddTag("schatztruhe")
	inst:AddTag("maprevealer")


	inst.entity:AddMiniMapEntity()
	inst.MiniMapEntity:SetIcon( "schatztruhe.tex" )
	inst.MiniMapEntity:SetCanUseCache(false)
    inst.MiniMapEntity:SetDrawOverFogOfWar(true)

    inst.AnimState:SetBank("schatztruhe")
    inst.AnimState:SetBuild("schatztruhe")
    inst.AnimState:PlayAnimation("anim_loop")

	inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end	
	
    inst:AddComponent("inspectable")
    inst:AddComponent("maprevealer")

	inst:AddComponent("named")

    inst.waves_started = false

   	inst.wave1 = {}
 	inst.wave2 = {}
	inst.wave3 = {}
	inst.wave4 = {}

    inst:AddComponent("workable")
	inst.components.workable:SetWorkAction(ACTIONS.DIG)
	inst.components.workable:SetWorkLeft(8)
	inst.components.workable:SetOnFinishCallback(function(inst, digger)
		if inst.waves_started == false then 
			dig_up_fn(inst, 1, digger)
		end
	end)
	-- Make it so only players are able to unearth the treasure
	inst.components.workable:SetWorkMultiplierFn(function(inst, worker, numworks)
		if not worker or not worker:HasTag("player") then
			return 0
		end
		return 1
	end)
	--Don't reactivate it!!! It will make problems if you restart the server during a wave
	--inst.components.workable.savestate = true
	
	inst.OnSave = onsave
    inst.OnLoad = onload

	inst.SetDifficulty = SetDifficulty
	inst.DebugMakeEnemies = DebugMakeEnemies

	inst:DoTaskInTime(0, init)
    return inst
end

return Prefab("schatztruhe", fn, assets, prefabs)
