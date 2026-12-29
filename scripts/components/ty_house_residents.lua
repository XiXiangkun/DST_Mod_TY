--[[
	通用宅多居民组件
	- 等级 1~5；槽位解锁：L1={1,3} L2=+2 L3=+4 L4/L5=全 5
	- 建造后空房；入住由外部 Assign
	- 习性读 NPC.ty_schedule："diurnal"（昼出）/ "nocturnal"（夜出）
]]

local SLOT_COUNT = 5

local LEVEL_UNLOCKED_SLOTS = {
	[1] = { [1] = true, [3] = true },
	[2] = { [1] = true, [2] = true, [3] = true },
	[3] = { [1] = true, [2] = true, [3] = true, [4] = true },
	[4] = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true },
	[5] = { [1] = true, [2] = true, [3] = true, [4] = true, [5] = true },
}

-- 入住优先：中间 → 两侧（3, 2, 4, 1, 5）
local ASSIGN_SLOT_ORDER = { 3, 2, 4, 1, 5 }

local function ClampLevel(level)
	level = math.floor(tonumber(level) or 1)
	if level < 1 then
		return 1
	elseif level > 5 then
		return 5
	end
	return level
end

local function GetSchedule(npc)
	if npc == nil then
		return "diurnal"
	end
	local s = npc.ty_schedule
	if s == "nocturnal" then
		return "nocturnal"
	end
	return "diurnal"
end

local function ShouldBeOutside(npc, isday)
	if GetSchedule(npc) == "nocturnal" then
		return not isday
	end
	return isday
end

local function NoHoles(pt)
	return not TheWorld.Map:IsPointNearHole(pt)
end

local TyHouseResidents = Class(function(self, inst)
	self.inst = inst
	self.level = 1
	-- slots[i] = npc entity or nil
	self.slots = {}
	for i = 1, SLOT_COUNT do
		self.slots[i] = nil
	end

	self._on_npc_removed = function(npc)
		self:OnResidentRemoved(npc)
	end
	self._on_npc_killed = function(npc)
		self:OnResidentRemoved(npc)
	end

	self.inst:WatchWorldState("isday", function()
		self:SyncSchedules()
	end)

	self.inst:DoTaskInTime(0, function()
		if self.inst:IsValid() then
			self:SyncSchedules()
			self:SyncNet()
		end
	end)
end)

function TyHouseResidents:GetSlotCount()
	return SLOT_COUNT
end

function TyHouseResidents:GetLevel()
	return self.level
end

function TyHouseResidents:GetUnlockedSlotMap(level)
	return LEVEL_UNLOCKED_SLOTS[ClampLevel(level or self.level)] or LEVEL_UNLOCKED_SLOTS[1]
end

function TyHouseResidents:IsSlotUnlocked(slot, level)
	slot = math.floor(tonumber(slot) or 0)
	local map = self:GetUnlockedSlotMap(level)
	return map[slot] == true
end

function TyHouseResidents:GetResident(slot)
	slot = math.floor(tonumber(slot) or 0)
	if slot < 1 or slot > SLOT_COUNT then
		return nil
	end
	local npc = self.slots[slot]
	if npc ~= nil and not npc:IsValid() then
		self.slots[slot] = nil
		return nil
	end
	return npc
end

function TyHouseResidents:IsResidentHome(npc)
	return npc ~= nil and npc:IsValid() and npc.parent == self.inst
end

function TyHouseResidents:FindSlotOf(npc)
	if npc == nil then
		return nil
	end
	for i = 1, SLOT_COUNT do
		if self.slots[i] == npc then
			return i
		end
	end
	return nil
end

function TyHouseResidents:FindFirstEmptyUnlockedSlot()
	for _, i in ipairs(ASSIGN_SLOT_ORDER) do
		if self:IsSlotUnlocked(i) and self:GetResident(i) == nil then
			return i
		end
	end
	return nil
end

function TyHouseResidents:CountResidents()
	local n = 0
	for i = 1, SLOT_COUNT do
		if self:GetResident(i) ~= nil then
			n = n + 1
		end
	end
	return n
end

function TyHouseResidents:SyncNet()
	if self.inst._ty_house_level ~= nil then
		self.inst._ty_house_level:set(self.level)
	end
	if self.inst._ty_house_slots ~= nil then
		local parts = {}
		for i = 1, SLOT_COUNT do
			local npc = self:GetResident(i)
			parts[i] = (npc ~= nil and npc.prefab) or ""
		end
		self.inst._ty_house_slots:set(table.concat(parts, ";"))
	end
end

function TyHouseResidents:SetLevel(level)
	local next_level = ClampLevel(level)
	if next_level == self.level then
		self:SyncNet()
		return self.level
	end
	self.level = next_level

	-- 降级时赶走不再解锁的槽
	for i = 1, SLOT_COUNT do
		if not self:IsSlotUnlocked(i) then
			local npc = self:GetResident(i)
			if npc ~= nil then
				self:Unassign(i, true)
			end
		end
	end

	self:SyncSchedules()
	self:SyncNet()
	self.inst:PushEvent("ty_house_level_changed", self.level)
	return self.level
