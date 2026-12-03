require "luascript/script/config/gameconfig/defenceEnemyCfg"
-- 抵抗叛军
defenceEnemyVoApi=
{
    -- 活动自身数据
    rewardGroup=0, -- 当前的奖励分组
    openSTimes=0, -- 活动开了多少次（后端数据）

    -- 个人数据
    lastSendHelpMsgTime=nil, -- 上次发送求助消息的时间
    troopLeftPer={}, -- 各支部队存量（与tinfo1，tinfo2，tinfo3，helpSelfTroops，tinfo4对应）
    troopCurTotalNumTb = {0, 0, 0, 0, 0}, -- 当前各支部队剩余兵量
    troopTotalNumTb = {0, 0, 0, 0, 0}, -- 当前各支部队兵的总量（一开始设置的是多少就是多少）
    personalScore=0, -- 当前个人总积分值（防守分数+协防分数）
    finishRoundNum=0, -- 当前打死了多少波NPC
    nextRoundReachTime=0, -- 下一波叛军到来的剩余准备时间
    pRewardState={},-- 个人积分奖励领取状态
    pTroops={}, -- 玩家部队数据  同troops模块中的troops字段内容格式
    battleFleetInfo1={}, -- 第一支部队信息
    battleFleetInfo2={}, -- 第二支部队信息
    battleFleetInfo3={}, -- 第三支部队信息
    battleFleetInfo4={}, -- 我协防别人的
    allianceTaskRewardGetState = {}, -- 军团任务奖励是否领取
    allianceBoxRewardGetSate={}, -- 军团积分宝箱奖励是否领取
    winFlag=nil, -- 是否失守
    failt={}, -- 被击溃的部队下标
    isjoin=0, -- 能否参与
    huid1 = 0, -- 我协助了谁
    huid2 = 0, -- 谁协助了我
    helperName = "",-- 协防我的人的名字
    helpSelfTroops={}, -- 别人协防我的部队
    helpName = "", -- 我协防的人的名字
    isdeny = 0, -- 自己的协防部队是否被遣返

    -- 军团数据
    openFlag=0, -- 军团长是否开启活动
    totalLoseNum=0, -- 失守人数
    totalFightNum=0, -- 军团中参与战斗的总人数
    allianceTotalScore=0, -- 军团积分值
    allianceTaskData={}, -- 任务数据
    allBoxRewardGetNum={}, -- 军团积分宝箱的领取份数
    defnum=0, -- 当前正在打的是哪波NPC
    curRebelLv=0, -- 当前叛军等级
    allFinishTime=0, -- 所有波叛军都打完的时间点

    -- 战报数据
    reportList={}, -- 战报

    getReportFlag=-1, -- 重新拉取战报数据的flag

    initFlag = false,

}


