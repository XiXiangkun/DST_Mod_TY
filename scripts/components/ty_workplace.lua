--[[
	生产建筑用工：
	- 编制持久，直到改派 / 宅子打包卸任
	- NPC 仍按宅子习性在外闲逛，不藏进建筑
	- 仅习性「该出门」时段贡献产量；空闲人口列表排除已派工者
]]

local SLOT_COUNT = 3

local function ClampSlots(n)
	n = math.floor(tonumber(n) or SLOT_COUNT)
	if n < 1 then
		return 1
	elseif n > SLOT_COUNT then
		return SLOT_COUNT
	end
	return n
end

local function GetSchedule(npc)
	if npc ~= nil and npc.ty_schedule == "nocturnal" then
		return "nocturnal"
	end
	return "diurnal"
end

local function ShouldBeOnDuty(npc)
	if npc == nil or not npc:IsValid() then
		return false
	end
	-- 在宅内过夜时不算出勤
	if npc._ty_house ~= nil and npc.parent == npc._ty_house then
		return false
	end
	local isday = TheWorld.state.isday == true
	if GetSchedule(npc) == "nocturnal" then
		return not isday
	end
	return isday
end

local function GetWorkRate(npc)
	if npc == nil then
		return 0
	end
	local rate = tonumber(npc.ty_work_rate)
	if rate == nil or rate <= 0 then
		rate = TUNING.TY_NPC_WORK_RATE_DEFAULT or 1
	end
	return rate
end

local TyWorkplace = Class(function(self, inst)
	self.inst = inst
	self.max_slots = ClampSlots(TUNING.TY_WORKPLACE_MAX_WORKERS or SLOT_COUNT)
	self.slots = {}
	for i = 1, SLOT_COUNT do
		self.slots[i] = nil
	end
	self.progress = 0

	self._on_npc_removed = function(npc)
		self:OnWorkerRemoved(npc)
	end

	self.inst:WatchWorldState("isday", function()
		self:SyncAttendance()
	end)

	self.inst:DoPeriodicTask(1, function()
		if self.inst:IsValid() then
			self:TickProduction(1)
		end
	end)

	self.inst:DoTaskInTime(0, function()
		if self.inst:IsValid() then
			self:SyncAttendance()
			self:SyncNet()
		end
	end)
end)

function TyWorkplace:GetMaxSlots()
	return self.max_slots
end

function TyWorkplace:GetWorker(slot)
	slot = math.floor(tonumber(slot) or 0)
	if slot < 1 or slot > self.max_slots then
		return nil
	end
	local npc = self.slots[slot]
	if npc ~= nil and not npc:IsValid() then
		self.slots[slot] = nil
		return nil
	end
	return npc
end

function TyWorkplace:FindSlotOf(npc)
	if npc == nil then
		return nil
	end
	for i = 1, self.max_slots do
		if self.slots[i] == npc then
			return i
		end
	end
	return nil
end

function TyWorkplace:FindEmptySlot()
	for i = 1, self.max_slots do
		if self:GetWorker(i) == nil then
			return i
		end
	end
	return nil
end

function TyWorkplace:CountWorkers()
	local n = 0
	for i = 1, self.max_slots do
		if self:GetWorker(i) ~= nil then
			n = n + 1
		end
	end
	return n
end

function TyWorkplace:CountOnDuty()
	local n = 0
	for i = 1, self.max_slots do
		local npc = self:GetWorker(i)
		if npc ~= nil and ShouldBeOnDuty(npc) then
			n = n + 1
		end
	end
	return n
end

function TyWorkplace:IsProducing()
	return self:CountOnDuty() > 0
end

function TyWorkplace:SyncNet()
	if self.inst._ty_wp_slots ~= nil then
		local parts = {}
		for i = 1, self.max_slots do
			local npc = self:GetWorker(i)
			parts[i] = (npc ~= nil and npc.prefab) or ""
		end
		self.inst._ty_wp_slots:set(table.concat(parts, ";"))
	end
	if self.inst._ty_wp_count ~= nil then
		self.inst._ty_wp_count:set(self:CountWorkers())
	end
	if self.inst._ty_wp_onduty ~= nil then
		self.inst._ty_wp_onduty:set(self:CountOnDuty())
	end
	if self.inst._ty_wp_progress ~= nil then
		local p = math.floor((self.progress or 0) * 100 + 0.5)
		if p < 0 then
			p = 0
		elseif p > 100 then
			p = 100
		end
		self.inst._ty_wp_progress:set(p)
	end
end

function TyWorkplace:TakeOwnership(npc)
	if npc == nil or not npc:IsValid() then
		return
	end
	npc.persists = true
	npc:AddTag("ty_wp_assigned")
	npc._ty_workplace = self.inst
	self.inst:ListenForEvent("onremove", self._on_npc_removed, npc)
	self.inst:ListenForEvent("death", self._on_npc_removed, npc)
end

function TyWorkplace:ReleaseOwnership(npc)
	if npc == nil then
		return
	end
	self.inst:RemoveEventCallback("onremove", self._on_npc_removed, npc)
	self.inst:RemoveEventCallback("death", self._on_npc_removed, npc)
	if npc:IsValid() then
		npc:RemoveTag("ty_wp_assigned")
		npc._ty_workplace = nil
	end
end

-- 不再把 NPC 藏进建筑；只刷新出勤计数给 UI
function TyWorkplace:SyncAttendance()
	self:SyncNet()
	self.inst:PushEvent("ty_workplace_attendance")
end

