--[[
	NPC（日出游荡、夜晚回家）
	共用角色骨架；各 NPC 用 MakeNPC 配置动画、语速与 brain/SG。
	后期加独特功能时，改对应条目的 brain/sg，或补 master_postinit。
]]

-- 官方图鉴问号：本地显示在求助农夫头顶，农夫离开时一起移除
local function SpawnQuestMarker(inst)
	if TheNet:IsDedicated() or inst._ty_quest_marker ~= nil then
		return
	end

	local marker = CreateEntity()
	marker.entity:AddTransform()
	marker.entity:AddAnimState()
	marker.entity:AddFollower()
	marker.entity:SetCanSleep(false)

	marker:AddTag("FX")
	marker:AddTag("NOCLICK")
	marker:AddTag("CLASSIFIED")
	marker.persists = false

	marker.AnimState:SetBank("poi_marker")
	marker.AnimState:SetBuild("poi_marker")
	marker.AnimState:PlayAnimation("idle", true)
	marker.AnimState:SetFinalOffset(3)

	local scale = 2.2
	marker.Transform:SetScale(scale, scale, scale)
	-- headbase 跟随头部；负 Y 向上，单位为动画像素
	marker.Follower:FollowSymbol(inst.GUID, "headbase", 0, -260, 0)

	inst._ty_quest_marker = marker
	inst:ListenForEvent("onremove", function()
		if marker:IsValid() then
			marker:Remove()
		end
		inst._ty_quest_marker = nil
	end)
end

local function MakeNPC(def)
	local assets = def.assets or {}

	local function fn()
		local inst = CreateEntity()

		inst.entity:AddTransform()
		inst.entity:AddAnimState()
		inst.entity:AddSoundEmitter()
		inst.entity:AddDynamicShadow()
		inst.entity:AddNetwork()

		MakeCharacterPhysics(inst, 50, .5)

		inst.DynamicShadow:SetSize(1.5, .75)
		inst.Transform:SetFourFaced()

		inst.AnimState:SetBank(def.bank)
		inst.AnimState:SetBuild(def.build)
		inst.AnimState:PlayAnimation("idle_loop", true)
		local hides = def.hide or {}
		for i = 1, #hides do
			inst.AnimState:Hide(hides[i])
		end
		local shows = def.show or {}
		for i = 1, #shows do
			inst.AnimState:Show(shows[i])
		end

		inst:AddTag("ty_npc")
		inst:AddTag(def.tag or def.name)
		inst:AddTag("notarget")
		local extratags = def.tags or {}
		for i = 1, #extratags do
			inst:AddTag(extratags[i])
		end

		inst:AddComponent("talker")
		inst.components.talker.fontsize = 35
		inst.components.talker.font = TALKINGFONT
		inst.components.talker.offset = Vector3(0, -400, 0)
		inst.components.talker:MakeChatter()

		inst.entity:SetPristine()

		-- 雨天显示层（如斗笠/雨披）：客户端也要跟世界天气同步
		if def.rain_show ~= nil then
			local symbols = def.rain_show
			local function SyncRainLayers(inst, israining)
				for i = 1, #symbols do
					if israining then
						inst.AnimState:Show(symbols[i])
					else
						inst.AnimState:Hide(symbols[i])
					end
				end
			end
			SyncRainLayers(inst, TheWorld.state.israining)
			inst:WatchWorldState("israining", SyncRainLayers)
		end

		if def.quest_marker then
			inst:DoTaskInTime(0, SpawnQuestMarker)
		end

		if not TheWorld.ismastersim then
			return inst
		end

		inst:AddComponent("locomotor")
		inst.components.locomotor.walkspeed = def.walkspeed
		inst.components.locomotor.runspeed = def.runspeed
		inst.components.locomotor:SetAllowPlatformHopping(false)

		inst:AddComponent("knownlocations")
		inst:AddComponent("inspectable")

		-- diurnal=昼出夜归 / nocturnal=夜出昼归；宅子只读此字段
		inst.ty_schedule = def.schedule or "diurnal"

		inst:SetStateGraph(def.sg)
		inst:SetBrain(require(def.brain))

		if def.master_postinit ~= nil then
			def.master_postinit(inst)
		end

		return inst
	end

	return Prefab(def.name, fn, assets)
end

