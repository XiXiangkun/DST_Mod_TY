-- 田园(TY) 测试命令
-- c_ty_paddy()           脚下开垦水田（并入连通水域，水位取平均）
-- c_ty_paddy_set(0.6)    设置脚下整片水域水位 0~1
-- c_ty_paddy_set(0)      整片干涸
-- c_ty_paddy_info()      打印脚下水位/连通格数
-- c_ty_fish_fx()         脚下生成游鱼特效（测试分层/动画）
-- c_ty_shrimp_fx()       脚下生成游虾特效（测试分层/动画）
-- c_ty_fish_seed()       给予鱼苗 x10
-- c_ty_shrimp_seed()     给予虾苗 x10
-- c_ty_grass_carp()      给予生草鱼 x1（可传数量）
-- c_ty_grass_carp_cooked() 给予熟草鱼 x1（可传数量）
-- c_ty_rice_seeds()      给予 5 期水稻种子各 10
-- c_ty_rice_seeds(3)     只给三期种子 10
-- c_ty_rice(5)           脚下生成对应期成熟水稻（可采）
-- c_ty_rice(5, 1)        脚下生成对应期指定阶段 1~5
-- c_ty_fisherman_house() 身前放置渔夫小屋（世界唯一，会向世界组件注册）
-- c_ty_house()           身前放置通用民宅（空房）
-- c_ty_house_kit()       给予空宅子套件；可传 prefab 预装住户
-- c_ty_house_upgrade([n])附近民宅升级；默认 +1，可传目标等级
-- c_ty_house_assign([slot],[prefab]) 附近空槽塞人（默认渔夫 / 首个空槽）
-- c_ty_house_info()      打印附近民宅等级/槽位
-- c_ty_mainquest()       打印主线进度
-- c_ty_mainquest_spit()  领取当前可领的第一档奖励（调试）
-- c_ty_fisherman_shop()  身前放置铺面（未挂牌）
-- c_ty_license_shop()    给附近最近铺面强制挂牌（调试，不耗电子元件）
-- c_ty_fisherman()       身前生成渔夫（wilson + ty_w_fisherman，不挂小屋）
-- c_ty_farmhouse()       身前放置农家（白天会放出农妇）

-- c_ty_tugou()           身前生成大黄狗
-- c_ty_pethouse()        身前放置狗屋
-- c_ty_shuntian()        身前放置顺天府
-- c_ty_mine()            身前生成矿场（默认空闲，需派工）
-- c_ty_forestfarm()      身前生成林场（默认空闲，需派工）
-- c_ty_workplace_info()  附近生产建筑用工信息
-- c_ty_peachtree()       身前生成桃树
-- c_ty_willow()          身前生成柳树
-- c_ty_pine()            身前生成松树
-- c_ty_waterview()       身前生成翠庭水榭
-- c_ty_lake()            身前生成翠庭湖（含翠庭水榭）
-- c_ty_garden_decor()    身前生成全部园林装饰
-- c_ty_plough()          给予犁 x1
-- c_ty_turf()            给予石砖 x20
-- c_ty_turf_tiles()      给予地砖地皮 x20
-- c_ty_turf_rocky()      给予岩石地皮 x20
-- c_ty_turf_garden()     给予花园地皮 x20
-- c_ty_turfs()           三种地皮各给 x20
-- c_ty_prosperity()      打印当前繁荣度 / 下一解锁
-- c_ty_prosperity(n)     设置繁荣度
-- c_ty_prosperity_add(n) 增加繁荣度

function c_ty_paddy()
	local player = ConsoleCommandPlayer()
	if player == nil or TheWorld == nil or TheWorld.components.ty_paddy_manager == nil then
		print("[ty] paddy manager missing")
		return
	end
	local x, y, z = player.Transform:GetWorldPosition()
	TheWorld.components.ty_paddy_manager:TillAtPoint(x, y, z)
	print("[ty] tilled paddy at feet, water=100%")
end

function c_ty_paddy_set(water)
	local player = ConsoleCommandPlayer()
	if player == nil or TheWorld == nil or TheWorld.components.ty_paddy_manager == nil then
		print("[ty] paddy manager missing")
		return
	end
	water = water or 1
	local x, y, z = player.Transform:GetWorldPosition()
	if TheWorld.components.ty_paddy_manager:GetWaterAtPoint(x, y, z) == nil then
		TheWorld.components.ty_paddy_manager:TillAtPoint(x, y, z)
	end
	TheWorld.components.ty_paddy_manager:SetWaterAtPoint(x, y, z, water)
	print(string.format("[ty] paddy water set to %.1f%%", water * 100))
