acLxxfVoApi={
}

function acLxxfVoApi:getAcVo()
	return activityVoApi:getActivityVo("lxxf")
end

function acLxxfVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acLxxfVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acLxxfVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acLxxfVoApi:canReward()
    local vo = self:getAcVo()
    if isFree==true then
    	return true
    end
	return false
end

function acLxxfVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acLxxfVoApi:afterRecharge(addMoney)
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

function acLxxfVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acLxxfVoApi:daDian(type,num)
    local events={}
    local oneKey=nil
    if type==1 then
        oneKey="ac_lianxuxiaofei_1"
        events={ac_lianxuxiaofei_1={type=1,value=1}}--获得大奖的次数。
    elseif type==2 then
        oneKey="ac_lianxuxiaofei_2"
        events={ac_lianxuxiaofei_2={type=2,value=num}}--补签的天数。
    elseif type==3 then
        oneKey="ac_lianxuxiaofei_3"
        events={ac_lianxuxiaofei_3={type=1,value=1}}--单日补签的次数。
    elseif type==4 then
        oneKey="ac_lianxuxiaofei_4"
        events={ac_lianxuxiaofei_4={type=1,value=1}}--全部补签的次数。  
    else
        do return end
    end
    G_dadian(events)
end