--[[
	繁荣度介绍页：
	背景内侧左侧一级标签 —— 营造（二级+网格）/ 百物 / 居民（立绘+隐形网格）
]]

local Screen = require "widgets/screen"
local Widget = require "widgets/widget"
local Text = require "widgets/text"
local Image = require "widgets/image"
local ImageButton = require "widgets/imagebutton"
local IntroConfig = require "ty_intro_config"

local ATLAS = IntroConfig.atlas or "images/ui/ty_ui.xml"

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
local SUB_BG_HOVER_TEX = "label_background_2_hover.tex"
local SUB_BG_ON_TEX = "label_background_2_on.tex"
local SUB_LABEL_FOCUS_SCALE = 1.06 -- hover / 选中轻微放大

-- 营造网格（二级列右侧，翻页）
local GRID_COLS = 4
local GRID_ROWS_PER_PAGE = 2   -- 每页显示几行
-- 单个格子尺寸（可不相等：宽 > 高即为扁长格）
local GRID_CELL_W = 180
local GRID_CELL_H = 250
-- 线粗：贴图原生厚度 × 比例；仅拉长长度
local GRID_LINE_THICKNESS_SCALE = 0.8 -- ★ label_horizontal / label_vertical 粗细（1=原图）
local GRID_LINE_H = nil        -- 横线厚度覆盖（nil=原高×SCALE）
local GRID_LINE_W = nil        -- 竖线厚度覆盖（nil=原宽×SCALE）
local GRID_LEFT_GAP = 20       -- 二级列右缘 → 网格左缘
local GRID_TOP_PAD = 50        -- 网格顶边距背景顶缘
local GRID_PAGE_BOTTOM_PAD = 30 -- 页码相对背景底缘上移
local GRID_PAGE_BTN_GAP = 50   -- 页码与左右翻页按钮间距
local GRID_PAGE_BTN_SCALE = 0.45
-- 格子内贴图尺寸（通常略小于格子，同样可单独调宽高）
local GRID_ICON_W = 170
local GRID_ICON_H = 170
local GRID_ICON_FOCUS_SCALE = 1.08 -- 悬停放大倍率（相对 GRID_ICON_W/H）

-- 百物网格（一级「百物」右侧，4x5，无顶底横线，可翻页）
local ITEMS_GRID_COLS = 4
local ITEMS_GRID_ROWS_PER_PAGE = 5
local ITEMS_GRID_CELL_W = 160
local ITEMS_GRID_CELL_H = 100
local ITEMS_GRID_TOP_PAD = GRID_TOP_PAD
local ITEMS_GRID_PAGE_BOTTOM_PAD = GRID_PAGE_BOTTOM_PAD
local ITEMS_GRID_PAGE_BTN_GAP = GRID_PAGE_BTN_GAP
local ITEMS_GRID_PAGE_BTN_SCALE = GRID_PAGE_BTN_SCALE
local ITEMS_GRID_ICON_W = 90
local ITEMS_GRID_ICON_H = 90
local ITEMS_GRID_ICON_FOCUS_SCALE = 1.08

-- 左下角统计（一级标签列下方）
local STATS_BOTTOM_PAD = 45
local STATS_ROW_H = 36
local STATS_ROW_GAP = 6
local STATS_ICON_SIZE = 32
local STATS_TEXT_SIZE = 24
local STATS_ICON_TEXT_GAP = 10
local STATS_RESIDENT_MAX = 99 -- 居民上限占位，后续接真实上限
local STATS_COIN_PLACEHOLDER = 0 -- 取不到背包金币时的占位

-- 居民页（一级「居民」右侧整块：左立绘 2 : 右网格 3）
-- ┌ 内容区外边距 ─────────────────────────────────────────────
local RESIDENTS_LEFT_GAP = 30      -- 一级标签列右缘 → 居民内容区左缘
local RESIDENTS_RIGHT_PAD = 80     -- 居民内容区右缘 → 背景右内缘
local RESIDENTS_TOP_PAD = 40       -- 居民内容区顶缘 → 背景顶内缘
local RESIDENTS_BOTTOM_PAD = 30    -- 居民内容区底缘 → 背景底内缘
-- ┌ 左右分区 ─────────────────────────────────────────────────
local RESIDENTS_COL_GAP = 20       -- 左立绘区 ↔ 右网格区
local RESIDENTS_LEFT_RATIO = 3 / 7 -- 左:右 = 3:4
-- ┌ 左侧立绘 ─────────────────────────────────────────────────
local RESIDENTS_LIHUI_WIDTH_RATIO = 1
local RESIDENTS_LIHUI_HEIGHT_RATIO = 0.8
-- ┌ 右侧隐形网格（2 行 × 3 列，可翻页）──────────────────────
local RESIDENTS_GRID_COLS = 3
local RESIDENTS_GRID_ROWS = 2
local RESIDENTS_GRID_CELL_W = 170
local RESIDENTS_GRID_CELL_H = 210
local RESIDENTS_GRID_FRAME_TEX = "painting.tex" -- 格子画框
local RESIDENTS_GRID_FRAME_W = 150
local RESIDENTS_GRID_FRAME_H = 190
local RESIDENTS_GRID_PORTRAIT_W = 130
local RESIDENTS_GRID_PORTRAIT_H = 170
local RESIDENTS_GRID_ICON_FOCUS_SCALE = 1.06
local RESIDENTS_GRID_PAGE_BOTTOM_PAD = 24
local RESIDENTS_GRID_PAGE_BTN_GAP = 50
local RESIDENTS_GRID_PAGE_BTN_SCALE = 0.45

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

