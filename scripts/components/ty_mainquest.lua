--[[
	全员共享主线（主机）。
	本章：顺天府水田引导 —— 开垦 / 栽种 → 顺天府吐出宅子套件。
]]

local QUEST_RADIUS = nil

local function GetRadius()
	if QUEST_RADIUS == nil then
		QUEST_RADIUS = TUNING.TY_MAINQUEST_RADIUS or 16
	end
	return QUEST_RADIUS
end

local function DistSqToXZ(ax, az, bx, bz)
	local dx = ax - bx
	local dz = az - bz
	return dx * dx + dz * dz
end

local TyMainQuest = Class(function(self, inst)
	assert(TheWorld.ismastersim, "ty_mainquest should not exist on the client!")

	self.inst = inst
	self.till_done = false
	self.plant_done = false
	self.reward_claimed = false
	self.seeds_given = false

	self._on_tilled = function(_, data)
		self:OnPaddyTilled(data)
	end
	self._on_planted = function(_, data)
		self:OnRicePlanted(data)
	end

	self.inst:ListenForEvent("ty_paddy_tilled", self._on_tilled)
	self.inst:ListenForEvent("ty_rice_planted", self._on_planted)

	self.inst:DoTaskInTime(0, function()
		if self.inst:IsValid() then
			self:Sync()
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

function TyMainQuest:Sync()
	local netinst = TheWorld ~= nil and TheWorld.net or nil
	local stage = 0
	if self.reward_claimed then
		stage = 3
	elseif self.till_done and self.plant_done then
		stage = 2
	elseif self.till_done or self.plant_done then
		stage = 1
	end

	if netinst ~= nil then
		if netinst._ty_mq_till ~= nil then
			netinst._ty_mq_till:set(self.till_done == true)
		end
		if netinst._ty_mq_plant ~= nil then
			netinst._ty_mq_plant:set(self.plant_done == true)
		end
		if netinst._ty_mq_reward ~= nil then
			netinst._ty_mq_reward:set(self.reward_claimed == true)
		end
		if netinst._ty_mq_stage ~= nil then
			netinst._ty_mq_stage:set(stage)
		end
	end

	self.inst:PushEvent("ty_mainquest_changed", {
		till_done = self.till_done,
		plant_done = self.plant_done,
		reward_claimed = self.reward_claimed,
	})
end

function TyMainQuest:TryCompleteReward()
	if self.reward_claimed or not self.till_done or not self.plant_done then
		return false
	end
	return self:SpitHouseKit()
end

function TyMainQuest:SpitHouseKit()
	if self.reward_claimed then
		return false
	end

	local residence = TheSim:FindFirstEntityWithTag("ty_residence_shuntian")
	if residence == nil or not residence:IsValid() then
		print("[ty] mainquest: no shuntian to spit kit")
		return false
	end

	local farmer = TheSim:FindFirstEntityWithTag("ty_quest_farmer")
	local resident_prefab = "ty_fisherman"
	if farmer ~= nil and farmer:IsValid() then
		-- 入住用普通渔夫占位；场景任务体移除
		if farmer.prefab == "ty_quest_farmer" then
			resident_prefab = "ty_fisherman"
		else
			resident_prefab = farmer.prefab
		end
		farmer:Remove()
	end

	local x, y, z = residence.Transform:GetWorldPosition()
	local angle = math.random() * TWOPI
	local dist = 2.5 + math.random() * 1.5
	local kx = x + math.cos(angle) * dist
	local kz = z - math.sin(angle) * dist

	local kit = SpawnPrefab("ty_house_kit")
	if kit == nil then
		return false
	end
	kit:SetKitData({
		level = 1,
		slots = { [1] = resident_prefab },
	})
	kit.Transform:SetPosition(kx, 0, kz)
	if kit.components.inventoryitem ~= nil then
		kit.components.inventoryitem:OnDropped(true)
	end

	self.reward_claimed = true
	self:Sync()
	self.inst:PushEvent("ty_mainquest_reward_spit", { kit = kit })
	print("[ty] mainquest: shuntian spat ty_house_kit")
	return true
end

function TyMainQuest:OnPaddyTilled(data)
	if self.till_done or self.reward_claimed then
		return
	end
	local x = data ~= nil and data.x or nil
	local z = data ~= nil and data.z or nil
	if x == nil or z == nil then
		if data ~= nil and data.tx ~= nil and data.ty ~= nil and TheWorld.Map ~= nil then
			x, _, z = TheWorld.Map:GetTileCenterPoint(data.tx, data.ty)
		end
	end
	if x == nil or z == nil then
		return
	end
	if not self:IsNearAnchor(x, z) then
		return
	end
	self.till_done = true
	self:Sync()
	self:TryCompleteReward()
end

function TyMainQuest:OnRicePlanted(data)
	if self.plant_done or self.reward_claimed then
		return
	end
	local x = data ~= nil and data.x or nil
	local z = data ~= nil and data.z or nil
	if x == nil or z == nil then
		return
	end
	if not self:IsNearAnchor(x, z) then
		return
	end
	self.plant_done = true
	self:Sync()
	self:TryCompleteReward()
end

function TyMainQuest:TryGiveStarterSeeds(player)
	if self.seeds_given or player == nil or not player:IsValid() then
		return false
	end
	if player.components.inventory == nil then
		return false
	end
	for _ = 1, 3 do
		local seed = SpawnPrefab("ty_rice_seeds_1")
		if seed ~= nil then
			player.components.inventory:GiveItem(seed)
		end
	end
	self.seeds_given = true
	if player.components.talker ~= nil then
		player.components.talker:Say(STRINGS.TY_MAINQUEST_SEED_GIFT or "Take these rice seeds.")
	end
	local farmer = TheSim:FindFirstEntityWithTag("ty_quest_farmer")
	if farmer ~= nil and farmer.components.talker ~= nil then
		farmer.components.talker:Say(STRINGS.TY_MAINQUEST_ASK_TILL or "Please till a paddy and plant rice nearby.")
	end
	self:Sync()
	return true
end

function TyMainQuest:GetObjectiveText()
	if self.reward_claimed then
		return STRINGS.TY_MAINQUEST_OBJ_DONE or ""
	end
	if not self.till_done then
		return STRINGS.TY_MAINQUEST_OBJ_TILL or ""
	end
	if not self.plant_done then
		return STRINGS.TY_MAINQUEST_OBJ_PLANT or ""
	end
	return STRINGS.TY_MAINQUEST_OBJ_CLAIM or ""
end

function TyMainQuest:OnSave()
	return {
		till_done = self.till_done or nil,
		plant_done = self.plant_done or nil,
		reward_claimed = self.reward_claimed or nil,
		seeds_given = self.seeds_given or nil,
	}
end

function TyMainQuest:OnLoad(data)
	if data == nil then
		return
	end
	self.till_done = data.till_done == true
	self.plant_done = data.plant_done == true
	self.reward_claimed = data.reward_claimed == true
	self.seeds_given = data.seeds_given == true
end

function TyMainQuest:LoadPostPass(newents, data)
	self:Sync()
	-- 两节点已完成但奖励未吐（例如当时没有顺天府）→ 再试一次
	if self.till_done and self.plant_done and not self.reward_claimed then
		self.inst:DoTaskInTime(1, function()
			if self.inst:IsValid() then
				self:TryCompleteReward()
			end
		end)
	end
end

return TyMainQuest