end

function TyHouseResidents:Upgrade(delta)
	delta = math.floor(tonumber(delta) or 1)
	return self:SetLevel(self.level + delta)
end

function TyHouseResidents:TakeOwnership(npc)
	if npc == nil or not npc:IsValid() then
		return
	end
	npc.persists = true
	self.inst:ListenForEvent("onremove", self._on_npc_removed, npc)
	self.inst:ListenForEvent("death", self._on_npc_killed, npc)
	if npc.components.knownlocations ~= nil then
		npc.components.knownlocations:RememberLocation("home", self.inst:GetPosition())
	end
	if npc.components.homeseeker == nil then
		npc:AddComponent("homeseeker")
	end
	npc.components.homeseeker:SetHome(self.inst)
	npc._ty_house = self.inst
end

function TyHouseResidents:ReleaseOwnership(npc)
	if npc == nil then
		return
	end
	self.inst:RemoveEventCallback("onremove", self._on_npc_removed, npc)
	self.inst:RemoveEventCallback("death", self._on_npc_killed, npc)
	if npc:IsValid() then
		if npc.components.homeseeker ~= nil then
			npc:RemoveComponent("homeseeker")
		end
		npc._ty_house = nil
	end
end

function TyHouseResidents:PutInside(npc)
	if npc == nil or not npc:IsValid() then
		return false
	end
	if npc.parent == self.inst then
		return true
	end
	if npc.parent ~= nil then
		npc.parent:RemoveChild(npc)
	end
	self.inst:AddChild(npc)
	npc.Transform:SetPosition(0, 0, 0)
	npc:RemoveFromScene()
	if npc.components.locomotor ~= nil then
		npc.components.locomotor:Stop()
	end
	if npc.components.burnable ~= nil and npc.components.burnable:IsBurning() then
		npc.components.burnable:Extinguish()
	end
	-- 在屋内时去掉 homeseeker，出门再挂上（对齐官方 spawner）
	if npc.components.homeseeker ~= nil then
		npc:RemoveComponent("homeseeker")
	end
	self.inst:PushEvent("ty_house_resident_home", npc)
	return true
end

function TyHouseResidents:GoHome(npc)
	if self:FindSlotOf(npc) == nil then
		return false
	end
	return self:PutInside(npc)
end

function TyHouseResidents:PutOutside(npc)
	if npc == nil or not npc:IsValid() then
		return false
	end
	if npc.parent == self.inst then
		self.inst:RemoveChild(npc)
	end
	npc:ReturnToScene()

	local x, y, z = self.inst.Transform:GetWorldPosition()
	y = 0
	local rad = 0.5 + self.inst:GetPhysicsRadius(0) + npc:GetPhysicsRadius(0)
	local start_angle = TWOPI * math.random()
	local offset = FindWalkableOffset(
		Vector3(x, 0, z),
		start_angle,
		rad,
		8,
		false,
		true,
		NoHoles,
		false,
		false
	)
	if offset == nil then
		x = x + rad * math.cos(start_angle)
		z = z - rad * math.sin(start_angle)
	else
		x = x + offset.x
		z = z + offset.z
	end
	if npc.Physics ~= nil then
		npc.Physics:Teleport(x, y, z)
	else
		npc.Transform:SetPosition(x, y, z)
	end

	self:TakeOwnership(npc)
	self.inst:PushEvent("ty_house_resident_out", npc)
	return true
end

function TyHouseResidents:Assign(npc, slot)
	if npc == nil or not npc:IsValid() then
		return false, "invalid_npc"
	end
	if not npc:HasTag("ty_npc") then
		return false, "not_ty_npc"
	end

	slot = slot ~= nil and math.floor(tonumber(slot) or 0) or self:FindFirstEmptyUnlockedSlot()
	if slot == nil then
		return false, "no_empty_slot"
	end
	if slot < 1 or slot > SLOT_COUNT then
		return false, "bad_slot"
	end
	if not self:IsSlotUnlocked(slot) then
		return false, "slot_locked"
	end
	if self:GetResident(slot) ~= nil then
		return false, "slot_occupied"
	end
	if self:FindSlotOf(npc) ~= nil then
		return false, "already_resident"
	end

	self.slots[slot] = npc
	self:TakeOwnership(npc)

	local isday = TheWorld.state.isday
	if ShouldBeOutside(npc, isday) then
		self:PutOutside(npc)
	else
		self:PutInside(npc)
	end

	self:SyncNet()
	self.inst:PushEvent("ty_house_assigned", { slot = slot, npc = npc })
	if TheWorld ~= nil then
		TheWorld:PushEvent("ty_house_assigned", { house = self.inst, slot = slot, npc = npc })
	end
	return true
end

