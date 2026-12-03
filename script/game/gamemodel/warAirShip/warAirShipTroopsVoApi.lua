-- 战争飞艇
warAirShipTroopsVoApi={
    troopsTb={},
    tmpId={},
}

function warAirShipTroopsVoApi:clear()
    self.troopsTb = {}
    self.tmpId = {}
end

function warAirShipTroopsVoApi:getBestAirShipId(battleType)
    -- if self:getFightNum()>3 then
    --     return nil
    -- end

    -- local allShipTb,homeShipTb=self:getAllShip_sort()
    -- if homeShipTb and homeShipTb[1] then
    --     return homeShipTb[1].sInfo.sid
    -- end

    local allShipTb=self:getCanFightAirShipIdTb(battleType)
    if allShipTb and allShipTb[1] then
        return allShipTb[1].sInfo.sid
    end
    return nil
end

-- 可以派出去的飞艇列表
function warAirShipTroopsVoApi:getCanFightAirShipIdTb(battleType)
    if warAirShipVoApi:checkSysOpen(false) == false then
        return nil
    end
    local allFightAirShipTb = self:getAllFightAirShip() -- 所有已经解锁的非内政飞艇
    if SizeOfTable(allFightAirShipTb) <= 0 then
        do return nil end
    end

    local canFightTb = {}
    for k, v in pairs(allFightAirShipTb) do
        if v and self:checkCanFight(battleType, v) == true then
            table.insert(canFightTb, v)
        end
    end

    local function sortFun(a,b)
        if a.cInfo.qdNum>b.cInfo.qdNum then
            return true
        end
    end
    table.sort(canFightTb, sortFun)

    return canFightTb
end

-- 判断某个飞艇在某场战斗中是否可以使用
function warAirShipTroopsVoApi:checkCanFight(bType, data, airShipId)
    if (data == nil or data.sInfo == nil) and airShipId == nil then
        do return false end
    else
        local asId
        if data and data.sInfo and data.sInfo.sid then
            asId = data.sInfo.sid
        elseif airShipId ~= nil then
            asId = airShipId
        end
        -- 判断是不是已经派出去了（派出去的话就不能再设置了）
        local isOut = self:isOut(asId)
        if isOut == true then
            do return false end
        end

        -- 各种大战中已经上阵的飞艇的数据（多只部队的战斗，同一架飞艇不可重复使用的那种）
        local usedAirShipTb = self:getCanNotUse(bType)
        if usedAirShipTb and type(usedAirShipTb)=="table" then
            for k,v in pairs(usedAirShipTb) do
                if v==asId then
                    do return false end
                end
            end
        end
    end

    return true
end

-- 获得当前已经解锁的非内政飞艇的数据
function warAirShipTroopsVoApi:getAllFightAirShip()
    local tb = {}
    local shipInfoTb=warAirShipVoApi:getAllShipInfo()
    if shipInfoTb then
        for k, v in pairs(shipInfoTb) do
            local shipCfg = warAirShipVoApi:getAirShipCfg(k)
            if shipCfg.airShipType>1 then
                local cInfo=warAirShipStrengApi:getInfoById(v.sid)
                local canFight = self:isOut(v.sid) == false and 1 or 0
                table.insert(tb, {sInfo=v, cInfo=cInfo, canFight=canFight})
            end
        end
    end
    local function sortFun(a,b)
        if a.canFight ~= b.canFight then
            return a.canFight > b.canFight
        else
            if a.cInfo.qdNum>b.cInfo.qdNum then
                return true
            end
        end
    end
    table.sort(tb, sortFun)
    return tb
end

