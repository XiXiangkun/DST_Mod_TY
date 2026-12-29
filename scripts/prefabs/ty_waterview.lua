--[[
	翠庭水榭：顺天府固定景观。
	停留时由水景播放合成动画，飞行时由独立的鸟完成升降。
	积雪使用动画资源中的 snow 贴图，由本文件控制显隐。
]]

local assets =
{
	Asset("ANIM", "anim/ty_waterview.zip"),
	Asset("SOUND", "sound/birds.fsb"),
}

local SCALE = 1
local PIXELS_PER_UNIT = 150
local PERCH_X = 36.75 / PIXELS_PER_UNIT
local PERCH_Y = 276.56 / PIXELS_PER_UNIT

local ARRIVE_TIME = 1.3
local LEAVE_TIME = 1.8
local ARRIVE_HEIGHT = 5
local LEAVE_HEIGHT = 7
local DANGER_RANGE = 6

local FLIGHT_NONE = 0
local FLIGHT_ARRIVE = 1
local FLIGHT_LEAVE = 2

local DURATIONS =
{
	land = 14 / 30,
	peck = 23 / 30,
	sleep_pre = 19 / 30,
	sleep_pst = 16 / 30,
	takeoff_pre = 6 / 30,
}

local DANGER_EXCLUDE = { "INLIMBO", "player", "playerghost", "notarget" }
local DANGER_TAGS = { "monster", "scarytoprey", "fire" }
local SNOW_BUILD = "ty_waterview"

local function SyncSnow(inst)
	inst.AnimState:ClearOverrideSymbol("snow")
	inst.AnimState:OverrideSymbol("snow", SNOW_BUILD, "snow")
	if TheWorld ~= nil and TheWorld.state ~= nil and TheWorld.state.issnowcovered then
		inst.AnimState:Show("snow")
	else
		inst.AnimState:Hide("snow")
	end
end

local Evaluate
local EnterIdle

local function Rand(a, b)
	return a + math.random() * (b - a)
end

local function IsNight()
	return TheWorld.state.isnight
end

local function CancelTimer(inst)
	if inst._state_task ~= nil then
		inst._state_task:Cancel()
		inst._state_task = nil
	end
end

local function SetTimer(inst, time, fn)
	CancelTimer(inst)
	inst._state_task = inst:DoTaskInTime(time, function(inst)
		inst._state_task = nil
		if inst:IsValid() and not inst._waterview_removed then
			fn(inst)
		end
	end)
end

local function Play(inst, anim, loop)
	inst.AnimState:PlayAnimation(anim, loop or false)
	SyncSnow(inst)
	local len = inst.AnimState:GetCurrentAnimationLength()
	if len == nil or len <= 0 then
		len = DURATIONS[anim] or 1
	end
	return len
end

local function PlayEmpty(inst)
	if not inst.AnimState:IsCurrentAnimation("takeoff_pst") then
		Play(inst, "takeoff_pst", true)
	end
end

local function RemoveLocalBird(inst)
	local bird = inst._local_bird
	inst._local_bird = nil
	if bird ~= nil and bird:IsValid() then
		bird:Remove()
	end
end

local function UpdateLocalBird(inst)
	local bird = inst._local_bird
	if bird == nil or not bird:IsValid() then
		return
	end

	local arriving = bird._mode == FLIGHT_ARRIVE
	local duration = arriving and ARRIVE_TIME or LEAVE_TIME
	local t = math.max(0, math.min(1, (GetTime() - bird._start) / duration))

	local height, drift, alpha
	if arriving then
		-- 接近树枝时逐渐减速
		local remaining = (1 - t) * (1 - t)
		height = ARRIVE_HEIGHT * remaining
		drift = -1.5 * remaining
		alpha = math.min(1, t / 0.15)
	else
		-- 起飞后逐渐加速
		local rise = t * (0.35 + 0.65 * t)
		height = LEAVE_HEIGHT * rise
		drift = 1.2 * rise
		alpha = t < 0.6 and 1 or (1 - t) / 0.4
	end

	local heading = TheCamera ~= nil and TheCamera:GetHeading() or 45
	local right = (heading + 90) * DEGREES
	local sx, sy = inst.Transform:GetScale()
	local x = (PERCH_X + drift) * math.abs(sx)
	local y = (PERCH_Y + height) * math.abs(sy)

	local px, py, pz = inst.Transform:GetWorldPosition()
	bird.Transform:SetPosition(
		px + math.cos(right) * x,
		py + y,
		pz + math.sin(right) * x
	)
	bird.AnimState:SetMultColour(1, 1, 1, math.max(0, math.min(1, alpha)))
