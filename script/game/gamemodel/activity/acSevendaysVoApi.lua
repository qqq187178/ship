acSevendaysVoApi={
}

function acSevendaysVoApi:getAcVo()
	return activityVoApi:getActivityVo("sevendays")
end

function acSevendaysVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acSevendaysVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acSevendaysVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acSevendaysVoApi:canReward()
    local vo = self:getAcVo()
    if isFree==true then
    	return true
    end
	return false
end

function acSevendaysVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acSevendaysVoApi:afterRecharge(addMoney)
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

function acSevendaysVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acSevendaysVoApi:getTip()
	require "luascript/script/config/gameconfig/sevendaysCfg"
    local acVo=self:getAcVo()
    local data = sevendaysCfg[acVo.cfg].taskList

    if(acVo.cur==nil)then
    	return false
    end

    local dayUnlock = ((G_getWeeTs(base.serverTime)-G_getWeeTs(acVo.st))/86400)+1
    for k,v in pairs(data) do
    	if(k>dayUnlock)then
    		return false
    	end

        for kk,vv in pairs(v) do
            for kkk,vvv in pairs(vv) do
                local curNum = 0
                if(acVo.cur[vvv.type])then
                    curNum = acVo.cur[vvv.type]
                end
                if(curNum>=vvv.price[#vvv.price] and acVo.task["day"..k][vvv.index]==0)then
                    return true
                end
            end
        end
    end

    return false
end