end

function c_ty_paddy_info()
	local player = ConsoleCommandPlayer()
	if player == nil or TheWorld == nil or TheWorld.components.ty_paddy_manager == nil then
		print("[ty] paddy manager missing")
		return
	end
	local x, y, z = player.Transform:GetWorldPosition()
	local tx, ty = TheWorld.Map:GetTileCoordsAtPoint(x, y, z)
	local water = TheWorld.components.ty_paddy_manager:GetWater(tx, ty)
	local tier = TheWorld.components.ty_paddy_manager:GetTier(tx, ty)
	local body = TheWorld.components.ty_paddy_manager:CollectBodyKeys(tx, ty)
	local body_n = body ~= nil and #body or 0
	local aqua = TheWorld.components.ty_paddy_manager:GetAqua(tx, ty)
	local aqua_str = "none"
	if aqua ~= nil then
		aqua_str = string.format("%s count=%d breed=%.1fs", tostring(aqua.kind), aqua.count or 0, aqua.breed_t or 0)
	end
	local tile = TheWorld.Map:GetTile(tx, ty)
	local PaddyTiles = require("ty_paddy_tiles")
	local tile_name = PaddyTiles.GetTileName(tile)
	print(string.format(
		"[ty] tile=(%d,%d) map_tile=%s water=%s tier=%s body=%d aqua=%s raining=%s rate=%.2f",
		tx, ty, tile_name,
		water ~= nil and string.format("%.1f%%", water * 100) or "n/a",
		tostring(tier),
		body_n,
		aqua_str,
		tostring(TheWorld.state.israining),
		TheWorld.state.precipitationrate or 0
	))
end

local function SpawnTyFxAtFeet(prefab)
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	local x, y, z = player.Transform:GetWorldPosition()
	local cx, cy, cz = x, 0, z
	if TheWorld ~= nil and TheWorld.Map ~= nil then
		local tx, ty = TheWorld.Map:GetTileCoordsAtPoint(x, y, z)
		cx, cy, cz = TheWorld.Map:GetTileCenterPoint(tx, ty)
	end
	local fx = SpawnPrefab(prefab)
	if fx == nil then
		print("[ty] failed to spawn " .. prefab)
		return
	end
	fx.Transform:SetPosition(cx, cy, cz)
	print(string.format("[ty] spawned %s at (%.1f, %.1f, %.1f)", prefab, cx, cy, cz))
end

function c_ty_fish_fx()
	SpawnTyFxAtFeet("ty_fish_fx")
end

function c_ty_shrimp_fx()
	SpawnTyFxAtFeet("ty_shrimp_fx")
end

local function GiveTyItem(prefab, count)
	local player = ConsoleCommandPlayer()
	if player == nil or player.components.inventory == nil then
		return
	end
	local item = SpawnPrefab(prefab)
	if item == nil then
		print("[ty] failed to spawn " .. prefab)
		return
	end
	count = count or 10
	if item.components.stackable ~= nil then
		item.components.stackable:SetStackSize(count)
	end
	player.components.inventory:GiveItem(item)
	print(string.format("[ty] gave %s x%d", prefab, count))
end

function c_ty_fish_seed(n)
	GiveTyItem("ty_fish_seed", n or 10)
end

function c_ty_shrimp_seed(n)
	GiveTyItem("ty_shrimp_seed", n or 10)
end

function c_ty_grass_carp(n)
	GiveTyItem("ty_grass_carp", n or 1)
end

function c_ty_grass_carp_cooked(n)
	GiveTyItem("ty_grass_carp_cooked", n or 1)
end

function c_ty_rice_seeds(stage)
	local player = ConsoleCommandPlayer()
	if player == nil or player.components.inventory == nil then
		return
	end

	local stages = stage ~= nil and { tonumber(stage) } or { 1, 2, 3, 4, 5 }
	for _, s in ipairs(stages) do
		if s == nil or s < 1 or s > 5 then
			print("[ty] rice seed stage must be 1~5")
		else
			local prefab = "ty_rice_seeds_" .. s
			local item = SpawnPrefab(prefab)
			if item ~= nil then
				if item.components.stackable ~= nil then
					item.components.stackable:SetStackSize(10)
				end
				player.components.inventory:GiveItem(item)
				print("[ty] gave " .. prefab .. " x10")
			end
		end
	end
