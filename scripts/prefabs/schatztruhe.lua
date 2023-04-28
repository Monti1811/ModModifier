local assets =
{
	Asset("ANIM", "anim/schatztruhe.zip"),

}

local prefabs =
{
	"collapse_small",
}

local treasure_list = {

	beforeday100 = {
		{"adamantit_ore", TUNING.MOD_MODIFIER.ADAMANTIT, 7},
		{"redgem", 0.1, 10},
		{"bluegem", 0.1, 10},
		{"purplegem", 0.1, 10},
		{"livinglog", 0.1, 10},
		{"gears", 0.25, 6},
	},

	afterday100 = {
		{"adamantit_ore", TUNING.MOD_MODIFIER.ADAMANTIT, 15},
		{"yellowgem", 0.1, 3},
		{"greengem", 0.1, 2},
		{"orangegem", 0.1, 2},
		{"livinglog", 0.1, 8},
		{"gears", 0.25, 4},
		{"dragonfruit", 0.3, 4},
		{"yellowamulet", 0.05, 3},
		{"orangeamulet", 0.05, 3},
		{"purpleamulet", 0.05, 3},
	},
}

local opponents_list = {

	beforeday100 = {
	
		bosses = {

		"spiderqueen",
		"warg",

		},

		epics = {

		
		"leif",
		"rook",
		"bishop",
		"knight",
		"pigguard",

		},

		opponents = {

		"spider",
		"spider_warrior",
		"spider_spitter",
		"hound",
		"frog",
		"bee",

		},

	},

	afterday100 = {
	
		bosses = {

		"stalker",
		"spat"

		},

		epics = {

		"spiderqueen",
		"leif",
		"rook",
		"bishop",
		"knight",
		"pigguard",
		"koalefant_summer",
		"warg",

		},

		opponents = {

		"spider",
		"spider_warrior",
		"spider_spitter",
		"spider_hider",
		"spider_dropper",
		"spider_moon",
		"merm",
		"mermguard",
		"tentacle",
		"tallbird",
		"hound",
		"clayhound",
		"mutatedhound",
		"walrus",
		"bunnyman",
		"beeguard",
		"mushgnome",
		"lightninggoat",

		},

	},
}


local digupfns = {
	dig_up1 = function() end,
	dig_up2 = function() end,
	dig_up3 = function() end,
	dig_up4 = function() end,
	dig_up5 = function() end,
}

