--[[
	全员共享主线（主机）。
	任务并行推进；完成后发放繁荣度。升级任务会留在列表上进入下一档。
	阶段奖励由玩家领取，并从顺天府吐出。
]]

local Defs = require("ty_mainquest_defs")

local function GetRadius()
	local cfg = Defs.GetConfig()
	return cfg.radius or TUNING.TY_MAINQUEST_RADIUS or 16
end

local function DistSqToXZ(ax, az, bx, bz)
	local dx = ax - bx
	local dz = az - bz
	return dx * dx + dz * dz
end

local function FarmerSay(line)
	if line == nil or line == "" then
		return
	end
	local farmer = TheSim:FindFirstEntityWithTag("ty_quest_farmer")
	if farmer ~= nil and farmer:IsValid() and farmer.components.talker ~= nil then
		farmer.components.talker:Say(line)
		farmer._ty_next_chatter = GetTime() + 20
	end
end

local function GetProsperity()
	if TheWorld.components.ty_prosperity ~= nil then
		return TheWorld.components.ty_prosperity:Get()
	end
	return 0
end

local function AddProsperity(amount, reason)
	amount = math.floor(tonumber(amount) or 0)
	if amount <= 0 or TheWorld.components.ty_prosperity == nil then
		return
	end
	TheWorld.components.ty_prosperity:Add(amount, reason)
end

local TyMainQuest = Class(function(self, inst)
	assert(TheWorld.ismastersim, "ty_mainquest should not exist on the client!")

	self.inst = inst
	self.flags = {}
	self.ranks = {}
	self.claimed = {}
	self.farmer_dismissed = false
	self.approached = false
	self._evaluating = false
	self._display = nil
	self._encoded = ""

	self._on_event = function(_, data)
		self:OnWorldEvent(data)
	end
	self._on_prosperity = function()
		self:Evaluate()
	end
	self._on_kit = function(_, data)
		self:OnHouseKitDeployed(data)
	end
	self._on_rice = function(_, data)
		self:OnRiceHarvested(data)
	end
	self._on_workplace_harvest = function(_, data)
		self:OnWorkplaceHarvested(data)
	end
	self._on_till = function(_, data)
		self:OnNearQuestFlag("till", data)
	end
	self._on_plant = function(_, data)
		self:OnNearQuestFlag("plant", data)
	end

	self.inst:ListenForEvent("ty_paddy_tilled", self._on_till)
	self.inst:ListenForEvent("ty_rice_planted", self._on_plant)
	self.inst:ListenForEvent("ty_house_kit_deployed", self._on_kit)
	self.inst:ListenForEvent("ty_rice_harvested", self._on_rice)
	self.inst:ListenForEvent("ty_workplace_harvested", self._on_workplace_harvest)
	self.inst:ListenForEvent("ty_shop_licensed", self._on_event)
	self.inst:ListenForEvent("ty_workplace_assigned", self._on_event)
	self.inst:ListenForEvent("ty_house_assigned", self._on_event)
	self.inst:ListenForEvent("ty_aqua_stocked", self._on_event)
	self.inst:ListenForEvent("ty_structure_built", self._on_event)
	self.inst:ListenForEvent("ty_prosperity_changed", self._on_prosperity)

	self.inst:DoPeriodicTask(2, function()
		if self.inst:IsValid() then
			self:Evaluate()
		end
	end)
	self.inst:DoTaskInTime(0, function()
		if self.inst:IsValid() then
			self:Evaluate()
		end
	end)
end)

function TyMainQuest:GetAnchor()
	local farmer = TheSim:FindFirstEntityWithTag("ty_quest_farmer")
	if farmer ~= nil and farmer:IsValid() then
		return farmer
	end
	return TheSim:FindFirstEntityWithTag("ty_residence_shuntian")
end

function TyMainQuest:IsNearAnchor(x, z)
	local anchor = self:GetAnchor()
	if anchor == nil or not anchor:IsValid() then
		return false
	end
	local ax, _, az = anchor.Transform:GetWorldPosition()
	local r = GetRadius()
	return DistSqToXZ(x, z, ax, az) <= r * r
end

