acJhxgVoApi={
}

function acJhxgVoApi:getAcVo()
	return activityVoApi:getActivityVo("jhxg")
end

function acJhxgVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acJhxgVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJhxgVoApi:isOver()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJhxgVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJhxgVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acJhxgVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acJhxgVoApi:canReward()
	local vo=self:getAcVo()
	local canReward = false

	if vo and vo.energyBack and vo.en then
		local maxCostNum=tonumber(vo.energyBack[1])
		local curCostNum=tonumber(vo.en[1])-tonumber(vo.en[2]*maxCostNum)
		if curCostNum>=maxCostNum then
			do return true end
		end
	end

	if vo and vo.rechargeNum and vo.ch then
		local maxPayNum=tonumber(vo.rechargeNum[1])
		local curPayNum=tonumber(vo.ch[1])-tonumber(vo.ch[2]*maxPayNum)
		if curPayNum>=maxPayNum then
			do return true end
		end
	end

	return false
end

function acJhxgVoApi:dispose()
end