end

function c_ty_rice(tier, stage)
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	tier = tonumber(tier) or 1
	stage = tonumber(stage) or 5
	if tier < 1 or tier > 5 then
		print("[ty] rice tier must be 1~5")
		return
	end
	if stage < 1 or stage > 5 then
		print("[ty] rice stage must be 1~5 (seed..tall)")
		return
	end

	local x, y, z = player.Transform:GetWorldPosition()
	if TheWorld ~= nil and TheWorld.components.ty_paddy_manager ~= nil then
		if TheWorld.components.ty_paddy_manager:GetWaterAtPoint(x, y, z) == nil then
			TheWorld.components.ty_paddy_manager:TillAtPoint(x, y, z)
		end
	end

	local inst = SpawnPrefab("ty_rice_" .. tier)
	if inst == nil then
		print("[ty] failed to spawn ty_rice_" .. tier)
		return
	end
	inst.Transform:SetPosition(x, 0, z + 1)
	if inst.components.growable ~= nil then
		inst.components.growable:SetStage(stage)
		if stage < 5 then
			inst.components.growable:StartGrowing()
		else
			inst.components.growable:StopGrowing()
		end
	end
	inst:PushEvent("on_planted")
	local tx, ty = TheWorld.Map:GetTileCoordsAtPoint(x, 0, z + 1)
	local water = TheWorld.components.ty_paddy_manager ~= nil
		and TheWorld.components.ty_paddy_manager:GetWater(tx, ty)
	TheWorld:PushEvent("ty_paddy_wetness_changed", {
		tx = tx,
		ty = ty,
		wet = water ~= nil and water > 0,
	})
	print(string.format("[ty] spawned ty_rice_%d stage=%d", tier, stage))
end

function c_ty_fisherman_house()
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	if TheSim:FindFirstEntityWithTag("ty_fisherman_house") ~= nil then
		print("[ty] fisherman house already exists")
		return
	end
	local x, y, z = player.Transform:GetWorldPosition()
	local angle = (player.Transform:GetRotation() or 0) * DEGREES
	local house = SpawnPrefab("ty_fisherman_house")
	if house == nil then
		print("[ty] failed to spawn ty_fisherman_house")
		return
	end
	house.Transform:SetPosition(x + math.cos(angle) * 3, 0, z - math.sin(angle) * 3)
	print("[ty] spawned ty_fisherman_house")
end

local function FindNearbyTyHouse(range)
	local player = ConsoleCommandPlayer()
	if player == nil then
		return nil
	end
	return FindEntity(player, range or 12, nil, { "ty_house" })
end

function c_ty_house()
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	local x, y, z = player.Transform:GetWorldPosition()
	local angle = (player.Transform:GetRotation() or 0) * DEGREES
	local house = SpawnPrefab("ty_house")
	if house == nil then
		print("[ty] failed to spawn ty_house")
		return
	end
	house.Transform:SetPosition(x + math.cos(angle) * 3, 0, z - math.sin(angle) * 3)
	print("[ty] spawned ty_house (empty)")
end

function c_ty_house_kit(resident_prefab)
	local player = ConsoleCommandPlayer()
	if player == nil or player.components.inventory == nil then
		return
	end
	local kit = SpawnPrefab("ty_house_kit")
	if kit == nil then
		print("[ty] failed to spawn ty_house_kit")
		return
	end
	local slots = {}
	if resident_prefab ~= nil and resident_prefab ~= "" then
		slots[1] = resident_prefab
	end
	kit:SetKitData({ level = 1, slots = slots })
	player.components.inventory:GiveItem(kit)
	print("[ty] gave ty_house_kit")
end

function c_ty_mainquest()
	if TheWorld == nil or TheWorld.components.ty_mainquest == nil then
		print("[ty] ty_mainquest missing (host only)")
		return
	end
	local q = TheWorld.components.ty_mainquest
	q:Evaluate()
	local state = q:GetDisplayState()
	print(string.format("[ty] mainquest prosperity=%d done=%d/%d obj=%s",
		state.prosperity or 0, state.done or 0, state.total or 0, tostring(q:GetObjectiveText())))
	for _, task in ipairs((TUNING.TY_MAINQUEST and TUNING.TY_MAINQUEST.tasks) or {}) do
		local row = state.tasks[task.id]
		if row ~= nil then
			print(string.format("  %s done=%s rank=%d progress=%d/%d",
				task.id, tostring(row.done), row.rank or 0, row.progress or 0, row.goal or 1))
		end
	end
	for _, stage in ipairs((TUNING.TY_MAINQUEST and TUNING.TY_MAINQUEST.stages) or {}) do
		local row = state.stages[stage.id]
		if row ~= nil then
			print(string.format("  %s threshold=%d ready=%s claimed=%s",
				stage.id, stage.threshold or 0, tostring(row.ready), tostring(row.claimed)))
		end
	end
