require "behaviours/faceentity"

local START_FACE_DIST = 8
local KEEP_FACE_DIST = 10

local function GetFaceTargetFn(inst)
	local x, y, z = inst.Transform:GetWorldPosition()
	return FindClosestPlayerInRange(x, y, z, START_FACE_DIST, true)
end

local function KeepFaceTargetFn(inst, target)
	return target ~= nil
		and target:IsValid()
		and not target:HasTag("notarget")
		and inst:IsNear(target, KEEP_FACE_DIST)
end

local QuestFarmerBrain = Class(Brain, function(self, inst)
	Brain._ctor(self, inst)
end)

function QuestFarmerBrain:OnStart()
	-- 站桩：只面向玩家，不游荡
	local root = PriorityNode({
		FaceEntity(self.inst, GetFaceTargetFn, KeepFaceTargetFn),
	}, .5)

	self.bt = BT(self.inst, root)
end

return QuestFarmerBrain
