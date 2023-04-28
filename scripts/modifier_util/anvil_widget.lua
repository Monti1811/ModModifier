local require = GLOBAL.require
local STRINGS = GLOBAL.STRINGS
local Vector3 = GLOBAL.Vector3
local unpack = GLOBAL.unpack
local ImageButton = require "widgets/imagebutton"
local Text = require "widgets/text"
local ItemTile = require "widgets/itemtile"
local Image = require "widgets/image"
local TheWorld = GLOBAL.TheWorld

local TEMPLATES = require"widgets/redux/templates"

--------------------Anvil Widget-------------------------

local function Reforge(doer,inst)
	if inst.prefab == "anvil" and inst.ReForge ~= nil then
		if inst.components.container then
			if inst.components.container:GetItemInSlot(2) == nil or inst.components.container:GetItemInSlot(3) == nil then
				doer.components.talker:Say(STRINGS.MOD_MODIFIER.ANVIL.MISSING_ITEM)
				return
			end
			if inst.components.container:GetItemInSlot(1) == nil then
				local backpack = GLOBAL.GetClosestInstWithTag("backpack",inst,3)
				if backpack and backpack.components.equippable and backpack.components.equippable.isequipped == false and backpack.components.container and backpack.components.container:IsEmpty() then
	        		inst:ReForge(doer,backpack)
	        	else 
	    			doer.components.talker:Say(STRINGS.MOD_MODIFIER.ANVIL.BACKPACK_NOT_EMPTY)
	    		end
	    	else
	    		inst:ReForge(doer)
	    	end
	    end
	end
end

AddModRPCHandler("ModModifier","Reforge",Reforge)

local function ReforgeBackpack(doer,inst)
	if inst.prefab == "anvil" and inst.ReForge ~= nil then
		local backpack = GLOBAL.GetClosestInstWithTag("backpack",inst,3)
	    if backpack then
	    	if backpack.components.equippable and backpack.components.equippable.isequipped == false and backpack.components.container and backpack.components.container:IsEmpty() and inst.components.container and inst.components.container:GetItemInSlot(1) == nil then
	        	inst:ReForge(doer,backpack)
	    	elseif backpack.components.container and backpack.components.container:IsEmpty() == false then
	    		doer.components.talker:Say(STRINGS.MOD_MODIFIER.ANVIL.BACKPACK_NOT_EMPTY)
	    	end
	    elseif inst.components.container and inst.components.container:GetItemInSlot(1) ~= nil then
	    	doer.components.talker:Say(STRINGS.MOD_MODIFIER.ANVIL.ITEM_IN_ANVIL)
	    else
	    	doer.components.talker:Say(STRINGS.MOD_MODIFIER.ANVIL.NO_BACKPACK)
	    end
	end
end

AddModRPCHandler("ModModifier","ReforgeBackpack",ReforgeBackpack)

local function backpackbutton(inst, doer)
    if inst.components.container ~= nil and inst.prefab == "anvil" then
        ReforgeBackpack(doer,inst)
    elseif inst.replica.container ~= nil and not inst.replica.container:IsBusy() then
        SendModRPCToServer(MOD_RPC["ModModifier"]["ReforgeBackpack"],inst)
    end
end

local CONTROLLER_REFORGE = GetModConfigData("CONTROLLER_REFORGE")
local CONTROLLER_ACTIVATE = GetModConfigData("ACTIVATE")

if CONTROLLER_ACTIVATE == true then
	GLOBAL.TheInput:AddControlHandler(CONTROLLER_REFORGE, function()
		if GLOBAL.ThePlayer then
			local pos = GLOBAL.ThePlayer:GetPosition()
			local anvil = TheSim:FindEntities(pos.x, pos.y, pos.z, 4, {"anvil"}, nil, nil)
			if anvil ~= nil then
				SendModRPCToServer(MOD_RPC["ModModifier"]["Reforge"],anvil[1])
			end
		end
	end)
end

local function AddQuestion(self,container,doer)
	local widget = container.replica.container:GetWidget()
	local item3 = container.replica.container:GetItemInSlot(3)
	local button1 = {
		text = "Yes",
		cb = function()
			widget.buttoninfo.fn(container, doer)
			self.askquestion:Kill()
		end,
	}
	local button2 = {
		text = "No",
		cb = function()
			self.askquestion:Kill()
		end,
	}

	self.askquestion = self:AddChild(TEMPLATES.CurlyWindow(450,300,nil,{button1,button2},nil,"Are you sure that you want to consume "..item3:GetDisplayName().."?"))
	self.askquestion.body:SetSize(50)
	self.askquestion.body:SetPosition(0, 70)
	self.askquestion.actions.items[1].text:SetSize(40)
	self.askquestion.actions.items[1].text:SetScale(1.2,1)
	self.askquestion.actions.items[1]:SetScale(1,1.2)
	self.askquestion.actions.items[2].text:SetSize(40)
	self.askquestion.actions.items[2].text:SetScale(1.2,1)
	self.askquestion.actions.items[2]:SetScale(1,1.2)
