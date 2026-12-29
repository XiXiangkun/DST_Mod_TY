-- 皮肤 prefab 在 init/init_skin.lua 中创建，经 PrefabFiles 注册，避免加载阶段找不到皮肤。

local list = TY_SKIN_PREFAB_LIST

if list ~= nil and #list > 0 then
	return unpack(list)
end

return
