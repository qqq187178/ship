acXyjlVoApi = {
    name = "xyjl"
}

function acXyjlVoApi:getAcVo()
    return activityVoApi:getActivityVo("xyjl")
end

function acXyjlVoApi:getTimeStr()
    local str = ""
    local vo = self:getAcVo()
    if vo then
        str = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    end
    
    return str
end

function acXyjlVoApi:updata(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acXyjlVoApi:isToday()
    local isToday = false
    local vo = self:getAcVo()
    if vo and vo.t then
        isToday = G_isToday(vo.t)
    end
    return isToday
end

function acXyjlVoApi:canReward()
    local acVo = self:getAcVo()
    if isFree == true then
        return true
    end
    -- if(acVo.shopList and acVo.shop and acVo.zjsd_a1 and acVo.tk)then
    -- 	for k, v in pairs(acVo.taskList) do
    --         if(acVo.tk[k][1] >= v.num and acVo.tk[k][2] == 0)then
    --             return true
    --         end
    --     end

    --     local t = acXyjlVoApi:getCheckList()
    --     for k, v in pairs(acVo.shopList) do
    --         if(v.limit - acVo.shop[k] > 0 and acVo.zjsd_a1 >= v.num and t[k] == 1)then
    --             return true
    --         end
    --     end
    -- end
    return false
end

function acXyjlVoApi:isFree()
    if self:isToday() == true then
        return false
    else
        return true
    end
end

function acXyjlVoApi:afterRecharge(addMoney)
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

function acXyjlVoApi:isEnd()
    local vo = self:getAcVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

function acXyjlVoApi:isOver()
    local vo = self:getAcVo()
    if vo and base.serverTime < vo.et-25*3600 then
        return false
    end
    return true
end

function acXyjlVoApi:getCheckList()
    local acVo = self:getAcVo()
    local t = {}
    for i = 1, #acVo.shopList do
        t[i] = CCUserDefault:sharedUserDefault():getIntegerForKey("zjsd_"..playerVoApi:getUid() .. "_" .. acVo.st .. "_" .. acVo.acEt .. " " .. i)
    end
    -- print_r(t, "zjsd readData")
    return t
end

function acXyjlVoApi:setCheckList(t)
    -- print_r(t, "zjsd writeData")
    local acVo = self:getAcVo()
    for i = 1, #acVo.shopList do
        CCUserDefault:sharedUserDefault():setIntegerForKey("zjsd_"..playerVoApi:getUid() .. "_" .. acVo.st .. "_" .. acVo.acEt .. " " .. i, t[i])
        CCUserDefault:sharedUserDefault():flush()
    end
end

function acXyjlVoApi:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_xyjl_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end

