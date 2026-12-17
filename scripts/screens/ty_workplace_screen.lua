--[[
	生产建筑派工界面：空闲户籍人口 ↔ 当前编制
]]

local Screen = require "widgets/screen"
local Widget = require "widgets/widget"
local Text = require "widgets/text"
local Image = require "widgets/image"
local ImageButton = require "widgets/imagebutton"

local TY_RPC = "ty"
local BG_W = 700
local BG_H = 480

local function ParseSlots(str, max_slots)
	local slots = {}
	max_slots = max_slots or 3
	for i = 1, max_slots do
		slots[i] = ""
	end
	if type(str) ~= "string" or str == "" then
		return slots
	end
	local i = 1
	for part in string.gmatch(str .. ";", "([^;]*);") do
		if i > max_slots then
			break
		end
		slots[i] = part or ""
		i = i + 1
	end
	return slots
end

local function GetNpcDisplayName(prefab)
	if prefab == nil or prefab == "" then
		return "-"
	end
	local key = string.upper(prefab)
	return (STRINGS.NAMES ~= nil and STRINGS.NAMES[key]) or prefab
end

local TyWorkplaceScreen = Class(Screen, function(self, owner, farm)
	self.owner = owner
	self.farm = farm
	Screen._ctor(self, "TyWorkplaceScreen")

	local black = self:AddChild(ImageButton("images/global.xml", "square.tex"))
	black.image:SetVRegPoint(ANCHOR_MIDDLE)
	black.image:SetHRegPoint(ANCHOR_MIDDLE)
	black.image:SetVAnchor(ANCHOR_MIDDLE)
	black.image:SetHAnchor(ANCHOR_MIDDLE)
	black.image:SetScaleMode(SCALEMODE_FILLSCREEN)
	black.image:SetTint(0, 0, 0, .55)
	black:SetOnClick(function() self:Close() end)
	black:SetHelpTextMessage("")

	self.root = self:AddChild(Widget("root"))
	self.root:SetScaleMode(SCALEMODE_PROPORTIONAL)
	self.root:SetHAnchor(ANCHOR_MIDDLE)
	self.root:SetVAnchor(ANCHOR_MIDDLE)
	self.root:SetPosition(0, 10)

	self.bg = self.root:AddChild(Image("images/global.xml", "square.tex"))
	self.bg:SetSize(BG_W, BG_H)
	self.bg:SetTint(0.15, 0.12, 0.1, 0.92)

	self.title = self.root:AddChild(Text(HEADERFONT, 32))
	self.title:SetString(STRINGS.TY_WORKPLACE_TITLE or "Workers")
	self.title:SetPosition(0, BG_H * 0.5 - 36)
	self.title:SetColour(1, 0.95, 0.8, 1)

	self.status = self.root:AddChild(Text(BODYTEXTFONT, 22))
	self.status:SetPosition(0, BG_H * 0.5 - 70)
	self.status:SetColour(0.85, 0.85, 0.75, 1)

	self.assigned_root = self.root:AddChild(Widget("assigned"))
	self.assigned_root:SetPosition(-160, 40)
	local assigned_label = self.assigned_root:AddChild(Text(HEADERFONT, 24))
	assigned_label:SetString(STRINGS.TY_WORKPLACE_ASSIGNED or "Assigned")
	assigned_label:SetPosition(0, 120)
	assigned_label:SetColour(0.95, 0.9, 0.7, 1)

	self.idle_root = self.root:AddChild(Widget("idle"))
	self.idle_root:SetPosition(160, 40)
	local idle_label = self.idle_root:AddChild(Text(HEADERFONT, 24))
	idle_label:SetString(STRINGS.TY_WORKPLACE_IDLE or "Idle")
	idle_label:SetPosition(0, 120)
	idle_label:SetColour(0.95, 0.9, 0.7, 1)

	self.assigned_rows = {}
	self.idle_rows = {}
	self.idle_npcs = {}

	self.hint = self.root:AddChild(Text(BODYTEXTFONT, 18))
	self.hint:SetString(STRINGS.TY_WORKPLACE_HINT or "")
	self.hint:SetPosition(0, -BG_H * 0.5 + 40)
	self.hint:SetColour(0.75, 0.7, 0.6, 1)
	self.hint:SetRegionSize(BG_W - 40, 40)
	self.hint:EnableWordWrap(true)

	self._on_dirty = function()
		self:Refresh()
	end
	if self.farm ~= nil then
		self.inst:ListenForEvent("ty_mine_wp_dirty", self._on_dirty, self.farm)
		self.inst:ListenForEvent("ty_forestfarm_wp_dirty", self._on_dirty, self.farm)
	end

	self:Refresh()
	SendModRPCToServer(GetModRPC(TY_RPC, "WorkplaceQueryIdle"), self.farm)

	TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/craft_open")
end)

function TyWorkplaceScreen:OnDestroy()
	if self.farm ~= nil and self._on_dirty ~= nil then
		self.inst:RemoveEventCallback("ty_mine_wp_dirty", self._on_dirty, self.farm)
		self.inst:RemoveEventCallback("ty_forestfarm_wp_dirty", self._on_dirty, self.farm)
	end
	Screen.OnDestroy(self)
end

