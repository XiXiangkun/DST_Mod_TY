local TYENV = env
GLOBAL.setfenv(1, GLOBAL)

local Ripple = require("ty_paddy_ripple")

local function AddPaddyManager(inst)
	if inst.ismastersim then
		inst:AddComponent("ty_paddy_manager")
	end
end

local function AddProsperityComponent(inst)
	if inst.ismastersim then
		inst:AddComponent("ty_prosperity")
	end
end

local function AddMainQuestComponent(inst)
	if inst.ismastersim then
		inst:AddComponent("ty_mainquest")
	end
end

-- net 挂在 world_network 上，客户端才能稳定收到 dirty
local function AddProsperityNet(inst)
	inst._ty_prosperity = net_uint(inst.GUID, "ty._prosperity", "ty_prosperity_dirty")
	-- 若组件已先于 network 创建，补一次同步
	if TheWorld.ismastersim
		and TheWorld.components.ty_prosperity ~= nil then
		TheWorld.components.ty_prosperity:Sync()
	end
end

local function AddMainQuestNet(inst)
	inst._ty_mq_till = net_bool(inst.GUID, "ty.mq_till", "ty_mainquest_dirty")
	inst._ty_mq_plant = net_bool(inst.GUID, "ty.mq_plant", "ty_mainquest_dirty")
	inst._ty_mq_reward = net_bool(inst.GUID, "ty.mq_reward", "ty_mainquest_dirty")
	inst._ty_mq_stage = net_tinybyte(inst.GUID, "ty.mq_stage", "ty_mainquest_dirty")
	if TheWorld.ismastersim
		and TheWorld.components.ty_mainquest ~= nil then
		TheWorld.components.ty_mainquest:Sync()
	end
end

local function AddCreatureRippleScanner(inst)
	if TheNet:IsDedicated() then
		return
	end
	if TUNING.TY_PADDY_CREATURE_RIPPLE == false then
		return
	end
	if inst._ty_creature_ripple_task ~= nil then
		return
	end
	inst._ty_creature_ripple_task = inst:DoPeriodicTask(0.5, function()
		Ripple.ScanCreatures()
	end)
end

local function OnWorld(inst)
	AddProsperityComponent(inst)
	AddMainQuestComponent(inst)
	AddPaddyManager(inst)
	AddCreatureRippleScanner(inst)
end

local function OnWorldNetwork(inst)
	AddProsperityNet(inst)
	AddMainQuestNet(inst)
end

TYENV.AddPrefabPostInit("world", OnWorld)
TYENV.AddPrefabPostInit("cave", OnWorld)
TYENV.AddPrefabPostInit("forest_network", OnWorldNetwork)
TYENV.AddPrefabPostInit("cave_network", OnWorldNetwork)
