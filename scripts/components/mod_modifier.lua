local containers = require "containers" 

local MODIFIER_TUNING = require ("modifier_tuning")
local all_attributes = require("modifier_util/attributes")
local attributes = all_attributes.attributes
local more_modifiers_table = all_attributes.more_modifiers_table

--Files where the functions are saved that modify the items
local Speed = require("modifier_util/modifier_speed")
local Durability = require("modifier_util/modifier_durability")
local Damage = require("modifier_util/modifier_damage")
local Armor = require("modifier_util/modifier_armor")
local Range = require("modifier_util/modifier_range")
local Coldinsulation = require("modifier_util/modifier_coldinsulation")
local Heatinsulation = require("modifier_util/modifier_heatinsulation")
local Waterproofer = require("modifier_util/modifier_waterproofer")
local Glowing = require("modifier_util/modifier_glowing")
local Efficiency = require("modifier_util/modifier_efficiency")
local Magic = require("modifier_util/modifier_magic")
local Leech = require("modifier_util/modifier_leech")
local SanityRegeneration = require("modifier_util/modifier_sanityregeneration")
local Hungerreduction = require("modifier_util/modifier_hungerreduction")
local Preservation = require("modifier_util/modifier_preservation")
local Leveling = require("modifier_util/modifier_leveling")
local Crit = require("modifier_util/modifier_crit")
local Dodge = require("modifier_util/modifier_dodge")

local attributes_name = deepcopy(TUNING.MOD_MODIFIER.ATTRIBUTES_NAMES)
local has_more_modifiers = TUNING.MOD_MODIFIER.MORE_MODIFIERS == 1

for i in pairs(attributes_name) do
	if not TUNING.MOD_MODIFIER["ATTRIBUTE_"..i] then
		attributes_name[i] = nil
	end
end

--The chance to get a certain modifier

local chance_modifier = {
	
	400,
	400,
	400,
	400,
	400,
	300,
	100,
	TUNING.MOD_MODIFIER.CHANCE_8,
	TUNING.MOD_MODIFIER.CHANCE_9,

}

--Test function to see if an item can do a certain action.
local function inherentaction(inst)
	if inst.inherentactions ~= nil then
		if inst.inherentactions[ACTIONS.TILL] ~= nil or inst.inherentactions[ACTIONS.TERRAFORM] ~= nil or inst.inherentactions[ACTIONS.DIG] ~= nil then
			return true
		end
	end
	return false
end

local function CheckIfAlreadyHasAttribute(tab,att,position)
	for k,v in ipairs(tab) do
		if v == att and k ~= position then
			return true
		end
	end
	return false
end

local function initialvalues(self)
	if self.initial_values ~= nil then
		return
	end
	local components = self.inst.components
	self.initial_values = {}
	local initial_values = self.initial_values
	if components.finiteuses then
		if initial_values.finiteuses == nil then
			initial_values.finiteuses = {}
		end
		initial_values.finiteuses.total = components.finiteuses.total
		initial_values.finiteuses.consumption = {}
		for action, consumption in pairs(components.finiteuses.consumption) do
			initial_values.finiteuses.consumption[action.id] = consumption
		end
	end
	if components.fueled then
		if initial_values.fueled == nil then
			initial_values.fueled = {}
		end
		initial_values.fueled.total = components.fueled.maxfuel
	end
	if components.perishable then
		if initial_values.perishable == nil then
			initial_values.perishable = {}
		end
		initial_values.perishable.total = components.perishable.perishtime
	end
	if components.armor then
		if initial_values.armor == nil then
			initial_values.armor = {}
		end
		initial_values.armor.total = components.armor.maxcondition
		initial_values.armor.absorb_percent = components.armor.absorb_percent
	end
	if components.insulator then
		if initial_values.insulator == nil then
			initial_values.insulator = {}
		end
		initial_values.insulator.insulation = components.insulator.insulation
	end
	if components.weapon then
		if initial_values.weapon == nil then
			initial_values.weapon = {}
		end
		initial_values.weapon.damage = components.weapon.damage
		initial_values.weapon.attackrange = components.weapon.attackrange
		initial_values.weapon.hitrange = components.weapon.hitrange
	end
	--Only check backpacks, other types may make problems (see slingshot)
	if components.container and self.inst:HasTag("backpack") then
		if initial_values.container == nil then
			initial_values.container = {}
		end
		initial_values.container.numslots = components.container.numslots
		--initial_values.container.widget = deepcopy(components.container.widget)
	end
	if components.heater then
		if initial_values.heater == nil then
			initial_values.heater = {}
		end
		initial_values.heater.equippedheat = components.heater.equippedheat
	end
	if components.equippable then
		if initial_values.equippable == nil then
			initial_values.equippable = {}
		end
		initial_values.equippable.walkspeedmult = components.equippable.walkspeedmult
		initial_values.equippable.restrictedtag = components.equippable.restrictedtag
	end
	if components.tool then
		if initial_values.tool == nil then
			initial_values.tool = {}
		end
		initial_values.tool.actions = {}
		for action, effectiveness in pairs(components.tool.actions) do
			initial_values.tool.actions[action.id] = effectiveness
		end
	end
	if components.cooldown then
		if initial_values.cooldown == nil then
			initial_values.cooldown = {}
		end
		initial_values.cooldown.cooldown_duration = components.cooldown.cooldown_duration
	end
	if components.waterproofer then
		if initial_values.waterproofer == nil then
			initial_values.waterproofer = {}
		end
		initial_values.waterproofer.effectiveness = components.waterproofer.effectiveness
	end
	-- I don't think that's necessary...
	--[[if components.planardamage then
		if initial_values.planardamage == nil then
			initial_values.planardamage = {}
		end
		initial_values.planardamage.basedamage = components.planardamage.basedamage
		initial_values.planardamage.multiplier = components.planardamage:GetMultiplier()
		initial_values.planardamage.bonus = components.planardamage:GetBonus()
	end
	if components.planardefense then
		if initial_values.planardefense == nil then
			initial_values.planardefense = {}
		end
		initial_values.planardefense.basedamage = components.planardefense.basedamage
		initial_values.planardefense.multiplier = components.planardefense:GetMultiplier()
		initial_values.planardefense.bonus = components.planardefense:GetBonus()
	end]]
	if components.damagereflect then
		if initial_values.damagereflect == nil then
			initial_values.damagereflect = {}
		end
		initial_values.damagereflect.defaultdamage = components.damagereflect.defaultdamage
	end
	--[[if components.preserver then
		if initial_values.preserver == nil then
			initial_values.preserver = {}
		end
		initial_values.preserver.perish_rate_multiplier = components.preserver.perish_rate_multiplier
	end]]

