if TUNING.MOD_MODIFIER.RETICULE then

    -- We need to still to let the player do the normal castspell for a target if they also have an aoe spell, this is done here
    local function getAOEAction(all_actions)
        for index, action in ipairs(all_actions) do
            if action.action == GLOBAL.ACTIONS.CASTSPELL then
                return action
            end
        end
    end

    local mod_AOEs = {
        [GLOBAL.STRINGS.ACTIONS.CASTAOE["HEAL"]] = true,
        [GLOBAL.STRINGS.ACTIONS.CASTAOE["HEATCOLD"]] = true,
        [GLOBAL.STRINGS.ACTIONS.CASTAOE["SNARE+TENTACLE"]] = true,
    }
    local function isModAOEAction(action)
        return mod_AOEs[action:GetActionString()] ~= nil
    end

    AddComponentPostInit("playeractionpicker", function(self)
        local old_DoGetMouseActions = self.DoGetMouseActions
        function self:DoGetMouseActions(position, target, spellbook, ...)
            if position == nil then
                if GLOBAL.TheInput:GetHUDEntityUnderMouse() ~= nil then
                    return
                end
            end
            local lmb, rmb = old_DoGetMouseActions(self, position, target, spellbook, ...)
            if lmb == nil then
                local isaoetargeting = self.inst.components.playercontroller:IsAOETargeting()
                local wantsdualaoetargeting = not isaoetargeting and self.inst.components.playercontroller:HasDualAOETargeting()
                if position == nil then
                    if GLOBAL.TheInput:GetHUDEntityUnderMouse() ~= nil then
                        return
                    end
                    if isaoetargeting then
                        position = self.inst.components.playercontroller:GetAOETargetingPos()
                    else
                        position = GLOBAL.TheInput:GetWorldPosition()
                        target = target or GLOBAL.TheInput:GetWorldEntityUnderMouse()
                    end
                end
                local cansee
                if target ~= nil then
                    cansee = target == self.inst or GLOBAL.CanEntitySeeTarget(self.inst, target)
                    if cansee and wantsdualaoetargeting then
                        local all_actions = self:GetRightClickActions(position, target, spellbook)
                        rmb = getAOEAction(all_actions)
                    end
                end
            end
            return lmb, rmb
        end
        local old_GetRightClickActions = self.GetRightClickActions
        function self:GetRightClickActions(position, target, spellbook, ...)
            local actions = old_GetRightClickActions(self, position, target, spellbook, ...)
            if #actions > 0 and actions[1].action == GLOBAL.ACTIONS.CASTAOE then
                local isaoetargeting = self.inst.components.playercontroller:IsAOETargeting()
                if not isaoetargeting and isModAOEAction(actions[1]) then
                    table.remove(actions, 1)
                end
            end
            return actions
        end
    end)
end
