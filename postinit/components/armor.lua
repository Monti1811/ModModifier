if TUNING.MOD_MODIFIER.FINISHED ~= 0 then
    AddClassPostConstruct("components/armor", function(self)
        local old_setcondition = self.SetCondition
        self.SetCondition = function(self,amount)
            if self.indestructible then
                return
            end
            if self.inst.components.mod_modifier then
                if TUNING.MOD_MODIFIER.FINISHED == 2 or self.inst.components.mod_modifier.stays_after_being_consumed then
                    self.condition = math.min(amount, self.maxcondition)
                    if self.condition <= 0 then
                        self.condition = 0
                        -- Unequip the item and make it unequippable
                        if self.inst.components.equippable then
                            self.inst.components.equippable.restrictedtag = "this should not be equipped"
                            local owner = self.inst.components.inventoryitem:GetGrandOwner()
                            if self.inst.components.equippable.isequipped == true and owner then
                                local slot = self.inst.components.equippable.equipslot
                                local item = owner.components.inventory:Unequip(slot)
                                owner.components.inventory:GiveItem(item)
                            end
                        end
                        return true
                    end
                end
            end
            return old_setcondition(self,amount)
        end
        local old_onload = self.OnLoad
        self.OnLoad = function(self,data)
            if data and data.condition then
                if data.condition <= 0 then
                    data.condition = 1
                    self.was_empty_loaded = true
                end
            end
            return old_onload(self,data)
        end
    end)
end