--[[
	皮肤系统
]]

GLOBAL.AddItemSkin = AddItemSkin
GLOBAL.AddItemSkinDefaultImage = AddItemSkinDefaultImage

local CreatePrefabSkin
local recipe_help = true
local TY_SKIN_PREFAB_LIST = {}
GLOBAL.TY_SKIN_PREFAB_LIST = TY_SKIN_PREFAB_LIST

local FrameSymbol = {}
local default_release_group = -100
local default_display_order = -1000
local itemskins = {}
local itembasedata = {}
local namemaps = {}

local function IsZh()
	return (TUNING.TY_LANG or "zh") == "zh"
end

local function EnsureClassicRarity()
	if STRINGS.UI.RARITY.Classic == nil then
		STRINGS.UI.RARITY.Classic = IsZh() and "经典" or "Classic"
	end
	if SKIN_RARITY_COLORS.Classic == nil then
		SKIN_RARITY_COLORS.Classic = { 0.718, 0.824, 0.851, 1 }
	end
	if RARITY_ORDER.Classic == nil then
		RARITY_ORDER.Classic = 17
	end
end

function MakeItemSkinDefaultImage(base, atlas, image)
	itembasedata[base] = itembasedata[base] or {}
	itembasedata[base].itemimg = { atlas, (image or base)..".tex", "default.tex" }
	GLOBAL.RegisterInventoryItemAtlas(itembasedata[base].itemimg[1], itembasedata[base].itemimg[2])
end

function MakeItemSkinDefaultData(base, itemimg, itemanim, data)
	itembasedata[base] = itembasedata[base] or {}
	if itemimg then
		if itemimg.atlas then
			itembasedata[base].itemimg = { itemimg.atlas, (itemimg.image or base)..".tex", "default.tex" }
		elseif itemimg[1] then
			itembasedata[base].itemimg = { itemimg[1], (itemimg[2] or base)..".tex", "default.tex" }
		else
			itembasedata[base].itemimg = { "images/inventoryimages/"..base..".xml", base..".tex", "default.tex" }
		end
		if itembasedata[base].itemimg then
			GLOBAL.RegisterInventoryItemAtlas(itembasedata[base].itemimg[1], itembasedata[base].itemimg[2])
		end
	end
	if itemanim then
		if itemanim.bank or itemanim.build or itemanim.anim or itemanim.animloop then
			itembasedata[base].itemanim = {
				itemanim.bank or base,
				itemanim.build or base,
				itemanim.anim or "idle",
				itemanim.animloop and true or false,
			}
		elseif itemanim[1] or itemanim[2] or itemanim[3] or itemanim[4] then
			itembasedata[base].itemanim = {
				itemanim[1] or base,
				itemanim[2] or base,
				itemanim[3] or "idle",
				itemanim[4] and true or false,
			}
		else
			itembasedata[base].itemanim = { base, base }
		end
	end
	if data then
		itembasedata[base].data = data
	end
end

function GetItemSkinDefaultData(base)
	return itembasedata[base]
end

function basic_skininit_fn(inst, skinname)
	if inst.components.placer == nil and not TheWorld.ismastersim then
		return
	end
	local data = itemskins[skinname]
	if not data then
		return
	end
	if data.bank then
		inst.AnimState:SetBank(data.bank)
	end
	inst.AnimState:SetBuild(data.build or skinname)
	if data.anim then
		inst.AnimState:PlayAnimation(data.anim, data.animloop or nil)
	end
	if inst.components.inventoryitem ~= nil then
		inst.components.inventoryitem.atlasname = data.atlas or ("images/inventoryimages/"..skinname..".xml")
		inst.components.inventoryitem:ChangeImageName(data.image or skinname)
	end
	if data.skininit_fn then
		data.skininit_fn(inst, skinname)
	end
	if inst.ty_on_skin_changed ~= nil then
		inst.ty_on_skin_changed(inst)
	end
end

