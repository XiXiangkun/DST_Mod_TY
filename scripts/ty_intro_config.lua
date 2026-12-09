--[[
	繁荣度介绍页内容配置

	按二级标签列出条目：
	- id / icon / name：二级标签本身
	- items[]：该标签下的营造条目（贴图、名称、介绍）

	居民（静态名单）：
	- id：唯一键；网格为 painting.tex 画框 + painting_<id>.tex；左侧立绘 lihui_<id>.tex
	- name：可选显示名
	- painting / lihui：可选覆盖贴图名

	新增贴图后在对应 items / residents 里追加一行即可。
]]

local ATLAS = "images/ui/ty_ui.xml"

local PLACEHOLDER_DESC = "内容待补充。"

return {
	atlas = ATLAS,

	-- 一级「百物」右侧 4x5 网格条目（暂空，后续按贴图追加）
	items = {
		-- { id = "xxx", tex = "xxx.tex", name = "名称", desc = "介绍" },
	},

	-- 一级「居民」右侧 2x3 网格（静态图鉴）
	residents = {
		{ id = "libai", name = "李白" },
		-- { id = "xxx", name = "名称" },
	},

	-- 一级「营造」下的二级标签及条目
	constructions = {
		{
			id = "shengye",
			icon = "shengye.tex",
			name = "生业",
			items = {
				{
					id = "shengye_0",
					tex = "shengye_0.tex",
					name = "生业 · 1",
					desc = PLACEHOLDER_DESC,
				},
				{
					id = "shengye_1",
					tex = "shengye_1.tex",
					name = "生业 · 2",
					desc = PLACEHOLDER_DESC,
				},
			},
		},
		{
			id = "shiji",
			icon = "shiji.tex",
			name = "市集",
			items = {
				{
					id = "shiji_0",
					tex = "shiji_0.tex",
					name = "市集 · 1",
					desc = PLACEHOLDER_DESC,
				},
				{
					id = "shiji_1",
					tex = "shiji_1.tex",
					name = "市集 · 2",
					desc = PLACEHOLDER_DESC,
				},
			},
		},
		{
			id = "anju",
			icon = "anju.tex",
			name = "安居",
			items = {
				{
					id = "anju_0",
					tex = "shengye_0.tex",
					name = "安居 · 1",
					desc = PLACEHOLDER_DESC,
				},
				{
					id = "anju_1",
					tex = "shengye_1.tex",
					name = "安居 · 2",
					desc = PLACEHOLDER_DESC,
				},
				{
					id = "anju_2",
					tex = "shengye_0.tex",
					name = "安居 · 3",
					desc = PLACEHOLDER_DESC,
				},
				{
					id = "anju_3",
					tex = "shengye_1.tex",
					name = "安居 · 4",
					desc = PLACEHOLDER_DESC,
				},
				{
					id = "anju_4",
					tex = "shengye_0.tex",
					name = "安居 · 5",
					desc = PLACEHOLDER_DESC,
				},
				{
					id = "anju_5",
					tex = "shengye_1.tex",
					name = "安居 · 6",
					desc = PLACEHOLDER_DESC,
				},
			},
		},
		{
			id = "dianjing",
			icon = "dianjing.tex",
			name = "点景",
			items = {
				{
					id = "dianjing_0",
					tex = "shiji_0.tex",
					name = "点景 · 1",
					desc = PLACEHOLDER_DESC,
				},
				{
					id = "dianjing_1",
					tex = "shiji_1.tex",
					name = "点景 · 2",
					desc = PLACEHOLDER_DESC,
				},
			},
		},
	},
}
