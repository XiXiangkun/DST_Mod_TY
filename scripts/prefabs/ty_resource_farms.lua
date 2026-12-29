--[[
	资源场（矿场 / 林场）：
	默认空闲不生产；派至少 1 名户籍人口后，出勤时段累计产量，
	攒满后可采集若干次；采空后需继续出勤再生产。
]]

require "prefabutil"

local SHOW_LAYER = "show"

local function ApplyShowLayer(inst)
	if inst.AnimState == nil or inst._harvestable == nil then
		return
	end
	if inst._harvestable:value() then
		inst.AnimState:Show(SHOW_LAYER)
	else
		inst.AnimState:Hide(SHOW_LAYER)
	end
end

local function RollPicksLeft(def)
	local min = TUNING[def.loot_min_key] or 10
	local max = TUNING[def.loot_max_key] or 13
	return math.random(min, max)
end

local function SetPickableEnabled(inst, enabled)
	local pickable = inst.components.pickable
	if pickable == nil then
		return
	end
	pickable.canbepicked = enabled == true
	pickable.caninteractwith = true
end

local function SetHarvestable(inst, def, harvestable, picksleft)
	inst._harvestable:set(harvestable == true)
	ApplyShowLayer(inst)

	if harvestable then
		inst._picks_left = picksleft or RollPicksLeft(def)
		SetPickableEnabled(inst, true)
	else
		inst._picks_left = 0
		SetPickableEnabled(inst, false)
	end
end

local function DropLoot(inst, def)
	local loot = def.roll_loot()
	if loot ~= nil and inst.components.lootdropper ~= nil then
		inst.components.lootdropper:SpawnLootPrefab(loot)
	end
end

local function OnPicked(inst, picker)
	local def = inst._farm_def
	if def == nil then
		return
	end

	DropLoot(inst, def)
	if TheWorld ~= nil then
		TheWorld:PushEvent("ty_workplace_harvested", { farm = inst, prefab = inst.prefab, picker = picker })
	end

	local left = (inst._picks_left or 1) - 1
	inst._picks_left = left

	inst:DoTaskInTime(0, function()
		if not inst:IsValid() then
			return
		end
		if left > 0 then
			SetPickableEnabled(inst, true)
		else
			SetHarvestable(inst, def, false)
			if inst.components.ty_workplace ~= nil then
				inst.components.ty_workplace.progress = 0
				inst.components.ty_workplace:SyncNet()
			end
		end
	end)
end

local function getstatus(inst)
	if inst._harvestable ~= nil and inst._harvestable:value() then
		return "READY"
	end
	local count = 0
	if inst._ty_wp_count ~= nil then
		count = inst._ty_wp_count:value() or 0
	elseif inst.components ~= nil and inst.components.ty_workplace ~= nil then
		count = inst.components.ty_workplace:CountWorkers()
	end
	if count <= 0 then
		return "IDLE"
	end
	return "WORKING"
end

local function OnSave(inst, data)
	data.harvestable = inst._harvestable ~= nil and inst._harvestable:value() or false
	if data.harvestable then
		data.picksleft = inst._picks_left
	end
	-- 显式写入用工进度/槽位引用（避免仅靠组件存档时丢引用）
	local refs = nil
	if inst.components.ty_workplace ~= nil then
		local wpdata, wprefs = inst.components.ty_workplace:OnSave()
		data.ty_workplace = wpdata
		refs = wprefs
	end
	return refs
end

local function OnLoad(inst, data)
	if data == nil then
		return
	end
	local def = inst._farm_def
	if data.harvestable then
		SetHarvestable(inst, def, true, data.picksleft)
	else
		SetHarvestable(inst, def, false)
	end
	if data.ty_workplace ~= nil and inst.components.ty_workplace ~= nil then
		inst.components.ty_workplace:OnLoad(data.ty_workplace)
	end
end

local function OnLoadPostPass(inst, newents, data)
	if data ~= nil and data.ty_workplace ~= nil and inst.components.ty_workplace ~= nil then
		inst.components.ty_workplace:LoadPostPass(newents, data.ty_workplace)
	end
end

