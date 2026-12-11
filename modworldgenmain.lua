GLOBAL.setmetatable(env, {
	__index = function(t, k)
		return GLOBAL.rawget(GLOBAL, k)
	end,
})

modimport("init/init_tiles")

--------------------------------------------------------------------------
-- 顺天府大陆分支（对齐 Montfluv 大陆静态物 + 官方绿洲）
-- 1) 注册静态布局 TyShuntianPlaza（中心必有 ty_residence_shuntian）
-- 2) AddRoom / AddTask 成独立地形分支
-- 3) 注入 default/classic；必刷靠 room.required_prefabs（与布局 type 同名）
--------------------------------------------------------------------------

local IsTheFrontEnd = rawget(_G, "TheFrontEnd") and rawget(_G, "IsInFrontEnd") and IsInFrontEnd()
if IsTheFrontEnd then
	return
end

local Layouts = require("map/layouts").Layouts
local StaticLayout = require("map/static_layout")

-- 与官方 Oasis 相同：居中、忽略 reserved，避免被地形挤掉
Layouts["TyShuntianPlaza"] = StaticLayout.Get("map/static_layouts/ty_shuntian_plaza", {
	start_mask = PLACE_MASK.IGNORE_IMPASSABLE_BARREN_RESERVED,
	fill_mask = PLACE_MASK.IGNORE_IMPASSABLE_BARREN_RESERVED,
	layout_position = LAYOUT_POSITION.CENTER,
	disable_transform = true,
})

if Layouts["TyShuntianPlaza"] == nil then
	print("[TY] ERROR: TyShuntianPlaza layout failed to load!")
else
	print("[TY] TyShuntianPlaza layout registered.")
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