end

local function MoreModifiers()
	if not has_more_modifiers then
		return
	end
	for k,v in pairs(attributes) do
		for a,b in pairs(more_modifiers_table[k]) do
			table.insert(v,b)
		end
	end
end


local function onchangecount(self,count)
	devprint("onchangecount", self, count)
	self.inst.replica.mod_modifier._count:set_local(count)
	self.inst.replica.mod_modifier._count:set(count)
end

local Mod_Modifier = Class(function(self, inst)

    self.inst = inst
    self.attributenumbers = {}
    self.numbers = {}
	self.attributes = {}
	self.modifiers = {}
	self.hasmods = {} 
	self.values_modified = {}

    self.reforged = false

    --self.count = nil

    self.max_modifiers = TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS or 2

    self.already_tried_to_add_mod = false

    self.old_onequip = {}
    self.old_onunequip = {}

    self.data = {}
    self.remove_fn = {}

    MoreModifiers()

	--Compability with forge sewing kits
	self.onrepair = function(inst)
		if inst:HasTag("mod_modified_repairable") and inst.components.equippable then
			inst.components.equippable.restrictedtag = self.initial_values.equippable.restrictedtag
		end
	end
	self.inst:ListenForEvent("repair", self.onrepair)

	self.post_fns = {}

end,
nil,
{
	count = onchangecount,
})


-----------------------------------------------Realistic Modifiers----------------------------------------------
local amulets = {
	amulet = true,
	blueamulet = true,
	purpleamulet = true,
	orangeamulet = true,
	greenamulet = true,
	yellowamulet = true,
	regenbogenamulet = true,
	linkinpark = true,
}

--attribute numbers that a certain type of equipment can have
local attributes_equipments = {
	{"amulet_light","amulet","body_armor","body","hand_speed","something_else",}, 							--speed
	{"hat_armor","hat_light","hat","amulet_light","amulet","body_armor","body","hand_tool","hand_speed",
	"hand_light","hand","something_else"}, 																	--durability
	{"hand_tool","hand_light","hand","hand_speed"}, 														--damage
	{"hat_armor","body_armor",}, 																			--armor
	{"hand_tool","hand_speed","hand_light","hand"}, 														--range
	{"hat_armor","hat_light","hat","amulet_light","amulet","body_armor","body","backpack","something_else"},--coldinsulation
	{"hat_armor","hat_light","hat","amulet_light","amulet","body_armor","body","backpack","something_else"},--heatinsulation
	{"hat_armor","hat_light","hat","amulet_light","amulet","body_armor","body","backpack","something_else"},--waterproofer
	{"hat_light","amulet_light","amulet","hand_light"}, 													--glowingrange
	{"amulet_light","hand_tool","hand_speed","hand"},														--efficiency
	{"backpack"},																							--space
	{"hand_tool","hand_speed","hand"},																		--magic
	{"hand_tool","hand_speed","hand"},																		--leech
	{"hat_light","hat","amulet_light","amulet","body","hand_light","hand","something_else"},				--sanityregeneration
	{"hat_armor","hat","amulet_light","amulet","body_armor","body","something_else","backpack"},			--hungerreduction
	{"backpack"},																							--preservation
	{"hat_armor","hat_light","hat","amulet_light","amulet","body_armor","body","backpack","hand_tool",
	 "hand_speed","hand_light","hand","something_else"},													--leveling
	{"hand_tool","hand_speed","hand"},																		--crit
	{"hat","amulet","body","hand_speed","hand","something_else"},											--dodge
}

local equipment_modifiers = {
	hat_armor = {},hat_light = {},hat = {},amulet_light = {},amulet = {},body_armor = {},body = {},backpack = {},hand_tool = {},
	hand_speed = {},hand_light = {},hand = {},something_else = {},
} 
for num,tab in ipairs(attributes_equipments) do
	if TUNING.MOD_MODIFIER["ATTRIBUTE_"..num] then
		for _,equip in ipairs(tab) do
			table.insert(equipment_modifiers[equip],num)
		end
	end
end

--This is what it looks like populated if nothing was excluded
--[[local equipment_modifiers = {
	hat_armor = 		{2,4,6,7,8,15,17},
	hat_light = 		{2,6,7,8,9,14,17},
	hat = 				{2,6,7,8,14,15,17,19},
	amulet_light = 		{1,2,6,7,8,9,10,14,15,17},
	amulet = 			{1,2,6,7,8,9,14,15,17,19},
	body_armor = 		{1,2,4,6,7,8,15,17},
	body = 				{1,2,6,7,8,14,15,17,19},
	backpack = 			{6,7,8,11,15,16,17},
	hand_tool = 		{2,3,5,10,12,13,17,18},
	hand_speed = 		{1,2,3,5,10,12,13,17,18,19},
	hand_light =		{2,3,5,9,14,17,18},
	hand = 				{2,3,5,10,12,13,14,17,19},
	something_else = 	{1,2,6,7,8,14,15,17,19},
} ]]

