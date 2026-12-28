GLOBAL.setmetatable(env, {
	__index = function(t, k)
		return GLOBAL.rawget(GLOBAL, k)
	end,
})

modimport("init/init_tiles")

--------------------------------------------------------------------------
-- 顺天府大陆分支（对齐 Montfluv 大陆静态物 + 官方绿洲）
-- 1) 放置府衙，地形生成后按 TUNING.TY_SHUNTIAN_TOWN 沿地形生成小镇
-- 2) AddRoom / AddTask 成独立地形分支
-- 3) 注入 default/classic；必刷靠 room.required_prefabs（与布局 type 同名）
--------------------------------------------------------------------------

local IsTheFrontEnd = rawget(_G, "TheFrontEnd") and rawget(_G, "IsInFrontEnd") and IsInFrontEnd()
if IsTheFrontEnd then
	return
end

modimport("init/init_tuning")

local Layouts = require("map/layouts").Layouts
local Town = require("map/ty_shuntian_town")

Layouts["TyShuntianPlaza"] = Town.BuildLayout()

if Layouts["TyShuntianPlaza"] == nil then
	print("[TY] ERROR: TyShuntianPlaza layout failed to load!")
else
	print("[TY] TyShuntianPlaza town anchor registered.")
end

local forest_map = require("map/forest_map")
local old_generate = forest_map.Generate
forest_map.Generate = function(prefab, map_width, map_height, tasks, level, level_type, ...)
	local save = old_generate(prefab, map_width, map_height, tasks, level, level_type, ...)
	if save ~= nil and prefab == "forest" and Town.Generate(save) then
		local overrides = level and level.overrides or {}
		local join_islands = not overrides.no_joining_islands
		save.map.tiles, save.map.tiledata, save.map.nav, save.map.adj, save.map.nodeidtilemap =
			WorldSim:GetEncodedMap(join_islands)
	end
	return save
end

require("map/rooms/ty_shuntian_rooms")
require("map/tasks/ty_shuntian_task")

local TASK_NAME = "Ty Shuntian"

local function EnsureTaskInList(list, name)
	if list == nil then
		return
	end
	for _, existing in ipairs(list) do
		if existing == name then
			return
		end
	end
	table.insert(list, name)
end

-- 只注入地上世界；nil 防护同 Montfluv init_worldgen
AddTaskSetPreInitAny(function(taskset)
	if taskset == nil or taskset.tasks == nil then
		return
	end
	if taskset.location ~= "forest" then
		return
	end
	EnsureTaskInList(taskset.tasks, TASK_NAME)
end)