function TyWorkplaceScreen:Close()
	TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/craft_close")
	TheFrontEnd:PopScreen(self)
end

function TyWorkplaceScreen:OnControl(control, down)
	if Screen.OnControl(self, control, down) then
		return true
	end
	if not down and (control == CONTROL_CANCEL or control == CONTROL_OPEN_DEBUG_MENU) then
		self:Close()
		return true
	end
	return false
end

function TyWorkplaceScreen:SetIdleList(npcs)
	self.idle_npcs = npcs or {}
	self:RefreshIdle()
end

function TyWorkplaceScreen:Refresh()
	if self.farm == nil or not self.farm:IsValid() then
		self:Close()
		return
	end

	local count = self.farm._ty_wp_count ~= nil and self.farm._ty_wp_count:value() or 0
	local onduty = self.farm._ty_wp_onduty ~= nil and self.farm._ty_wp_onduty:value() or 0
	local progress = self.farm._ty_wp_progress ~= nil and self.farm._ty_wp_progress:value() or 0
	local ready = self.farm._harvestable ~= nil and self.farm._harvestable:value()

	local status_str
	if ready then
		status_str = STRINGS.TY_WORKPLACE_STATUS_READY or "Ready"
	elseif count <= 0 then
		status_str = STRINGS.TY_WORKPLACE_STATUS_IDLE or "Idle"
	else
		status_str = string.format(
			STRINGS.TY_WORKPLACE_STATUS_WORKING or "Working %d  On duty %d  Progress %d%%",
			count,
			onduty,
			progress
		)
	end
	self.status:SetString(status_str)

	self:RefreshAssigned()
	self:RefreshIdle()
end

function TyWorkplaceScreen:RefreshAssigned()
	for _, row in ipairs(self.assigned_rows) do
		row:Kill()
	end
	self.assigned_rows = {}

	local max_slots = TUNING.TY_WORKPLACE_MAX_WORKERS or 3
	local slots = ParseSlots(self.farm._ty_wp_slots ~= nil and self.farm._ty_wp_slots:value() or "", max_slots)

	for i = 1, max_slots do
		local prefab = slots[i]
		local row = self.assigned_root:AddChild(Widget("aslot" .. i))
		row:SetPosition(0, 70 - (i - 1) * 55)

		local label = row:AddChild(Text(BODYTEXTFONT, 22))
		label:SetHAlign(ANCHOR_LEFT)
		label:SetRegionSize(180, 30)
		label:SetPosition(-20, 0)
		if prefab ~= nil and prefab ~= "" then
			label:SetString(string.format("%d. %s", i, GetNpcDisplayName(prefab)))
			label:SetColour(0.9, 0.9, 0.85, 1)
		else
			label:SetString(string.format("%d. (%s)", i, STRINGS.TY_WORKPLACE_EMPTY or "empty"))
			label:SetColour(0.55, 0.5, 0.45, 1)
		end

		if prefab ~= nil and prefab ~= "" then
			local btn = row:AddChild(ImageButton("images/global.xml", "square.tex"))
			btn:ForceImageSize(70, 28)
			btn:SetPosition(100, 0)
			btn:SetText(STRINGS.TY_WORKPLACE_UNASSIGN or "Remove")
			btn:SetOnClick(function()
				SendModRPCToServer(GetModRPC(TY_RPC, "WorkplaceUnassign"), self.farm, i)
			end)
		end

		self.assigned_rows[i] = row
	end
end

function TyWorkplaceScreen:RefreshIdle()
	for _, row in ipairs(self.idle_rows) do
		row:Kill()
	end
	self.idle_rows = {}

	local list = self.idle_npcs or {}
	if #list == 0 then
		local empty = self.idle_root:AddChild(Text(BODYTEXTFONT, 20))
		empty:SetString(STRINGS.TY_WORKPLACE_NO_IDLE or "No idle residents")
		empty:SetColour(0.6, 0.55, 0.5, 1)
		empty:SetPosition(0, 60)
		self.idle_rows[1] = empty
		return
	end

	for i, npc in ipairs(list) do
		if i > 8 then
			break
		end
		local row = self.idle_root:AddChild(Widget("idle" .. i))
		row:SetPosition(0, 70 - (i - 1) * 42)

		local name = "-"
		if npc ~= nil and npc:IsValid() then
			name = GetNpcDisplayName(npc.prefab)
		end
		local label = row:AddChild(Text(BODYTEXTFONT, 20))
		label:SetHAlign(ANCHOR_LEFT)
		label:SetRegionSize(160, 28)
		label:SetPosition(-30, 0)
		label:SetString(name)
		label:SetColour(0.9, 0.9, 0.85, 1)

		local btn = row:AddChild(ImageButton("images/global.xml", "square.tex"))
		btn:ForceImageSize(70, 28)
		btn:SetPosition(100, 0)
		btn:SetText(STRINGS.TY_WORKPLACE_ASSIGN or "Assign")
		btn:SetOnClick(function()
			if npc ~= nil and npc:IsValid() then
				SendModRPCToServer(GetModRPC(TY_RPC, "WorkplaceAssign"), self.farm, npc)
			end
		end)

		self.idle_rows[i] = row
	end
end

return TyWorkplaceScreen