end

function c_ty_mainquest_spit()
	if TheWorld == nil or TheWorld.components.ty_mainquest == nil then
		print("[ty] ty_mainquest missing (host only)")
		return
	end
	local q = TheWorld.components.ty_mainquest
	q:Evaluate()
	local claimed = false
	for _, stage in ipairs((TUNING.TY_MAINQUEST and TUNING.TY_MAINQUEST.stages) or {}) do
		if q:TryClaimStage(stage.id) then
			claimed = true
			print("[ty] mainquest claimed", stage.id)
			break
		end
	end
	if not claimed then
		print("[ty] mainquest spit failed")
	end
end

function c_ty_house_upgrade(level_or_delta)
	local house = FindNearbyTyHouse()
	if house == nil or house.components.ty_house_residents == nil then
		print("[ty] no ty_house nearby")
		return
	end
	local residents = house.components.ty_house_residents
	local arg = tonumber(level_or_delta)
	local new_level
	if arg == nil then
		new_level = residents:Upgrade(1)
	elseif arg >= 1 and arg <= 5 then
		new_level = residents:SetLevel(arg)
	else
		new_level = residents:Upgrade(arg)
	end
	print(string.format("[ty] house level -> %d", new_level))
end


function c_ty_house_assign(slot, prefab_name)
	local house = FindNearbyTyHouse()
	if house == nil or house.components.ty_house_residents == nil then
		print("[ty] no ty_house nearby")
		return
	end
	prefab_name = prefab_name or "ty_fisherman"
	local npc = SpawnPrefab(prefab_name)
	if npc == nil then
		print("[ty] failed to spawn " .. tostring(prefab_name))
		return
	end
	local ok, reason = house.components.ty_house_residents:Assign(npc, slot)
	if not ok then
		npc:Remove()
		print("[ty] assign failed: " .. tostring(reason))
		return
	end
	local used = house.components.ty_house_residents:FindSlotOf(npc)
	print(string.format("[ty] assigned %s to slot %d", prefab_name, used or -1))
end

function c_ty_house_info()
	local house = FindNearbyTyHouse()
	if house == nil or house.components.ty_house_residents == nil then
		print("[ty] no ty_house nearby")
		return
	end
	local residents = house.components.ty_house_residents
	local level = residents:GetLevel()
	print(string.format("[ty] house level=%d residents=%d", level, residents:CountResidents()))
	for i = 1, residents:GetSlotCount() do
		local unlocked = residents:IsSlotUnlocked(i)
		local npc = residents:GetResident(i)
		local home = npc ~= nil and residents:IsResidentHome(npc)
		print(string.format(
			"  slot %d: %s  npc=%s  home=%s  schedule=%s",
			i,
			unlocked and "UNLOCKED" or "locked",
			npc ~= nil and npc.prefab or "-",
			tostring(home),
			npc ~= nil and tostring(npc.ty_schedule or "diurnal") or "-"
		))
	end
end

function c_ty_fisherman_shop()
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	local x, y, z = player.Transform:GetWorldPosition()
	local angle = (player.Transform:GetRotation() or 0) * DEGREES
	local shop = SpawnPrefab("ty_fisherman_shop")
	if shop == nil then
		print("[ty] failed to spawn ty_fisherman_shop")
		return
	end
	shop.Transform:SetPosition(x + math.cos(angle) * 3, 0, z - math.sin(angle) * 3)
	print("[ty] spawned ty_fisherman_shop (unlicensed)")
end

function c_ty_license_shop()
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	local shop = FindEntity(player, 12, nil, { "ty_fisherman_shop" })
	if shop == nil then
		print("[ty] no ty_fisherman_shop nearby")
		return
	end
	if shop.components.ty_fisherman_shop == nil then
		print("[ty] shop has no ty_fisherman_shop component")
		return
	end
	shop.components.ty_fisherman_shop:SetLicensed(true)
	print("[ty] licensed shop (debug, free)")
end