-- 居民页内容区（一级标签右侧整块）
local function GetResidentsContentRect()
	local left = GetPrimaryColumnX() + PRIMARY_LABEL_W * 0.5 + RESIDENTS_LEFT_GAP
	local right = BG_W * 0.5 - RESIDENTS_RIGHT_PAD
	local top = BG_H * 0.5 - RESIDENTS_TOP_PAD
	local bottom = -BG_H * 0.5 + RESIDENTS_BOTTOM_PAD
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

-- 线贴图原生厚度（从实例 GetSize 缓存）；不强制放大
local _line_native_w, _line_native_h

local function SizeHorizontalLine(line, length)
	local nh = GRID_LINE_H
	if nh == nil then
		if _line_native_h == nil then
			local _, h = line:GetSize()
			_line_native_h = (type(h) == "number" and h > 0) and h or 4
		end
		nh = _line_native_h * (GRID_LINE_THICKNESS_SCALE or 1)
	end
	line:SetSize(length, nh)
end

local function SizeVerticalLine(line, length)
	local nw = GRID_LINE_W
	if nw == nil then
		if _line_native_w == nil then
			local w = line:GetSize()
			_line_native_w = (type(w) == "number" and w > 0) and w or 4
		end
		nw = _line_native_w * (GRID_LINE_THICKNESS_SCALE or 1)
	end
	line:SetSize(nw, length)
end

local function GetLineNativeWidth()
	if GRID_LINE_W ~= nil then
		return GRID_LINE_W
	end
	if _line_native_w == nil then
		-- 首次布局前尚未缓存时用保守占位；真正画线时会刷新
		return 4 * (GRID_LINE_THICKNESS_SCALE or 1)
	end
	return _line_native_w * (GRID_LINE_THICKNESS_SCALE or 1)
end

-- 横竖线方框（含顶底外框）；返回以中心为原点的 widget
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

	box._w = w
	box._h = h
	return box
end

local function GetConstructionSubs()
	return IntroConfig.constructions or {}
end

local function GetSubCategory(sub_id)
	for _, entry in ipairs(GetConstructionSubs()) do
		if entry.id == sub_id then
			return entry
		end
	end
	return nil
end

local function GetSubItems(sub_id)
	local category = GetSubCategory(sub_id)
	return (category and category.items) or {}
end

local function GetGoodsItems()
	return IntroConfig.items or {}
end

local function GetResidents()
	return IntroConfig.residents or {}
end

local function GetResidentPaintingTex(entry)
	if entry == nil then
		return nil
	end
	if entry.painting ~= nil then
		return entry.painting
	end
	if entry.id ~= nil then
		return "painting_" .. entry.id .. ".tex"
	end
	return nil
end

local function GetResidentLihuiTex(entry)
	if entry == nil then
		return nil
	end
	if entry.lihui ~= nil then
		return entry.lihui
	end
	if entry.id ~= nil then
		return "lihui_" .. entry.id .. ".tex"
	end
	return nil
end

local function GetResidentsPerPage()
	return RESIDENTS_GRID_COLS * RESIDENTS_GRID_ROWS
end

local function GetWorldProsperity()
	if TheWorld ~= nil
		and TheWorld.ismastersim
		and TheWorld.components.ty_prosperity ~= nil then
		return TheWorld.components.ty_prosperity:Get()
	end
	if TheWorld == nil then
		return 0
	end
	local netvar = TheWorld.net ~= nil and TheWorld.net._ty_prosperity or TheWorld._ty_prosperity
	if netvar ~= nil then
		return netvar:value() or 0
	end
	return 0
end

local function GetResidentCount()
	local count = 0
	if Ents ~= nil then
		for _, ent in pairs(Ents) do
			if ent ~= nil and ent:IsValid() and ent:HasTag("ty_npc") then
				count = count + 1
			end
		end
	end
	return count
end