function basic_skinclear_fn(inst, skinname)
	local prefab = inst.prefab or ""
	local data = itemskins[skinname]
	if not data then
		return
	end
	local basedata = itembasedata[prefab] or {}
	if basedata.itemanim then
		if basedata.itemanim[1] then
			inst.AnimState:SetBank(basedata.itemanim[1])
		end
		inst.AnimState:SetBuild(basedata.itemanim[2] or prefab)
		if basedata.itemanim[3] then
			inst.AnimState:PlayAnimation(basedata.itemanim[3], basedata.itemanim[4])
		end
	else
		if data.basebank then
			inst.AnimState:SetBank(data.basebank)
		end
		if data.baseanim then
			inst.AnimState:PlayAnimation(data.baseanim, data.baseanimloop or nil)
		end
		inst.AnimState:SetBuild(data.basebuild or prefab)
	end
	if inst.components.inventoryitem ~= nil then
		if basedata.itemimg then
			inst.components.inventoryitem.atlasname = basedata.itemimg[1]
			local name = basedata.itemimg[2]:gsub("%.tex", "")
			inst.components.inventoryitem:ChangeImageName(name)
		else
			inst.components.inventoryitem.atlasname = GetInventoryItemAtlas(prefab..".tex")
			inst.components.inventoryitem:ChangeImageName(prefab)
		end
	end
	if itemskins[skinname].skinclear_fn then
		itemskins[skinname].skinclear_fn(inst, skinname)
	end
	if inst.ty_on_skin_changed ~= nil then
		inst.ty_on_skin_changed(inst)
	end
end

function MakeItemSkin(base, skinname, data)
	default_release_group = default_release_group - 1
	default_display_order = default_display_order + 1
	data.type = nil
	itemskins[skinname] = data
	data.base_prefab = base
	data.isitemskins = true
	data.rarity = data.rarity or "Classic"
	data.build_name_override = data.build_name_override or skinname
	data.release_group = data.release_group or default_release_group
	data.display_order = data.display_order or default_display_order

	if not STRINGS.UI.RARITY[data.rarity] then
		STRINGS.UI.RARITY[data.rarity] = data.rarity
		SKIN_RARITY_COLORS[data.rarity] = data.raritycolor or { 0.635, 0.769, 0.435, 1 }
		RARITY_ORDER[data.rarity] = data.rarityorder or -default_release_group
		if data.FrameSymbol then
			FrameSymbol[data.rarity] = data.FrameSymbol
		end
	elseif data.raritycolor then
		SKIN_RARITY_COLORS[data.rarity] = data.raritycolor
	end
	if data.rarityorder then
		RARITY_ORDER[data.rarity] = data.rarityorder
	end

	STRINGS.SKIN_NAMES[skinname] = (IsZh() and data.name or data.en_name) or data.name or skinname
	STRINGS.SKIN_DESCRIPTIONS[skinname] = (IsZh() and data.des or data.en_des) or data.des or ""
	if data.atlas and data.image then
		RegisterInventoryItemAtlas(data.atlas, data.image..".tex")
	end

	if not PREFAB_SKINS[base] then
		PREFAB_SKINS[base] = {}
	end
	table.insert(PREFAB_SKINS[base], skinname)
	if not PREFAB_SKINS_IDS[base] then
		PREFAB_SKINS_IDS[base] = {}
	end
	local index = 1
	for _, _ in pairs(PREFAB_SKINS_IDS[base]) do
		index = index + 1
	end
	PREFAB_SKINS_IDS[base][skinname] = index

	data.skininit_fn = data.init_fn or nil
	data.skinclear_fn = data.clear_fn or nil
	data.init_fn = function(i)
		basic_skininit_fn(i, skinname)
	end
	data.clear_fn = function(i)
		basic_skinclear_fn(i, skinname)
	end
	if data.skinpostfn then
		data.skinpostfn(data)
	end

	local prefab_skin = CreatePrefabSkin(skinname, data)
	if data.clear_fn then
		prefab_skin.clear_fn = data.clear_fn
	end
	if data.atlas and data.image then
		prefab_skin.atlas = data.atlas
		prefab_skin.image = data.image
		prefab_skin.imagename = data.image..".tex"
	end
	if data.assets then
		for _, v in pairs(data.assets) do
			table.insert(Assets, v)
		end
	end
	prefab_skin.type = "item"
	if not data.dontload then
		table.insert(TY_SKIN_PREFAB_LIST, prefab_skin)
	end
	return prefab_skin
end

function GetSkinBase(name)
	return (itemskins[name] and itemskins[name].base_prefab) or ""
end

function MakeSkinNameMap(base, skinname)
	namemaps[skinname] = base
end

function GetSkinMap(skinname)
	return namemaps[skinname] or skinname
end

function GetSkin(name)
	return itemskins[name] or nil
end

function GetAllSkin()
	return itemskins
end

