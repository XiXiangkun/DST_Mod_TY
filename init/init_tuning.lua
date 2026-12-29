
-- 水田水位
-- loss：每天自然蒸发；summer 再乘倍率
-- rain：满雨强每天 +1.0（再乘 precipitationrate）
-- can：浇水壶每次 +0.125（干→满约 8 次）
-- wet：达到该水位才切湿田外观 / 水稻恢复生长
TUNING.TY_PADDY_WATER_LOSS_PER_DAY = 0.2
TUNING.TY_PADDY_SUMMER_LOSS_MULT = 1.5
TUNING.TY_PADDY_RAIN_GAIN_PER_DAY = 1.0
TUNING.TY_PADDY_CAN_WATER_AMOUNT = 0.125
TUNING.TY_PADDY_WET_THRESHOLD = 0.01
TUNING.TY_PADDY_CREATURE_RIPPLE = GetModConfigData("paddy_creature_ripple") ~= false

-- 水稻：种下到 tall 共 5 天（seed/sprout/small/med 各 1.25 天）
-- winter_speed：1~4 期冬天生长倍率，5 期恒为 1
TUNING.TY_RICE_GROW_DAYS = 5
TUNING.TY_RICE_STAGE_TIME = (TUNING.TOTAL_DAY_TIME or 480) * (TUNING.TY_RICE_GROW_DAYS / 4)
TUNING.TY_RICE_WINTER_SPEED = {
	[1] = 0.2,
	[2] = 0.3,
	[3] = 0.5,
	[4] = 0.8,
	[5] = 1,
}

-- 水田养殖（一格一塘）
-- 繁殖：湿田每 1 天 +1；鱼上限 4（约 4 天满）、虾上限 2（约 2 天满）
TUNING.TY_AQUA_BREED_TIME = (TUNING.TOTAL_DAY_TIME or 480)
TUNING.TY_AQUA_FISH_MAX = 4
TUNING.TY_AQUA_SHRIMP_MAX = 2
TUNING.TY_AQUA_FISH_DROP = "ty_grass_carp"
TUNING.TY_AQUA_SHRIMP_DROP = "wobster_sheller_land"

-- 渔夫
TUNING.TY_FISHERMAN_WALK_SPEED = 3
TUNING.TY_FISHERMAN_RUN_SPEED = 5
TUNING.TY_FISHERMAN_WANDER_DIST = 16
TUNING.TY_FISHERMAN_LEASH_MAX = 24
TUNING.TY_FISHERMAN_LEASH_RETURN = 12
TUNING.TY_FISHERMAN_FACE_DIST = 4
TUNING.TY_FISHERMAN_KEEP_FACE_DIST = 8
TUNING.TY_FISHERMAN_HOUSE_RESPAWN = (TUNING.TOTAL_DAY_TIME or 480) * 4

-- 渔夫铺面
TUNING.TY_FISHERMAN_SHOP_SCALE = 0.75
TUNING.TY_FISHERMAN_SHOP_LOCK_TIME = 45
TUNING.TY_FISHERMAN_SHOP_INTERACT_DIST = 3.5
TUNING.TY_NPC_HOUSE_INTERACT_DIST = 4
TUNING.TY_FISHERMAN_SHOP_CURRENCY = "goldnugget"
TUNING.TY_FISHERMAN_SHOP_LICENSE_ITEM = "transistor"
TUNING.TY_FISHERMAN_SHOP_LICENSE_COST = 1
TUNING.TY_FISHERMAN_SHOP_COMMON_SLOTS = 10
TUNING.TY_FISHERMAN_SHOP_RARE_SLOTS = 2
TUNING.TY_FISHERMAN_SHOP_COLS = 4
TUNING.TY_FISHERMAN_SHOP_ROWS = 3
-- 普通池 / 稀有池：price=金块单价，stock=出现时库存
TUNING.TY_FISHERMAN_SHOP_COMMON = {
	{ prefab = "oceanfish_small_1_inv", price = 1, stock = 3 },
	{ prefab = "oceanfish_small_2_inv", price = 1, stock = 2 },
	{ prefab = "oceanfish_small_3_inv", price = 1, stock = 3 },
	{ prefab = "oceanfish_small_4_inv", price = 1, stock = 2 },
	{ prefab = "fish", price = 1, stock = 3 },
	{ prefab = "fish_cooked", price = 1, stock = 2 },
	{ prefab = "fishmeat_small", price = 1, stock = 3 },
	{ prefab = "fishmeat_small_cooked", price = 1, stock = 2 },
	{ prefab = "fishmeat_small_dried", price = 2, stock = 2 },
	{ prefab = "fishmeat", price = 2, stock = 2 },
	{ prefab = "fishmeat_cooked", price = 2, stock = 2 },
	{ prefab = "fishmeat_dried", price = 3, stock = 1 },
	{ prefab = "eel", price = 2, stock = 2 },
	{ prefab = "eel_cooked", price = 2, stock = 1 },
}
TUNING.TY_FISHERMAN_SHOP_RARE = {
	{ prefab = "ty_fish_seed", price = 5, stock = 1 },
	{ prefab = "ty_shrimp_seed", price = 5, stock = 1 },
}