function TyMainQuest:PointFromData(data)
	if data == nil then
		return nil, nil
	end
	if data.x ~= nil and data.z ~= nil then
		return data.x, data.z
	end
	if data.tx ~= nil and data.ty ~= nil and TheWorld.Map ~= nil then
		local x, _, z = TheWorld.Map:GetTileCenterPoint(data.tx, data.ty)
		return x, z
	end
	return nil, nil
end

function TyMainQuest:SetFlag(flag)
	if flag == nil or self.flags[flag] then
		return false
	end
	self.flags[flag] = true
	return true
end

function TyMainQuest:OnNearQuestFlag(flag, data)
	if self.flags[flag] then
		return
	end
	local x, z = self:PointFromData(data)
	if x == nil or z == nil or not self:IsNearAnchor(x, z) then
		return
	end
	self:SetFlag(flag)
	self:Evaluate()
	if flag == "till" then
		FarmerSay(STRINGS.TY_MAINQUEST_CHAT_PLANT)
	elseif flag == "plant" then
		FarmerSay(STRINGS.TY_MAINQUEST_CHAT_CLAIM)
	end
end

function TyMainQuest:OnWorldEvent()
	self:Evaluate()
end

function TyMainQuest:OnRiceHarvested()
	self:SetFlag("harvest_rice")
	local cfg = Defs.GetConfig()
	local gain = cfg.repeat_prosperity ~= nil and cfg.repeat_prosperity.rice_harvest or 0
	AddProsperity(gain, "rice_harvest")
	self:Evaluate()
end

function TyMainQuest:OnWorkplaceHarvested(data)
	local prefab = data ~= nil and (data.prefab or (data.farm ~= nil and data.farm.prefab)) or nil
	if prefab == "ty_forestfarm" then
		self:SetFlag("harvest_forest")
	elseif prefab == "ty_mine" then
		self:SetFlag("harvest_mine")
	end
	local cfg = Defs.GetConfig()
	local gain = cfg.repeat_prosperity ~= nil and cfg.repeat_prosperity.workplace_harvest or 0
	AddProsperity(gain, "workplace_harvest")
	self:Evaluate()
end

function TyMainQuest:CountHoused()
	local n = 0
	for _, ent in pairs(Ents) do
		if ent ~= nil and ent:IsValid() and ent:HasTag("ty_house") and ent.components.ty_house_residents ~= nil then
			local residents = ent.components.ty_house_residents
			for i = 1, 5 do
				local npc = residents:GetResident(i)
				if npc ~= nil and npc:IsValid() then
					n = n + 1
				end
			end
		end
	end
	return n
end

function TyMainQuest:CountAssigned()
	local n = 0
	for _, ent in pairs(Ents) do
		if ent ~= nil and ent:IsValid() and ent.components.ty_workplace ~= nil then
			n = n + ent.components.ty_workplace:CountWorkers()
		end
	end
	return n
end

function TyMainQuest:CountLicensed()
	local n = 0
	for _, ent in pairs(Ents) do
		if ent ~= nil and ent:IsValid() and ent:HasTag("ty_shop_licensed") then
			n = n + 1
		end
	end
	return n
end

function TyMainQuest:HasTagEntity(tag)
	if tag == nil then
		return false
	end
	local ent = TheSim:FindFirstEntityWithTag(tag)
	return ent ~= nil and ent:IsValid()
end

function TyMainQuest:HasStockedAqua()
	if self.flags.stock_fish then
		return true
	end
	local mgr = TheWorld.components.ty_paddy_manager
	if mgr == nil or mgr.tiles == nil then
		return false
	end
	for _, info in pairs(mgr.tiles) do
		if info ~= nil and info.aqua ~= nil then
			return true
		end
	end
	return false
end

function TyMainQuest:GetTaskProgress(task)
	if task.kind == "flag" then
		if task.flag == "stock_fish" then
			return self:HasStockedAqua() and 1 or 0
		end
		return self.flags[task.flag] and 1 or 0
	elseif task.kind == "exists" then
		return self:HasTagEntity(task.tag or task.prefab) and 1 or 0
	elseif task.kind == "count" then
		if task.count == "housed" then
			return self:CountHoused()
		elseif task.count == "assigned" then
			return self:CountAssigned()
		elseif task.count == "licensed" then
			return self:CountLicensed()
		end
		return 0
	elseif task.kind == "prosperity" then
		return GetProsperity()
	end
	return 0
