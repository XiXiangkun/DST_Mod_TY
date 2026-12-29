--[[
	园林装饰建筑
	积雪使用各自动画资源中的 snow 贴图，由本文件控制显隐。
]]

require "prefabutil"

local DEFS = {
	{
		name = "ty_frogstatue",
		build = "ty_frogstatue",
		anim = "idle",
		snow = true,
		radius = 0.7,
		work = 3,
		material = "stone",
		loot = { "cutstone", "rocks" },
		skin_describes = {
			ty_frogstatue_angry = "TY_FROGSTATUE_ANGRY",
		},
	},
	{
		name = "ty_decor_lotus",
		build = "ty_decor_lotus",
		anim = "idle",
		animated = true,
		snow = true,
		radius = 1,
		work = 3,
		material = "pot",
		loot = { "cutstone", "petals" },
	},
	{
		name = "ty_pool_lotus",
		build = "ty_pool_lotus",
		anim = "idle",
		animated = true,
		snow = true,
		radius = 1.3,
		work = 4,
		material = "stone",
		loot = { "cutstone", "cutstone", "petals" },
	},
	{
		name = "ty_flower",
		build = "ty_flower",
		anim = "idle",
		work = 1,
		material = "straw",
		loot = { "petals", "petals" },
	},
	{
		name = "ty_hill",
		build = "ty_hill",
		anim = "idle",
		snow = true,
		radius = 1.3,
		work = 5,
		material = "rock",
		loot = { "cutstone", "cutstone", "rocks", "rocks" },
	},
	{
		name = "ty_flower_tea",
		build = "ty_flower_tea",
		anim = "idle",
		animated = true,
		work = 1,
		material = "straw",
		loot = { "petals", "petals" },
	},
	{
		name = "ty_flower_white",
		build = "ty_flower_white",
		anim = "idle",
		work = 1,
		material = "straw",
		loot = { "petals", "petals" },
	},
	{
		name = "ty_hill_tree",
		build = "ty_hill_tree",
		anim = "idle",
		animated = true,
		snow = true,
		radius = 1.3 * 1.3,
		scale = 1.2,
		work = 5,
		material = "rock",
		loot = { "cutstone", "cutstone", "rocks", "rocks", "petals" },
	},
}

local function MakeDecor(def)
	local collapse = (def.name == "ty_hill" or def.name == "ty_hill_tree" or def.name == "ty_pool_lotus") and "collapse_big" or "collapse_small"

	local function SyncSnow(inst)
		local build = inst.AnimState:GetBuild() or def.build
		inst.AnimState:ClearOverrideSymbol("snow")
		inst.AnimState:OverrideSymbol("snow", build, "snow")
		if TheWorld ~= nil and TheWorld.state ~= nil and TheWorld.state.issnowcovered then
			inst.AnimState:Show("snow")
		else
			inst.AnimState:Hide("snow")
		end
	end

	local function SetupSnow(inst)
		if def.snow then
			SyncSnow(inst)
			inst:WatchWorldState("issnowcovered", SyncSnow)
		end
	end

	local function OnHammered(inst, worker)
		local x, y, z = inst.Transform:GetWorldPosition()
		local fx = SpawnPrefab(collapse)
		if fx ~= nil then
			fx.Transform:SetPosition(x, y, z)
			fx:SetMaterial(def.material)
		end
		inst.components.lootdropper:DropLoot()
		inst:Remove()
	end

	local function OnBuilt(inst)
		if def.material == "straw" then
			inst.SoundEmitter:PlaySound("dontstarve/wilson/plant_seeds")
		else
			inst.SoundEmitter:PlaySound("dontstarve/common/place_structure_stone")
		end
	end

	local function fn()
		local inst = CreateEntity()

		inst.entity:AddTransform()
		inst.entity:AddAnimState()
		inst.entity:AddSoundEmitter()
		inst.entity:AddNetwork()

		if def.radius ~= nil then
			MakeObstaclePhysics(inst, def.radius)
		end

		inst.Transform:SetRotation(0)
		inst.Transform:SetNoFaced()
		if def.scale ~= nil then
			inst.Transform:SetScale(def.scale, def.scale, def.scale)
		end

		inst.AnimState:SetBank(def.build)
		inst.AnimState:SetBuild(def.build)
		inst.AnimState:PlayAnimation(def.anim, true)

		inst:AddTag("structure")
		inst:AddTag("DECOR")
		inst:AddTag("ty_garden_decor")

		SetupSnow(inst)
		if def.snow then
			inst.ty_on_skin_changed = SyncSnow
		end

		if def.skin_describes ~= nil then
			inst.displaynamefn = function(inst)
				local skin = inst.GetSkinName ~= nil and inst:GetSkinName() or inst.skinname
				if skin ~= nil and STRINGS.SKIN_NAMES[skin] ~= nil then
					return STRINGS.SKIN_NAMES[skin]
				end
				return STRINGS.NAMES[string.upper(inst.prefab)]
			end
		end

		inst.entity:SetPristine()

		if not TheWorld.ismastersim then
			return inst
		end

		if def.animated then
			inst.AnimState:SetFrame(math.random(108) - 1)
		end

		inst:AddComponent("inspectable")
		if def.skin_describes ~= nil then
			inst.components.inspectable.descriptionfn = function(inst, viewer)
				local skin = inst.GetSkinName ~= nil and inst:GetSkinName() or inst.skinname
				local key = skin ~= nil and def.skin_describes[skin] or nil
				if key ~= nil then
					return GetString(viewer, "DESCRIBE", key)
				end
			end
		end

		inst:AddComponent("lootdropper")
		inst.components.lootdropper:SetLoot(def.loot)

		inst:AddComponent("workable")
		inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
		inst.components.workable:SetWorkLeft(def.work)
		inst.components.workable:SetOnFinishCallback(OnHammered)

		inst:ListenForEvent("onbuilt", OnBuilt)

		if def.snow then
			inst.OnLoad = function(inst)
				SyncSnow(inst)
			end
			inst:ListenForEvent("entitywake", SyncSnow)
		end

		return inst
	end

	local function PlacerPostInit(inst)
		inst.Transform:SetNoFaced()
		if def.scale ~= nil then
			inst.Transform:SetScale(def.scale, def.scale, def.scale)
		end
		SetupSnow(inst)
		if def.snow then
			inst.ty_on_skin_changed = SyncSnow
		end
	end

	local assets = { Asset("ANIM", "anim/"..def.build..".zip") }
	local deps = { collapse }
	local seen = {}
	for _, item in ipairs(def.loot) do
		if not seen[item] then
			seen[item] = true
			table.insert(deps, item)
		end
	end

	return Prefab(def.name, fn, assets, deps),
		MakePlacer(def.name.."_placer", def.build, def.build, def.anim,
			false, false, false, def.scale, nil, nil, PlacerPostInit)
end

local result = {}
for _, def in ipairs(DEFS) do
	local prefab, placer = MakeDecor(def)
	table.insert(result, prefab)
	table.insert(result, placer)
end

return unpack(result)
