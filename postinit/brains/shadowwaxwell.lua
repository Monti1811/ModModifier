-------------------------------------------Brain changes-----------------------------------
-- Not needed anymore as this was the old shadowwaxwells, I now needed to copy their files, the changes are now implemented directly in there
--[[require "behaviours/chaseandattack"
require "behaviours/runaway"

local KITING_DIST = 3
local STOP_KITING_DIST = 5
local function ShouldKite(target, inst)
    return inst.components.combat:TargetIs(target) and target.components.health ~= nil and not target.components.health:IsDead()
end

--Add our modified duelist to the maxwellbrain (is nearly the same as normal duelist)
AddBrainPostInit("shadowwaxwellbrain",function(brain)
	local LeaderInRangeGroup = nil
	for i,node in ipairs(brain.bt.root.children) do
		if node.name == "Parallel" and node.children[1].name == "Leader In Range" then
            LeaderInRangeGroup = node.children[2]
        end
    end
    if LeaderInRangeGroup then
    	local summon_duelistfn = GLOBAL.IfNode(function() return brain.inst.prefab == "modifier_duelist" end, "Is Modifier Duelist",
    		GLOBAL.PriorityNode({
        		GLOBAL.WhileNode(function() return brain.inst.components.combat:GetCooldown() > .5 and ShouldKite(brain.inst.components.combat.target, brain.inst) end, "Dodge2",
            		GLOBAL.RunAway(brain.inst, { fn = ShouldKite, tags = { "_combat", "_health" }, notags = { "INLIMBO" } }, KITING_DIST, STOP_KITING_DIST)),
        		GLOBAL.ChaseAndAttack(brain.inst),
    		}, .25))
    	table.insert(LeaderInRangeGroup.children,2,summon_duelistfn)
    end
end)]]