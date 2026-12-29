--[[
	灯柱：默认 idle。
	傍晚与夜里显示 light 并开灯，白天熄灭。不会被雪覆盖。
]]

require "prefabutil"

local assets =
{
	Asset("ANIM", "anim/ty_lamppost.zip"),
}

local prefabs =
{
	"collapse_small",
	"cutstone",
	"goldnugget",
}

local function ShouldGlow()
	local state = TheWorld ~= nil and TheWorld.state or nil
	if state == nil then
		return false
	end
	if TheWorld:HasTag("cave") then
		return not state.iscaveday
	end
	return not state.isday
end

local function SyncGlow(inst)
	local lit = ShouldGlow()
	if lit then
		inst.AnimState:Show("light")
		inst.AnimState:SetLightOverride(0.45)
	else
		inst.AnimState:Hide("light")
		inst.AnimState:SetLightOverride(0)
	end
	if inst.Light ~= nil then
		inst.Light:Enable(lit)
	end
end

local function SetupGlow(inst)
	SyncGlow(inst)
	inst:WatchWorldState("isday", SyncGlow)
	inst:WatchWorldState("iscaveday", SyncGlow)
end

local function OnHammered(inst, worker)
	local x, y, z = inst.Transform:GetWorldPosition()
	local fx = SpawnPrefab("collapse_small")
	if fx ~= nil then
		fx.Transform:SetPosition(x, y, z)
		fx:SetMaterial("stone")
	end
	if inst.components.lootdropper ~= nil then
		inst.components.lootdropper:DropLoot()
	end
	inst:Remove()
end

local function OnBuilt(inst)
	inst.SoundEmitter:PlaySound("dontstarve/common/place_structure_stone")
end

local function fn()
	local inst = CreateEntity()

	inst.entity:AddTransform()
	inst.entity:AddAnimState()
	inst.entity:AddLight()
	inst.entity:AddSoundEmitter()
	inst.entity:AddNetwork()

	MakeObstaclePhysics(inst, 0.35)

	inst.Transform:SetRotation(0)
	inst.Transform:SetNoFaced()

	inst.Light:SetFalloff(0.7)
	inst.Light:SetIntensity(0.65)
	inst.Light:SetRadius(2.4)
	inst.Light:SetColour(255 / 255, 200 / 255, 120 / 255)
	inst.Light:Enable(false)

	inst.AnimState:SetBank("ty_lamppost")
	inst.AnimState:SetBuild("ty_lamppost")
	inst.AnimState:PlayAnimation("idle", true)

	inst:AddTag("structure")
	inst:AddTag("DECOR")
	inst:AddTag("ty_garden_decor")
	inst:AddTag("ty_lamppost")

	SetupGlow(inst)

	inst.entity:SetPristine()

	if not TheWorld.ismastersim then
		return inst
	end

	inst.AnimState:SetFrame(math.random(92) - 1)

	inst:AddComponent("inspectable")

	inst:AddComponent("lootdropper")
	inst.components.lootdropper:SetLoot({ "cutstone", "goldnugget" })

	inst:AddComponent("workable")
	inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
	inst.components.workable:SetWorkLeft(3)
	inst.components.workable:SetOnFinishCallback(OnHammered)

	inst:ListenForEvent("onbuilt", OnBuilt)
	inst.OnLoad = SyncGlow
	inst:ListenForEvent("entitywake", SyncGlow)

	return inst
end

local function PlacerPostInit(inst)
	inst.Transform:SetNoFaced()
	SetupGlow(inst)
end

return Prefab("ty_lamppost", fn, assets, prefabs),
	MakePlacer("ty_lamppost_placer", "ty_lamppost", "ty_lamppost", "idle",
		false, false, false, nil, nil, nil, PlacerPostInit)
