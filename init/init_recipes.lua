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

-- 通用民宅改为宅子套件来源（主线奖励等），不再手搓配方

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
	"ty_forestfarm",
	{
		Ingredient("boards", 4),
		Ingredient("log", 8),
		Ingredient("rope", 2),
	},
	TECH.SCIENCE_ONE,
	{
		placer = "ty_forestfarm_placer",
		min_spacing = 2.5,
		image = "cutgrass.tex",
	},
	{ "STRUCTURES" }
)

AddRecipe2(
	"ty_mine",
	{
		Ingredient("boards", 4),
		Ingredient("cutstone", 4),
		Ingredient("rocks", 8),
	},
	TECH.SCIENCE_ONE,
	{
		placer = "ty_mine_placer",
		min_spacing = 2.5,
		image = "rocks.tex",
	},
	{ "STRUCTURES" }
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

-- 园林装饰
local GARDEN_DECOR = {
	{ name = "ty_frogstatue", ingredients = { { "cutstone", 2 }, { "rocks", 3 } }, spacing = 1.5, tech = TECH.SCIENCE_ONE },
	{ name = "ty_decor_lotus", ingredients = { { "cutstone", 2 }, { "petals", 4 } }, spacing = 2, tech = TECH.SCIENCE_ONE },
	{ name = "ty_pool_lotus", ingredients = { { "cutstone", 4 }, { "petals", 6 } }, spacing = 3, tech = TECH.SCIENCE_ONE },
	{ name = "ty_flower", ingredients = { { "petals", 4 }, { "cutgrass", 2 } }, spacing = 1, tech = TECH.NONE },
	{ name = "ty_hill", ingredients = { { "cutstone", 4 }, { "rocks", 6 } }, spacing = 3, tech = TECH.SCIENCE_ONE },
	{ name = "ty_hill_tree", ingredients = { { "cutstone", 3 }, { "rocks", 4 }, { "petals", 4 } }, spacing = 3, tech = TECH.SCIENCE_ONE, image = "ty_hill.tex" },
}

AddRecipe2(
	"ty_lamppost",
	{
		Ingredient("cutstone", 2),
		Ingredient("goldnugget", 1),
	},
	TECH.SCIENCE_ONE,
	{
		placer = "ty_lamppost_placer",
		min_spacing = 1,
		image = "pumpkin_lantern.tex",
	},
	{ "DECOR" }
)

for _, def in ipairs(GARDEN_DECOR) do
	local ingredients = {}
	for _, ingredient in ipairs(def.ingredients) do
		table.insert(ingredients, Ingredient(ingredient[1], ingredient[2]))
	end
	AddRecipe2(
		def.name,
		ingredients,
		def.tech,
		{
			placer = def.name.."_placer",
			min_spacing = def.spacing,
			atlas = MODROOT.."images/inventoryimages/ty_garden_decor.xml",
			image = def.image or (def.name..".tex"),
		},
		{ "DECOR" }
	)
end