end

function TyMainQuest:Evaluate()
	if self._evaluating then
		return
	end
	self._evaluating = true

	local guard = 0
	local changed = true
	while changed and guard < 8 do
		guard = guard + 1
		changed = false
		for _, task in ipairs(Defs.GetTasks()) do
			local ranks = Defs.GetRanks(task)
			local done_ranks = self.ranks[task.id] or 0
			local progress = self:GetTaskProgress(task)
			while done_ranks < #ranks do
				local rank = ranks[done_ranks + 1]
				local goal = rank.goal or 1
				if progress < goal then
					break
				end
				done_ranks = done_ranks + 1
				self.ranks[task.id] = done_ranks
				if task.kind ~= "prosperity" then
					AddProsperity(rank.prosperity or 0, task.id)
				end
				changed = true
				progress = self:GetTaskProgress(task)
				print(string.format("[ty] mainquest complete %s rank %d/%d", task.id, done_ranks, #ranks))
			end
		end
	end

	self._evaluating = false
	self:Sync()
end

function TyMainQuest:BuildDisplayState()
	local prosperity = GetProsperity()
	local tasks = {}
	local done, total = 0, 0
	for _, task in ipairs(Defs.GetTasks()) do
		local ranks = Defs.GetRanks(task)
		local rank_done = self.ranks[task.id] or 0
		local finished = rank_done >= #ranks
		local index = finished and #ranks or (rank_done + 1)
		local rank = ranks[index] or ranks[#ranks]
		local progress = self:GetTaskProgress(task)
		tasks[task.id] = {
			done = finished,
			rank = rank_done,
			progress = progress,
			goal = rank.goal or 1,
			prosperity = rank.prosperity or 0,
		}
		total = total + 1
		if finished then
			done = done + 1
		end
	end

	local stages = {}
	for _, stage in ipairs(Defs.GetStages()) do
		local claimed = self.claimed[stage.id] == true
		stages[stage.id] = {
			claimed = claimed,
			ready = (not claimed) and prosperity >= (stage.threshold or 0),
			threshold = stage.threshold or 0,
		}
	end

	return {
		prosperity = prosperity,
		done = done,
		total = total,
		tasks = tasks,
		stages = stages,
	}
end

function TyMainQuest:GetDisplayState()
	if self._display == nil then
		self._display = self:BuildDisplayState()
	end
	return self._display
end

function TyMainQuest:Sync()
	self._display = self:BuildDisplayState()
	self._encoded = Defs.Encode(self._display)
	local netinst = TheWorld ~= nil and TheWorld.net or nil
	if netinst ~= nil and netinst._ty_mq_state ~= nil then
		netinst._ty_mq_state:set(self._encoded)
	end
	self.inst:PushEvent("ty_mainquest_changed", self._display)
end

function TyMainQuest:GetFarmerChatterLine()
	if self.farmer_dismissed then
		return nil
	end
	if not self.flags.till then
		return STRINGS.TY_MAINQUEST_CHAT_TILL
	end
	if not self.flags.plant then
		return STRINGS.TY_MAINQUEST_CHAT_PLANT
	end
	return STRINGS.TY_MAINQUEST_CHAT_CLAIM
end

function TyMainQuest:OnQuestFarmerApproached(player)
	if self.approached then
		return false
	end
	self.approached = true
	FarmerSay(self:GetFarmerChatterLine())
	self:Sync()
	return true
end

function TyMainQuest:SpitRewards(rewards)
	local residence = TheSim:FindFirstEntityWithTag("ty_residence_shuntian")
	if residence == nil or not residence:IsValid() then
		print("[ty] mainquest: no shuntian to spit reward")
		return false
	end
	if rewards == nil or #rewards == 0 then
		return false
	end

	local x, _, z = residence.Transform:GetWorldPosition()
	local spawned = 0
	for i, reward in ipairs(rewards) do
		local count = math.max(1, math.floor(tonumber(reward.count) or 1))
		for n = 1, count do
			local item = SpawnPrefab(reward.prefab)
			if item ~= nil then
				if reward.kit ~= nil and item.SetKitData ~= nil then
					item:SetKitData(reward.kit)
				end
				local angle = ((i + n) / (#rewards + count)) * TWOPI + math.random() * 0.4
				local dist = 2.5 + math.random() * 1.5
				item.Transform:SetPosition(x + math.cos(angle) * dist, 0, z - math.sin(angle) * dist)
				if item.components.inventoryitem ~= nil then
					item.components.inventoryitem:OnDropped(true)
				end
				spawned = spawned + 1
			end
		end
	end
	return spawned > 0
end

function TyMainQuest:TryClaimStage(stage_id)
	local stage = Defs.GetStage(stage_id)
	if stage == nil or self.claimed[stage_id] then
		return false
	end
	if GetProsperity() < (stage.threshold or 0) then
		return false
	end
	if not self:SpitRewards(stage.rewards) then
		return false
	end
	self.claimed[stage_id] = true
	self:Sync()
	FarmerSay(STRINGS.TY_MAINQUEST_CHAT_CLAIMED)
	self.inst:PushEvent("ty_mainquest_reward_spit", { stage = stage_id })
	print("[ty] mainquest: claimed", stage_id)
	return true
end

function TyMainQuest:DismissQuestFarmer()
	if self.farmer_dismissed then
		return false
	end
	local farmer = TheSim:FindFirstEntityWithTag("ty_quest_farmer")
	if farmer ~= nil and farmer:IsValid() then
		local x, y, z = farmer.Transform:GetWorldPosition()
		local fx = SpawnPrefab("spawn_fx_medium")
		if fx ~= nil then
			fx.Transform:SetPosition(x, y, z)
		end
		farmer:Remove()
	end
	self.farmer_dismissed = true
	self:Sync()
	print("[ty] mainquest: quest farmer dismissed")
	return true
end

function TyMainQuest:OnHouseKitDeployed(data)
	self:SetFlag("place_house")
	self:Evaluate()
	if not self.farmer_dismissed then
		self:DismissQuestFarmer()
	end
end

function TyMainQuest:GetObjectiveText()
	local state = self:GetDisplayState()
	if Defs.HasClaimable(state) then
		return STRINGS.TY_MAINQUEST_OBJ_CLAIM or ""
	end
	if (state.total or 0) <= 0 or (state.done or 0) >= (state.total or 0) then
		return STRINGS.TY_MAINQUEST_OBJ_DONE or ""
	end
	local fmt = STRINGS.TY_MAINQUEST_OBJ_PROGRESS or "Main %d/%d"
	return string.format(fmt, state.done or 0, state.total or 0)
end

function TyMainQuest:OnSave()
	return {
		flags = self.flags,
		ranks = self.ranks,
		claimed = self.claimed,
		farmer_dismissed = self.farmer_dismissed or nil,
		approached = self.approached or nil,
	}
end

function TyMainQuest:OnLoad(data)
	if data == nil then
		return
	end
	if data.flags ~= nil then
		self.flags = data.flags
	end
	if data.ranks ~= nil then
		self.ranks = data.ranks
	end
	if data.claimed ~= nil then
		self.claimed = data.claimed
	end
	self.farmer_dismissed = data.farmer_dismissed == true
	self.approached = data.approached == true

	-- 旧档：开田进度迁到新任务板。已吐过套件的，第一档视为已领。
	if data.till_done then
		self.flags.till = true
	end
	if data.plant_done then
		self.flags.plant = true
	end
	if data.reward_claimed then
		self.claimed.stage_1 = true
	end
	if data.farmer_dismissed then
		self.flags.place_house = true
	end
end

function TyMainQuest:LoadPostPass(newents, data)
	self:Evaluate()
	if self.claimed.stage_1 and not self.farmer_dismissed then
		local farmer = TheSim:FindFirstEntityWithTag("ty_quest_farmer")
		if farmer == nil then
			self.farmer_dismissed = true
			self:Sync()
		end
	end
end

-- 兼容旧调试字段
function TyMainQuest:TryCompleteReward()
	return self:TryClaimStage("stage_1")
end

return TyMainQuest