-- 免费皮肤一律视为已拥有
local timelastest = 0
local mt = getmetatable(TheInventory)
local oldTheInventoryCheckOwnership = TheInventory.CheckOwnership
mt.__index.CheckOwnership = function(i, name, ...)
	name = namemaps[name] or name
	if type(name) == "string" and itemskins[name] then
		return true
	end
	return oldTheInventoryCheckOwnership(i, name, ...)
end

local oldTheInventoryCheckOwnershipGetLatest = TheInventory.CheckOwnershipGetLatest
mt.__index.CheckOwnershipGetLatest = function(i, name, ...)
	name = namemaps[name] or name
	if type(name) == "string" and itemskins[name] then
		return true, timelastest
	end
	return oldTheInventoryCheckOwnershipGetLatest(i, name, ...)
end

local oldTheInventoryCheckClientOwnership = TheInventory.CheckClientOwnership
mt.__index.CheckClientOwnership = function(i, userid, name, ...)
	name = namemaps[name] or name
	if type(name) == "string" and itemskins[name] then
		return true
	end
	return oldTheInventoryCheckClientOwnership(i, userid, name, ...)
end

local oldGetFrameSymbolForRarity = GetFrameSymbolForRarity
GLOBAL.GetFrameSymbolForRarity = function(item)
	item = item and namemaps[item] or item
	return FrameSymbol[item] or oldGetFrameSymbolForRarity(item)
end

-- 离线时制作栏皮肤选择依赖在线模式判断
AddSimPostInit(function()
	if not TheNet:IsOnlineMode() then
		local net = getmetatable(GLOBAL.TheNet)
		net.__index.IsOnlineMode = function()
			return true
		end
	end
end)

local function PatchSkinOptionImages(s, ret)
	if ret == nil then
		return ret
	end
	local skip_default = s.recipe ~= nil and PREFAB_SKINS_SHOULD_NOT_SELECT[s.recipe.product]
	local offset = skip_default and 0 or 1
	if not skip_default and ret[1] and ret[1].image and s.recipe and s.recipe.product then
		local basedata = itembasedata[s.recipe.product]
		if basedata ~= nil and basedata.itemimg ~= nil then
			ret[1].image = basedata.itemimg
		end
	end
	if s.skins_list ~= nil then
		for k, v in ipairs(s.skins_list) do
			if ret[k + offset] and ret[k + offset].image and v and v.item and itemskins[v.item]
				and (itemskins[v.item].atlas or itemskins[v.item].image) then
				local image = itemskins[v.item].image or v.item..".tex"
				if image:sub(-4) ~= ".tex" then
					image = image..".tex"
				end
				local atlas = itemskins[v.item].atlas or GetInventoryItemAtlas(image)
				ret[k + offset].image = { atlas, image, "default.tex" }
			end
		end
	end
	return ret
end

AddClassPostConstruct("widgets/recipepopup", function(self)
	local oldfn = self.GetSkinOptions
	function self.GetSkinOptions(s, ...)
		return PatchSkinOptionImages(s, oldfn(s, ...))
	end
end)

local skinselector = require("widgets/redux/craftingmenu_skinselector")
do
	local oldfn = skinselector.GetSkinOptions
	function skinselector.GetSkinOptions(s, ...)
		return PatchSkinOptionImages(s, oldfn(s, ...))
	end
end

local oldGetSkinInvIconName = GetSkinInvIconName
GLOBAL.GetSkinInvIconName = function(item, ...)
	if itemskins[item] and itemskins[item].image then
		local image = itemskins[item].image
		if image:sub(-4) == ".tex" then
			image = image:sub(1, -5)
		end
		return image
	end
	return oldGetSkinInvIconName(item, ...)
end

local oldSpawnPrefab = SpawnPrefab
GLOBAL.SpawnPrefab = function(prefab, skin, skinid, userid, ...)
	if itemskins[skin] then
		skinid = 0
	end
	return oldSpawnPrefab(prefab, skin, skinid, userid, ...)
end

local oldReskinEntity = Sim.ReskinEntity
Sim.ReskinEntity = function(sim, guid, oldskin, newskin, skinid, userid, ...)
	local inst = Ents[guid]
	if oldskin and itemskins[oldskin] then
		itemskins[oldskin].clear_fn(inst)
	end
	if (newskin and itemskins[newskin]) or (oldskin and itemskins[oldskin]) then
		skinid = skinid or 0
	end
	local r = oldReskinEntity(sim, guid, oldskin, newskin, skinid, userid, ...)
	if newskin and itemskins[newskin] then
		itemskins[newskin].init_fn(inst)
		inst.skinname = newskin
		inst.skin_id = 0
	end
	return r
