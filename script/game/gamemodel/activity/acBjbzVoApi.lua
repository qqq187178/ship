acBjbzVoApi = {
    name = "sdrl"
}

function acBjbzVoApi:getAcVo()
    return activityVoApi:getActivityVo("bjbz")
end

function acBjbzVoApi:getTimeStr()
    local str = ""
    local vo = self:getAcVo()
    if vo then
        str = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    end
    
    return str
end

function acBjbzVoApi:updata(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acBjbzVoApi:isToday()
    local isToday = false
    local vo = self:getAcVo()
    if vo and vo.t then
        isToday = G_isToday(vo.t)
    end
    return isToday
end

function acBjbzVoApi:canReward()
    local acVo = self:getAcVo()
    -- local dayIdx = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st)) / 86400) + 1
    -- if(acVo.signin and acVo.signin[dayIdx] and acVo.taskList and acVo.tasks)then
    --     if(acVo.signin[dayIdx] ~= nil and acVo.signin[dayIdx] == 0)then -- 可签到
    --         return true
    --     end
    --     for k, v in pairs(acVo.taskList) do -- 修改这里同时要修改acBjbzTab1的(cfg.type == 3)逻辑
    --         if(v.type == 3)then
    --             local cfg = v
    --             local user = acVo.tasks[k]
    --             local curGems, curNeed = 0, 0
    --             local canGetTimes = 0
    --             if(user[2] < 1)then
    --                 curGems = user[1]
    --                 curNeed = cfg.gems
    --                 if(curGems >= curNeed) then
    --                     canGetTimes = math.min(cfg.max - user[2], 1 + math.floor((curGems - curNeed) / cfg.step))
    --                 end
    --             else
    --                 curGems = user[1] - cfg.gems - (user[2] - 1) * cfg.step
    --                 curNeed = cfg.step--cfg.gems + user[2] * cfg.step
    --                 canGetTimes = math.min(cfg.max - user[2], math.floor(curGems / cfg.step))
    --             end
                
    --             if(canGetTimes > 0 and user[2] < cfg.max)then
    --                 return true
    --             end
    --         end
    --     end
    -- end
    
    return false
end

function acBjbzVoApi:isFree()
    if self:isToday() == true then
        return false
    else
        return true
    end
end

function acBjbzVoApi:afterRecharge(addMoney)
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

function acBjbzVoApi:isEnd()
    local vo = self:getAcVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

function acBjbzVoApi:getCheckList()
    local acVo = self:getAcVo()
    local t = {}
    for i = 1, #acVo.shopList do
        t[i] = CCUserDefault:sharedUserDefault():getIntegerForKey("zjsd_"..playerVoApi:getUid() .. "_" .. acVo.st .. "_" .. acVo.acEt .. " " .. i)
    end
    -- print_r(t, "zjsd readData")
    return t
end

function acBjbzVoApi:setCheckList(t)
    -- print_r(t, "zjsd writeData")
    local acVo = self:getAcVo()
    for i = 1, #acVo.shopList do
        CCUserDefault:sharedUserDefault():setIntegerForKey("zjsd_"..playerVoApi:getUid() .. "_" .. acVo.st .. "_" .. acVo.acEt .. " " .. i, t[i])
        CCUserDefault:sharedUserDefault():flush()
    end
end

function acBjbzVoApi:isOver()
    local vo=self:getAcVo()
    if vo and base.serverTime<vo.et-24*3600 then
        return false
    end
    return true
end

function acBjbzVoApi:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_bjbz_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end