--gives back the attributenumbers that the item can have when using realistic modifiers 
function Mod_Modifier:GetEquipment()
	if self.custom_realistic_attributes ~= nil then
		local attributenumbers = equipment_modifiers[self.custom_realistic_attributes]
		if attributenumbers ~= nil then
			self.inst.replica.mod_modifier._realistic_attributes:set(self.custom_realistic_attributes)
			return attributenumbers
		end
	end
	local attributenumbers
	local equipment
	if self.inst.components.armor ~= nil then
		if self.inst:HasTag("hat") then
			attributenumbers = equipment_modifiers.hat_armor
			equipment = "hat_armor"
		elseif self.inst.components.equippable.equipslot == EQUIPSLOTS.BODY then
			attributenumbers = equipment_modifiers.body_armor
			equipment = "body_armor"
		end
	elseif self.inst.components.equippable.equipslot == EQUIPSLOTS.HANDS then
		if self.inst:HasTag("tool") or inherentaction(self.inst) == true or self.inst.components.brush ~= nil or self.inst:HasTag("wateringcan") then
			attributenumbers = equipment_modifiers.hand_tool
			equipment = "hand_tool"
		elseif self.inst.components.equippable.walkspeedmult ~= nil then
			attributenumbers = equipment_modifiers.hand_speed
			equipment = "hand_speed"
		elseif self.inst.prefab == "torch" or self.inst.prefab == "lantern" then
			attributenumbers = equipment_modifiers.hand_light
			equipment = "hand_light"
		else
			attributenumbers = equipment_modifiers.hand
			equipment = "hand"
		end
	elseif self.inst.prefab == "minerhat" or self.inst.prefab == "alterguardianhat" then
		attributenumbers = equipment_modifiers.hat_light
		equipment = "hat_light"
	elseif self.inst.prefab == "yellowamulet" then
		attributenumbers = equipment_modifiers.amulet_light
		equipment = "amulet_light"
	elseif amulets[self.inst.prefab] == true then
		attributenumbers = equipment_modifiers.amulet
		equipment = "amulet"
	elseif self.inst:HasTag("backpack") then
		attributenumbers = equipment_modifiers.backpack
		equipment = "backpack"
	elseif self.inst.components.equippable.equipslot == EQUIPSLOTS.BODY then
		attributenumbers = equipment_modifiers.body
		equipment = "body"
	elseif self.inst:HasTag("hat") then
		attributenumbers = equipment_modifiers.hat
		equipment = "hat"
	else
		attributenumbers = equipment_modifiers.something_else
		equipment = "something_else"
	end
	attributenumbers = attributenumbers or equipment_modifiers.something_else
	equipment = equipment or "something_else"
	--devprint("GetEquipment", self.inst, attributenumbers, equipment)
	self.inst.replica.mod_modifier._realistic_attributes:set(equipment)
	return attributenumbers
end

