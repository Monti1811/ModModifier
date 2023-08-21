
--Remove zooming when scrolling on dropdowns
local function IsCursorOnHUD()
    local input = GLOBAL.TheInput
    return input.hoverinst and input.hoverinst.Transform == nil and input.hoverinst.entity:IsVisible()
end


--Stop playercontroller from equipping weapons that should be recycled
AddComponentPostInit("playercontroller",function(self)
    local old_DoActionAutoEquip = self.DoActionAutoEquip
    function self:DoActionAutoEquip(buffaction,...)
        if buffaction.action == GLOBAL.ACTIONS.MODIFIER_RECYCLE then
            return
        end
        return old_DoActionAutoEquip(self,buffaction,...)
    end

    if GLOBAL.TUNING.MOD_MODIFIER.RETICULE then
        --If we want reticules to work correctly, we need to overwrite all functions that check aoe with our new component
        local old_IsAOETargeting = self.IsAOETargeting
        function self:IsAOETargeting(...)
            if self.reticule ~= nil and self.reticule.inst.components.mod_modifier_aoetargeting ~= nil then
                return true
            else
                return old_IsAOETargeting(self,...)
            end
        end

        local old_HasAOETargeting = self.HasAOETargeting
        function self:HasAOETargeting(...)
            local item = self.inst.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
            return item ~= nil
                    and item.components.mod_modifier_aoetargeting ~= nil
                    and item.components.mod_modifier_aoetargeting:IsEnabled()
                    or old_HasAOETargeting(self,...)
        end

        --Helper function to check if this spell has a aoe spell and a normal target spell
        function self:HasDualAOETargeting()
            local item = self.inst.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
            return item ~= nil
                    and item.components.mod_modifier_aoetargeting ~= nil
                    and item.components.mod_modifier_aoetargeting:IsEnabled()
                    --TODO: Rewrite this to a function that checks for a specific attribute
                    and item:HasTag("mod_modified_9")
        end

        local old_TryAOETargeting = self.TryAOETargeting
        function self:TryAOETargeting(...)
            local item = self.inst.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
            if item ~= nil and item.components.mod_modifier_aoetargeting ~= nil and item.components.mod_modifier_aoetargeting:IsEnabled() then
                item.components.mod_modifier_aoetargeting:StartTargeting()
            else
                return old_TryAOETargeting(self,...)
            end
        end

        local old_CancelAOETargeting = self.CancelAOETargeting
        function self:CancelAOETargeting(...)
            if self.reticule ~= nil and self.reticule.inst.components.mod_modifier_aoetargeting ~= nil then
                self.reticule.inst.components.mod_modifier_aoetargeting:StopTargeting()
            else
                return old_CancelAOETargeting(self,...)
            end
        end

        -- We need to overwrite leftclick so that it checks correctly if our new component is there.
        -- The code is an exact copy of the case if aoetargeting was active
        local old_OnLeftClick = self.OnLeftClick
        function self:OnLeftClick(...)
            if self:IsAOETargeting() and self.reticule.inst.components.mod_modifier_aoetargeting ~= nil then
                local canrepeatcast = self.reticule.inst.components.mod_modifier_aoetargeting:CanRepeatCast()
                if self:IsBusy() and not (canrepeatcast and self.inst:HasTag("canrepeatcast")) then
                    GLOBAL.TheFocalPoint.SoundEmitter:PlaySound("dontstarve/HUD/click_negative", nil, .4)
                    self.reticule:Blip()
                    return
                end
                local act = self:GetRightMouseAction()
                if act == nil or act.action ~= GLOBAL.ACTIONS.CASTAOE then
                    return
                end
                self.reticule:PingReticuleAt(act:GetDynamicActionPoint())
                if not (canrepeatcast and self.reticule.inst.components.mod_modifier_aoetargeting:ShouldRepeatCast(self.inst)) then
                    self:CancelAOETargeting()
                end
                if self.ismastersim then
                    self.inst.components.combat:SetTarget(nil)
                else
                    local spellbook, spell_id
                    local mouseover, platform, pos_x, pos_z
                    --These actions use reticule position
                    platform = act.pos.walkable_platform
                    pos_x = act.pos.local_pt.x
                    pos_z = act.pos.local_pt.z

                    local controlmods = self:EncodeControlMods()
                    if self.locomotor == nil then
                        self.remote_controls[0] = 0
                        -- NOTES(JBK): Does not call locomotor component functions needed for pre_action_cb, manual call here.
                        if act.action.pre_action_cb ~= nil then
                            act.action.pre_action_cb(act)
                        end
                        GLOBAL.SendRPCToServer(GLOBAL.RPC.LeftClick, act.action.code, pos_x, pos_z, mouseover, nil, controlmods, act.action.canforce, act.action.mod_name, platform, platform ~= nil, spellbook, spell_id)
                    elseif self:CanLocomote() then
                        act.preview_cb = function()
                            self.remote_controls[0] = 0
                            local isreleased = not GLOBAL.TheInput:IsControlPressed(0)
                            GLOBAL.SendRPCToServer(GLOBAL.RPC.LeftClick, act.action.code, pos_x, pos_z, mouseover, isreleased, controlmods, nil, act.action.mod_name, platform, platform ~= nil, spellbook, spell_id)
                        end
                    end
                end
                return self:DoAction(act)
            end
            return old_OnLeftClick(self,...)
        end
    end

    local old_DoCameraControl = self.DoCameraControl
    function self:DoCameraControl()
        if not ((GLOBAL.TheInput:IsControlPressed(9--[[CONTROL_ZOOM_IN]]) or GLOBAL.TheInput:IsControlPressed(10--[[CONTROL_ZOOM_OUT]])) and IsCursorOnHUD() ) then
            if old_DoCameraControl ~= nil then
                old_DoCameraControl(self)
            end
        end

    end
end)
