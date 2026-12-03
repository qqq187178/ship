acArmorStrengVoApi={}

function acArmorStrengVoApi:getAcVo()
	return activityVoApi:getActivityVo("armorStreng")
end

function acArmorStrengVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acArmorStrengVoApi:getNum(idx)

end

function acArmorStrengVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.lastTime then
		isToday=G_isToday(vo.lastTime)
	end
	return isToday
end

function acArmorStrengVoApi:canReward()
	return false
end

function acArmorStrengVoApi:getAddNum(data)
	local vo=self:getAcVo()
	if vo.addNum then
		return vo.addNum
	end
	return 0
end

function acArmorStrengVoApi:getAddExp(data)
	local vo=self:getAcVo()
	if vo.addExp then
		return vo.addExp
	end
	return 0
end