end

local chance_modifier = {
	
	400,
	400,
	400,
	400,
	400,
	300,
	100,
	GLOBAL.TUNING.MOD_MODIFIER.CHANCE_8,
	GLOBAL.TUNING.MOD_MODIFIER.CHANCE_9,

}

local highermodifier = GLOBAL.TUNING.MOD_MODIFIER.HIGHER_CHANCES

local attribute_names = {
	feather_robin_winter = "Speed",
	boneshard = "Durability",
	houndstooth = "Damage",
	marble = "Armor",
	twigs = "Range",
	ice = "Cold-Insulation",
	beefalowool = "Heat-Insulation",
	honey = "Waterproofing",
	lightbulb = "Glowing-Range",
	flint = "Efficiency",
	rope = "Space",
	purplegem = "Magic",
	batwing = "Leech",
	petals = "Sanity Aura",
	slurper_pelt = "Hunger Reduction",

}

local function GetPercent(table,index)
	local max = 0
	for k,v in ipairs(table) do
		max = max + v
	end
	return ((table[index] or 1) / max)
end

local function ChangePercents(self,table,multiplier)
	multiplier = multiplier or 6
	for k,v in pairs(chance_modifier) do
		if self.modifiers["modifier_"..k] ~= nil and self.modifiers["modifier_percent_"..k] then
			local percent = math.floor(GetPercent(table,k)* 100) or 100
			self.modifiers["modifier_"..k]:SetSize(20,math.max(percent*multiplier,1))
			self.modifiers["modifier_"..k]:SetPosition(-152 + 30*k,-20 - (40 - percent*multiplier/100*40))
			if percent == 0 then
				percent = math.floor(GetPercent(table,k)* 10000)/100
			end
			self.modifiers["modifier_percent_"..k]:SetString(percent.."%")
		end
	end
end

local function ResetPercents(self)
	for count = 1,9 do
		if self.modifiers["modifier_"..count] ~= nil and self.modifiers["modifier_percent_"..count] ~= nil then
			self.modifiers["modifier_"..count]:SetPosition(-152 + 30*count,-20)
			self.modifiers["modifier_"..count]:SetSize(20,100)
			self.modifiers["modifier_percent_"..count]:SetString(count)
			self.modifiers["modifier_percent_"..count]:SetPosition(-152 + 30*count,-80)
		end
	end
end

local function ShowChances(self,container)
	local item1 = container.replica.container:GetItemInSlot(1)
	local item2 = container.replica.container:GetItemInSlot(2)
	local item3 = container.replica.container:GetItemInSlot(3)

	local name = "No Item"
	if item1 ~= nil and item1.replica.mod_modifier then	
		local slot = item2 and item2.prefab and TUNING.MOD_MODIFIER.SLOT_ITEMS[item2.prefab] or 1
		name = GLOBAL.FirstToUpper(item1.replica.mod_modifier.attributes[slot]:value() or "No Item")
		self.expected_slot2:SetString(slot)
	end
	if item3 ~= nil then
		if item3:HasTag("mod_modified_8") or item3:HasTag("mod_modified_9") then
			local max_mod = math.max(unpack(item3.replica.mod_modifier:GetValues("numbers")))
			ChangePercents(self,highermodifier[max_mod],3)
		else
			name = attribute_names[item3.prefab] or "No Item"
			ChangePercents(self,chance_modifier,6)
		end
	end
	self.expected_attribute2:SetString(name)
end

