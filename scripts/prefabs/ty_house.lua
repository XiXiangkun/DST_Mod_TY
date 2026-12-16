--[[
	通用民宅（多居民）
	动画：ty_folk_houses / idle4（渔夫屋资源）
	建造后空房；入住与作息由 ty_house_residents 管理。
]]

require "prefabutil"

local assets = {
	Asset("ANIM", "anim/ty_folk_houses.zip"),
}

local prefabs = {
	"collapse_big",
	"ty_house_kit",
}

local HOUSE_IDLE = "idle4"
local FOLK_HOUSE_SNOW_BUILD = "ty_folk_houses"

local function PlayHouseIdle(inst, loop)
	inst.AnimState:PlayAnimation(HOUSE_IDLE, loop ~= false)
end

local function SyncFolkHouseSnow(inst)
	inst.AnimState:ClearOverrideSymbol("snow")
	inst.AnimState:OverrideSymbol("snow", FOLK_HOUSE_SNOW_BUILD, "snow")
	if TheWorld.state ~= nil and TheWorld.state.issnowcovered then
		inst.AnimState:Show("snow")
	else
		inst.AnimState:Hide("snow")
	end
end

local function LightsOn(inst)
	if not inst.lightson then
		inst.Light:Enable(true)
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

local function RefreshLights(inst)
	local residents = inst.components.ty_house_residents
	if residents ~= nil and residents:HasAnyoneHome() then
		if inst.components.playerprox ~= nil and not inst.components.playerprox:IsPlayerClose() then
			LightsOn(inst)
		else
			LightsOff(inst)
		end
	else
		LightsOff(inst)
	end
end

local function onfar(inst)
	RefreshLights(inst)
end

local function onnear(inst)
	RefreshLights(inst)
end

local function getstatus(inst)
	local residents = inst.components.ty_house_residents
	if residents ~= nil and residents:HasAnyoneHome() then
		return inst.lightson and "FULL" or "LIGHTSOUT"
	end
	return nil
end

local function onhammered(inst, worker)
	local x, y, z = inst.Transform:GetWorldPosition()
	local snap = nil
	if inst.components.ty_house_residents ~= nil then
		snap = inst.components.ty_house_residents:ExportSnapshot()
		inst:RemoveComponent("ty_house_residents")
	end

	local kit = SpawnPrefab("ty_house_kit")
	if kit ~= nil then
		if kit.SetKitData ~= nil then
			kit:SetKitData(snap)
		end
		kit.Transform:SetPosition(x, y, z)
		if kit.components.inventoryitem ~= nil then
			kit.components.inventoryitem:OnDropped(true)
		end
	end

	local fx = SpawnPrefab("collapse_big")
	fx.Transform:SetPosition(x, y, z)
	fx:SetMaterial("wood")
	inst.SoundEmitter:PlaySound("dontstarve/common/destroy_wood")
	inst:Remove()
end

local function onhit(inst, worker)
	PlayHouseIdle(inst, true)
end

local function onbuilt(inst)
	inst.SoundEmitter:PlaySound("dontstarve/common/place_structure_wood")
end

local function fn()
	local inst = CreateEntity()

	inst.entity:AddTransform()
	inst.entity:AddAnimState()
	inst.entity:AddLight()
	inst.entity:AddSoundEmitter()
	inst.entity:AddMiniMapEntity()
	inst.entity:AddNetwork()

	MakeObstaclePhysics(inst, 1)

	inst.MiniMapEntity:SetIcon("pighouse.png")

	inst.Light:SetFalloff(1)
	inst.Light:SetIntensity(0.5)
	inst.Light:SetRadius(1)
	inst.Light:Enable(false)
	inst.Light:SetColour(180 / 255, 195 / 255, 50 / 255)

	inst.AnimState:SetBank("ty_folk_houses")
	inst.AnimState:SetBuild("ty_folk_houses")
	inst.AnimState:PlayAnimation(HOUSE_IDLE, true)

	inst:AddTag("structure")
	inst:AddTag("ty_npc_house")
	inst:AddTag("ty_house")

	-- 客户端 UI 同步
	inst._ty_house_level = net_tinybyte(inst.GUID, "ty_house.level", "ty_house_dirty")
	inst._ty_house_slots = net_string(inst.GUID, "ty_house.slots", "ty_house_dirty")

	SyncFolkHouseSnow(inst)
	inst:WatchWorldState("issnowcovered", SyncFolkHouseSnow)

	inst.entity:SetPristine()

	if not TheWorld.ismastersim then
		return inst
	end

	inst.lightson = false
	inst._ty_house_level:set(1)
	inst._ty_house_slots:set(";;;;")

	inst:AddComponent("inspectable")
	inst.components.inspectable.getstatus = getstatus

	inst:AddComponent("lootdropper")

	inst:AddComponent("workable")
	inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
	inst.components.workable:SetWorkLeft(4)
	inst.components.workable:SetOnFinishCallback(onhammered)
	inst.components.workable:SetOnWorkCallback(onhit)

	inst:AddComponent("ty_house_residents")

	inst:AddComponent("playerprox")
	inst.components.playerprox:SetDist(10, 13)
	inst.components.playerprox:SetOnPlayerNear(onnear)
	inst.components.playerprox:SetOnPlayerFar(onfar)

	inst:ListenForEvent("onbuilt", onbuilt)
	inst:ListenForEvent("ty_house_resident_home", function()
		RefreshLights(inst)
	end)
	inst:ListenForEvent("ty_house_resident_out", function()
		RefreshLights(inst)
	end)
	inst:ListenForEvent("ty_house_assigned", function()
		RefreshLights(inst)
	end)
	inst:ListenForEvent("ty_house_unassigned", function()
		RefreshLights(inst)
	end)

	return inst
end

return Prefab("ty_house", fn, assets, prefabs),
	MakePlacer("ty_house_placer", "ty_folk_houses", "ty_folk_houses", HOUSE_IDLE)