function defenceEnemyVoApi:initPersonData(data)
    if data then
        -------------------

        -------------补充--------------------
        if data.tposition then -- 部队顺序
            local order = data.tposition
            if SizeOfTable(order) > 0 then
                tankVoApi:setDefenceEnemyFleetIndexTb(order)
            end
        end

        if data.isjoin then -- 能否参与
            self.isjoin = data.isjoin -- 0 为领取 1 已领取
        end

        if data.score then -- 个人总积分
            self.personalScore = data.score
        end
        
        if data.huid1 then -- 我协防的谁
            self.huid1 = data.huid1
        end

        if data.huid2 then -- 谁协防的我
            self.huid2 = data.huid2
        end

        if data.troops then -- 玩家部队数据
            self.pTroops = data.troops
        end

        if data.tinfo1 then -- 第一支部队信息
            self.battleFleetInfo1 = data.tinfo1
            self:setTroopsInfo(1, data.tinfo1)
            self:setFleetLeftPer(1, data.tinfo1)
        end

        if data.tinfo2 then -- 第二支部队信息
            self.battleFleetInfo2 = data.tinfo2
            self:setTroopsInfo(2, data.tinfo2)
            self:setFleetLeftPer(2, data.tinfo2)
        end

        if data.tinfo3 then -- 第三支部队信息
            self.battleFleetInfo3 = data.tinfo3
            self:setTroopsInfo(3, data.tinfo3)
            self:setFleetLeftPer(3, data.tinfo3)
        end

        if data.tinfo4 then -- 自己协防别人的
            self.battleFleetInfo4 = data.tinfo4
            self:setTroopsInfo(4, data.tinfo4)
            self:setFleetLeftPer(5, data.tinfo4)
        end

        if data.arwdlog then -- 军团奖励领取记录 ( {"tk": {//军团任务 },"as": {//军团积分奖励}} )
            if data.arwdlog.tk then -- 军团任务奖励
                self.allianceTaskRewardGetState = data.arwdlog.tk
            end

            if data.arwdlog.as then -- 军团积分奖励
                self.allianceBoxRewardGetSate = data.arwdlog.as
            end
        end

        if data.task then -- 个人积分奖励领取状态 {1,0,0,0,0,0}
            self.pRewardState = data.task -- 1已领取 0未领取
        end

        if data.win then -- 是否失守 0表示失守
            self.winFlag = data.win
        end

        if data.defnum then -- 打死了多少波NPC
            self.finishRoundNum = data.defnum
        end

        if data.failt then -- 被击溃的部队下标  值取自tposition中
            self.failt = data.failt
        end

        if data.helper then -- 协防我的部队
            self.helperName = data.helper[1] or ""
            self.helpSelfTroops = data.helper[2] or {}
            self:setFleetLeftPer(4, self.helpSelfTroops)
        end

        
        if data.hnickname then -- 我协防的人的名字
            self.helpName = data.hnickname
        end

        if data.isdeny then -- 自己协防部队否被遣返
            defenceEnemyVoApi:setIsdeny(data.isdeny)
        end
    end
end

-- 军团数据
function defenceEnemyVoApi:initAllianceData(data)

    if data.level then -- 当前叛军等级
        self.curRebelLv = data.level
    end

    if data.mems then -- 军团成员参与战斗的总人数
        self.totalFightNum = data.mems
    end

    if data.groupid then -- 奖励分组
        self.rewardGroup = data.groupid
    end

    if data.scorerwd then -- 各个军团积分宝箱领取份数
        self.allBoxRewardGetNum = data.scorerwd
    end

    if data.bid then -- 活动开了多少次
        self.openSTimes = data.bid
    end

    if data.open then -- 军团长是否已经开启
        self.openFlag = data.open
    end

    if data.score then -- 军团总积分
        self.allianceTotalScore = data.score
    end

    if data.task then -- 军团任务的数据
        self.allianceTaskData = data.task
    end

    if data.defnum then -- 当前是哪波叛军
        self.defnum = data.defnum
    end

    if data.btime then -- 下一波叛军达到时间
        self:setNextRoundReachTime(data.btime)
        if data.defnum then
            self:setAllFinishTime(data.defnum, data.btime)
        end
    end

    if data.losenum then -- 失守的总人数
        self.totalLoseNum = data.losenum
    end

end

function defenceEnemyVoApi:clear()
    self.finishRoundNum = 0
    self.nextRoundReachTime = 0
    self.personalScore = 0
    self.rewardGroup = 0
    self.pRewardState = {}
    self.reportList = nil
    self.troopLeftPer = {}
    self.totalFightNum = 0
    self.allianceTotalScore = nil
    self.allianceTaskData = {}
    self.allBoxRewardGetNum = {}

    self.curRebelLv = nil
    self.openFlag = 0

    ------
    self.isjoin = nil
    self.pTroops = {}
    self.allianceTaskRewardGetState = {}
    self.allianceBoxRewardGetSate = {}
    self.winFlag = nil
    self.defnum = 0
    self.failt = {}
    self.battleFleetInfo1 = {}
    self.battleFleetInfo2 = {}
    self.battleFleetInfo3 = {}
    self.battleFleetInfo4 = {}
    self.helpSelfTroops = {}
    self.lastSendHelpMsgTime = nil
    self.helperName = ""
    self.helpSelfTroops = {}
    self.helpName = ""
    self.troopCurTotalNumTb = {0, 0, 0, 0, 0}
    self.troopTotalNumTb = {0, 0, 0, 0, 0}
    self.openSTimes = 0
    self.totalLoseNum = 0
    self.isdeny = 0

    self.initFlag = false

    self:clearSetTroops()
end

-- 清空设置部队数据
function defenceEnemyVoApi:clearSetTroops()
    
    tankVoApi:clearDefenceEnemyFleets()
    heroVoApi:clearDefenceEnemyTroops()
    superEquipVoApi:setTmpEquip(nil)
    superEquipVoApi:setBattleEquip(G_troopType_defenceEnemy_troop1, nil)
    superEquipVoApi:setBattleEquip(G_troopType_defenceEnemy_troop2, nil)
    superEquipVoApi:setBattleEquip(G_troopType_defenceEnemy_troop3, nil)
    superEquipVoApi:setBattleEquip(G_troopType_defenceEnemy_troop4, nil)

    redEquipVoApi:setTmpEquipSkill(nil)
    redEquipVoApi:setBattleEquipSkill(G_troopType_defenceEnemy_troop1, nil)
    redEquipVoApi:setBattleEquipSkill(G_troopType_defenceEnemy_troop2, nil)
    redEquipVoApi:setBattleEquipSkill(G_troopType_defenceEnemy_troop3, nil)
    redEquipVoApi:setBattleEquipSkill(G_troopType_defenceEnemy_troop4, nil)

    planeVoApi:setBattleEquip(G_troopType_defenceEnemy_troop1,nil)
    planeVoApi:setBattleEquip(G_troopType_defenceEnemy_troop2,nil)
    planeVoApi:setBattleEquip(G_troopType_defenceEnemy_troop3,nil)
    planeVoApi:setBattleEquip(G_troopType_defenceEnemy_troop4,nil)
end

-- 清除自己协防部队的数据
function defenceEnemyVoApi:clearHelpOtherTroops()
    tankVoApi:clearTanksTbByType(G_troopType_defenceEnemy_troop4)
    heroVoApi:deleteDefenceEnemyTroopsByIndex(4)
    superEquipVoApi:setTmpEquip(nil)
    superEquipVoApi:setBattleEquip(G_troopType_defenceEnemy_troop4, nil)
    redEquipVoApi:setTmpEquipSkill(nil)
    redEquipVoApi:setBattleEquipSkill(G_troopType_defenceEnemy_troop4, nil)
    planeVoApi:setBattleEquip(G_troopType_defenceEnemy_troop4,nil)
    local aiTb = {0, 0, 0, 0, 0, 0}
    AITroopsFleetVoApi:setAITroopsByType(G_troopType_defenceEnemy_troop4,aiTb)
end

-- 抵抗是否结束 0 没结束 1 结束了
function defenceEnemyVoApi:getDefenceEndFlag()
    local flag = 0
    if self:getNextRoundNum() >= self:getMaxRoundNum() then
        flag = 1
    end

    -- 到了该领奖的时间
    if self:getAcOpenFlag() == 1 and base.serverTime >= self:getAllFinishTime() then
        flag = 1
    end

    return flag
end

-- 已经战败的部队
function defenceEnemyVoApi:getFailtTroopsTb()
    return self.failt
end

-- 当前叛军等级增量 （叛军详情会用到）
function defenceEnemyVoApi:getCurRebelLv()
    return self.curRebelLv
end

-- 可以设置的所有船
function defenceEnemyVoApi:getAllFreeShip()
    return self.pTroops
end

function defenceEnemyVoApi:setAllFreeShip(troops)
    self.pTroops = troops
end

-- 我协助的人的uid
function defenceEnemyVoApi:getHelpOtherUid()
    return self.huid1
end

-- 我协助的人的名字
function defenceEnemyVoApi:getHelpOtherName()
    return self.helpName
end

-- 协助我的人的uid
function defenceEnemyVoApi:getHelpSelfUid()
    return self.huid2
end

-- 各支部队当前剩余的兵的数量
function defenceEnemyVoApi:getCurShipNum()
    return self.troopCurTotalNumTb
end

-- 各支部队剩余的兵的总数量
function defenceEnemyVoApi:getAllShipNum()
    return self.troopTotalNumTb
end

-- 遣返状态
function defenceEnemyVoApi:getIsdeny()
    return self.isdeny
end

function defenceEnemyVoApi:setIsdeny(flag)
    self.isdeny = flag
end

-- 军团是不是在抵抗中
function defenceEnemyVoApi:checkAllianceInFighting()
    local fighting = false
    if self:getAcOpenFlag() == 1 and self:getDefenceEndFlag() == 0 then
        fighting = true
    end
    return fighting
end

-- 别人协防我的部队
function defenceEnemyVoApi:getHelpSelfTroops()
    return self.helpSelfTroops
end

-- 协防我的人的名字
function defenceEnemyVoApi:getHelpSelfName()
    return self.helperName
end

-- 别人协防我的部队的首支船的图标
function defenceEnemyVoApi:getHelpSelfTroopsFirstTankId()
    local tankId=nil
    local tanksTab = self:getHelpSelfTroops().troops
    if tanksTab then
        for k,v in pairs(tanksTab) do
            if v and v[1] then
                tankId=v[1]
                break
            end
        end
    end
    return tankId
end

-- 参战时某支部队某个位置兵的原始数量
function defenceEnemyVoApi:getTroopsOriginNum(type, pos)
    local totalNum = 0
    local index = type - G_troopType_defenceEnemy_troop1 + 1
    local troopsInfo = defenceEnemyVoApi:getBattleFleetInfo(index)
    if troopsInfo and troopsInfo.tbk and troopsInfo.tbk[pos][2] then
        totalNum = troopsInfo.tbk[pos][2]
    end
    return totalNum
end

-- 是不是在抵抗叛军的开启时间段
function defenceEnemyVoApi:getOpenTimeStage()
    local openSt = self:getStartDayZeroTime() + self:getFightTimeCfg()[1] * 3600
    local openEt = self:getStartDayZeroTime() + self:getFightTimeCfg()[2] * 3600
    return openSt, openEt
end

-- 本周期活动开始时间（抵抗那天的0点）
function defenceEnemyVoApi:getStartDayZeroTime()
    local weekDay = G_getFormatWeekDay(base.serverTime) -- 现在是周几
    -- 本周周一的零点时间戳
    local mondaySt = G_getWeeTs(base.serverTime)-(weekDay-1)*86400
    local acSt = mondaySt + (self:getFightDayCfg() - 1) * 86400
    return acSt
end

-- 本周期活动领奖开始时间
function defenceEnemyVoApi:getRewardBeginTime()
    local rewardSt = self:getStartDayZeroTime() + self:getFightTimeCfg()[2] * 3600
    return rewardSt
end

-- 本周期活动领奖结束时间
function defenceEnemyVoApi:getRewardEndTime()
    local weekDay = G_getFormatWeekDay(base.serverTime) -- 现在是周几
    -- 本周周一的零点时间戳
    local mondaySt = G_getWeeTs(base.serverTime)-(weekDay-1)*86400
    local rewardEt = mondaySt + self:getRewardDayCfg() * 86400 - 1
    return rewardEt
end

-- 开过多少期（可以用来判断团长开没开活动）
function defenceEnemyVoApi:getHasOpenTimes()
    return self.openSTimes
end

-- 活动开了多少期（前端算的，到现在为止应该开了多少期，根据配置的starttime字段算）
function defenceEnemyVoApi:getOpenTimes()
    local openTimes, acNowDays = 0 -- 现在是第多少期，现在是周期的第几天
    local cfgStartTime = tonumber(G_getWeeTs(self:getConfig("starttime")))
    local duration = tonumber(self:getConfig("duration")) * 7 -- 每期持续时间（天）
    local timeInterval = base.serverTime - cfgStartTime
    if timeInterval > 0 then
        local totalDays = math.ceil(timeInterval/86400)
        openTimes = math.ceil(totalDays/duration)
        acNowDays = totalDays - ((openTimes - 1) * duration)
    end

    return openTimes, acNowDays
end

-- 判断是不是在活动周
function defenceEnemyVoApi:checkInAcWeek()
    local inAcWeek = false
    if self:getAcNowDays() <= 7 then
        inAcWeek = true
    end
    return inAcWeek
end

-- 除了第一波外下一波到达需要的时间间隔
function defenceEnemyVoApi:getReachInterval()
    return tonumber(self:getConfig("timeInterval"))
end


-- 最后一波叛军打完的时间点
function defenceEnemyVoApi:getAllFinishTime()
    return self.allFinishTime
end

function defenceEnemyVoApi:setAllFinishTime(defnum, btime)
    local time = 0
    local maxRound = self:getMaxRoundNum()
    if defnum and btime then
        if defnum >= maxRound then
            time = btime
        else
            time = btime + (maxRound - defnum - 1) * self:getReachInterval()
        end
    end

    self.allFinishTime = time
end

-- 现在是活动周期的第几天
function defenceEnemyVoApi:getAcNowDays()
    local openTimes, acNowDays = self:getOpenTimes()
    -- print("第几天、、、、"..openTimes.."、、、、、"..acNowDays)
	return acNowDays
end

-- 现在是不是在领奖期
function defenceEnemyVoApi:checkInRewardTime()
    local inRewardTime = false
    local rewardEt = defenceEnemyVoApi:getRewardEndTime()
    if (rewardEt >= base.serverTime and self:getAcOpenFlag() == 1 and self:getDefenceEndFlag() == 1) then
        inRewardTime = true
    end
	return inRewardTime
end

-- 团长开没开活动
function defenceEnemyVoApi:getAcOpenFlag()
    return self.openFlag
end

-- 打赢了多少波（个人数据）
function defenceEnemyVoApi:getFinishRoundNum()
    return self.finishRoundNum
end

function defenceEnemyVoApi:setNextRoundReachTime(time)
    self.nextRoundReachTime = time
end

-- 下一波达到的时间
function defenceEnemyVoApi:getNextRoundReachTime()
    -- do return base.serverTime + 20 end
    return self.nextRoundReachTime
end

-- 军团打完了多少波叛军
function defenceEnemyVoApi:getAFinishRoundNum()
    return self.defnum
end

function defenceEnemyVoApi:setAFinishRoundNum(finishRoundNum)
    self.defnum = finishRoundNum
end

-- 下一波是哪波叛军
function defenceEnemyVoApi:getNextRoundNum()
    -- do return 24 end
    local nextRoundNum = 1
    local finishNum = self:getAFinishRoundNum()
    if finishNum then
        nextRoundNum = finishNum + 1
    end
    return nextRoundNum
end

-- 重置别人协防我的部队 （用于遣返成功之后的刷新）
function defenceEnemyVoApi:resetHelpSelfTroops()
    self.helperName = ""
    self.helpSelfTroops = {}
    self:setFleetLeftPer(4, {})
    self.huid2 = 0
end

-- 处理设置部队的数据
function defenceEnemyVoApi:setTroopsInfo(index, tinfo)
    if tinfo then
        local troops = tinfo.troops or {}
        local tType = index + G_troopType_defenceEnemy_troop1 - 1
        local curTotalFleetNum = 0 -- 当前这支部队剩余的船的数量
        for m, n in pairs(troops) do
            if n and n[1] and n[2] then
                local tid = (tonumber(n[1]) or tonumber(RemoveFirstChar(n[1])))
                tankVoApi:setTanksByType(tType, m, tid, tonumber(n[2]))
                curTotalFleetNum = curTotalFleetNum + tonumber(n[2])
            else
                tankVoApi:deleteTanksTbByType(tType, m)
            end
        end
        
        if base.heroSwitch == 1 then -- 将领
            local hero = tinfo.hero or {}
            if hero and SizeOfTable(hero) > 0 then
                heroVoApi:setDefenceEnemyHeroList(index, hero)
            end

        end
        
        if base.AITroopsSwitch == 1 then -- AI部队
            local aitroops = tinfo.aitroops or {}
            if aitroops and SizeOfTable(aitroops) > 0 then
                AITroopsFleetVoApi:setAITroopsByType(tType, aitroops)
            end
        end
        
        -- 超级装备
        local equip = tinfo.equip
        if equip then
            superEquipVoApi:setBattleEquip(tType, equip)
        end

        -- 飞机
        local planePos = tinfo.plane
        if planePos then
            planeVoApi:setBattleEquip(tType, planePos)
        end
        
        -- 装备科技技能
        local sequipSkill = tinfo.sequipSkill
        if sequipSkill ~= 0 then
            redEquipVoApi:setBattleEquipSkill(tType, sequipSkill)
        end

        -- 飞艇
        local airshipID = tinfo.airship
        if airshipID then
            warAirShipTroopsVoApi:setAirShipId(tType, airshipID)
        end
    end
end

-- 参战部队数据
function defenceEnemyVoApi:getBattleFleetInfo(index)
    local fleetInfo = {}
    if self["battleFleetInfo"..index] then
        fleetInfo = self["battleFleetInfo"..index]
    end
    return fleetInfo
end

-- 当前个人积分值
function defenceEnemyVoApi:getPScore()
    return self.personalScore
end

-- 当前所处的奖励分组
function defenceEnemyVoApi:getCurRewardGroup()
    return self.rewardGroup
end

-- 是否失守 0表示失守
function defenceEnemyVoApi:getSelfWinFlag()
    return self.winFlag
end

-- 个人积分奖励领取状态
function defenceEnemyVoApi:getAllPReward()
    return self.pRewardState
end

-- 部队存量
function defenceEnemyVoApi:getTroopLeftPer()
    return self.troopLeftPer
end

-- 军团所有成员战斗状态的标志 （0 没开战 1 交战中 2 战斗结束）
function defenceEnemyVoApi:getFightFlagTotal()
    local allFightFlag
    local openSt, openEt = defenceEnemyVoApi:getOpenTimeStage()
    if self:checkAllianceInFighting() == true then -- 交战中
        allFightFlag = 1
    elseif self:getDefenceEndFlag() == 1 then -- 战斗结束
        allFightFlag = 2
    elseif self:getAcNowDays() == self:getFightDayCfg() and base.serverTime < openEt and self:getAcOpenFlag() == 0 then -- 没开
        allFightFlag = 0
    end
    return allFightFlag
end

-- 失守人数
function defenceEnemyVoApi:getLosePersonNum()
    return tonumber(self.totalLoseNum)
end

-- 军团中正在交战的人数
function defenceEnemyVoApi:getFightingPersonNum()
    local totalFightNum = self:getTotalFightPersonNum() -- 参与的总人数
    local loseNum = self:getLosePersonNum() -- 失守人数
    local fightingNum = totalFightNum - loseNum
    if self:getDefenceEndFlag() == 1 then
        fightingNum = 0
    end
    return fightingNum
end

-- 军团中参与战斗的总人数
function defenceEnemyVoApi:getTotalFightPersonNum()
    return self.totalFightNum
end

-- 当前军团总积分
function defenceEnemyVoApi:getCurTatalScore()
    return self.allianceTotalScore
end

-------------------- 补充

-- 能否参与
function defenceEnemyVoApi:checkCanJoin()
    return self.isjoin
end

-- 已经上阵了的tank
function defenceEnemyVoApi:getUsedTank()
    local tb = {}
    for i=1, 4 do
        local tankTb = tankVoApi:getTanksTbByType(type)
        if tankTb then
            for k,v in pairs(tankTb) do
                if v[1] and v[2] and v[2]>0 then
                    if tb[v[1]] == nil then
                        tb[v[1]] = v[2]
                    else
                        tb[v[1]] = tb[v[1]] + v[2]
                    end
                end
            end
        end
    end
    return tb
end
-- 军团任务的数据（进度以及领取份数）
function defenceEnemyVoApi:getAllTaskData()
    return self.allianceTaskData
end

-- 军团任务奖励的个人领取数据
function defenceEnemyVoApi:getAllianceTaskRewardData()
    return self.allianceTaskRewardGetState
end

-- 军团积分宝箱奖励的个人领取数据
function defenceEnemyVoApi:getAllianceBoxRewardData()
    return self.allianceBoxRewardGetSate
end

-- 军团积分宝箱奖励的已经领取份数
function defenceEnemyVoApi:getAllBoxGetNumData()
    return self.allBoxRewardGetNum
end

-- 我的总损失率
function defenceEnemyVoApi:getTotalLoseRate()
    local losePer = 0
    local totalNum = 0
    local leftNum = 0
    for i=1, 4 do
        local totalSingle = self:getAllShipNum()[i]
        local leftSingle = self:getCurShipNum()[i]
        totalNum = totalNum + totalSingle
        leftNum = leftNum + leftSingle
    end
    if totalNum == 0 then
        losePer = 0
    else
        losePer = 1 - (leftNum/totalNum)
    end

    return losePer
end

-- 军团应该领取的积分宝箱奖励的配置
function defenceEnemyVoApi:getAllianceScoreRewardCfg()
    local curGroup = self:getCurRewardGroup() -- 当前分组
    return self:getConfig("allianceRewardList")[curGroup]
end

-- 活动的抵抗时间段配置
function defenceEnemyVoApi:getFightTimeCfg()
    return self:getConfig("fightTime")
end

-- 活动领奖期配置
function defenceEnemyVoApi:getRewardDayCfg()
    return tonumber(self:getConfig("rewardDay"))
end

-- 活动抵抗期配置
function defenceEnemyVoApi:getFightDayCfg()
    return tonumber(self:getConfig("fightDay"))
end

-- 军团奖励可领取的最大份数
function defenceEnemyVoApi:getMaxGetNums()
    return tonumber(self:getConfig("allianceRewardNums"))
end

-- 参与玩法需要的军团等级配置
function defenceEnemyVoApi:getAllianceLimitLv()
    return self:getConfig("allianceLv")
end

-- 自己可设置的部队数
function defenceEnemyVoApi:getSelfMaxTroopsNum()
    return tonumber(self:getConfig("defenceTroopNums"))
end

-- 发送求助消息的冷却时间
function defenceEnemyVoApi:getSendMsgTime()
    return self.lastSendHelpMsgTime
end

function defenceEnemyVoApi:setSendMsgTime()
    self.lastSendHelpMsgTime = base.serverTime
end

function defenceEnemyVoApi:getSendMsgCD()
    return tonumber(self:getConfig("sendHelpInterval"))
end

-- 判断某个军团积分宝箱是否能领
function defenceEnemyVoApi:checkCanGetBoxReward(boxIndex)
    local allScoreRewardCfg = self:getAllianceScoreRewardCfg()
    local canGet = false
    local pScore = self:getPScore() -- 当前个人积分值
    local aScore = self:getCurTatalScore()-- 当前军团总积分值

    -- 需要的个人积分值
    if allScoreRewardCfg and allScoreRewardCfg[boxIndex] then
        local rewardCfg = allScoreRewardCfg[boxIndex]
        local needPersonalScore = rewardCfg.score -- 需要的个人积分值
        local needAllianceScore = rewardCfg.totalScore -- 需要的军团总积分值

        if needPersonalScore <= pScore and needAllianceScore <= aScore then
            canGet = true
        end
    end
    return canGet
end

-- 判断某个积分宝箱奖励是否已经领取
function defenceEnemyVoApi:checkHasDrawnBoxReward(boxIndex)
    local hasDrawn = false
    local boxData = self:getAllianceBoxRewardData()
    if boxData then
        for k, v in pairs(boxData) do
            if v == boxIndex then
                hasDrawn = true
                break
            end
        end
    end

    return hasDrawn
end

-- 某个积分宝箱已经领取的份数
function defenceEnemyVoApi:getHasGetBoxNum(boxIndex)
    local hasGetNum = 0
    local boxData = self:getAllBoxGetNumData()
    if boxData and boxData[boxIndex] then
        hasGetNum = boxData[boxIndex]
    end
    return hasGetNum
end

-- 判断某个积分宝箱是不是领完了
function defenceEnemyVoApi:checkBoxRewardGetLimit(boxIndex)
    local getLimit = false
    if self:getHasGetBoxNum(boxIndex) >= self:getMaxGetNums() then
        getLimit = true
    end
    return getLimit
end

-- 能领的军团积分宝箱的总个数
function defenceEnemyVoApi:getCanGetBoxNum()
    local allScoreRewardCfg = self:getAllianceScoreRewardCfg()
    local totalBoxNum = #allScoreRewardCfg
    local canGetNum = 0
    for i = 1, totalBoxNum do
        if self:checkCanGetBoxReward(i) then
            canGetNum = canGetNum + 1
        else
            do break end
        end
    end
    return canGetNum
end

-- 判断某个军团任务奖励是否已经领取
function defenceEnemyVoApi:checkHasDrawnTaskReward(taskIndex)
    local hasDrawn = false
    local taskData = self:getAllianceTaskRewardData()
    if taskData then
        for k, v in pairs(taskData) do
            if v == taskIndex then
                hasDrawn = true
                break
            end
        end
    end
    return hasDrawn
end

-- 获取某个军团任务的配置
function defenceEnemyVoApi:getTaskCfg(taskIndex)
    local curGroup = self:getCurRewardGroup() -- 当前分组
    local allTask = self:getConfig("allianceTaskList")[curGroup]
    if taskIndex then
        return allTask[taskIndex]
    end
    return allTask
end

-- 判断第二个页签是否有能领取的奖励（军团任务奖励、军团积分奖励）
function defenceEnemyVoApi:checkHasTab2Reward()
    local canGetReward = false

    -- 军团积分奖励
    local scoreRewardListTb = self:getAllianceScoreRewardCfg()
    local boxNum = #scoreRewardListTb -- 宝箱数量
    for i = 1, boxNum do
        -- 个人积分够，军团积分够，自己没领取并且领取份数没达到上限
        if self:checkCanGetBoxReward(i) == true then
            if self:checkHasDrawnBoxReward(i) == false and self:checkBoxRewardGetLimit(i) == false then
                canGetReward = true
                do break end
            end
        end
    end

    -- 军团任务奖励
    if canGetReward == false then
        canGetReward = defenceEnemyVoApi:checkHasAllianceTaskAward()
    end

    return canGetReward
end

-- 领取军团任务奖励需要的最低积分值
function defenceEnemyVoApi:getAllianceTaskRewardRequireScore()
    local need = 0
    if self:getConfig("taskRewardScore") then
        need = self:getConfig("taskRewardScore")
    end
    return need
end

-- 判断任务奖励是否可领取 0 没到条件 1 可领取 2 奖励领完了（领取份数达到上限）3 自己领完了 4 自己积分不够
function defenceEnemyVoApi:getTaskAwardState(k) -- 第几个任务
	local state = 0
    local sData = self:getAllTaskData()
    local curGroup = self:getCurRewardGroup() -- 当前分组
    local pScore = self:getPScore() -- 当前个人积分值

    if pScore < self:getAllianceTaskRewardRequireScore() then
        state = 4
        return state
    end

	if sData and sData[k] then
		local taskData = sData[k]
		local taskCfg = self:getTaskCfg(k)

		local taskSchedual -- 进度
        local getNum -- 奖励已领取次数
        if taskCfg.type == "de1" then
            taskSchedual = self:getTotalFightPersonNum()
            getNum = taskData
        else
            taskSchedual = taskData[1]
            getNum = taskData[2]
        end

		local hasGet = self:checkHasDrawnTaskReward(k) -- 自己是否已经领取

        if taskCfg then
            local needSchedual
            if taskCfg.type == "de1" then
                needSchedual = taskCfg.value[1]
            elseif taskCfg.type == "de2" then
                needSchedual = taskCfg.value[2]
            end

            if taskSchedual < needSchedual then -- 没到条件
                state = 0
            else
                if getNum >= self:getMaxGetNums() then -- 领完了
                    state = 2
                else
                    if hasGet then -- 自己领过了
                        state = 3
                    else -- 能领的
                        state = 1
                    end
                end

            end

        end
	end
	return state
end

-- 排序后的任务数据
function defenceEnemyVoApi:getAllTaskInfo()
	local tb={}
    local curGroup = self:getCurRewardGroup() -- 当前分组
    local allTaskCfg = self:getTaskCfg()
	for k,v in pairs(allTaskCfg) do
		local cfg=v
		local info=self:getAllTaskData()[k]
		local sortIdx=cfg.index
		local originIndex=cfg.index
		local taskAwardState = self:getTaskAwardState(k)
		if taskAwardState == 2 or taskAwardState == 3 then  -- 完成的
			sortIdx=cfg.index+1000
		elseif taskAwardState == 1 then -- 可领奖的
			sortIdx=cfg.index+10
		else -- 其他的
			sortIdx=cfg.index+100
		end
		table.insert(tb, {cfg=cfg, info=info, sortIdx=sortIdx, originIndex=originIndex, taskAwardState=taskAwardState})
	end

	local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end

-- 判断是否有军团任务能领奖
function defenceEnemyVoApi:checkHasAllianceTaskAward()
    local hasReward = false
    local curGroup = self:getCurRewardGroup() -- 当前分组
    local allTaskCfg = self:getTaskCfg()
	for k,v in pairs(allTaskCfg) do
        if self:getTaskAwardState(k) == 1 then
            hasReward = true
            break
        end
    end
    return hasReward
end

-- 活动时间的字符串
function defenceEnemyVoApi:getAcTimeStr()
    local str=""
    local st, et = defenceEnemyVoApi:getOpenTimeStage()
    str = G_getDataTimeStr(st, true, true)
	-- str = getlocal("activity_timeLabel",{G_getDataTimeStr(st, true, false), G_getDataTimeStr(et)})
	return str
end

-- 领奖时间的字符串
function defenceEnemyVoApi:getAwardTimeStr()
    local str=""
    local st = self:getRewardBeginTime()
    local et = self:getRewardEndTime()
	str = getlocal("activity_time",{G_getDataTimeStr(st), G_getDataTimeStr(et)})
	return str
end

-- 首次打开抵抗叛军界面弹I的判断条件
function defenceEnemyVoApi:getShowInfoFlag()
    local cacheKey="defenceEnemy_showInfoFlag"..playerVoApi:getUid()
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

function defenceEnemyVoApi:setShowInfoFlag()
	local cacheKey="defenceEnemy_showInfoFlag"..playerVoApi:getUid()
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey,"true")
end

-- 叛军类型的字符串（叛军类型 type字段）
function defenceEnemyVoApi:getRebelTypeStr(rebelType)
    local str = getlocal("rebelReactor_rebelType_lb"..rebelType)
	return str
end

function defenceEnemyVoApi:getRebelTypeAndLvStr(rebelType, rebelLv)
    local str = getlocal("rebelReactor_rebelType_lb"..rebelType).." "..G_LV()..rebelLv
	return str
end

-- 功能是否开启
function defenceEnemyVoApi:checkIsOpen()
    if base.defenceEnemy==1 then
		return true
	else
		return false
	end
end

-- 配置
function defenceEnemyVoApi:getConfig(key)
    local cfg
    if key and defenceEnemyCfg[key] then
        cfg = defenceEnemyCfg[key]
    else
        cfg = defenceEnemyCfg
    end
    return cfg
end

-- 当前分组中个人积分奖励配置
function defenceEnemyVoApi:getCurGroupPRewardConfig(index)
    local rewardGroup = self:getCurRewardGroup()
    local rewardCfg
    local cfg = self:getConfig("personRewardList")[rewardGroup]

    if index then
        rewardCfg = cfg[index]
    else
        rewardCfg = cfg
    end
    return rewardCfg
end

-- 当前分组中军团积分奖励配置
function defenceEnemyVoApi:getCurGroupARewardConfig(index)
    local rewardGroup = self:getCurRewardGroup()
    local rewardCfg
    local cfg = self:getConfig("allianceRewardList")[rewardGroup]
    if index then
        rewardCfg = cfg[index]
    else
        rewardCfg = cfg
    end
    return rewardCfg
end


-- 所有波数
function defenceEnemyVoApi:getAllRoundCfg()
    return self:getConfig("roundList")
end

-- 配置中能打到的最大波数
function defenceEnemyVoApi:getMaxRoundNum()
    return #self:getAllRoundCfg()
end

-- 获取某一波叛军的大体配置信息
function defenceEnemyVoApi:getRoundConfig(roundNum)
    local cfg
    local allRound = self:getAllRoundCfg()
    if allRound and allRound[roundNum] then
        cfg = allRound[roundNum]
    end
    return cfg
end

-- 获取某个等级的叛军的配置
function defenceEnemyVoApi:getEnemyLvConfig(lv)
    local cfg
    local allEnemy = self:getConfig("enemyList")
    if allEnemy and allEnemy[lv] then
        cfg = allEnemy[lv]
    end
    return cfg
end

-- 获取某个nid的叛军的形象配置
function defenceEnemyVoApi:getEnemyDetailConfig(nid)
    local cfg
    local allEnemyShowCfg = self:getConfig("npcList")
    if allEnemyShowCfg and allEnemyShowCfg[nid] then
        cfg = allEnemyShowCfg[nid]
    end
    return cfg
end

-- 战斗中能参战的总部队数
function defenceEnemyVoApi:getAllTroopsNum()
    local num = 4
    return num
end

--判断是否可以退团或者踢人
--type：1 退团 2 踢人
function defenceEnemyVoApi:checkCanExitOrDelete(type)
    local selfAlliance=allianceVoApi:getSelfAlliance()
    if selfAlliance==nil then -- 没军团
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8012"),30)
        do return false end
    end

    local aLv = allianceVoApi:getLvAndExpAndPer()
    if self:getAllianceLimitLv() > aLv then
        do return true end
    end

    -- 活动开启的时间段
    local openSt, openEt = self:getOpenTimeStage() -- 活动开启时间段
    if base.serverTime >= openSt and base.serverTime <= openEt and self:checkInAcWeek() == true then
        if type==1 then -- 不能退团
            if selfAlliance.role and tonumber(selfAlliance.role)==2 then -- 团长解散军团
                local tipStr = getlocal("rebelReactor_lb65")
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
            else -- 普通团员退出军团
                local tipStr = getlocal("rebelReactor_lb66")
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
            end
        else -- 不能踢人
            local tipStr = getlocal("rebelReactor_lb67")
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
        end
        return false
    else
        -- 清空自己的协防部队信息
        self:clearHelpOtherTroops()
        return true
    end
end

-- 活动入口的那行描述文字
function defenceEnemyVoApi:getAcDesc()
    local acNowDays = self:getAcNowDays()
    local lbColor = G_ColorWhite
    local desc = getlocal("rebelReactor_desc_1")
    if self:checkInAcWeek() == false then
        desc = getlocal("rebelReactor_desc_2")
    end
    return desc, lbColor
end

-- 判断玩家个人的战斗状态 0 未参加活动（玩家等级不足） 1 抵抗胜利 2 抵抗失败 3 战斗中
function defenceEnemyVoApi:getBattleResultFlag()
    local flag
    if playerVoApi:getPlayerLevel() < self:getConfig("openLv") then -- 玩家等级不足
        flag = 0
    else
        if self:getSelfWinFlag() == 0 then
            flag = 2
        else
            flag = 1
        end
    end
    return flag
end

-- 判断自己的某支部队有没有兵（index是界面里面从上到下排列的下标）
function defenceEnemyVoApi:checkTroopsEmpty(index)
    local empty = true
    if index > self:getSelfMaxTroopsNum() then
        if self:getHelpSelfUid() ~= 0 then
            empty = false
        end
    else
        local fleetIndexTab = G_clone(tankVoApi:getDefenceEnemyFleetIndexTb()) -- 作战部队的排列顺序
        local realIndex = fleetIndexTab[index] -- 对应的是实际设置的第几支部队
        local troops = self:getBattleFleetInfo(realIndex)
        empty = (next(troops) == nil)
    end
    return empty
end

-- 某支部队是否战败 （index是界面里面从上到下排列的下标）
function defenceEnemyVoApi:checkTrooopsIsFailt(index)
    local fleetIndexTab = G_clone(tankVoApi:getDefenceEnemyFleetIndexTb()) -- 作战部队的排列顺序
    local realIndex = fleetIndexTab[index] -- 对应的是实际设置的第几支部队
    local lose = false
    local loseFleetTb = self:getFailtTroopsTb() -- 战败的部队
    if index > self:getSelfMaxTroopsNum() then
        for k, v in pairs(loseFleetTb) do
            if v == index then -- 协防部队战败
                lose = true
                break
            end
        end
    else
        for k, v in pairs(loseFleetTb) do
            if v == realIndex then -- 自己设置的部队战败
                lose = true
                break
            end
        end
    end
    return lose
end

-- 向他人派遣协防部队的数量限制
function defenceEnemyVoApi:getMaxHelpOtherTroops()
    return tonumber(self:getConfig("helpTroopNums"))
end

-- 根据部队相关数据获取部队状态 troopsTb--包含上阵所有部队是否有兵的tb {true||false, true||false, true||false, true||false}  loseTb--战败部队不包括没兵的部队 {1, 3, 4}  orderTb--上阵顺序{3, 2, 1}
-- 0 战败 1 战斗中 2 备战中 3 没部队
-- 前三个参数全传空的话默认取的是自己部队的状态
function defenceEnemyVoApi:getTroopsStatus(troopsTb, loseTb, orderTb, index)
    if troopsTb == nil then
        troopsTb = {
            next(self:getBattleFleetInfo(1)) ~= nil, 
            next(self:getBattleFleetInfo(2)) ~= nil, 
            next(self:getBattleFleetInfo(3)) ~= nil, 
            self:getHelpSelfUid() > 0
        }
    end

    if orderTb == nil then
        orderTb = G_clone(tankVoApi:getDefenceEnemyFleetIndexTb()) -- 作战部队的排列顺序
    end

    if loseTb == nil then
        loseTb = self:getFailtTroopsTb() -- 战败的部队
    end

    local stateTb = {} -- 状态汇总
    local totalTroopNum = 4 -- 参战的部队总数（包括空的）

    local loseTroopNum = #loseTb -- 战败的部队数
    local fightIndex -- 正在战斗的是哪只队伍
    local lastLostIndex -- 最后一支战败的部队

    -- 先把空的部队放进去
    for j = 1, 4 do
        if j <= 3 then -- 自己设置的部队
            local realIndex = orderTb[j]
            if troopsTb[realIndex] == false then
                stateTb[j] = 3
            end
        else -- 协防部队
            if troopsTb[j] == false then
                stateTb[j] = 3
            end
        end

    end

    if loseTroopNum <= 0 then -- 没有战败的部队 （第一支有兵的是正在战斗的）
        for k, v in pairs(orderTb) do
            if troopsTb[v] then
                fightIndex = k
                break
            end
        end
        -- 前三支都没部队的情况
        if fightIndex == nil and troopsTb[4] then
            fightIndex = 4
        end
    elseif loseTb[loseTroopNum] == 4 then -- 最后一支部队是协防部队，并且失败的情况
        stateTb[4] = 0 -- 第四支部队失败
        -- 其他的有部队的都失败
        -- for k1, v1 in pairs(orderTb) do
        --     local realIndex = orderTb[v1]
        --     if troopsTb[realIndex] then
        --         stateTb[k1] = 0
        --     end
        -- end

        for k1, v1 in pairs(orderTb) do
            stateTb[k1] = 0
        end
    else
        -- 战败的部队
        for k, v in pairs(loseTb) do
            local loseIndex = v -- 战败的部队index
            for k1, v1 in pairs(orderTb) do
                if loseIndex == v1 then
                    stateTb[k1] = 0
                    break
                end
            end

            if v == 4 then
                stateTb[4] = 0
            end
        end

        -- 最后一支战败的部队
        local lastLostIndex = loseTb[loseTroopNum]
        local lastLostRealIndex
        

        for i1 = 1, #orderTb do
            if orderTb[i1] == lastLostIndex then
                lastLostRealIndex = i1
                break
            end

        end

        -- 下一支战斗的是哪只队伍
        if lastLostRealIndex then

            for k1 = lastLostRealIndex + 1, #orderTb do
                if orderTb[k1] and troopsTb[orderTb[k1]] then
                    fightIndex = k1
                end
            end
            if fightIndex == nil and troopsTb[4] then -- 前三支都输了，判断协防有没有
                fightIndex = 4
            end
        end
    end

    if fightIndex then
        stateTb[fightIndex] = 1

        if self:getAcOpenFlag() == 0 then
            stateTb[fightIndex] = 2
        end

        if fightIndex < totalTroopNum then -- 剩下的是有兵的备战的
            for k3 = fightIndex + 1, totalTroopNum do
                if k3 == 4 then -- 协防部队
                    if troopsTb[k3] then
                        stateTb[k3] = 2
                    end
                else
                    if troopsTb[orderTb[k3]] then
                        stateTb[k3] = 2
                    end
                end
            end
        end
    end

    if index then
        return stateTb[index]
    end

    return stateTb, fightIndex
end

-- 根据部队状态得到描述文字
function defenceEnemyVoApi:getFleetStateStrByState(state)
    local str = ""
    local lbColor = G_ColorWhite
    if state == 1 then -- 战斗中
        lbColor = ccc3(231, 205, 133)
        str = getlocal("serverwarteam_battleing")
    elseif state == 0 then -- 已战败
        lbColor = G_ColorRed
        str = getlocal("rebelReactor_lb31")
    elseif state == 2 then -- 备战中
        lbColor = G_ColorGreenNew
        str = getlocal("world_war_matchStatus1")
    elseif state == 3 then -- 未设置部队
        str = getlocal("task_tab3_fb_lab14")
    end
    return str,lbColor
end

-- 判断协防部队是否战败
function defenceEnemyVoApi:checkHelpLose(loseTb)
    local lose = false
    for k, v in pairs(loseTb) do
        if v == 4 then
            lose = true
            break
        end
    end
    return lose
end

-- 判断自己的协防部队是否被遣返
function defenceEnemyVoApi:checkIsdeny()
    local denyFlag = false
    local helpOther = defenceEnemyVoApi:helpOtherTroopsCount()
    local isdeny = defenceEnemyVoApi:getIsdeny() -- 被遣返的标识
    if (helpOther <= 0 and isdeny == 1) then
        denyFlag = true
    end
    return denyFlag
end

-- 各支部队的剩余量，剩余的兵量，带兵总数
function defenceEnemyVoApi:setFleetLeftPer(index, tinfo)
    local curTotalFleetNum = 0 -- 当前这支部队剩余的船的数量
    local totalFleetNum = 0 -- 这支部队船的初始总量
    if tinfo then
        local troops = tinfo.troops or {}
        totalFleetNum = tinfo.total or 0
        -- 部队总量
        for m, n in pairs(troops) do
            if n and n[1] and n[2] then
                curTotalFleetNum = curTotalFleetNum + tonumber(n[2])
            end
        end

        local left
        if tinfo.total then
            left = math.min(curTotalFleetNum/tinfo.total, 1)
        end

        -- 当前剩余部队数量
        self.troopLeftPer[index] = left
    end
    self.troopCurTotalNumTb[index] = curTotalFleetNum
    self.troopTotalNumTb[index] = totalFleetNum
end

function defenceEnemyVoApi:getFleetLeftPer(index)
    local allTroopLeftPer = self:getTroopLeftPer()
    if index == 4 then
        return allTroopLeftPer[4]
    elseif index == 5 then
        return allTroopLeftPer[5]
    else
        local fleetIndexTab = G_clone(tankVoApi:getDefenceEnemyFleetIndexTb()) -- 作战部队的排列顺序
        local realIndex = fleetIndexTab[index] -- 对应的是实际设置的第几支部队
        local leftPer = 0
        if allTroopLeftPer[realIndex] then
            leftPer = allTroopLeftPer[realIndex]
        end
        return leftPer
    end
end

-- 某支部队的剩余量（实际设置部队的位置 前1-3支自己设置的部队）
function defenceEnemyVoApi:getRealPosFleetLeftPer(realIndex)
    local leftPer = 0
    local allTroopLeftPer = self:getTroopLeftPer()
    if realIndex then
        if allTroopLeftPer[realIndex] then
            leftPer = allTroopLeftPer[realIndex]
        end
    end
    return leftPer
end

-- 所有个人积分奖励数据
function defenceEnemyVoApi:getAllRewardInfo()
	local tb={}
    local pRewardConfig = self:getCurGroupPRewardConfig()
	for k,v in pairs(pRewardConfig) do
		local cfg=v
		local sortIdx=cfg.index
		local originIndex=cfg.index
		local awardState = self:getPRewardState(k)
		if awardState == 2 then  -- 领完了
			sortIdx=cfg.index+1000
		elseif awardState == 1 then -- 可领奖的
			sortIdx=cfg.index+10
		else -- 其他的
			sortIdx=cfg.index+100
		end
		table.insert(tb, {cfg=cfg, sortIdx=sortIdx, originIndex=originIndex})
	end

	local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end

-- 某项个人积分奖励的领取状态 0 积分不够 1 可领取但是没领取 2 领完了
function defenceEnemyVoApi:getPRewardState(index)
    local getState = 0
    if index then
        local hasGet = self:getAllPReward()[index]
        if hasGet == 1 then
            getState = 2
        else
            local rewardCfg = defenceEnemyVoApi:getCurGroupPRewardConfig(index)
            local needScore = rewardCfg.score
            if self:getPScore() < needScore then -- 积分不足的
                getState = 0
            else
                getState = 1
            end
        end
    end
    return getState
end

-- 判断有没有能领取的个人奖励（返个奖励tb）
function defenceEnemyVoApi:checkHasPReward()
    local rewardGroup = self:getCurRewardGroup()
    local personRewards = self:getConfig("personRewardList")[rewardGroup]
    local rewardTb = {}
    for i=1, #personRewards do
        if self:getPRewardState(i) == 1 then
            local awardCfg = personRewards[i].r
            local tmpTb = FormatItem(awardCfg)
            for k, v in pairs(tmpTb) do
                table.insert(rewardTb, v)
            end
        end
    end
    return rewardTb
end

-- 判断是否可以设置部队
function defenceEnemyVoApi:getIsCanSetFleet(index, layerNum, isShowTip)
    if isShowTip == nil then
        isShowTip = true
    end

    local isEable = true
    local num = 0;
    local type = index + G_troopType_defenceEnemy_troop1 - 1
    for k, v in pairs(tankVoApi:getTanksTbByType(type)) do
        if SizeOfTable(v) == 0 then
            num = num + 1;
        end
    end
    if num == 6 then
        isEable = false
    end
    if isEable == false then
        if isShowTip == true then
            smallDialog:showSure("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dialog_title_prompt"), getlocal("allianceWarNoArmy"), nil, layerNum + 1, nil)
        end
        do return false end
    end
    return true
end

-- 自己是否有协防他人的部队
function defenceEnemyVoApi:helpOtherTroopsCount()
    local count = 0
    -- local helpOtherTroops = defenceEnemyVoApi:getBattleFleetInfo(4)
    -- if next(helpOtherTroops) ~= nil or self:getHelpOtherUid() ~= 0 then
    if self:getHelpOtherUid() ~= 0 then
        count = 1
    end
    return count
end

-- tick
function defenceEnemyVoApi:tick()
end

------------------------- 战报相关 ---------------------
function defenceEnemyVoApi:getFlag()
	return self.getReportFlag
end
function defenceEnemyVoApi:setFlag(flag)
	self.getReportFlag=flag
end

-- 获得所有战报
function defenceEnemyVoApi:getReportList()
	if self.reportList==nil then
		self.reportList={}
	end
	return self.reportList
end

-- 清除战报数据
function defenceEnemyVoApi:clearReport()
	self:deleteAll()
	self.getReportFlag=-1
end

function defenceEnemyVoApi:deleteAll()
	if self.reportList~=nil then
		for k,v in pairs(self.reportList) do
			v=nil
		end
		self.reportList=nil
	end
	self.reportList={}
end

-- 战报数量
function defenceEnemyVoApi:getReportNum()
	local num=0
	local list=self:getReportList()
	if list then
		num=SizeOfTable(list)
	end
	return num
end

-- 得到某封战报
function defenceEnemyVoApi:getReport(rid)
	local list=self:getReportList()
	if list then
		for k,v in pairs(list) do
			if v.rid==rid then
				return v
			end
		end
	end
	return nil
end

-- 格式化战报数据（战报数据加到reportList里面去）
function defenceEnemyVoApi:formatReport(data)
	if data then
		for k,v in pairs(data) do

			local name=playerVoApi:getPlayerName() -- 名字

            local rid=tonumber(v[1]) -- 战报ID
			local uid=v[2] or playerVoApi:getUid() -- uid
            local isVictory=tonumber(v[5]) or 0 -- 胜利标识
            local helperName=self:getHelpSelfName() -- 协防者名字
            local scoreNum=tonumber(v[6]) -- 获得积分
            local troopsPos=tonumber(v[7]) -- 第几支部队
            local time=tonumber(v[8]) or 0 -- 时间

            local isRead=tonumber(v[10]) or 0 -- 是否已读
            local roundNum=tonumber(v[9]) -- 第几波叛军
            local enemyCfg=defenceEnemyVoApi:getRoundConfig(roundNum)
			local enemyName= getlocal("rebelReactor_rebelType_lb"..enemyCfg.bossType) -- 叛军名字
            local enemyLevel=enemyCfg.lv -- 叛军等级

            local ouid = v[3] -- 取决于第四位 如果第四位是1 表示帮助别的玩家uid  如果2表示帮助我的玩家uid
            local rtype = tonumber(v[4]) -- 战报类型 0 个人被打战报 大于0时 1协助别人的战报  2被帮助的战报

            local loseRate = tonumber(v[15]) or 0 -- 损失率

            local sortId = roundNum * 1000
            if rtype == 1 then
                sortId = roundNum * 1000 + 100 + rid
            else
                sortId = roundNum * 1000 + 200 + rid
            end
            
			require "luascript/script/game/gamemodel/defenceEnemy/defenceEnemyReportVo"
            local vo = defenceEnemyReportVo:new()
	        vo:initWithData(rid,tonumber(v.type),uid,name,enemyName,enemyLevel,time,isVictory,isRead,roundNum,troopsPos,helperName,scoreNum,loseRate,rtype,ouid,sortId)
	        table.insert(self.reportList,vo)
		end

        -- 排序（波数越大越靠前， 相同波数我自己防守的在前，协防别人的在后）
		if self.reportList and SizeOfTable(self.reportList)>0 then
	        local function sortAsc(a, b)
				if a and b and a.sortId and b.sortId then
					return a.sortId > b.sortId
				end
			end
			table.sort(self.reportList,sortAsc)
		end
	
		return vo
	end
	return nil
end

-- 删除本次缓存的战报
function defenceEnemyVoApi:deleteLocalReport(rid)
	if self.reportList then
		for k,v in pairs(self.reportList) do
			if v.rid==rid then
				table.remove(self.reportList,k)
			end
		end
	end
end

------------------------- 接口 ------------------------

-- 个人数据初始化
function defenceEnemyVoApi:requestUserData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self.initFlag = true
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:defenceEnemyUserInit(requestCallBack)
end

-- 军团数据初始化
function defenceEnemyVoApi:requestAllianceData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:defenceEnemyAllianceInit(requestCallBack)
end

-- 团长开启抵抗活动
function defenceEnemyVoApi:openEnemyDefence(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_germancard_lb10"), 28)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:defenceEnemyOpen(requestCallBack)
end

-- 领取个人积分奖励
function defenceEnemyVoApi:getPScoreReward(index, callBack)
    -- 没到领奖时间
    -- if self:checkInRewardTime() == false then
    --     smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Hfdz_task_tab2_lb7"), 28)
    --     do return end
    -- end
    -- 积分不足
    local rewardCfg = self:getCurGroupPRewardConfig(index)
    local r = rewardCfg.r
    local needScore = rewardCfg.score
    if self:getPScore() < needScore then -- 积分不足的
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("serverCompetition_box_reward_limit", {needScore}), 28)
        do return end
    end

    -- 没打完不让领
    if self:getDefenceEndFlag() == 0 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_lb88", {needScore}), 28)
        do return end
    end

    -- 领奖
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then

            FormatItem2(r,true,true)
            G_dadian2("defenceEnemy_pReward_"..index,1)-- 打点
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:defenceEnemyGetPersonalScoreAward(index, requestCallBack)
end

-- 领取军团任务奖励
function defenceEnemyVoApi:getAllianceTaskReward(taskIndex, callback)
    -- 没到领奖时间
    -- if self:checkInRewardTime() == false then
    --     smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Hfdz_task_tab2_lb7"), 28)
    --     do return end
    -- end

    -- 没打完不让领
    if self:getDefenceEndFlag() == 0 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_lb88", {needScore}), 28)
        do return end
    end

    local function getCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local taskCfg = self:getTaskCfg(taskIndex)
            local r = taskCfg.r
            FormatItem2(r,true,true)
            G_dadian2("defenceEnemy_getAllianceTaskReward_"..taskIndex,1)-- 打点
            if callback then
                callback()
            end
        end
    end
    socketHelper:defenceEnemyGetAllianceTaskAward(taskIndex, getCallback)
end

-- 一键领取个人积分奖励
function defenceEnemyVoApi:getBatchPScoreReward(callBack)
    -- 没有能领的奖励
    local rewardTb = self:checkHasPReward()
    if SizeOfTable(rewardTb) <= 0 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_lb21"), 28)
        do return end
    end

    -- 没到领奖时间
    -- if self:checkInRewardTime() == false then
    --     smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Hfdz_task_tab2_lb7"), 28)
    --     do return end
    -- end

    -- 没打完不让领
    if self:getDefenceEndFlag() == 0 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_lb88", {needScore}), 28)
        do return end
    end

    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then

            for m,n in pairs(rewardTb) do
                G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
            end
            G_showRewardTip(rewardTb,true)
            -- FormatItem2(sData.data.fgql.reward,true,true)
            -- G_dadian2("defenceEnemy_pReward_"..index,1) -- 打点？？？？
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:defenceEnemyBatchGetPersonalScoreAward(requestCallBack)
end

-- 领取军团积分宝箱奖励
function defenceEnemyVoApi:getBoxReward(boxIndex, callback)
    -- 没到领奖时间
    -- if self:checkInRewardTime() == false then
    --     smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_Hfdz_task_tab2_lb7"), 28)
    --     do return end
    -- end
    
    -- 没打完不让领
    if self:getDefenceEndFlag() == 0 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_lb88", {needScore}), 28)
        do return end
    end

    local rewardCfg = self:getCurGroupARewardConfig(boxIndex)
    local r = rewardCfg.r

    local function getCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            FormatItem2(r,true,true)
            G_dadian2("defenceEnemy_getAllianceBoxReward_"..boxIndex,1)-- 打点
            if callback then
                callback()
            end
        end
    end
    socketHelper:defenceEnemyGetAllianceScoreAward(boxIndex, getCallback)
end

-- 军团排行数据
function defenceEnemyVoApi:getARankData(callBack)
    local function getRankHandler(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.rankdata then
                local rankdata = sData.data.rankdata
                if callBack then
                    callBack(rankdata)
                end
            end
        end
    end
    local openTimes, acNowDays = self:getOpenTimes()
    socketHelper:defenceEnemyGetRankData(openTimes, getRankHandler)
end

-- 拉取战报数据
function defenceEnemyVoApi:getAllReports(callBack)

    -- local flag=self:getFlag()
	-- if flag==-1 then
    if true then
		local function getReportHandler(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
            	if sData.data and sData.data.reports then
            		self:deleteAll()
	        		self:formatReport(sData.data.reports)
					self:setFlag(1)
                    if callBack then
                        callBack()
                    end
				end
	        end
	    end
        local openTimes, acNowDays = self:getOpenTimes()
        socketHelper:defenceEnemyGetReports(openTimes, getReportHandler)
	else
        if callBack then
            callBack()
        end
	end
end

-- 获取某封战报的详细内容
function defenceEnemyVoApi:getReportContent(reportId,callback)
    local function expeditionGetlogContentHandler(fn,data)
		base:cancleWait()
	    local ret,sData=base:checkServerData(data)
	    if ret==true then
	    	if sData.data and sData.data.detail then
	    		local contentData = sData.data.detail
	    		if contentData then
					local reportVo = self:getReport(reportId)
					if reportVo then
						local lostShip={
							attackerLost={},
							defenderLost={}
						}
						local report={}
						local accessory={}
						local hero={{{},0},{{},0}}
						local superEquip = {0,0}
						local plane
                        local userinfo,attackerPic,defenserPic,dmginfo,armor,alienWeapon

                        if contentData[8] then
                            local lostShipTab=contentData[8]
                            --战斗损失
                            
                            if lostShipTab then
                                local attackerLost=lostShipTab.attacker
                                local defenderLost=lostShipTab.defenser
                                if attackerLost then
                                    lostShip.attackerLost=FormatItem({o=attackerLost},false)
                                end
                                if defenderLost then
                                    lostShip.defenderLost=FormatItem({o=defenderLost},false)
                                end
                            end
                        end



                        if contentData[7] and type(contentData[7])=="table" then
                            report=contentData[7]
                        end
                        
						reportVo:initContentWithData(report,lostShip,accessory,hero,superEquip,plane)
						if base.reportOptimizeSwitch == 1 then
				        	reportVo:initWithData2(userinfo,attackerPic,defenserPic,dmginfo)
				        end
				        if callback then
				        	callback(reportVo)
				        end
					end
				end
			end
	    end
	end
	base:setWait()
	socketHelper:defenceEnemyGetlogContent(reportId,expeditionGetlogContentHandler)
end

-- 删除战报
function defenceEnemyVoApi:deleteReport(rid, deleteCallback)
    local function deleteCallback(fn,data)
        if base:checkServerData(data)==true then
            expeditionVoApi:deleteLocalReport(report.rid)
            defenceEnemyVoApi:setFlag(0)
        end
    end
    socketHelper:expeditionDelete(rid,deleteCallback)
end

-- 保存部队阵型
function defenceEnemyVoApi:saveTroopsOrder(orderTb,callback)
    local function saveCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            tankVoApi:setDefenceEnemyFleetIndexTb(orderTb)
            if callback then
                callback()
            end
        end
    end
    socketHelper:defenceEnemySaveTroopsOrder(orderTb,saveCallback)
end

-- 拉取全体军团成员的战斗数据（成员列表）
function defenceEnemyVoApi:getAllianceData(callback)
    local function getCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.list then
            if callback then
                -- 剔除自己的
                local list = sData.data.list
                local tempTb = {}
                for k, v in pairs(list) do
                    if v and v[1] == playerVoApi:getUid() then -- 自己跳过去
                        -- table.remove(list, k, 1)
                        -- break
                    else
                        -- 是否有防守部队
                        local hasHelper = (v[13] ~= 0)

                        -- 部队总数量
                        local totalTroopsNum = 0
                        for i = 1, 3 do
                            if v[i+2] and v[i+2].troops then
                                totalTroopsNum = totalTroopsNum + 1
                            end
                        end
                        if hasHelper then
                            totalTroopsNum = totalTroopsNum + 1
                        end

                        -- 失守部队数量
                        local loseTroopsNum = SizeOfTable(v[8])
                        local leftNum = math.max(0, totalTroopsNum - loseTroopsNum)
                        if v[8][loseTroopNum] == 4 then -- 协防部队失败了
                            leftNum = 0
                        end

                        -- -- 是否失守
                        -- local loseFlag = false
                        -- if leftNum <= 0 and self:getAcOpenFlag() == 1 then
                        --     loseFlag = true
                        -- end

                        -- 是否失守
                        local loseFlag = (v[2] ~= 1)

                        local sortId = 0
                        local sortId1 = 0
                        local sortId2 = 0
                        if loseFlag == true then -- 失败的最靠后
                            sortId1 = 10
                        else -- 没失守的
                            if hasHelper then -- 有驻防的
                                sortId1 = 9
                            else
                                sortId1 = 8
                            end
                            sortId2 = leftNum
                        end

                        sortId = sortId1 * 100 + sortId2 * 10 + k
                        v[14] = sortId

                        table.insert(tempTb, v)
                    end
                end

                -- 战力没对应字段，再说，大概思路如下
                -- sortId = sortId1 * 100 + sortId2 * 10
                -- local function sortFun(a,b)
                --     local powerA = 1
                --     local powerB = 2
                --     local sortIdA = a[14]
                --     local sortIdB = b[14]
                --     if sortIdA == sortIdB then
                --         return powerA > powerB
                --     else
                --         return sortIdA < sortIdB
                --     end
                -- end

                -- 需要排个序
                local function sortFun(a,b)
                    return a[14] < b[14]
                end

                table.sort(tempTb, sortFun)

                callback(tempTb)
            end
        end
    end
    local bid = self:getOpenTimes()
    socketHelper:defenceEnemyGetAllianceData(bid, getCallback)
end

-- 撤回协防部队
function defenceEnemyVoApi:callBackSelfTroops(callback)
    if self:getAcOpenFlag() == 1 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("rebelReactor_lb81"),30)
        do return end
    end

    local function callbackFunc(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            -- 清除自己协防部队的信息
            self:clearHelpOtherTroops()

            if callback then
                callback()
            end
            
        end
    end
    socketHelper:defenceEnemyCallBackTroops(callbackFunc)
end

-- 遣返协防部队
function defenceEnemyVoApi:returnOtherTroops(callback)
    if self:getAcOpenFlag() == 1 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("rebelReactor_lb82"),30)
        do return end
    end

    local function returnCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:defenceEnemyReturnTroops(returnCallback)
end

--查看某人的协防部队
function defenceEnemyVoApi:getOtherHelpTroops(uid, callback)
    local function getCallback(fn,data)
        local ret,sData=base:checkServerData(data, false)
        if ret==true and sData.data.troops then
            if callback then
                callback(sData.data.troops)
            end
        end
    end
    socketHelper:getDefenceEnemyOtherHelpTroops(uid, getCallback)
end

-- 同步部队数据
function defenceEnemyVoApi:refreshTroops(callback)
    local function refreshCallback(fn,data)
        local ret,sData=base:checkServerData(data, false)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:defenceEnemyRefreshTroops(refreshCallback)
end

--------------------------------- 界面 -----------------------------------------------

-- 活动主界面
function defenceEnemyVoApi:showDefenceEnemyMainDialog(layerNum)
    if self:checkIsOpen() == false then -- 开关没开
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("not_open"), 28)
        do return end
    end

    local selfAlliance=allianceVoApi:getSelfAlliance()
    if selfAlliance == nil then -- 没军团
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_tzjw_sub1_tip3"),30)
		do return end
    elseif selfAlliance and selfAlliance.level < self:getAllianceLimitLv() then -- 军团等级不足
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("rebelReactor_acPrompt_1",{self:getAllianceLimitLv()}),30)
		do return end
	end

    if self:checkInAcWeek() == false then -- 不在活动周
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("rebelReactor_lb64"),30)
		do return end
    end

    local function showDialog()
        require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemyMainDialog"
        require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemyTab1"
        require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemyTab2"

        local tabTb = {getlocal("rebelReactor_tab1"),getlocal("rebelReactor_tab2")}
        local td=defenceEnemyMainDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("rebelReactor_title"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    local function requestCallBack()
        showDialog()
    end
    self:requestAllianceData(requestCallBack)
end

-- 战斗报告列表
function defenceEnemyVoApi:showReportListDialog(layerNum)
    -- 没有战报
    if self:getReportNum() <= 0 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_lb23"), 28)
        do return end
    end

    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemyReportDialog"
    local td=defenceEnemyReportDialog:new()
    local dialog=td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("arena_fightRecord"),false,layerNum+1)
    sceneGame:addChild(dialog,layerNum+1)
