--[[
if EQUIPSLOTS.NECK or EQUIPSLOTS.BACK or EQUIPSLOTS.WAIST then
    local function FixForExtraEquipSlots(inst)
        inst:DoTaskInTime(0, function()
            if not GLOBAL.TheWorld.ismastersim then
                return inst
            end
            local function AddVar()
                inst.equip_event_casted = true
            end
            --Add the listening events in first place so that they called first thing when the equip event is run
            local function AddListener(t, event, inst, fn)
                local listeners = t[event]
                if not listeners then
                    listeners = {}
                    t[event] = listeners
                end

                local listener_fns = listeners[inst]
                if not listener_fns then
                    listener_fns = {}
                    listeners[inst] = listener_fns
                end

                --source.event_listeners[event][self][1]

                table.insert(listener_fns, 1,  fn)
            end
            if not inst.event_listeners then
                inst.event_listeners = {}
            end
            AddListener(inst.event_listeners, "equip", inst, AddVar)
            AddListener(inst.event_listeners, "unequip", inst, AddVar)
            if not inst.event_listening then
                inst.event_listening = {}
            end
            AddListener(inst.event_listening, "equip", inst, AddVar)
            AddListener(inst.event_listening, "unequip", inst, AddVar)

            --Remove the var after the equip fn have been run
            local function RemoveVar()
                inst.equip_event_casted = nil
            end
            inst:ListenForEvent("equip", RemoveVar)
            inst:ListenForEvent("unequip", RemoveVar)
        end)
    end
    AddPlayerPostInit(FixForExtraEquipSlots)
end
]]