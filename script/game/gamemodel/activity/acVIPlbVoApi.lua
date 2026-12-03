acVIPlbVoApi={
}

function acVIPlbVoApi:getAcVo()
	return activityVoApi:getActivityVo("VIPlb")
end

function acVIPlbVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acVIPlbVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acVIPlbVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acVIPlbVoApi:canReward()
    local vo = self:getAcVo()
    if isFree==true then
    	return true
    end
	return false
end

function acVIPlbVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acVIPlbVoApi:afterRecharge(addMoney)
	addMoney = tonumber(addMoney) or 0
	if addMoney > 0 then
        local acVo = self:getAcVo()
	    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
		    acVo.payTotalNum=acVo.payTotalNum+addMoney
			activityVoApi:updateShowState(acVo)
			acVo:resetData()
			acVo.stateChanged = true -- 强制更新数据
		end
	end
	local acVo = self:getAcVo()
end

function acVIPlbVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end