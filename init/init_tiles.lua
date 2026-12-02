-- 水田地皮：类似耕地，不可挖取
-- TY_PADDY      偏湿 100%~50%（noise_ty_paddy）
-- TY_PADDY_50   偏干 50%~湿阈值（noise_ty_paddy_50）
-- TY_PADDY_DRY  干涸（官方 quagmire_parkstone_noise）
--
-- 装饰铺面（可挖取）：
-- TY_TILES      levels/textures/ty_tiles.tex
-- TY_ROCKY      levels/textures/ty_rocky.tex
-- TY_GARDEN     levels/textures/ty_garden.tex

if WORLD_TILES.TY_PADDY ~= nil then
	return
end

local function AddWetPaddyTile(id, ground_name, noise)
	AddTile(
		id,
		"LAND",
		{ ground_name = ground_name },
		{
			name = "pebble",
			noise_texture = noise,
			runsound = "dontstarve/movement/run_marsh",
			walksound = "dontstarve/movement/walk_marsh",
			snowsound = "dontstarve/movement/run_ice",
			mudsound = "dontstarve/movement/run_mud",
			cannotbedug = true,
		},
		{
			name = "map_edge",
			noise_texture = noise,
		}
	)
end

AddWetPaddyTile("TY_PADDY", "Ty Paddy", "noise_ty_paddy")
AddWetPaddyTile("TY_PADDY_50", "Ty Paddy 50", "noise_ty_paddy_50")

AddTile(
	"TY_PADDY_DRY",
	"LAND",
	{ ground_name = "Ty Paddy Dry" },
	{
		name = "pebble",
		noise_texture = "quagmire_parkstone_noise",
		runsound = "dontstarve/movement/run_dirt",
		walksound = "dontstarve/movement/walk_dirt",
		snowsound = "dontstarve/movement/run_ice",
		mudsound = "dontstarve/movement/run_mud",
		cannotbedug = true,
	},
	{
		name = "map_edge",
		noise_texture = "quagmire_parkstone_mini",
	}
)

--------------------------------------------------------------------------
-- 可铺可挖的装饰地皮（自动生成 turf_ty_* 物品）

local function AddDecorTurf(id, ground_name, noise, ground_tex, turf_anim, invicon, flooring, hard, runsound, walksound)
	AddTile(
		id,
		"LAND",
		{ ground_name = ground_name },
		{
			name = ground_tex,
			noise_texture = noise,
			runsound = runsound,
			walksound = walksound,
			snowsound = "dontstarve/movement/run_ice",
			mudsound = "dontstarve/movement/run_mud",
			flooring = flooring or nil,
			hard = hard or nil,
		},
		{
			name = "map_edge",
			noise_texture = noise,
		},
		{
			name = string.lower(id),
			anim = turf_anim,
			bank_build = "turf",
			invicon_override = invicon,
			pickupsound = hard and "rock" or "vegetation_grassy",
		}
	)
end

AddDecorTurf(
	"TY_TILES",
	"Ty Tiles",
	"ty_tiles",
	"blocky",
	"checker",
	"checkerfloor",
	true,
	true,
	"dontstarve/movement/run_marble",
	"dontstarve/movement/walk_marble"
)

AddDecorTurf(
	"TY_ROCKY",
	"Ty Rocky",
	"ty_rocky",
	"rocky",
	"rocky",
	"rocky",
	false,
	true,
	"dontstarve/movement/run_dirt",
	"dontstarve/movement/walk_dirt"
)

AddDecorTurf(
	"TY_GARDEN",
	"Ty Garden",
	"ty_garden",
	"deciduous",
	"deciduous",
	"deciduous",
	false,
	false,
	"dontstarve/movement/run_dirt",
	"dontstarve/movement/walk_dirt"
)

ChangeTileRenderOrder(WORLD_TILES.TY_PADDY, WORLD_TILES.FARMING_SOIL)
ChangeTileRenderOrder(WORLD_TILES.TY_PADDY_50, WORLD_TILES.FARMING_SOIL)
ChangeTileRenderOrder(WORLD_TILES.TY_PADDY_DRY, WORLD_TILES.FARMING_SOIL)

-- 铺面压在普通地面之上
ChangeTileRenderOrder(WORLD_TILES.TY_TILES, WORLD_TILES.CHECKER)
ChangeTileRenderOrder(WORLD_TILES.TY_ROCKY, WORLD_TILES.ROCKY)
ChangeTileRenderOrder(WORLD_TILES.TY_GARDEN, WORLD_TILES.DECIDUOUS)
