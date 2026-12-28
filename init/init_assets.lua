GLOBAL.SH_ITEMS_ATLAS = MODROOT.."images/inventoryimages/ty_items.xml"

Assets = {
	-- 物品
	Asset("ATLAS", "images/inventoryimages/ty_items.xml"),
	Asset("IMAGE", "images/inventoryimages/ty_items.tex"),
	-- 商店UI
	Asset("ATLAS", "images/ui/ty_shops.xml"),
	Asset("IMAGE", "images/ui/ty_shops.tex"),
	-- 介绍页UI
	Asset("ATLAS", "images/ui/ty_ui.xml"),
	Asset("IMAGE", "images/ui/ty_ui.tex"),
	-- 小地图图标
    Asset("IMAGE", "images/ty_minimaps.tex"),
    Asset("ATLAS", "images/ty_minimaps.xml"),
	-- 繁荣度 HUD 临时借用原版农产品秤数字动画
	Asset("ANIM", "anim/trophyscale_oversizedveggies.zip"),
}

local ITEMS = {
	"ty_coin",
	"ty_grass_carp",
	"ty_grass_carp_cooked",
	"ty_fish_seed",
	"ty_plough",
	"ty_shrimp_seed",
}

-- 常规物品
table.insert(Assets, Asset("ATLAS_BUILD", "images/inventoryimages/ty_items.xml", 256))
for _, v in ipairs(ITEMS) do
	RegisterInventoryItemAtlas("images/inventoryimages/ty_items.xml", v..".tex")
end

-- 园林装饰制作图标
table.insert(Assets, Asset("ATLAS", "images/inventoryimages/ty_garden_decor.xml"))
table.insert(Assets, Asset("IMAGE", "images/inventoryimages/ty_garden_decor.tex"))
for _, v in ipairs({
	"ty_frogstatue",
	"ty_frogstatue_angry",
	"ty_decor_lotus",
	"ty_pool_lotus",
	"ty_flower",
	"ty_hill",
}) do
	RegisterInventoryItemAtlas("images/inventoryimages/ty_garden_decor.xml", v..".tex")
end

-- 用于地图的图标
AddMinimapAtlas("images/ty_minimaps.xml")