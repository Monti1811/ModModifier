
if GLOBAL.TUNING.MOD_MODIFIER.RETICULE then
    --Add a possibility to scale the reticule
    AddComponentPostInit("reticule",function(self)
        local old_CreateReticule = self.CreateReticule
        function self:CreateReticule(...)
            local ret = old_CreateReticule(self,...)
            if self.reticule and self.scale then
                self.reticule.AnimState:SetScale(self.scale,self.scale,self.scale)
            end
            return ret
        end

        local old_PingReticuleAt = self.PingReticuleAt
        function self:PingReticuleAt(pos,...)
            if self.scale ~= nil then
                if self.pingprefab ~= nil and pos ~= nil then
                    local platform
                    if pos:is_a(GLOBAL.DynamicPosition) then
                        platform = pos.walkable_platform
                        pos = pos:GetPosition()
                    end
                    if pos ~= nil then
                        local ping = GLOBAL.SpawnPrefab(self.pingprefab)
                        if ping ~= nil then
                            ping.AnimState:SetMultColour(GLOBAL.unpack(self.validcolour))
                            ping.AnimState:SetAddColour(.2, .2, .2, 0)
                            ping.AnimState:SetScale(self.scale,self.scale,self.scale)
                            if self.updatepositionfn ~= nil then
                                self.updatepositionfn(self.inst, pos, ping)
                            else
                                pos.x = pos.x or 0
                                pos.z = pos.z or 0
                                ping.Transform:SetPosition(pos.x, 0, pos.z)
                            end
                            if platform ~= nil then
                                --Assume valid otherwise pos would've been nil
                                --assert(platform:IsValid())
                                ping.Transform:SetPosition(platform.entity:WorldToLocalSpace(ping.Transform:GetWorldPosition()))
                                ping.entity:SetParent(platform.entity)
                                ping:ListenForEvent("onremove", function()
                                    ping.Transform:SetPosition(ping.Transform:GetWorldPosition())
                                    ping.entity:SetParent(nil)
                                end, platform)
                            end
                        end
                    end
                end
            else
                old_PingReticuleAt(self,pos,...)
            end
        end
    end)
end
