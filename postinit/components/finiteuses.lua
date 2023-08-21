if GLOBAL.TUNING.MOD_MODIFIER.FINISHED ~= 0 then
    AddClassPostConstruct("components/finiteuses", function(self)
        local old_onload = self.OnLoad
        self.OnLoad = function(self,data)
            if data and data.uses then
                if data.uses <= 0 then
                    data.uses = 1
                    self.was_empty_loaded = true
                end
            end
            return old_onload(self,data)
        end
    end)
end