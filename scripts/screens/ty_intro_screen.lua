--[[
	繁荣度介绍页：
	背景内侧左侧两列标签 —— 一级 | 二级 | 右侧营造网格（翻页）
]]

local Screen = require "widgets/screen"
local Widget = require "widgets/widget"
local Text = require "widgets/text"
local Image = require "widgets/image"
local ImageButton = require "widgets/imagebutton"

local ATLAS = "images/ui/ty_ui.xml"

---------------------------------------------------------------------------
-- 可调参数（按游戏内效果改这里）
---------------------------------------------------------------------------

-- 背景尺寸
local BG_W = 1200
local BG_H = 650

-- 整个介绍页相对屏幕中心的偏移
local ROOT_OFFSET_X = 0
local ROOT_OFFSET_Y = 10

-- label 原图像素，只做等比缩放
local LABEL_NATIVE_W = 173
local LABEL_NATIVE_H = 100

-- 一级标签：大小 / 图标 / 列位置（背景内侧左列）
local PRIMARY_LABEL_SCALE = 0.85
local PRIMARY_LABEL_W = LABEL_NATIVE_W * PRIMARY_LABEL_SCALE
local PRIMARY_LABEL_H = LABEL_NATIVE_H * PRIMARY_LABEL_SCALE
local PRIMARY_ICON_SCALE_X = 0.7
local PRIMARY_ICON_SCALE_Y = 0.6
local PRIMARY_GAP = 8
local PRIMARY_LEFT_PAD = 105
local PRIMARY_TOP_PAD = 70
local PRIMARY_BG_TEX = "label_background_1.tex"

-- 二级标签：大小 / 图标 / 列位置（水平相对一级；垂直用 TOP_PAD）
local SUB_LABEL_SCALE = 0.7
local SUB_LABEL_W = LABEL_NATIVE_W * SUB_LABEL_SCALE
local SUB_LABEL_H = LABEL_NATIVE_H * SUB_LABEL_SCALE
local SUB_ICON_SCALE_X = 0.58
local SUB_ICON_SCALE_Y = 0.58
local SUB_GAP = 8
local SUB_LEFT_PAD = 30        -- 一级列右缘 → 二级列左缘（跟着 PRIMARY_LEFT_PAD 移动）
local SUB_TOP_PAD = 65         -- 第一个二级标签顶边距背景顶缘
local SUB_BG_OFF_TEX = "label_background_2_off.tex"
local SUB_BG_ON_TEX = "label_background_2_on.tex"

-- 营造网格（二级列右侧，翻页）
local GRID_COLS = 4
local GRID_ROWS_PER_PAGE = 2   -- 每页显示几行
local GRID_ITEM_COUNT = 12     -- yingzao_0 .. yingzao_11
-- 单个格子尺寸（可不相等：宽 > 高即为扁长格）
local GRID_CELL_W = 180
local GRID_CELL_H = 250
local GRID_LINE_H = 8          -- 横线厚度（仅行间分隔线）
local GRID_LINE_W = 8          -- 竖线厚度
local GRID_LEFT_GAP = 20       -- 二级列右缘 → 网格左缘
local GRID_TOP_PAD = 50        -- 网格顶边距背景顶缘
local GRID_PAGE_BOTTOM_PAD = 30 -- 页码相对背景底缘上移
local GRID_PAGE_BTN_GAP = 50   -- 页码与左右翻页按钮间距
local GRID_PAGE_BTN_SCALE = 0.45
-- 格子内贴图尺寸（通常略小于格子，同样可单独调宽高）
local GRID_ICON_W = 170
local GRID_ICON_H = 170
local GRID_ICON_FOCUS_SCALE = 1.08 -- 悬停放大倍率（相对 GRID_ICON_W/H）

---------------------------------------------------------------------------

local function GetPrimaryColumnX()
	return -BG_W * 0.5 + PRIMARY_LEFT_PAD
end

