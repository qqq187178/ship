acGqlhVoApi={
name = "gqlh"
}

function acGqlhVoApi:getAcVo()
	return activityVoApi:getActivityVo("gqlh")
end

function acGqlhVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acGqlhVoApi:getAppear()
	local vo=self:getAcVo()
	if vo and vo.appear then
		return vo.appear
	end
	return 1
end

function acGqlhVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acGqlhVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acGqlhVoApi:canReward()
    local vo = self:getAcVo()
    if isFree==true then
    	return true
    end
	return false
end

function acGqlhVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acGqlhVoApi:afterRecharge(addMoney)
	local addMoney = tonumber(addMoney) or 0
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

function acGqlhVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acGqlhVoApi:getProgressValue()
	local acVo=self:getAcVo()
	
	if(acVo.goldballs<acVo.reward[1].goldNum)then
		return (acVo.goldballs/acVo.reward[1].goldNum)*0.18*100
	elseif(acVo.goldballs<acVo.reward[2].goldNum)then
		return (0.18+((acVo.goldballs-acVo.reward[1].goldNum)/(acVo.reward[2].goldNum-acVo.reward[1].goldNum))*0.2)*100
	elseif(acVo.goldballs<acVo.reward[3].goldNum)then
		return (0.38+((acVo.goldballs-acVo.reward[2].goldNum)/(acVo.reward[3].goldNum-acVo.reward[2].goldNum))*0.2)*100
	elseif(acVo.goldballs<acVo.reward[4].goldNum)then
		return (0.58+((acVo.goldballs-acVo.reward[3].goldNum)/(acVo.reward[4].goldNum-acVo.reward[3].goldNum))*0.2)*100
	elseif(acVo.goldballs<acVo.reward[5].goldNum)then
		return (0.78+((acVo.goldballs-acVo.reward[4].goldNum)/(acVo.reward[5].goldNum-acVo.reward[4].goldNum))*0.2)*100
	else
		return 100
	end
end
