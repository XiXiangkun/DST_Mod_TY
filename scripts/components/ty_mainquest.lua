--[[
	全员共享主线（主机）。
	本章：顺天府水田引导 —— 开垦 / 栽种 → 顺天府吐套件；
	场景农夫站桩指导，放置民宅后才消失。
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

local TyMainQuest = Class(function(self, inst)
	assert(TheWorld.ismastersim, "ty_mainquest should not exist on the client!")

	self.inst = inst
	self.till_done = false
	self.plant_done = false
	self.reward_claimed = false
	self.seeds_given = false -- 兼容旧档：现改为地上种子，不再送礼
	self.farmer_dismissed = false
	self.approached = false

	self._on_tilled = function(_, data)
		self:OnPaddyTilled(data)
	end
	self._on_planted = function(_, data)
		self:OnRicePlanted(data)
	end
	self._on_kit_deployed = function(_, data)
		self:OnHouseKitDeployed(data)
	end

	self.inst:ListenForEvent("ty_paddy_tilled", self._on_tilled)
	self.inst:ListenForEvent("ty_rice_planted", self._on_planted)
	self.inst:ListenForEvent("ty_house_kit_deployed", self._on_kit_deployed)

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
	if self.farmer_dismissed or self.reward_claimed then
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
		farmer_dismissed = self.farmer_dismissed,
	})
end

function TyMainQuest:GetFarmerChatterLine()
	if self.farmer_dismissed then
		return nil
	end
	if self.reward_claimed then
		return STRINGS.TY_MAINQUEST_CHAT_CLAIM
			or "Go claim the kit at Shuntian, then place your house."
	end
	if self.plant_done and self.till_done then
		return STRINGS.TY_MAINQUEST_CHAT_CLAIM
			or "Go claim the kit at Shuntian, then place your house."
	end
	if self.till_done and not self.plant_done then
		return STRINGS.TY_MAINQUEST_CHAT_PLANT
			or "Water the paddy if it's dry, then plant the rice seeds."
	end
	return STRINGS.TY_MAINQUEST_CHAT_TILL
		or "Take the plough and watering can. Till, water, then plant rice."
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

	-- 套件预装普通渔夫；场景任务农夫先留下指导
	local resident_prefab = "ty_fisherman"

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
		-- 优先中间槽位 3
		slots = { [3] = resident_prefab },
	})
	kit.Transform:SetPosition(kx, 0, kz)
	if kit.components.inventoryitem ~= nil then
		kit.components.inventoryitem:OnDropped(true)
	end

	self.reward_claimed = true
	self:Sync()
	FarmerSay(STRINGS.TY_MAINQUEST_CHAT_CLAIM
		or "The prefecture left a house kit. Place it to settle.")
	self.inst:PushEvent("ty_mainquest_reward_spit", { kit = kit })
	print("[ty] mainquest: shuntian spat ty_house_kit (farmer stays)")
	return true
end

function TyMainQuest:DismissQuestFarmer()
	if self.farmer_dismissed then
		return false
	end
	local farmer = TheSim:FindFirstEntityWithTag("ty_quest_farmer")
	if farmer ~= nil and farmer:IsValid() then
		local x, y, z = farmer.Transform:GetWorldPosition()
		-- 玩家下线/进出世界那类烟尘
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
	-- 任意宅子套件放下后，若奖励已吐出则送走场景农夫
	if not self.reward_claimed or self.farmer_dismissed then
		return
	end
	self:DismissQuestFarmer()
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
	FarmerSay(STRINGS.TY_MAINQUEST_CHAT_PLANT
		or "Water the dry paddy with the can, then plant rice.")
	self:TryCompleteReward()
end

function TyMainQuest:OnRicePlanted(data)
	if self.plant_done then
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
	-- 先发言引导领奖，再吐套件（农夫不消失）
	FarmerSay(STRINGS.TY_MAINQUEST_CHAT_CLAIM
		or "You can claim your reward at Shuntian Prefecture.")
	self:TryCompleteReward()
end

function TyMainQuest:GetObjectiveText()
	if self.farmer_dismissed then
		return STRINGS.TY_MAINQUEST_OBJ_DONE or ""
	end
	if self.reward_claimed then
		return STRINGS.TY_MAINQUEST_OBJ_PLACE_HOUSE or STRINGS.TY_MAINQUEST_OBJ_CLAIM or ""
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
		farmer_dismissed = self.farmer_dismissed or nil,
		approached = self.approached or nil,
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
	self.farmer_dismissed = data.farmer_dismissed == true
	self.approached = data.approached == true
end

function TyMainQuest:LoadPostPass(newents, data)
	self:Sync()
	if self.till_done and self.plant_done and not self.reward_claimed then
		self.inst:DoTaskInTime(1, function()
			if self.inst:IsValid() then
				self:TryCompleteReward()
			end
		end)
	end
	-- 奖励已领、房子可能已建但农夫还在（旧逻辑残留）→ 若已无场景农夫则只标记
	if self.reward_claimed and not self.farmer_dismissed then
		local farmer = TheSim:FindFirstEntityWithTag("ty_quest_farmer")
		if farmer == nil then
			self.farmer_dismissed = true
			self:Sync()
		end
	end
end

return TyMainQuest