local function GetSubColumnX()
	return GetPrimaryColumnX() + PRIMARY_LABEL_W * 0.5 + SUB_LEFT_PAD + SUB_LABEL_W * 0.5
end

local function GetGridLeftX()
	return GetSubColumnX() + SUB_LABEL_W * 0.5 + GRID_LEFT_GAP
end

local function GetItemsPerPage()
	return GRID_COLS * GRID_ROWS_PER_PAGE
end

local function GetTotalPages()
	return math.max(1, math.ceil(GRID_ITEM_COUNT / GetItemsPerPage()))
end

local function MakeLabelButton(parent, icon_tex, w, h, icon_scale_x, icon_scale_y, bg_tex)
	local root = parent:AddChild(Widget("label"))

	local btn = root:AddChild(ImageButton(ATLAS, bg_tex))
	btn:ForceImageSize(w, h)
	btn.scale_on_focus = false
	btn:SetImageNormalColour(1, 1, 1, 1)
	btn:SetImageFocusColour(1.08, 1.08, 1.08, 1)
	btn:SetImageSelectedColour(1, 1, 1, 1)
	btn:SetImageDisabledColour(0.7, 0.7, 0.7, 1)

	local icon = btn:AddChild(Image(ATLAS, icon_tex))
	icon:SetScale(icon_scale_x, icon_scale_y)
	icon:SetClickable(false)

	root.btn = btn
	root.icon = icon
	root.bg_on = false
	return root
end

local function SetSubLabelSelected(label, selected)
	if label == nil or label.btn == nil then
		return
	end
	local tex = selected and SUB_BG_ON_TEX or SUB_BG_OFF_TEX
	label.btn:SetTextures(ATLAS, tex, tex, tex, tex, tex)
	label.btn:ForceImageSize(SUB_LABEL_W, SUB_LABEL_H)
	label.bg_on = selected == true
end

local function BuildPageGrid(owner_screen, sub_id, page)
	local content = Widget("yingzao_page_grid")

	local items_per_page = GetItemsPerPage()
	local start_index = (page - 1) * items_per_page
	local count_on_page = math.min(items_per_page, GRID_ITEM_COUNT - start_index)
	local rows = math.max(1, math.ceil(count_on_page / GRID_COLS))

	local grid_w = GRID_COLS * GRID_CELL_W
	local grid_h = rows * GRID_CELL_H
	local inset_x = GRID_LINE_W * 0.5
	local content_w = grid_w + GRID_LINE_W
	local grid_left = inset_x
	local grid_top = 0

	-- 仅行间横线（不要顶部 / 底部外框横线）
	for r = 1, rows - 1 do
		local line = content:AddChild(Image(ATLAS, "label_horizontal.tex"))
		line:SetSize(content_w, GRID_LINE_H)
		line:SetPosition(content_w * 0.5, grid_top - r * GRID_CELL_H)
		line:SetClickable(false)
	end

	-- 竖线（含左右外框）
	for c = 0, GRID_COLS do
		local line = content:AddChild(Image(ATLAS, "label_vertical.tex"))
		line:SetSize(GRID_LINE_W, grid_h)
		line:SetPosition(grid_left + c * GRID_CELL_W, grid_top - grid_h * 0.5)
		line:SetClickable(false)
	end

	for slot = 0, count_on_page - 1 do
		local item_index = start_index + slot
		local col = slot % GRID_COLS
		local row = math.floor(slot / GRID_COLS)
		local cx = grid_left + (col + 0.5) * GRID_CELL_W
		local cy = grid_top - (row + 0.5) * GRID_CELL_H
		local tex = string.format("yingzao_%d.tex", item_index)

		local cell = content:AddChild(ImageButton(ATLAS, tex))
		cell:ForceImageSize(GRID_ICON_W, GRID_ICON_H)
		cell:SetPosition(cx, cy)
		cell.scale_on_focus = false
		cell:SetOnGainFocus(function()
			cell:ForceImageSize(GRID_ICON_W * GRID_ICON_FOCUS_SCALE, GRID_ICON_H * GRID_ICON_FOCUS_SCALE)
		end)
		cell:SetOnLoseFocus(function()
			cell:ForceImageSize(GRID_ICON_W, GRID_ICON_H)
		end)
		cell:SetOnClick(function()
			owner_screen:OpenYingzaoDetail(sub_id, item_index)
		end)
	end

	content._grid_w = grid_w
	content._grid_h = grid_h
	content._content_w = content_w
	return content
