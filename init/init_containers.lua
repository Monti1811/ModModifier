local containers = require "containers"

-----------------------Container Anvil---------------------------------------

local anvil =
{
    widget =
    {
        slotpos =
        {
            Vector3(0, 0, 0),
        },
        slotbg =
        {
            { image = "item_slot.tex", atlas = "images/mod_modifier_images.xml" },
        },
        --bgscale = 0.33,
        --animbank = "ui_chest_3x3",
        --animbuild = "ui_chest_3x3",
        pos = Vector3(150, 100, 0),
        side_align_tip = 100,
        --[[buttoninfo =
        {
            text = STRINGS.MOD_MODIFIER.WIDGET.BACKPACK,
            position = Vector3(0, -65, 0),
        }]]
    },
    acceptsstacks = false,
    type = "cooker",
}

function anvil.itemtestfn(container, item, slot)
    return IsModifiable(item, GLOBAL.TheWorld.ismastersim)
end


--[[function anvil.widget.buttoninfo.fn(inst, doer)
    if inst.components.container ~= nil then
        GLOBAL.BufferedAction(doer, inst, GLOBAL.ACTIONS.FORGE_BACKPACK):Do()
    elseif inst.replica.container ~= nil and not inst.replica.container:IsBusy() then
        GLOBAL.SendRPCToServer(GLOBAL.RPC.DoWidgetButtonAction, GLOBAL.ACTIONS.FORGE_BACKPACK.code, inst, GLOBAL.ACTIONS.FORGE_BACKPACK.mod_name)
    end
end

function anvil.widget.buttoninfo.validfn(inst)
	local isfull = inst.replica.container ~= nil and inst.replica.container:IsFull()
    return not isfull
end
]]

local function PlaceBackPackInAnvil(player, anvil)
    local backpack = GLOBAL.GetClosestInstWithTag("backpack",anvil,3)
    --devprint("PlaceBackPackInAnvil",player, anvil, backpack)
    if backpack and backpack.components.equippable and backpack.components.equippable.isequipped == false then
        if backpack.components.container:IsEmpty() then
            anvil.components.container:GiveItem(backpack)
        else
            player.components.talker:Say(STRINGS.MOD_MODIFIER.ANVIL.BACKPACK_NOT_EMPTY)
        end
    end
end

AddModRPCHandler("ModModifier", "PlaceBackPackInAnvil", PlaceBackPackInAnvil)

local function CloseAnvil(player, anvil)
    if anvil then
        anvil.components.container:Close(player)
    end
end

AddModRPCHandler("ModModifier", "CloseAnvil", CloseAnvil)

containers.params.anvil = anvil

containers.params.treasurechasechest = GLOBAL.deepcopy(containers.params.supertacklecontainer)
containers.params.treasurechasechest.itemtestfn = nil

containers.MAXITEMSLOTS = math.max(containers.MAXITEMSLOTS,30)