-- 灭世机甲 部队出战类
mechaTroopsVoApi={
    troopsTb={},
    tmpId={},
    stats={},
}

function mechaTroopsVoApi:clear()
    self.troopsTb = {}
    self.tmpId = {}
    self.stats = {}
end

function mechaTroopsVoApi:getBestMechaId(battleType)
    local allShipTb=self:getCanFightMechaIdTb(battleType)
    if allShipTb and allShipTb[1] then
        return allShipTb[1]
    end
    return nil
end

-- 可以派出去的机甲列表(按强度排序，最强的第一位)
function mechaTroopsVoApi:getCanFightMechaIdTb(battleType)
    if mechaVoApi:checkOpen() == false then
        return nil
    end

    local bRet = {}
    local canFightTb = mechaVoApi:getCanFightMecha()
    for k,v in pairs(canFightTb) do
        if self:checkCanFight(battleType,v) == true then
            table.insert(bRet, v)
        end
    end

    local function sortFun(a,b)
        if a and b then
            local ap = mechaVoApi:getMechaPower(a)
            local bp = mechaVoApi:getMechaPower(b)
            return ap > bp
        end
        return false
    end
    table.sort(bRet, sortFun)

    return bRet
end

-- 判断某个机甲在某场战斗中是否可以使用
function mechaTroopsVoApi:checkCanFight(bType, mechaId, showTips)

    -- 判断是否出征
    if self:isOut(mechaId) == true then
        if showTips == true then
            G_showTipsDialog(getlocal("mecha_fight_prompt2"))
        end
        return false
    end

    -- 1为组装完成，可出征状态
    if mechaVoApi:getMechaStatus(mechaId) ~= 1 then
        if showTips == true then
            G_showTipsDialog(getlocal("mecha_fight_prompt1"))
        end
        return false
    end

    -- 各种大战中已经上阵的机甲的数据（多只部队的战斗，同一架机甲不可重复使用的那种）
    local usedMechaTb = self:getCanNotUse(bType)
    if usedMechaTb and type(usedMechaTb)=="table" then
        for k,v in pairs(usedMechaTb) do
            if v==mechaId then
                if showTips == true then
                    G_showTipsDialog(getlocal("mecha_fight_prompt3"))
                end
                return false
            end
        end
    end

    return true
end

-- 获取不可重复使用的机甲
function mechaTroopsVoApi:getCanNotUse(battleType)
    local canNotUseTb = {} --不可用的机甲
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
                    local usedMechaId = self:getMechaId(v)
                    if usedMechaId then
                        table.insert(canNotUseTb, usedMechaId)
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

function mechaTroopsVoApi:setStats(data)

    self.stats = data

    if self.stats.m and self.stats.m[1] then -- 军演
        self:setMechaId(5, self.stats.m[1])
    end
    if self.stats and self.stats.a then
        for i = 1, 3, 1 do -- 重置异星武器护航任务机甲的出征信息
            self:setMechaId(34+i, nil)
        end

        for k,v in pairs(self.stats.a) do
            -- 同步异星武器护航任务的派出去
            if k=="aweapon1" then
                self:setMechaId(35,v)
            elseif k=="aweapon2" then
                self:setMechaId(36,v)
            elseif k=="aweapon3" then
                self:setMechaId(37,v)
            end
        end
    end

    -- 战机革新死斗防守
    if self.stats and self.stats.z and self.stats.z then
        planeZjgxVoApi:setDefenseTroopsInfo({mechaId=self.stats.z[1]})
    end
end

-- 获取机甲出征的数据
function mechaTroopsVoApi:getStats()
    return self.stats
end

-- 获取已经派出的数量
function mechaTroopsVoApi:getFightNum()
    local airShipStatusTb = self:getStats()
    local len=0
    if airShipStatusTb and airShipStatusTb.a then
        for k,v in pairs(airShipStatusTb.a) do
            len=len+1
        end
    end
    return len
end

-- 是否已经派出
function mechaTroopsVoApi:isOut(sid)
    local stats=self:getStats()
    if stats and stats.a then
        for m,n in pairs(stats.a) do
            if n==sid then
                return true
            end
        end
    end
    return false
end

function mechaTroopsVoApi:setMechaId(battleType, sid)
    if battleType==1 then
        if self:getStats().d and self:getStats().d[1] then
            print("setMechaId === ",battleType,sid)
            self:getStats().d[1]=sid
        end
    else
        self.troopsTb[battleType] = sid
    end
end

function mechaTroopsVoApi:getMechaId(battleType)
    if battleType==1 then --基地防守部队
        local defTb=self:getStats()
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

function mechaTroopsVoApi:setTempMechaId(battleType,sid)
    -- print("setTempMechaId type=", battleType, sid)
    self.tmpId[battleType] = sid
end

function mechaTroopsVoApi:getTempMechaId(battleType)
    -- print("getTempMechaId type=", self.tmpId[battleType])
    return self.tmpId[battleType]
end

-- 获取出征队列中使用的机甲
function mechaTroopsVoApi:getAttackSlotMecha(id)
    local cid = "c" .. id
    local tb = self:getStats()
    if tb and tb.a then
        return tb.a[cid]
    end
end

-- 检测是否有机甲核心丰饶的行军速度加成和采集资源量加成
function mechaTroopsVoApi:checkMechaCpuTimeBuff(battleType)
    local bRet1, bRet2
    local tmpMechaId = self:getTempMechaId(battleType)
    if tmpMechaId then
        local cpuId = mechaVoApi:getMechaCpuId(tmpMechaId)
        if cpuId == 5 then
            local cfg = mechaVoApi:getCfg("coreList")[cpuId]
            bRet1 = cfg.value1
            bRet2 = cfg.value2
        end
    end
    return bRet1, bRet2
end

