--[[
	NPC 房屋独立界面（世界里点房屋打开）
	布局：上区左标题/税收 + 右房屋五槽；下区升级栏
]]

local Screen = require "widgets/screen"
local Widget = require "widgets/widget"
local Text = require "widgets/text"
local Image = require "widgets/image"
local ImageButton = require "widgets/imagebutton"
local UIAnim = require "widgets/uianim"

local ATLAS = "images/ui/ty_ui.xml"

local BG_W = 1200
local BG_H = 650
local ROOT_OFFSET_X = 0
local ROOT_OFFSET_Y = 10

local LABEL_NATIVE_W = 173
local LABEL_NATIVE_H = 100

-- 与 Intro 一级标签列对齐（左侧占位，避免内容区铺满导致错位）
local PRIMARY_LABEL_SCALE = 0.85
local PRIMARY_LABEL_W = LABEL_NATIVE_W * PRIMARY_LABEL_SCALE
local PRIMARY_LABEL_H = LABEL_NATIVE_H * PRIMARY_LABEL_SCALE
local PRIMARY_ICON_SCALE_X = 0.7
local PRIMARY_ICON_SCALE_Y = 0.6
local PRIMARY_LEFT_PAD = 105
local PRIMARY_TOP_PAD = 70
local PRIMARY_BG_TEX = "label_background_1.tex"
local PRIMARY_ICON_TEX = "residents.tex"

local SUB_BG_OFF_TEX = "label_background_2_off.tex"
local SUB_BG_HOVER_TEX = "label_background_2_hover.tex"
local SUB_LABEL_FOCUS_SCALE = 1.06

-- 内容区外边距（与 Intro 原居民/房屋页一致）
local CONTENT_LEFT_GAP = 30  -- 一级标签列右缘 → 内容区左缘
local CONTENT_RIGHT_PAD = 80
local CONTENT_TOP_PAD = 40
local CONTENT_BOTTOM_PAD = 30

local COL_GAP = -10
local ROW_GAP = 12
local TITLE_FLOW_GAP = 12

local HOUSE_WIDTH_RATIO = 0.92
local HOUSE_HEIGHT_RATIO = 0.95
local HOUSE_ASPECT = 0.72
local SLOT_COUNT = 5
local CLOSE_SIZE_RATIO = 0.05

local SLOT_X_BASE = 3
local SLOT_Y_BASE = 40
local SLOT_MID_SPACING = 77
local SLOT_LEFT_SPACING = 162
local SLOT_RIGHT_SPACING = 160
local SLOT_Y_MID = -20
local SLOT_Y_SIDE = -170

local NPC_SCALE = 0.27
local NPC_OFFSET_X = 0
local NPC_OFFSET_Y = -50

local TITLE_RATIO = 0.3
local TITLE_LABEL_H = nil
local TITLE_TEXT_SCALE = 0.7
local FLOW_ICON_SIZE = 28
local FLOW_ICON_TEXT_GAP = 8
local FLOW_TEXT_SIZE = 22
local FLOW_TEXT = "税收 50/分钟"

local UPGRADE_INFO_SIZE = 32
local UPGRADE_BOX_HEIGHT_RATIO = 0.85
local UPGRADE_BTN_SCALE = 0.7
local UPGRADE_BTN_W = LABEL_NATIVE_W * UPGRADE_BTN_SCALE
local UPGRADE_BTN_H = LABEL_NATIVE_H * UPGRADE_BTN_SCALE
local UPGRADE_ICON_SCALE = 0.8
local UPGRADE_INNER_PAD = 16
local UPGRADE_INFO_BTN_GAP = 0

-- 与 ty_house_residents.LEVEL_UNLOCKED_SLOTS 保持一致
local LEVEL_UNLOCKED_SLOTS = {
	[1] = { [1] = true, [3] = true },
	[2] = { [1] = true, [2] = true, [3] = true },
	[3] = { [1] = true, [2] = true, [3] = true, [4] = true },
	[4] = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true },
	[5] = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true },
}

local PORTRAIT_DEFS = {
	ty_fisherman = {
		bank = "wilson",
		build = "ty_w_fisherman",
		hide = {
			"ARM_carry", "HAT", "HAIR_HAT", "HEAD_HAT",
			"HEAD_HAT_NOHELM", "HEAD_HAT_HELM",
			"swap_object", "swap_hat", "beard",
			"hairpigtails", "HAIR_pigtails",
		},
		show = { "ARM_normal", "HEAD" },
	},
	ty_farmwife = {
		bank = "ty_npc_farmer_2_bank",
		build = "ty_npc_farmer_2_build",
		hide = { "swap_hat", "swap_object", "arm_carry" },
		show = {},
	},
}

