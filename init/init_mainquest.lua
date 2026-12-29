-- 主线任务板。全员共享，任务可并行完成。
-- 新增任务：在 tasks 里加一条，并补上文案。已有 kind 只需改参数。
-- kind:
--   flag        完成一次事件后记下。flag 为内部标记名。
--   exists      世界上存在 tag 对应的建筑。
--   count       统计数量。count 为 housed / assigned / licensed。
--   prosperity  繁荣度达到当前档。此类任务本身不再发放繁荣度。
-- ranks 存在时，该任务完成后升级到下一档，全部完成后才沉底。
-- goal 为当前档需要达到的数量；普通任务默认 1。
TUNING.TY_MAINQUEST = {
	radius = 16,
	tasks = {
		{ id = "till_paddy", order = 10, kind = "flag", flag = "till", near_quest = true, prosperity = 10, text = "TY_MQ_TILL" },
		{ id = "plant_rice", order = 20, kind = "flag", flag = "plant", near_quest = true, prosperity = 10, text = "TY_MQ_PLANT" },
		{ id = "place_house", order = 30, kind = "flag", flag = "place_house", prosperity = 20, text = "TY_MQ_PLACE_HOUSE" },
		{ id = "build_forest", order = 40, kind = "exists", tag = "ty_forestfarm", prosperity = 15, text = "TY_MQ_BUILD_FOREST" },
		{ id = "build_mine", order = 50, kind = "exists", tag = "ty_mine", prosperity = 15, text = "TY_MQ_BUILD_MINE" },
		{ id = "license_shop", order = 60, kind = "count", count = "licensed", goal = 1, prosperity = 15, text = "TY_MQ_LICENSE_SHOP" },
		{ id = "assign_worker", order = 70, kind = "count", count = "assigned", goal = 1, prosperity = 15, text = "TY_MQ_ASSIGN" },
		{ id = "harvest_forest", order = 80, kind = "flag", flag = "harvest_forest", prosperity = 15, text = "TY_MQ_HARVEST_FOREST" },
		{ id = "harvest_mine", order = 90, kind = "flag", flag = "harvest_mine", prosperity = 15, text = "TY_MQ_HARVEST_MINE" },
		{ id = "harvest_rice", order = 100, kind = "flag", flag = "harvest_rice", prosperity = 20, text = "TY_MQ_HARVEST_RICE" },
		{ id = "stock_fish", order = 110, kind = "flag", flag = "stock_fish", prosperity = 20, text = "TY_MQ_STOCK_FISH" },
		{
			id = "house_residents",
			order = 120,
			kind = "count",
			count = "housed",
			text = "TY_MQ_HOUSE",
			ranks = {
				{ goal = 1, prosperity = 20, text = "TY_MQ_HOUSE_1" },
				{ goal = 3, prosperity = 30, text = "TY_MQ_HOUSE_3" },
				{ goal = 5, prosperity = 40, text = "TY_MQ_HOUSE_5" },
			},
		},
		{
			id = "prosperity_stage",
			order = 130,
			kind = "prosperity",
			text = "TY_MQ_PROSPERITY",
			ranks = {
				{ goal = 20, prosperity = 0, text = "TY_MQ_PROSPERITY_1" },
				{ goal = 80, prosperity = 0, text = "TY_MQ_PROSPERITY_2" },
				{ goal = 160, prosperity = 0, text = "TY_MQ_PROSPERITY_3" },
				{ goal = 260, prosperity = 0, text = "TY_MQ_PROSPERITY_4" },
				{ goal = 380, prosperity = 0, text = "TY_MQ_PROSPERITY_5" },
			},
		},
	},
	-- 繁荣度达到门槛后，玩家在主线页领取，奖励从顺天府吐出。
	stages = {
		{
			id = "stage_1",
			threshold = 20,
			rewards = {
				{ prefab = "ty_house_kit", kit = { level = 1, slots = { [3] = "ty_fisherman" } } },
			},
		},
		{
			id = "stage_2",
			threshold = 80,
			rewards = {
				{ prefab = "transistor", count = 1 },
				{ prefab = "ty_fish_seed", count = 2 },
			},
		},
		{
			id = "stage_3",
			threshold = 160,
			rewards = {
				{ prefab = "ty_shrimp_seed", count = 2 },
				{ prefab = "goldnugget", count = 4 },
			},
		},
		{
			id = "stage_4",
			threshold = 260,
			rewards = {
				{ prefab = "ty_house_kit", kit = { level = 1, slots = { [3] = "ty_farmwife" } } },
			},
		},
		{
			id = "stage_5",
			threshold = 380,
			rewards = {
				{ prefab = "goldnugget", count = 8 },
				{ prefab = "ty_rice_seeds_2", count = 4 },
			},
		},
	},
	-- 首次任务之外，重复劳作继续缓慢增加繁荣度。
	repeat_prosperity = {
		rice_harvest = 1,
		workplace_harvest = 1,
	},
}

TUNING.TY_MAINQUEST_RADIUS = TUNING.TY_MAINQUEST.radius

-- HUD「下一解锁」与主线阶段保持一致
TUNING.TY_PROSPERITY_UNLOCKS = {}
for _, stage in ipairs(TUNING.TY_MAINQUEST.stages) do
	table.insert(TUNING.TY_PROSPERITY_UNLOCKS, {
		id = stage.id,
		threshold = stage.threshold,
	})
end