end

-- 叛军详情界面
function defenceEnemyVoApi:showRebelDetailDialog(nextRoundNum, layerNum)
    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemyRebelDetailSD"
    local td = defenceEnemyRebelDetailSD:new()
    local titleStr = getlocal("rebelReactor_lb5")
    local dialog=td:init("aD_smallBg.png",CCSizeMake(600,680),layerNum+1,titleStr,nextRoundNum,closeCallBack)
    sceneGame:addChild(dialog,layerNum+1)
end

-- 个人奖励弹板
function defenceEnemyVoApi:showPersonalRewardDialog(layerNum, closeCallBack)
    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemyPersonalRewardSD"
    local td = defenceEnemyPersonalRewardSD:new()
    local titleStr = getlocal("allianceDomain_war_reward_2")
    local dialog=td:init("aD_smallBg.png",CCSizeMake(550,750),layerNum+1,titleStr,closeCallBack)
    sceneGame:addChild(dialog,layerNum+1)
end

-- 团长开启活动的提示弹板
function defenceEnemyVoApi:showOpenAcDialog(layerNum, closeCallBack)
    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemyOpenConfirmSD"
    local td = defenceEnemyOpenConfirmSD:new()
    local titleStr = getlocal("rebelReactor_lb4")
    ---- 按钮文字 ----
    local selfAlliance=allianceVoApi:getSelfAlliance()
    local openSt, openEt = self:getOpenTimeStage() -- 活动开启时间段
    local rewardEt = self:getRewardEndTime() -- 领奖结束时间
    local btnStr = getlocal("activity_openyear_fd_open")
    local btnEnabled = true
    if self:getAcOpenFlag() == 0 and base.serverTime <= openEt then -- 正常可开启的状态
        if selfAlliance ~= nil then
            if selfAlliance.role and tonumber(selfAlliance.role)==2 then -- 团长
                btnStr = getlocal("activity_openyear_fd_open")
                btnEnabled = true
            else
                btnStr = getlocal("rebelReactor_lb87")
                btnEnabled = false
            end
        end
    elseif self:checkAllianceInFighting() == true then -- 交战中
        btnEnabled = false
        btnStr = getlocal("serverwar_ongoing")
    elseif (self:getAcOpenFlag() == 0 and base.serverTime > openEt) or self:getDefenceEndFlag() == 1 then -- 结束
        btnEnabled = false
        btnStr = getlocal("activity_heartOfIron_over")
    elseif base.serverTime > rewardEt then -- 领奖期结束
        if selfAlliance ~= nil then
            if selfAlliance.role and tonumber(selfAlliance.role)==2 then -- 团长
                btnStr = getlocal("activity_openyear_fd_open")
                btnEnabled = true
            else
                btnStr = getlocal("rebelReactor_lb87")
                btnEnabled = false
            end
        end
    end
    -------------------
    local dialog=td:init("aD_smallBg.png",CCSizeMake(550,360),layerNum + 1,titleStr,btnStr,btnEnabled,closeCallBack)
    sceneGame:addChild(dialog,layerNum+1)