local GRID_LINE_THICKNESS_SCALE = 0.8
local _line_native_w, _line_native_h

local function ClampHouseLevel(level)
	level = math.floor(tonumber(level) or 1)
	if level < 1 then
		return 1
	elseif level > 5 then
		return 5
	end
	return level
end

local function IsSlotUnlocked(level, slot)
	local map = LEVEL_UNLOCKED_SLOTS[ClampHouseLevel(level)] or LEVEL_UNLOCKED_SLOTS[1]
	return map[slot] == true
end

local function ParseHouseSlots(slots_str)
	local parts = {}
	slots_str = slots_str or ""
	for i = 1, SLOT_COUNT do
		parts[i] = ""
	end
	local i = 1
	for piece in string.gmatch(slots_str .. ";", "([^;]*);") do
		if i <= SLOT_COUNT then
			parts[i] = piece
			i = i + 1
		end
	end
	return parts
end

local function ReadHouseState(house)
	local level = 1
	local slots = { "", "", "", "", "" }
	if house == nil then
		return level, slots
	end
	if house._ty_house_level ~= nil then
		level = ClampHouseLevel(house._ty_house_level:value())
	elseif house.components ~= nil and house.components.ty_house_residents ~= nil then
		level = house.components.ty_house_residents:GetLevel()
	end
	if house._ty_house_slots ~= nil then
		slots = ParseHouseSlots(house._ty_house_slots:value())
	elseif house.components ~= nil and house.components.ty_house_residents ~= nil then
		local residents = house.components.ty_house_residents
		for i = 1, SLOT_COUNT do
			local npc = residents:GetResident(i)
			slots[i] = (npc ~= nil and npc.prefab) or ""
		end
	end
	return level, slots
end

local function UpgradeInfoText(level)
	level = ClampHouseLevel(level)
	if level >= 5 then
		return "5级 已满级"
	end
	return string.format("%d级 升级可容纳人数+1", level)
end


local function GetPrimaryColumnX()
	return -BG_W * 0.5 + PRIMARY_LEFT_PAD
end

-- 与 Intro GetResidentsContentRect 同算法：给一级标签列留位
local function GetContentRect()
	local left = GetPrimaryColumnX() + PRIMARY_LABEL_W * 0.5 + CONTENT_LEFT_GAP
	local right = BG_W * 0.5 - CONTENT_RIGHT_PAD
	local top = BG_H * 0.5 - CONTENT_TOP_PAD
	local bottom = -BG_H * 0.5 + CONTENT_BOTTOM_PAD
	return {
		left = left,
		right = right,
		top = top,
		bottom = bottom,
		w = right - left,
		h = top - bottom,
		cx = (left + right) * 0.5,
		cy = (top + bottom) * 0.5,
	}
end

local function MakePrimaryTabPlaceholder(parent)
	local root = parent:AddChild(Widget("primary_tab_placeholder"))
	local x = GetPrimaryColumnX()
	local y = BG_H * 0.5 - PRIMARY_LABEL_H * 0.5 - PRIMARY_TOP_PAD
	root:SetPosition(x, y)

	local bg = root:AddChild(Image(ATLAS, PRIMARY_BG_TEX))
	bg:SetSize(PRIMARY_LABEL_W, PRIMARY_LABEL_H)
	bg:SetClickable(false)

	local icon = root:AddChild(Image(ATLAS, PRIMARY_ICON_TEX))
	icon:SetScale(PRIMARY_ICON_SCALE_X, PRIMARY_ICON_SCALE_Y)
	icon:SetClickable(false)

	return root
end

local function SizeHorizontalLine(line, length)
	local nh = _line_native_h
	if nh == nil then
		local _, h = line:GetSize()
		_line_native_h = (type(h) == "number" and h > 0) and h or 4
		nh = _line_native_h
	end
	line:SetSize(length, nh * GRID_LINE_THICKNESS_SCALE)
end

local function SizeVerticalLine(line, length)
	local nw = _line_native_w
	if nw == nil then
		local w = line:GetSize()
		_line_native_w = (type(w) == "number" and w > 0) and w or 4
		nw = _line_native_w
	end
	line:SetSize(nw * GRID_LINE_THICKNESS_SCALE, length)
end

local function GetLineNativeWidth()
	if _line_native_w == nil then
		return 4 * GRID_LINE_THICKNESS_SCALE
	end
	return _line_native_w * GRID_LINE_THICKNESS_SCALE
end

