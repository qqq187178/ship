acMedalVoApi={
}

function acMedalVoApi:getAcVo()
	return activityVoApi:getActivityVo("medal")
end

function acMedalVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acMedalVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acMedalVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acMedalVoApi:canReward()
    local vo = self:getAcVo()
    if isFree==true then
    	return true
    end
	return false
end

function acMedalVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acMedalVoApi:afterRecharge(addMoney)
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

function acMedalVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acMedalVoApi:getNeedNum(idx,num)
	local acVo = self:getAcVo()
	local needItemNum1,needItemNum2 = 0,0
	local data = acVo.changeList[idx]
	local needItem = FormatItem(data.reward,nil,true)
	local hasBuy = 0
	if(idx==1)then
		hasBuy = acVo.num[self:getTodayIdx()][1]
		for i=1,num do
			needItemNum1 = needItemNum1 + math.min(data.upLimit * data.upCount[1] + needItem[1].num , math.floor((i-1+hasBuy)/data.upStep) * data.upCount[1] + needItem[1].num)
		end
	elseif(idx==2)then
		hasBuy = acVo.num[self:getTodayIdx()][2]
		for i=1,num do
			needItemNum1 = needItemNum1 + math.min(data.upLimit * data.upCount[1] + needItem[1].num , math.floor((i-1+hasBuy)/data.upStep) * data.upCount[1] + needItem[1].num)
			needItemNum2 = needItemNum2 + math.min(data.upLimit * data.upCount[2] + needItem[2].num , math.floor((i-1+hasBuy)/data.upStep) * data.upCount[2] + needItem[2].num)
		end
	end
	return {needItemNum1,needItemNum2}
end

function acMedalVoApi:getTodayIdx()
	local acVo = self:getAcVo()
	local todayIdx = math.floor((G_getWeeTs(base.serverTime)-G_getWeeTs(acVo.st))/86400)+1
	return todayIdx
end


function acMedalVoApi:daDian(type)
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