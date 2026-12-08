--[[
	繁荣度介绍页：
	背景内侧左侧两列标签 —— 一级 | 二级 | 右侧营造网格（翻页）
]]

local Screen = require "widgets/screen"
local Widget = require "widgets/widget"
local Text = require "widgets/text"
local Image = require "widgets/image"
local ImageButton = require "widgets/imagebutton"
local UIAnim = require "widgets/uianim"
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
local GRID_LINE_THICKNESS_SCALE = 0.9 -- ★ label_horizontal / label_vertical 粗细（1=原图）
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

-- 居民页（一级「居民」右侧整块，无二级列/网格）
-- ┌ 内容区外边距 ─────────────────────────────────────────────
local RESIDENTS_LEFT_GAP = 30      -- 一级标签列右缘 → 居民内容区左缘
local RESIDENTS_RIGHT_PAD = 80     -- 居民内容区右缘 → 背景右内缘
local RESIDENTS_TOP_PAD = 40       -- 居民内容区顶缘 → 背景顶内缘
local RESIDENTS_BOTTOM_PAD = 30    -- 居民内容区底缘 → 背景底内缘
-- ┌ 分区比例与间距 ───────────────────────────────────────────
-- 上区固定 3/4、下区 1/4；上区内左 1/4、右 3/4
local RESIDENTS_COL_GAP = -10       -- ★ 上区：左侧面板 ↔ 右侧房屋 的水平间距
local RESIDENTS_ROW_GAP = 12       -- 上区 ↔ 下区（升级栏）的垂直间距
local RESIDENTS_TITLE_FLOW_GAP = 12 -- 左侧：标题条 ↔ 流水方框 间距
-- ┌ 线框 ─────────────────────────────────────────────────────
-- ┌ 右侧房屋 + 居民槽 ────────────────────────────────────────
-- 层级（自下而上）：people_background → close/人物 → house
local RESIDENTS_HOUSE_WIDTH_RATIO = 0.92  -- 房屋/底图宽度占右区宽度比例
local RESIDENTS_HOUSE_HEIGHT_RATIO = 0.95 -- 房屋/底图高度占上区高度比例上限
local RESIDENTS_HOUSE_ASPECT = 0.72       -- 房屋高/宽 上限（防过高）
local RESIDENTS_SLOT_COUNT = 5
-- close 尺寸随房屋放缩（边长 = 房屋宽 × 此值）
local RESIDENTS_CLOSE_SIZE_RATIO = 0.05   -- ★ close 边长 / 房屋宽
-- 五槽布局（相对房屋中心；+X 向右，+Y 向上；间隔用绝对像素）
-- 水平：1 ──left── 2 ──mid── 3 ──mid── 4 ──right── 5（中心距，单位 px）
local RESIDENTS_SLOT_X_BASE = 3              -- ★ 基准左右偏（px，相对房屋中心；正=右）
local RESIDENTS_SLOT_Y_BASE = 40             -- ★ 基准上下偏（px，相对房屋中心；正=上）
local RESIDENTS_SLOT_MID_SPACING = 77        -- ★ 中间 3 个彼此间距（2-3、3-4）px
local RESIDENTS_SLOT_LEFT_SPACING = 162      -- ★ 左端间距（1-2）px
local RESIDENTS_SLOT_RIGHT_SPACING = 160     -- ★ 右端间距（4-5）px
local RESIDENTS_SLOT_Y_MID = -20             -- ★ 中间 3 个下沉（px，负=下）
local RESIDENTS_SLOT_Y_SIDE = -170           -- ★ 两端 1/5 下沉（px，应比 MID 更负）
-- 预览：第几个槽先放渔夫（1~5）
local RESIDENTS_PREVIEW_SLOT = 3
local RESIDENTS_NPC_SCALE = 0.27             -- 槽内渔夫 UIAnim 缩放
local RESIDENTS_NPC_OFFSET_X = 0             -- ★ 人物相对槽位中心左右偏（px，正=右）
local RESIDENTS_NPC_OFFSET_Y = -50           -- ★ 人物相对槽位中心上下偏（px，正=上）
-- ┌ 左侧标题 / 流水 ──────────────────────────────────────────
-- ★ 标题条 vs 流水方框 垂直比例（二者 + TITLE_FLOW_GAP = 左上整列高）
--   例：0.25 → 标题约 1/4、流水约 3/4；调大标题更高、下方方框更矮
local RESIDENTS_TITLE_RATIO = 0.3
local RESIDENTS_TITLE_LABEL_H = nil       -- 可选：写死标题高度(px)；非 nil 时优先生效，忽略 TITLE_RATIO
local RESIDENTS_TITLE_TEXT_SCALE = 0.7    -- guiyuanju 文本贴图缩放
local RESIDENTS_FLOW_ICON_SIZE = 28       -- 流水区 coin 图标边长
local RESIDENTS_FLOW_ICON_TEXT_GAP = 8    -- coin ↔ 流水文字间距
local RESIDENTS_FLOW_TEXT_SIZE = 22
local RESIDENTS_FLOW_TEXT = "税收 50/分钟"
-- ┌ 下区升级栏（按钮在方框内部右侧）──────────────────────────
local RESIDENTS_UPGRADE_INFO = "1级 升级可容纳人数+1"
local RESIDENTS_UPGRADE_INFO_SIZE = 32
local RESIDENTS_UPGRADE_BOX_HEIGHT_RATIO = 0.85 -- 升级方框高度占下区高度
local RESIDENTS_UPGRADE_BTN_SCALE = 0.7
local RESIDENTS_UPGRADE_BTN_W = LABEL_NATIVE_W * RESIDENTS_UPGRADE_BTN_SCALE
local RESIDENTS_UPGRADE_BTN_H = LABEL_NATIVE_H * RESIDENTS_UPGRADE_BTN_SCALE
local RESIDENTS_UPGRADE_ICON_SCALE = 0.8 -- shengji 图标缩放
local RESIDENTS_UPGRADE_INNER_PAD = 16    -- 方框内边距（文案左 / 按钮右）
local RESIDENTS_UPGRADE_INFO_BTN_GAP = 0 -- 方框内：升级文案 ↔ shengji 按钮间距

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

	if id == "constructions" then
		self:_BuildConstructionsPage()
	elseif id == "items" then
		self:_BuildItemsPage()
	elseif id == "residents" then
		self:_BuildResidentsPage()
	end
