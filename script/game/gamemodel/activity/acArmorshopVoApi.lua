acArmorshopVoApi={
}

function acArmorshopVoApi:getAcVo()
	return activityVoApi:getActivityVo("armorshop")
end

function acArmorshopVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acArmorshopVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acArmorshopVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acArmorshopVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acArmorshopVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acArmorshopVoApi:canReward()
	return false
end

function acArmorshopVoApi:dispose()
end

