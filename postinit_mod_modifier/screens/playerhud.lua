---------------------------------------------------------------------------------------------------------
local ContainerWidget = require("widgets/containerwidget")
local AnvilForging = require("widgets/anvil_forging")
local Y_AXIS = GetModConfigData("ANVIL_WIDGET_POS_Y")
Y_AXIS = 100

-- We hook the OpenContainer function to open the entire widget when opening the anvil
AddClassPostConstruct("screens/playerhud", function(self)
    local old_OpenContainer = self.OpenContainer
    function self:OpenContainer(container, side, ...)
        if container ~= nil and container.prefab == "anvil" then
            if self.controls.anvil_forging ~= nil then
                self.controls.anvil_forging:Kill()
                self.controls.anvil_forging = nil
            end
            self.controls.anvil_forging = self.controls.top_root:AddChild(AnvilForging(self.owner, container))
            self.controls.anvil_forging:SetPreviousDropdowns()
            self.controls.anvil_forging:SetScale(GLOBAL.TUNING.MOD_MODIFIER.ANVIL_WIDGET)
            self.controls.anvil_forging:SetPosition(0, -450 + Y_AXIS)
            --Compability with UI Drag Zoom MirrorFlip[Client]
            if GLOBAL.TUNING.DRAGZOOMUIMOD and GLOBAL.TUNING.DRAGZOOMUIMOD.processUI then
                --self.controls.anvil_forging._DragZoomUIMod = {}
                --self.controls.anvil_forging._DragZoomUIMod.disablezoom = true
                GLOBAL.TUNING.DRAGZOOMUIMOD.processUI(self.controls.anvil_forging, "anvil_forging")
            end
            -- Set backpack button (necessary after reforging)
            if container and container.replica.container:IsEmpty() then
                self.controls.anvil_forging.backpack_button:Enable()
            else
                self.controls.anvil_forging.backpack_button:Disable()
            end
            -- Do the thing with the container widget
            self.controls.anvil_forging.containerwidget = self.controls.anvil_forging:AddChild(ContainerWidget(self.owner))
            local containerwidget = self.controls.anvil_forging.containerwidget
            containerwidget:SetScale(1)
            containerwidget:Open(container, self.owner)
            local old_Close = containerwidget.Close
            containerwidget.Close = function(widget, ...)
                if self.controls.anvil_forging ~= nil then
                    self.controls.anvil_forging:Kill()
                    self.controls.anvil_forging = nil
                end
                return old_Close(widget, ...)
            end
            self.controls.containers[container] = self.controls.anvil_forging.containerwidget
            self:CloseSpellWheel()
            if container.replica.container:IsEmpty() then
                self.controls.anvil_forging.forge_button:Disable()
            end
            local old_OnItemGet = containerwidget.OnItemGet
            containerwidget.OnItemGet = function(widget, ...)
                self.controls.anvil_forging:UpdateCurrRecipe()
                self.controls.anvil_forging.backpack_button:Disable()
                return old_OnItemGet(widget, ...)
            end
            local old_OnItemLose = containerwidget.OnItemLose
            containerwidget.OnItemLose = function(widget, ...)
                self.controls.anvil_forging.forge_button:Disable()
                self.controls.anvil_forging.backpack_button:Enable()
                return old_OnItemLose(widget, ...)
            end
        else
            return old_OpenContainer(self, container, side, ...)
        end
    end
end)