-- 农妇 / 农家
TUNING.TY_FARMWIFE_WALK_SPEED = 3
TUNING.TY_FARMWIFE_RUN_SPEED = 5
TUNING.TY_FARMWIFE_WANDER_DIST = 16
TUNING.TY_FARMWIFE_LEASH_MAX = 24
TUNING.TY_FARMWIFE_LEASH_RETURN = 12
TUNING.TY_FARMWIFE_FACE_DIST = 4
TUNING.TY_FARMWIFE_KEEP_FACE_DIST = 8
TUNING.TY_FARMHOUSE_RESPAWN = (TUNING.TOTAL_DAY_TIME or 480) * 4

-- 大黄狗
TUNING.TY_TUGOU_HEALTH = 300
TUNING.TY_TUGOU_DAMAGE = 25
TUNING.TY_TUGOU_ATTACK_PERIOD = 2
TUNING.TY_TUGOU_ATTACK_RANGE = 3
TUNING.TY_TUGOU_HIT_RANGE = 4.5
TUNING.TY_TUGOU_HIT_RECOVERY = 1
TUNING.TY_TUGOU_WALK_SPEED = 4
TUNING.TY_TUGOU_RUN_SPEED = 8
TUNING.TY_TUGOU_SCALE = 1.35
TUNING.TY_TUGOU_TARGET_DIST = 16
TUNING.TY_TUGOU_KEEP_TARGET_DIST = 24
TUNING.TY_TUGOU_WANDER_DIST = 20

-- 矿场 / 林场：平时不可采；每 2 天可采集 10~13 次
TUNING.TY_MINE_REGEN_DAYS = 2
TUNING.TY_MINE_LOOT_MIN = 10
TUNING.TY_MINE_LOOT_MAX = 13

TUNING.TY_FORESTFARM_REGEN_DAYS = 2
TUNING.TY_FORESTFARM_LOOT_MIN = 10
TUNING.TY_FORESTFARM_LOOT_MAX = 13
TUNING.TY_FORESTFARM_PINECONE_CHANCE = 0.2

-- 犁：持犁移速倍率、攻击伤害（占手）
TUNING.TY_PLOUGH_SPEED_MULT = 0.3
-- TUNING.TY_PLOUGH_DAMAGE = 17

-- 繁荣度：逻辑无上限；HUD 固定 5 位，超过显示 99999
TUNING.TY_PROSPERITY_DISPLAY_MAX = 99999
TUNING.TY_PROSPERITY_DIGITS = 5
-- 解锁表（按 threshold 升序；第一期 UI 只读下一档，不执行解锁）
TUNING.TY_PROSPERITY_UNLOCKS = {
	{ id = "placeholder_1", threshold = 100 },
	{ id = "placeholder_2", threshold = 500 },
	{ id = "placeholder_3", threshold = 1000 },
}

-- 主线：顺天府水田引导判定半径
TUNING.TY_MAINQUEST_RADIUS = 16

