--[[
	顺天府地形房间（草原小镇）
	核心房间放置府衙；地形生成后在整个顺天府陆地生成小镇。
	随机杂物密度读 TUNING.TY_SHUNTIAN_TOWN.core_distributepercent
]]

local town = (TUNING ~= nil and TUNING.TY_SHUNTIAN_TOWN) or {}
local core_density = town.core_distributepercent or 0.015

AddRoom("TyShuntianCore", {
	colour = { r = 0.45, g = 0.75, b = 0.35, a = 0.5 },
	value = WORLD_TILES.GRASS,
	tags = { "RoadPoison" },
	required_prefabs = { "ty_residence_shuntian" },
	contents = {
		countstaticlayouts = {
			["TyShuntianPlaza"] = 1,
		},
		distributepercent = core_density,
		distributeprefabs = {
			flower = 0.5,
			fireflies = 0.05,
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
