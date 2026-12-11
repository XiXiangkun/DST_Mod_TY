--[[
	渔夫小屋 / 铺面配方
]]

local function FindExistingFishermanHouse()
	return TheSim:FindFirstEntityWithTag("ty_fisherman_house")
end

local function CanBuildFishermanHouse(recipe, builder, pt, rotation, prototyper, skin)
	if FindExistingFishermanHouse() ~= nil then
		return false, "TY_FISHERMAN_HOUSE_EXISTS"
	end
	return true
end

local function FishermanHousePlacerTest(pt, rot)
	return FindExistingFishermanHouse() == nil
end

AddRecipe2(
	"ty_fisherman_house",
	{
		Ingredient("boards", 4),
		Ingredient("cutstone", 2),
	},
	TECH.SCIENCE_ONE,
	{
		placer = "ty_fisherman_house_placer",
		min_spacing = 2,
		canbuild = CanBuildFishermanHouse,
		testfn = FishermanHousePlacerTest,
	},
	{ "STRUCTURES" }
)

-- 通用民宅（空房，多居民槽位）
AddRecipe2(
	"ty_house",
	{
		Ingredient("boards", 4),
		Ingredient("cutstone", 2),
	},
	TECH.SCIENCE_ONE,
	{
		placer = "ty_house_placer",
		min_spacing = 2,
	},
	{ "STRUCTURES" }
)

AddRecipe2(
	"ty_fisherman_shop",
	{
		Ingredient("boards", 3),
		Ingredient("rope", 1),
	},
	TECH.SCIENCE_ONE,
	{
		placer = "ty_fisherman_shop_placer",
		min_spacing = 1.5,
	},
	{ "STRUCTURES" }
)

AddRecipe2(
	"ty_turf",
	{
		Ingredient("rocks", 2),
		Ingredient("cutstone", 1),
	},
	TECH.SCIENCE_ONE,
	{
		numtogive = 4,
		-- 暂用官方地皮图标，自制图标做好后再换
		image = "turf_rocky.tex",
	},
	{ "STRUCTURES", "DECOR" }
)

-- 三种可铺地皮（AddTile turf_def 自动生成 turf_ty_*）
AddRecipe2(
	"turf_ty_tiles",
	{
		Ingredient("cutstone", 1),
		Ingredient("rocks", 1),
	},
	TECH.SCIENCE_ONE,
	{
		numtogive = 4,
		image = "turf_checkerfloor.tex",
	},
	{ "DECOR" }
)

AddRecipe2(
	"turf_ty_rocky",
	{
		Ingredient("rocks", 3),
	},
	TECH.SCIENCE_ONE,
	{
		numtogive = 4,
		image = "turf_rocky.tex",
	},
	{ "DECOR" }
)

AddRecipe2(
	"turf_ty_garden",
	{
		Ingredient("poop", 1),
		Ingredient("log", 1),
	},
	TECH.SCIENCE_ONE,
	{
		numtogive = 4,
		image = "turf_deciduous.tex",
	},
	{ "DECOR" }
)

AddRecipe2(
	"ty_pethouse",
	{
		Ingredient("boards", 3),
		Ingredient("cutgrass", 2),
	},
	TECH.SCIENCE_ONE,
	{
		placer = "ty_pethouse_placer",
		min_spacing = 1.5,
	},
	{ "STRUCTURES" }
)

local function FindExistingShuntian()
	return TheSim:FindFirstEntityWithTag("ty_residence_shuntian")
end

local function CanBuildShuntian(recipe, builder, pt, rotation, prototyper, skin)
	if FindExistingShuntian() ~= nil then
		return false, "TY_RESIDENCE_SHUNTIAN_EXISTS"
	end
	return true
end

local function ShuntianPlacerTest(pt, rot)
	return FindExistingShuntian() == nil
end

AddRecipe2(
	"ty_residence_shuntian",
	{
		Ingredient("boards", 8),
		Ingredient("cutstone", 6),
		Ingredient("goldnugget", 4),
	},
	TECH.SCIENCE_ONE,
	{
		placer = "ty_residence_shuntian_placer",
		min_spacing = 3,
		canbuild = CanBuildShuntian,
		testfn = ShuntianPlacerTest,
	},
	{ "STRUCTURES" }
)
