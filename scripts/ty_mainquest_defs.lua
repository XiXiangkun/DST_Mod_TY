-- 主线配置读取、进度编码和列表排序。主机与客户端共用。

local Defs = {}

function Defs.GetConfig()
	return TUNING.TY_MAINQUEST or {}
end

function Defs.GetTasks()
	local cfg = Defs.GetConfig()
	return cfg.tasks or {}
end

function Defs.GetStages()
	local cfg = Defs.GetConfig()
	return cfg.stages or {}
end

function Defs.GetTask(id)
	for _, task in ipairs(Defs.GetTasks()) do
		if task.id == id then
			return task
		end
	end
	return nil
end

function Defs.GetStage(id)
	for _, stage in ipairs(Defs.GetStages()) do
		if stage.id == id then
			return stage
		end
	end
	return nil
end

function Defs.GetRanks(task)
	if task ~= nil and task.ranks ~= nil and #task.ranks > 0 then
		return task.ranks
	end
	return {
		{
			goal = (task ~= nil and task.goal) or 1,
			prosperity = (task ~= nil and task.prosperity) or 0,
			text = task ~= nil and task.text or nil,
		},
	}
end

function Defs.Text(key, fallback)
	if key ~= nil and STRINGS[key] ~= nil and STRINGS[key] ~= "" then
		return STRINGS[key]
	end
	return fallback or key or ""
end

function Defs.Encode(state)
	state = state or {}
	local task_parts = {}
	for _, task in ipairs(Defs.GetTasks()) do
		local row = state.tasks ~= nil and state.tasks[task.id] or nil
		if row ~= nil then
			table.insert(task_parts, string.format(
				"%s,%d,%d,%d,%d",
				task.id,
				row.done and 1 or 0,
				row.rank or 0,
				row.progress or 0,
				row.goal or 1
			))
		end
	end
	local stage_parts = {}
	for _, stage in ipairs(Defs.GetStages()) do
		local row = state.stages ~= nil and state.stages[stage.id] or nil
		if row ~= nil then
			table.insert(stage_parts, string.format(
				"%s,%d,%d",
				stage.id,
				row.claimed and 1 or 0,
				row.ready and 1 or 0
			))
		end
	end
	return string.format(
		"P=%d;D=%d;N=%d;T=%s;S=%s",
		state.prosperity or 0,
		state.done or 0,
		state.total or 0,
		table.concat(task_parts, "|"),
		table.concat(stage_parts, "|")
	)
end

function Defs.Decode(str)
	local state = {
		prosperity = 0,
		done = 0,
		total = 0,
		tasks = {},
		stages = {},
	}
	if type(str) ~= "string" or str == "" then
		return state
	end
	for chunk in string.gmatch(str, "[^;]+") do
		local key, value = string.match(chunk, "^([^=]+)=(.*)$")
		if key == "P" then
			state.prosperity = tonumber(value) or 0
		elseif key == "D" then
			state.done = tonumber(value) or 0
		elseif key == "N" then
			state.total = tonumber(value) or 0
		elseif key == "T" and value ~= nil and value ~= "" then
			for item in string.gmatch(value, "[^|]+") do
				local id, done, rank, progress, goal = string.match(item, "^([^,]+),([^,]+),([^,]+),([^,]+),([^,]+)$")
				if id ~= nil then
					state.tasks[id] = {
						done = done == "1",
						rank = tonumber(rank) or 0,
						progress = tonumber(progress) or 0,
						goal = tonumber(goal) or 1,
					}
				end
			end
		elseif key == "S" and value ~= nil and value ~= "" then
			for item in string.gmatch(value, "[^|]+") do
				local id, claimed, ready = string.match(item, "^([^,]+),([^,]+),([^,]+)$")
				if id ~= nil then
					state.stages[id] = {
						claimed = claimed == "1",
						ready = ready == "1",
					}
				end
			end
		end
	end
	return state
end

function Defs.ReadClientState()
	if TheWorld ~= nil and TheWorld.ismastersim and TheWorld.components.ty_mainquest ~= nil then
		return TheWorld.components.ty_mainquest:GetDisplayState()
	end
	local netinst = TheWorld ~= nil and TheWorld.net or nil
	local str = ""
	if netinst ~= nil and netinst._ty_mq_state ~= nil then
		str = netinst._ty_mq_state:value() or ""
	end
	return Defs.Decode(str)
end

local function CurrentRankIndex(task, row)
	local ranks = Defs.GetRanks(task)
	local rank = row ~= nil and row.rank or 0
	if row ~= nil and row.done then
		return #ranks
	end
	return math.min(#ranks, rank + 1)
end

function Defs.BuildRows(state)
	state = state or Defs.ReadClientState()
	local open, closed = {}, {}
	for _, task in ipairs(Defs.GetTasks()) do
		local row = state.tasks[task.id] or { done = false, rank = 0, progress = 0, goal = 1 }
		local ranks = Defs.GetRanks(task)
		local index = CurrentRankIndex(task, row)
		local rank = ranks[index] or ranks[#ranks]
		local text = Defs.Text(rank.text or task.text, task.id)
		if (row.goal or 1) > 1 or (task.ranks ~= nil and #task.ranks > 0) then
			text = string.format("%s  %d/%d", text, math.min(row.progress or 0, row.goal or 1), row.goal or 1)
		end
		local entry = {
			id = task.id,
			order = task.order or 0,
			text = text,
			prosperity = rank.prosperity or 0,
			done = row.done == true,
			progress = row.progress or 0,
			goal = row.goal or 1,
		}
		if entry.done then
			table.insert(closed, entry)
		else
			table.insert(open, entry)
		end
	end
	local function ByOrder(a, b)
		if a.order == b.order then
			return a.id < b.id
		end
		return a.order < b.order
	end
	table.sort(open, ByOrder)
	table.sort(closed, ByOrder)
	for _, entry in ipairs(closed) do
		table.insert(open, entry)
	end
	return open
end

function Defs.HasClaimable(state)
	state = state or Defs.ReadClientState()
	for _, stage in ipairs(Defs.GetStages()) do
		local row = state.stages[stage.id]
		if row ~= nil and row.ready and not row.claimed then
			return true
		end
	end
	return false
end

return Defs