-- 获取不可重复使用的飞艇
function warAirShipTroopsVoApi:getCanNotUse(battleType)
    local canNotUseTb = {} --不可用的飞艇
    local function getNotTb(typeTb)
        local isIn=false
        for k,v in pairs(typeTb) do
            if battleType==v then
                isIn=true
            end
        end
        if isIn==true then
            for k,v in pairs(typeTb) do
                if v~=battleType then
                    local usedAirShipId = warAirShipTroopsVoApi:getAirShipId(v)
                    if usedAirShipId then
                        table.insert(canNotUseTb, usedAirShipId)
                    end
                end
            end
        end
    end
    
    if battleType >= 7 and battleType <= 9 then
        getNotTb({7,8,9})
    end

    if battleType >= 13 and battleType <= 15 then
        getNotTb({13,14,15})
    end

    if battleType >= 24 and battleType <= 26 then
        getNotTb({24,25,26})
    end

    if battleType >= G_troopType_platWarTroop1 and battleType <= G_troopType_platWarTroop3 then
        getNotTb({G_troopType_platWarTroop1,G_troopType_platWarTroop2,G_troopType_platWarTroop3})
    end
    
    if battleType >= G_troopType_defenceEnemy_troop1 and battleType <= G_troopType_defenceEnemy_troop4 then
        getNotTb({G_troopType_defenceEnemy_troop1,G_troopType_defenceEnemy_troop2,G_troopType_defenceEnemy_troop3,G_troopType_defenceEnemy_troop4})
    end

    if battleType >= G_FIGHT_TYPE_rewourceWar1 and battleType <= G_FIGHT_TYPE_rewourceWar3 then
        getNotTb({G_FIGHT_TYPE_rewourceWar1,G_FIGHT_TYPE_rewourceWar2,G_FIGHT_TYPE_rewourceWar3})
    end

    if battleType >= G_FIGHT_TYPE_crossDrill1 and battleType <= G_FIGHT_TYPE_crossDrill3 then
        getNotTb({G_FIGHT_TYPE_crossDrill1,G_FIGHT_TYPE_crossDrill2,G_FIGHT_TYPE_crossDrill3})
    end

    if battleType >= G_FIGHT_TYPE_tradeWar_pTrade1 and battleType <= G_FIGHT_TYPE_tradeWar_pTrade5 then
        getNotTb({G_FIGHT_TYPE_tradeWar_pTrade1,G_FIGHT_TYPE_tradeWar_pTrade2,G_FIGHT_TYPE_tradeWar_pTrade3,G_FIGHT_TYPE_tradeWar_pTrade4,G_FIGHT_TYPE_tradeWar_pTrade5})
    end
    
    if battleType >= G_FIGHT_TYPE_tradeWar_aTrade1 and battleType <= G_FIGHT_TYPE_tradeWar_aTrade3 then
        getNotTb({G_FIGHT_TYPE_tradeWar_aTrade1,G_FIGHT_TYPE_tradeWar_aTrade2,G_FIGHT_TYPE_tradeWar_aTrade3})
    end

    if battleType >= G_FIGHT_TYPE_tradeWar_aRob1 and battleType <= G_FIGHT_TYPE_tradeWar_aRob3 then
        getNotTb({G_FIGHT_TYPE_tradeWar_aRob1,G_FIGHT_TYPE_tradeWar_aRob2,G_FIGHT_TYPE_tradeWar_aRob3})
    end

    if battleType >= G_FIGHT_TYPE_trioWar1 and battleType <= G_FIGHT_TYPE_trioWar3 then
        getNotTb({G_FIGHT_TYPE_trioWar1,G_FIGHT_TYPE_trioWar2,G_FIGHT_TYPE_trioWar3})
    end

    if battleType >= G_FIGHT_TYPE_hhzf1 and battleType <= G_FIGHT_TYPE_hhzf3 then
        getNotTb({G_FIGHT_TYPE_hhzf1,G_FIGHT_TYPE_hhzf2,G_FIGHT_TYPE_hhzf3})
    end
    
    if battleType >= G_FIGHT_TYPE_hhzfb1 and battleType <= G_FIGHT_TYPE_hhzfb3 then
        getNotTb({G_FIGHT_TYPE_hhzfb1,G_FIGHT_TYPE_hhzfb2,G_FIGHT_TYPE_hhzfb3})
    end

    

    return canNotUseTb
end

