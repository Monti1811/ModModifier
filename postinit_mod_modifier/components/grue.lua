AddClassPostConstruct("components/grue", function(self)
    local old_start = self.Start
    self.Start = function(self)
        local ret = old_start(self)
        if self.inst and self.inst.gruesomemod then
            local old_hittime = self.nextHitTime
            local old_soundtime = self.nextSoundTime
            if old_hittime and old_soundtime then
                self.nextHitTime = old_hittime * self.inst.gruesomemod/3
                self.nextSoundTime = old_soundtime * self.inst.gruesomemod/3
            end
        end
        return ret
    end
end)