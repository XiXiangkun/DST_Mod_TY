local TYENV = env
GLOBAL.setfenv(1, GLOBAL)

-- 默认位置；玩家右键拖动后会记住新位置
local HUD_POS = Vector3(100, -70, 0)

TYENV.AddClassPostConstruct("widgets/controls", function(self)
	if self.owner == nil or self.topleft_root == nil then
		return
	end
	if TheNet:IsDedicated() then
		return
	end

	local TyProsperityBadge = require("widgets/ty_prosperitybadge")
	self.ty_prosperitybadge = self.topleft_root:AddChild(TyProsperityBadge(self.owner))
	self.ty_prosperitybadge:SetPosition(HUD_POS:Get())
end)
