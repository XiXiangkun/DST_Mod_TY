--[[
	NPC 房屋（日出放出、夜晚收回）
	民房动画：ty_folk_houses（渔夫 idle4 / 村妇 idle2）
	渔夫小屋：可建造、世界唯一（配方侧限制）；不再自动生成铺面。
]]

local function PlayHouseIdle(inst, loop)
	inst.AnimState:PlayAnimation(inst.house_idle or "idle1", loop ~= false)
end

local function LightsOn(inst)
	if not inst.lightson then
		inst.Light:Enable(true)
		-- 民房无 lit 动画，仅开灯
		inst.SoundEmitter:PlaySound("dontstarve/pig/pighut_lighton")
		inst.lightson = true
	end
end

local function LightsOff(inst)
	if inst.lightson then
		inst.Light:Enable(false)
		PlayHouseIdle(inst, true)
		inst.SoundEmitter:PlaySound("dontstarve/pig/pighut_lightoff")
		inst.lightson = false
	end
end

local function onfar(inst)
	if inst.components.spawner ~= nil and inst.components.spawner:IsOccupied() then
		LightsOn(inst)
	end
end

local function onnear(inst)
	if inst.components.spawner ~= nil and inst.components.spawner:IsOccupied() then
		LightsOff(inst)
	end
end

local function getstatus(inst)
	if inst.components.spawner ~= nil and inst.components.spawner:IsOccupied() then
		return inst.lightson and "FULL" or "LIGHTSOUT"
	end
	return nil
end

local function onoccupieddoortask(inst)
	inst.doortask = nil
	if inst.components.playerprox ~= nil and not inst.components.playerprox:IsPlayerClose() then
		LightsOn(inst)
	end
end

local function onoccupied(inst, child)
	inst.SoundEmitter:PlaySound("dontstarve/pig/pig_in_hut", "pigsound")
	inst.SoundEmitter:PlaySound("dontstarve/common/pighouse_door")

	if inst.doortask ~= nil then
		inst.doortask:Cancel()
	end
	inst.doortask = inst:DoTaskInTime(1, onoccupieddoortask)
end

local function onvacate(inst, child)
	if inst.doortask ~= nil then
		inst.doortask:Cancel()
		inst.doortask = nil
	end
	inst.SoundEmitter:PlaySound("dontstarve/common/pighouse_door")
	inst.SoundEmitter:KillSound("pigsound")
	LightsOff(inst)
end

local function onhammered(inst, worker)
	if inst.doortask ~= nil then
		inst.doortask:Cancel()
		inst.doortask = nil
	end

	local child = inst.components.spawner ~= nil and inst.components.spawner.child or nil
	inst:RemoveComponent("spawner")
	if child ~= nil then
		child:Remove()
	end

	inst.components.lootdropper:DropLoot()
	local fx = SpawnPrefab("collapse_big")
	fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
	fx:SetMaterial("wood")
	inst.SoundEmitter:PlaySound("dontstarve/common/destroy_wood")
	inst:Remove()
end

local function onhit(inst, worker)
	-- 民房无 hit 动画，敲击时重播 idle
	PlayHouseIdle(inst, true)
end

local function OnStartDay(inst)
	if inst.components.spawner ~= nil and inst.components.spawner:IsOccupied() then
		if inst.doortask ~= nil then
			inst.doortask:Cancel()
		end
		inst.doortask = inst:DoTaskInTime(1 + math.random() * 2, function()
			inst.doortask = nil
			if inst:IsValid() and inst.components.spawner ~= nil then
				LightsOff(inst)
				inst.components.spawner:ReleaseChild()
			end
		end)
	end
end

local function spawncheckday(inst)
	inst.inittask = nil
	inst:WatchWorldState("startcaveday", OnStartDay)
	if inst.components.spawner ~= nil and inst.components.spawner:IsOccupied() then
		if TheWorld.state.iscaveday or TheWorld.state.isday then
			inst.components.spawner:ReleaseChild()
		else
			inst.components.playerprox:ForceUpdate()
			onoccupieddoortask(inst)
		end
	end
end

local function oninit(inst)
	inst.inittask = inst:DoTaskInTime(math.random(), spawncheckday)
	if inst.components.spawner ~= nil
		and inst.components.spawner.child == nil
		and inst.components.spawner.childname ~= nil
		and not inst.components.spawner:IsSpawnPending() then
		local child = SpawnPrefab(inst.components.spawner.childname)
		if child ~= nil then
			inst.components.spawner:TakeOwnership(child)
			inst.components.spawner:GoHome(child)
		end
	end
end

local function onbuilt(inst)
	inst.SoundEmitter:PlaySound("dontstarve/common/place_structure_wood")
end