end

local function SyncFlight(inst)
	if TheNet:IsDedicated() or inst._waterview_removed then
		return
	end

	local mode = inst._flight:value()
	local start = inst._flight_start:value()
	if mode == FLIGHT_NONE or inst._visual_sleeping then
		RemoveLocalBird(inst)
		return
	end

	local bird = inst._local_bird
	if bird ~= nil and bird:IsValid() and bird._mode == mode and bird._start == start then
		return
	end

	RemoveLocalBird(inst)

	bird = CreateEntity()
	-- 本地视觉实体，由水景主体同步飞行状态
	bird.persists = false
	bird.entity:AddTransform()
	bird.entity:AddAnimState()
	bird:AddTag("FX")
	bird:AddTag("NOCLICK")
	bird:AddTag("NOBLOCK")
	bird:AddTag("DECOR")
	bird:AddTag("CLASSIFIED")

	bird.Transform:SetNoFaced()
	local sx, sy, sz = inst.Transform:GetScale()
	bird.Transform:SetScale(sx, sy, sz)
	bird.AnimState:SetBank("ty_waterview")
	bird.AnimState:SetBuild("ty_waterview")
	bird.AnimState:PlayAnimation(mode == FLIGHT_ARRIVE and "glide" or "fly", true)
	bird.AnimState:SetFinalOffset(1)

	bird._mode = mode
	bird._start = start
	inst._local_bird = bird
	UpdateLocalBird(inst)

	bird:DoPeriodicTask(0, function()
		if inst:IsValid() and not inst._waterview_removed then
			UpdateLocalBird(inst)
		else
			bird:Remove()
		end
	end)
end

local function SetFlight(inst, mode)
	inst._flight_start:set(GetTime())
	inst._flight:set(mode)
	SyncFlight(inst)
end

local function HasDanger(inst)
	local x, y, z = inst.Transform:GetWorldPosition()
	local ents = TheSim:FindEntities(x, y, z, DANGER_RANGE, nil, DANGER_EXCLUDE, DANGER_TAGS)
	for _, ent in ipairs(ents) do
		if ent ~= inst and ent:IsValid() then
			local health = ent.components.health
			local dead = health ~= nil and health:IsDead()
			if not dead then
				if ent:HasTag("monster") or ent:HasTag("scarytoprey") then
					return true
				end
				-- 城镇中的营火和火坑属于正常照明
				if ent:HasTag("fire") and not ent:HasTag("campfire") then
					return true
				end
			end
		end
	end
	return false
end

local function EnterEmpty(inst, delay)
	CancelTimer(inst)
	inst._bird_state = "empty"
	inst._scared = false
	SetFlight(inst, FLIGHT_NONE)
	PlayEmpty(inst)
	inst._return_at = GetTime() + (delay or Rand(5, 10))
end

local function StartArrival(inst)
	CancelTimer(inst)
	inst._bird_state = "arriving"
	inst._scared = false
	PlayEmpty(inst)
	SetFlight(inst, FLIGHT_ARRIVE)
	inst.SoundEmitter:PlaySound("dontstarve/birds/flyin", nil, 0.5)

	SetTimer(inst, ARRIVE_TIME, function(inst)
		inst._bird_state = "landing"
		local len = Play(inst, "land")
		SetFlight(inst, FLIGHT_NONE)
		SetTimer(inst, len, function(inst)
			inst._leave_at = GetTime() + Rand(60, 120)
			EnterIdle(inst)
		end)
	end)
end

local function StartTakeoff(inst)
	CancelTimer(inst)
	inst._bird_state = "takeoff_pre"
	local len = Play(inst, "takeoff_pre")
	inst.SoundEmitter:PlaySound("dontstarve/birds/takeoff_robin", nil, 0.5)

	SetTimer(inst, len, function(inst)
		inst._bird_state = "leaving"
		Play(inst, "takeoff_pst", true)
		SetFlight(inst, FLIGHT_LEAVE)
		SetTimer(inst, LEAVE_TIME, function(inst)
			local delay = inst._scared and Rand(20, 30) or Rand(5, 10)
			EnterEmpty(inst, delay)
		end)
	end)
end

local function StartSleep(inst)
	CancelTimer(inst)
	inst._bird_state = "sleep_pre"
	local len = Play(inst, "sleep_pre")
	SetTimer(inst, len, function(inst)
		inst._bird_state = "sleeping"
		Play(inst, "sleep_loop", true)
		Evaluate(inst)
	end)
end

