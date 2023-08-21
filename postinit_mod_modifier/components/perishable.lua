if GLOBAL.TUNING.MOD_MODIFIER.FINISHED ~= 0 then
    AddClassPostConstruct("components/perishable", function(self)
        local old_onload = self.OnLoad
        self.OnLoad = function(self,data)
            if data and data.time then
                if data.time <= 0 then
                    data.time = 5
                    data.paused = nil
                    self.was_empty_loaded = true
                end
            end
            return old_onload(self,data)
        end
    end)
else
    AddClassPostConstruct("components/perishable", function(self)
        local old_onload = self.OnLoad
        self.OnLoad = function(self,data)
            if data and data.time then
                if data.time <= 0 then
                    self.inst:DoTaskInTime(0.2, function()
                        self:Perish()
                    end)
                end
            end
            return old_onload(self,data)
        end
    end)
end