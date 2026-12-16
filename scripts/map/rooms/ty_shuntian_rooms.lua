--[[
	顺天府地形房间（草原）
	写法对齐 Montfluv XiaociMountainArea / 官方 LightningBluffOasis：
	- required_prefabs 与静态布局里的 type 同名
	- countstaticlayouts 强制中心布局
]]

AddRoom("TyShuntianCore", {
	colour = { r = 0.45, g = 0.75, b = 0.35, a = 0.5 },
	value = WORLD_TILES.GRASS,
	tags = { "RoadPoison" },
	required_prefabs = { "ty_residence_shuntian" },
	contents = {
		countstaticlayouts = {
			["TyShuntianPlaza"] = 1,
		},
		-- 固定数量、房间内随机落点（草 / 树苗 / 浆果丛）
		countprefabs = {
			berrybush = function() return math.random(2, 3) end,
			grass = function() return math.random(5, 8) end,
			sapling = function() return math.random(5, 8) end,
		},
		distributepercent = 0.08,
		distributeprefabs = {
			flower = 0.4,
			deciduoustree = 0.08,
			fireflies = 0.02,
		},
	},
})

AddRoom("TyShuntianGrass", {
	colour = { r = 0.5, g = 0.8, b = 0.5, a = 0.5 },
	value = WORLD_TILES.GRASS,
	tags = { "ExitPiece" },
	contents = {
		distributepercent = 0.22,
		distributeprefabs = {
			flower = 0.15,
			grass = 0.25,
			sapling = 0.15,
			twiggytree = 0.1,
			berrybush = 0.04,
			berrybush_juicy = 0.02,
			carrot_planted = 0.03,
			flint = 0.03,
			deciduoustree = 0.2,
			evergreen = 0.08,
			fireflies = 0.02,
			blue_mushroom = 0.004,
			green_mushroom = 0.003,
			red_mushroom = 0.003,
		},
	},
})