local function StartWake(inst)
	CancelTimer(inst)
	inst._bird_state = "sleep_pst"
	local len = Play(inst, "sleep_pst")
	SetTimer(inst, len, function(inst)
		if not IsNight() then
			inst._leave_at = GetTime() + Rand(60, 120)
		end
		EnterIdle(inst)
	end)
end

local function SchedulePeck(inst)
	SetTimer(inst, Rand(3, 6), function(inst)
		if inst._bird_state ~= "idle" then
			return
		end
		inst._bird_state = "peck"
		local count = math.random(1, 2)
		local len = Play(inst, "peck")
		if count == 2 then
			inst.AnimState:PushAnimation("peck", false)
			SyncSnow(inst)
		end
		SetTimer(inst, len * count, EnterIdle)
	end)
end

EnterIdle = function(inst)
	CancelTimer(inst)
	inst._bird_state = "idle"
	if not inst.AnimState:IsCurrentAnimation("idle") then
		Play(inst, "idle", true)
	end
	SchedulePeck(inst)
	Evaluate(inst)
end

Evaluate = function(inst)
	if not inst._waterview_ready or inst._waterview_removed then
		return
	end

	local state = inst._bird_state
	local now = GetTime()

	if state == "empty" then
		if now >= (inst._return_at or 0) and not IsNight() and not HasDanger(inst) then
			StartArrival(inst)
		end
		return
	end

	if state == "idle" or state == "peck" then
		if inst._scared then
			StartTakeoff(inst)
		elseif IsNight() then
			StartSleep(inst)
		elseif now >= (inst._leave_at or now) then
			StartTakeoff(inst)
		end
	elseif state == "sleeping" then
		if inst._scared or not IsNight() then
			StartWake(inst)
		end
	end
end

local function Scare(inst)
	if not inst._waterview_ready or inst._waterview_removed then
		return
	end
	local state = inst._bird_state
	if state == "empty" then
		inst._return_at = math.max(inst._return_at or 0, GetTime() + Rand(20, 30))
	elseif state ~= "leaving" then
		inst._scared = true
		Evaluate(inst)
	else
		inst._scared = true
	end
end

local function StableState(inst)
	local state = inst._bird_state
	if state == "empty" or state == "leaving" or state == "takeoff_pre" then
		return "empty"
	elseif state == "sleep_pre" or state == "sleeping" then
		return "sleeping"
	end
	return "idle"
end

local function Restore(inst, state)
	CancelTimer(inst)
	SetFlight(inst, FLIGHT_NONE)

	if state == "idle" or state == "sleeping" then
		inst._leave_at = GetTime() + Rand(60, 120)
		if IsNight() and not inst._scared then
			inst._bird_state = "sleeping"
			Play(inst, "sleep_loop", true)
		elseif state == "sleeping" and inst._scared then
			inst._bird_state = "sleeping"
			Play(inst, "sleep_loop", true)
			StartWake(inst)
		else
			inst._bird_state = "idle"
			Play(inst, "idle", true)
			EnterIdle(inst)
		end
	else
		inst._bird_state = "empty"
		PlayEmpty(inst)
		if inst._scared then
			inst._return_at = math.max(inst._return_at or 0, GetTime() + Rand(20, 30))
			inst._scared = false
		end
		inst._return_at = inst._return_at or (GetTime() + Rand(5, 10))
	end
end

local function OnSave(inst, data)
	if not inst._waterview_ready then
		if inst._pending_save ~= nil then
			for k, v in pairs(inst._pending_save) do
				data[k] = v
			end
		end
		return
	end

	data.bird_state = StableState(inst)
	data.scared = inst._scared or false
	if data.bird_state == "empty" then
		local remaining = math.max(0, (inst._return_at or GetTime()) - GetTime())
		if inst._scared then
			remaining = math.max(remaining, 20)
		end
		data.return_in = remaining
	end
end

local function OnLoad(inst, data)
	if data ~= nil then
		inst._pending_save = {
			bird_state = data.bird_state,
			scared = data.scared,
			return_in = data.return_in,
		}
	end
	SyncSnow(inst)
end

local function Initialize(inst)
	if inst._waterview_ready or inst._waterview_removed then
		return
	end
	inst._waterview_ready = true
	local data = inst._pending_save
	inst._pending_save = nil

	inst._return_at = GetTime() + Rand(5, 10)
	if data ~= nil then
		inst._scared = data.scared == true
		if type(data.return_in) == "number" then
			inst._return_at = GetTime() + math.max(0, data.return_in)
		end
		local state = data.bird_state
		if state == "empty" then
			-- 保留存档中的返回冷却
			inst._scared = false
		end
		Restore(inst, state)
	else
		Restore(inst, "empty")
	end
