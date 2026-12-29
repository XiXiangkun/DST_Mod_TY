--[[
	顺天府小镇生成器
	参考热带冒险猪镇，在地形生成后沿顺天府陆地延伸街道。
	具体数值读 TUNING.TY_SHUNTIAN_TOWN，改 tuning 后重新生成世界即可。
]]

local Town = {}

local DIRS = {
	{ 1, 0 },
	{ 0, 1 },
	{ -1, 0 },
	{ 0, -1 },
}

local function Cfg()
	return (TUNING ~= nil and TUNING.TY_SHUNTIAN_TOWN) or {}
end

local function Clamp(v, lo, hi)
	return math.max(lo, math.min(hi, v))
end

local function ResolveTile(name, fallback)
	if type(name) == "number" then
		return name
	end
	if type(name) == "string" and WORLD_TILES[name] ~= nil then
		return WORLD_TILES[name]
	end
	return fallback
end

local function Dist(ax, ay, bx, by)
	local dx, dy = ax - bx, ay - by
	return math.sqrt(dx * dx + dy * dy)
end

local function ToSet(list)
	local set = {}
	for _, v in ipairs(list or {}) do
		set[v] = true
	end
	return set
end

local function Push(heap, item)
	local i = #heap + 1
	heap[i] = item
	while i > 1 do
		local parent = math.floor(i / 2)
		if heap[parent].cost <= item.cost then
			break
		end
		heap[i] = heap[parent]
		i = parent
	end
	heap[i] = item
end