end

-- 设置部队界面
function defenceEnemyVoApi:showTroopSetDialog(layerNum, refreshFunc)
    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemySetTankDialog"
    local td = defenceEnemySetTankDialog:new(refreshFunc)
    -- local tbArr={getlocal("world_war_sub_title21"),getlocal("world_war_sub_title22"),getlocal("world_war_sub_title23"),getlocal("world_war_sub_title24")}
    -- local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("ac_hglx_lb3"), true, layerNum)
    local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("ac_hglx_lb3"), true, layerNum + 1)
    sceneGame:addChild(dialog, layerNum + 1)
end

-- 协防部队详情弹板（军团其他成员的协防部队详情）
function defenceEnemyVoApi:showHelperTroopsDetailSD(layerNum, dataTb, closeCallBack)
    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemyHelperTroopsDetailSD"
    local td = defenceEnemyHelperTroopsDetailSD:new()
    local titleStr = getlocal("fleet_slot_title")
    local dialog=td:init("aD_smallBg.png",CCSizeMake(600,680),layerNum+1,titleStr,dataTb,closeCallBack)
    sceneGame:addChild(dialog,layerNum+1)
end

-- 军团任务弹板
function defenceEnemyVoApi:showAllianceTaskSD(layerNum, callBackFunc)
    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemyAllianceTaskSD"
    local td = defenceEnemyAllianceTaskSD:new()
    local titleStr = getlocal("rebelReactor_lb44")
    local dialog=td:init("aD_smallBg.png",CCSizeMake(600,680),layerNum+1,titleStr,callBackFunc)
    sceneGame:addChild(dialog,layerNum+1)
