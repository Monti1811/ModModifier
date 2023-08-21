-----------------------------------------Anvil Widget----------------------------------------------

--modimport("scripts/modifier_util/anvil_widget.lua")

AddClassPostConstruct("widgets/containerwidget", function(self)
    local old_OnOpen = self.Open
    self.Open = function(self,container,doer,...)
        local widget = container.replica.container:GetWidget()
        local ret = old_OnOpen(self,container,doer,...)
        if widget.bgscale ~= nil then
            self.bganim:SetScale(widget.bgscale)
        end
        return ret
    end
end)