acXsczVo=activityVo:new()

function acXsczVo:updateSpecialData(data)
	if data.charge then
		self.charge = data.charge
	end
	if data.ex then
		self.ex = data.ex
	end
	if data.rewardTb then
		self.gift=data.rewardTb.gift
	end
end