end

-- 我的协防（我协防别人的部队）
function defenceEnemyVoApi:showHelpOtherSD(layerNum)
    -- 自己的协防部队被遣返
    if self:checkIsdeny() then
        -- defenceEnemyVoApi:setIsdeny(0)
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_lb94"), 28)
        do return end
    end

    -- 没有派出协防部队
    if self:helpOtherTroopsCount() <= 0 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_lb78"), 28)
        do return end
    end

    -- 协防部队已战败
    local per = self:getFleetLeftPer(5)
    if per and per <= 0 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_lb93"), 28)
        do return end
    end

    local troopsData = self:getBattleFleetInfo(4)
    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemyHelpOtherSD"
    local td = defenceEnemyHelpOtherSD:new()
    local titleStr = getlocal("rebelReactor_lb46")
    local dialog=td:init("aD_smallBg.png",CCSizeMake(600,680),layerNum+1,titleStr,troopsData)
    sceneGame:addChild(dialog,layerNum+1)
end

-- 别人协防我的部队详情弹板
function defenceEnemyVoApi:showHelpSelfSD(layerNum, troopsData, refreshFunc)
    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemyHelpSelfSD"
    local td = defenceEnemyHelpSelfSD:new()
    local titleStr = getlocal("rebelReactor_lb30")
    local dialog=td:init("aD_smallBg.png",CCSizeMake(600,680),layerNum+1,titleStr,troopsData,refreshFunc)
    sceneGame:addChild(dialog,layerNum+1)
