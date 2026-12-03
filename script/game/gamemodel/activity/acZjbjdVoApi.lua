acZjbjdVoApi = {
    name = "zjbjd"
}

function acZjbjdVoApi:getAcVo()
    return activityVoApi:getActivityVo("zjbjd")
end

function acZjbjdVoApi:getTimeStr()
    local str = ""
    local vo = self:getAcVo()
    if vo then
        str = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    end
    
    return str
end

function acZjbjdVoApi:updata(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acZjbjdVoApi:isToday()
    local isToday = false
    local vo = self:getAcVo()
    if vo and vo.t then
        isToday = G_isToday(vo.t)
    end
    return isToday
end

function acZjbjdVoApi:canReward()
    local acVo = self:getAcVo()
    if isFree == true then
        return true
    end
    if(acVo.task and acVo.exlog)then
        for i = 1, #acVo.tk do
            if(acVo.tk[i][1] >= acVo.task[i].needNum and acVo.tk[i][2] == 0)then -- 可领取且未领取
                return true
            end
        end
        for i = 1, #acVo.exlog do
            if(acVo.exlog[i] == 0 and acVo.cn >= acVo.gift[i].needPz)then
                return true
            end
        end
    end
    return false
end

function acZjbjdVoApi:isFree()
    if self:isToday() == true then
        return false
    else
        return true
    end
end

function acZjbjdVoApi:afterRecharge(addMoney)
    addMoney = tonumber(addMoney) or 0
    if addMoney > 0 then
        local acVo = self:getAcVo()
        if acVo ~= nil and activityVoApi:isStart(acVo) == true then
            acVo.payTotalNum = acVo.payTotalNum + addMoney
            activityVoApi:updateShowState(acVo)
            acVo:resetData()
            acVo.stateChanged = true -- 强制更新数据
        end
    end
    local acVo = self:getAcVo()
end

function acZjbjdVoApi:isEnd()
    local vo = self:getAcVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

function acZjbjdVoApi:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_zjbjd_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end

