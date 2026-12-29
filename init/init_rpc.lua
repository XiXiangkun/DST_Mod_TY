--[[
	渔夫铺面 / NPC 房屋 RPC / Action
]]

local TY_RPC = "ty"

local LICENSE_SAY = {
	ALREADY = "TY_FISHERMAN_SHOP_LICENSE_ALREADY",
	NOITEM = "TY_FISHERMAN_SHOP_LICENSE_NOITEM",
}

local function SayLicenseFail(doer, reason)
	if doer == nil or doer.components.talker == nil then
		return
	end
	local key = LICENSE_SAY[reason]
	if key ~= nil and STRINGS[key] ~= nil then
		doer.components.talker:Say(STRINGS[key])
	end
end

local function IsShopOpenHours()
	local Shop = require("components/ty_fisherman_shop")
	if Shop.IsWorldOpenHours ~= nil then
		return Shop.IsWorldOpenHours()
	end
	local s = TheWorld.state
	return s ~= nil and (s.isday or s.isdusk or s.iscaveday or s.iscavedusk)
end

AddAction("TY_OPEN_FISH_SHOP", STRINGS.ACTIONS.TY_OPEN_FISH_SHOP or "Browse", function(act)
	if act.target ~= nil
		and act.target.components.ty_fisherman_shop ~= nil
		and act.doer ~= nil then
		return act.target.components.ty_fisherman_shop:TryOpen(act.doer)
	end
	return false
end)

ACTIONS.TY_OPEN_FISH_SHOP.priority = 10
ACTIONS.TY_OPEN_FISH_SHOP.distance = TUNING.TY_FISHERMAN_SHOP_INTERACT_DIST or 3.5
ACTIONS.TY_OPEN_FISH_SHOP.mount_valid = true

AddAction("TY_LICENSE_FISH_SHOP", STRINGS.ACTIONS.TY_LICENSE_FISH_SHOP or "Hang Sign", function(act)
	if act.target == nil or act.doer == nil or act.target.components.ty_fisherman_shop == nil then
		return false
	end
	local ok, reason = act.target.components.ty_fisherman_shop:TryLicense(act.doer)
	if not ok then
		SayLicenseFail(act.doer, reason)
		return false
	end
	return true
end)

ACTIONS.TY_LICENSE_FISH_SHOP.priority = 9
ACTIONS.TY_LICENSE_FISH_SHOP.distance = TUNING.TY_FISHERMAN_SHOP_INTERACT_DIST or 3.5
ACTIONS.TY_LICENSE_FISH_SHOP.mount_valid = true

AddComponentAction("SCENE", "ty_fisherman_shop", function(inst, doer, actions, right)
	if right then
		return
	end
	local licensed = inst._licensed ~= nil and inst._licensed:value()
		or inst:HasTag("ty_shop_licensed")
	if licensed then
		if IsShopOpenHours() then
			table.insert(actions, ACTIONS.TY_OPEN_FISH_SHOP)
		end
	else
		-- 空手左键也可挂牌（从背包扣电子元件）
		table.insert(actions, ACTIONS.TY_LICENSE_FISH_SHOP)
	end
end)

-- 手持电子元件点铺面：走 USEITEM，否则只会出 SCENE/检查，看不到挂牌
AddComponentAction("USEITEM", "inventoryitem", function(inst, doer, target, actions, right)
	if right or target == nil or not target:HasTag("ty_fisherman_shop") then
		return
	end
	local license_item = TUNING.TY_FISHERMAN_SHOP_LICENSE_ITEM or "transistor"
	if inst.prefab ~= license_item then
		return
	end
	local licensed = target._licensed ~= nil and target._licensed:value()
		or target:HasTag("ty_shop_licensed")
	if not licensed then
		table.insert(actions, ACTIONS.TY_LICENSE_FISH_SHOP)
	end
end)

AddStategraphActionHandler("wilson", ActionHandler(ACTIONS.TY_OPEN_FISH_SHOP, "give"))
AddStategraphActionHandler("wilson_client", ActionHandler(ACTIONS.TY_OPEN_FISH_SHOP, "give"))
AddStategraphActionHandler("wilson", ActionHandler(ACTIONS.TY_LICENSE_FISH_SHOP, "dolongaction"))
AddStategraphActionHandler("wilson_client", ActionHandler(ACTIONS.TY_LICENSE_FISH_SHOP, "dolongaction"))

AddModRPCHandler(TY_RPC, "FishermanShopBuy", function(player, shop, slot_index)
	if player == nil or shop == nil or not shop:IsValid() then
		return
	end
	if shop.components.ty_fisherman_shop == nil then
		return
	end
	local dist = (TUNING.TY_FISHERMAN_SHOP_INTERACT_DIST or 3.5) + 2
	if not player:IsNear(shop, dist) then
		return
	end
	shop.components.ty_fisherman_shop:TryBuy(player, slot_index)
end)

