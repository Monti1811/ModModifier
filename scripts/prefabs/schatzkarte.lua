local assets =
{
	Asset("ANIM", "anim/schatzkarte.zip"),
}

local offsets = {
    {6,0},
    {6,6},
    {-6,6},
    {6,-6},
    {-6,0},
    {0,6},
    {0,-6},
    {-6,-6},
}

local function CheckForPassable(pt)
    -- Island adventure check because treasures can otherwise spawn on the water
    if rawget(_G, "IsOnWater") ~= nil and IsOnWater(pt.x, pt.y, pt.z, true, nil, true, true) then
        return false
    end
    for k, v in ipairs(offsets) do
        local passable = TheWorld.Map:IsPassableAtPoint(pt.x + v[1],pt.y + v[2],pt.z, nil, true)
        if not passable then
            return false
        end
    end
    local structures = TheSim:FindEntities(pt.x, pt.y, pt.z, 3, nil, nil, {"structure","birdblocker"})
    if #structures > 0 then
        return false
    end
    if TheWorld.Map:GetTileAtPoint(pt.x, pt.y, pt.z) == WORLD_TILES.FARMING_SOIL then
        return false
    end
    return true
end 

local function onread(inst,reader)
    if inst.hasread then
        return
    end
    local pos = reader:GetPosition()
    local offset = FindWalkableOffset(pos, math.random() * 360 * math.pi, math.random(300, 800), 500, false, nil, CheckForPassable)
    local treasure = SpawnPrefab("schatztruhe")
    treasure:SetDifficulty(inst.diff)
    if offset then
        local spawn_pos = pos + offset
        treasure.Transform:SetPosition(spawn_pos:Get())
    end

    if treasure then
        local x, y, z = treasure.Transform:GetWorldPosition()
        if reader.player_classified ~= nil then
            reader.player_classified.revealmapspot_worldx:set(x)
            reader.player_classified.revealmapspot_worldz:set(z)
            reader.player_classified.revealmapspotevent:push()

            reader:DoStaticTaskInTime(4*FRAMES, function()
                reader.player_classified.MapExplorer:RevealArea(x, y, z, true, true)
            end)
        end
    end 

    inst.hasread = true
    
    inst:DoTaskInTime(1, function(inst) 
        inst:Remove() 
        reader.sg:GoToState("idle")
        --reader.components.talker:Say(STRINGS.MOD_MODIFIER.TREASURECHASE.LOOK_MAP)
    end)
end

local function getRandomDiff()
    local days = TheWorld.state.cycles
    local difficulties = TUNING.MOD_MODIFIER.HUNTS_DIFF_FN[TUNING.MOD_MODIFIER.HUNTS_DIFFICULTY](days)
    local res = weighted_random_choice(difficulties)
    --devprint("getRandomDiff", difficulties[1],difficulties[2],difficulties[3], res)
    return res
end

local function SetDifficulty(inst, diff)
    inst.diff = diff or getRandomDiff()
    inst.components.named:SetName(string.format("%s: %s", STRINGS.NAMES.SCHATZKARTE, STRINGS.MOD_MODIFIER.NAMES["SCHATZKARTE_DIFF_"..inst.diff]))
end

local function init(inst)
    if inst.diff == nil then
        SetDifficulty(inst)
    end
    if TheWorld.schatzkarten_zahl == nil then
        TheWorld.schatzkarten_zahl = 0
    end
    TheWorld.schatzkarten_zahl = TheWorld.schatzkarten_zahl + 1
end

local function OnSave(inst, data)
    data.diff = inst.diff
end

local function OnLoad(inst,data)
    if data ~= nil then
        if data.difficulty ~= nil then
            inst.diff = data.difficulty
        end
    end
end

local function fn(Sim)
	local inst = CreateEntity()
	
	inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    --inst:AddTag("FX")
    --inst:AddTag("NOCLICK")
    inst.AnimState:SetBank("schatzkarte")
    inst.AnimState:SetBuild("schatzkarte")
    inst.AnimState:PlayAnimation("idle_loop")

    MakeInventoryPhysics(inst)

    inst:AddTag("schatzkarte")

    inst.AnimState:SetScale(0.7, 0.7)
	
	inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("named")
	
    inst:AddComponent("simplebook")
    inst.components.simplebook.onreadfn = onread
    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")

    inst.SetDifficulty = SetDifficulty

    inst:DoTaskInTime(0, init)

    inst.OnLoad = OnLoad
    inst.OnSave = OnSave


    return inst
end

return Prefab( "schatzkarte", fn, assets )