function Mod_Modifier:GiveRealisticAttribute()
	local nums = self:GetEquipment() or equipment_modifiers.something_else
	local att_num = nums[math.random(1,#nums)]
	return att_num, attributes_name[att_num]
end

local function GiveRandomAttribute(self,position)
	if TUNING.MOD_MODIFIER.REALISTIC == 0 then
		self.attributenumbers[position],self.attributes[position] = self:GiveRealisticAttribute()
	else
		local table_num,att_name = GetRandomItemWithIndex(attributes_name)
		self.attributenumbers[position] = table_num
		self.attributes[position] = att_name
	end
end
----------------------------------------------------------------------------------------------------------------

--The attribute is chosen randomly.

function Mod_Modifier:AddModifier(position,should_stop)
	if self.inst.components.equippable == nil then
		return 
	end
	--[[if self.reforged == true then 
		self:AddModifier2(position)
		return 
	end]]
	if self.hasmods[position] == true then
		self:ChooseEquipment(position)
		return 
	end
	GiveRandomAttribute(self,position)
	if should_stop then
		return
	end
	self:AddModifier2(position)
end

--I divided it in two parts, so that I can jump over part one when reforging.

function Mod_Modifier:AddModifier2(position)
	self.numbers[position] = weighted_random_choice(chance_modifier)
	self:ChooseEquipment(position)
end

local ModFunctions = {
	"ModSpeed",
	"ModDurability",
	"ModDamage",
	"ModArmor",
	"ModRange",
	"ModColdInsulation",
	"ModHeatInsulation",
	"ModWaterproofer",
	"ModGlowing",
	"ModEfficiency",
	"ModSpace",
	"ModMagic",
	"ModLeech",
	"ModSanityRegeneration",
	"ModHungerReduction",
	"ModPreservation",
	"ModLeveling",
	"ModCrit",
	"ModDodge",
}

local function ReturnToBeginning(self,position,reroll_mod)
	if reroll_mod then
		self.hasmods[position] = false
		self:AddModifier(position)
	else
		self.hasmods[position] = false
		self:AddModifier(position,true)
		self:ChooseEquipment(position)
	end
end

--The name doesn't make sense at the moment, but I didn't wanted to change it.
--The function to modify the item is called depending on the attributenumber, given by AddModifier or when reforging.

function Mod_Modifier:ChooseEquipment(position)
	if self.inst:IsValid() == false or self.inst.components.inventoryitem == nil or self.inst.components.equippable == nil then 
		return 
	end
	self.modifiers[position] = attributes[self.attributes[position]][self.numbers[position]]
	if self.attributes[position] == nil or self.modifiers[position] == nil then 
		print("[Modifier] Attribute or Modifier is nil",self.attributes[position],self.modifiers[position])
		ReturnToBeginning(self,position,true)
		return 
	end
	self.hasmods[position] = true
	self.inst:AddTag("mod_modified")

	initialvalues(self)

	local att = string.upper(tostring(self.attributes[position]))
	local mod = string.upper(tostring(self.modifiers[position]))
	local modifier = MODIFIER_TUNING.MODIFIERS[att][mod]

	local func = ModFunctions[ self.attributenumbers[position] ]
	if func then
		self[func](self,position,modifier)
	else
		print("[Modifier] Tried to call add an attribute that doesn't exist:",position,att,mod,modifier,self.attributenumbers[position])
	end
end

function Mod_Modifier:ModSpeed(position,modifier)
	if TUNING.MOD_MODIFIER.NO_SAME_MODS and CheckIfAlreadyHasAttribute(self.attributenumbers,1,position) then
		ReturnToBeginning(self,position)
		return 
	end
	Speed(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModDurability(position,modifier)
	if self.inst.components.finiteuses == nil 
		and self.inst.components.fueled == nil 
		and self.inst.components.perishable == nil 
		and (self.inst.components.armor == nil or self.inst.components.armor:IsIndestructible())
		or (TUNING.MOD_MODIFIER.NO_SAME_MODS and CheckIfAlreadyHasAttribute(self.attributenumbers,2,position)) then
		ReturnToBeginning(self,position)
		return
	end
	Durability(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModDamage(position,modifier)
	if TUNING.MOD_MODIFIER.NO_SAME_MODS and CheckIfAlreadyHasAttribute(self.attributenumbers,3,position) then
		ReturnToBeginning(self,position)
		return
	end
	Damage(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModArmor(position,modifier)
	if TUNING.MOD_MODIFIER.NO_SAME_MODS and CheckIfAlreadyHasAttribute(self.attributenumbers,4,position) then
		ReturnToBeginning(self,position)
		return
	end
	Armor(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModRange(position,modifier)
	if self.inst.components.equippable.equipslot ~= EQUIPSLOTS.HANDS 
		or (TUNING.MOD_MODIFIER.NO_SAME_MODS and CheckIfAlreadyHasAttribute(self.attributenumbers,5,position)) then
		ReturnToBeginning(self,position)
		return
	end
	Range(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModColdInsulation(position,modifier)
	if TUNING.MOD_MODIFIER.NO_SAME_MODS and CheckIfAlreadyHasAttribute(self.attributenumbers,6,position) then
		ReturnToBeginning(self,position)
		return
	end
	Coldinsulation(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModHeatInsulation(position,modifier)
	if TUNING.MOD_MODIFIER.NO_SAME_MODS and CheckIfAlreadyHasAttribute(self.attributenumbers,7,position) then
		ReturnToBeginning(self,position)
		return
	end
	Heatinsulation(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModWaterproofer(position,modifier)
	if TUNING.MOD_MODIFIER.NO_SAME_MODS and CheckIfAlreadyHasAttribute(self.attributenumbers,8,position) then
		ReturnToBeginning(self,position)
		return
	end
	Waterproofer(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModGlowing(position,modifier)
	if TUNING.MOD_MODIFIER.NO_SAME_MODS and CheckIfAlreadyHasAttribute(self.attributenumbers,9,position) then
		ReturnToBeginning(self,position)
		return
	end
	Glowing(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModEfficiency(position,modifier)
	if (self.inst.components.finiteuses == nil 
		and self.inst.components.tool == nil 
		and self.inst.components.fishingrod == nil 
		and self.inst.components.weapon == nil) 
		or (TUNING.MOD_MODIFIER.NO_SAME_MODS and CheckIfAlreadyHasAttribute(self.attributenumbers,10,position)) then
		ReturnToBeginning(self,position)
		return
	end
	Efficiency(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModSpace(position,modifier)
	if self.inst.components.container == nil or CheckIfAlreadyHasAttribute(self.attributenumbers,11,position) 
		or self.inst:HasTag("backpack") == false then
		ReturnToBeginning(self,position)
		return
	end
	local slots = containers.params[self.inst.prefab] and #containers.params[self.inst.prefab].widget.slotpos or self.inst.components.container.numslots
	-- Check if the item has the leveling attribute, if yes add them to the amount of slots
	local leveling
	for index, value in pairs(self.attributenumbers) do
		if value == 17 then
			leveling = index
			break
		end
	end
	local level_slots = 0
	if leveling then
		local leveling_modifier = self.numbers[leveling]
		if leveling_modifier ~= 3 then
			level_slots = self.inst.components.mod_modifier_leveler and self.inst.components.mod_modifier_leveler.slots
			if not level_slots then
				local bad_level = leveling_modifier < 3
				local data_level = self.data.leveler and (bad_level and self.data.leveler.bad_level or self.data.leveler.level) or 0
				level_slots = math.floor(data_level/2) * (bad_level and -1 or 1)
			end
		end
	end
	local diff = modifier + level_slots
	-- A minimum of 1 slot
	self.count = math.max(slots + diff, 1)
	self:SetBackpackSpace()
	self.remove_fn[position] = function(self)
		local slots_level =  self.inst.components.mod_modifier_leveler and self.inst.components.mod_modifier_leveler.slots or 0
		self.count = slots + slots_level
		self:SetBackpackSpace()
	end
	self.values_modified[position] = string.format(STRINGS.MOD_MODIFIER.VALUES.SPACE,(modifier > 0 and "+" or "")..tostring(modifier))
	self:EndFn(position)
end

function Mod_Modifier:ModMagic(position,modifier)
	if (self.inst.components.equippable and self.inst.components.equippable.equipslot ~= EQUIPSLOTS.HANDS)
			or self.inst.components.spellcaster ~= nil 
			or self.inst.components.blinkstaff ~= nil
			or (self.inst.components.finiteuses == nil 
				and self.inst.components.fueled == nil 
				and self.inst.components.perishable == nil 
				and self.inst.components.armor == nil) 
			or CheckIfAlreadyHasAttribute(self.attributenumbers,12,position) then
		ReturnToBeginning(self,position)
		return
	end
	Magic.AddMagic(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModLeech(position,modifier)
	if TUNING.MOD_MODIFIER.NO_SAME_MODS and CheckIfAlreadyHasAttribute(self.attributenumbers,13,position) then
		ReturnToBeginning(self,position)
		return
	end
	Leech(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModSanityRegeneration(position,modifier)
	if TUNING.MOD_MODIFIER.NO_SAME_MODS and CheckIfAlreadyHasAttribute(self.attributenumbers,14,position) then
		ReturnToBeginning(self,position)
		return
	end
	SanityRegeneration(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModHungerReduction(position,modifier)
	if TUNING.MOD_MODIFIER.NO_SAME_MODS and CheckIfAlreadyHasAttribute(self.attributenumbers,15,position) then
		ReturnToBeginning(self,position)
		return
	end
	Hungerreduction(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModPreservation(position,modifier)
	if self.inst.components.container == nil or CheckIfAlreadyHasAttribute(self.attributenumbers,16,position) or self.inst:HasTag("backpack") == false then
		ReturnToBeginning(self,position)
		return
	end
	Preservation(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModLeveling(position,modifier)
	if CheckIfAlreadyHasAttribute(self.attributenumbers,17,position) then
		ReturnToBeginning(self,position)
		return
	end
	Leveling(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModCrit(position,modifier)
	if TUNING.MOD_MODIFIER.NO_SAME_MODS and CheckIfAlreadyHasAttribute(self.attributenumbers,18,position) then
		ReturnToBeginning(self,position)
		return
	end
	Crit(self,position,modifier)
	self:EndFn(position)
end

function Mod_Modifier:ModDodge(position,modifier)
	if TUNING.MOD_MODIFIER.NO_SAME_MODS and CheckIfAlreadyHasAttribute(self.attributenumbers,19,position) then
		ReturnToBeginning(self,position)
		return
	end
	Dodge(self,position,modifier)
	self:EndFn(position)
end

---------------------------------------------------------------------------------------

local function UnequipItem(inst)
	if inst.components.inventoryitem == nil or inst.components.equippable == nil then
		print("[Modifier] Tried to unequip item that had no inventoryitem/equippable component",inst,inst.prefab)
		return
	end
	local owner = inst.components.inventoryitem.owner
	if inst.components.equippable.isequipped == true and owner then
		local slot = inst.components.equippable.equipslot
		local item = owner.components.inventory:Unequip(slot)
		owner.components.inventory:GiveItem(item)
	end
end

local function onfuelchange(newsection, oldsection, inst)
    if newsection <= 0 then
        --when we burn out
        if inst.components.burnable ~= nil then
            inst.components.burnable:Extinguish()
        end
        local equippable = inst.components.equippable
        if equippable ~= nil and equippable:IsEquipped() then
            local owner = inst.components.inventoryitem ~= nil and inst.components.inventoryitem.owner or nil
            if owner ~= nil then
                local data =
                {
                    prefab = inst.prefab,
                    equipslot = equippable.equipslot,
                    announce = "ANNOUNCE_TORCH_OUT",
                }
                owner:PushEvent("itemranout", data)
                return
            end
        end
    end
end

local values_transmitted = {"attributes","modifiers","numbers","values_modified"}

local function OnEmpty(inst,comp)
	if inst.components[comp] then
		if inst.components[comp].was_empty_loaded == true then
			inst.components[comp]:SetPercent(0)
			devprint("setting to 0", inst, inst.components[comp]:GetPercent())
			devprint(debugstack())
		end
	end
end


-- TODO: EndFn is called multiple times if multiple modifiers exist
function Mod_Modifier:EndFn(position)
	for k,v in ipairs(values_transmitted) do
		local val = self[v][position]
		if val and self.inst.replica.mod_modifier[v] and self.inst.replica.mod_modifier[v][position] then
			self.inst.replica.mod_modifier[v][position]:set(val)
		end
	end

	if self.numbers[position] > 6 then
		self.inst:AddTag("mod_modified_"..tostring(self.numbers[position]))
	end

	if TUNING.MOD_MODIFIER.FINISHED == 0 or (not self.inst.components.armor and not self.inst.components.finiteuses and not self.inst.components.fueled and not self.inst.components.perishable) then
		return 
	end

	self.inst:AddTag("mod_modified_repairable")

	local indestructible = TUNING.MOD_MODIFIER.FINISHED == 2 or (TUNING.MOD_MODIFIER.FINISHED == 1 and self.numbers[position] >= 7)

	if self.inst.components.armor then
		if indestructible then
			self.stays_after_being_consumed = true
			OnEmpty(self.inst,"armor")
		elseif self.inst.components.armor.keeponfinished then
			print("inserting post_fn armor", debugstack())
			table.insert(self.post_fns, function() OnEmpty(self.inst,"armor") end)
		end
	end
	if self.inst.components.finiteuses then
		if indestructible then
			self.inst.components.finiteuses.onfinished = function()
				if self.inst.components.equippable then
					self.inst.components.equippable.restrictedtag = "this should not be equipped"
					UnequipItem(self.inst)
				end
				if self.inst.components.tool and self.inst.components.finiteuses.current <= 0 then
					self.toolsave = self.inst.components.tool.actions
					for k, v in pairs(self.toolsave) do
        				self.inst:RemoveTag(k.id.."_tool")
    				end
					self.inst.components.tool.actions = {}
					self.inst:RemoveTag("tool")
					--self.inst:RemoveComponent("tool")
				end
			end
			OnEmpty(self.inst,"finiteuses")
			self.stays_after_being_consumed = true
		elseif self.inst.components.finiteuses.onfinished ~= self.inst.Remove then
			table.insert(self.post_fns, function() OnEmpty(self.inst,"finiteuses") end)
		end
	end
	if self.inst.components.fueled then
		if indestructible then
			if self.inst:HasTag("dont_unequip_on_empty") then
				return
			elseif self.inst.prefab == "torch" then
				self.inst.components.fueled:SetSectionCallback(onfuelchange)
			else
				local old_sectioncallback = self.inst.components.fueled.sectionfn or function() end
				self.inst.components.fueled:SetSectionCallback(function(newsection, oldsection, inst,...)
	    			if newsection <= 0 then
	    				if inst.components.equippable then--and inst:IsValid() then
							inst.components.equippable.restrictedtag = "this should not be equipped"
							UnequipItem(inst)
						end
						return
					end
					return old_sectioncallback(newsection, oldsection, inst,...)
				end)
			end
			self.inst.components.fueled.depleted = function(inst)
				if self.inst.components.equippable and self.inst:IsValid() then
					self.inst.components.equippable.restrictedtag = "this should not be equipped"
					UnequipItem(self.inst)
				end
			end
			local old_fn = self.inst.components.fueled.ontakefuelfn
			self.inst.components.fueled.ontakefuelfn = function(inst,...)
				if self.inst.components.equippable and self.inst:IsValid() then
					self.inst.components.equippable.restrictedtag = self.initial_values.equippable.restrictedtag
				end
				if old_fn ~= nil then
					return old_fn(inst,...)
				end
			end
			OnEmpty(self.inst,"fueled")
			self.stays_after_being_consumed = true
		elseif self.inst.components.fueled.depleted ~= self.inst.Remove then
			table.insert(self.post_fns, function() OnEmpty(self.inst,"fueled") end)
		end
	end
	if self.inst.components.perishable then
		if indestructible then
			self.inst.components.perishable.onperishreplacement = nil
			self.inst.components.perishable.perishfn = function()
				if self.inst.components.equippable then
					self.inst.components.equippable.restrictedtag = "this should not be equipped"
					UnequipItem(self.inst)
				end
			end
			OnEmpty(self.inst,"perishable")
			self.stays_after_being_consumed = true
		end
	end
	--self.reforged = false
end

------------------------------------------------------------------------------------------

function Mod_Modifier:Repair(item)
	if item and item.components.mod_modifier_repairer then
		local repair_value = item.components.mod_modifier_repairer.repair_percent or 0.1
		if self.inst.components.finiteuses then
			local old_percent = self.inst.components.finiteuses:GetPercent()
			self.inst.components.finiteuses:SetPercent(math.min(old_percent + repair_value,1))
			if self.toolsave then
				self.inst.components.tool.actions = self.toolsave 
				for k,v in pairs(self.inst.components.tool.actions)	do
					self.inst:AddTag(k.id.."_tool")
				end
			end
		end
		if self.inst.components.fueled then
			local old_percent = self.inst.components.fueled:GetPercent()
			self.inst.components.fueled:SetPercent(math.min(old_percent + repair_value,1))
		end
		if self.inst.components.perishable then
			local old_perishtime = self.inst.components.perishable.perishtime
			local old_perishtime_remaining = self.inst.components.perishable.perishremainingtime
			self.inst.components.perishable:SetPerishTime(math.min(old_perishtime_remaining + repair_value * old_perishtime,old_perishtime))
		end
		if self.inst.components.armor then
			local old_percent = self.inst.components.armor:GetPercent()
			self.inst.components.armor:SetPercent(math.min(old_percent + repair_value,1))
		end
		if self.inst.components.equippable then
			self.inst.components.equippable.restrictedtag = self.initial_values.equippable.restrictedtag
		end
		if item.components.stackable then
			if item.components.stackable:IsStack() then
				item.components.stackable:SetStackSize(item.components.stackable.stacksize - 1)
			else
				item:Remove()
			end
		else
			item:Remove()
		end
	end
end

----------------------------------------------------------------------------------------------------------

function Mod_Modifier:GetDebugString()
	print("Debug Strings:")
	for k,v in ipairs(self.numbers) do
		print("\nNumber "..k..":",v)
	end
	for k,v in ipairs(self.modifiers) do
		print("\nModifier "..k..":",v)
	end
	for k,v in ipairs(self.attributes) do
		print("\nAttribute "..k..":",v)
	end
	for k,v in ipairs(self.attributenumbers) do
		print("\nAttributenumber "..k..":",v)
	end
	for k,v in ipairs(self.values_modified) do
		print("\nValues_modified "..k..":",v)
	end
end

------------------------------------------------------------------------------------------------------------
--A copy of the widgetsetup fn to make it compatible with mods that don't transmit the data parameter
local function CustomWidgetSetup(container,widget,count)
	removesetter(container, "widget")
	removesetter(container, "numslots")

	container.widget = widget
	container.numslots = widget.slotpos ~= nil and #widget.slotpos or 0
	container.inst.replica.mod_modifier:SetBackpackSpace(count)

	makereadonly(container, "widget")
	makereadonly(container, "numslots")
end

local function BackPackWith3RowsCustom(container,widget,count,init_space)
	--devprint("BackPackWith3RowsCustom", container,widget,count,init_space)
	init_space = widget.baseslots or init_space
	widget.slotpos = {}

	widget.pos = Vector3(-100, -100, 0)	
	widget.bgscale = {x = 1, y = math.ceil(count/3) / (init_space/3) , z = 0}

	local normationy = 15 + (75*(math.floor((count-1)/3)-1)/2)

	if count % 3 == 0 then
		for y = 0, (count / 3 - 1) do
			table.insert(widget.slotpos, Vector3(0, -75 * y + 22 + normationy, 0))
			table.insert(widget.slotpos, Vector3(0 + 75, -75 * y + 22 + normationy, 0))
			table.insert(widget.slotpos, Vector3(0 -75, -75 * y + 22 + normationy, 0))
		end
	elseif count % 3 == 1 then
		for y = 0, ((count - 4 ) / 3) do
			table.insert(widget.slotpos, Vector3(0, -75 * y + 22 + normationy, 0))
			table.insert(widget.slotpos, Vector3(0 + 75, -75 * y + 22 + normationy, 0))
			table.insert(widget.slotpos, Vector3(0 -75, -75 * y + 22 + normationy, 0))
		end
		table.insert(widget.slotpos, Vector3(0, -75 * ((count+2)/3 -1) + 22 + normationy, 0))
	else
		for y = 0, ((count - 5 ) / 3) do
			table.insert(widget.slotpos, Vector3(0, -75 * y + 22 + normationy, 0))
			table.insert(widget.slotpos, Vector3(0 + 75, -75 * y + 22 + normationy, 0))
			table.insert(widget.slotpos, Vector3(0 -75, -75 * y + 22 + normationy, 0))
		end
		table.insert(widget.slotpos, Vector3(-37.5, -75 * ((count+1)/3 -1) + 22 + normationy, 0))
		table.insert(widget.slotpos, Vector3(37.5, -75 * ((count+1)/3 -1) + 22 + normationy, 0))
	end

	CustomWidgetSetup(container,widget,count)
end

local normationytab = { [8] = -10,[12] = -35, [14] = 10}
local normationytab2 = { [6] = 0, [8] = 0,[12] = -25, [14] = 10}

local function BackPackWith3Rows(container,widget,count,init_space)
	init_space = widget.baseslots or init_space
	widget.slotpos = {}


	widget.pos = Vector3(10 - 25, -50, 0)
	widget.bgscale = {x = 1.4, y = math.ceil(count/3) / (init_space/2), z = 0}
	devprint(widget.pos)
	devdumptable(widget.bgscale)

	local maxycount = (count % 3 == 0 and count/3-1) or math.floor((count + 2)/3) - 1
	devprint("maxycount", count, maxycount)
	local adjust = normationytab2[init_space] or 0
	local normationx = -213 + (75/2)
	local normationy = -17 + (75*maxycount/2) + adjust

	if count % 3 == 0 then
		for y = 0, (count / 3 - 1) do
			table.insert(widget.slotpos, Vector3(normationx, -75 * y + 22 + normationy, 0))
			table.insert(widget.slotpos, Vector3(normationx + 75, -75 * y + 22 + normationy, 0))
			table.insert(widget.slotpos, Vector3(normationx -75, -75 * y + 22 + normationy, 0))
		end
	elseif count % 3 == 1 then
		for y = 0, ((count - 4 ) / 3) do
			table.insert(widget.slotpos, Vector3(normationx, -75 * y + 22 + normationy, 0))
			table.insert(widget.slotpos, Vector3(normationx + 75, -75 * y + 22 + normationy, 0))
			table.insert(widget.slotpos, Vector3(normationx -75, -75 * y + 22 + normationy, 0))
		end
		table.insert(widget.slotpos, Vector3(normationx, -75 * ((count+2)/3 -1) + 22 + normationy, 0))
	else
		for y = 0, ((count - 5 ) / 3) do
			table.insert(widget.slotpos, Vector3(normationx, -75 * y + 22 + normationy, 0))
			table.insert(widget.slotpos, Vector3(normationx + 75, -75 * y + 22 + normationy, 0))
			table.insert(widget.slotpos, Vector3(normationx -75, -75 * y + 22 + normationy, 0))
		end
		table.insert(widget.slotpos, Vector3(normationx + -37.5, -75 * ((count+1)/3 -1) + 22 + normationy, 0))
		table.insert(widget.slotpos, Vector3(normationx + 37.5, -75 * ((count+1)/3 -1) + 22 + normationy, 0))
	end

	CustomWidgetSetup(container,widget,count)
end


local function RemoveExcessItems(container, count)
	if container.numslots > count then
		for i = count + 1, container.numslots do
			local item = container.slots[i]
			if item then
				container:DropItemBySlot(i)
			end
		end
	end
end


function Mod_Modifier:SetBackpackSpace()
	devprint("Mod_Modifier:SetBackpackSpace", self.count)
	local container = self.inst.components.container
	RemoveExcessItems(container, self.count)
	local widget = shallowcopy(container.widget)

	local init_space = containers.params[self.inst.prefab] and #containers.params[self.inst.prefab].widget.slotpos or 8

	if widget.is3rows == true then
		BackPackWith3RowsCustom(container,widget,self.count,init_space) --make it compatible with backpacks that have 3 rows, need to set is3rows to true
	elseif self.count > 18 then
		BackPackWith3Rows(container,widget,self.count,init_space)
		return
	end

	local space_y = math.ceil(self.count/2) / (init_space/2)

	local widgetpos = 1
	widget.pos = Vector3(10 - 25 * widgetpos, -50, 0)	
	widget.bgscale = {x = 1, y = space_y , z = 0}

	widget.slotpos = {}

	local maxycount = (self.count % 2 == 0 and self.count/2-1) or (self.count + 1) /2 -1

	local adjust = normationytab[init_space] or 0
	local normationx = -125 + (75/2)
	local normationy = 15 + (75*maxycount/2) + adjust

	if self.count % 2 ~= 0 then
		for y = 0, (self.count - 3)/2 do
			table.insert(widget.slotpos, Vector3(0 +normationx, 0 -y*75 +normationy,0))
			table.insert(widget.slotpos, Vector3(0 -75 +normationx, 0 -y*75 +normationy,0))
		end
		table.insert(widget.slotpos, Vector3(0 -37.5 +normationx, 0 -((self.count-1)/2)*75 +normationy,0))
	else
		for y = 0, (self.count-2)/2 do
			table.insert(widget.slotpos, Vector3(0 +normationx, 0 -y*75 +normationy,0))
			table.insert(widget.slotpos, Vector3(0 -75 +normationx, 0 -y*75 +normationy,0))
		end
	end

	CustomWidgetSetup(container,widget,self.count)
end

----------------------------------------------------------------------------------------

function Mod_Modifier:GetAllValues()
	local tab = {
	attributes = shallowcopy(self.attributes),
	attributenumbers = shallowcopy(self.attributenumbers),
	numbers = shallowcopy(self.numbers),
	modifiers = shallowcopy(self.modifiers),
	}
	return tab
end

function Mod_Modifier:SetAllValues(tab)
	if tab then
		if tab.attributes then
			self.attributes = tab.attributes
		end
		if tab.attributenumbers then
			self.attributenumbers = tab.attributenumbers
		end
		if tab.numbers then
			self.numbers = tab.numbers
		end
		if tab.modifiers then
			self.modifiers = tab.modifiers
		end
		for count = 1, self.max_modifiers do
			self:ChooseEquipment(count)
		end
	end
end

function Mod_Modifier:GetModifier(position)
	if self.numbers[position] and self.attributes[position] then
		return attributes[self.attributes[position]][self.numbers[position]]
	end
end

local function CheckIfAttributeExists(att)
	for k,v in pairs(attributes_name) do
		if v == att then
	 		return k
		end
	end
end

local amount_modifiers = has_more_modifiers and 9 or 7
function Mod_Modifier:ChangeModifier(position,att,num)
	devprint("Mod_Modifier:ChangeModifier",position,att,num)
	-- Set modifier num in between 1 and 9
	if num then
		num = math.min(amount_modifiers, math.max(1, num))
	end
	--Add a check to know that the item is currently being changed
	self.reforged = true
	--Remove all functions/values that were saved from the previous modifier (if they exist)
	if self.remove_fn[position] ~= nil then
		self.remove_fn[position](self)
		self.remove_fn[position] = nil
	end
	if self.inst.mod_modifier_equipfn[position] then
		self.inst.mod_modifier_equipfn[position] = nil
	end
	if self.inst.mod_modifier_unequipfn[position] then
		self.inst.mod_modifier_unequipfn[position] = nil
	end

	--Change/Set the attribute and modifier
	if att and num then
		local att_num = CheckIfAttributeExists(att)
		if att_num then
			self.attributenumbers[position] = att_num
			self.attributes[position] = att
		else
			GiveRandomAttribute(self,position)
		end
		self.numbers[position] = num
		self.modifiers[position] = self:GetModifier(position)
		self:ChooseEquipment(position)
	elseif num then
		if self.attributes[position] == nil then
			self:AddModifier(position,true)
		end
		self.numbers[position] = num
		self.modifiers[position] = self:GetModifier(position)
		self:ChooseEquipment(position)
	elseif att then
		local att_num = CheckIfAttributeExists(att)
		--devprint(att_num)
		if att_num then
			self.attributenumbers[position] = att_num
			self.attributes[position] = att
		else
			--devprint("giving random attribute")
			GiveRandomAttribute(self,position)
		end
		--devprint("before")
		--devdumptable(self)
		self:AddModifier2(position)
		--devprint("after")
		--dumptable(self)
	end
	self.reforged = false
end

function Mod_Modifier:OnSave()
	return 
	{
		hasmods = self.hasmods,
    	numbers = self.numbers,
    	modifiers = self.modifiers,
    	attributenumbers = self.attributenumbers,
    	attributes = self.attributes,
    	already_tried_to_add_mod = self.already_tried_to_add_mod,
    	data = self.data,
	}
end

--Used to make old saves compatible with the new rewrite of the mod
local function MakeCompatible(data)
	local data_tables = {"hasmods","numbers","attributenumbers","attributes"}
	for _,name in ipairs(data_tables) do
		if data[name] == nil then
			data[name] = {}
		end
	end

	if data.hasmod ~= nil then
		data.hasmods[1] = data.hasmod
	end
	if data.hasmod2 ~= nil then
		data.hasmods[2] = data.hasmod2
	end

	if data.number ~= nil then
		data.numbers[1] = data.number
	end
	if data.number2 ~= nil then
		data.numbers[2] = data.number2
	end

	if data.attributenumber ~= nil then
		data.attributenumbers[1] = data.attributenumber
	end
	if data.attributenumber2 ~= nil then
		data.attributenumbers[2] = data.attributenumber2
	end

	if data.attribute ~= nil then
		data.attributes[1] = data.attribute
	end
	if data.attribute2 ~= nil then
		data.attributes[2] = data.attribute2
	end
	
	return data
end

function Mod_Modifier:OnLoad(data)
	if data ~= nil then
		data = MakeCompatible(data)
		if data.hasmods ~= nil then
			self.hasmods = data.hasmods
		end
		if data.numbers ~= nil then
			self.numbers = data.numbers
		end
		if data.attributenumbers ~= nil then
			self.attributenumbers = data.attributenumbers
			for _, v in ipairs(self.attributenumbers) do
				if v == 2 then --check if is durability modifier and add the variable onloaded to set the correct durability
					self.onloaded = true
				end
			end
		end
		if data.attributes ~= nil then
			self.attributes = data.attributes
		end

		if data.already_tried_to_add_mod ~= nil then
			self.already_tried_to_add_mod = data.already_tried_to_add_mod
		end

		if data.data ~= nil then
			self.data = data.data
		end

		for k,v in ipairs(self.numbers) do
			if self.numbers[k] and self.attributes[k] and attributes[self.attributes[k]] then
				self.modifiers[k] = attributes[self.attributes[k]][self.numbers[k]]
			end
		end

		for k,v in pairs(self.hasmods) do
			if v == true then
				self:ChooseEquipment(k)
			end
		end
		self.onloaded = nil

		-- Open backpacks that have a space modifier automatically when the game starts (they are normally closed as the widget is changed after opening)
		self.inst:DoTaskInTime(0, function()
			if table.contains(self.attributenumbers, 11) and self.inst.components.equippable and self.inst.components.equippable:IsEquipped() then
				local owner = self.inst.components.inventoryitem:GetGrandOwner()
				if owner then
					self.inst.components.container:Open()
				end
			end

		end)
		--devprint("doing GetEquipment", self.inst)
		-- Save the realistic attributes the item can have for the client to check
		self:GetEquipment()


		-- Do some actions that need to done after everything is correctly loaded
		devprint("post_fns", self.inst, self.post_fns)
		devdumptable(self.post_fns)
		for _, fn in ipairs(self.post_fns) do
			fn()
		end
		
	end
end


return Mod_Modifier