acFjjnbhjhVoApi = {
    name = "fjjnbhjh",
}

function acFjjnbhjhVoApi:getAcVo()
    return activityVoApi:getActivityVo("fjjnbhjh")
end

function acFjjnbhjhVoApi:getTimeStr()
    local str = ""
    local vo = self:getAcVo()
    if vo then
        str = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    end
    
    return str
end

function acFjjnbhjhVoApi:getFenJieList(color)
    local tb = G_clone(planeVoApi:getSkillList())
    local allTb = {}
    for k, v in pairs(tb) do
        local scfg, gcfg = planeVoApi:getSkillCfgById(v.sid)
        if(v and (color == gcfg.color))then
            table.insert(allTb, v)
        end
    end

    -- local allTb = G_clone(superEquipVoApi.equipList[color])
    -- local noTb = G_clone(superEquipVoApi.battleEquipList)
    -- if noTb then
    --     for k, v in pairs(noTb) do
    --         for k2, v2 in pairs(allTb) do
    --             if k == v2.id then
    --                 if v2.num > 1 then
    --                     v2.num = v2.num - v
    --                 else
    --                     table.remove(allTb, k2)
    --                 end
    --                 do break end
    --             end
    --         end
    --     end
    -- end
    return allTb
end

function acFjjnbhjhVoApi:updata(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acFjjnbhjhVoApi:isFree()
    local vo = self:getAcVo()
    if self:isToday() == true and vo.v==1 then
        return false
    else
        return true
    end
end

function acFjjnbhjhVoApi:isToday()
    local isToday = false
    local vo = self:getAcVo()
    if vo and vo.t then
        isToday = G_isToday(vo.t)
    end
    return isToday
end

function acFjjnbhjhVoApi:getScoure(idTb)
    local vo = self:getAcVo()
    local cfg = vo.epScoureTb
    local sNum = 0
    for k, v in pairs(idTb) do
        for k2, v2 in pairs(cfg) do
            for k3, v3 in pairs(v2) do
                if v == k3 then
                    sNum = sNum + v3
                end
            end
        end
    end
    return sNum
end

function acFjjnbhjhVoApi:canReward()
    local isfree = true
    if self:isToday() == true then
        isfree = false
    end
    return isfree
end

function acFjjnbhjhVoApi:isEnd()
    local vo = self:getAcVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

