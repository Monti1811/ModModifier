local MAX_MODIFIERS = TUNING.MOD_MODIFIER.MAX_AMOUNT_MODIFIERS or 4
local Spells = require("modifier_util/modifier_magic")

local function OnCountDirty(inst)
	inst.replica.mod_modifier.count = inst.replica.mod_modifier._count:value()
	if TUNING.MOD_MODIFIER.BACKPACKS ~= 2 then
		inst.replica.mod_modifier:SetBackpackSpace()
	end
end

local function OnScaleDirty(inst)
	local modifier = inst.replica.mod_modifier._scale:value() or 1
	inst.AnimState:SetScale(modifier,modifier,modifier)
end

local function OnReticuleDirty(inst)
	inst.replica.mod_modifier:AddReticule(inst.replica.mod_modifier._reticule:value())
end

local function OnRealisticAttributesDirty(inst)
	local val = inst.replica.mod_modifier._realistic_attributes:value() or 1
	devprint("OnRealisticAttributesDirty", val, TUNING.MOD_MODIFIER.ITEMTYPES_INVERTED[val])
	inst.replica.mod_modifier.realistic_attributes = TUNING.MOD_MODIFIER.ITEMTYPES_INVERTED[val]
end

local netvars = {modifiers = true,numbers = false,values_modified = true,attributes = true,}

local Mod_Modifier = Class(function(self, inst)
	self.inst = inst

	self.modifiers = {}
	self.numbers = {}
	self.values_modified = {}
	self.attributes = {}
	self.attributes_cache = {}

	for k,v in pairs(netvars) do
		for count = 1,MAX_MODIFIERS do
			self[k][count] = v and net_string(inst.GUID, "mod_modifier."..k..count) or net_smallbyte(inst.GUID, "mod_modifier."..k..count)
		end
	end

	self._count = net_smallbyte(inst.GUID,"mod_modifier.count","count_dirty")
	self._reticule = net_string(inst.GUID,"mod_modifier.reticule","reticule_dirty")
	self._scale = net_float(inst.GUID,"mod_modifier.scale","scale_dirty")
	self._scale:set(1)
	self._attackspeed = net_float(inst.GUID,"mod_modifier.attackspeed","attackspeed_dirty")
	self._attackspeed:set(1)
	self._realistic_attributes = net_smallbyte(inst.GUID,"mod_modifier.realistic_attributes", "realistic_attributes_dirty")
	self.realistic_attributes = "something_else"

	--Leveling attribute
	self.mod_modifier_leveler_curr_exp = net_float(self.inst.GUID, "mod_modifier_leveler.curr_exp")
	self.mod_modifier_leveler_max_exp = net_float(self.inst.GUID, "mod_modifier_leveler.max_exp")
	self.mod_modifier_leveler_curr_lvl = net_shortint(self.inst.GUID, "mod_modifier_leveler.curr_lvl")
	self.mod_modifier_leveler_max_lvl = net_shortint(self.inst.GUID, "mod_modifier_leveler.max_lvl")

	self.inst:ListenForEvent("scale_dirty", OnScaleDirty)
	if not TheWorld.ismastersim then
		self.inst:ListenForEvent("count_dirty", OnCountDirty)
		self.inst:ListenForEvent("reticule_dirty", OnReticuleDirty) --can only be listened to on the client, if listened to on the client and server only the server function runs (no idea why!)
		self.inst:ListenForEvent("realistic_attributes_dirty", OnRealisticAttributesDirty)
	end
	
end)

function Mod_Modifier:GetValues(table)
	local tab = {}
	for k,v in ipairs(self[table]) do
		tab[k] = v:value()
	end
	return tab
end

function Mod_Modifier:UpdateAttributeCache()
	for key, netvar in ipairs(self.attributes) do
		self.attributes_cache[key] = netvar:value()
	end
end

function Mod_Modifier:HasSameAttribute(attribute, slot)
	for key, att in ipairs(self.attributes_cache) do
		if key ~= slot then
			if att == attribute then
				return true
			end
		end
	end
	return false
end

--Add the reticule to the client, needs to be there before the server otherwise crash happens because component actions are missmatched
function Mod_Modifier:AddReticule(fn)
	devprint("Mod_Modifier:AddReticule",fn)
	if fn ~= "" then
		if Spells.reticule[fn] then
			Spells.reticule[fn](self.inst)
		end
	end
end

--A copy of the widgetsetup fn to make it compatible with mods that don't transmit the data parameter
local function CustomWidgetSetup(container,widget)
	container.widget = widget

	local opener = container.opener

	-- We need to kill the containerwidget as it would only be killed in 0.3 seconds, but
	-- controls.containers[container.inst] is overwritten with the new containerwidget,
	-- so the old containerwidget will not be removed
	if ThePlayer and ThePlayer.HUD and ThePlayer.HUD.controls.containers then
		local containerwidget = ThePlayer.HUD.controls.containers[container.inst]
		if containerwidget then
			containerwidget.inst:DoTaskInTime(0.3, function()
				containerwidget:Kill()
			end)
		end
	end
	if opener then
		container:DetachOpener()
	end

	container:SetNumSlots(widget.slotpos ~= nil and #widget.slotpos or 0)

	if container.classified ~= nil then
		-- If the container is already initialized (container.classified._slottasks ~= nil), we will not do anything as this is a case that may happen on the client
		if container.classified._slottasks == nil then
			container.classified:InitializeSlots(container:GetNumSlots())
		end

	end

	if opener then
		container:AttachOpener(opener)
	end

	if container.issidewidget then
		if container._onputininventory == nil then
			container._owner = nil
			container._ondropped = function(inst)
				if container._owner ~= nil then
					local owner = container._owner
					container._owner = nil
					if owner.HUD ~= nil then
						owner:PushEvent("refreshcrafting")
					end
				end
			end
			container._onputininventory = function(inst, owner)
				container._ondropped(inst)
				container._owner = owner
				if owner ~= nil and owner.HUD ~= nil then
					owner:PushEvent("refreshcrafting")
				end
			end
			container.inst:ListenForEvent("onputininventory", container._onputininventory)
			container.inst:ListenForEvent("ondropped", container._ondropped)
		end
	end
end

local containers = require "containers"

local normationytab = { [8] = -10,[12] = -35}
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


local function BackPackWith3RowsCustom(container,widget,count,init_space)
	devprint("BackPackWith3RowsCustom", container,widget,count,init_space)
	init_space = widget.baseslots or init_space
	widget.slotpos = {}

	widget.pos = Vector3(-100, -100, 0)
	widget.bgscale = {x = 1, y = math.ceil(count/3) / (init_space/3) , z = 0}
	devdumptable(widget.bgscale)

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

function Mod_Modifier:SetBackpackSpace(count)

	self.count = count or self.count
	local container = self.inst.replica.container
	if container == nil then return end
	container:Close()

	local widget = deepcopy(container:GetWidget())

	local init_space = containers.params[self.inst.prefab] and #containers.params[self.inst.prefab].widget.slotpos or 8
	local space_y = math.ceil(self.count/2) / (init_space/2)

	if widget.is3rows == true then
		BackPackWith3RowsCustom(container,widget,self.count,init_space)
		return
	elseif self.count > 18 then
		BackPackWith3Rows(container,widget,self.count,init_space)
		return
	end

	widget.pos = Vector3(10 - 25 , -50, 0)	
	widget.bgscale = {x = 1, y = space_y, z = 0}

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

	CustomWidgetSetup(container, widget)
end

return Mod_Modifier