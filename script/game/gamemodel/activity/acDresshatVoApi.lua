acDresshatVoApi={
}

function acDresshatVoApi:getAcVo()
	return activityVoApi:getActivityVo("dresshat")
end

function acDresshatVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acDresshatVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acDresshatVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acDresshatVoApi:canReward()
    local vo = self:getAcVo()
	return false
end

function acDresshatVoApi:afterRecharge(addMoney)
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

function acDresshatVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


function acDresshatVoApi:daDian(type,num)
    local events={}
    local oneKey=nil
    if type==1 then
        oneKey="ac_shengpatelike_1"
        events={ac_shengpatelike_1={type=2,value=num}}--绿色涂料
    elseif type==2 then
        oneKey="ac_shengpatelike_2"
        events={ac_shengpatelike_2={type=2,value=num}}--棕色涂料
    elseif type==3 then
        oneKey="ac_shengpatelike_3"
        events={ac_shengpatelike_3={type=2,value=num}}--黄色涂料
    elseif type==4 then
        oneKey="ac_shengpatelike_4"
        events={ac_shengpatelike_4={type=2,value=num}}--领取充值礼包
    else
        do return end
    end
    G_dadian(events)
end