end

local function Check(inst)
	if not inst._waterview_ready then
		Initialize(inst)
	end
	if inst._waterview_removed or inst:IsAsleep() then
		return
	end

	if HasDanger(inst) then
		local state = inst._bird_state
		if state == "empty" then
			-- 危险存在期间不让新鸟飞来；危险解除后稍等片刻
			inst._danger_wait = true
		elseif not inst._scared then
			Scare(inst)
		end
	elseif inst._danger_wait then
		inst._danger_wait = false
		if inst._bird_state == "empty" then
			inst._return_at = math.max(inst._return_at or 0, GetTime() + Rand(5, 10))
		end
	end

	Evaluate(inst)
end

local function GetStatus(inst)
	local state = inst._bird_state
	if state == "sleeping" or state == "sleep_pre" then
		return "SLEEPING"
	elseif state == "idle" or state == "peck" or state == "landing" or state == "sleep_pst" then
		return "BIRD"
	end
	return "GENERIC"
end

local function OnHammer(inst)
	inst.SoundEmitter:PlaySound("dontstarve/common/place_structure_wood")
	-- 固定景观保留原样，敲击只会惊走翠鸟
	inst.components.workable:SetWorkLeft(3)
	Scare(inst)
end

local function OnRemove(inst)
	inst._waterview_removed = true
	CancelTimer(inst)
	if inst._check_task ~= nil then
		inst._check_task:Cancel()
		inst._check_task = nil
	end
	RemoveLocalBird(inst)
end

local function fn()
	local inst = CreateEntity()

	inst.entity:AddTransform()
	inst.entity:AddAnimState()
	inst.entity:AddSoundEmitter()
	inst.entity:AddNetwork()

	MakeObstaclePhysics(inst, 1.4 * SCALE)
	inst.Transform:SetScale(SCALE, SCALE, SCALE)
	inst.Transform:SetRotation(0)
	inst.Transform:SetNoFaced()

	inst.AnimState:SetBank("ty_waterview")
	inst.AnimState:SetBuild("ty_waterview")
	inst.AnimState:PlayAnimation("takeoff_pst", true)

	inst:AddTag("structure")
	inst:AddTag("DECOR")
	inst:AddTag("ty_waterview")

	SyncSnow(inst)
	inst:WatchWorldState("issnowcovered", SyncSnow)

	inst._flight = net_tinybyte(inst.GUID, "ty_waterview._flight", "ty_waterview_flightdirty")
	inst._flight_start = net_float(inst.GUID, "ty_waterview._flight_start", "ty_waterview_flightdirty")
	inst._flight:set(FLIGHT_NONE)
	inst._flight_start:set(0)

	inst:ListenForEvent("onremove", OnRemove)

	if not TheNet:IsDedicated() then
		inst:ListenForEvent("ty_waterview_flightdirty", SyncFlight)
		inst:DoTaskInTime(0, SyncFlight)
	end

	inst:ListenForEvent("entitysleep", function(inst)
		inst._visual_sleeping = true
		RemoveLocalBird(inst)
		if TheWorld.ismastersim and inst._waterview_ready then
			local state = StableState(inst)
			local previous = inst._bird_state
			if previous ~= "empty" then
				Restore(inst, state)
			end
		end
	end)

	inst:ListenForEvent("entitywake", function(inst)
		inst._visual_sleeping = false
		SyncSnow(inst)
		SyncFlight(inst)
		if TheWorld.ismastersim then
			Check(inst)
		end
	end)

	inst.entity:SetPristine()

	if not TheWorld.ismastersim then
		return inst
	end

	inst._bird_state = "empty"
	inst._scared = false

	inst:AddComponent("inspectable")
	inst.components.inspectable.getstatus = GetStatus

	inst:AddComponent("workable")
	inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
	inst.components.workable:SetWorkLeft(3)
	inst.components.workable:SetOnWorkCallback(OnHammer)

	inst.ScareBird = Scare
	inst.OnSave = OnSave
	inst.OnLoad = OnLoad

	inst:ListenForEvent("attacked", Scare)
	inst:WatchWorldState("isnight", function(inst)
		if inst._waterview_ready and not inst:IsAsleep() then
			Evaluate(inst)
		end
	end)

	inst:DoTaskInTime(0, Initialize)
	inst._check_task = inst:DoPeriodicTask(0.5, Check)

	return inst
end

return Prefab("ty_waterview", fn, assets)