return MakeNPC({
	-- 玩家骨架渔夫（wilson bank + ty_w_fisherman build）
	name = "ty_fisherman",
	tag = "ty_fisherman",
	bank = "wilson",
	build = "ty_w_fisherman",
	schedule = "diurnal",
	hide = {
		"ARM_carry",
		"HAT",
		"HAIR_HAT",
		"HEAD_HAT",
		"HEAD_HAT_NOHELM",
		"HEAD_HAT_HELM",
		"swap_object",
		"swap_hat",
		"beard",
		"hairpigtails",
		"HAIR_pigtails",
	},
	show = { "ARM_normal", "HEAD" },
	assets = {
		Asset("ANIM", "anim/ty_w_fisherman.zip"),
	},
	walkspeed = TUNING.TY_FISHERMAN_WALK_SPEED,
	runspeed = TUNING.TY_FISHERMAN_RUN_SPEED,
	sg = "SGty_fisherman",
	brain = "brains/ty_fishermanbrain",
}),
MakeNPC({
	name = "ty_farmwife",
	tag = "ty_farmwife",
	bank = "ty_npc_farmer_2_bank",
	build = "ty_npc_farmer_2_build",
	schedule = "diurnal",
	hide = { "swap_hat", "swap_object", "arm_carry" },
	assets = {
		Asset("ANIM", "anim/ty_npc_farmer_2_build.zip"),
		Asset("ANIM", "anim/ty_npc_farmer_2_bank.zip"),
	},
	walkspeed = TUNING.TY_FARMWIFE_WALK_SPEED,
	runspeed = TUNING.TY_FARMWIFE_RUN_SPEED,
	sg = "SGty_farmwife",
	brain = "brains/ty_farmwifebrain",
}),
-- 顺天府主线占位农夫（暂用渔夫外观）
MakeNPC({
	name = "ty_quest_farmer",
	tag = "ty_quest_farmer",
	tags = { "ty_fisherman" },
	bank = "wilson",
	build = "ty_w_fisherman",
	schedule = "diurnal",
	hide = {
		"ARM_carry",
		"HAT",
		"HAIR_HAT",
		"HEAD_HAT",
		"HEAD_HAT_NOHELM",
		"HEAD_HAT_HELM",
		"swap_object",
		"swap_hat",
		"beard",
		"hairpigtails",
		"HAIR_pigtails",
	},
	show = { "ARM_normal", "HEAD" },
	assets = {
		Asset("ANIM", "anim/ty_w_fisherman.zip"),
		Asset("ANIM", "anim/poi_marker.zip"),
	},
	quest_marker = true,
	walkspeed = 0,
	runspeed = 0,
	sg = "SGty_fisherman",
	brain = "brains/ty_questfarmerbrain",
	master_postinit = function(inst)
		inst:DoTaskInTime(0, function()
			if not inst:IsValid() then
				return
			end
			if inst.components.knownlocations ~= nil then
				inst.components.knownlocations:RememberLocation("home", inst:GetPosition(), true)
			end
			if inst.components.locomotor ~= nil then
				inst.components.locomotor:Stop()
				inst.components.locomotor:SetExternalSpeedMultiplier(inst, "ty_quest_stand", 0)
			end
			-- 场景水壶灌满（世界生成放下的可能是空的）
			local x, y, z = inst.Transform:GetWorldPosition()
			local ents = TheSim:FindEntities(x, y, z, 10, nil, { "INLIMBO" })
			for _, ent in ipairs(ents) do
				if ent.prefab == "wateringcan" and ent.components.finiteuses ~= nil then
					local maxu = ent.components.finiteuses.total
						or TUNING.WATERINGCAN_USES
						or 40
					ent.components.finiteuses:SetUses(maxu)
				end
			end
		end)

		local function OnPlayerNear(farmer)
			local player = FindClosestPlayerToInst(farmer, 6, true)
			if player ~= nil and TheWorld.components.ty_mainquest ~= nil then
				TheWorld.components.ty_mainquest:OnQuestFarmerApproached(player)
			end
		end

		inst:AddComponent("playerprox")
		inst.components.playerprox:SetDist(4, 6)
		inst.components.playerprox:SetOnPlayerNear(OnPlayerNear)

		-- 循环指导发言（约 25~35 秒一次，不刷屏）
		local CHATTER_MIN = 25
		local CHATTER_MAX = 35
		inst:DoPeriodicTask(1, function()
			if not inst:IsValid() or inst.components.talker == nil then
				return
			end
			local now = GetTime()
			if inst._ty_next_chatter ~= nil and now < inst._ty_next_chatter then
				return
			end
			-- 附近没玩家就不说
			local player = FindClosestPlayerToInst(inst, 12, true)
			if player == nil then
				return
			end
			local line = nil
			local q = TheWorld.components.ty_mainquest
			if q ~= nil then
				line = q:GetFarmerChatterLine()
			end
			if line == nil or line == "" then
				return
			end
			inst.components.talker:Say(line)
			inst._ty_next_chatter = now + CHATTER_MIN + math.random() * (CHATTER_MAX - CHATTER_MIN)
		end)
	end,
})