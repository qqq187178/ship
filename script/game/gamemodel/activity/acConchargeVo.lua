acConchargeVo=activityVo:new()
function acConchargeVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acConchargeVo:updateSpecialData(data)
	if data~=nil then
		if data.rewardTb then
			self.rewardTb1 = data.rewardTb.gift
			self.rewardTb2 = data.rewardTb.altgift
		end
		if data.charge then
			--0不可领取 1表示可领取 2表示已领取
			self.charge=data.charge
		end
		if data.gem then
			self.gem=data.gem
		end
		if data.rlog then
			self.rlog=data.rlog
		end
	end
end
