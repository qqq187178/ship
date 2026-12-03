acGejptVoApi = {
    name = "gejpt",
}

function acGejptVoApi:getAcVo()
    return activityVoApi:getActivityVo("gejpt")
end

function acGejptVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acGejptVoApi:isToday()
    local isToday = false
    local vo = self:getAcVo()
    if vo and vo.t then
        isToday = G_isToday(vo.t)
    end
    return isToday
end

function acGejptVoApi:isFree()
    if self:isToday() == true then
        return false
    else
        return true
    end
end

function acGejptVoApi:canReward()
    local acVo = self:getAcVo()
    if(acVo.tk1 and acVo.tk2 and acVo.sign and acVo.sn and acVo.snt)then
        for k, v in pairs(acVo.tk1) do
            if(v[2] > 0)then -- 可领取且未领取
                return true
            end
        end
        for k, v in pairs(acVo.tk2) do
            if(v[2] > 0)then -- 可领取且未领取
                return true
            end
        end
        for k, v in pairs(acVo.sign) do
            if(k == acVo.sn + 1 and G_isToday(acVo.snt) == false)then
                return true
            end
        end
    end
    return false
end

function acGejptVoApi:isEnd()
    local vo = self:getAcVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

function acGejptVoApi:isOver()
    local vo = self:getAcVo()
    if vo and base.serverTime < vo.et - 24 * 3600 then
        return false
    end
    return true
end

function acGejptVoApi:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_gejpt_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end