function TyHouseResidents:Unassign(slot, remove_npc)
	slot = math.floor(tonumber(slot) or 0)
	local npc = self:GetResident(slot)
	if npc == nil then
		return false
	end

	-- 先从生产建筑卸任，避免幽灵工人
	if npc:IsValid() and npc._ty_workplace ~= nil and npc._ty_workplace:IsValid() then
		local wp = npc._ty_workplace.components.ty_workplace
		if wp ~= nil then
			wp:UnassignNpc(npc)
		end
	end

	self.slots[slot] = nil
	self:ReleaseOwnership(npc)

	if npc:IsValid() then
		if npc.parent == self.inst then
			self.inst:RemoveChild(npc)
			npc:ReturnToScene()
			local x, y, z = self.inst.Transform:GetWorldPosition()
			npc.Transform:SetPosition(x, y, z)
		elseif npc.parent ~= nil and npc._ty_at_work then
			npc.parent:RemoveChild(npc)
			npc:ReturnToScene()
		end
		if remove_npc then
			npc:Remove()
		end
	end

	self:SyncNet()
	self.inst:PushEvent("ty_house_unassigned", { slot = slot })
	return true
end

function TyHouseResidents:OnResidentRemoved(npc)
	local slot = self:FindSlotOf(npc)
	if slot == nil then
		return
	end
	self.slots[slot] = nil
	self:ReleaseOwnership(npc)
	self:SyncNet()
end

function TyHouseResidents:SyncSchedules()
	local isday = TheWorld.state.isday == true
	for i = 1, SLOT_COUNT do
		local npc = self:GetResident(i)
		if npc ~= nil then
			-- 派工只占编制，人仍按宅子习性出门闲逛
			local want_out = ShouldBeOutside(npc, isday)
			local is_home = self:IsResidentHome(npc)
			if want_out and is_home then
				self:PutOutside(npc)
			elseif not want_out and not is_home then
				self:PutInside(npc)
			end
		end
	end
end

function TyHouseResidents:HasAnyoneHome()
	for i = 1, SLOT_COUNT do
		local npc = self:GetResident(i)
		if npc ~= nil and self:IsResidentHome(npc) then
			return true
		end
	end
	return false
end

-- 打包用：等级 + 各槽 prefab；并清掉场上住户实体
function TyHouseResidents:ExportSnapshot()
	local data = {
		level = self.level,
		slots = {},
	}
	for i = 1, SLOT_COUNT do
		local npc = self:GetResident(i)
		if npc ~= nil then
			data.slots[i] = npc.prefab
			self:Unassign(i, true)
		end
	end
	return data
end

-- 展开用：按快照刷回住户（Assign 会按习性放出）
function TyHouseResidents:ImportSnapshot(data)
	if data == nil then
		return
	end
	self:SetLevel(data.level or 1)
	local slots = data.slots or {}
	-- 兼容数组/哈希两种存法
	for i = 1, SLOT_COUNT do
		local prefab = slots[i] or slots[tostring(i)]
		if type(prefab) == "string" and prefab ~= "" and self:IsSlotUnlocked(i) and self:GetResident(i) == nil then
			local npc = SpawnPrefab(prefab)
			if npc ~= nil then
				local ok = self:Assign(npc, i)
				if not ok and npc:IsValid() then
					npc:Remove()
				end
			end
		end
	end
	self:SyncNet()
	-- 延后 dual sync，确保客户端 net 收到住户列表
	self.inst:DoTaskInTime(0, function()
		if self.inst:IsValid() then
			self:SyncNet()
		end
	end)
end

function TyHouseResidents:OnRemoveFromEntity()
	for i = 1, SLOT_COUNT do
		local npc = self.slots[i]
		if npc ~= nil then
			self:ReleaseOwnership(npc)
			if npc:IsValid() then
				if npc.parent == self.inst then
					self.inst:RemoveChild(npc)
					npc:ReturnToScene()
				end
				npc:Remove()
			end
			self.slots[i] = nil
		end
	end
end

function TyHouseResidents:OnSave()
	local data = {
		level = self.level,
		slots = {},
	}
	local references = {}
	for i = 1, SLOT_COUNT do
		local npc = self:GetResident(i)
		if npc ~= nil then
			table.insert(references, npc.GUID)
			data.slots[i] = npc.GUID
		end
	end
	return data, references
end

function TyHouseResidents:LoadPostPass(newents, data)
	if data == nil then
		return
	end
	self.level = ClampLevel(data.level)
	if data.slots ~= nil then
		for i = 1, SLOT_COUNT do
			local guid = data.slots[i]
			if guid ~= nil and newents[guid] ~= nil then
				local npc = newents[guid].entity
				if npc ~= nil then
					self.slots[i] = npc
					self:TakeOwnership(npc)
					-- 存档时若在屋内，保持父子关系由引擎恢复；统一再同步作息
				end
			end
		end
	end
	self.inst:DoTaskInTime(0, function()
		if self.inst:IsValid() then
			self:SyncSchedules()
			self:SyncNet()
		end
	end)
end

TyHouseResidents.SLOT_COUNT = SLOT_COUNT
TyHouseResidents.LEVEL_UNLOCKED_SLOTS = LEVEL_UNLOCKED_SLOTS
TyHouseResidents.ASSIGN_SLOT_ORDER = ASSIGN_SLOT_ORDER

return TyHouseResidents