local function SpawnTyNpcAhead(prefab_name)
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	local x, y, z = player.Transform:GetWorldPosition()
	local angle = (player.Transform:GetRotation() or 0) * DEGREES
	local ent = SpawnPrefab(prefab_name)
	if ent == nil then
		print("[ty] failed to spawn " .. tostring(prefab_name))
		return
	end
	ent.Transform:SetPosition(x + math.cos(angle) * 3, 0, z - math.sin(angle) * 3)
	if ent.components.knownlocations ~= nil then
		ent.components.knownlocations:RememberLocation("home", ent:GetPosition())
	end
	print("[ty] spawned " .. prefab_name)
end

-- 渔夫（玩家骨架），仅调试用，不挂小屋
function c_ty_fisherman()
	SpawnTyNpcAhead("ty_fisherman")
end

function c_ty_farmhouse()
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	local x, y, z = player.Transform:GetWorldPosition()
	local angle = (player.Transform:GetRotation() or 0) * DEGREES
	local house = SpawnPrefab("ty_farmhouse")
	if house == nil then
		print("[ty] failed to spawn ty_farmhouse")
		return
	end
	house.Transform:SetPosition(x + math.cos(angle) * 3, 0, z - math.sin(angle) * 3)
	print("[ty] spawned ty_farmhouse")
end

function c_ty_tugou()
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	local x, y, z = player.Transform:GetWorldPosition()
	local angle = (player.Transform:GetRotation() or 0) * DEGREES
	local dog = SpawnPrefab("ty_tugou")
	if dog == nil then
		print("[ty] failed to spawn ty_tugou")
		return
	end
	dog.Transform:SetPosition(x + math.cos(angle) * 3, 0, z - math.sin(angle) * 3)
	print("[ty] spawned ty_tugou")
end

function c_ty_pethouse()
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	local x, y, z = player.Transform:GetWorldPosition()
	local angle = (player.Transform:GetRotation() or 0) * DEGREES
	local house = SpawnPrefab("ty_pethouse")
	if house == nil then
		print("[ty] failed to spawn ty_pethouse")
		return
	end
	house.Transform:SetPosition(x + math.cos(angle) * 3, 0, z - math.sin(angle) * 3)
	print("[ty] spawned ty_pethouse")
end

function c_ty_shuntian()
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	local x, y, z = player.Transform:GetWorldPosition()
	local angle = (player.Transform:GetRotation() or 0) * DEGREES
	local house = SpawnPrefab("ty_residence_shuntian")
	if house == nil then
		print("[ty] failed to spawn ty_residence_shuntian")
		return
	end
	house.Transform:SetPosition(x + math.cos(angle) * 4, 0, z - math.sin(angle) * 4)
	print("[ty] spawned ty_residence_shuntian")
end


local function c_ty_spawn_resource_farm(prefab)
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	local x, y, z = player.Transform:GetWorldPosition()
	local angle = (player.Transform:GetRotation() or 0) * DEGREES
	local farm = SpawnPrefab(prefab)
	if farm == nil then
		print("[ty] failed to spawn " .. prefab)
		return
	end
	farm.Transform:SetPosition(x + math.cos(angle) * 3, 0, z - math.sin(angle) * 3)
	print("[ty] spawned " .. prefab .. " (idle, needs workers)")
end

function c_ty_mine()
	c_ty_spawn_resource_farm("ty_mine")
end

function c_ty_forestfarm()
	c_ty_spawn_resource_farm("ty_forestfarm")
end

function c_ty_workplace_info()
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	local farm = FindEntity(player, 16, nil, { "ty_workplace" })
	if farm == nil or farm.components.ty_workplace == nil then
		print("[ty] no workplace nearby")
		return
	end
	local wp = farm.components.ty_workplace
	print(string.format(
		"[ty] %s workers=%d onduty=%d progress=%.2f harvestable=%s",
		farm.prefab,
		wp:CountWorkers(),
		wp:CountOnDuty(),
		wp.progress or 0,
		tostring(farm._harvestable ~= nil and farm._harvestable:value())
	))
	for i = 1, wp:GetMaxSlots() do
		local npc = wp:GetWorker(i)
		print(string.format("  slot %d: %s at_work=%s", i, npc ~= nil and npc.prefab or "-", tostring(npc ~= nil and npc._ty_at_work)))
	end
end