local function SpawnEnemies(inst,quantity,tab,wave)
	local pos = Vector3(inst.Transform:GetWorldPosition())
	for count = 1,quantity do
		local _enemy = tab[math.random(1,#tab)]
		local enemy = SpawnPrefab(_enemy)
		if enemy.prefab == "lightninggoat" then
			enemy:PushEvent("lightningstrike")
		end
   		enemy.persists = false
		enemy.treasurechase_loc = pos
		table.insert(wave,enemy)
	end
end

local function NoHoles(pt)
	local ents = TheSim:FindEntities(pt.x, pt.y, pt.z, 1, {"structure"})
	if next(ents) == nil then
    	return not TheWorld.Map:IsPointNearHole(pt)
    else
    	return false
    end
end


local function GetSpawnPoint(pt)
	--print("GetSpawnPoint",pt)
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

local function CheckWave(inst,num,digger)
	for k,v in ipairs(inst["wave"..num]) do
		local pos = GetSpawnPoint(inst:GetPosition()) or inst:GetPosition()
		v.Transform:SetPosition(pos:Get())
		if digger and v.components.combat then
			v.components.combat:SetTarget(digger)
		end
	end

	inst["check_wave"..num] = inst:DoPeriodicTask(3, function(inst)

		digger = digger or GetClosestInstWithTag("player",inst,30)
		local isdead = 0
		for _,v in ipairs(inst["wave"..num]) do
			if not v:IsValid() or not v.components.health or v.components.health:IsDead() then
				isdead = isdead + 1
			elseif v:IsValid() and v.components.combat then
				if digger then
					v.components.combat:SetTarget(digger)
				end
				if TUNING.MOD_MODIFIER.TREASURECHASEDIST > 0 and v.treasurechase_loc and v:GetDistanceSqToPoint(v.treasurechase_loc:Get()) > TUNING.MOD_MODIFIER.TREASURECHASEDIST then
					SpawnPrefab("small_puff").Transform:SetPosition(v.Transform:GetWorldPosition()) 
					v.Transform:SetPosition(v.treasurechase_loc:Get())
				end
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

			inst:DoTaskInTime(5, digupfns["dig_up"..(num+1)] ,digger)
			if inst["check_wave"..num] ~= nil then
				inst["check_wave"..num]:Cancel()
				inst["check_wave"..num] = nil
			end	
		end

	end)
end

digupfns.dig_up4 = function(inst)
	TheNet:Announce("You won!")
	if inst.check_wave3 ~= nil then
		inst.check_wave3:Cancel()
		inst.check_wave3 = nil
	end
	SpawnPrefab("shadow_puff_large_front").Transform:SetPosition(inst:GetPosition():Get())
	SpawnPrefab("collapse_small").Transform:SetPosition(inst:GetPosition():Get())
	local chest = SpawnPrefab("treasurechest")
	local pos = inst:GetPosition()
	chest.Transform:SetPosition(pos:Get())
	if chest.components.container then
		local list = TheWorld.state.cycles < 100 and treasure_list.beforeday100 or treasure_list.afterday100
		for k, v in pairs(list) do
			for i = 1, v[3] do
				if math.random() < v[2] then
					chest.components.container:GiveItem(SpawnPrefab(v[1]))
				end
			end
		end
		if TUNING.MOD_MODIFIER.MORE_MODIFIERS == 1 then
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
				local item_boss = SpawnPrefab(TUNING.MOD_MODIFIER.ITEMBOSSES[math.random(1,#TUNING.MOD_MODIFIER.ITEMBOSSES)])
				if item_boss ~= nil and item_boss.components.mod_modifier then
					local slot = 1
					item_boss.components.mod_modifier:ChangeModifier(slot,nil,mod_num)
					chest.components.container:GiveItem(item_boss)
				end
			end
		end
	end
	chest:RemoveComponent("burnable")
	chest:RemoveComponent("propagator")
	local players = TheSim:FindEntities(pos.x,pos.y,pos.z,30,{"player"})
	for k,v in ipairs(players) do
		if v.components.talker then
			v.components.talker:Say(STRINGS.MOD_MODIFIER.TREASURECHASE.WIN)
		end
		v:PushEvent("won_treasurechase")
	end
	inst:Remove()
end


digupfns.dig_up3 = function(inst, digger) 
	TheNet:Announce("The final Wave starts now! Kill all enemies!") 
	inst.AnimState:PlayAnimation("wave3")
	
	if inst.check_wave2 ~= nil then
		inst.check_wave2:Cancel()
		inst.check_wave2 = nil
	end

	SpawnPrefab("shadow_puff_large_front").Transform:SetPosition(inst:GetPosition():Get())
	--wave 1
	digger = digger or GetClosestInstWithTag("player",inst,20)

	local count_enemies = math.random(math.floor(TUNING.MOD_MODIFIER.HUNTS*4),math.ceil(TUNING.MOD_MODIFIER.HUNTS*5))
	local count_epics = math.random(math.floor(TUNING.MOD_MODIFIER.HUNTS*1),math.ceil(TUNING.MOD_MODIFIER.HUNTS*2))
	local count_boss = math.random(math.floor(TUNING.MOD_MODIFIER.HUNTS*0),math.ceil(TUNING.MOD_MODIFIER.HUNTS*1))

	if TheWorld.state.cycles < 100 then
		SpawnEnemies(inst,count_enemies,opponents_list.beforeday100.opponents,inst.wave3)
		SpawnEnemies(inst,count_epics,opponents_list.beforeday100.epics,inst.wave3)
		SpawnEnemies(inst,count_boss,opponents_list.beforeday100.bosses,inst.wave3)
	else
		SpawnEnemies(inst,count_enemies,opponents_list.afterday100.opponents,inst.wave3)
		SpawnEnemies(inst,count_epics,opponents_list.afterday100.epics,inst.wave3)
		SpawnEnemies(inst,count_boss,opponents_list.afterday100.bosses,inst.wave3)
	end

	CheckWave(inst,3,digger)
end

digupfns.dig_up2 = function(inst, digger) 
	TheNet:Announce("Wave 2 starts now! Kill all enemies!")
	inst.AnimState:PlayAnimation("wave2")

	if inst.check_wave1 ~= nil then
		inst.check_wave1:Cancel()
		inst.check_wave1 = nil
	end

	SpawnPrefab("shadow_puff_large_front").Transform:SetPosition(inst:GetPosition():Get())
	--wave 1
	digger = digger or GetClosestInstWithTag("player",inst,20)

	local count_enemies = math.random(math.floor(TUNING.MOD_MODIFIER.HUNTS*4),math.ceil(TUNING.MOD_MODIFIER.HUNTS*5))
	local count_epics = math.random(math.floor(TUNING.MOD_MODIFIER.HUNTS*1),math.ceil(TUNING.MOD_MODIFIER.HUNTS*2))
	local count_boss = math.random(math.floor(TUNING.MOD_MODIFIER.HUNTS*0),math.ceil(TUNING.MOD_MODIFIER.HUNTS*1))

	if TheWorld.state.cycles < 100 then
		SpawnEnemies(inst,count_enemies,opponents_list.beforeday100.opponents,inst.wave2)
		SpawnEnemies(inst,count_epics,opponents_list.beforeday100.epics,inst.wave2)
		--SpawnEnemies(inst,count_boss,opponents_list.beforeday100.bosses,inst.wave2)
	else
		SpawnEnemies(inst,count_enemies,opponents_list.afterday100.opponents,inst.wave2)
		SpawnEnemies(inst,count_epics,opponents_list.afterday100.epics,inst.wave2)
		--SpawnEnemies(inst,count_boss,opponents_list.afterday100.bosses,inst.wave2)
	end

	CheckWave(inst,2,digger)
end

digupfns.dig_up1 = function(inst, digger) 
	inst.waves_started = true
	TheNet:Announce("Wave 1 starts now! Kill all enemies!")
	SpawnPrefab("shadow_puff_large_front").Transform:SetPosition(inst:GetPosition():Get())
	inst.AnimState:PlayAnimation("wave1")
	--wave 1
	digger = digger or GetClosestInstWithTag("player",inst,20)

	local count_enemies = math.random(math.floor(TUNING.MOD_MODIFIER.HUNTS*4),math.ceil(TUNING.MOD_MODIFIER.HUNTS*6))
	local count_epics = math.random(math.floor(TUNING.MOD_MODIFIER.HUNTS*0.5),math.ceil(TUNING.MOD_MODIFIER.HUNTS*2))
	local count_boss = math.random(math.floor(TUNING.MOD_MODIFIER.HUNTS*0.5),math.ceil(TUNING.MOD_MODIFIER.HUNTS*1))

	if TheWorld.state.cycles < 100 then
		SpawnEnemies(inst,count_enemies,opponents_list.beforeday100.opponents,inst.wave1)
		--SpawnEnemies(inst,count_epics,opponents_list.beforeday100.epics,inst.wave1)
		--SpawnEnemies(inst,count_boss,opponents_list.beforeday100.bosses,inst.wave1)
	else
		SpawnEnemies(inst,count_enemies,opponents_list.afterday100.opponents,inst.wave1)
		--SpawnEnemies(inst,count_epics,opponents_list.afterday100.epics,inst.wave1)
		--SpawnEnemies(inst,count_boss,opponents_list.afterday100.bosses,inst.wave1)
	end

	CheckWave(inst,1,digger)
end



local function init(inst)
    if inst.icon == nil  then
        inst.icon = SpawnPrefab("globalmapicon")
        inst.icon.MiniMapEntity:SetIsFogRevealer(true)
        inst.icon:TrackEntity(inst)
    end
    if TUNING.MOD_MODIFIER.FIRE_HOUNDS_ENABLED then
		table.insert(opponents_list.beforeday100.opponents, "firehound")
		table.insert(opponents_list.afterday100.opponents, "firehound")
	end

	if TUNING.MOD_MODIFIER.ICE_HOUNDS_ENABLED then
		table.insert(opponents_list.beforeday100.opponents, "icehound")
		table.insert(opponents_list.afterday100.opponents, "icehound")
	end
end


local function onsave(inst, data)
	if inst.check_wave1 ~= nil then
		data.check_wave1 = true
	end
	if inst.check_wave2 ~= nil then
		data.check_wave2 = true
	end
	if inst.check_wave3 ~= nil then
		data.check_wave3 = true
	end
end

local function onload (inst,data)
	if data ~= nil then
		if data.check_wave1 ~= nil then
			digupfns.dig_up1(inst)
		end
		if data.check_wave2 ~= nil then
			digupfns.dig_up2(inst)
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
    inst.AnimState:PlayAnimation("anim")
	
	
	inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end	
	
    inst:AddComponent("inspectable")
    inst:AddComponent("maprevealer")

    inst.waves_started = false

   	inst.wave1 = {}
 	inst.wave2 = {}
	inst.wave3 = {}

    inst:AddComponent("workable")
	inst.components.workable:SetWorkAction(ACTIONS.DIG)
	inst.components.workable:SetWorkLeft(8)
	inst.components.workable:SetOnFinishCallback(function(inst, digger)
		if inst.waves_started == false then 
			digupfns.dig_up1(inst, digger)
		end
	end)
	--Don't reactivate it!!! It will make problems if you restart the server during a wave
	--inst.components.workable.savestate = true
	
	--inst.OnSave = onsave 
    --inst.OnLoad = onload

	inst:DoTaskInTime(0, init)
    return inst
end

return Prefab( "schatztruhe", fn, assets, prefabs )
