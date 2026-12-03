acWCXVo=activityVo:new()

function acWCXVo:updateSpecialData(data)
	if data.rewardTb then
		self.rewardTb = data.rewardTb
	end
	if data.days then
		self.days=data.days
	end
	if data.curday then
		self.curday=data.curday
	end

	if data.fbreward then
		self.fbreward = data.fbreward
	end
end