-- ty_folk_houses 自带完整 snow 贴图/网格。
-- 不能走 MakeSnowCovered：它会 OverrideSymbol("snow","snow","snow") 换成官方雪，
-- 再叠到自定义网格上就会贴图错乱；LunarHail 也会再次绑回官方 snow build。
-- 也不加 SnowCovered，避免引擎/月冰雹路径动到 snow 符号；自行监听积雪显隐。
local FOLK_HOUSE_SNOW_BUILD = "ty_folk_houses"

local function SyncFolkHouseSnow(inst)
	inst.AnimState:ClearOverrideSymbol("snow")
	inst.AnimState:OverrideSymbol("snow", FOLK_HOUSE_SNOW_BUILD, "snow")
	if TheWorld.state ~= nil and TheWorld.state.issnowcovered then
		inst.AnimState:Show("snow")
	else
		inst.AnimState:Hide("snow")
	end
end

local FOLK_HOUSE_ASSETS = {
	Asset("ANIM", "anim/ty_folk_houses.zip"),
}

local function MakeHouse(def)
	local assets = def.assets or FOLK_HOUSE_ASSETS
	local idle = def.idle or "idle1"
	local prefabs = {
		def.child,
		"collapse_big",
	}

	local function fn()
		local inst = CreateEntity()

		inst.entity:AddTransform()
		inst.entity:AddAnimState()
		inst.entity:AddLight()
		inst.entity:AddSoundEmitter()
		inst.entity:AddMiniMapEntity()
		inst.entity:AddNetwork()

		MakeObstaclePhysics(inst, 1)

		inst.MiniMapEntity:SetIcon(def.minimap or "pighouse.png")

		inst.Light:SetFalloff(1)
		inst.Light:SetIntensity(.5)
		inst.Light:SetRadius(1)
		inst.Light:Enable(false)
		inst.Light:SetColour(180 / 255, 195 / 255, 50 / 255)

		inst.house_idle = idle
		inst.AnimState:SetBank(def.bank)
		inst.AnimState:SetBuild(def.build)
		inst.AnimState:PlayAnimation(idle, true)

		inst:AddTag("structure")
		inst:AddTag("ty_npc_house")
		inst:AddTag(def.tag or def.name)

		SyncFolkHouseSnow(inst)
		inst:WatchWorldState("issnowcovered", SyncFolkHouseSnow)

		inst.entity:SetPristine()

		if not TheWorld.ismastersim then
			return inst
		end

		inst.lightson = false

		inst:AddComponent("lootdropper")
		inst.components.lootdropper:SetLoot({ "boards", "boards", "cutstone" })

		inst:AddComponent("workable")
		inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
		inst.components.workable:SetWorkLeft(4)
		inst.components.workable:SetOnFinishCallback(onhammered)
		inst.components.workable:SetOnWorkCallback(onhit)

		inst:AddComponent("spawner")
		inst.components.spawner:Configure(def.child, def.respawn)
		inst.components.spawner.onoccupied = onoccupied
		inst.components.spawner.onvacate = onvacate
		inst.components.spawner:SetWaterSpawning(false, true)
		inst.components.spawner:CancelSpawning()

		inst:AddComponent("playerprox")
		inst.components.playerprox:SetDist(10, 13)
		inst.components.playerprox:SetOnPlayerNear(onnear)
		inst.components.playerprox:SetOnPlayerFar(onfar)

		inst:AddComponent("inspectable")
		inst.components.inspectable.getstatus = getstatus

		inst:ListenForEvent("onbuilt", onbuilt)

		inst.inittask = inst:DoTaskInTime(0, oninit)

		return inst
	end

	local ret = { Prefab(def.name, fn, assets, prefabs) }
	if def.placer then
		table.insert(ret, MakePlacer(def.placer, def.bank, def.build, idle))
	end
	return ret
end

local fisherman_house = MakeHouse({
	name = "ty_fisherman_house",
	child = "ty_fisherman",
	tag = "ty_fisherman_house",
	bank = "ty_folk_houses",
	build = "ty_folk_houses",
	idle = "idle4",
	minimap = "pighouse.png",
	respawn = TUNING.TY_FISHERMAN_HOUSE_RESPAWN,
	placer = "ty_fisherman_house_placer",
})

local farmhouse = MakeHouse({
	name = "ty_farmhouse",
	child = "ty_farmwife",
	tag = "ty_farmhouse",
	bank = "ty_folk_houses",
	build = "ty_folk_houses",
	idle = "idle2",
	minimap = "pighouse.png",
	respawn = TUNING.TY_FARMHOUSE_RESPAWN,
})

local prefabs = {}
for _, v in ipairs(fisherman_house) do
	table.insert(prefabs, v)
end
for _, v in ipairs(farmhouse) do
	table.insert(prefabs, v)
end
return unpack(prefabs)
