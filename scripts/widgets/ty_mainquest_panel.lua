-- 主线成就板：上方繁荣度阶段，下方可滚动任务列表。

local Widget = require "widgets/widget"
local Text = require "widgets/text"
local Image = require "widgets/image"
local ImageButton = require "widgets/imagebutton"
local Defs = require "ty_mainquest_defs"

local ATLAS = "images/ui/ty_ui.xml"

local PANEL_W = 640
local LIST_W = 620
local LIST_H = 268
local ROW_H = 32
local VISIBLE_ROWS = 8

local function ClaimStage(stage_id)
	if stage_id == nil then
		return
	end
	if TheWorld ~= nil and TheWorld.ismastersim and TheWorld.components.ty_mainquest ~= nil then
		TheWorld.components.ty_mainquest:TryClaimStage(stage_id)
		return
	end
	SendModRPCToServer(GetModRPC("ty", "MainQuestClaim"), stage_id)
end

local TyMainQuestPanel = Class(Widget, function(self, owner)
	Widget._ctor(self, "TyMainQuestPanel")
	self.owner = owner
	self.scroll = 0
	self.rows = {}

	self.title = self:AddChild(Text(HEADERFONT, 30))
	self.title:SetColour(0.35, 0.28, 0.2, 1)
	self.title:SetPosition(0, 248)
	self.title:SetRegionSize(PANEL_W, 36)

	self.desc = self:AddChild(Text(BODYTEXTFONT, 20))
	self.desc:SetColour(0.4, 0.35, 0.28, 1)
	self.desc:SetHAlign(ANCHOR_LEFT)
	self.desc:EnableWordWrap(true)
	self.desc:SetRegionSize(PANEL_W - 20, 48)
	self.desc:SetPosition(0, 210)

	self.progress_label = self:AddChild(Text(HEADERFONT, 22))
	self.progress_label:SetColour(0.35, 0.28, 0.2, 1)
	self.progress_label:SetHAlign(ANCHOR_LEFT)
	self.progress_label:SetRegionSize(PANEL_W - 20, 28)
	self.progress_label:SetPosition(0, 172)

	self.bar_bg = self:AddChild(Image("images/global.xml", "square.tex"))
	self.bar_bg:SetTint(0.35, 0.28, 0.2, 0.35)
	self.bar_bg:SetSize(PANEL_W - 40, 12)
	self.bar_bg:SetPosition(0, 148)

	self.bar_fill = self:AddChild(Image("images/global.xml", "square.tex"))
	self.bar_fill:SetTint(0.45, 0.55, 0.28, 0.9)
	self.bar_fill:SetSize(4, 12)
	self.bar_fill:SetPosition(-(PANEL_W - 40) * 0.5, 148)

	self.stage_root = self:AddChild(Widget("stages"))
	self.stage_root:SetPosition(0, 112)

	self.list_root = self:AddChild(Widget("task_list"))
	self.list_root:SetPosition(0, -70)

	self.hint = self:AddChild(Text(BODYTEXTFONT, 18))
	self.hint:SetColour(0.45, 0.38, 0.3, 1)
	self.hint:SetPosition(0, -230)
	self.hint:SetRegionSize(PANEL_W, 24)

	self:Refresh()
	self:StartUpdating()

	self._on_dirty = function()
		self:Refresh()
	end
	if TheWorld ~= nil then
		self.inst:ListenForEvent("ty_mainquest_dirty", self._on_dirty, TheWorld)
		self.inst:ListenForEvent("ty_mainquest_changed", self._on_dirty, TheWorld)
		self.inst:ListenForEvent("ty_prosperity_dirty", self._on_dirty, TheWorld)
		self.inst:ListenForEvent("ty_prosperity_changed", self._on_dirty, TheWorld)
		if TheWorld.net ~= nil then
			self.inst:ListenForEvent("ty_mainquest_dirty", self._on_dirty, TheWorld.net)
			self.inst:ListenForEvent("ty_prosperity_dirty", self._on_dirty, TheWorld.net)
		end
	end
end)

function TyMainQuestPanel:OnRemoveEntity()
	if TheWorld ~= nil then
		self.inst:RemoveEventCallback("ty_mainquest_dirty", self._on_dirty, TheWorld)
		self.inst:RemoveEventCallback("ty_mainquest_changed", self._on_dirty, TheWorld)
		self.inst:RemoveEventCallback("ty_prosperity_dirty", self._on_dirty, TheWorld)
		self.inst:RemoveEventCallback("ty_prosperity_changed", self._on_dirty, TheWorld)
		if TheWorld.net ~= nil then
			self.inst:RemoveEventCallback("ty_mainquest_dirty", self._on_dirty, TheWorld.net)
			self.inst:RemoveEventCallback("ty_prosperity_dirty", self._on_dirty, TheWorld.net)
		end
	end
end

function TyMainQuestPanel:GetNextThreshold(prosperity)
	local next_th = nil
	for _, stage in ipairs(Defs.GetStages()) do
		local th = stage.threshold or 0
		if prosperity < th and (next_th == nil or th < next_th) then
			next_th = th
		end
	end
	return next_th
end

