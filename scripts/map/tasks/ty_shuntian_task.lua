--[[
	顺天府独立地形分支（大陆草原、偏中期）

	对齐官方「Lightning Bluff / Badlands」：自己的 Task + 固定核心 Room。
	lock 用 PIGKING + TIER2（猪王后，偏中期），比叠三道战斗锁更容易挂上故事图。
]]

AddTask("Ty Shuntian", {
	locks = { LOCKS.PIGKING, LOCKS.TIER2 },
	keys_given = { KEYS.TIER3 },
	room_choices = {
		["TyShuntianCore"] = 1,
		["TyShuntianGrass"] = 2,
	},
	room_bg = WORLD_TILES.GRASS,
	background_room = "TyShuntianGrass",
	colour = { r = 0.4, g = 0.75, b = 0.35, a = 1 },
})
