local ImageButton = require "widgets/imagebutton"
local Text = require "widgets/text"
local ItemTile = require "widgets/itemtile"
local Image = require "widgets/image"
local Widget = require "widgets/widget"

local highermodifier = TUNING.MOD_MODIFIER.HIGHER_CHANCES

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

local attribute_names = {
	feather_robin_winter = STRINGS.MOD_MODIFIER.ATTRIBUTES.SPEED,
	boneshard = STRINGS.MOD_MODIFIER.ATTRIBUTES.DURABILITY,
	houndstooth = STRINGS.MOD_MODIFIER.ATTRIBUTES.DAMAGE,
	marble = STRINGS.MOD_MODIFIER.ATTRIBUTES.ARMOR,
	twigs = STRINGS.MOD_MODIFIER.ATTRIBUTES.RANGE,
	ice = STRINGS.MOD_MODIFIER.ATTRIBUTES.COLDINSULATION,
	beefalowool = STRINGS.MOD_MODIFIER.ATTRIBUTES.HEATINSULATION,
	honey = STRINGS.MOD_MODIFIER.ATTRIBUTES.WATERPROOFER,
	lightbulb = STRINGS.MOD_MODIFIER.ATTRIBUTES.GLOWINGRANGE,
	flint = STRINGS.MOD_MODIFIER.ATTRIBUTES.EFFICIENCY,
	rope = STRINGS.MOD_MODIFIER.ATTRIBUTES.SPACE,
	purplegem = STRINGS.MOD_MODIFIER.ATTRIBUTES.MAGIC,
	batwing = STRINGS.MOD_MODIFIER.ATTRIBUTES.LEECH,
	petals = STRINGS.MOD_MODIFIER.ATTRIBUTES.SANITYREGENERATION,
	slurper_pelt = STRINGS.MOD_MODIFIER.ATTRIBUTES.HUNGERREDUCTION,
	saltrock = STRINGS.MOD_MODIFIER.ATTRIBUTES.PRESERVATION,
}

local CRAFTING_ATLAS = "images/crafting_menu.xml"
local distance_between_modifiers = 41