end

if recipe_help then
	AddSimPostInit(function()
		for _, v in pairs(AllRecipes) do
			if v.product ~= v.name and PREFAB_SKINS[v.product] then
				PREFAB_SKINS[v.name] = PREFAB_SKINS[v.product]
				PREFAB_SKINS_IDS[v.name] = PREFAB_SKINS_IDS[v.product]
			end
		end
	end)
end

local oldCreatePrefabSkin = GLOBAL.CreatePrefabSkin
local fninfo = debug.getinfo(oldCreatePrefabSkin)
if fninfo and fninfo.source and not fninfo.source:match("scripts/prefabskin%.lua") then
	function CreatePrefabSkin(name, info)
		local prefab_skin = Prefab(name, nil, info.assets, info.prefabs)
		prefab_skin.is_skin = true
		if info.type == nil then
			info.type = "base"
		end
		prefab_skin.base_prefab = info.base_prefab
		prefab_skin.type = info.type
		prefab_skin.skin_tags = info.skin_tags
		prefab_skin.init_fn = info.init_fn
		prefab_skin.build_name_override = info.build_name_override
		prefab_skin.bigportrait = info.bigportrait
		prefab_skin.rarity = info.rarity
		prefab_skin.rarity_modifier = info.rarity_modifier
		prefab_skin.skins = info.skins
		prefab_skin.skin_sound = info.skin_sound
		prefab_skin.is_restricted = info.is_restricted
		prefab_skin.granted_items = info.granted_items
		prefab_skin.marketable = info.marketable
		prefab_skin.release_group = info.release_group or default_release_group
		prefab_skin.linked_beard = info.linked_beard
		prefab_skin.share_bigportrait_name = info.share_bigportrait_name
		if info.skin_sound ~= nil then
			SKIN_SOUND_FX[name] = info.skin_sound
		end
		if info.fx_prefab ~= nil then
			SKIN_FX_PREFAB[name] = info.fx_prefab
		end
		if info.type ~= "base" then
			prefab_skin.clear_fn = _G[prefab_skin.base_prefab.."_clear_fn"]
		end
		return prefab_skin
	end
else
	CreatePrefabSkin = oldCreatePrefabSkin
end

---------------------------------------------------------------------------------------------------------------------------------------
-- 免费皮肤
---------------------------------------------------------------------------------------------------------------------------------------

EnsureClassicRarity()

local GARDEN_ATLAS = "images/inventoryimages/ty_garden_decor.xml"
local CLASSIC = {
	rarity = "Classic",
	rarityorder = 17,
	raritycolor = { 0.718, 0.824, 0.851, 1 },
}

MakeItemSkinDefaultData(
	"ty_frogstatue",
	{ atlas = GARDEN_ATLAS, image = "ty_frogstatue" },
	{ bank = "ty_frogstatue", build = "ty_frogstatue", anim = "idle", animloop = true }
)

local free_skin_configs = {
	{
		prefab = "ty_frogstatue",
		skin = "ty_frogstatue_angry",
		name = "怒蛙石像",
		en_name = "Grumpy Frog Statue",
		des = "一座表情严肃的青蛙石像。",
		en_des = "A stern frog statue.",
		build = "ty_frogstatue_angry",
		bank = "ty_frogstatue_angry",
		anim = "idle",
		animloop = true,
		image = "ty_frogstatue_angry",
		basebuild = "ty_frogstatue",
		basebank = "ty_frogstatue",
		baseanim = "idle",
		baseanimloop = true,
		anim_file = "ty_frogstatue_angry",
	},
}

for _, config in ipairs(free_skin_configs) do
	MakeItemSkin(config.prefab, config.skin, {
		name = config.name,
		en_name = config.en_name,
		des = config.des,
		en_des = config.en_des,
		rarity = CLASSIC.rarity,
		rarityorder = CLASSIC.rarityorder,
		raritycolor = CLASSIC.raritycolor,
		atlas = GARDEN_ATLAS,
		image = config.image,
		build = config.build,
		bank = config.bank or config.build,
		anim = config.anim,
		animloop = config.animloop,
		basebuild = config.basebuild,
		basebank = config.basebank or config.basebuild,
		baseanim = config.baseanim,
		baseanimloop = config.baseanimloop,
		skintags = { config.prefab },
		assets = { Asset("ANIM", "anim/"..config.anim_file..".zip") },
	})
end