local function GetPlayerCoinValue(owner)
	if owner == nil or owner.replica == nil or owner.replica.inventory == nil then
		return nil
	end
	local inv = owner.replica.inventory
	local ok, count = inv:Has("ty_coin", 1, true)
	if ok == nil and count == nil then
		return nil
	end
	return count or 0
end

local function GetItemsPerPage()
	return GRID_COLS * GRID_ROWS_PER_PAGE
end

local function GetGoodsItemsPerPage()
	return ITEMS_GRID_COLS * ITEMS_GRID_ROWS_PER_PAGE
end

local function GetTotalPages(item_count, per_page)
	per_page = per_page or GetItemsPerPage()
	return math.max(1, math.ceil((item_count or 0) / per_page))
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

local function ApplySubLabelVisual(label)
	if label == nil or label.btn == nil then
		return
	end
	local enlarged = label.bg_on or label._hovered
	local scale = enlarged and SUB_LABEL_FOCUS_SCALE or 1
	label.btn:ForceImageSize(SUB_LABEL_W * scale, SUB_LABEL_H * scale)
end

local function SetSubLabelSelected(label, selected)
	if label == nil or label.btn == nil then
		return
	end
	label.bg_on = selected == true
	if label.bg_on then
		label.btn:SetTextures(ATLAS, SUB_BG_ON_TEX, SUB_BG_ON_TEX, SUB_BG_ON_TEX, SUB_BG_ON_TEX, SUB_BG_ON_TEX)
	else
		label.btn:SetTextures(
			ATLAS,
			SUB_BG_OFF_TEX,
			SUB_BG_HOVER_TEX,
			SUB_BG_OFF_TEX,
			SUB_BG_HOVER_TEX,
			SUB_BG_OFF_TEX
		)
	end
	ApplySubLabelVisual(label)
end

local function BuildPageGrid(owner_screen, sub_id, page)
	local content = Widget("yingzao_page_grid")
	local items = GetSubItems(sub_id)
	local item_count = #items

	local items_per_page = GetItemsPerPage()
	local start_index = (page - 1) * items_per_page
	local count_on_page = math.min(items_per_page, math.max(0, item_count - start_index))
	-- 内容实际行数（决定要不要画行间横线）
	local content_rows = math.max(1, math.ceil(math.max(count_on_page, 1) / GRID_COLS))
	-- 竖线始终按整页行数拉满，避免 ≤5 条时只剩半截
	local line_rows = GRID_ROWS_PER_PAGE

	local grid_w = GRID_COLS * GRID_CELL_W
	local grid_h = line_rows * GRID_CELL_H
	local grid_top = 0

	-- 先画一条竖线以缓存原生宽度，再算 inset
	local first_v = content:AddChild(Image(ATLAS, "label_vertical.tex"))
	SizeVerticalLine(first_v, grid_h)
	local line_w = GetLineNativeWidth()
	local inset_x = line_w * 0.5
	local content_w = grid_w + line_w
	local grid_left = inset_x
	first_v:SetPosition(grid_left, grid_top - grid_h * 0.5)
	first_v:SetClickable(false)

	-- 仅行间横线：有第二行内容才加；顶/底外框横线不加
	for r = 1, content_rows - 1 do
		local line = content:AddChild(Image(ATLAS, "label_horizontal.tex"))
		SizeHorizontalLine(line, content_w)
		line:SetPosition(content_w * 0.5, grid_top - r * GRID_CELL_H)
		line:SetClickable(false)
	end

	-- 其余竖线（c=1..COLS）；c=0 已是 first_v
	for c = 1, GRID_COLS do
		local line = content:AddChild(Image(ATLAS, "label_vertical.tex"))
		SizeVerticalLine(line, grid_h)
		line:SetPosition(grid_left + c * GRID_CELL_W, grid_top - grid_h * 0.5)
		line:SetClickable(false)
	end

	for slot = 0, count_on_page - 1 do
		local item_index = start_index + slot + 1 -- lua 1-based
		local item = items[item_index]
		if item ~= nil and item.tex ~= nil then
			local col = slot % GRID_COLS
			local row = math.floor(slot / GRID_COLS)
			local cx = grid_left + (col + 0.5) * GRID_CELL_W
			local cy = grid_top - (row + 0.5) * GRID_CELL_H

			local cell = content:AddChild(ImageButton(ATLAS, item.tex))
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
	end

	content._grid_w = grid_w
	content._grid_h = grid_h
	content._content_w = content_w
	return content
end

