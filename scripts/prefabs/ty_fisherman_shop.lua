--[[
	渔夫铺面（可建造，可多建；挂牌后白天/黄昏可买，不依赖 NPC 站摊）。
]]

local assets =
{
	Asset("ANIM", "anim/ty_fisherman_shop.zip"),
}

local prefabs =
{
	"collapse_small",
}

local function OnOpenHoursStart(inst)
	if inst.components.ty_fisherman_shop ~= nil then
		inst.components.ty_fisherman_shop:OnOpenHoursStart()
	end
end

local function OnNightStart(inst)
	if inst.components.ty_fisherman_shop ~= nil then
		inst.components.ty_fisherman_shop:OnNightStart()
	end
end

local function getstatus(inst)
	if inst.components.ty_fisherman_shop ~= nil then
		return inst.components.ty_fisherman_shop:GetStatus()
	end
	return nil
end

local function onhammered(inst, worker)
	local fx = SpawnPrefab("collapse_small")
	if fx ~= nil then
		fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
		fx:SetMaterial("wood")
	end
	if inst.components.lootdropper ~= nil then
		inst.components.lootdropper:DropLoot()
	end
	inst:Remove()
end

local function onhit(inst, worker)
	inst.AnimState:PlayAnimation("idle")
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

	local scale = TUNING.TY_FISHERMAN_SHOP_SCALE or 0.8
	MakeObstaclePhysics(inst, 0.45 * scale)
	inst.Transform:SetScale(scale, scale, scale)

	inst.MiniMapEntity:SetIcon("fish.png")

	inst.AnimState:SetBank("ty_fisherman_shop")
	inst.AnimState:SetBuild("ty_fisherman_shop")
	inst.AnimState:PlayAnimation("idle", true)

	inst:AddTag("structure")
	inst:AddTag("ty_fisherman_shop")

	inst._stock_str = net_string(inst.GUID, "ty_fisherman_shop._stock_str", "ty_shop_stock_dirty")
	inst._licensed = net_bool(inst.GUID, "ty_fisherman_shop._licensed", "ty_shop_stock_dirty")

	inst.entity:SetPristine()

	inst:AddComponent("ty_fisherman_shop")

	if not TheWorld.ismastersim then
		return inst
	end

	inst:AddComponent("inspectable")
	inst.components.inspectable.getstatus = getstatus

	inst:AddComponent("lootdropper")
	inst.components.lootdropper:SetLoot({ "boards", "boards" })

	inst:AddComponent("workable")
	inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
	inst.components.workable:SetWorkLeft(3)
	inst.components.workable:SetOnFinishCallback(onhammered)
	inst.components.workable:SetOnWorkCallback(onhit)

	inst:ListenForEvent("onbuilt", onbuilt)

	-- 日出刷货；进夜关店清货（黄昏仍可买）
	inst:WatchWorldState("startday", OnOpenHoursStart)
	inst:WatchWorldState("startcaveday", OnOpenHoursStart)
	inst:WatchWorldState("startnight", OnNightStart)
	inst:WatchWorldState("startcavenight", OnNightStart)

	return inst
end

return Prefab("ty_fisherman_shop", fn, assets, prefabs),
	MakePlacer("ty_fisherman_shop_placer", "ty_fisherman_shop", "ty_fisherman_shop", "idle", nil, nil, nil, TUNING.TY_FISHERMAN_SHOP_SCALE or 0.8)
