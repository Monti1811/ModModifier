PrefabFiles = {
	"modifier_ores",
	"modifier_duelist",
	"modifier_poisonbubble",

	"anvil",
	"schatzkarte",
	"schatztruhe",
	"treasurechasechest",
}

----------------------------------Modifiable Check Function-----------------------------------------------

function IsModifiable(inst, is_server)
	local obj = is_server and inst.components or inst.replica

	if obj.equippable == nil
			or obj.inventoryitem == nil
			or inst:HasTag("heavy")
			or inst:HasTag("slurper") then
		return false
	end

	if TUNING.MOD_MODIFIER.BACKPACKS == 0
			and inst:HasTag("backpack") then
		return false
	end

	return true
end

----------------------------------------------------------------------------------------------------------

--Initialize all important things
modimport("init/init_assets.lua")
modimport("init/init_tuning.lua")
modimport("init/init_debug.lua")
modimport("init/init_strings.lua")
modimport("init/init_recipes.lua")
modimport("init/init_containers.lua")
modimport("init/init_actions.lua")
modimport("init/init_treasurechases.lua")
modimport("init/init_colours.lua")
modimport("init/init_loading_tips.lua")
modimport("init/init_treasurechases.lua")
modimport("init/init_widgets.lua")
modimport("init/init_mod_modifier.lua")

--All bigger postinits
modimport("postinit/postinit_bosses.lua")
modimport("postinit/postinit_colours.lua")
modimport("postinit/postinit_descriptions.lua")
modimport("postinit/postinit_epics.lua")
modimport("postinit/postinit_repairitems.lua")
modimport("postinit/postinit_treasuremap_spawner.lua")
--modimport("postinit/brains/shadowwaxwell.lua")	--not needed anymore

--All components postinits
modimport("postinit/components/armor.lua")
modimport("postinit/components/attackdodger.lua")
modimport("postinit/components/builder.lua")
modimport("postinit/components/combat.lua")
modimport("postinit/components/finiteuses.lua")
modimport("postinit/components/fueled.lua")
modimport("postinit/components/grue.lua")
modimport("postinit/components/hounded.lua")
modimport("postinit/components/perishable.lua")
modimport("postinit/components/playeractionpicker.lua")
modimport("postinit/components/playercontroller.lua")
modimport("postinit/components/reticule.lua")
modimport("postinit/components/sewing.lua")

--All prefab postinits
modimport("postinit/prefabs/world.lua")
modimport("postinit/prefabs/player.lua")
modimport("postinit/prefabs/dumbbells.lua")

--All screen postinits
modimport("postinit/screens/playerhud.lua")

--All stategraph postinits
modimport("postinit/stategraphs/SGpolly_rogers.lua")
modimport("postinit/stategraphs/SGwilson_client.lua")

--Mod compability
modimport("postinit/mod_compability.lua")