-- 百物：固定画满 4x5 框线（无顶底横线）；有配置条目时再填格子
local function BuildGoodsPageGrid(owner_screen, page)
	local content = Widget("goods_page_grid")
	local items = GetGoodsItems()
	local item_count = #items
	local items_per_page = GetGoodsItemsPerPage()
	local start_index = (page - 1) * items_per_page
	local rows = ITEMS_GRID_ROWS_PER_PAGE
	local cols = ITEMS_GRID_COLS

	local grid_w = cols * ITEMS_GRID_CELL_W
	local grid_h = rows * ITEMS_GRID_CELL_H
	local grid_top = 0

	local first_v = content:AddChild(Image(ATLAS, "label_vertical.tex"))
	SizeVerticalLine(first_v, grid_h)
	local line_w = GetLineNativeWidth()
	local inset_x = line_w * 0.5
	local content_w = grid_w + line_w
	local grid_left = inset_x
	first_v:SetPosition(grid_left, grid_top - grid_h * 0.5)
	first_v:SetClickable(false)

	for r = 1, rows - 1 do
		local line = content:AddChild(Image(ATLAS, "label_horizontal.tex"))
		SizeHorizontalLine(line, content_w)
		line:SetPosition(content_w * 0.5, grid_top - r * ITEMS_GRID_CELL_H)
		line:SetClickable(false)
	end

	for c = 1, cols do
		local line = content:AddChild(Image(ATLAS, "label_vertical.tex"))
		SizeVerticalLine(line, grid_h)
		line:SetPosition(grid_left + c * ITEMS_GRID_CELL_W, grid_top - grid_h * 0.5)
		line:SetClickable(false)
	end

	local count_on_page = math.min(items_per_page, math.max(0, item_count - start_index))
	for slot = 0, count_on_page - 1 do
		local item_index = start_index + slot + 1
		local item = items[item_index]
		if item ~= nil and item.tex ~= nil then
			local col = slot % cols
			local row = math.floor(slot / cols)
			local cx = grid_left + (col + 0.5) * ITEMS_GRID_CELL_W
			local cy = grid_top - (row + 0.5) * ITEMS_GRID_CELL_H

			local cell = content:AddChild(ImageButton(ATLAS, item.tex))
			cell:ForceImageSize(ITEMS_GRID_ICON_W, ITEMS_GRID_ICON_H)
			cell:SetPosition(cx, cy)
			cell.scale_on_focus = false
			cell:SetOnGainFocus(function()
				cell:ForceImageSize(
					ITEMS_GRID_ICON_W * ITEMS_GRID_ICON_FOCUS_SCALE,
					ITEMS_GRID_ICON_H * ITEMS_GRID_ICON_FOCUS_SCALE
				)
			end)
			cell:SetOnLoseFocus(function()
				cell:ForceImageSize(ITEMS_GRID_ICON_W, ITEMS_GRID_ICON_H)
			end)
			cell:SetOnClick(function()
				-- 详情页后续再接
			end)
		end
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
	self.stats_root = nil

	self:_BuildPrimaryTabs()
	self:_BuildStatsPanel()
	self:SelectPrimary("mainquest")

	SetAutopaused(true)
	TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/craft_open")
end)

