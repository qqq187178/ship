acCztgVoApi = {
    name = "cztg"
}

function acCztgVoApi:getAcVo()
    return activityVoApi:getActivityVo("cztg")
end

function acCztgVoApi:getTimeStr()
    local str = ""
    local vo = self:getAcVo()
    if vo then
        str = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    end
    
    return str
end

function acCztgVoApi:updata(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acCztgVoApi:isToday()
    local isToday = false
    local vo = self:getAcVo()
    if vo and vo.t then
        isToday = G_isToday(vo.t)
    end
    return isToday
end

function acCztgVoApi:canReward()
    local acVo = self:getAcVo()
    if isFree == true then
        return true
    end
    if(acVo.stask and acVo.atask)then
        for k, v in pairs(acVo.stask) do
            if(v[1] ~= 0)then
                for kk, vv in pairs(v) do
                    if(vv == 1)then
                        return true
                    end
                end
            end
        end
        
        for k, v in pairs(acVo.atask) do
            if(v[1] ~= 0)then
                for kk, vv in pairs(v) do
                    if(vv == 1)then
                        return true
                    end
                end
            end
        end
    end
    return false
end

function acCztgVoApi:isFree()
    if self:isToday() == true then
        return false
    else
        return true
    end
end

function acCztgVoApi:afterRecharge(addMoney)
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

function acCztgVoApi:isEnd()
    local vo = self:getAcVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

function acCztgVoApi:getCheckList()
    local acVo = self:getAcVo()
    local t = {}
    for i = 1, #acVo.shopList do
        t[i] = CCUserDefault:sharedUserDefault():getIntegerForKey("zjsd_"..playerVoApi:getUid() .. "_" .. acVo.st .. "_" .. acVo.acEt .. " " .. i)
    end
    -- print_r(t, "zjsd readData")
    return t
end

function acCztgVoApi:setCheckList(t)
    -- print_r(t, "zjsd writeData")
    local acVo = self:getAcVo()
    for i = 1, #acVo.shopList do
        CCUserDefault:sharedUserDefault():setIntegerForKey("zjsd_"..playerVoApi:getUid() .. "_" .. acVo.st .. "_" .. acVo.acEt .. " " .. i, t[i])
        CCUserDefault:sharedUserDefault():flush()
    end
end

function acCztgVoApi:daDian(day, page, id, tid)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_cztg_"..day.."_"..page.."_"..id.."_"..tid
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end