local function AddLineBox(parent, w, h)
	local box = parent:AddChild(Widget("line_box"))
	local hw = w * 0.5
	local hh = h * 0.5

	local left = box:AddChild(Image(ATLAS, "label_vertical.tex"))
	SizeVerticalLine(left, h)
	local line_w = GetLineNativeWidth()
	local span_w = w + line_w

	local top = box:AddChild(Image(ATLAS, "label_horizontal.tex"))
	SizeHorizontalLine(top, span_w)
	top:SetPosition(0, hh)
	top:SetClickable(false)

	local bottom = box:AddChild(Image(ATLAS, "label_horizontal.tex"))
	SizeHorizontalLine(bottom, span_w)
	bottom:SetPosition(0, -hh)
	bottom:SetClickable(false)

	left:SetPosition(-hw, 0)
	left:SetClickable(false)

	local right = box:AddChild(Image(ATLAS, "label_vertical.tex"))
	SizeVerticalLine(right, h)
	right:SetPosition(hw, 0)
	right:SetClickable(false)

	return box
end

local function MakeNpcPortrait(parent, prefab_name, x, y)
	local def = PORTRAIT_DEFS[prefab_name]
	if def == nil then
		return nil
	end
	local portrait = parent:AddChild(Widget("npc_portrait"))
	portrait:SetPosition(x + NPC_OFFSET_X, y + NPC_OFFSET_Y)
	local anim = portrait:AddChild(UIAnim())
	local as = anim:GetAnimState()
	as:SetBank(def.bank)
	as:SetBuild(def.build)
	as:PlayAnimation("idle_loop", true)
	as:AnimateWhilePaused(true)
	local hides = def.hide or {}
	for i = 1, #hides do
		as:Hide(hides[i])
	end
	local shows = def.show or {}
	for i = 1, #shows do
		as:Show(shows[i])
	end
	anim:SetScale(NPC_SCALE)
	if anim.SetFacing ~= nil then
		anim:SetFacing(FACING_DOWN)
	elseif anim.inst ~= nil and anim.inst.Transform ~= nil then
		anim.inst.Transform:SetFourFaced()
		anim.inst.Transform:SetRotation(0)
	end
	anim:SetClickable(false)
	portrait.anim = anim
	portrait.prefab_name = prefab_name
	return portrait
end


local TyNpcHouseScreen = Class(Screen, function(self, owner, house)
	self.owner = owner
	self.house = house
	Screen._ctor(self, "TyNpcHouseScreen")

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
	self.root:SetPosition(ROOT_OFFSET_X, ROOT_OFFSET_Y)

	self.bg = self.root:AddChild(Image(ATLAS, "background.tex"))
	self.bg:SetSize(BG_W, BG_H)

	-- 左侧一级「居民」标签占位，对齐 Intro 栏位
	MakePrimaryTabPlaceholder(self.root)

	self:_BuildContent()

	self:StartUpdating()
	SetAutopaused(true)
	TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/craft_open")
end)

