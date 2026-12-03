acQhpdVoApi={
	
}

function acQhpdVoApi:getAcVo()
	return activityVoApi:getActivityVo("qhpd")
end

function acQhpdVoApi:getDay()
	local vo = self:getAcVo()
	local curDay=math.ceil((base.serverTime-vo.st)/24/3600)

	return math.min(curDay, #vo.acCfg.dailyReward)
end

function acQhpdVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acQhpdVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acQhpdVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acQhpdVoApi:getBtnPrice(idx)
	local moneyNum=G_getMoney_ac(idx)
	local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    return mType.." "..moneyNum
end

function acQhpdVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acQhpdVoApi:canReward()
	return false
end

function acQhpdVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