function TyMainQuestPanel:RefreshStages(state)
	self.stage_root:KillAllChildren()
	local stages = Defs.GetStages()
	local n = #stages
	if n <= 0 then
		return
	end
	local gap = math.min(120, (PANEL_W - 40) / n)
	local start_x = -((n - 1) * gap) * 0.5
	for i, stage in ipairs(stages) do
		local row = state.stages[stage.id] or {}
		local cell = self.stage_root:AddChild(Widget("stage_" .. stage.id))
		cell:SetPosition(start_x + (i - 1) * gap, 0)

		local label = cell:AddChild(Text(BODYTEXTFONT, 18))
		label:SetRegionSize(gap - 8, 22)
		label:SetPosition(0, 14)
		local th = stage.threshold or 0
		if row.claimed then
			label:SetString(string.format("%d  %s", th, Defs.Text("TY_MQ_CLAIMED", "Claimed")))
			label:SetColour(0.25, 0.45, 0.25, 1)
		elseif row.ready then
			label:SetString(tostring(th))
			label:SetColour(0.35, 0.28, 0.2, 1)
			local btn = cell:AddChild(ImageButton(ATLAS, "label_background_2_on.tex"))
			btn:SetScale(0.28, 0.22)
			btn:SetPosition(0, -12)
			btn:SetText(Defs.Text("TY_MQ_CLAIM", "Claim"))
			btn:SetTextSize(18)
			btn:SetOnClick(function()
				ClaimStage(stage.id)
			end)
		else
			label:SetString(tostring(th))
			label:SetColour(0.5, 0.45, 0.38, 1)
		end
	end
end

function TyMainQuestPanel:RefreshList(state)
	self.list_root:KillAllChildren()
	self.rows = Defs.BuildRows(state)
	local max_scroll = math.max(0, #self.rows - VISIBLE_ROWS)
	if self.scroll > max_scroll then
		self.scroll = max_scroll
	end
	if self.scroll < 0 then
		self.scroll = 0
	end

	for i = 1, VISIBLE_ROWS do
		local entry = self.rows[self.scroll + i]
		if entry ~= nil then
			local y = LIST_H * 0.5 - (i - 0.5) * ROW_H
			local mark = entry.done and "[x] " or "[ ] "
			local left = self.list_root:AddChild(Text(BODYTEXTFONT, 22))
			left:SetString(mark .. entry.text)
			left:SetHAlign(ANCHOR_LEFT)
			left:SetRegionSize(LIST_W - 90, ROW_H)
			left:SetPosition(-30, y)
			if entry.done then
				left:SetColour(0.25, 0.45, 0.25, 1)
			else
				left:SetColour(0.35, 0.28, 0.2, 1)
			end

			local right = self.list_root:AddChild(Text(BODYTEXTFONT, 22))
			if entry.done then
				right:SetString(Defs.Text("TY_MQ_DONE", "Done"))
				right:SetColour(0.25, 0.45, 0.25, 1)
			else
				right:SetString(string.format("+%d", entry.prosperity or 0))
				right:SetColour(0.45, 0.32, 0.16, 1)
			end
			right:SetHAlign(ANCHOR_RIGHT)
			right:SetRegionSize(80, ROW_H)
			right:SetPosition(LIST_W * 0.5 - 50, y)
		end
	end
end

function TyMainQuestPanel:Refresh()
	local state = Defs.ReadClientState()
	local prosperity = state.prosperity or 0
	if TheWorld ~= nil then
		if TheWorld.ismastersim and TheWorld.components.ty_prosperity ~= nil then
			prosperity = TheWorld.components.ty_prosperity:Get()
		else
			local netvar = TheWorld.net ~= nil and TheWorld.net._ty_prosperity or TheWorld._ty_prosperity
			if netvar ~= nil then
				prosperity = netvar:value() or prosperity
			end
		end
	end

	self.title:SetString(Defs.Text("TY_MAINQUEST_TITLE", "Main Quest"))
	self.desc:SetString(Defs.Text("TY_MAINQUEST_DESC", ""))

	local next_th = self:GetNextThreshold(prosperity)
	if next_th == nil then
		self.progress_label:SetString(string.format(
			Defs.Text("TY_MQ_PROGRESS_MAX", "Prosperity %d"),
			prosperity
		))
	else
		self.progress_label:SetString(string.format(
			Defs.Text("TY_MQ_PROGRESS", "Prosperity %d / %d"),
			prosperity,
			next_th
		))
	end

	local bar_w = PANEL_W - 40
	local ratio = 1
	if next_th ~= nil and next_th > 0 then
		ratio = math.min(1, prosperity / next_th)
	end
	local fill_w = math.max(4, bar_w * ratio)
	self.bar_fill:SetSize(fill_w, 12)
	self.bar_fill:SetPosition(-bar_w * 0.5 + fill_w * 0.5, 148)

	self:RefreshStages(state)
	self:RefreshList(state)
	self.hint:SetString(Defs.Text("TY_MQ_SCROLL_HINT", "Scroll to see more tasks"))
end

function TyMainQuestPanel:Scroll(delta)
	local max_scroll = math.max(0, #self.rows - VISIBLE_ROWS)
	local next_scroll = self.scroll + delta
	if next_scroll < 0 then
		next_scroll = 0
	elseif next_scroll > max_scroll then
		next_scroll = max_scroll
	end
	if next_scroll ~= self.scroll then
		self.scroll = next_scroll
		self:RefreshList(Defs.ReadClientState())
	end
end

function TyMainQuestPanel:OnControl(control, down)
	if TyMainQuestPanel._base.OnControl(self, control, down) then
		return true
	end
	if not down then
		return false
	end
	if control == CONTROL_SCROLLFWD then
		self:Scroll(-1)
		return true
	elseif control == CONTROL_SCROLLBACK then
		self:Scroll(1)
		return true
	end
	return false
end

function TyMainQuestPanel:OnUpdate(dt)
	-- 进度字符串偶发延迟时，用轻量轮询兜底
	self._poll = (self._poll or 0) + dt
	if self._poll >= 0.5 then
		self._poll = 0
		local state = Defs.ReadClientState()
		local encoded = Defs.Encode(state)
		if encoded ~= self._last_encoded then
			self._last_encoded = encoded
			self:Refresh()
		end
	end
end

return TyMainQuestPanel