function TyNpcHouseScreen:_BuildContent()
	local rect = GetContentRect()
	local page = self.root:AddChild(Widget("house_page"))
	page:SetPosition(rect.cx, rect.cy)

	local col_gap = COL_GAP
	local row_gap = ROW_GAP
	local top_h = (rect.h - row_gap) * 0.75
	local bottom_h = (rect.h - row_gap) * 0.25
	local top_cy = rect.h * 0.5 - top_h * 0.5
	local bottom_cy = -rect.h * 0.5 + bottom_h * 0.5

	local top = page:AddChild(Widget("house_top"))
	top:SetPosition(0, top_cy)

	local left_w = (rect.w - col_gap) * 0.25
	local right_w = (rect.w - col_gap) * 0.75
	local left_cx = -rect.w * 0.5 + left_w * 0.5
	local right_cx = rect.w * 0.5 - right_w * 0.5

	----------------------------------------------------------------
	-- 上左：标题 + 流水方框
	----------------------------------------------------------------
	local left = top:AddChild(Widget("house_left"))
	left:SetPosition(left_cx, 0)

	local title_h
	if TITLE_LABEL_H ~= nil then
		title_h = math.min(TITLE_LABEL_H, top_h - TITLE_FLOW_GAP)
	else
		title_h = (top_h - TITLE_FLOW_GAP) * TITLE_RATIO
	end
	local flow_h = top_h - title_h - TITLE_FLOW_GAP
	local title_cy = top_h * 0.5 - title_h * 0.5
	local flow_cy = -top_h * 0.5 + flow_h * 0.5

	local title = left:AddChild(Widget("house_title"))
	title:SetPosition(0, title_cy)
	local title_bg = title:AddChild(Image(ATLAS, "text_label.tex"))
	title_bg:SetSize(left_w, title_h)
	title_bg:SetClickable(false)
	local title_text = title:AddChild(Image(ATLAS, "guiyuanju.tex"))
	title_text:SetScale(TITLE_TEXT_SCALE)
	title_text:SetClickable(false)

	local flow = left:AddChild(Widget("house_flow"))
	flow:SetPosition(0, flow_cy)
	local flow_bg = flow:AddChild(Image(ATLAS, "tax_background.tex"))
	flow_bg:SetSize(left_w, flow_h)
	flow_bg:SetClickable(false)

	local flow_row = flow:AddChild(Widget("flow_row"))
	local flow_icon = flow_row:AddChild(Image(ATLAS, "coin.tex"))
	flow_icon:SetSize(FLOW_ICON_SIZE, FLOW_ICON_SIZE)
	flow_icon:SetClickable(false)
	local flow_label = flow_row:AddChild(Text(BODYTEXTFONT, FLOW_TEXT_SIZE))
	flow_label:SetString(FLOW_TEXT)
	flow_label:SetColour(0.35, 0.28, 0.2, 1)
	flow_label:SetHAlign(ANCHOR_LEFT)
	local flow_text_w = math.max(80, left_w - FLOW_ICON_SIZE - FLOW_ICON_TEXT_GAP - 20)
	flow_label:SetRegionSize(flow_text_w, FLOW_TEXT_SIZE + 8)
	local flow_total_w = FLOW_ICON_SIZE + FLOW_ICON_TEXT_GAP + flow_text_w
	flow_icon:SetPosition(-flow_total_w * 0.5 + FLOW_ICON_SIZE * 0.5, 0)
	flow_label:SetPosition(
		-flow_total_w * 0.5 + FLOW_ICON_SIZE + FLOW_ICON_TEXT_GAP + flow_text_w * 0.5,
		0
	)

	----------------------------------------------------------------
	-- 上右：people_background → close/人物 → house
	----------------------------------------------------------------
	local right = top:AddChild(Widget("house_right"))
	right:SetPosition(right_cx, 0)

	local house_w = math.min(right_w * HOUSE_WIDTH_RATIO, right_w)
	local house_h = math.min(top_h * HOUSE_HEIGHT_RATIO, house_w * HOUSE_ASPECT)

	local people_bg = right:AddChild(Image(ATLAS, "people_background.tex"))
	people_bg:SetSize(house_w, house_h)
	people_bg:SetClickable(false)

	local close_size = house_w * CLOSE_SIZE_RATIO
	local mid_spacing = SLOT_MID_SPACING
	local left_spacing = SLOT_LEFT_SPACING
	local right_spacing = SLOT_RIGHT_SPACING
	local slot_xs = {
		-(left_spacing + mid_spacing),
		-mid_spacing,
		0,
		mid_spacing,
		right_spacing + mid_spacing,
	}

	self.slot_widgets = {}
	for i = 1, SLOT_COUNT do
		local y_sink = (i == 1 or i == SLOT_COUNT) and SLOT_Y_SIDE or SLOT_Y_MID
		local slot = right:AddChild(Widget("resident_slot_" .. i))
		slot:SetPosition(SLOT_X_BASE + slot_xs[i], SLOT_Y_BASE + y_sink)
		slot.close_icon = slot:AddChild(Image(ATLAS, "close.tex"))
		slot.close_icon:SetSize(close_size, close_size)
		slot.close_icon:SetClickable(false)
		slot.portrait = nil
		slot.prefab_name = nil
		self.slot_widgets[i] = slot
	end

	local house_img = right:AddChild(Image(ATLAS, "house.tex"))
	house_img:SetSize(house_w, house_h)
	house_img:SetClickable(false)

	----------------------------------------------------------------
	-- 下区：升级方框
	----------------------------------------------------------------
	local bottom = page:AddChild(Widget("house_bottom"))
	bottom:SetPosition(0, bottom_cy)

	local box_w = rect.w
	local box_h = bottom_h * UPGRADE_BOX_HEIGHT_RATIO
	local upgrade_box = bottom:AddChild(Widget("upgrade_box"))
	AddLineBox(upgrade_box, box_w, box_h)

	local btn_w = UPGRADE_BTN_W
	local btn_h = math.min(UPGRADE_BTN_H, box_h - 8)
	local inner_pad = UPGRADE_INNER_PAD
	local btn_x = box_w * 0.5 - inner_pad - btn_w * 0.5

	local info_w = box_w - inner_pad * 2 - btn_w - UPGRADE_INFO_BTN_GAP
	local info = upgrade_box:AddChild(Text(HEADERFONT, UPGRADE_INFO_SIZE))
	info:SetString(UpgradeInfoText(1))
	info:SetColour(0.35, 0.28, 0.2, 1)
	info:SetHAlign(ANCHOR_LEFT)
	info:SetRegionSize(info_w, box_h)
	info:SetPosition(-box_w * 0.5 + inner_pad + info_w * 0.5, 0)
	self.upgrade_info = info

	local upgrade_btn = upgrade_box:AddChild(ImageButton(ATLAS, SUB_BG_OFF_TEX))
	upgrade_btn:SetPosition(btn_x, 0)
	upgrade_btn.scale_on_focus = false
	upgrade_btn:SetImageNormalColour(1, 1, 1, 1)
	upgrade_btn:SetImageFocusColour(1, 1, 1, 1)
	upgrade_btn:SetTextures(
		ATLAS,
		SUB_BG_OFF_TEX,
		SUB_BG_HOVER_TEX,
		SUB_BG_OFF_TEX,
		SUB_BG_HOVER_TEX,
		SUB_BG_OFF_TEX
	)
	upgrade_btn:ForceImageSize(btn_w, btn_h)
	local upgrade_icon = upgrade_btn:AddChild(Image(ATLAS, "shengji.tex"))
	upgrade_icon:SetScale(UPGRADE_ICON_SCALE)
	upgrade_icon:SetClickable(false)
	upgrade_btn:SetOnGainFocus(function()
		upgrade_btn:ForceImageSize(btn_w * SUB_LABEL_FOCUS_SCALE, btn_h * SUB_LABEL_FOCUS_SCALE)
	end)
	upgrade_btn:SetOnLoseFocus(function()
		upgrade_btn:ForceImageSize(btn_w, btn_h)
	end)
	upgrade_btn:SetOnClick(function()
		-- 升级消耗/RPC 后续接入；目前用 debug: c_ty_house_upgrade()
	end)

	self:_RefreshHouseState(true)