local function MakeResourceFarm(def)
	local assets = {
		Asset("ANIM", "anim/" .. def.build .. ".zip"),
	}
	if def.override_build ~= nil then
		table.insert(assets, Asset("ANIM", "anim/" .. def.override_build .. ".zip"))
	end

	local function fn()
		local inst = CreateEntity()

		inst.entity:AddTransform()
		inst.entity:AddAnimState()
		inst.entity:AddSoundEmitter()
		inst.entity:AddMiniMapEntity()
		inst.entity:AddNetwork()

		MakeObstaclePhysics(inst, def.physics_radius or 1.5)

		inst.MiniMapEntity:SetIcon(def.name..".tex")
		inst.MiniMapEntity:SetPriority(1)

		inst.AnimState:SetBank(def.bank)
		inst.AnimState:SetBuild(def.build)
		if def.override_build ~= nil then
			inst.AnimState:AddOverrideBuild(def.override_build)
		end
		inst.AnimState:PlayAnimation("idle", true)
		inst.AnimState:Hide(SHOW_LAYER)

		inst:AddTag(def.tag)
		inst:AddTag("ty_workplace")
		if def.extra_tags ~= nil then
			for _, tag in ipairs(def.extra_tags) do
				inst:AddTag(tag)
			end
		end

		inst._harvestable = net_bool(inst.GUID, def.name .. "._harvestable", def.name .. "_harvestable_dirty")
		inst._harvestable:set(false)
		inst:ListenForEvent(def.name .. "_harvestable_dirty", ApplyShowLayer)

		inst._ty_wp_slots = net_string(inst.GUID, def.name .. ".wp_slots", def.name .. "_wp_dirty")
		inst._ty_wp_count = net_tinybyte(inst.GUID, def.name .. ".wp_count", def.name .. "_wp_dirty")
		inst._ty_wp_onduty = net_tinybyte(inst.GUID, def.name .. ".wp_onduty", def.name .. "_wp_dirty")
		inst._ty_wp_progress = net_byte(inst.GUID, def.name .. ".wp_progress", def.name .. "_wp_dirty")
		inst._ty_wp_slots:set(";;")
		inst._ty_wp_count:set(0)
		inst._ty_wp_onduty:set(0)
		inst._ty_wp_progress:set(0)

		if def.snow_covered then
			MakeSnowCoveredPristine(inst)
		end

		inst.entity:SetPristine()

		if not TheWorld.ismastersim then
			return inst
		end

		inst._farm_def = def
		inst._picks_left = 0

		inst.SetWorkplaceHarvestable = function(farm, harvestable)
			SetHarvestable(farm, def, harvestable == true)
		end

		inst:AddComponent("inspectable")
		inst.components.inspectable.getstatus = getstatus

		inst:AddComponent("lootdropper")

		inst:AddComponent("ty_workplace")

		inst:AddComponent("pickable")
		inst.components.pickable.picksound = def.picksound
		inst.components.pickable.onpickedfn = OnPicked
		inst.components.pickable.canbepicked = false
		inst.components.pickable.caninteractwith = true

		SetHarvestable(inst, def, false)

		if def.snow_covered then
			MakeSnowCovered(inst)
		end

		inst.OnSave = OnSave
		inst.OnLoad = OnLoad
		inst.OnLoadPostPass = OnLoadPostPass

		inst:ListenForEvent("onbuilt", function()
			if TheWorld ~= nil then
				TheWorld:PushEvent("ty_structure_built", { prefab = inst.prefab, inst = inst })
			end
		end)

		return inst
	end

	local prefabs = { Prefab(def.name, fn, assets, def.prefabs) }
	if def.placer ~= nil then
		table.insert(prefabs, MakePlacer(def.placer, def.bank, def.build, "idle"))
	end
	return unpack(prefabs)
end

--------------------------------------------------------------------------

local mine, mine_placer = MakeResourceFarm({
	name = "ty_mine",
	tag = "ty_mine",
	extra_tags = { "boulder" },
	bank = "ty_mine",
	build = "ty_mine",
	physics_radius = 1.5,
	picksound = "dontstarve/wilson/use_pick_rock",
	loot_min_key = "TY_MINE_LOOT_MIN",
	loot_max_key = "TY_MINE_LOOT_MAX",
	prefabs = { "rocks", "flint" },
	placer = "ty_mine_placer",
	roll_loot = function()
		return math.random() < 0.5 and "flint" or "rocks"
	end,
})

local forestfarm, forestfarm_placer = MakeResourceFarm({
	name = "ty_forestfarm",
	tag = "ty_forestfarm",
	bank = "ty_forestfarm",
	build = "ty_forestfarm",
	override_build = "evergreen_new",
	snow_covered = true,
	physics_radius = 1.5,
	picksound = "dontstarve/wilson/pickup_wood",
	loot_min_key = "TY_FORESTFARM_LOOT_MIN",
	loot_max_key = "TY_FORESTFARM_LOOT_MAX",
	prefabs = { "log", "pinecone" },
	placer = "ty_forestfarm_placer",
	roll_loot = function()
		if math.random() < (TUNING.TY_FORESTFARM_PINECONE_CHANCE or 0.2) then
			return "pinecone"
		end
		return "log"
	end,
})

return mine, mine_placer, forestfarm, forestfarm_placer
