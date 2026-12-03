acTotalRechargeVo=activityVo:new()

function acTotalRechargeVo:updateSpecialData(data)
	if data.cfg then
		self.cfg = data.cfg
	end
end
