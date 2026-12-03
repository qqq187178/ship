acFeedbackVoApi={
name = "feedback"
}

function acFeedbackVoApi:getAcVo()
	return activityVoApi:getActivityVo("feedback")
end

function acFeedbackVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acFeedbackVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFeedbackVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acFeedbackVoApi:canReward()
    local vo = self:getAcVo()
    if isFree==true then
    	return true
    end
	return false
end

function acFeedbackVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acFeedbackVoApi:afterRecharge(addMoney)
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

function acFeedbackVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acFeedbackVoApi:getVipPlusDesc()
	local vo=self:getAcVo()
	local vipLv = playerVoApi:getVipLevel()

	local plusIdx = 0
	for k,v in pairs(vo.vip) do
		if(vipLv<v)then
			plusIdx = k
			break
		end
	end

	if(plusIdx==0)then
		return 0,0
	else
		return vo.plus[plusIdx],vo.vip[plusIdx]
	end
end

function acFeedbackVoApi:getVipPlus()
	local vo=self:getAcVo()
	local vipLv = playerVoApi:getVipLevel()

	local plusIdx = 0
	for k,v in pairs(vo.vip) do
		if(vipLv>=v)then
			plusIdx = k
		end
	end

	if(plusIdx==0)then
		return 0,0
	else
		return vo.plus[plusIdx],vo.vip[plusIdx]
	end
end
