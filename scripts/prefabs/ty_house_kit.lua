--[[
	宅子套件：放置 → ty_house；锤宅 → 变回本物品。
	只存 level + 各槽 NPC prefab。
	动画：ty_folk_house_item / idle。
]]

require "prefabutil"

local assets =
{
	Asset("ANIM", "anim/ty_folk_house_item.zip"),
}

local prefabs =
{
	"ty_house",
}

local function NormalizeSnapshot(data)
	local snap = {
		level = 1,
		slots = {},
	}
	if data == nil then
		return snap
	end
	snap.level = math.floor(tonumber(data.level) or 1)
	if snap.level < 1 then
		snap.level = 1
	elseif snap.level > 5 then
		snap.level = 5
	end
	local slots = data.slots or {}
	for i = 1, 5 do
		local prefab = slots[i]
		if type(prefab) == "string" and prefab ~= "" then
			snap.slots[i] = prefab
		end
	end
	return snap
end

local function SetKitData(inst, data)
	inst._kit_data = NormalizeSnapshot(data)
end

local function GetKitData(inst)
	return NormalizeSnapshot(inst._kit_data)
end

local function OnDeploy(inst, pt, deployer)
	local house = SpawnPrefab("ty_house")
	if house == nil then
		return
	end
	house.Transform:SetPosition(pt.x, 0, pt.z)
	if house.components.ty_house_residents ~= nil then
		house.components.ty_house_residents:ImportSnapshot(inst:GetKitData())
	end
	if house.SoundEmitter ~= nil then
		house.SoundEmitter:PlaySound("dontstarve/common/place_structure_wood")
	end
	house:PushEvent("onbuilt", { builder = deployer })
	if TheWorld ~= nil then
		TheWorld:PushEvent("ty_house_kit_deployed", {
			house = house,
			deployer = deployer,
			kit = inst,
		})
	end
	inst:Remove()
end

local function OnSave(inst, data)
	local snap = GetKitData(inst)
	data.level = snap.level
	data.slots = snap.slots
end

local function OnLoad(inst, data)
	SetKitData(inst, data)
end

local function fn()
	local inst = CreateEntity()

	inst.entity:AddTransform()
	inst.entity:AddAnimState()
	inst.entity:AddNetwork()

	MakeInventoryPhysics(inst)

	inst.AnimState:SetBank("ty_folk_house_item")
	inst.AnimState:SetBuild("ty_folk_house_item")
	inst.AnimState:PlayAnimation("idle")

	inst:AddTag("ty_house_kit")

	MakeInventoryFloatable(inst, "med", 0.1, 0.75)

	inst.entity:SetPristine()

	if not TheWorld.ismastersim then
		return inst
	end

	inst._kit_data = NormalizeSnapshot(nil)
	inst.SetKitData = SetKitData
	inst.GetKitData = GetKitData

	inst:AddComponent("inspectable")

	inst:AddComponent("inventoryitem")
	inst.components.inventoryitem:ChangeImageName("homesign")

	inst:AddComponent("deployable")
	inst.components.deployable.ondeploy = OnDeploy
	inst.components.deployable:SetDeployMode(DEPLOYMODE.DEFAULT)
	inst.components.deployable:SetDeploySpacing(DEPLOYSPACING.DEFAULT)

	MakeHauntableLaunch(inst)

	inst.OnSave = OnSave
	inst.OnLoad = OnLoad

	return inst
end

return Prefab("ty_house_kit", fn, assets, prefabs),
	MakePlacer("ty_house_kit_placer", "ty_folk_houses", "ty_folk_houses", "idle4")
