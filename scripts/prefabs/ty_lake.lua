--[[
	翠庭湖：常年有水的园林湖泊，中央放置翠庭水榭。
]]

local assets =
{
	Asset("ANIM", "anim/oasis_tile.zip"),
	Asset("ANIM", "anim/splash.zip"),
	Asset("MINIMAP_IMAGE", "oasis"),
}

local prefabs =
{
	"ty_waterview",
	"pondfish",
}

local SCALE = 1.35 * 0.8
local WATER_RADIUS = 3.8 * SCALE

local function SpawnWaterView(inst)
	inst._spawn_task = nil
	if not inst:IsValid() or inst._lake_removed or inst._waterview_removed then
		return
	end
	if inst._waterview ~= nil and inst._waterview:IsValid() then
		return
	end

	local waterview = SpawnPrefab("ty_waterview")
	if waterview == nil then
		return
	end

	-- 湖泊本身有缩放和旋转，水景使用独立的世界坐标，保持原有大小和朝向。
	local x, y, z = inst.Transform:GetWorldPosition()
	waterview.Transform:SetPosition(x, y, z)
	waterview.persists = false
	inst._waterview = waterview

	if inst._pending_waterview ~= nil then
		waterview:SetPersistData(inst._pending_waterview)
		inst._pending_waterview = nil
	end

	inst:ListenForEvent("onremove", function()
		inst._waterview = nil
		if not inst._lake_removed then
			inst._waterview_removed = true
		end
	end, waterview)
end

local function OnSave(inst, data)
	if inst._waterview ~= nil and inst._waterview:IsValid() then
		data.waterview = inst._waterview:GetPersistData()
	elseif inst._pending_waterview ~= nil then
		data.waterview = inst._pending_waterview
	end
	if inst._waterview_removed then
		data.waterview_removed = true
	end
end

local function OnLoad(inst, data)
	if data ~= nil then
		inst._pending_waterview = data.waterview
		inst._waterview_removed = data.waterview_removed == true
	end
end

local function OnRemove(inst)
	inst._lake_removed = true
	if inst._spawn_task ~= nil then
		inst._spawn_task:Cancel()
		inst._spawn_task = nil
	end
	local waterview = inst._waterview
	inst._waterview = nil
	if waterview ~= nil and waterview:IsValid() then
		waterview:Remove()
	end
end

local function fn()
	local inst = CreateEntity()

	inst.entity:AddTransform()
	inst.entity:AddAnimState()
	inst.entity:AddSoundEmitter()
	inst.entity:AddMiniMapEntity()
	inst.entity:AddNetwork()

	inst.Transform:SetRotation(45)
	inst.Transform:SetScale(SCALE, SCALE, SCALE)
	MakePondPhysics(inst, WATER_RADIUS)

	inst.AnimState:SetBuild("oasis_tile")
	inst.AnimState:SetBank("oasis_tile")
	inst.AnimState:PlayAnimation("idle", true)
	inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
	inst.AnimState:SetLayer(LAYER_BACKGROUND)
	inst.AnimState:SetSortOrder(-3)

	inst.MiniMapEntity:SetIcon("oasis.png")

	inst:AddTag("ty_lake")
	inst:AddTag("watersource")
	inst:AddTag("birdblocker")
	inst:AddTag("antlion_sinkhole_blocker")
	inst:AddTag("allow_casting")
	inst.no_wet_prefix = true
	inst:SetDeploySmartRadius(WATER_RADIUS + 0.5)

	inst.entity:SetPristine()

	if not TheWorld.ismastersim then
		return inst
	end

	inst:AddComponent("inspectable")

	inst:AddComponent("fishable")
	inst.components.fishable.maxfish = TUNING.OASISLAKE_MAX_FISH or 15
	inst.components.fishable.fishleft = inst.components.fishable.maxfish
	inst.components.fishable:SetRespawnTime(TUNING.OASISLAKE_FISH_RESPAWN_TIME)
	inst.components.fishable:SetGetFishFn(function()
		return "pondfish"
	end)

	inst:AddComponent("watersource")

	inst.OnSave = OnSave
	inst.OnLoad = OnLoad
	inst:ListenForEvent("onremove", OnRemove)
	inst._spawn_task = inst:DoTaskInTime(0, SpawnWaterView)

	return inst
end

return Prefab("ty_lake", fn, assets, prefabs)