AddClassPostConstruct("widgets/containerwidget", function(self)

	local old_OnOpen = self.Open 
	self.Open = function(self,container,doer)
		local widget = container.replica.container:GetWidget()
		local ret = old_OnOpen(self,container,doer)
		if widget.bgscale ~= nil then
			self.bganim:SetScale(widget.bgscale)
		end
		--[[if container.prefab == "anvil" and GLOBAL.TUNING.MOD_MODIFIER.BACKPACKS == 1 then
			self.button2 = self:AddChild(ImageButton("images/ui.xml", "button_small.tex", "button_small_over.tex", "button_small_disabled.tex", nil, nil, {1,1}, {0,0}))
			self.button2.image:SetScale(1.07)
		    self.button2.text:SetPosition(2,-2)
			self.button2:SetPosition(Vector3(0, 65, 0))
		    self.button2:SetText("Backpack")
			self.button2:SetOnClick(function()
				if doer ~= nil then
		                if doer:HasTag("busy") then
		                    --Ignore button2 click when doer is busy
		                    return
		                elseif doer.components.playercontroller ~= nil then
		                    local iscontrolsenabled, ishudblocking = doer.components.playercontroller:IsEnabled()
		                    if not (iscontrolsenabled or ishudblocking) then
		                        --Ignore button2 click when controls are disabled
		                        --but not just because of the HUD blocking input
		                        return
		                    end
		                end
		            end
		            backpackbutton(container, doer)
		        end)
			self.button2:SetFont("buttonfont")
		    self.button2:SetDisabledFont("buttonfont")
		    self.button2:SetTextSize(33)
		    self.button2.text:SetVAlign(0)
		    self.button2.text:SetColour(0, 0, 0, 1)

		    self.button2:Enable()

		    if GLOBAL.TheInput:ControllerAttached() then
		        --self.button2:Hide()
		    end
		    self.button2.inst:ListenForEvent("continuefrompause", function()
		        if GLOBAL.TheInput:ControllerAttached() then
		            self.button2:Hide()
		        else
		            self.button2:Show()
		        end
		    end, TheWorld)
		end]]
		--[[if container.prefab == "anvil" then
			if self.button then
				self.button:SetOnClick(function()
					if doer ~= nil then
	                    if doer:HasTag("busy") then
	                        --Ignore button click when doer is busy
	                        return
	                    elseif doer.components.playercontroller ~= nil then
	                        local iscontrolsenabled, ishudblocking = doer.components.playercontroller:IsEnabled()
	                        if not (iscontrolsenabled or ishudblocking) then
	                            --Ignore button click when controls are disabled
	                            --but not just because of the HUD blocking input
	                            return
	                        end
	                    end
	                end
	                local item3 = container.replica.container:GetItemInSlot(3)
	                if item3 and (item3:HasTag("mod_modified_8") or item3:HasTag("mod_modified_9")) then
	                	AddQuestion(self,container,doer)
	                else
	                	widget.buttoninfo.fn(container, doer)
	                end
	            end)
			end
		end]]
		if container.prefab == "anvil" then
			self.help_text = self:AddChild(TEMPLATES.CurlyWindow(200,200,"Presumable Results"))
			self.help_text:SetPosition(-350,-50)
			self.help_text:SetScale(1,1)
			self.expected_attribute = self.help_text:AddChild(Text("spirequal_outline",25,"Attribute"))
			self.expected_attribute:SetPosition(-70,80)
			self.expected_attribute2 = self.help_text:AddChild(Text("spirequal_outline",25,"No Item"))
			self.expected_attribute2:SetPosition(70,80)
			self.expected_slot = self.help_text:AddChild(Text("spirequal_outline",25,"Slot"))
			self.expected_slot:SetPosition(-70,55)
			self.expected_slot2 = self.help_text:AddChild(Text("spirequal_outline",25,"No Item"))
			self.expected_slot2:SetPosition(70,55)
			self.modifiers = {}
			for count = 1,7 do
				self.modifiers["modifier_"..count] = self.help_text:AddChild(Image("images/mod_modifier_images.xml","modifier_"..count..".tex"))
				self.modifiers["modifier_"..count]:SetPosition(-152 + 30*count,-20)
				self.modifiers["modifier_"..count]:SetSize(20,100)
				self.modifiers["modifier_percent_"..count] = self.help_text:AddChild(Text("spirequal_outline",20,count))
				self.modifiers["modifier_percent_"..count]:SetPosition(-152 + 30*count,-80)
			end

			if TUNING.MOD_MODIFIER.MORE_MODIFIERS ~= 0 then
				for count = 8,9 do
					self.modifiers["modifier_"..count] = self.help_text:AddChild(Image("images/mod_modifier_images.xml","modifier_"..count..".tex"))
					self.modifiers["modifier_"..count]:SetPosition(-152 + 30*count,-20)
					self.modifiers["modifier_"..count]:SetSize(20,100)
					self.modifiers["modifier_percent_"..count] = self.help_text:AddChild(Text("spirequal_outline",20,count))
					self.modifiers["modifier_percent_"..count]:SetPosition(-152 + 30*count,-80)
				end
			end
			ShowChances(self,container)
		end

		self.onitemlosefnModified = function(inst, data)
			if inst.prefab == "anvil" then
				if data then
					if (data.slot == 3 or data.slot == 1) then
						self.expected_attribute2:SetString("No Item")
						ResetPercents(self)
					end
					if data.slot == 2 then
						self.expected_slot2:SetString("No Item")
					end
				end
			end
		end
	    self.inst:ListenForEvent("itemlose", self.onitemlosefnModified, container)

	    self.onitemgetfnModified = function(inst, data) 
	    	if inst.prefab == "anvil" then
				ShowChances(self,inst)
			end
		end
	    self.inst:ListenForEvent("itemget", self.onitemgetfnModified, container)

	    self.onrefreshfnModified = function(inst, data) end
	    self.inst:ListenForEvent("refresh", self.onrefreshfnModified, container)
		return ret
	end
end)