end

function TyIntroScreen:_BuildResidentsPage()
	local rect = GetResidentsContentRect()
	local page = self.content_root:AddChild(Widget("residents_page"))
	page:SetPosition(rect.cx, rect.cy)
	self.right_panel = page

	local col_gap = RESIDENTS_COL_GAP
	local row_gap = RESIDENTS_ROW_GAP
	local top_h = (rect.h - row_gap) * 0.75
	local bottom_h = (rect.h - row_gap) * 0.25
	local top_cy = rect.h * 0.5 - top_h * 0.5
	local bottom_cy = -rect.h * 0.5 + bottom_h * 0.5

	local top = page:AddChild(Widget("residents_top"))
	top:SetPosition(0, top_cy)

	local left_w = (rect.w - col_gap) * 0.25
	local right_w = (rect.w - col_gap) * 0.75
	local left_cx = -rect.w * 0.5 + left_w * 0.5
	local right_cx = rect.w * 0.5 - right_w * 0.5

	----------------------------------------------------------------
	-- 上左：标题 + 流水方框
	----------------------------------------------------------------
	local left = top:AddChild(Widget("residents_left"))
	left:SetPosition(left_cx, 0)

	-- 标题/流水高度：优先 TITLE_LABEL_H，否则按 TITLE_RATIO 分割左列
	local title_h
	if RESIDENTS_TITLE_LABEL_H ~= nil then
		title_h = math.min(RESIDENTS_TITLE_LABEL_H, top_h - RESIDENTS_TITLE_FLOW_GAP)
	else
		title_h = (top_h - RESIDENTS_TITLE_FLOW_GAP) * RESIDENTS_TITLE_RATIO
	end
	local flow_h = top_h - title_h - RESIDENTS_TITLE_FLOW_GAP
	local title_cy = top_h * 0.5 - title_h * 0.5
	local flow_cy = -top_h * 0.5 + flow_h * 0.5

	local title = left:AddChild(Widget("residents_title"))
	title:SetPosition(0, title_cy)
	local title_bg = title:AddChild(Image(ATLAS, "text_label.tex"))
	title_bg:SetSize(left_w, title_h)
	title_bg:SetClickable(false)
	local title_text = title:AddChild(Image(ATLAS, "guiyuanju.tex"))
	title_text:SetScale(RESIDENTS_TITLE_TEXT_SCALE)
	title_text:SetClickable(false)

	local flow = left:AddChild(Widget("residents_flow"))
	flow:SetPosition(0, flow_cy)
	local flow_bg = flow:AddChild(Image(ATLAS, "tax_background.tex"))
	flow_bg:SetSize(left_w, flow_h)
	flow_bg:SetClickable(false)

	local flow_row = flow:AddChild(Widget("flow_row"))
	flow_row:SetPosition(0, 0)
	local flow_icon = flow_row:AddChild(Image(ATLAS, "coin.tex"))
	flow_icon:SetSize(RESIDENTS_FLOW_ICON_SIZE, RESIDENTS_FLOW_ICON_SIZE)
	flow_icon:SetClickable(false)
	local flow_label = flow_row:AddChild(Text(BODYTEXTFONT, RESIDENTS_FLOW_TEXT_SIZE))
	flow_label:SetString(RESIDENTS_FLOW_TEXT)
	flow_label:SetColour(0.35, 0.28, 0.2, 1)
	flow_label:SetHAlign(ANCHOR_LEFT)
	local flow_text_w = math.max(80, left_w - RESIDENTS_FLOW_ICON_SIZE - RESIDENTS_FLOW_ICON_TEXT_GAP - 20)
	flow_label:SetRegionSize(flow_text_w, RESIDENTS_FLOW_TEXT_SIZE + 8)
	local flow_total_w = RESIDENTS_FLOW_ICON_SIZE + RESIDENTS_FLOW_ICON_TEXT_GAP + flow_text_w
	flow_icon:SetPosition(-flow_total_w * 0.5 + RESIDENTS_FLOW_ICON_SIZE * 0.5, 0)
	flow_label:SetPosition(
		-flow_total_w * 0.5 + RESIDENTS_FLOW_ICON_SIZE + RESIDENTS_FLOW_ICON_TEXT_GAP + flow_text_w * 0.5,
		0
	)

	----------------------------------------------------------------
	-- 上右：people_background → close/人物 → house
	----------------------------------------------------------------
	local right = top:AddChild(Widget("residents_right"))
	right:SetPosition(right_cx, 0)

	local house_w = math.min(right_w * RESIDENTS_HOUSE_WIDTH_RATIO, right_w)
	local house_h = math.min(top_h * RESIDENTS_HOUSE_HEIGHT_RATIO, house_w * RESIDENTS_HOUSE_ASPECT)

	-- 底层：整块 people_background（与 house 同尺寸）
	local people_bg = right:AddChild(Image(ATLAS, "people_background.tex"))
	people_bg:SetSize(house_w, house_h)
	people_bg:SetClickable(false)

	local function MakeFishermanPortrait(parent, x, y)
		local portrait = parent:AddChild(Widget("npc_portrait"))
		portrait:SetPosition(x + RESIDENTS_NPC_OFFSET_X, y + RESIDENTS_NPC_OFFSET_Y)
		local anim = portrait:AddChild(UIAnim())
		local as = anim:GetAnimState()
		as:SetBank("wilson")
		as:SetBuild("ty_w_fisherman")
		as:PlayAnimation("idle_loop", true)
		as:AnimateWhilePaused(true)
		-- 与世界渔夫一致的隐藏层
		local hides = {
			"ARM_carry", "HAT", "HAIR_HAT", "HEAD_HAT",
			"HEAD_HAT_NOHELM", "HEAD_HAT_HELM",
			"swap_object", "swap_hat", "beard",
			"hairpigtails", "HAIR_pigtails",
		}
		for _, sym in ipairs(hides) do
			as:Hide(sym)
		end
		as:Show("ARM_normal")
		as:Show("HEAD")
		anim:SetScale(RESIDENTS_NPC_SCALE)
		-- FACING_DOWN = 正对镜头；默认侧面是 FACING_RIGHT
		if anim.SetFacing ~= nil then
			anim:SetFacing(FACING_DOWN)
		elseif anim.inst ~= nil and anim.inst.Transform ~= nil then
			anim.inst.Transform:SetFourFaced()
			anim.inst.Transform:SetRotation(0)
		end
		anim:SetClickable(false)
		portrait.anim = anim
		return portrait
	end

	local close_size = house_w * RESIDENTS_CLOSE_SIZE_RATIO
	-- 以第 3 槽为基准中心；整体再叠 X_BASE / Y_BASE；左右端间距可分开调
	local mid_spacing = RESIDENTS_SLOT_MID_SPACING
	local left_spacing = RESIDENTS_SLOT_LEFT_SPACING
	local right_spacing = RESIDENTS_SLOT_RIGHT_SPACING
	local slot_xs = {
		-(left_spacing + mid_spacing),
		-mid_spacing,
		0,
		mid_spacing,
		right_spacing + mid_spacing,
	}
	local slot_positions = {}
	for i = 1, RESIDENTS_SLOT_COUNT do
		local y_sink = (i == 1 or i == RESIDENTS_SLOT_COUNT)
			and RESIDENTS_SLOT_Y_SIDE
			or RESIDENTS_SLOT_Y_MID
		slot_positions[i] = {
			x = RESIDENTS_SLOT_X_BASE + slot_xs[i],
			y = RESIDENTS_SLOT_Y_BASE + y_sink,
		}
	end

	local preview_i = math.max(1, math.min(RESIDENTS_SLOT_COUNT, RESIDENTS_PREVIEW_SLOT or 1))

	-- 中间层：空槽 close / 有人则人物动画（夹在 background 与 house 之间）
	for i = 1, RESIDENTS_SLOT_COUNT do
		local pos = slot_positions[i]
		local slot = right:AddChild(Widget("resident_slot_" .. i))
		slot:SetPosition(pos.x, pos.y)

		if i == preview_i then
			MakeFishermanPortrait(slot, 0, 0)
		else
			local close_icon = slot:AddChild(Image(ATLAS, "close.tex"))
			close_icon:SetSize(close_size, close_size)
			close_icon:SetClickable(false)
		end
	end

	-- 顶层：house（槽位处贴图需透明，中间层才透得出来）
	local house = right:AddChild(Image(ATLAS, "house.tex"))
	house:SetSize(house_w, house_h)
	house:SetClickable(false)

	----------------------------------------------------------------
	-- 下区：整宽升级方框；框内左侧文案、右侧 shengji 按钮
	----------------------------------------------------------------
	local bottom = page:AddChild(Widget("residents_bottom"))
	bottom:SetPosition(0, bottom_cy)

	local box_w = rect.w
	local box_h = bottom_h * RESIDENTS_UPGRADE_BOX_HEIGHT_RATIO
	local upgrade_box = bottom:AddChild(Widget("upgrade_box"))
	upgrade_box:SetPosition(0, 0)
	AddLineBox(upgrade_box, box_w, box_h)

	local btn_w = RESIDENTS_UPGRADE_BTN_W
	local btn_h = math.min(RESIDENTS_UPGRADE_BTN_H, box_h - 8)
	local inner_pad = RESIDENTS_UPGRADE_INNER_PAD
	local btn_x = box_w * 0.5 - inner_pad - btn_w * 0.5

	local info_w = box_w - inner_pad * 2 - btn_w - RESIDENTS_UPGRADE_INFO_BTN_GAP
	local info = upgrade_box:AddChild(Text(HEADERFONT, RESIDENTS_UPGRADE_INFO_SIZE))
	info:SetString(RESIDENTS_UPGRADE_INFO)
	info:SetColour(0.35, 0.28, 0.2, 1)
	info:SetHAlign(ANCHOR_LEFT)
	info:SetRegionSize(info_w, box_h)
	info:SetPosition(-box_w * 0.5 + inner_pad + info_w * 0.5, 0)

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
	upgrade_icon:SetScale(RESIDENTS_UPGRADE_ICON_SCALE)
	upgrade_icon:SetClickable(false)
	upgrade_btn:SetOnGainFocus(function()
		upgrade_btn:ForceImageSize(btn_w * SUB_LABEL_FOCUS_SCALE, btn_h * SUB_LABEL_FOCUS_SCALE)
	end)
	upgrade_btn:SetOnLoseFocus(function()
		upgrade_btn:ForceImageSize(btn_w, btn_h)
	end)
	upgrade_btn:SetOnClick(function()
		-- 升级逻辑后续接入
	end)

	page.upgrade_btn = upgrade_btn
	page.upgrade_info = info
	page.flow_label = flow_label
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
