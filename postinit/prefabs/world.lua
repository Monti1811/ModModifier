----------------------------Treasure Map Code---------------------------------

local function NoHoles(pt)
    return not GLOBAL.TheWorld.Map:IsPointNearHole(pt)
end

local function TryTreasureMapSpawn(inst)
    if not inst.ismastersim then
        return
    end
    if inst.schatzkarten_zahl and inst.schatzkarten_zahl > 10 then
        return
    end
    local players = GLOBAL.AllPlayers
    for k,v in ipairs(players) do
        local luck = math.random()
        if luck < TUNING.MOD_MODIFIER.HUNTS_PROB then
            local polly = GLOBAL.SpawnPrefab("polly_rogers")
            local x,y,z = v:GetPosition():Get()
            local offset = GLOBAL.FindWalkableOffset(GLOBAL.Vector3(x,y,z), 2 * GLOBAL.PI * math.random(), math.random(3,7), 8, true, false, NoHoles)
            if offset then
                polly:StopBrain()
                polly.Transform:SetPosition(x + offset.x, 25, z + offset.z)
                polly.sg:GoToState("fall_to_death")
                return
            end
        end
    end
end

AddPrefabPostInit("world", function(inst)
    if not inst.ismastersim then
        return inst
    end
    inst:WatchWorldState("cycles", TryTreasureMapSpawn)
    inst:WatchWorldState("season", TryTreasureMapSpawn)
    return inst
end)