end

function TyNpcHouseScreen:_SetSlotContent(slot_i, unlocked, prefab_name)
	local slot = self.slot_widgets ~= nil and self.slot_widgets[slot_i] or nil
	if slot == nil then
		return
	end
	if not unlocked then
		if slot.portrait ~= nil then
			slot.portrait:Kill()
			slot.portrait = nil
		end
		slot.prefab_name = nil
		slot.close_icon:Show()
		return
	end

	slot.close_icon:Hide()
	if prefab_name == nil or prefab_name == "" then
		if slot.portrait ~= nil then
			slot.portrait:Kill()
			slot.portrait = nil
		end
		slot.prefab_name = nil
		return
	end

	if slot.prefab_name == prefab_name and slot.portrait ~= nil then
		return
	end
	if slot.portrait ~= nil then
		slot.portrait:Kill()
		slot.portrait = nil
	end
	slot.portrait = MakeNpcPortrait(slot, prefab_name, 0, 0)
	slot.prefab_name = prefab_name
end

function TyNpcHouseScreen:_RefreshHouseState(force)
	local level, slots = ReadHouseState(self.house)
	local key = tostring(level) .. "|" .. table.concat(slots, ";")
	if not force and self._house_state_key == key then
		return
	end
	self._house_state_key = key
	self._house_level = level

	if self.upgrade_info ~= nil then
		self.upgrade_info:SetString(UpgradeInfoText(level))
	end

	for i = 1, SLOT_COUNT do
		self:_SetSlotContent(i, IsSlotUnlocked(level, i), slots[i])
	end
end


function TyNpcHouseScreen:Close()
	if self._closing then
		return
	end
	self._closing = true
	TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/craft_close")
	TheFrontEnd:PopScreen(self)
end

function TyNpcHouseScreen:OnDestroy()
	SetAutopaused(false)
	TyNpcHouseScreen._base.OnDestroy(self)
end

function TyNpcHouseScreen:OnUpdate(dt)
	if self.house == nil or not self.house:IsValid() then
		self:Close()
		return
	end
	self:_RefreshHouseState(false)
	if self.owner ~= nil and self.owner:IsValid() then
		local dist = TUNING.TY_NPC_HOUSE_INTERACT_DIST or 4
		if not self.owner:IsNear(self.house, dist + 1.5) then
			self:Close()
		end
	end
end


function TyNpcHouseScreen:OnControl(control, down)
	if TyNpcHouseScreen._base.OnControl(self, control, down) then
		return true
	end
	if not down and (control == CONTROL_CANCEL or control == CONTROL_MENU_BACK) then
		self:Close()
		return true
	end
	return false
end

return TyNpcHouseScreen