end

local TyIntroScreen = Class(Screen, function(self, owner)
	self.owner = owner
	Screen._ctor(self, "TyIntroScreen")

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

	self.content_root = self.root:AddChild(Widget("content_root"))

	self.primary_tabs = {}
	self.primary_id = nil
	self.sub_tabs = {}
	self.sub_id = nil
	self.right_panel = nil
	self.grid_root = nil
	self.grid_page = 1
	self.detail_panel = nil

	self:_BuildPrimaryTabs()
	self:SelectPrimary("constructions")

	SetAutopaused(true)
	TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/craft_open")
end)

function TyIntroScreen:_BuildPrimaryTabs()
	local data = {
		{ id = "constructions", icon = "constructions.tex" },
		{ id = "items", icon = "items.tex" },
		{ id = "residents", icon = "residents.tex" },
	}

	local x = GetPrimaryColumnX()
	local start_y = BG_H * 0.5 - PRIMARY_LABEL_H * 0.5 - PRIMARY_TOP_PAD

	self.primary_root = self.root:AddChild(Widget("primary_tabs"))
	for i, entry in ipairs(data) do
		local label = MakeLabelButton(
			self.primary_root,
			entry.icon,
			PRIMARY_LABEL_W,
			PRIMARY_LABEL_H,
			PRIMARY_ICON_SCALE_X,
			PRIMARY_ICON_SCALE_Y,
			PRIMARY_BG_TEX
		)
		label:SetPosition(x, start_y - (i - 1) * (PRIMARY_LABEL_H + PRIMARY_GAP))
		label.btn:SetOnClick(function()
			self:SelectPrimary(entry.id)
		end)
		self.primary_tabs[entry.id] = label
	end
end

function TyIntroScreen:SelectPrimary(id)
	if self.primary_id == id then
		return
	end
	self.primary_id = id
	self.content_root:KillAllChildren()
	self.sub_tabs = {}
	self.sub_id = nil
	self.right_panel = nil
	self.grid_root = nil
	self.grid_page = 1
	self.detail_panel = nil

	if id == "constructions" then
		self:_BuildConstructionsPage()
	elseif id == "items" then
		self:_BuildEmptyPage(STRINGS.TY_INTRO_TAB_ITEMS)
	else
		self:_BuildEmptyPage(STRINGS.TY_INTRO_TAB_RESIDENTS)
	end
end

function TyIntroScreen:_BuildEmptyPage(title)
	local panel = self.content_root:AddChild(Widget("empty_page"))
	panel:SetPosition(GetGridLeftX() + GRID_COLS * GRID_CELL_W * 0.5, 0)

	local label = panel:AddChild(Text(HEADERFONT, 32))
	label:SetString(title or "")
	label:SetPosition(0, BG_H * 0.28)
	label:SetColour(0.35, 0.28, 0.2, 1)

	local tip = panel:AddChild(Text(BODYTEXTFONT, 24))
	tip:SetString(STRINGS.TY_INTRO_PLACEHOLDER or "")
	tip:SetPosition(0, 0)
	tip:SetColour(0.45, 0.38, 0.3, 1)

	self.right_panel = panel
end