-- 获取已经派出的数量
function warAirShipTroopsVoApi:getFightNum()
    local airShipStatusTb = warAirShipVoApi:getStats()
    local tb = {}
    if airShipStatusTb and airShipStatusTb.a then
        tb = airShipStatusTb.a
    end
    local len=0
    for k,v in pairs(tb) do
        len=len+1
    end
    return len
end

-- 是否已经派出
function warAirShipTroopsVoApi:isOut(sid)
    local stats=warAirShipVoApi:getStats()
    if stats and stats.a then
        for m,n in pairs(stats.a) do
            if n==sid then
                return true
            end
        end
    end
    return false
end

-- 按出战，强度，排序所有非内政飞艇
function warAirShipTroopsVoApi:getAllShip_sort()
    local shipInfoTb=warAirShipVoApi:getAllShipInfo()
    local stats=warAirShipVoApi:getStats()
    local tb1={} -- 全部的非内政飞艇
    local tb2={} -- 未派出
    if shipInfoTb then
        for k,v in pairs(shipInfoTb) do
            if airshipCfg.airshipList[k].airShipType>1 then
                local info=nil
                -- "stats":{"a":{"c3548720":"m1"}
                if stats.a then
                    for m,n in pairs(stats.a) do
                        if n==v.sid then
                            info=v
                        end
                    end
                end
                local cInfo=warAirShipStrengApi:getInfoById(v.sid)
                if info then
                    table.insert(tb1, {sInfo=v, cInfo=cInfo})
                else
                    table.insert(tb2, {sInfo=v, cInfo=cInfo})
                end
            end
        end
    end


    local function sortFun(a,b)
        if a.cInfo.qdNum>b.cInfo.qdNum then
            return true
        end
    end
    table.sort(tb1, sortFun)
    table.sort(tb2, sortFun)
    for k,v in pairs(tb2) do
        table.insert(tb1, v)
    end

    return tb1,tb2
end


function warAirShipTroopsVoApi:setAirShipId(battleType, sid)
    if battleType==1 then
        if warAirShipVoApi:getStats().d and warAirShipVoApi:getStats().d[1] then
            warAirShipVoApi:getStats().d[1]=sid
        end
    else
        self.troopsTb[battleType] = sid
    end
end

function warAirShipTroopsVoApi:getAirShipId(battleType)
    if battleType==1 then --基地防守部队
        local defTb=warAirShipVoApi:getStats()
        local defenseAirshipId = nil
        if defTb and defTb.d then
            defenseAirshipId = defTb.d[1]
            if self:isOut(defenseAirshipId) == true then
                defenseAirshipId = nil
            end
        end
        return defenseAirshipId
    elseif battleType == G_FIGHT_TYPE_GQ then
        local airShipId = self.troopsTb[battleType]
        if self:isOut(airShipId) == true then
            airShipId = nil
        end
        return airShipId
    else
        return self.troopsTb[battleType]
    end
end

function warAirShipTroopsVoApi:setTempAirShipId(battleType,sid)
    -- print("setTempAirShipId type=", battleType, sid)
    self.tmpId[battleType] = sid
end

function warAirShipTroopsVoApi:getTempAirShipId(battleType)
    -- print("getTempAirShipId type=", self.tmpId[battleType])
    return self.tmpId[battleType]
end


function warAirShipTroopsVoApi:addRes(infoTb)
    local infoTb=infoTb or {}
    local info1=infoTb[1] or {}
    local info2=infoTb[2] or {}
    if #info1>0 or #info2>0 then

        if #info1>0 then
            G_addingOrRemovingAirShipImage(true, info1[1])
        end
    end
end

function warAirShipTroopsVoApi:removeRes(infoTb)
    local infoTb=infoTb or {}
    local info1=infoTb[1] or {}
    local info2=infoTb[2] or {}
    if #info1>0 or #info2>0 then

        if #info1>0 then
            G_addingOrRemovingAirShipImage(false, info1[1])
        end
    end
end

-- 获取出征队列中使用的飞艇
function warAirShipTroopsVoApi:getAttackSlotAirShip(id)
    local cid = "c" .. id
    local tb = warAirShipVoApi:getStats()
    if tb and tb.a then
        return tb.a[cid]
    end
end

