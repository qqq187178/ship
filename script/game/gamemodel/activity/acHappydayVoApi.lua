acHappydayVoApi={
name = "happyday"
}

function acHappydayVoApi:getAcVo()
	return activityVoApi:getActivityVo("happyday")
end

function acHappydayVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acHappydayVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHappydayVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acHappydayVoApi:getVersion(  )
    local vo = self:getAcVo()
    if vo and vo.version then
        return vo.version
    end
    return 1
end
function acHappydayVoApi:canReward()
    local vo = self:getAcVo()
    if isFree==true then
    	return true
    end
	return false
end

function acHappydayVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHappydayVoApi:afterRecharge(addMoney)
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

function acHappydayVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHappydayVoApi:daDian(type)
    local events={}
    local oneKey=nil
    if type==1 then
        oneKey="ac_chunjiezhuanpan_1"
        events={ac_chunjiezhuanpan_1={type=1,value=1}}--单次抽奖的次数。
    elseif type==2 then
        oneKey="ac_chunjiezhuanpan_2"
        events={ac_chunjiezhuanpan_2={type=1,value=1}}--多次抽奖的次数。
    elseif type==3 then
        oneKey="ac_chunjiezhuanpan_3"
        events={ac_chunjiezhuanpan_3={type=1,value=1}}--兑换奖励1的次数。
    elseif type==4 then
        oneKey="ac_chunjiezhuanpan_4"
        events={ac_chunjiezhuanpan_4={type=1,value=1}}--兑换奖励2的次数。  
    elseif type==5 then
        oneKey="ac_chunjiezhuanpan_5"
        events={ac_chunjiezhuanpan_5={type=1,value=1}}--兑换奖励3的次数。 
    elseif type==6 then
        oneKey="ac_chunjiezhuanpan_6"
        events={ac_chunjiezhuanpan_6={type=1,value=1}}--兑换奖励4的次数。
    elseif type==7 then
        oneKey="ac_chunjiezhuanpan_7"
        events={ac_chunjiezhuanpan_7={type=1,value=1}}--兑换奖励5的次数。
    elseif type==8 then
        oneKey="ac_chunjiezhuanpan_8"
        events={ac_chunjiezhuanpan_8={type=1,value=1}}--兑换奖励6的次数。
    else
        do return end
    end
    G_dadian(events)
end