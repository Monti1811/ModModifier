AddClassPostConstruct("components/sewing", function(self)
    local old_sewing = self.DoSewing
    self.DoSewing = function(self,target,doer,...)
        if target and target.components.equippable then
            if target.components.equippable.restrictedtag == "this should not be equipped" then
                target.components.equippable.restrictedtag = nil
            end
        end
        if old_sewing ~= nil then
            return old_sewing(self,target,doer,...)
        end
    end
end)