local function Pop(heap)
	local top = heap[1]
	local last = heap[#heap]
	heap[#heap] = nil
	local n = #heap
	if n > 0 then
		local i = 1
		while true do
			local child = i * 2
			if child > n then
				break
			end
			if child < n and heap[child + 1].cost < heap[child].cost then
				child = child + 1
			end
			if last.cost <= heap[child].cost then
				break
			end
			heap[i] = heap[child]
			i = child
		end
		heap[i] = last
	end
	return top
end

-- 安排院内物体：指定了 u、v 的物体使用固定位置，其余自动摆放。
local function ArrangeCourtyard(template, yard_cfg)
	local w = math.max(3, math.floor(template.width or 5))
	local h = math.max(3, math.floor(template.depth or 5))
	local gate = Clamp(math.floor(template.gate_index or (math.floor(w / 2) + 1)), 1, w) - 1
	local gx = gate + 0.5
	local radii = yard_cfg.object_radii or {}
	local spacing = math.max(0, yard_cfg.object_spacing or 1)
	local path_length = math.max(0, math.floor(template.path_length or yard_cfg.path_length or 2))

	local fixed, automatic = {}, {}
	for _, entry in ipairs(template.objects or {}) do
		local def = type(entry) == "string" and { prefab = entry } or entry
		local count = math.max(0, math.floor(def.count or 1))
		for i = 1, count do
			local obj = {
				prefab = def.prefab,
				skin = def.skin,
				u = def.u,
				v = def.v,
				radius = def.radius or radii[def.skin or def.prefab] or radii[def.prefab] or yard_cfg.default_radius or 0.8,
				order = #fixed + #automatic + 1,
			}
			if i == 1 and def.u ~= nil and def.v ~= nil then
				fixed[#fixed + 1] = obj
			else
				obj.u, obj.v = nil, nil
				automatic[#automatic + 1] = obj
			end
		end
	end

	table.sort(automatic, function(a, b)
		if a.radius == b.radius then
			return a.order < b.order
		end
		return a.radius > b.radius
	end)

	local function TryArrange(path_end)
		local placed = {}
		for _, obj in ipairs(fixed) do
			placed[#placed + 1] = obj
		end

		for _, obj in ipairs(automatic) do
			local best_u, best_v, best_score = nil, nil, -math.huge
			local margin = (obj.radius + 1.25) / TILE_SCALE
			local step = 0.25
			local v = 0.5
			while v <= h - 0.5 do
				local u = 0.5
				while u <= w - 0.5 do
					if u >= margin and u <= w - margin and v >= margin and v <= h - margin then
						local path_d = Dist(u, v, gx, Clamp(v, 0, path_end)) * TILE_SCALE
						local ok = path_d >= obj.radius + 0.75
						local nearest = 12
						local lake = nil
						if ok then
							for _, other in ipairs(placed) do
								local d = Dist(u, v, other.u, other.v) * TILE_SCALE
								local free = d - obj.radius - other.radius
								if free < spacing then
									ok = false
									break
								end
								nearest = math.min(nearest, free)
								if other.prefab == "ty_lake" then
									lake = other
								end
							end
						end
						if ok then
							local score = math.min(nearest, 8) + math.random() * 1.5
							local edge = math.min(u, v, w - u, h - v) * TILE_SCALE - obj.radius - 0.5
							if edge < 2 then
								score = score - (2 - edge) * 2
							end
							if #placed == 0 then
								score = score + math.min(v, h * 0.65) * 0.8
									- math.abs(math.abs(u - gx) - w * 0.25) * 1.5
									+ math.random()
							end
							if obj.prefab == "ty_house" or obj.prefab == "ty_farmhouse"
								or obj.prefab == "ty_fisherman_house" then
								score = score + v * 0.8
							end
							-- 假山优先放在翠庭湖旁边
							if obj.prefab == "ty_hill" and lake ~= nil then
								local d = Dist(u, v, lake.u, lake.v) * TILE_SCALE
								score = -math.abs(d - (obj.radius + lake.radius + spacing + 1))
									+ math.random() - math.max(0, 2 - edge) * 2
							end
							if score > best_score then
								best_u, best_v, best_score = u, v, score
							end
						end
					end
					u = u + step
				end
				v = v + step
			end
			if best_u == nil then
				return nil, obj.prefab
			end
			placed[#placed + 1] = {
				prefab = obj.prefab,
				skin = obj.skin,
				u = best_u,
				v = best_v,
				radius = obj.radius,
			}
		end
		return placed
	end

	local placed, failed = TryArrange(math.max(path_length, h - 1.5))
	if placed == nil then
		local retry, retry_failed = TryArrange(path_length)
		if retry ~= nil then
			return retry
		end
		failed = retry_failed or failed
	end
	return placed, failed
end

-- 初始布局只保证府衙存在；其余内容在地形生成后布置。
function Town.BuildLayout()
	local cfg = Cfg()
	local objects = {}
	local residence = "ty_residence_shuntian"
	for _, def in ipairs(cfg.buildings or {}) do
		if def.plaza then
			residence = def.prefab
			break
		end
	end
	objects[residence] = {
		{ x = 0, y = 0, properties = {}, width = 0, height = 0 },
	}
	return {
		type = LAYOUT.STATIC,
		scale = 1,
		ground_types = { ResolveTile(cfg.plaza_tile, WORLD_TILES.ROAD) },
		ground = {
			{ 0, 0, 0 },
			{ 0, 0, 0 },
			{ 0, 0, 0 },
		},
		layout = objects,
		start_mask = PLACE_MASK.IGNORE_IMPASSABLE_BARREN_RESERVED,
		fill_mask = PLACE_MASK.IGNORE_IMPASSABLE_BARREN_RESERVED,
		layout_position = LAYOUT_POSITION.CENTER,
		disable_transform = true,
	}
end

local function NodeRoom(id)
	if type(id) ~= "string" then
		return nil
	end
	local prefix = "Ty Shuntian:"
	if string.sub(id, 1, #prefix) ~= prefix then
		return nil
	end
	local room = string.match(id, "([^:]+)$")
	if room == "TyShuntianCore" or room == "TyShuntianGrass" then
		return room
	end
	return nil
end

function Town.Generate(save)
	local cfg = Cfg()
	local map = save and save.map
	local topology = map and map.topology
	if topology == nil or topology.ids == nil or save.ents == nil or WorldSim == nil then
		return false
	end

	local S = {
		width = map.width,
		height = map.height,
		ents = save.ents,
		cells = {},
		cell = {},
		roads = {},
		road_list = {},
		centers = {},
		center_list = {},
		used = {},
		blocked = {},
		courtyard = {},
		town = {},
		park = {},
		clearance = {},
		objects = {},
		created = {},
	}
	local width, height = S.width, S.height

	local function Key(x, y)
		return y * width + x
	end

	local function Cell(x, y)
		if x < 0 or y < 0 or x >= width or y >= height then
			return nil
		end
		return S.cell[Key(x, y)]
	end

	local function AddCell(x, y, room)
		if x < 1 or y < 1 or x >= width - 1 or y >= height - 1 then
			return
		end
		local k = Key(x, y)
		if S.cell[k] ~= nil then
			return
		end
		local tile = WorldSim:GetTile(x, y)
		if tile == nil or not TileGroupManager:IsLandTile(tile)
			or TileGroupManager:IsImpassableTile(tile)
			or tile == WORLD_TILES.IMPASSABLE
			or (WORLD_TILES.FAKE_GROUND ~= nil and tile == WORLD_TILES.FAKE_GROUND) then
			return
		end
		local c = { x = x, y = y, k = k, core = room == "TyShuntianCore" }
		S.cell[k] = c
		S.cells[#S.cells + 1] = c
	end

	for _, id in ipairs(topology.ids) do
		local room = NodeRoom(id)
		if room ~= nil then
			-- GetPointsForSite 会排除已被占用或保留的地皮，因此扫描整个区域多边形
			local poly_x, poly_y = WorldSim:GetSitePolygon(id)
			if poly_x ~= nil and poly_y ~= nil and #poly_x > 0 then
				local minx, maxx = poly_x[1], poly_x[1]
				local miny, maxy = poly_y[1], poly_y[1]
				for i = 2, #poly_x do
					minx = math.min(minx, poly_x[i])
					maxx = math.max(maxx, poly_x[i])
					miny = math.min(miny, poly_y[i])
					maxy = math.max(maxy, poly_y[i])
				end
				for y = math.max(1, math.floor(miny) - 1), math.min(height - 2, math.ceil(maxy) + 1) do
					for x = math.max(1, math.floor(minx) - 1), math.min(width - 2, math.ceil(maxx) + 1) do
						if WorldSim:PointInSite(id, x, y) then
							AddCell(x, y, room)
						end
					end
				end
			end

			local xs, ys = WorldSim:GetPointsForSite(id)
			for i = 1, #(xs or {}) do
				AddCell(xs[i], ys[i], room)
			end
		end
	end
	if #S.cells == 0 then
		return false
	end
	print(string.format("[TY] Shuntian: found %d land tiles.", #S.cells))

	table.sort(S.cells, function(a, b) return a.k < b.k end)

	local tiles = {
		road = ResolveTile(cfg.road_tile, WORLD_TILES.ROAD),
		plaza = ResolveTile(cfg.plaza_tile, WORLD_TILES.ROAD),
		yard = ResolveTile(cfg.yard_tile, WORLD_TILES.GRASS),
		park = ResolveTile(cfg.park_tile, WORLD_TILES.GRASS),
	}

	local function Paint(x, y, tile)
		local c = Cell(x, y)
		if c ~= nil and tile ~= nil then
			WorldSim:SetTile(x, y, tile)
			S.town[c.k] = true
		end
	end

	local function EntityTile(e)
		return math.floor(e.x / TILE_SCALE + width / 2 + 0.5),
			math.floor(e.z / TILE_SCALE + height / 2 + 0.5)
	end

	local function AddEntity(prefab, x, y, data)
		if prefab == nil then
			return nil
		end
		local e = {
			x = (x - width / 2) * TILE_SCALE,
			z = (y - height / 2) * TILE_SCALE,
		}
		if data ~= nil then
			e.data = data
		end
		S.ents[prefab] = S.ents[prefab] or {}
		table.insert(S.ents[prefab], e)
		S.created[e] = true
		return e
	end

	-- 找到初始布局中的府衙，稍后移动到小镇中心
	local residence_prefab = "ty_residence_shuntian"
	for _, def in ipairs(cfg.buildings or {}) do
		if def.plaza then
			residence_prefab = def.prefab
			break
		end
	end
	local anchor = nil
	for _, e in ipairs(S.ents[residence_prefab] or {}) do
		local x, y = EntityTile(e)
		if Cell(x, y) ~= nil then
			anchor = e
			break
		end
	end

	-- 初始府衙是世界生成时唯一的府衙，确保移动时移除原位置的府衙
	if anchor == nil then
		local initial = S.ents[residence_prefab]
		if initial ~= nil and #initial == 1 then
			anchor = initial[1]
		end
	end

	local clear = ToSet(cfg.clear_prefabs)
	local ignore = ToSet(cfg.ignore_prefabs)
	for prefab, list in pairs(S.ents) do
		if type(list) == "table" and not clear[prefab] and not ignore[prefab] then
			for _, e in ipairs(list) do
				if e ~= anchor and e.x ~= nil and e.z ~= nil then
					local x, y = EntityTile(e)
					local c = Cell(x, y)
					if c ~= nil then
						S.blocked[c.k] = true
					end
				end
			end
		end
	end

	-- 到地形边界的距离
	do
		local queue = {}
		for _, c in ipairs(S.cells) do
			for _, d in ipairs(DIRS) do
				if Cell(c.x + d[1], c.y + d[2]) == nil then
					S.clearance[c.k] = 1
					queue[#queue + 1] = c
					break
				end
			end
		end
		local head = 1
		while head <= #queue do
			local c = queue[head]
			head = head + 1
			for _, d in ipairs(DIRS) do
				local n = Cell(c.x + d[1], c.y + d[2])
				if n ~= nil and S.clearance[n.k] == nil then
					S.clearance[n.k] = S.clearance[c.k] + 1
					queue[#queue + 1] = n
				end
			end
		end
	end

	local road_width = Clamp(math.floor(cfg.road_width or 2), 1, 4)
	local brush_min = -math.floor((road_width - 1) / 2)
	local brush_max = brush_min + road_width - 1

	local road_cache = {}
	local function CanRoad(x, y)
		local c0 = Cell(x, y)
		if c0 == nil then
			return false
		end
		local cached = road_cache[c0.k]
		if cached ~= nil then
			return cached
		end
		local result = true
		for oy = brush_min, brush_max do
			for ox = brush_min, brush_max do
				local c = Cell(x + ox, y + oy)
				if c == nil or S.blocked[c.k] or S.used[c.k] then
					result = false
					break
				end
			end
			if not result then
				break
			end
		end
		road_cache[c0.k] = result
		return result
	end

	-- 选择核心区域中较开阔的位置作为中心
	local start, residence = nil, nil
	do
		local best = -math.huge
		for _, c in ipairs(S.cells) do
			if CanRoad(c.x, c.y) then
				local score = math.min(S.clearance[c.k] or 1, 8) + (c.core and 5 or 0)
				score = score + math.random() * 0.5
				if score > best then
					for _, d in ipairs({ { 0, -1 }, { 1, 0 }, { -1, 0 }, { 0, 1 } }) do
						local r = Cell(c.x + d[1] * 2, c.y + d[2] * 2)
						if r ~= nil and not S.blocked[r.k] then
							start, residence = c, r
							best = score
							break
						end
					end
				end
			end
		end
	end
	if start == nil then
		print("[TY] Shuntian: no suitable terrain for town.")
		return false
	end

	-- 限制在与中心连通的陆地内
	do
		local connected = { [start.k] = true }
		local queue = { start }
		local head = 1
		local max_radius = cfg.max_radius or 0
		while head <= #queue do
			local c = queue[head]
			head = head + 1
			for _, d in ipairs(DIRS) do
				local n = Cell(c.x + d[1], c.y + d[2])
				if n ~= nil and not connected[n.k]
					and (max_radius <= 0 or Dist(n.x, n.y, start.x, start.y) <= max_radius) then
					connected[n.k] = true
					queue[#queue + 1] = n
				end
			end
		end
		local cells = {}
		for _, c in ipairs(S.cells) do
			if connected[c.k] then
				cells[#cells + 1] = c
			else
				S.cell[c.k] = nil
			end
		end
		S.cells = cells
	end

	local phase = {
		math.random() * math.pi * 2,
		math.random() * math.pi * 2,
		math.random() * math.pi * 2,
	}
	local function Noise(x, y)
		return (math.sin(x * 0.31 + phase[1])
			+ math.sin(y * 0.27 + phase[2])
			+ math.sin((x + y) * 0.19 + phase[3])) / 3
	end

	-- 府衙及其周围不让街道穿过
	S.used[residence.k] = true
	for _, d in ipairs(DIRS) do
		local c = Cell(residence.x + d[1], residence.y + d[2])
		if c ~= nil and Dist(c.x, c.y, start.x, start.y) > 1.5 then
			-- 保留府衙后方的空间
			if (c.x - residence.x) * (start.x - residence.x)
				+ (c.y - residence.y) * (start.y - residence.y) < 0 then
				S.used[c.k] = true
			end
		end
	end

	-- 区域裁剪和府衙占位完成后，重新计算可铺路位置
	for k in pairs(road_cache) do
		road_cache[k] = nil
	end

	local function AddRoad(x, y)
		local k = Key(x, y)
		if not S.centers[k] then
			S.centers[k] = true
			S.center_list[#S.center_list + 1] = Cell(x, y)
		end
		for oy = brush_min, brush_max do
			for ox = brush_min, brush_max do
				local c = Cell(x + ox, y + oy)
				if c ~= nil and not S.roads[c.k] then
					S.roads[c.k] = true
					S.road_list[#S.road_list + 1] = c
				end
			end
		end
	end

	local function RoadDistances(source)
		local dist = {}
		local queue = {}
		for _, c in ipairs(source) do
			dist[c.k] = 0
			queue[#queue + 1] = c
		end
		local head = 1
		while head <= #queue do
			local c = queue[head]
			head = head + 1
			for _, d in ipairs(DIRS) do
				local n = Cell(c.x + d[1], c.y + d[2])
				if n ~= nil and dist[n.k] == nil then
					dist[n.k] = dist[c.k] + 1
					queue[#queue + 1] = n
				end
			end
		end
		return dist
	end

	-- 从已有街道出发，寻找沿地形内部延伸的路径
	local function FindPath(sources, is_goal)
		local heap = {}
		local costs, parents = {}, {}, {}
		local nearby = RoadDistances(S.center_list)
		local turn_cost = cfg.turn_cost or 2.5
		local avoid = cfg.edge_avoidance or 2

		-- 使用带方向的状态，使街道保持连续的直线段
		for _, c in ipairs(sources) do
			local state = c.k * 5
			costs[state] = 0
			Push(heap, { cost = 0, state = state, c = c, dir = 0 })
		end

		while #heap > 0 do
			local cur = Pop(heap)
			if cur.cost == costs[cur.state] then
				if is_goal(cur.c, cur.cost) then
					local path = {}
					local state = cur.state
					while state ~= nil do
						local k = math.floor(state / 5)
						table.insert(path, 1, S.cell[k])
						state = parents[state]
					end
					return path
				end
				for dir, d in ipairs(DIRS) do
					local n = Cell(cur.c.x + d[1], cur.c.y + d[2])
					if n ~= nil and CanRoad(n.x, n.y) then
						local clearance = S.clearance[n.k] or 1
						local cost = 1 + 0.35 * (Noise(n.x, n.y) + 1)
						if clearance < 4 then
							cost = cost + (4 - clearance) * avoid
						end
						if cur.dir ~= 0 and cur.dir ~= dir then
							cost = cost + turn_cost
						end
						local nd = nearby[n.k]
						if S.centers[n.k] then
							cost = cost + 2
						elseif nd ~= nil and nd <= 4 then
							-- 避免新街道与已有街道平行重叠
							if nd == 1 and not S.centers[cur.c.k] then
								cost = cost + 12
							else
								cost = cost + (5 - nd) * 1.5
							end
						end
						local state = n.k * 5 + dir
						local total = cur.cost + cost
						if costs[state] == nil or total < costs[state] then
							costs[state] = total
							parents[state] = cur.state
								Push(heap, { cost = total, state = state, c = n, dir = dir })
						end
					end
				end
			end
		end
		return nil
	end

	local function ApplyPath(path)
		for _, c in ipairs(path) do
			AddRoad(c.x, c.y)
		end
	end

	AddRoad(start.x, start.y)

	local spacing = math.max(4, cfg.street_spacing or 12)
	local max_branches = math.max(0, math.floor(cfg.max_branches or 12))
	local endpoints = {}
	local unreachable = {}

	for _ = 1, max_branches do
		local distances = RoadDistances(S.center_list)
		local target, best = nil, -1
		for _, c in ipairs(S.cells) do
			local d = distances[c.k]
			if d ~= nil and not unreachable[c.k] and CanRoad(c.x, c.y) then
				local clearance = S.clearance[c.k] or 1
				if clearance >= 3 then
					local score = d + math.min(clearance, 5) * 0.8
					if score > best then
						target, best = c, score
					end
				end
			end
		end
		if target == nil or distances[target.k] < spacing then
			break
		end
		local path = FindPath(S.center_list, function(c)
			return c.k == target.k
		end)
		if path ~= nil and #path > 1 then
			ApplyPath(path)
			endpoints[#endpoints + 1] = {
				c = path[#path],
				prev = path[#path - 1],
			}
		else
			unreachable[target.k] = true
		end
	end

	-- 街道末端继续延伸，遇到边界时转向，顺着地形前进
	if cfg.extend_streets ~= false then
		local length = math.max(0, math.floor(cfg.extension_length or 8))
		for _, ep in ipairs(endpoints) do
			local x, y = ep.c.x, ep.c.y
			local dx, dy = x - ep.prev.x, y - ep.prev.y
			local own = {}
			own[Key(x, y)] = true

			local function ExtensionFree(nx, ny)
				if not CanRoad(nx, ny) then
					return false
				end
				local c = Cell(nx, ny)
				if (S.clearance[c.k] or 0) < 2 then
					return false
				end
				for oy = -3, 3 do
					for ox = -3, 3 do
						local n = Cell(nx + ox, ny + oy)
						if n ~= nil and S.centers[n.k] and not own[n.k] then
							return false
						end
					end
				end
				return true
			end

			for _ = 1, length do
				local moved = false
				local choices = { { dx, dy }, { -dy, dx }, { dy, -dx } }
				if math.random() < 0.5 then
					choices[2], choices[3] = choices[3], choices[2]
				end
				for i, d in ipairs(choices) do
					local nx, ny = x + d[1], y + d[2]
					if (i == 1 or not CanRoad(x + dx, y + dy)) and ExtensionFree(nx, ny) then
						x, y = nx, ny
						dx, dy = d[1], d[2]
						AddRoad(x, y)
						own[Key(x, y)] = true
						moved = true
						break
					end
				end
				if not moved then
					break
				end
			end
		end
	end

	-- 在街道之间添加少量笔直的横向连接，形成环路
	local loop_count = math.max(0, math.floor(cfg.loop_count or 0))
	if loop_count > 0 then
		local candidates = {}
		for _, c in ipairs(S.center_list) do
			candidates[#candidates + 1] = c
		end
		for i = #candidates, 2, -1 do
			local j = math.random(i)
			candidates[i], candidates[j] = candidates[j], candidates[i]
		end

		local made = 0
		local loop_starts = {}
		for _, c in ipairs(candidates) do
			if made >= loop_count then
				break
			end
			local separated = true
			for _, prev in ipairs(loop_starts) do
				if Dist(c.x, c.y, prev.x, prev.y) < spacing then
					separated = false
					break
				end
			end
			if separated then
				for _, d in ipairs({ DIRS[1], DIRS[2] }) do
					local path = {}
					local connected = false
					for step = 1, math.floor(spacing * 1.8) do
						local x, y = c.x + d[1] * step, c.y + d[2] * step
						if not CanRoad(x, y) then
							break
						end
						local n = Cell(x, y)
						if S.centers[n.k] then
							connected = step >= 6
							break
						end
						-- 连接途中不能与已有街道平行或重叠
						local conflict = false
						if step > 2 then
							for _, side in ipairs({ { -d[2], d[1] }, { d[2], -d[1] } }) do
								local other = Cell(x + side[1], y + side[2])
								if other ~= nil and S.roads[other.k] then
									conflict = true
								end
							end
						end
						if conflict then
							break
						end
						path[#path + 1] = n
					end
					if connected then
						ApplyPath(path)
						loop_starts[#loop_starts + 1] = c
						made = made + 1
						break
					end
				end
			end
		end
	end

	-- 不规则的中心广场
	local plaza = {}
	local plaza_half = math.max(1, cfg.plaza_half or 3)
	do
		local px = (start.x + residence.x) / 2
		local py = (start.y + residence.y) / 2
		local r = math.ceil(plaza_half + 2)
		local queue = { residence }
		local seen = { [residence.k] = true }
		local head = 1
		while head <= #queue do
			local c = queue[head]
			head = head + 1
			local d = Dist(c.x, c.y, px, py)
			local limit = plaza_half + Noise(c.x * 1.7, c.y * 1.7) * 1.2
			if c == residence or (d <= limit and not S.blocked[c.k]) then
				plaza[c.k] = true
				for _, dir in ipairs(DIRS) do
					local nx, ny = c.x + dir[1], c.y + dir[2]
					local n = Cell(nx, ny)
					if n ~= nil and not seen[n.k]
						and math.abs(nx - px) <= r + 1 and math.abs(ny - py) <= r + 1 then
						seen[n.k] = true
						queue[#queue + 1] = n
					end
				end
			end
		end
	end

	-- 沿街道铺设不规则的花园地皮
	do
		local distances = RoadDistances(S.road_list)
		local edge_width = math.max(0, cfg.edge_width or 3)
		local variation = math.max(0, cfg.edge_variation or 1.5)
		for _, c in ipairs(S.cells) do
			local d = distances[c.k]
			if d ~= nil and not S.blocked[c.k] then
				local limit = edge_width + Noise(c.x, c.y) * variation * 1.5
				if d <= limit then
					Paint(c.x, c.y, tiles.yard)
				end
			end
		end
		for _, c in ipairs(S.road_list) do
			Paint(c.x, c.y, tiles.road)
		end
		for k in pairs(plaza) do
			local c = S.cell[k]
			if not S.roads[k] then
				Paint(c.x, c.y, tiles.plaza)
			end
		end
	end

	local function IsStreet(x, y)
		local c = Cell(x, y)
		return c ~= nil and (S.roads[c.k] or (plaza[c.k] and c.k ~= residence.k)) or false
	end

	local function Free(x, y)
		local c = Cell(x, y)
		return c ~= nil and not S.blocked[c.k] and not S.used[c.k]
			and not S.roads[c.k] and not plaza[c.k]
	end

	local function AdjacentStreet(x, y)
		for _, d in ipairs(DIRS) do
			if IsStreet(x + d[1], y + d[2]) then
				return true
			end
		end
		return false
	end

	local function Place(prefab, x, y)
		local c = Cell(x, y)
		if c == nil then
			return false
		end
		S.used[c.k] = true
		S.town[c.k] = true
		AddEntity(prefab, x, y)
		S.objects[#S.objects + 1] = { x = x, y = y, prefab = prefab }
		return true
	end

	-- 府衙与主线道具
	if anchor ~= nil then
		local list = S.ents[residence_prefab]
		for i = #list, 1, -1 do
			if list[i] == anchor then
				table.remove(list, i)
			end
		end
	end
	Place(residence_prefab, residence.x, residence.y)

	local function Nearest(tx, ty, max_radius, predicate)
		local best, best_d = nil, math.huge
		for _, c in ipairs(S.cells) do
			local d = Dist(c.x, c.y, tx, ty)
			if d < best_d and d <= max_radius and predicate(c) then
				best, best_d = c, d
			end
		end
		return best
	end

	local farmer = residence
	local plot_cfg = cfg.quest_plot or {}
	local BARREN_DATA = { pickable = { cycles_left = 0, picked = true } }

	local function QuestData(def)
		if def.barren then
			return BARREN_DATA
		end
		return nil
	end

	local function PlaceQuestItem(def, x, y)
		local tx, ty = math.floor(x + 0.5), math.floor(y + 0.5)
		local c = Cell(tx, ty)
		if c ~= nil then
			S.used[c.k] = true
			S.town[c.k] = true
		end
		AddEntity(def.prefab, x, y, QuestData(def))
		if def.prefab == "ty_quest_farmer" then
			farmer = { x = tx, y = ty }
		end
	end

	local function FindQuestPlot(w, h, max_path, prefer_edge)
		local best, best_score = nil, math.huge
		local gate = math.floor(w / 2)
		local min_distance = plot_cfg.min_distance or 10
		local edge_clearance = plot_cfg.edge_clearance or 5

		for _, front in ipairs(S.cells) do
			if Free(front.x, front.y) then
				for _, d in ipairs(DIRS) do
					local dx, dy = d[1], d[2]
					local connection = {}
					local connected = false
					for step = 1, max_path + 1 do
						local x, y = front.x - dx * step, front.y - dy * step
						if IsStreet(x, y) then
							connected = true
							break
						end
						if step > max_path or not Free(x, y) then
							break
						end
						connection[#connection + 1] = Cell(x, y)
					end
					if connected then
						local lx, ly = -dy, dx
						local ox = front.x - lx * gate
						local oy = front.y - ly * gate
						local fits = true
						local clear_sum, clear_n = 0, 0
						for j = 0, h - 1 do
							for i = 0, w - 1 do
								local x, y = ox + lx * i + dx * j, oy + ly * i + dy * j
								if not Free(x, y) then
									fits = false
									break
								end
								local c = Cell(x, y)
								clear_sum = clear_sum + (S.clearance[c.k] or 1)
								clear_n = clear_n + 1
							end
							if not fits then
								break
							end
						end
						if fits then
							local cx = ox + lx * (w - 1) / 2 + dx * (h - 1) / 2
							local cy = oy + ly * (w - 1) / 2 + dy * (h - 1) / 2
							local dist = Dist(cx, cy, start.x, start.y)
							local clear = clear_n > 0 and (clear_sum / clear_n) or 1
							if dist >= min_distance and (not prefer_edge or clear <= edge_clearance) then
								local score = clear * 4 - dist + #connection * 2 + math.random()
								if score < best_score then
									best_score = score
									best = {
										ox = ox, oy = oy, dx = dx, dy = dy, lx = lx, ly = ly,
										w = w, h = h, x = cx, y = cy, connection = connection,
									}
								end
							end
						end
					end
				end
			end
		end
		return best
	end

	local function BuildQuestPlot(plot)
		local path_tile = ResolveTile(plot_cfg.path_tile, tiles.road)
		local plot_tile = ResolveTile(plot_cfg.tile, WORLD_TILES.GRASS)
		for _, c in ipairs(plot.connection or {}) do
			if not S.roads[c.k] then
				S.roads[c.k] = true
				S.road_list[#S.road_list + 1] = c
			end
			S.used[c.k] = true
			Paint(c.x, c.y, path_tile)
		end

		local corner_x = plot.ox - plot.lx * 0.5 - plot.dx * 0.5
		local corner_y = plot.oy - plot.ly * 0.5 - plot.dy * 0.5
		local function Point(u, v)
			return corner_x + plot.lx * u + plot.dx * v,
				corner_y + plot.ly * u + plot.dy * v
		end

		for j = 0, plot.h - 1 do
			for i = 0, plot.w - 1 do
				local x = plot.ox + plot.lx * i + plot.dx * j
				local y = plot.oy + plot.ly * i + plot.dy * j
				local c = Cell(x, y)
				if c ~= nil then
					S.used[c.k] = true
					S.town[c.k] = true
					Paint(x, y, plot_tile)
				end
			end
		end

		for _, def in ipairs(cfg.quest or {}) do
			local u = def.u or plot.w / 2
			local v = def.v or plot.h / 2
			local x, y = Point(u, v)
			PlaceQuestItem(def, x, y)
		end
	end

	local placed_plot = false
	if plot_cfg.enabled ~= false then
		local w = math.max(4, math.floor(plot_cfg.width or 6))
		local h = math.max(4, math.floor(plot_cfg.depth or 5))
		local max_path = math.max(0, math.floor(plot_cfg.connect_distance or 8))
		local plot = FindQuestPlot(w, h, max_path, true)
		if plot == nil then
			plot = FindQuestPlot(w, h, max_path, false)
		end
		if plot ~= nil then
			BuildQuestPlot(plot)
			placed_plot = true
			print("[TY] Shuntian: placed quest plot")
		else
			print("[TY] Shuntian: no suitable terrain for quest plot")
		end
	end

	if not placed_plot then
		for _, def in ipairs(cfg.quest or {}) do
			local tx = residence.x + (def.dx or ((def.u or 3) - 3))
			local ty = residence.y + (def.dy or ((def.v or 1) - 1))
			local function QuestFree(c)
				return not S.blocked[c.k] and not S.used[c.k] and not S.roads[c.k]
			end
			local c = Nearest(tx, ty, 2, function(c)
				return QuestFree(c) and Dist(c.x, c.y, residence.x, residence.y) <= 4
			end)
			if c == nil then
				c = Nearest(residence.x, residence.y, 4, QuestFree)
			end
			if c == nil then
				c = Nearest(residence.x, residence.y, 6, function(c)
					return not S.blocked[c.k] and not S.used[c.k]
				end)
			end
			if c ~= nil then
				PlaceQuestItem(def, c.x, c.y)
			else
				print("[TY] Shuntian: unable to place quest item " .. tostring(def.prefab))
			end
		end

		if cfg.farming_space ~= false then
			local c = Nearest(farmer.x, farmer.y, 2, function(c)
				return Free(c.x, c.y)
			end)
			if c == nil then
				c = Nearest(farmer.x, farmer.y, 3, function(c)
					return plaza[c.k] and not S.used[c.k] and not S.roads[c.k] and not S.blocked[c.k]
				end)
			end
			if c ~= nil then
				S.used[c.k] = true
				Paint(c.x, c.y, WORLD_TILES.GRASS)
			end
		end
	end

	-- 小院
	local yard_cfg = cfg.courtyards or {}
	local yards = {}

	local function FenceRotation(dx, dy)
		-- 原版木栅栏：rot 0 沿 z 轴，rot 2 沿 x 轴
		if dx ~= 0 then
			return 2
		end
		return 0
	end

	local function FindCourtyard(template, gap)
		local w = math.max(3, math.floor(template.width or 5))
		local h = math.max(3, math.floor(template.depth or 5))
		local gate = Clamp(math.floor(template.gate_index or (math.floor(w / 2) + 1)), 1, w) - 1
		local best, best_score = nil, math.huge

		local frontage = {}
		for _, c in ipairs(S.cells) do
			if S.roads[c.k] or (plaza[c.k] and c.k ~= residence.k) then
				frontage[#frontage + 1] = c
			end
		end

		for _, street in ipairs(frontage) do
			for _, d in ipairs(DIRS) do
				local dx, dy = d[1], d[2]
				local lx, ly = -dy, dx
				local ox = street.x + dx - lx * gate
				local oy = street.y + dy - ly * gate

				if Free(street.x + dx, street.y + dy) then
					local ok = true
					for j = 0, h - 1 do
						for i = 0, w - 1 do
							local x, y = ox + lx * i + dx * j, oy + ly * i + dy * j
							if not Free(x, y) then
								ok = false
								break
							end
						end
						if not ok then
							break
						end
					end

					if ok and gap > 0 then
						for j = -gap, h - 1 + gap do
							for i = -gap, w - 1 + gap do
								local c = Cell(ox + lx * i + dx * j, oy + ly * i + dy * j)
								if c ~= nil and S.courtyard[c.k] then
									ok = false
								end
							end
						end
					end

					if ok then
						local cx = ox + lx * (w - 1) / 2 + dx * (h - 1) / 2
						local cy = oy + ly * (w - 1) / 2 + dy * (h - 1) / 2
						local score = Dist(cx, cy, start.x, start.y) * 0.18 + math.random() * 3
						local spread = yard_cfg.spread or 10
						for _, yard in ipairs(yards) do
							local d = Dist(cx, cy, yard.x, yard.y)
							if d < spread then
								score = score + (spread - d) * 1.5
							end
						end
						local touching = 0
						for i = 0, w - 1 do
							if IsStreet(ox + lx * i - dx, oy + ly * i - dy) then
								touching = touching + 1
							end
						end
						score = score + (w - touching) * 0.6
						if score < best_score then
							best_score = score
							best = {
								ox = ox, oy = oy, dx = dx, dy = dy, lx = lx, ly = ly,
								w = w, h = h, gate = gate, x = cx, y = cy,
							}
						end
					end
				end
			end
		end
		return best
	end

	-- 街道旁放不下时，在附近空地放置小院，并用小路把院门接到街道
	local function FindConnectedCourtyard(template)
		local max_distance = math.max(0, math.floor(yard_cfg.connect_distance or 0))
		if max_distance == 0 then
			return nil
		end
		local w = math.max(3, math.floor(template.width or 5))
		local h = math.max(3, math.floor(template.depth or 5))
		local gate = Clamp(math.floor(template.gate_index or (math.floor(w / 2) + 1)), 1, w) - 1
		local best, best_score = nil, math.huge

		for _, front in ipairs(S.cells) do
			if Free(front.x, front.y) then
				for _, d in ipairs(DIRS) do
					local dx, dy = d[1], d[2]
					local connection = {}
					local connected = false
					for step = 1, max_distance + 1 do
						local x, y = front.x - dx * step, front.y - dy * step
						if IsStreet(x, y) then
							connected = true
							break
						end
						if step > max_distance or not Free(x, y) then
							break
						end
						connection[#connection + 1] = Cell(x, y)
					end
					if connected then
						local lx, ly = -dy, dx
						local ox, oy = front.x - lx * gate, front.y - ly * gate
						local cx = ox + lx * (w - 1) / 2 + dx * (h - 1) / 2
						local cy = oy + ly * (w - 1) / 2 + dy * (h - 1) / 2
						local score = #connection * 10 + Dist(cx, cy, start.x, start.y) * 0.18
						if score < best_score then
							local ok = true
							for j = 0, h - 1 do
								for i = 0, w - 1 do
									if not Free(ox + lx * i + dx * j, oy + ly * i + dy * j) then
										ok = false
										break
									end
								end
								if not ok then
									break
								end
							end
							if ok then
								best_score = score
								best = {
									ox = ox, oy = oy, dx = dx, dy = dy, lx = lx, ly = ly,
									w = w, h = h, gate = gate, x = cx, y = cy,
									connection = connection,
								}
							end
						end
					end
				end
			end
		end
		return best
	end

	local function BuildCourtyard(yard, template)
		for _, c in ipairs(yard.connection or {}) do
			if not S.roads[c.k] then
				S.roads[c.k] = true
				S.road_list[#S.road_list + 1] = c
			end
			Paint(c.x, c.y, tiles.road)
		end
		local w, h = yard.w, yard.h
		local mirrored = template.mirrored == true

		local function TileAt(i, j)
			return yard.ox + yard.lx * i + yard.dx * j,
				yard.oy + yard.ly * i + yard.dy * j
		end

		local corner_x = yard.ox - yard.lx * 0.5 - yard.dx * 0.5
		local corner_y = yard.oy - yard.ly * 0.5 - yard.dy * 0.5
		local function Point(u, v)
			return corner_x + yard.lx * u + yard.dx * v,
				corner_y + yard.ly * u + yard.dy * v
		end

		local yard_tile = ResolveTile(template.tile or yard_cfg.tile, tiles.yard)
		local path_tile = ResolveTile(template.path_tile or yard_cfg.path_tile, tiles.road)
		local path_length = math.max(0, math.floor(template.path_length or yard_cfg.path_length or 2))
		for j = 0, h - 1 do
			for i = 0, w - 1 do
				local x, y = TileAt(i, j)
				local k = Key(x, y)
				S.used[k] = true
				S.courtyard[k] = true
				local tile = yard_tile
				if i == yard.gate and j < path_length then
					tile = path_tile
				end
				Paint(x, y, tile)
			end
		end

		local fenced = template.fenced
		if fenced == nil then
			fenced = yard_cfg.fenced
		end
		local fence = template.fence or yard_cfg.fence or "fence"
		local gate_prefab = template.gate or yard_cfg.gate or "fence_gate"
		local gate_width = Clamp(math.floor(yard_cfg.gate_width or 2), 1, 2)
		local per_tile = math.floor(TILE_SCALE)
		local gate_first = yard.gate * per_tile + 1
		local gate_last = gate_first + gate_width - 1

		local function AddFence(i, j, dirx, diry, is_gate, swingright)
			local x, y = Point((i + 0.5) / TILE_SCALE, (j + 0.5) / TILE_SCALE)
			local data = { rot = FenceRotation(dirx, diry) }
			if is_gate then
				data.isopen = yard_cfg.gate_open == true
				data.swingright = swingright == true
				AddEntity(gate_prefab, x, y, data)
			else
				-- 原版墙体默认以一半耐久生成，庭院墙体生成时设为完整状态
				if string.sub(fence, 1, 5) == "wall_" then
					data = { health = { percent = 1 } }
				end
				AddEntity(fence, x, y, data)
			end
		end

		if fenced ~= false then
			local fw, fh = w * per_tile, h * per_tile
			for i = 0, fw - 1 do
				local is_gate = i >= gate_first and i <= gate_last
				local swingright = false
				if is_gate and gate_width == 2 then
					-- 双开门互相配对：世界坐标较小的一侧 swingright=false
					local axis = yard.lx + yard.ly
					if axis > 0 then
						swingright = i == gate_last
					else
						swingright = i == gate_first
					end
				end
				AddFence(i, 0, yard.lx, yard.ly, is_gate, swingright)
				AddFence(i, fh - 1, yard.lx, yard.ly, false)
			end
			for j = 1, fh - 2 do
				AddFence(0, j, yard.dx, yard.dy, false)
				AddFence(fw - 1, j, yard.dx, yard.dy, false)
			end
		end

		for _, obj in ipairs(template.objects or {}) do
			local u, v = obj.u or w / 2, obj.v or h / 2
			if mirrored then
				u = w - u
			end
			local x, y = Point(u, v)
			local ent = AddEntity(obj.prefab, x, y)
			if ent ~= nil and obj.skin ~= nil then
				ent.skinname = obj.skin
				ent.skin_id = 0
			end
		end

		yards[#yards + 1] = yard
	end

	if yard_cfg.enabled ~= false then
		local templates = yard_cfg.templates or {}
		local requested = 0

		local function MirrorTemplate(original)
			local template = {}
			for k, v in pairs(original) do
				template[k] = v
			end
			local w = math.max(3, math.floor(original.width or 5))
			local gate = Clamp(math.floor(original.gate_index or (math.floor(w / 2) + 1)), 1, w)
			template.gate_index = w + 1 - gate
			template.mirrored = true
			return template
		end

		for index, original in ipairs(templates) do
			local count = 0
			if original.enabled ~= false then
				count = math.max(0, math.floor(original.count or 1))
			end
			local name = original.name or tostring(index)
			for _ = 1, count do
				requested = requested + 1
				local objects, failed = ArrangeCourtyard(original, yard_cfg)
				if objects == nil then
					print(string.format("[TY] Shuntian: courtyard %s has no room for %s.", name, tostring(failed)))
				else
					local template = {}
					for k, v in pairs(original) do
						template[k] = v
					end
					template.objects = objects

					local attempts = { template }
					local mirror = original.mirror
					if mirror == nil then
						mirror = yard_cfg.mirror
					end
					if mirror ~= false then
						local mirrored = MirrorTemplate(template)
						if math.random() < 0.5 then
							attempts = { mirrored, template }
						else
							attempts = { template, mirrored }
						end
					end

					local placed = false
					for _, attempt in ipairs(attempts) do
						local yard = FindCourtyard(attempt, math.max(0, math.floor(yard_cfg.gap or 0)))
						if yard ~= nil then
							BuildCourtyard(yard, attempt)
							placed = true
							print("[TY] Shuntian: placed courtyard " .. name)
							break
						end
					end
					if not placed then
						local yard = FindConnectedCourtyard(attempts[1])
						if yard ~= nil then
							BuildCourtyard(yard, attempts[1])
							placed = true
							print("[TY] Shuntian: placed courtyard " .. name .. " with a connecting path")
						end
					end
					if not placed then
						print("[TY] Shuntian: no suitable terrain for courtyard " .. name)
					end
				end
			end
		end
		print(string.format("[TY] Shuntian: placed %d/%d courtyards.", #yards, requested))
	end

	-- 公园
	local park_center = nil
	if cfg.park ~= false then
		local radius = math.max(2, cfg.park_radius or 3)
		local best_score = math.huge
		for _, c in ipairs(S.cells) do
			if Free(c.x, c.y) then
				local d = Dist(c.x, c.y, start.x, start.y)
				if d >= 5 and d <= 18 then
					local valid = true
					local r = math.floor(radius)
					for oy = -1, 1 do
						for ox = -1, 1 do
							if not Free(c.x + ox * math.max(1, r - 1), c.y + oy * math.max(1, r - 1)) then
								valid = false
							end
						end
					end
					if valid and Free(c.x, c.y) then
						local score = math.abs(d - 10) + math.random() * 4
						if score < best_score then
							best_score = score
							park_center = c
						end
					end
				end
			end
		end
		if park_center ~= nil then
			local r = math.ceil(radius + 2)
			for oy = -r, r do
				for ox = -r, r do
					local x, y = park_center.x + ox, park_center.y + oy
					local limit = radius + Noise(x * 1.3, y * 1.3) * 1.5
					if Free(x, y) and math.sqrt(ox * ox + oy * oy) <= limit then
						local k = Key(x, y)
						S.park[k] = true
						Paint(x, y, tiles.park)
					end
				end
			end
			if cfg.park_lake ~= false then
				Place("ty_lake", park_center.x, park_center.y)
				for oy = -2, 2 do
					for ox = -2, 2 do
						local c = Cell(park_center.x + ox, park_center.y + oy)
						if c ~= nil and ox * ox + oy * oy <= 5 and S.park[c.k] then
							S.used[c.k] = true
						end
					end
				end
			end
		end
	end

	-- 沿街建筑
	local buildings = { { x = residence.x, y = residence.y } }
	local function BuildingDistance(x, y)
		local best = math.huge
		for _, b in ipairs(buildings) do
			best = math.min(best, Dist(x, y, b.x, b.y))
		end
		return best
	end

	for _, def in ipairs(cfg.buildings or {}) do
		if not def.plaza then
			local skip = def.unique and S.ents[def.prefab] ~= nil and #S.ents[def.prefab] > 0
			if not skip then
				local best = nil
				for pass = 1, 3 do
					local best_score = math.huge
					local min_spacing = pass == 1 and (def.spacing or cfg.building_spacing or 2.5) or 1
					for _, c in ipairs(S.cells) do
						if Free(c.x, c.y) and not S.park[c.k]
							and (pass == 3 or AdjacentStreet(c.x, c.y)) then
							local bd = BuildingDistance(c.x, c.y)
							if bd >= min_spacing then
								local score = Dist(c.x, c.y, start.x, start.y) * 0.35
									+ math.random() * 4
									+ (S.town[c.k] and 0 or 2)
								if score < best_score then
									best, best_score = c, score
								end
							end
						end
					end
					if best ~= nil then
						break
					end
				end
				if best ~= nil then
					Place(def.prefab, best.x, best.y)
					Paint(best.x, best.y, tiles.yard)
					buildings[#buildings + 1] = best
				else
					print("[TY] Shuntian: unable to place " .. tostring(def.prefab))
				end
			end
		end
	end

	-- 沿街灯笼和树木
	local scenery = cfg.scenery or {}
	local function Shuffle(list)
		for i = #list, 2, -1 do
			local j = math.random(i)
			list[i], list[j] = list[j], list[i]
		end
		return list
	end

	local roadside = {}
	for _, c in ipairs(S.cells) do
		if Free(c.x, c.y) and not S.park[c.k] and AdjacentStreet(c.x, c.y) then
			roadside[#roadside + 1] = c
		end
	end
	Shuffle(roadside)

	local function PlaceSpaced(def)
		if def == nil or def.prefab == nil then
			return
		end
		local placed = {}
		local spacing = math.max(1, def.spacing or 3)
		local maxn = math.max(0, def.max or 10)
		for _, c in ipairs(roadside) do
			if #placed >= maxn then
				break
			end
			if Free(c.x, c.y) then
				local ok = true
				for _, p in ipairs(placed) do
					if Dist(c.x, c.y, p.x, p.y) < spacing then
						ok = false
						break
					end
				end
				if ok then
					Place(def.prefab, c.x, c.y)
					placed[#placed + 1] = c
				end
			end
		end
	end
	PlaceSpaced(scenery.lamps)
	PlaceSpaced(scenery.roadside_trees)

	local shuffled = {}
	for _, c in ipairs(S.cells) do
		shuffled[#shuffled + 1] = c
	end
	Shuffle(shuffled)

	local function Scatter(list, predicate)
		for _, def in ipairs(list or {}) do
			local placed = 0
			local need = def.count or 0
			for _, c in ipairs(shuffled) do
				if placed >= need then
					break
				end
				if Free(c.x, c.y) and predicate(c) then
					local crowded = false
					for _, d in ipairs(DIRS) do
						local n = Cell(c.x + d[1], c.y + d[2])
						if n ~= nil and S.used[n.k] and not S.courtyard[n.k] then
							crowded = true
							break
						end
					end
					if not crowded and Place(def.prefab, c.x, c.y) then
						placed = placed + 1
					end
				end
			end
		end
	end

	Scatter(scenery.yard_trees, function(c)
		return S.town[c.k] and not S.park[c.k]
	end)
	if cfg.park ~= false then
		Scatter(scenery.park_prefabs, function(c)
			return S.park[c.k]
		end)
	end
	Scatter(scenery.yard_clutter, function(c)
		return S.town[c.k] and not S.park[c.k]
	end)

	-- 清除小镇范围内的原生杂物
	for prefab in pairs(clear) do
		local list = S.ents[prefab]
		if list ~= nil then
			for i = #list, 1, -1 do
				local e = list[i]
				if not S.created[e] and e.x ~= nil and e.z ~= nil then
					local x, y = EntityTile(e)
					local c = Cell(x, y)
					if c ~= nil and S.town[c.k] then
						table.remove(list, i)
					end
				end
			end
		end
	end

	print(string.format("[TY] Shuntian: generated terrain-following town, %d road tiles, %d courtyards.",
		#S.road_list, #yards))
	return true
end

return Town
