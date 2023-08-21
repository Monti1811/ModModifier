
--Remove only a percent of hammers instead of the entire hammer
AddComponentPostInit("builder",function(self)
    local old_RemoveIngredients = self.RemoveIngredients
    function self:RemoveIngredients(ingredients, recname,...)
        --print("RemoveIngredients",ingredients,recname)
        local recipe = GLOBAL.AllRecipes[recname]
        if recipe and recipe.isanvilrecipe then
            for item, ents in pairs(ingredients) do
                for k,v in pairs(ents) do
                    for i = 1, v do
                        if k:HasTag("hammer") and k.components.finiteuses and not k:HasTag("usesdepleted") then
                            local old_percent_hammer = math.min(k.components.finiteuses:GetPercent(),1)
                            local percent = math.max(old_percent_hammer - TUNING.MOD_MODIFIER.HAMMER_PRICE,0)
                            k.components.finiteuses:SetPercent(percent)
                        else
                            local item = self.inst.components.inventory:RemoveItem(k, false)
                            if item.components.container ~= nil then
                                item.components.container:DropEverything(self.inst:GetPosition())
                            end
                            item:Remove()
                        end
                    end
                end
            end
            return
        end
        return old_RemoveIngredients(self,ingredients,recname,...)
    end
end)