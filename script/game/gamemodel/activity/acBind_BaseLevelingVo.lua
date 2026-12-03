acBind_BaseLevelingVo=activityVo:new()

function acBind_BaseLevelingVo:updateSpecialData(data)
	if(data.reward and self.cfg==nil)then
		self.cfg=data.reward
	end
end