--------------------------------------------------------------------------
-- 顺天府小镇（世界生成）
-- 地形生成后，街道沿顺天府的陆地延伸；重新生成世界后生效。
-- 未特别注明的距离单位均为地皮格（1 格 = 4 个世界单位）。
-- 地皮名对应 WORLD_TILES：ROAD 鹅卵石路，TY_TILES 地砖，TY_GARDEN 花园，GRASS 草地
TUNING.TY_SHUNTIAN_TOWN = {
	-- 街道
	road_width = 2,          -- 1~4
	max_radius = 0,          -- 小镇最大半径；0 表示覆盖整个顺天府陆地
	street_spacing = 12,     -- 街道分支之间的大致间距，越大街道越少
	max_branches = 12,       -- 最多连接多少个分支区域
	turn_cost = 2.5,         -- 转弯代价，越大街道越直
	edge_avoidance = 2,      -- 街道避开地形边缘的程度
	extend_streets = true,   -- 街道末端继续向地形边缘延伸
	extension_length = 8,    -- 每条街道末端最多继续延伸的长度
	loop_count = 2,          -- 额外连接的环形街道数量

	-- 中心广场和不规则边界
	plaza_half = 3,          -- 府衙广场的大致半径
	edge_width = 3,          -- 街道两侧花园地皮的基础宽度
	edge_variation = 1.5,    -- 花园边界的起伏程度
	farming_space = true,    -- 在任务农夫附近留出开垦水田的空地

	road_tile = "ROAD",
	plaza_tile = "TY_TILES",
	yard_tile = "TY_GARDEN",
	park_tile = "GRASS",

	-- 核心房间尽量干净，布景由生成器自己摆
	core_distributepercent = 0.015,
	-- 城郊草地房间数量
	grass_rooms = 3,

	-- 沿街建筑，按顺序放置；spacing 为与其他建筑的最小间距
	building_spacing = 2.5,
	buildings = {
		{ prefab = "ty_residence_shuntian", plaza = true },
		{ prefab = "ty_fisherman_house", unique = true },
		{ prefab = "ty_fisherman_shop" },
		{ prefab = "ty_farmhouse" },
		{ prefab = "ty_house" },
		{ prefab = "ty_house" },
		{ prefab = "ty_pethouse" },
	},

	-- 求助场景：单独放在小镇边缘，用小路接到街道。
	-- u、v 以地皮格计，从这块地朝向街道的左前角算起；u 向右，v 向内。
	-- barren = true 时使用官方枯萎外观。
	quest_plot = {
		enabled = true,
		width = 6,
		depth = 5,
		min_distance = 10,       -- 与小镇中心的最小距离
		edge_clearance = 5,      -- 优先放在离地形边缘不超过这么多格的位置
		connect_distance = 8,    -- 接到街道的小路最长格数
		tile = "GRASS",
		path_tile = "ROAD",
		-- 中间留给玩家开垦的空地，范围内不摆放物体
		till = { u0 = 1.6, v0 = 2.1, u1 = 4.4, v1 = 3.8 },
	},
	quest = {
		{ prefab = "ty_quest_farmer", u = 3.0, v = 0.9 },
		{ prefab = "ty_plough",       u = 1.5, v = 0.8 },
		{ prefab = "wateringcan",     u = 4.5, v = 0.8 },
		{ prefab = "ty_rice_seeds_1", u = 2.2, v = 1.5 },
		{ prefab = "ty_rice_seeds_1", u = 3.0, v = 1.6 },
		{ prefab = "ty_rice_seeds_1", u = 3.8, v = 1.5 },
		{ prefab = "pumpkin_lantern", u = 5.2, v = 0.45 },
		{ prefab = "berrybush", u = 0.6, v = 4.3, barren = true },
		{ prefab = "berrybush", u = 2.0, v = 4.4, barren = true },
		{ prefab = "berrybush", u = 4.0, v = 4.4, barren = true },
		{ prefab = "berrybush", u = 5.4, v = 4.2, barren = true },
		{ prefab = "grass", u = 0.5, v = 2.6, barren = true },
		{ prefab = "grass", u = 5.5, v = 2.8, barren = true },
		{ prefab = "grass", u = 0.7, v = 3.5, barren = true },
		{ prefab = "twigs", u = 1.1, v = 3.9 },
		{ prefab = "twigs", u = 4.9, v = 3.7 },
		{ prefab = "twigs", u = 5.3, v = 1.8 },
	},

	-- 木栅栏小院。每个小院的门直接朝向街道。
	courtyards = {
		enabled = true,
		gap = 0,                 -- 相邻小院之间额外留出的地皮格数
		connect_distance = 8,    -- 街道旁空间不足时，允许用多长的小路连接院门和街道；0 表示关闭
		spread = 10,             -- 小院之间希望保持的距离
		mirror = true,           -- 随机左右镜像
		fence = "fence",
		gate = "fence_gate",
		gate_width = 2,          -- 1 为单门，2 为双开门
		gate_open = false,       -- 初始是否打开院门
		tile = "TY_GARDEN",
		path_tile = "ROAD",
		path_length = 2,         -- 从院门向内铺设的小径长度

		-- 每一项是一种小院布景，默认各生成 1 个。
		-- 添加、删除或复制下面的条目即可改变小院；count 可设置该布景生成的数量。
		-- enabled = false 可暂时关闭某一种小院。
		-- width：沿街道方向的宽度；depth：向内的深度。
		-- objects：填写物体和数量，位置会自动安排，并留出院门进入的通道。
		-- 如需指定位置，可额外填写 u、v：从院子左前角计算，u 沿街道向右，v 向院子内部。
		-- 每个小院还可单独填写 gate_index（院门在第几格）、tile、path_tile、path_length。
		-- fenced：true 生成围栏和院门，false 生成开放式庭院。
		-- fence：围栏类型，"fence" 木栅栏，"wall_wood" 木墙，"wall_hay" 草墙，"wall_stone" 石墙。
		-- 宅子位置：u、v 的单位是地皮格。u 从左侧向右，v 从院门一侧向院子内部；删除 u、v 则自动摆放。
		-- mirror：小院可单独设置是否随机左右镜像；false 时保持填写的左右位置。
		-- ty_lake 会自动在湖中央生成翠庭水榭。
		templates = {
			{
				name = "湖景院",
				count = 1,
				width = 6, depth = 6,
				tile = "TY_GARDEN",
				fenced = false,
				-- fence = "wall_wood",
				objects = {
					{ prefab = "ty_house", count = 1 }, -- 民宅
					{ prefab = "ty_lake", count = 1 }, -- 翠庭湖 + 翠庭水榭
					{ prefab = "ty_hill", count = 1 }, -- 庭院假山
				},
			},
			{
				name = "蛙石荷花院",
				count = 1,
				width = 5, depth = 5,
				tile = "TY_GARDEN",
				fenced = false,
				-- fence = "fence",
				objects = {
					{ prefab = "ty_house", count = 1, u = 1.25, v = 3 }, -- 民宅
					{ prefab = "ty_frogstatue",       count = 1 }, -- 眠蛙石像
					{ prefab = "ty_frogstatue", skin = "ty_frogstatue_angry", count = 1 }, -- 怒蛙石像
					{ prefab = "ty_decor_lotus",      count = 1 }, -- 荷花水缸
				},
			},
			{
				name = "桃树院",
				count = 1,
				width = 6, depth = 4,
				tile = "TY_GARDEN",
				fenced = false,
				-- fence = "fence",
				objects = {
					{ prefab = "ty_house", count = 1, u = 3, v = 3 }, -- 民宅
					{ prefab = "ty_peachtree", count = 3 }, -- 桃树
				},
			},
		},

		-- 自动摆放时使用的物体占用半径，单位为世界单位
		object_spacing = 1,      -- 院内物体之间额外留出的距离，单位为世界单位
		default_radius = 0.8,
		object_radii = {
			ty_lake = 4.1,
			ty_hill = 1.3,
			ty_house = 1.5,
			ty_fisherman_house = 1.5,
			ty_farmhouse = 1.5,
			ty_fisherman_shop = 1.2,
			ty_pethouse = 0.8,
			ty_frogstatue = 0.7,
			ty_decor_lotus = 1,
			ty_pool_lotus = 1.3,
			ty_flower = 0.5,
			ty_flower_tea = 0.5,
			ty_flower_white = 0.5,
			ty_hill_tree = 1.69,
			ty_lamppost = 0.4,
			ty_peachtree = 1,
			ty_willow = 1,
			ty_pine = 1,
			pumpkin_lantern = 0.4,
			flower = 0.3,
		},
	},

	-- 公园：沿街的不规则草地，中央放置翠庭湖（自动生成水榭）
	park = true,
	park_radius = 3,
	park_lake = true,

	-- 沿街 / 院落布景
	scenery = {
		roadside_trees = { prefab = "ty_peachtree", spacing = 3, max = 16 },
		yard_trees = {
			{ prefab = "ty_willow", count = 4 },
			{ prefab = "ty_pine", count = 3 },
		},
		park_prefabs = {
			{ prefab = "flower", count = 8 },
			{ prefab = "ty_peachtree", count = 2 },
			{ prefab = "sapling", count = 3 },
		},
		lamps = { prefab = "pumpkin_lantern", spacing = 5, max = 12 },
		yard_clutter = {
			{ prefab = "grass", count = 4 },
			{ prefab = "berrybush", count = 2 },
		},
	},

	-- 生成小镇时清除的原生杂物；其他原有实体会保留并避开
	clear_prefabs = {
		"flower", "flower_evil", "grass", "sapling", "twiggytree",
		"berrybush", "berrybush_juicy", "carrot_planted", "flint", "rocks",
		"rock1", "rock2", "rock_flintless", "deciduoustree", "evergreen",
		"evergreen_sparse", "blue_mushroom", "green_mushroom", "red_mushroom",
		"twigs", "cutgrass", "petals",
	},
	-- 不阻挡建造、也不需要清除的环境实体
	ignore_prefabs = { "fireflies", "butterfly", "birds", "crow", "robin", "robin_winter", "canary" },
}

-- 生产建筑派工
TUNING.TY_WORKPLACE_MAX_WORKERS = 3
TUNING.TY_WORKPLACE_INTERACT_DIST = 4
-- 单名默认效率工人、全勤时大约 2 天攒满一季可采
TUNING.TY_WORKPLACE_PROGRESS_PER_DAY = 0.5
TUNING.TY_NPC_WORK_RATE_DEFAULT = 1
