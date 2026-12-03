acBind_TotalRechargeVo=activityVo:new()

function acBind_TotalRechargeVo:updateSpecialData(data)
	if data.cfg then
		self.cfg = data.cfg
	end
	if data.rs then
		self.rs = data.rs
	end
end