end

-- 积分宝箱奖励预览弹板
function defenceEnemyVoApi:openBoxRewardPreviewSD(boxIndex, reward, layerNum, btnStr, btnEnabled, callBack)
    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemyBoxRewardPreviewSD"
	local td=defenceEnemyBoxRewardPreviewSD:new()
	local award = FormatItem(reward,nil,true)
    local dialog=td:init("aD_smallBg.png",CCSizeMake(550,450),false,layerNum + 1,award,btnStr,btnEnabled,boxIndex,callBack)
    sceneGame:addChild(dialog,layerNum + 1)
end

-- 团内数据弹板（排行数据）
function defenceEnemyVoApi:openAllianceRankSD(layerNum, rankData)
    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemyRankSD"
	local td=defenceEnemyRankSD:new()
    local dialog=td:init("aD_smallBg.png",CCSizeMake(600,830),layerNum + 1, rankData)
    sceneGame:addChild(dialog,layerNum + 1)
end

-- 我团列表（小弹板）
function defenceEnemyVoApi:showAllianceListSD(layerNum, sData)
    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemyAllianceListSD"
	local td=defenceEnemyAllianceListSD:new()
    local dialog=td:init("aD_smallBg.png",CCSizeMake(600, 755),layerNum + 1, sData)
    sceneGame:addChild(dialog,layerNum + 1)