local Modifier_Chances = Class(Widget, function(self, owner, recipe)
    Widget._ctor(self, "Modifier_Chances")

	self.owner = owner
	self.recipe = recipe

	self.root = self:AddChild(Widget("root"))

	--[[self.frame = self.root:AddChild(Widget("crafting_menu_frame"))

	local atlas = resolvefilepath(CRAFTING_ATLAS)

	local width = 600
	local height = 500

	local fill = self.frame:AddChild(Image(atlas, "backing.tex"))
	fill:ScaleToSize(width, height + 18)
	fill:SetTint(1, 1, 1, 1)

	local left = self.frame:AddChild(Image(atlas, "side.tex"))
	left:SetPosition(-width/2 - 8, 1)
	left:ScaleToSize(-26, -480)
	
	local right = self.frame:AddChild(Image(atlas, "side.tex"))
	right:SetPosition(width/2 + 8, 1)
	right:ScaleToSize(26, 480)

	local top = self.frame:AddChild(Image(atlas, "top.tex"))
	top:SetPosition(0, height/2 + 10)
	top:ScaleToSize(634, 38)

	local bottom = self.frame:AddChild(Image(atlas, "bottom.tex"))
	bottom:SetPosition(0, -height/2 - 8)
	bottom:ScaleToSize(634, 38)

	local close = self.frame:AddChild(ImageButton(atlas, "pinslot_unpin_button.tex"))
	close:SetPosition(-width/2+50, height/2 - 50)
	close:SetScale(0.6,0.6)
	close:SetOnClick(function()
		if self.parent then
			self.parent.modifier_chances = nil
		end
		self:Kill()
	end)]]

	--Do all the stuff to show the percentage chances...
	self.help_text = self.root:AddChild(Widget("help_text"))
	self.help_text:SetPosition(-80,-40)
	self.help_text:SetScale(1,1)


	self.title = self.help_text:AddChild(Text(HEADERFONT, 40, STRINGS.MOD_MODIFIER.WIDGET.TITLE, UICOLOURS.GOLD_SELECTED))
	self.title:SetPosition(80,250)
	self.title:Hide()


	self.expected_attribute = self.help_text:AddChild(Text("spirequal_outline",35,STRINGS.MOD_MODIFIER.WIDGET.ATTRIBUTE))
	self.expected_attribute:SetPosition(-60,210)
	self.expected_attribute:Hide()

	self.expected_attribute2 = self.help_text:AddChild(Text("spirequal_outline",35,""))
	self.expected_attribute2:SetPosition(120,210)
	self.expected_attribute2:Hide()

	self.expected_slot = self.help_text:AddChild(Text("spirequal_outline",35,STRINGS.MOD_MODIFIER.WIDGET.SLOTS))
	self.expected_slot:SetPosition(-60,160)
	self.expected_slot:Hide()

	self.expected_slot2 = self.help_text:AddChild(Text("spirequal_outline",35,""))
	self.expected_slot2:SetPosition(120,160)
	self.expected_slot2:Hide()

	self.modifiers = {}

	for count = 1,7 do
		self.modifiers["modifier_"..count] = self.help_text:AddChild(Image("images/mod_modifier_images.xml","modifier_"..count..".tex"))
		self.modifiers["modifier_"..count]:SetPosition(-152 + distance_between_modifiers*count,-80)
		self.modifiers["modifier_"..count]:SetSize(20,200)
		self.modifiers["modifier_percent_"..count] = self.help_text:AddChild(Text("spirequal_outline",27,count))
		self.modifiers["modifier_percent_"..count]:SetPosition(-152 + distance_between_modifiers*count,-110)
	end

	if TUNING.MOD_MODIFIER.MORE_MODIFIERS ~= 0 then
		for count = 8,9 do
			self.modifiers["modifier_"..count] = self.help_text:AddChild(Image("images/mod_modifier_images.xml","modifier_"..count..".tex"))
			self.modifiers["modifier_"..count]:SetPosition(-152 + distance_between_modifiers*count,-80)
			self.modifiers["modifier_"..count]:SetSize(20,200)
			self.modifiers["modifier_percent_"..count] = self.help_text:AddChild(Text("spirequal_outline",27,count))
			self.modifiers["modifier_percent_"..count]:SetPosition(-152 + distance_between_modifiers*count,-110)
		end
	end

	self:ShowChances()

end)	

local function TotalTable(table)
	local max = 0
	for k,v in pairs(table) do
		max = max + v
	end
	return max
end

local function GetPercent(table,index,total)
	if total == nil then
		total = 0
		for k,v in pairs(table) do
			total = total + v
		end
	end
	local curr = table[index] or 0
	return (curr / total)
end

local function ChangePercents(self,table,multiplier)
	multiplier = multiplier or 6
	local total = TotalTable(table)
	for k,v in pairs(chance_modifier) do
		if self.modifiers["modifier_"..k] ~= nil and self.modifiers["modifier_percent_"..k] then
			local percent = math.floor(GetPercent(table,k,total)* 100) or 100
			local size = math.max(percent*multiplier*2,1)
			self.modifiers["modifier_"..k]:SetSize(20,size)
			self.modifiers["modifier_"..k]:SetPosition(-152 + distance_between_modifiers*k,-80 + size/2)		--	-20 - (40 - percent*multiplier*2/100*40))
			if percent == 0 then
				percent = math.floor(GetPercent(table,k,total) * 10000)/100
				if percent ~= 0 then
					percent = tostring(percent):sub(2)
				end
			end
			self.modifiers["modifier_percent_"..k]:SetString(percent.."%")
		end
	end
end

local function ShowPercentages(self, att, slot, bar)
	if self.recipe then
		if att and slot then
			if bar then
				ChangePercents(self,highermodifier[bar],3)
			else
				--name = attribute_names[att]
				ChangePercents(self,chance_modifier,6)
			end
			--self.expected_slot2:SetString(slot)
			--self.expected_attribute2:SetString(name)
		end
	end
end

function Modifier_Chances:ShowChances(att, slot, bar)
	--devprint("Modifier_Chances:ShowChances",att, slot, bar)
	ShowPercentages(self, att, slot, bar)
end

return Modifier_Chances