AddModRPCHandler(TY_RPC, "FishermanShopClose", function(player, shop)
	if player == nil or shop == nil or not shop:IsValid() then
		return
	end
	if shop.components.ty_fisherman_shop ~= nil then
		shop.components.ty_fisherman_shop:CloseFrom(player)
	end
end)

AddClientModRPCHandler(TY_RPC, "FishermanShopOpen", function(shop)
	if shop == nil or not shop:IsValid() then
		return
	end
	local player = ThePlayer
	if player == nil then
		return
	end
	local screen = TheFrontEnd:GetActiveScreen()
	if screen ~= nil and screen.name == "TyFishermanShopScreen" then
		screen.shop = shop
		screen:Refresh()
		return
	end
	local ShopScreen = require("screens/ty_fisherman_shopscreen")
	TheFrontEnd:PushScreen(ShopScreen(player, shop))
end)

AddClientModRPCHandler(TY_RPC, "FishermanShopForceClose", function(shop)
	local screen = TheFrontEnd:GetActiveScreen()
	if screen ~= nil and screen.name == "TyFishermanShopScreen" then
		if shop == nil or screen.shop == shop then
			screen._closing = true
			TheFrontEnd:PopScreen(screen)
		end
	end
end)

---------------------------------------------------------------------------
-- NPC 房屋界面
---------------------------------------------------------------------------

AddAction("TY_OPEN_NPC_HOUSE", STRINGS.ACTIONS.TY_OPEN_NPC_HOUSE or "View House", function(act)
	if act.target == nil or act.doer == nil or not act.target:HasTag("ty_npc_house") then
		return false
	end
	if TheWorld.ismastersim then
		SendModRPCToClient(GetClientModRPC(TY_RPC, "NpcHouseOpen"), act.doer.userid, act.target)
	end
	return true
end)

ACTIONS.TY_OPEN_NPC_HOUSE.priority = 10
ACTIONS.TY_OPEN_NPC_HOUSE.distance = TUNING.TY_NPC_HOUSE_INTERACT_DIST or 4
ACTIONS.TY_OPEN_NPC_HOUSE.mount_valid = true

AddStategraphActionHandler("wilson", ActionHandler(ACTIONS.TY_OPEN_NPC_HOUSE, "give"))
AddStategraphActionHandler("wilson_client", ActionHandler(ACTIONS.TY_OPEN_NPC_HOUSE, "give"))

AddClientModRPCHandler(TY_RPC, "NpcHouseOpen", function(house)
	if house == nil or not house:IsValid() then
		return
	end
	local player = ThePlayer
	if player == nil then
		return
	end
	local screen = TheFrontEnd:GetActiveScreen()
	if screen ~= nil and screen.name == "TyNpcHouseScreen" then
		screen.house = house
		if screen._RefreshHouseState ~= nil then
			screen:_RefreshHouseState(true)
		end
		return
	end
	local ok, HouseScreen = pcall(require, "screens/ty_npc_house_screen")
	if not ok or HouseScreen == nil then
		print("[ty] NpcHouseOpen require failed:", HouseScreen)
		return
	end
	TheFrontEnd:PushScreen(HouseScreen(player, house))
end)

---------------------------------------------------------------------------
-- 生产建筑派工
---------------------------------------------------------------------------

AddAction("TY_OPEN_WORKPLACE", STRINGS.ACTIONS.TY_OPEN_WORKPLACE or "Manage Workers", function(act)
	if act.target == nil or act.doer == nil or not act.target:HasTag("ty_workplace") then
		return false
	end
	if act.target.components.ty_workplace == nil then
		return false
	end
	if TheWorld.ismastersim then
		SendModRPCToClient(GetClientModRPC(TY_RPC, "WorkplaceOpen"), act.doer.userid, act.target)
	end
	return true
end)

ACTIONS.TY_OPEN_WORKPLACE.priority = 7
ACTIONS.TY_OPEN_WORKPLACE.distance = TUNING.TY_WORKPLACE_INTERACT_DIST or 4
ACTIONS.TY_OPEN_WORKPLACE.mount_valid = true

-- 合并 inspectable SCENE：避免多次 AddComponentAction 互相覆盖导致民宅打不开
AddComponentAction("SCENE", "inspectable", function(inst, doer, actions, right)
	if inst:HasTag("ty_npc_house") then
		if not right then
			table.insert(actions, ACTIONS.TY_OPEN_NPC_HOUSE)
		end
		return
	end

	if not inst:HasTag("ty_workplace") then
		return
	end
	-- 左键：空闲/生产中打开派工；可采时留给 PICK。右键：随时派工
	if right then
		table.insert(actions, ACTIONS.TY_OPEN_WORKPLACE)
		return
	end
	if inst._harvestable ~= nil and inst._harvestable:value() then
		return
	end
	table.insert(actions, ACTIONS.TY_OPEN_WORKPLACE)
end)

AddStategraphActionHandler("wilson", ActionHandler(ACTIONS.TY_OPEN_WORKPLACE, "give"))
AddStategraphActionHandler("wilson_client", ActionHandler(ACTIONS.TY_OPEN_WORKPLACE, "give"))