end

-- 向他人派遣协防部队的部队设置界面
function defenceEnemyVoApi:showHelpOtherSetTroopsDialog(layerNum, uid, bid, callBack)
    -- 战斗结束了没
    if self:getDefenceEndFlag() == 1 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acOver"), 28)
        do return end
    end

    -- 不能协防自己
    if uid == playerVoApi:getUid() then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_lb77"), 28)
        do return end
    end

    -- 派遣部队数量达到上限了没
    local helpOtherCount = self:helpOtherTroopsCount()
    if helpOtherCount >= self:getMaxHelpOtherTroops() then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_lb71"), 28)
        do return end
    end

    -- 活动没开
    local openSt, openEt = self:getOpenTimeStage()
    if self:getAcOpenFlag() == 0 and base.serverTime >= openEt then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_lb3"), 28)
        do return end
    end

    -- 自己等级不够
    local playerLv = playerVoApi:getPlayerLevel()
    if playerLv < self:getConfig("openLv") then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_lb91", {self:getConfig("openLv")}), 28)
        do return end
    end

    -- 自己没设置部队不能协防别人
    local emptyNum = 0
    local stateTb = self:getTroopsStatus()
    for i = 1, 3 do
        local state = stateTb[i]
        if state == 3 then
            emptyNum = emptyNum + 1
        end
    end
    if emptyNum >= 3 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("rebelReactor_allianceExit_tip5"), 28)
        do return end
    end


    -- 清除自己上次协防别人的部队
    defenceEnemyVoApi:clearHelpOtherTroops()
    

    local function open()
        require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemySetHelpTroopsDialog"
        local td = defenceEnemySetHelpTroopsDialog:new(uid, bid, callBack)
        local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("ac_hglx_lb3"), true, layerNum+1)
        sceneGame:addChild(dialog, layerNum + 1)
    end

    if self.initFlag == false then
        self:requestUserData(open)
    else
        open()
    end

end