local function c_ty_spawn_tree(prefab)
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	local x, y, z = player.Transform:GetWorldPosition()
	local angle = (player.Transform:GetRotation() or 0) * DEGREES
	local tree = SpawnPrefab(prefab)
	if tree == nil then
		print("[ty] failed to spawn "..tostring(prefab))
		return
	end
	tree.Transform:SetPosition(x + math.cos(angle) * 3, 0, z - math.sin(angle) * 3)
	print("[ty] spawned "..prefab)
end

function c_ty_peachtree()
	c_ty_spawn_tree("ty_peachtree")
end

function c_ty_willow()
	c_ty_spawn_tree("ty_willow")
end

function c_ty_pine()
	c_ty_spawn_tree("ty_pine")
end

function c_ty_waterview()
	c_ty_spawn_tree("ty_waterview")
end

function c_ty_lake()
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	local x, y, z = player.Transform:GetWorldPosition()
	local angle = (player.Transform:GetRotation() or 0) * DEGREES
	local lake = SpawnPrefab("ty_lake")
	if lake == nil then
		print("[ty] failed to spawn ty_lake")
		return
	end
	local distance = 9
	lake.Transform:SetPosition(x + math.cos(angle) * distance, 0, z - math.sin(angle) * distance)
	print("[ty] spawned ty_lake")
end

function c_ty_garden_decor()
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	local x, y, z = player.Transform:GetWorldPosition()
	local angle = (player.Transform:GetRotation() or 0) * DEGREES
	local fx, fz = math.cos(angle), -math.sin(angle)
	local names = {
		"ty_frogstatue",
		{ prefab = "ty_frogstatue", skin = "ty_frogstatue_angry" },
		"ty_decor_lotus",
		"ty_pool_lotus",
		"ty_flower",
		"ty_hill",
		"ty_flower_tea",
		"ty_flower_white",
		"ty_hill_tree",
		"ty_lamppost",
	}
	for i, entry in ipairs(names) do
		local name = type(entry) == "table" and entry.prefab or entry
		local skin = type(entry) == "table" and entry.skin or nil
		local col = (i - 1) % 3
		local row = math.floor((i - 1) / 3)
		local side = (col - 1) * 5
		local forward = 4 + row * 5
		local inst = SpawnPrefab(name, skin, skin ~= nil and 0 or nil)
		if inst ~= nil then
			inst.Transform:SetPosition(x + fx * forward - fz * side, 0, z + fz * forward + fx * side)
		else
			print("[ty] failed to spawn "..name)
		end
	end
end

function c_ty_plough()
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	local item = c_give("ty_plough", 1)
	print("[ty] gave ty_plough")
	return item
end

function c_ty_turf(count)
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	count = count or 20
	local item = c_give("ty_turf", count)
	print(string.format("[ty] gave ty_turf x%d", count))
	return item
end

local function GiveTurf(prefab, count)
	local player = ConsoleCommandPlayer()
	if player == nil then
		return
	end
	count = count or 20
	local item = c_give(prefab, count)
	print(string.format("[ty] gave %s x%d", prefab, count))
	return item
end

function c_ty_turf_tiles(count)
	return GiveTurf("turf_ty_tiles", count)
end

function c_ty_turf_rocky(count)
	return GiveTurf("turf_ty_rocky", count)
end

function c_ty_turf_garden(count)
	return GiveTurf("turf_ty_garden", count)
end

function c_ty_turfs(count)
	count = count or 20
	c_ty_turf_tiles(count)
	c_ty_turf_rocky(count)
	c_ty_turf_garden(count)
end

function c_ty_prosperity(n)
	if TheWorld == nil or TheWorld.components.ty_prosperity == nil then
		print("[ty] ty_prosperity missing (host only)")
		return
	end
	local comp = TheWorld.components.ty_prosperity
	if n ~= nil then
		comp:Set(n)
	end
	local next_unlock = comp:GetNextUnlock()
	local next_str = next_unlock ~= nil
		and string.format("%s @ %d", tostring(next_unlock.id), next_unlock.threshold or 0)
		or "none"
	print(string.format("[ty] prosperity=%d next=%s", comp:Get(), next_str))
	return comp:Get()
end

function c_ty_prosperity_add(n)
	if TheWorld == nil or TheWorld.components.ty_prosperity == nil then
		print("[ty] ty_prosperity missing (host only)")
		return
	end
	n = n or 10
	local value = TheWorld.components.ty_prosperity:Add(n, "debug")
	print(string.format("[ty] prosperity += %d -> %d", n, value))
	return value
end