AddClientModRPCHandler(TY_RPC, "WorkplaceOpen", function(farm)
	if farm == nil or not farm:IsValid() then
		return
	end
	local player = ThePlayer
	if player == nil then
		return
	end
	local screen = TheFrontEnd:GetActiveScreen()
	if screen ~= nil and screen.name == "TyWorkplaceScreen" then
		screen.farm = farm
		screen:Refresh()
		SendModRPCToServer(GetModRPC(TY_RPC, "WorkplaceQueryIdle"), farm)
		return
	end
	local WorkplaceScreen = require("screens/ty_workplace_screen")
	TheFrontEnd:PushScreen(WorkplaceScreen(player, farm))
end)

AddClientModRPCHandler(TY_RPC, "WorkplaceIdleList", function(farm, ...)
	local screen = TheFrontEnd:GetActiveScreen()
	if screen == nil or screen.name ~= "TyWorkplaceScreen" then
		return
	end
	if farm ~= nil and screen.farm ~= farm then
		return
	end
	local npcs = {}
	local n = select("#", ...)
	for i = 1, n do
		local npc = select(i, ...)
		if npc ~= nil and npc:IsValid() then
			table.insert(npcs, npc)
		end
	end
	screen:SetIdleList(npcs)
end)

AddModRPCHandler(TY_RPC, "WorkplaceQueryIdle", function(player, farm)
	if player == nil or farm == nil or not farm:IsValid() then
		return
	end
	if farm.components.ty_workplace == nil then
		return
	end
	local dist = (TUNING.TY_WORKPLACE_INTERACT_DIST or 4) + 4
	if not player:IsNear(farm, dist) then
		return
	end
	local TyWorkplace = require("components/ty_workplace")
	local idle = TyWorkplace.GetIdlePopulation()
	if #idle > 8 then
		local trimmed = {}
		for i = 1, 8 do
			trimmed[i] = idle[i]
		end
		idle = trimmed
	end
	SendModRPCToClient(GetClientModRPC(TY_RPC, "WorkplaceIdleList"), player.userid, farm, unpack(idle))
end)

AddModRPCHandler(TY_RPC, "WorkplaceAssign", function(player, farm, npc)
	if player == nil or farm == nil or not farm:IsValid() or npc == nil or not npc:IsValid() then
		return
	end
	if farm.components.ty_workplace == nil then
		return
	end
	local dist = (TUNING.TY_WORKPLACE_INTERACT_DIST or 4) + 4
	if not player:IsNear(farm, dist) then
		return
	end
	local ok, reason = farm.components.ty_workplace:Assign(npc)
	if not ok and player.components.talker ~= nil then
		local key = "TY_WORKPLACE_FAIL_" .. string.upper(tostring(reason or "fail"))
		if STRINGS[key] ~= nil then
			player.components.talker:Say(STRINGS[key])
		end
	end
	local TyWorkplace = require("components/ty_workplace")
	local idle = TyWorkplace.GetIdlePopulation()
	if #idle > 8 then
		local trimmed = {}
		for i = 1, 8 do
			trimmed[i] = idle[i]
		end
		idle = trimmed
	end
	SendModRPCToClient(GetClientModRPC(TY_RPC, "WorkplaceIdleList"), player.userid, farm, unpack(idle))
end)

AddModRPCHandler(TY_RPC, "WorkplaceUnassign", function(player, farm, slot)
	if player == nil or farm == nil or not farm:IsValid() then
		return
	end
	if farm.components.ty_workplace == nil then
		return
	end
	local dist = (TUNING.TY_WORKPLACE_INTERACT_DIST or 4) + 4
	if not player:IsNear(farm, dist) then
		return
	end
	farm.components.ty_workplace:Unassign(slot)
	local TyWorkplace = require("components/ty_workplace")
	local idle = TyWorkplace.GetIdlePopulation()
	if #idle > 8 then
		local trimmed = {}
		for i = 1, 8 do
			trimmed[i] = idle[i]
		end
		idle = trimmed
	end
	SendModRPCToClient(GetClientModRPC(TY_RPC, "WorkplaceIdleList"), player.userid, farm, unpack(idle))
end)

AddModRPCHandler(TY_RPC, "MainQuestClaim", function(player, stage_id)
	if player == nil or type(stage_id) ~= "string" then
		return
	end
	if TheWorld == nil or TheWorld.components.ty_mainquest == nil then
		return
	end
	TheWorld.components.ty_mainquest:TryClaimStage(stage_id)
end)

---------------------------------------------------------------------------
-- 通用宅 GOHOME：避免默认分支把 NPC Remove()
---------------------------------------------------------------------------

local _old_gohome = ACTIONS.GOHOME.fn
ACTIONS.GOHOME.fn = function(act)
	if act ~= nil
		and act.target ~= nil
		and act.target.components ~= nil
		and act.target.components.ty_house_residents ~= nil then
		return act.target.components.ty_house_residents:GoHome(act.doer)
	end
	return _old_gohome(act)
end