function TyIntroScreen:_BuildConstructionsPage()
	local page = self.content_root:AddChild(Widget("constructions_page"))
	self.page = page

	local sub_data = {
		{ id = "shengye", icon = "shengye.tex" },
		{ id = "shiji", icon = "shiji.tex" },
		{ id = "anju", icon = "anju.tex" },
		{ id = "dianjing", icon = "dianjing.tex" },
	}

	local x = GetSubColumnX()
	local start_y = BG_H * 0.5 - SUB_LABEL_H * 0.5 - SUB_TOP_PAD

	self.sub_root = page:AddChild(Widget("sub_tabs"))
	for i, entry in ipairs(sub_data) do
		local label = MakeLabelButton(
			self.sub_root,
			entry.icon,
			SUB_LABEL_W,
			SUB_LABEL_H,
			SUB_ICON_SCALE_X,
			SUB_ICON_SCALE_Y,
			SUB_BG_OFF_TEX
		)
		label:SetPosition(x, start_y - (i - 1) * (SUB_LABEL_H + SUB_GAP))
		label.btn:SetOnClick(function()
			self:SelectSub(entry.id)
		end)
		self.sub_tabs[entry.id] = label
	end

	self.right_root = page:AddChild(Widget("right_root"))
	self:SelectSub("shengye", true)
end

function TyIntroScreen:_BuildYingzaoGrid(sub_id)
	if self.right_root == nil then
		return
	end
	self.right_root:KillAllChildren()
	self.grid_root = nil
	self.detail_panel = nil
	self.grid_page = 1

	local root = self.right_root:AddChild(Widget("yingzao_grid_root"))
	local left = GetGridLeftX()
	local top = BG_H * 0.5 - GRID_TOP_PAD
	root:SetPosition(left, top)

	root.page_content = root:AddChild(Widget("page_content"))

	local page_y = -GRID_ROWS_PER_PAGE * GRID_CELL_H - GRID_PAGE_BOTTOM_PAD
	local page_cx = (GRID_COLS * GRID_CELL_W + GRID_LINE_W) * 0.5

	root.prev_btn = root:AddChild(ImageButton(
		"images/quagmire_recipebook.xml",
		"arrow2_left.tex",
		"arrow2_left_over.tex",
		"arrow_left_disabled.tex",
		"arrow2_left.tex"
	))
	root.prev_btn:SetScale(GRID_PAGE_BTN_SCALE)
	root.prev_btn:SetPosition(page_cx - GRID_PAGE_BTN_GAP, page_y)
	root.prev_btn:SetOnClick(function()
		self:SetYingzaoPage(self.grid_page - 1)
	end)

	root.next_btn = root:AddChild(ImageButton(
		"images/quagmire_recipebook.xml",
		"arrow2_right.tex",
		"arrow2_right_over.tex",
		"arrow_right_disabled.tex",
		"arrow2_right.tex"
	))
	root.next_btn:SetScale(GRID_PAGE_BTN_SCALE)
	root.next_btn:SetPosition(page_cx + GRID_PAGE_BTN_GAP, page_y)
	root.next_btn:SetOnClick(function()
		self:SetYingzaoPage(self.grid_page + 1)
	end)

	root.page_label = root:AddChild(Text(HEADERFONT, 26))
	root.page_label:SetPosition(page_cx, page_y)
	root.page_label:SetColour(0.35, 0.28, 0.2, 1)

	self.grid_root = root
	self.right_panel = root
	self:_RefreshYingzaoPage()
end

function TyIntroScreen:_RefreshYingzaoPage()
	if self.grid_root == nil or self.sub_id == nil then
		return
	end

	local total = GetTotalPages()
	self.grid_page = math.max(1, math.min(total, self.grid_page))

	self.grid_root.page_content:KillAllChildren()
	local page_grid = BuildPageGrid(self, self.sub_id, self.grid_page)
	self.grid_root.page_content:AddChild(page_grid)

	self.grid_root.page_label:SetString(string.format("%d/%d", self.grid_page, total))

	if self.grid_page <= 1 then
		self.grid_root.prev_btn:Disable()
	else
		self.grid_root.prev_btn:Enable()
	end
	if self.grid_page >= total then
		self.grid_root.next_btn:Disable()
	else
		self.grid_root.next_btn:Enable()
	end
end

