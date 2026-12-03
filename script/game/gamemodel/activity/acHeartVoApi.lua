acHeartVoApi={
}

function acHeartVoApi:getAcVo()
	return activityVoApi:getActivityVo("heart")
end

function acHeartVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acHeartVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHeartVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acHeartVoApi:canReward()
    local vo = self:getAcVo()
    if isFree==true then
    	return true
    end
	return false
end

function acHeartVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHeartVoApi:afterRecharge(addMoney)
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

function acHeartVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


function acHeartVoApi:daDian(type)
    local events={}
    local oneKey=nil
    if type==1 then
        oneKey="ac_jiangxinbuxin_1"
        events={ac_jiangxinbuxin_1={type=1,value=1}}--单抽抽奖的次数。
    elseif type==2 then
        oneKey="ac_jiangxinbuxin_2"
        events={ac_jiangxinbuxin_2={type=1,value=1}}--5连抽抽奖的次数。
    elseif type==3 then
        oneKey="ac_jiangxinbuxin_3"
        events={ac_jiangxinbuxin_3={type=1,value=1}}--领取集齐奖励的次数。
    else
        do return end
    end
    G_dadian(events)
end