function TyWorkplace:Assign(npc, slot)
	if npc == nil or not npc:IsValid() then
		return false, "invalid_npc"
	end
	if not npc:HasTag("ty_npc") then
		return false, "not_ty_npc"
	end
	if npc._ty_workplace ~= nil and npc._ty_workplace ~= self.inst then
		return false, "busy"
	end
	if self:FindSlotOf(npc) ~= nil then
		return false, "already"
	end
	if npc._ty_house == nil or not npc._ty_house:IsValid() then
		return false, "no_house"
	end

	slot = slot ~= nil and math.floor(tonumber(slot) or 0) or self:FindEmptySlot()
	if slot == nil then
		return false, "full"
	end
	if slot < 1 or slot > self.max_slots then
		return false, "bad_slot"
	end
	if self:GetWorker(slot) ~= nil then
		return false, "slot_occupied"
	end

	self.slots[slot] = npc
	self:TakeOwnership(npc)
	self:SyncAttendance()
	self.inst:PushEvent("ty_workplace_assigned", { slot = slot, npc = npc })
	if TheWorld ~= nil then
		TheWorld:PushEvent("ty_workplace_assigned", { farm = self.inst, slot = slot, npc = npc })
	end
	return true
end

function TyWorkplace:Unassign(slot_or_npc, keep_npc)
	local slot = slot_or_npc
	local npc = nil
	if type(slot_or_npc) ~= "number" then
		npc = slot_or_npc
		slot = self:FindSlotOf(npc)
	else
		slot = math.floor(tonumber(slot) or 0)
		npc = self:GetWorker(slot)
	end
	if slot == nil or npc == nil then
		return false
	end

	self.slots[slot] = nil
	self:ReleaseOwnership(npc)
	self:SyncNet()
	self.inst:PushEvent("ty_workplace_unassigned", { slot = slot })
	return true
end

function TyWorkplace:UnassignNpc(npc)
	if npc == nil then
		return false
	end
	return self:Unassign(npc)
end

function TyWorkplace:OnWorkerRemoved(npc)
	local slot = self:FindSlotOf(npc)
	if slot == nil then
		return
	end
	self.slots[slot] = nil
	if npc ~= nil then
		npc._ty_workplace = nil
		if npc:IsValid() then
			npc:RemoveTag("ty_wp_assigned")
		end
	end
	self:SyncNet()
end

function TyWorkplace:GetOnDutyWorkRate()
	local sum = 0
	for i = 1, self.max_slots do
		local npc = self:GetWorker(i)
		if npc ~= nil and ShouldBeOnDuty(npc) then
			sum = sum + GetWorkRate(npc)
		end
	end
	return sum
end

function TyWorkplace:TickProduction(dt)
	if self.inst._harvestable ~= nil and self.inst._harvestable:value() then
		return
	end
	if self:CountWorkers() <= 0 then
		return
	end

	local rate = self:GetOnDutyWorkRate()
	if rate <= 0 then
		self:SyncNet()
		return
	end

	local day = TUNING.TOTAL_DAY_TIME or 480
	local base = TUNING.TY_WORKPLACE_PROGRESS_PER_DAY or 0.5
	self.progress = (self.progress or 0) + dt * base * rate / day
	if self.progress >= 1 then
		self.progress = 0
		if self.inst.SetWorkplaceHarvestable ~= nil then
			self.inst:SetWorkplaceHarvestable(true)
		end
	end
	self:SyncNet()
end

function TyWorkplace:OnSave()
	local data = {
		progress = self.progress,
		slots = {},
	}
	local references = {}
	for i = 1, self.max_slots do
		local npc = self:GetWorker(i)
		if npc ~= nil then
			table.insert(references, npc.GUID)
			data.slots[i] = npc.GUID
		end
	end
	return data, references
end

function TyWorkplace:OnLoad(data)
	if data == nil then
		return
	end
	self.progress = tonumber(data.progress) or 0
	-- GUID 槽位留给 LoadPostPass
	self._load_slots = data.slots
end

function TyWorkplace:LoadPostPass(newents, data)
	local slots = (data ~= nil and data.slots) or self._load_slots
	self._load_slots = nil
	if data ~= nil and data.progress ~= nil then
		self.progress = tonumber(data.progress) or self.progress or 0
	end
	if slots ~= nil then
		for i = 1, self.max_slots do
			local guid = slots[i]
			if guid ~= nil and newents[guid] ~= nil then
				local npc = newents[guid].entity
				if npc ~= nil then
					self.slots[i] = npc
					self:TakeOwnership(npc)
				end
			end
		end
	end
	self.inst:DoTaskInTime(0, function()
		if self.inst:IsValid() then
			self:SyncAttendance()
			self:SyncNet()
		end
	end)
end

function TyWorkplace:OnRemoveFromEntity()
	for i = 1, self.max_slots do
		local npc = self.slots[i]
		if npc ~= nil then
			self:ReleaseOwnership(npc)
			self.slots[i] = nil
		end
	end
end

function TyWorkplace.GetIdlePopulation()
	local list = {}
	for _, ent in pairs(Ents) do
		if ent ~= nil
			and ent:IsValid()
			and ent:HasTag("ty_house")
			and ent.components.ty_house_residents ~= nil then
			local residents = ent.components.ty_house_residents
			for i = 1, residents:GetSlotCount() do
				local npc = residents:GetResident(i)
				if npc ~= nil and npc:IsValid() and npc._ty_workplace == nil then
					table.insert(list, npc)
				end
			end
		end
	end
	return list
end

TyWorkplace.SLOT_COUNT = SLOT_COUNT

return TyWorkplace
