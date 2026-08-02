local output = false

------------------------------------Debug helpers------------------------------------------------------

if not MODROOT:find("workshop-") then
    TUNING.MOD_MODIFIER.DEV_MODE = true
    GLOBAL.CHEATS_ENABLED = true
    GLOBAL.CHEATS_ENABLE_DPRINT = true
    GLOBAL.require( 'debugkeys' )
    GLOBAL.require( 'debugprint' )
end

if not TUNING.QUEST_COMPONENT or not TUNING.QUEST_COMPONENT.DEV_MODE then
    function GLOBAL.devprint(...)
        if TUNING.MOD_MODIFIER.DEV_MODE then
            print(...)
        end
    end

    function GLOBAL.devdumptable(...)
        if TUNING.MOD_MODIFIER.DEV_MODE then
            GLOBAL.dumptable(...)
        end
    end
    devprint = GLOBAL.devprint
    devdumptable = GLOBAL.devdumptable
else
    devprint = GLOBAL.devprint
    devdumptable = GLOBAL.devdumptable
end


if output then
    local dont_index = {
        world = true,
        cave = true,
        forest = true,
        shard_network = true,
        world_network = true,
        forest_network = true,
        cave_network = true,
        maxwellthrone = true,
        torch = true,
        lantern = true,
        quagmire_parkspike = true,
        quagmire_parkspike_short = true,
        toadling = true,
        mushdrake_red = true,
        rope_bridge_item = true,
        crabclaw = true,
        nutrients_overlay = true,
        nutrients_overlay_visual = true,
        ratgashole = true,
        quagmire_network = true,
        lavaarena_network = true,
        rnelevitator = true,
        snowball_throwable = true,
    }

    --Function to create an already nicely formatted list of all possible magic items

    if TUNING.MOD_MODIFIER.DEV_MODE then
        AddSimPostInit(function()
            if not GLOBAL.TheWorld.ismastersim then
                return
            end
            local prefabs = GLOBAL.loadstring(GLOBAL.io.open("prefabs.txt","r"):read("*all"))()
            --local not_prefabs = GLOBAL.loadstring(GLOBAL.io.open("not_prefabs.txt","r"):read("*all"))()
            local not_prefabs_file = GLOBAL.io.open("not_prefabs.txt","w")
            not_prefabs_file:write("local all_prefabs = {\n")
            for k, v in pairs(GLOBAL.Prefabs) do
                if not dont_index[k] and not prefabs[k] then
                    --if not GLOBAL.pcall(
                    --function()
                    local inst = GLOBAL.Prefabs[k] and GLOBAL.Prefabs[k].fn and GLOBAL.SpawnPrefab(k)
                    if inst then
                        if IsModifiable(inst, true) and inst.components.equippable.equipslot == EQUIPSLOTS.HANDS then
                            devprint("should be modifiable", inst.components.spellcaster == nil, inst.components.blinkstaff == nil,
                                    inst.components.finiteuses ~= nil,inst.components.fueled ~= nil,inst.components.perishable ~= nil,inst.components.armor ~= nil)
                        end
                        if IsModifiable(inst, true) and inst.components.equippable.equipslot == EQUIPSLOTS.HANDS
                                and inst.components.spellcaster == nil and inst.components.blinkstaff == nil
                                and (inst.components.finiteuses ~= nil or inst.components.fueled ~= nil or inst.components.perishable ~= nil or inst.components.armor ~= nil)
                        then
                            prefabs[inst.prefab] = true
                        else
                            not_prefabs_file:write("\t"..k.." = true,\n")
                        end
                        inst:Remove()
                    end
                    --end)
                    --then
                    --devprint("error when spawning", k)
                    --end
                end
            end
            not_prefabs_file:write("}\nreturn all_prefabs")
            print("now writing the changes")
            local a = {}
            for n in pairs(prefabs) do table.insert(a, n) end
            table.sort(a)
            local file = GLOBAL.io.open("prefabs.txt","w")
            print(file)
            file:write("local all_prefabs = {\n")
            local string = "local all_prefabs = {\n"
            for _,k in ipairs(a) do
                string = string.."\n\t"..k.." = true,"
                file:write("\t"..k.." = true,\n")
            end
            string = string.."}\nreturn all_prefabs"
            print(string)
            file:write("}\nreturn all_prefabs")
            file:close()
        end)
    end

end

--------------------------------------Console commands---------------------------------------------------

function GLOBAL.c_changemodifier(pos,att,mod,inst)
    if not inst then
        inst = GLOBAL.ConsoleWorldEntityUnderMouse()
        if not inst then
            return
        end
    end
    if inst.components.mod_modifier == nil then
        print("[Modifier]",inst,"is not modifiable!")
        return
    end
    local before = inst.components.mod_modifier:GetAllValues()
    inst.components.mod_modifier:ChangeModifier(pos,att,mod)
    local after = inst.components.mod_modifier:GetAllValues()
    for k,v in pairs(after) do
        local prev_val = (before[k][pos]) or "nil"
        print("[Modifier] Changed "..tostring(k).." from value "..prev_val.." to value "..tostring(after[k][pos]))
    end
end

