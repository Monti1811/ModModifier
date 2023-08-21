---------------------------------------------------------------------------------------------------------

--Set the icon for your new category
SetLoadingTipCategoryIcon("MODIFIERS","images/loadingtip_anvil.xml","loadingtip_anvil.tex")
--Add an own category for the tips
GLOBAL.LOADING_SCREEN_TIP_CATEGORIES["MODIFIERS"] = 2503437364

local start_tab =
{
    MODIFIERS = 0.5,
}

local end_tab =
{
    LOADING_SCREEN = 2,
    MODIFIERS = 0.5,
}

--Add custom weights for this category
SetLoadingTipCategoryWeights(GLOBAL.LOADING_SCREEN_TIP_CATEGORY_WEIGHTS_START,start_tab)
SetLoadingTipCategoryWeights(GLOBAL.LOADING_SCREEN_TIP_CATEGORY_WEIGHTS_END,end_tab)

--Make a new strings table and add the strings to them
STRINGS.UI.LOADING_SCREEN_MODIFIERS_TIPS = {}
for key,tip in pairs(STRINGS.MOD_MODIFIER.LOADING_TIPS) do
    AddLoadingTip(STRINGS.UI.LOADING_SCREEN_MODIFIERS_TIPS,key,tip)
    AddLoadingTip(STRINGS.UI.LOADING_SCREEN_OTHER_TIPS,key,tip)
end

--Change the PickLoadingTip and CalculateLoadingTipWeights fn so that they also calculate the new category and choose the correct text for them
AddClassPostConstruct("loadingtipsdata",function(self)
    local old_PickLoadingTip = self.PickLoadingTip
    self.PickLoadingTip = function(self,loadingscreen,...)
        local tipdata = old_PickLoadingTip(self,loadingscreen,...)

        if tipdata and tipdata.icon == "loadingtip_anvil.tex" then
            tipdata.text = self:GenerateControlTipText(tipdata.id)
            --GLOBAL.dumptable(tipdata)
        end
        return tipdata
    end

    local old_CalculateLoadingTipWeights = self.CalculateLoadingTipWeights
    self.CalculateLoadingTipWeights = function(self,...)
        local loadingtipweights = old_CalculateLoadingTipWeights(self,...)
        loadingtipweights[GLOBAL.LOADING_SCREEN_TIP_CATEGORIES.MODIFIERS] = self:GenerateLoadingTipWeights(STRINGS.UI.LOADING_SCREEN_MODIFIERS_TIPS)
        return loadingtipweights
    end
end)

GLOBAL.TheLoadingTips = require("loadingtipsdata")()

-- Recalculate loading tip & category weights.
local TheLoadingTips = GLOBAL.TheLoadingTips
TheLoadingTips.loadingtipweights = TheLoadingTips:CalculateLoadingTipWeights()
TheLoadingTips.categoryweights = TheLoadingTips:CalculateCategoryWeights()

TheLoadingTips:Load()