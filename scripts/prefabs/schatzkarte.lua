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
    for k, v in ipairs(offsets) do
        local passable = TheWorld.Map:IsPassableAtPoint(pt.x + v[1],pt.y + v[2],pt.z)
        if not passable then
            return false
        end
    end
    local structures = TheSim:FindEntities(pt.x, pt.y, pt.z, 6, {"structure","birdblocker"})
    if #structures > 0 then
        return false
    end
    return true
end 

local function onread(inst,reader)
    local old_treasures = TheSim:FindFirstEntityWithTag("schatztruhe")
    if old_treasures ~= nil then
        reader.components.talker:Say(STRINGS.MOD_MODIFIER.TREASURECHASE.ANOTHER_CHASE)
        reader.sg:GoToState("idle")
        return
    end

    local pos = reader:GetPosition()
    local offset = FindWalkableOffset(pos, math.random() * 360 * math.pi, math.random(300, 800), 500,nil,nil,CheckForPassable)
    local treasure = SpawnPrefab("schatztruhe")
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


    
    inst:DoTaskInTime(1, function(inst) 
        inst:Remove() 
        reader.sg:GoToState("idle")
        reader.components.talker:Say(STRINGS.MOD_MODIFIER.TREASURECHASE.LOOK_MAP)
    end)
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
	
    inst:AddComponent("simplebook")
    inst.components.simplebook.onreadfn = onread
    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")


    return inst
end

return Prefab( "schatzkarte", fn, assets )