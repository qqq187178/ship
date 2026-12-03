acOrgiasticdayVoApi={
}

function acOrgiasticdayVoApi:getAcVo()
	return activityVoApi:getActivityVo("orgiasticday")
end

function acOrgiasticdayVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acOrgiasticdayVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acOrgiasticdayVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acOrgiasticdayVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acOrgiasticdayVoApi:canReward()
	return false
end

function acOrgiasticdayVoApi:getCountdown( ) --拿到倒计时
	local zeroTime=G_getWeeTs(base.serverTime)
	local hour=math.floor((base.serverTime - zeroTime)/3600)
	local curMin=math.floor(((base.serverTime - zeroTime)%3600)/60)
	local curSec=(base.serverTime - zeroTime)%60
	curMin = 60-curMin-1
	curSec =60-curSec-1
	if curMin <0 then
		curMin =0
	end
	if curSec <0 then
		curmSec =0
	end
	return hour,curMin,curSec
end

--当前状态 1未开始 2售卖中 3已关闭
function acOrgiasticdayVoApi:getSellState()
	local vo=self:getAcVo()
	local stT=vo.timeShow[1]
	local etT=vo.timeShow[2]
	local curT=self:getCountdown()
	if curT<stT then
		return 1
	elseif curT>=etT then
		return 3
	else 
		return 2
	end
end

function acOrgiasticdayVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acOrgiasticdayVoApi:dispose()
end