function TyIntroScreen:SetYingzaoPage(page)
	local total = GetTotalPages()
	page = math.max(1, math.min(total, page))
	if page == self.grid_page then
		return
	end
	self.grid_page = page
	self:_RefreshYingzaoPage()
end

function TyIntroScreen:SelectSub(id, force)
	if not force and self.sub_id == id then
		return
	end
	self.sub_id = id

	for sid, label in pairs(self.sub_tabs) do
		SetSubLabelSelected(label, sid == id)
	end

	self:_BuildYingzaoGrid(id)
end

function TyIntroScreen:OpenYingzaoDetail(sub_id, index)
	if self.right_root == nil then
		return
	end

	if self.grid_root ~= nil then
		self.grid_root:Hide()
	end
	if self.detail_panel ~= nil then
		self.detail_panel:Kill()
		self.detail_panel = nil
	end

	local panel = self.right_root:AddChild(Widget("yingzao_detail"))
	local left = GetGridLeftX()
	local cx = left + GRID_COLS * GRID_CELL_W * 0.5
	panel:SetPosition(cx, 0)

	local titles = {
		shengye = STRINGS.TY_INTRO_SUB_SHENGYE,
		shiji = STRINGS.TY_INTRO_SUB_SHIJI,
		anju = STRINGS.TY_INTRO_SUB_ANJU,
		dianjing = STRINGS.TY_INTRO_SUB_DIANJING,
	}

	local title = panel:AddChild(Text(HEADERFONT, 30))
	title:SetString(string.format("%s · yingzao_%d", titles[sub_id] or "", index))
	title:SetPosition(0, BG_H * 0.28)
	title:SetColour(0.35, 0.28, 0.2, 1)

	local anim_placeholder = panel:AddChild(Image("images/global.xml", "square.tex"))
	anim_placeholder:SetSize(220, 180)
	anim_placeholder:SetTint(0.55, 0.48, 0.38, 0.55)
	anim_placeholder:SetPosition(0, 60)
	anim_placeholder:SetClickable(false)

	local anim_tip = panel:AddChild(Text(BODYTEXTFONT, 20))
	anim_tip:SetString(STRINGS.TY_INTRO_ANIM_PLACEHOLDER or "[动画占位]")
	anim_tip:SetPosition(0, 60)
	anim_tip:SetColour(0.3, 0.25, 0.2, 1)

	local body = panel:AddChild(Text(BODYTEXTFONT, 22))
	body:SetString(STRINGS.TY_INTRO_PLACEHOLDER or "")
	body:SetPosition(0, -80)
	body:SetColour(0.45, 0.38, 0.3, 1)

	local back = panel:AddChild(ImageButton("images/global_redux.xml", "close.tex"))
	back:SetScale(0.6)
	back:SetPosition(GRID_COLS * GRID_CELL_W * 0.45, BG_H * 0.28)
	back:SetOnClick(function()
		self:CloseYingzaoDetail()
	end)

	self.detail_panel = panel
	self.right_panel = panel
end

function TyIntroScreen:CloseYingzaoDetail()
	if self.detail_panel ~= nil then
		self.detail_panel:Kill()
		self.detail_panel = nil
	end
	if self.grid_root ~= nil then
		self.grid_root:Show()
		self.right_panel = self.grid_root
	elseif self.sub_id ~= nil then
		self:_BuildYingzaoGrid(self.sub_id)
	end
end

function TyIntroScreen:Close()
	if self._closing then
		return
	end
	self._closing = true
	TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/craft_close")
	TheFrontEnd:PopScreen(self)
end

function TyIntroScreen:OnDestroy()
	SetAutopaused(false)
	TyIntroScreen._base.OnDestroy(self)
end

function TyIntroScreen:OnControl(control, down)
	if TyIntroScreen._base.OnControl(self, control, down) then
		return true
	end
	if not down and (control == CONTROL_CANCEL or control == CONTROL_MENU_BACK) then
		if self.detail_panel ~= nil then
			self:CloseYingzaoDetail()
		else
			self:Close()
		end
		return true
	end
	return false
end

return TyIntroScreen
