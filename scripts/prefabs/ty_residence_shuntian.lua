--[[
	顺天府（州府建筑）
	动画：ty_residence_shuntian.zip，bank/build 同名，默认 idle。
]]

require "prefabutil"

local assets =
{
	Asset("ANIM", "anim/ty_residence_shuntian.zip"),
}

local prefabs =
{
	"collapse_big",
}

local function onhammered(inst, worker)
	inst.components.lootdropper:DropLoot()
	local fx = SpawnPrefab("collapse_big")
	fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
	fx:SetMaterial("wood")
	inst.SoundEmitter:PlaySound("dontstarve/common/destroy_wood")
	inst:Remove()
end

local function onhit(inst, worker)
	inst.AnimState:PlayAnimation("idle")
	inst.AnimState:PushAnimation("idle", true)
end

local function onbuilt(inst)
	inst.SoundEmitter:PlaySound("dontstarve/common/place_structure_wood")
end

local function fn()
	local inst = CreateEntity()

	inst.entity:AddTransform()
	inst.entity:AddAnimState()
	inst.entity:AddSoundEmitter()
	inst.entity:AddMiniMapEntity()
	inst.entity:AddNetwork()

	MakeObstaclePhysics(inst, 1.5)

	inst.MiniMapEntity:SetIcon("pighouse.png")

	inst.AnimState:SetBank("ty_residence_shuntian")
	inst.AnimState:SetBuild("ty_residence_shuntian")
	inst.AnimState:PlayAnimation("idle", true)

	inst:AddTag("structure")
	inst:AddTag("ty_residence")
	inst:AddTag("ty_residence_shuntian")

	MakeSnowCoveredPristine(inst)

	inst.entity:SetPristine()

	if not TheWorld.ismastersim then
		return inst
	end

	inst:AddComponent("inspectable")

	inst:AddComponent("lootdropper")
	inst.components.lootdropper:SetLoot({ "boards", "boards", "cutstone", "cutstone" })

	inst:AddComponent("workable")
	inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
	inst.components.workable:SetWorkLeft(6)
	inst.components.workable:SetOnFinishCallback(onhammered)
	inst.components.workable:SetOnWorkCallback(onhit)

	MakeSnowCovered(inst)

	inst:ListenForEvent("onbuilt", onbuilt)

	return inst
end

return Prefab("ty_residence_shuntian", fn, assets, prefabs),
	MakePlacer("ty_residence_shuntian_placer", "ty_residence_shuntian", "ty_residence_shuntian", "idle")