function TyIntroScreen:_BuildPrimaryTabs()
	local data = {
		{ id = "mainquest", icon = "bloom.tex" }, -- 暂用繁荣图标占位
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

function TyIntroScreen:_MakeStatRow(parent, icon_tex, y)
	local row = parent:AddChild(Widget("stat_row"))
	row:SetPosition(0, y)

	local icon = row:AddChild(Image(ATLAS, icon_tex))
	icon:SetSize(STATS_ICON_SIZE, STATS_ICON_SIZE)
	icon:SetPosition(0, 0)
	icon:SetClickable(false)

	local text_w = 160
	local value = row:AddChild(Text(HEADERFONT, STATS_TEXT_SIZE))
	value:SetHAlign(ANCHOR_LEFT)
	value:SetVAlign(ANCHOR_MIDDLE)
	value:SetColour(0.35, 0.28, 0.2, 1)
	value:SetRegionSize(text_w, STATS_ROW_H)
	value:EnableWordWrap(false)
	-- 位置取文字区域中心，使左缘落在图标右侧
	value:SetPosition(STATS_ICON_SIZE * 0.5 + STATS_ICON_TEXT_GAP + text_w * 0.5, 0)
	value:SetString("")

	row.icon = icon
	row.value = value
	return row
end

function TyIntroScreen:_BuildStatsPanel()
	-- 挂在 root 上，切换一级标签时不被 content_root 清掉
	local root = self.root:AddChild(Widget("stats_panel"))
	local x = GetPrimaryColumnX() - PRIMARY_LABEL_W * 0.25
	local row_span = STATS_ROW_H + STATS_ROW_GAP
	local block_h = STATS_ROW_H * 3 + STATS_ROW_GAP * 2
	local y = -BG_H * 0.5 + STATS_BOTTOM_PAD + block_h * 0.5
	root:SetPosition(x, y)

	local top_y = block_h * 0.5 - STATS_ROW_H * 0.5
	self.stat_bloom = self:_MakeStatRow(root, "bloom.tex", top_y)
	self.stat_people = self:_MakeStatRow(root, "people.tex", top_y - row_span)
	self.stat_coin = self:_MakeStatRow(root, "coin.tex", top_y - row_span * 2)

	self.stats_root = root
	self:RefreshStats()
end

function TyIntroScreen:RefreshStats()
	local prosperity = math.floor(tonumber(GetWorldProsperity()) or 0)
	if self.stat_bloom ~= nil and self.stat_bloom.value ~= nil then
		self.stat_bloom.value:SetString(tostring(prosperity))
	end

	local residents = math.floor(tonumber(GetResidentCount()) or 0)
	if self.stat_people ~= nil and self.stat_people.value ~= nil then
		self.stat_people.value:SetString(string.format("%d/%d", residents, STATS_RESIDENT_MAX))
	end

	local coins = GetPlayerCoinValue(self.owner)
	if coins == nil then
		coins = STATS_COIN_PLACEHOLDER
	end
	coins = math.floor(tonumber(coins) or 0)
	if self.stat_coin ~= nil and self.stat_coin.value ~= nil then
		self.stat_coin.value:SetString(tostring(coins))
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
	self.residents_page = nil
	self.selected_resident_index = nil

	if id == "mainquest" then
		self:_BuildMainQuestPage()
	elseif id == "constructions" then
		self:_BuildConstructionsPage()
	elseif id == "items" then
		self:_BuildItemsPage()
	elseif id == "residents" then
		self:_BuildResidentsPage()
	end
end

local function GetMainQuestFlags()
	local till_done, plant_done, reward_claimed = false, false, false
	if TheWorld ~= nil
		and TheWorld.ismastersim
		and TheWorld.components.ty_mainquest ~= nil then
		local q = TheWorld.components.ty_mainquest
		till_done = q.till_done == true
		plant_done = q.plant_done == true
		reward_claimed = q.reward_claimed == true
	else
		local netinst = TheWorld ~= nil and TheWorld.net or nil
		if netinst ~= nil then
			if netinst._ty_mq_till ~= nil then
				till_done = netinst._ty_mq_till:value() == true
			end
			if netinst._ty_mq_plant ~= nil then
				plant_done = netinst._ty_mq_plant:value() == true
			end
			if netinst._ty_mq_reward ~= nil then
				reward_claimed = netinst._ty_mq_reward:value() == true
			end
		end
	end
	return till_done, plant_done, reward_claimed
end

function TyIntroScreen:_BuildMainQuestPage()
	local page = self.content_root:AddChild(Widget("mainquest_page"))
	local left = GetPrimaryColumnX() + PRIMARY_LABEL_W * 0.5 + 40
	local cx = left + 280
	page:SetPosition(cx, 40)
	self.right_panel = page

	local title = page:AddChild(Text(HEADERFONT, 32))
	title:SetString(STRINGS.TY_MAINQUEST_TITLE or "Main Quest")
	title:SetColour(0.35, 0.28, 0.2, 1)
	title:SetPosition(0, 180)
	title:SetRegionSize(520, 40)

	local desc = page:AddChild(Text(BODYTEXTFONT, 22))
	desc:SetString(STRINGS.TY_MAINQUEST_DESC or "")
	desc:SetColour(0.4, 0.35, 0.28, 1)
	desc:SetHAlign(ANCHOR_LEFT)
	desc:EnableWordWrap(true)
	desc:SetRegionSize(520, 100)
	desc:SetPosition(0, 110)

	local till_done, plant_done, reward_claimed = GetMainQuestFlags()

	local function NodeLine(y, label, done)
		local line = page:AddChild(Text(HEADERFONT, 26))
		local mark = done and "[x] " or "[ ] "
		line:SetString(mark .. label)
		if done then
			line:SetColour(0.25, 0.45, 0.25, 1)
		else
			line:SetColour(0.35, 0.28, 0.2, 1)
		end
		line:SetHAlign(ANCHOR_LEFT)
		line:SetRegionSize(520, 36)
		line:SetPosition(0, y)
		return line
	end

	NodeLine(20, STRINGS.TY_MAINQUEST_NODE_TILL or "Till", till_done or reward_claimed)
	NodeLine(-20, STRINGS.TY_MAINQUEST_NODE_PLANT or "Plant", plant_done or reward_claimed)

	if reward_claimed then
		local done = page:AddChild(Text(HEADERFONT, 24))
		done:SetString(STRINGS.TY_MAINQUEST_NODE_DONE or "Done")
		done:SetColour(0.25, 0.45, 0.25, 1)
		done:SetPosition(0, -80)
	end
end

function TyIntroScreen:_BuildResidentsPage()
	local rect = GetResidentsContentRect()
	local page = self.content_root:AddChild(Widget("residents_page"))
	page:SetPosition(rect.cx, rect.cy)
	self.right_panel = page
	self.residents_page = page
	self.grid_page = 1
	self.selected_resident_index = 1

	local col_gap = RESIDENTS_COL_GAP
	local left_w = (rect.w - col_gap) * RESIDENTS_LEFT_RATIO
	local right_w = rect.w - col_gap - left_w
	local left_cx = -rect.w * 0.5 + left_w * 0.5
	local right_cx = rect.w * 0.5 - right_w * 0.5

	----------------------------------------------------------------
	-- 左：self_background + 立绘
	----------------------------------------------------------------
	local left = page:AddChild(Widget("residents_left"))
	left:SetPosition(left_cx, 0)

	local self_bg = left:AddChild(Image(ATLAS, "self_background.tex"))
	self_bg:SetSize(left_w, rect.h)
	self_bg:SetClickable(false)

	local lihui_w = left_w * RESIDENTS_LIHUI_WIDTH_RATIO
	local lihui_h = rect.h * RESIDENTS_LIHUI_HEIGHT_RATIO
	local lihui = left:AddChild(Image(ATLAS, "lihui_libai.tex"))
	lihui:SetSize(lihui_w, lihui_h)
	lihui:SetClickable(false)
	lihui:Hide()

	page.left = left
	page.self_bg = self_bg
	page.lihui = lihui
	page.lihui_w = lihui_w
	page.lihui_h = lihui_h

	----------------------------------------------------------------
	-- 右：隐形 2x3 网格 + 翻页
	----------------------------------------------------------------
	local right = page:AddChild(Widget("residents_right"))
	right:SetPosition(right_cx, 0)

	local grid_w = RESIDENTS_GRID_COLS * RESIDENTS_GRID_CELL_W
	local grid_h = RESIDENTS_GRID_ROWS * RESIDENTS_GRID_CELL_H
	local grid_top = rect.h * 0.5
	-- 网格整体水平居中于右区
	local grid_origin_x = -grid_w * 0.5
	local grid_origin_y = grid_top

	local grid_root = right:AddChild(Widget("residents_grid_root"))
	grid_root:SetPosition(0, 0)
	grid_root.page_content = grid_root:AddChild(Widget("page_content"))
	grid_root.page_content:SetPosition(grid_origin_x, grid_origin_y)

	local page_y = grid_top - grid_h - RESIDENTS_GRID_PAGE_BOTTOM_PAD
	local page_cx = 0

	grid_root.prev_btn = grid_root:AddChild(ImageButton(
		"images/quagmire_recipebook.xml",
		"arrow2_left.tex",
		"arrow2_left_over.tex",
		"arrow_left_disabled.tex",
		"arrow2_left.tex"
	))
	grid_root.prev_btn:SetScale(RESIDENTS_GRID_PAGE_BTN_SCALE)
	grid_root.prev_btn:SetPosition(page_cx - RESIDENTS_GRID_PAGE_BTN_GAP, page_y)
	grid_root.prev_btn:SetOnClick(function()
		self:SetResidentsPage(self.grid_page - 1)
	end)

	grid_root.next_btn = grid_root:AddChild(ImageButton(
		"images/quagmire_recipebook.xml",
		"arrow2_right.tex",
		"arrow2_right_over.tex",
		"arrow_right_disabled.tex",
		"arrow2_right.tex"
	))
	grid_root.next_btn:SetScale(RESIDENTS_GRID_PAGE_BTN_SCALE)
	grid_root.next_btn:SetPosition(page_cx + RESIDENTS_GRID_PAGE_BTN_GAP, page_y)
	grid_root.next_btn:SetOnClick(function()
		self:SetResidentsPage(self.grid_page + 1)
	end)

	grid_root.page_label = grid_root:AddChild(Text(HEADERFONT, 26))
	grid_root.page_label:SetPosition(page_cx, page_y)
	grid_root.page_label:SetColour(0.35, 0.28, 0.2, 1)

	page.right = right
	page.grid_root = grid_root
	page.right_w = right_w
	self.grid_root = grid_root

	local residents = GetResidents()
	if #residents > 0 then
		self.selected_resident_index = 1
		self:_SetSelectedResident(1)
	end
	self:_RefreshResidentsPage()
end

function TyIntroScreen:_SetSelectedResident(index)
	local residents = GetResidents()
	local entry = residents[index]
	if entry == nil or self.residents_page == nil or self.residents_page.lihui == nil then
		return
	end

	self.selected_resident_index = index
	local lihui_tex = GetResidentLihuiTex(entry)
	if lihui_tex == nil then
		self.residents_page.lihui:Hide()
		return
	end

	self.residents_page.lihui:SetTexture(ATLAS, lihui_tex)
	self.residents_page.lihui:SetSize(self.residents_page.lihui_w, self.residents_page.lihui_h)
	self.residents_page.lihui:Show()
end

function TyIntroScreen:_BuildResidentsPageGrid(page)
	local content = Widget("residents_page_grid")
	local residents = GetResidents()
	local item_count = #residents
	local per_page = GetResidentsPerPage()
	local start_index = (page - 1) * per_page
	local count_on_page = math.min(per_page, math.max(0, item_count - start_index))
	local cols = RESIDENTS_GRID_COLS

	for slot = 0, count_on_page - 1 do
		local item_index = start_index + slot + 1
		local entry = residents[item_index]
		local portrait_tex = GetResidentPaintingTex(entry)
		if entry ~= nil and portrait_tex ~= nil then
			local col = slot % cols
			local row = math.floor(slot / cols)
			local cx = (col + 0.5) * RESIDENTS_GRID_CELL_W
			local cy = -((row + 0.5) * RESIDENTS_GRID_CELL_H)

			-- 画框 painting + 人物 painting_<id>
			local cell = content:AddChild(ImageButton(ATLAS, RESIDENTS_GRID_FRAME_TEX))
			cell:ForceImageSize(RESIDENTS_GRID_FRAME_W, RESIDENTS_GRID_FRAME_H)
			cell:SetPosition(cx, cy)
			cell.scale_on_focus = false

			local portrait = cell:AddChild(Image(ATLAS, portrait_tex))
			portrait:SetSize(RESIDENTS_GRID_PORTRAIT_W, RESIDENTS_GRID_PORTRAIT_H)
			portrait:SetClickable(false)

			local function ResizeCell(scale)
				scale = scale or 1
				cell:ForceImageSize(RESIDENTS_GRID_FRAME_W * scale, RESIDENTS_GRID_FRAME_H * scale)
				portrait:SetSize(RESIDENTS_GRID_PORTRAIT_W * scale, RESIDENTS_GRID_PORTRAIT_H * scale)
			end

			cell:SetOnGainFocus(function()
				ResizeCell(RESIDENTS_GRID_ICON_FOCUS_SCALE)
			end)
			cell:SetOnLoseFocus(function()
				ResizeCell(1)
			end)
			cell:SetOnClick(function()
				self:_SetSelectedResident(item_index)
			end)
		end
	end

	return content
end

function TyIntroScreen:_RefreshResidentsPage()
	if self.grid_root == nil or self.grid_root.page_content == nil then
		return
	end

	local total = GetTotalPages(#GetResidents(), GetResidentsPerPage())
	self.grid_page = math.max(1, math.min(total, self.grid_page))

	self.grid_root.page_content:KillAllChildren()
	self.grid_root.page_content:AddChild(self:_BuildResidentsPageGrid(self.grid_page))

	if self.grid_root.page_label ~= nil then
		self.grid_root.page_label:SetString(string.format("%d/%d", self.grid_page, total))
	end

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

function TyIntroScreen:SetResidentsPage(page)
	local total = GetTotalPages(#GetResidents(), GetResidentsPerPage())
	page = math.max(1, math.min(total, page))
	if page == self.grid_page then
		return
	end
	self.grid_page = page
	self:_RefreshResidentsPage()
end

function TyIntroScreen:_BuildItemsPage()
	local page = self.content_root:AddChild(Widget("items_page"))
	self.page = page
	self.right_root = page:AddChild(Widget("right_root"))
	self.grid_page = 1
	self:_BuildGoodsGrid()
end

function TyIntroScreen:_BuildGoodsGrid()
	if self.right_root == nil then
		return
	end
	self.right_root:KillAllChildren()
	self.grid_root = nil
	self.detail_panel = nil

	local root = self.right_root:AddChild(Widget("goods_grid_root"))
	local left = GetGridLeftX()
	local top = BG_H * 0.5 - ITEMS_GRID_TOP_PAD
	root:SetPosition(left, top)

	root.page_content = root:AddChild(Widget("page_content"))

	local page_y = -ITEMS_GRID_ROWS_PER_PAGE * ITEMS_GRID_CELL_H - ITEMS_GRID_PAGE_BOTTOM_PAD
	local page_cx = (ITEMS_GRID_COLS * ITEMS_GRID_CELL_W + GetLineNativeWidth()) * 0.5

	root.prev_btn = root:AddChild(ImageButton(
		"images/quagmire_recipebook.xml",
		"arrow2_left.tex",
		"arrow2_left_over.tex",
		"arrow_left_disabled.tex",
		"arrow2_left.tex"
	))
	root.prev_btn:SetScale(ITEMS_GRID_PAGE_BTN_SCALE)
	root.prev_btn:SetPosition(page_cx - ITEMS_GRID_PAGE_BTN_GAP, page_y)
	root.prev_btn:SetOnClick(function()
		self:SetGoodsPage(self.grid_page - 1)
	end)

	root.next_btn = root:AddChild(ImageButton(
		"images/quagmire_recipebook.xml",
		"arrow2_right.tex",
		"arrow2_right_over.tex",
		"arrow_right_disabled.tex",
		"arrow2_right.tex"
	))
	root.next_btn:SetScale(ITEMS_GRID_PAGE_BTN_SCALE)
	root.next_btn:SetPosition(page_cx + ITEMS_GRID_PAGE_BTN_GAP, page_y)
	root.next_btn:SetOnClick(function()
		self:SetGoodsPage(self.grid_page + 1)
	end)

	root.page_label = root:AddChild(Text(HEADERFONT, 26))
	root.page_label:SetPosition(page_cx, page_y)
	root.page_label:SetColour(0.35, 0.28, 0.2, 1)

	self.grid_root = root
	self.right_panel = root
	self:_RefreshGoodsPage()
end

function TyIntroScreen:_RefreshGoodsPage()
	if self.grid_root == nil then
		return
	end

	local total = GetTotalPages(#GetGoodsItems(), GetGoodsItemsPerPage())
	self.grid_page = math.max(1, math.min(total, self.grid_page))

	self.grid_root.page_content:KillAllChildren()
	local page_grid = BuildGoodsPageGrid(self, self.grid_page)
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

function TyIntroScreen:SetGoodsPage(page)
	local total = GetTotalPages(#GetGoodsItems(), GetGoodsItemsPerPage())
	page = math.max(1, math.min(total, page))
	if page == self.grid_page then
		return
	end
	self.grid_page = page
	self:_RefreshGoodsPage()
end

function TyIntroScreen:_BuildConstructionsPage()
	local page = self.content_root:AddChild(Widget("constructions_page"))
	self.page = page

	local sub_data = GetConstructionSubs()
	local x = GetSubColumnX()
	local start_y = BG_H * 0.5 - SUB_LABEL_H * 0.5 - SUB_TOP_PAD

	self.sub_root = page:AddChild(Widget("sub_tabs"))
	local first_sub_id = nil
	for i, entry in ipairs(sub_data) do
		if first_sub_id == nil then
			first_sub_id = entry.id
		end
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
		label._hovered = false
		label.btn:SetImageFocusColour(1, 1, 1, 1)
		label.btn:SetTextures(
			ATLAS,
			SUB_BG_OFF_TEX,
			SUB_BG_HOVER_TEX,
			SUB_BG_OFF_TEX,
			SUB_BG_HOVER_TEX,
			SUB_BG_OFF_TEX
		)
		label.btn:ForceImageSize(SUB_LABEL_W, SUB_LABEL_H)
		label.btn:SetOnGainFocus(function()
			label._hovered = true
			ApplySubLabelVisual(label)
		end)
		label.btn:SetOnLoseFocus(function()
			label._hovered = false
			ApplySubLabelVisual(label)
		end)
		label.btn:SetOnClick(function()
			self:SelectSub(entry.id)
		end)
		self.sub_tabs[entry.id] = label
	end

	self.right_root = page:AddChild(Widget("right_root"))
	if first_sub_id ~= nil then
		self:SelectSub(first_sub_id, true)
	end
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
	local page_cx = (GRID_COLS * GRID_CELL_W + GetLineNativeWidth()) * 0.5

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

	local total = GetTotalPages(#GetSubItems(self.sub_id))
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
	local total = GetTotalPages(#GetSubItems(self.sub_id))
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

	local category = GetSubCategory(sub_id)
	local item = GetSubItems(sub_id)[index]
	if item == nil then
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

	local category_name = (category and category.name) or ""
	local item_name = item.name or ""
	local item_desc = item.desc or STRINGS.TY_INTRO_PLACEHOLDER or ""

	local title = panel:AddChild(Text(HEADERFONT, 30))
	if category_name ~= "" and item_name ~= "" then
		title:SetString(string.format("%s · %s", category_name, item_name))
	else
		title:SetString(item_name ~= "" and item_name or category_name)
	end
	title:SetPosition(0, BG_H * 0.28)
	title:SetColour(0.35, 0.28, 0.2, 1)

	local preview = panel:AddChild(Image(ATLAS, item.tex))
	preview:SetSize(220, 180)
	preview:SetPosition(0, 60)
	preview:SetClickable(false)

	local body = panel:AddChild(Text(BODYTEXTFONT, 22))
	body:SetString(item_desc)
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
