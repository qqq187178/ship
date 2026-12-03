tankVoApi={
    allTanks={},  -- 例如: [10001]={34,10,15}  34:该种船总数 10:正在改装的数量 15:损坏的数量
    defenseTanks={{},{},{},{},{},{}}, --[1]={10001,2} 10001:船只id 2:船只数量
    temDefenseTanks={{},{},{},{},{},{}},
    storyTanks={{},{},{},{},{},{}}, --[1]={10001,2} 10001:船只id 2:船只数量
    attackTanks={{},{},{},{},{},{}},
    allianceWarTanks={{},{},{},{},{},{}},
    allianceWarHoldTanks={{},{},{},{},{},{}},
    arenaTanks={{},{},{},{},{},{}}, --竞技场坦克
    
    serverWarTanks1={{},{},{},{},{},{}}, --跨服个人战坦克第一场
    serverWarTanks2={{},{},{},{},{},{}}, --跨服个人战坦克第二场
    serverWarTanks3={{},{},{},{},{},{}}, --跨服个人战坦克第三场
    serverWarTempTanks={{},{},{},{},{},{}}, --个人跨服战当前部队阵型，不保存不变
    serverWarFleetIndexTb={1,2,3},       --跨服个人战部队对应场次关系,{1,3,2}对应第1，3，2部队的顺序

    serverWarTeamTanks={{},{},{},{},{},{}}, --跨服军团战坦克
    serverWarTeamCurTanks={{},{},{},{},{},{}}, --跨服军团战当前部队
    serverWarTeamTempTanks={{},{},{},{},{},{}}, --跨服军团战临时部队

    expeditionTanks={{},{},{},{},{},{}}, --远征攻击坦克
    bossbattleTanks={{},{},{},{},{},{}}, --世界boss
    alienMinesTanks={{},{},{},{},{},{}}, --异星矿场

    worldWarTanks1={{},{},{},{},{},{}}, --世界争霸部队一
    worldWarTanks2={{},{},{},{},{},{}}, --世界争霸部队二
    worldWarTanks3={{},{},{},{},{},{}}, --世界争霸部队三
    worldWarTempTanks={{},{},{},{},{},{}}, --世界争霸当前部队阵型，不保存不变
    worldWarFleetIndexTb={1,2,3},       --部队对应场次关系,{1,3,2}对应第1，3，2部队的顺序

    localWarTanks={{},{},{},{},{},{}},  --区域战部队
    localWarCurTanks={{},{},{},{},{},{}},  --区域战当前战斗的剩余部队
    localWarTempTanks={{},{},{},{},{},{}}, --区域战当前部队阵型，不保存不变

    swAttackTanks={{},{},{},{},{},{}},   --超级武器攻击部队
    swDefenceTanks={{},{},{},{},{},{}},  --超级武器防守部队

    platWarTanks1={{},{},{},{},{},{}}, --平台对战部队一
    platWarTanks2={{},{},{},{},{},{}}, --平台对战部队二
    platWarTanks3={{},{},{},{},{},{}}, --平台对战部队三
    platWarTempTanks={{},{},{},{},{},{}}, --平台对战当前部队阵型，不保存不变
    platWarFleetIndexTb={1,2,3},       --部队对应场次关系,{1,3,2}对应第1，3，2部队的顺序

    defenceEnemyTanks1={{},{},{},{},{},{}}, --抵抗叛军部队一
    defenceEnemyTanks2={{},{},{},{},{},{}}, --抵抗叛军部队二
    defenceEnemyTanks3={{},{},{},{},{},{}}, --抵抗叛军部队三
    defenceEnemyTanks4={{},{},{},{},{},{}}, --抵抗叛军自己协助别人的部队
    defenceEnemyTempTanks={{},{},{},{},{},{}}, -- 抵抗叛军预设部队
    defenceEnemyFleetIndexTb={1,2,3},       --部队对应场次关系,{1,3,2}对应第1，3，2部队的顺序

    serverWarLocalTanks1={{},{},{},{},{},{}},  --群雄争霸预设部队一
    serverWarLocalTanks2={{},{},{},{},{},{}},  --群雄争霸预设部队二
    serverWarLocalTanks3={{},{},{},{},{},{}},  --群雄争霸预设部队三
    serverWarLocalCurTanks1={{},{},{},{},{},{}},  --群雄争霸当前部队一
    serverWarLocalCurTanks2={{},{},{},{},{},{}},  --群雄争霸当前部队二
    serverWarLocalCurTanks3={{},{},{},{},{},{}},  --群雄争霸当前部队三
    serverWarLocalTempTanks={{},{},{},{},{},{}}, --群雄争霸当前预设部队阵型，不保存不变

    newYearBossTanks={{},{},{},{},{},{}},   --除夕活动攻击boss部队

    allianceWar2CurTanks={{},{},{},{},{},{}},  --新军团战当前战斗的剩余部队
    allianceWar2Tanks={{},{},{},{},{},{}},     --新军团战预设部队
    dimensionalWarTanks={{},{},{},{},{},{}},   --异元战场报名部队
    dimensionalWarTempTanks={{},{},{},{},{},{}},   --异元战场临时存储
    allianceWar2TempTanks={{},{},{},{},{},{}}, --新军团战当前部队阵型，不保存不变

    alienWeaponTanks1 = {{},{},{},{},{},{}}, -- 异星武器护航任务部队1
    alienWeaponTanks2 = {{},{},{},{},{},{}}, -- 异星武器护航任务部队2
    alienWeaponTanks3 = {{},{},{},{},{},{}}, -- 异星武器护航任务部队3
    alienWeaponRobTanks = {{},{},{},{},{},{}}, -- 异星武器掠夺部队
    alienWeaponExploreTanks = {{},{},{},{},{},{}}, -- 异星武器探索部队
    alienWeaponTempTanks = {{},{},{},{},{},{}}, -- 异星武器护航任务临时部队

    killRaceTanks = {{},{},{},{},{},{}}, -- 夺海奇兵部队
    showTanks = {}, -- 特殊需求，只显示这里面有的坦克

    oceanExpeditionFleet = {{},{},{},{},{},{}}, -- 远洋出征舰队
    oceanExpeditionTmpFleet={{},{},{},{},{},{}}, -- 远洋出征当前预设部队阵型，不保存不变

    medalTanks={{},{},{},{},{},{}}, --徽章部队
    medalAcTanks={{},{},{},{},{},{}},   --徽章副本活动部队
    ac4thTanks={{},{},{},{},{},{}},   --4周年


    greatRouteFleet = {{},{},{},{},{},{}}, -- 伟大航线舰队

    alienTowerFleet = {{},{},{},{},{},{}}, -- 异能塔舰队 不保存

    championshipWarPersonalTanks={{},{},{},{},{},{}}, --军团锦标赛军团战个人战布置的部队
    championshipWarTanks={{},{},{},{},{},{}}, --军团锦标赛军团战的个人参战部队
    championshipWarTempTanks={{},{},{},{},{},{}}, --军团锦标赛军团战的个人参战部队缓存

    playChallengeTanks={{},{},{},{},{},{}},--47关卡扫荡部队
    playEliteTanks={{},{},{},{},{},{}},--48剧情战役扫荡部队
    playExploreTanks={{},{},{},{},{},{}},--49装备探索扫荡部队
    playMedalTanks={{},{},{},{},{},{}},--50徽章副本扫荡部队
    warDirectFleets={{},{},{},{},{},{}}, -- 53战争指挥部 试炼挑战
    unionDrillDenfenseFleet = {{},{},{},{},{},{}}, --53 联合军演防守部队
    unionDrillAttackFleet = {{},{},{},{},{},{}}, --54 联合军演出征部队
    peakArenaDefenseFleet = {{},{},{},{},{},{}},--55 巅峰竞技场防守部队
    peakArenaAttackFleet = {{},{},{},{},{},{}},--56 巅峰竞技场进攻部队

    otherTankTroops = {}, --58以后的都放这里
    otherTankTempTroops = {}, -- 58以后的临时部队存放

    fleetBuyPool = {}, -- 共用的舰队兑换池，通过type查找
}

function tankVoApi:getOtherWarTempTanks(battleType)
    return self.otherTankTempTroops[battleType] or {{},{},{},{},{},{}}
end
function tankVoApi:setOtherWarTempTanks(battleType,tempTanks)
    self.otherTankTempTroops[battleType]=G_clone(tempTanks)
end

-- 清空临时部队
function tankVoApi:clearOtherWarTempTanks()
    self.otherTankTempTroops={}
end

-- tankInfo={id,num}
function tankVoApi:setTankTroopsByPos(pos, tankInfo, battleType)
    if self.otherTankTroops[battleType]==nil then
        self.otherTankTroops[battleType]={{},{},{},{},{},{}}
    end
    self.otherTankTroops[battleType][pos]=tankInfo
end

function tankVoApi:setTankTroopsByType(battleType, hTb)
    self.otherTankTroops[battleType]=G_clone(hTb)
end

function tankVoApi:getTankTroopsByType(battleType,noCheck)
    local bRet = self.otherTankTroops[battleType] or {{},{},{},{},{},{}}
    -- 海域争霸攻击部队特殊处理，需要加上按时恢复的数量,只有战斗期才会走这段代码，战斗期不能设置部队
    if noCheck ~= true and bRet then
        local flag, numTb
        if battleType == G_FIGHT_TYPE_ServerSea1 and serverSeaWarTeamVoApi:checkIsBattle() == true then
            flag, numTb = serverSeaWarTeamVoApi:checkShowTroopResume(bRet)
        elseif battleType == G_FIGHT_TYPE_kingBattle1 and kingBattleVoApi:checkIsBattle() == true then
            flag, numTb = kingBattleVoApi:checkShowTroopResume(bRet)
        end
        if numTb then
            bRet = G_clone(self.otherTankTroops[battleType])
            for k,v in pairs(bRet) do
                if v[2] and v[2] >= 0 and numTb[k] and numTb[k] >= 0 then
                    -- print("当前数量 恢复数量 == ",v[2],numTb[k],k,battleType)
                    v[2] = v[2] + numTb[k]
                end
            end
        end
    end
    return bRet
end

function tankVoApi:clearOtherTroops(battleType)
    if battleType then
        self.otherTankTroops[battleType] = {{},{},{},{},{},{}}
    else
        self.otherTankTroops = {}
    end
end

--获取所有坦克
function tankVoApi:getAllTanks()
    return self.allTanks
end

-- 把所有坦克数据进行分类，航母等
function tankVoApi:getAllTankTypeAndCoutByBid2(bid)
    local boatTb={{},{},{},{}}
    local tankIdTb,tankLockTb,tankNumTb
    if tonumber(bid)==13 then --  改船厂
        tankIdTb,tankLockTb,tankNumTb=self:getAllUpgradeTankTypeAndCoutByBid(bid)
    else
        tankIdTb,tankLockTb,tankNumTb=self:getAllTankTypeAndCoutByBid(bid)
    end
    
    local warTechShipIdTb = warTechVoApi:getConfig("tankIdTb") -- 天梯科技的几种船

    for k,v in pairs(tankIdTb) do
        local tb={cfg=tankCfg[v], isLock=tankLockTb[k], tankNum=tankNumTb[k]}

        local techUnlock = 0 -- 0 默认已解锁 -1 天梯科技开关没开 -2 对应科技没解锁
        if warTechShipIdTb[tonumber(v)] ~= nil then -- 需要天梯科技解锁的船
            local techId = warTechShipIdTb[tonumber(v)]
            if warTechVoApi:checkOpen(false) == false then
                techUnlock = -1
            elseif warTechVoApi:getTechLv(nil, techId) <= 0 then
                techUnlock = -2
                tb.techUnlock=false
                tb.techId=techId
            end
        end

        local tType=tonumber(tb.cfg.type)
        if techUnlock ~= -1 then
            if tType==1 then
                table.insert(boatTb[1], tb)
            elseif tType==2 then
                table.insert(boatTb[2], tb)
            elseif tType==4 then
                table.insert(boatTb[3], tb)
            elseif tType==8 then
                table.insert(boatTb[4], tb)
            end
        end
    end
    return boatTb
end

--获取所有的坦克类型及数量等信息（生产面板使用）
function tankVoApi:getAllTankTypeAndCoutByBid(bid)
    local bcfg=buildingCfg[6]
    local proSid=Split(bcfg.buildPropSids,",")
    local bvo=buildingVoApi:getBuildiingVoByBId(bid)


    local resultType={} -- 所有坦克的坦克id集合
    local resultLock={} -- 已解锁坦克存储为0，未解锁坦克存储需要的坦克工厂的等级
    local resultCount={} -- 坦克的当前数量
    for kk=1,#proSid do
        if kk%2==0 then
            table.insert(resultType,tonumber(proSid[kk]))
            if bvo.level>=tonumber(proSid[kk-1]) then --已解锁
                 table.insert(resultLock,0)
            else
                 table.insert(resultLock,tonumber(proSid[kk-1]))
            end
            if self.allTanks[tonumber(proSid[kk])]~=nil then
                table.insert(resultCount,self.allTanks[tonumber(proSid[kk])][1])
            else
                table.insert(resultCount,0)
            end
        end
    end
    --[[
    for k,v in pairs(resultType) do
        if v==10035 then
            table.remove(resultType,k)
        end
    end
    ]]
    local unlockTankTb=playerVoApi:getMaxLvByKey("unlockBuildForceIdStr")


    if(unlockTankTb)then
        for i=1,#resultType do
            for k,v in pairs(unlockTankTb) do
                if resultType[i] == v then
                    table.remove(resultType, i)
                    table.remove(resultLock, i)
                end
            end
        end
    end    

    return resultType,resultLock,resultCount
end

--获取所有可以升级的坦克的类型及数量等信息（改装面板使用）
function tankVoApi:getAllUpgradeTankTypeAndCoutByBid(bid)
    local bcfg=buildingCfg[14]
    local proSid=Split(bcfg.buildPropSids,",")
    --local bvo=buildingVoApi:getBuildiingVoByBId(bid)
        local bvos=buildingVoApi:getBuildingVoByBtype(6)
    local bvo
    for k,v in pairs(bvos) do
        if bvo==nil then
            bvo=v
        elseif bvo.level<=v.level then
                bvo=v
            
        end
    end
    
    local resultType={}
    local resultLock={}
    local resultCount={}
    for kk=1,#proSid do
        if kk%2==0 then
            table.insert(resultType,tonumber(proSid[kk]))
            if bvo.level>=tonumber(proSid[kk-1]) then --已解锁
                 table.insert(resultLock,0)
            else
                 table.insert(resultLock,tonumber(proSid[kk-1]))
            end
            if self.allTanks[tonumber(proSid[kk])]~=nil then
                table.insert(resultCount,self.allTanks[tonumber(proSid[kk])][1])
            else
                table.insert(resultCount,0)
            end
        end
    end
    
    local unlockTankTb=playerVoApi:getMaxLvByKey("newTankBuilding")

    if unlockTankTb then
        for i=1,#resultType do
            for k,v in pairs(unlockTankTb) do
                if resultType[i] == v then
                   table.remove(resultType, i)
                   table.remove(resultLock, i)
                end
            end

        end
    end

    return resultType,resultLock,resultCount
end
--检查立即完成(生产面板使用)
function tankVoApi:checkSuperUpgradeBeforeSendServer(bid,slotId)
     local result,reason=true,nil  --reason 1:已经生产完成 2:宝石不足
    --检查生产队列状态
    if tankSlotVoApi:getSlotBySlotid(bid,slotId)==nil then
         result=false
         reason=1
    end
    --检查宝石数量
    local needNems=0
    if result==true then
        local leftT=tankSlotVoApi:getLeftTimeAndTotalTimeBySlotid(bid,slotId)
        needGems= TimeToGems(leftT)
        if needGems>playerVoApi:getGems() then
            result=false
            reason=2
        end
    end
    return result,reason

end
--立即完成(生产面板使用)
function tankVoApi:superProduce(bid,slotId)
   
   
    --local tslot=tankSlotVoApi:getSlotBySlotid(bid,slotId)
    --self:addTank(tslot.itemId,tslot.itemNum)--加入tankVoApi
    --tankSlotVoApi:cancleProduce(bid,slotId)

end
--检查立即完成资源或者队列在是否满足条件（改装面板使用）
function tankVoApi:checkUpgradeReBeforeSendServer(bid,slotId)
     local result,reason=true,nil  --reason 1:已经生产完成 2:宝石不足
    --检查生产队列状态
    if tankUpgradeSlotVoApi:getSlotBySlotid(bid,slotId)==nil then
         result=false
         reason=1
    end
    --检查宝石数量
    local needNems=0
    if result==true then
        local leftT=tankUpgradeSlotVoApi:getLeftTimeAndTotalTimeBySlotid(bid,slotId)
        needGems= TimeToGems(leftT)
        if needGems>playerVoApi:getGems() then
            result=false
            reason=2
        end
    end
    return result,reason

end
--立即完成（改装面板使用）
function tankVoApi:superUpgrade(bid,slotId)
   --[[
    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("promptProduceFinish",{getlocal(tankCfg[tankUpgradeSlotVoApi:getSlotBySlotid(bid,slotId).itemId].name)}),28)
    local tslot=tankUpgradeSlotVoApi:getSlotBySlotid(bid,slotId)
    tankUpgradeSlotVoApi:cancleProduce(bid,slotId)
    ]]
    
end

--取消生产队列（生产面板使用）
function tankVoApi:cancleProduce(bid,slotId)

    tankSlotVoApi:cancleProduce(bid,slotId)
    
end

--取消改造队列（改造面板使用）
function tankVoApi:cancleUpgrade(bid,slotId)
    --[[
    local result,reason=true,nil   --reason  1:已经生产完成
    --检查生产队列状态
    if tankUpgradeSlotVoApi.allSlots[slotId]==nil then
        result=false
        reason=1
    end
        if result==true then
       
    end

    return result,reason]]
    
    tankUpgradeSlotVoApi:cancleProduce(bid,slotId)

end

--检查资源或者队列在是否满足条件(生产面板)
function tankVoApi:checkUpgradeBeforeSendServer(bid,itemId,count)
    local result=true
    local reason --1:资源不足 2:队列不足 4:道具不足

    local buffData = G_findBuffData("b6")
    local rTb={metal=1,oil=2,silicon=3,uranium=4,money=5}
    local addTb=buffData and buffData.rate or {0,0,0,0,0}

    --检查资源
            local needR1=tonumber(tankCfg[itemId].metalConsume)*count*(1-addTb[1])
            local needR2=tonumber(tankCfg[itemId].oilConsume)*count*(1-addTb[2])
            local needR3=tonumber(tankCfg[itemId].siliconConsume)*count*(1-addTb[3])
            local needR4=tonumber(tankCfg[itemId].uraniumConsume)*count*(1-addTb[4])
    if needR1>playerVoApi:getR1() then -- 钢铁
        result=false
        reason=1
    end
    if needR2>playerVoApi:getR2() then -- 铝矿
        result=false
        reason=1
    end
    if needR3>playerVoApi:getR3() then -- 钛矿
        result=false
        reason=1
    end
    if needR4>playerVoApi:getR4() then -- 石油
        result=false
        reason=1
    end
    -- 检查道具消耗
    local needProp = tankCfg[itemId].propConsume
    if type(needProp) == "table" and SizeOfTable(needProp) > 0 then
        local pEnough = true
        for k, v in pairs(needProp) do
            local ownPNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(v[1])))
            if ownPNum < v[2]*count then
                pEnough = false
                do break end
            end
        end
        if pEnough == false then
            result=false
            reason=4
        end
    end
    --检查队列
    if result==true then
        local queueCfg=playerCfg.vipProuceQueue
        local queueNum=Split(queueCfg,",")[playerVoApi:getVipLevel()+1]
        if  SizeOfTable(tankSlotVoApi:getSoltByBid(bid))>=tonumber(queueNum) then
             result=false
             reason=2
        end
    end
    
    return result,reason
    
end

--开始生产坦克   itemId:坦克类型Id  count:数量
function tankVoApi:startProduce(itemId,count)

    tankSlotVoApi:add(itemId,count,base.serverTime,base.serverTime)
    
end

--检查资源或者队列在是否满足条件(改装面板)
function tankVoApi:checkUpgradeResouceBeforeSendServer(bid,itemId,count)
     local result=true
    local reason --1:资源不足 2:队列不足 3:需要的低等级的坦克数量不足

    local buffData = G_findBuffData("b14")
    local rTb={metal=1,oil=2,silicon=3,uranium=4,money=5}
    local addTb=buffData and buffData.rate or {0,0,0,0,0}
    --检查资源
            local needR1=tonumber(tankCfg[itemId].upgradeMetalConsume)*count*(1-addTb[1])
            local needR2=tonumber(tankCfg[itemId].upgradeOilConsume)*count*(1-addTb[2])
            local needR3=tonumber(tankCfg[itemId].upgradeSiliconConsume)*count*(1-addTb[3])
            local needR4=tonumber(tankCfg[itemId].upgradeUraniumConsume)*count*(1-addTb[4])
            local needDT=count --需要的低等级的坦克数量
    if needR1>playerVoApi:getR1() then
        result=false
        reason=1
    end
    if needR2>playerVoApi:getR2() then
        result=false
        reason=1
    end
    if needR3>playerVoApi:getR3() then
        result=false
        reason=1
    end
    if needR4>playerVoApi:getR4() then
        result=false
        reason=1
    end
    
    if self.allTanks[itemId-1]==nil or self.allTanks[itemId-1][1]<needDT then
        result=false
        reason=3
    end

    local needOtherTb=tankCfg[itemId].upgradePropConsume
    if needOtherTb~="" then
        for k, v in pairs(needOtherTb) do
            if bagVoApi:getItemNumId(tonumber(RemoveFirstChar(v[1])))<v[2] then
                result=false
                reason=4
            end
        end
    end

    --检查队列
    if result==true then
        local queueCfg=playerCfg.vipProuceQueue
        local queueNum=Split(queueCfg,",")[playerVoApi:getVipLevel()+1]
        if  SizeOfTable(tankUpgradeSlotVoApi:getSoltByBid(bid))>=tonumber(queueNum) then
             result=false
             reason=2
        end
    end
    
    return result,reason

end
--开始改装坦克   itemId:坦克类型Id  count:数量
function tankVoApi:startUpgrade(itemId,count)
   
    tankUpgradeSlotVoApi:add(itemId,count,base.serverTime,base.serverTime)

end


function tankVoApi:clearTanks()
    for k,v in pairs(self.allTanks) do
         v=nil
    end
    self.allTanks=nil
    self.allTanks={}

end

function tankVoApi:clear()
    -- self:clearTanksTbByType(1)
    -- self:clearTanksTbByType(3)
    -- self:clearTanksTbByType(2)
    self:clearTanks()
    -- self:clearTanksTbByType(5)
    for i=1,53 do
        self:clearTanksTbByType(i)
    end
    self.worldWarTempTanks={}
    self.worldWarFleetIndexTb={1,2,3}
    self.serverWarLocalTempTanks={}
    -- 个人跨服战清除镜像和顺序
    self.serverWarTempTanks={}
    self.serverWarFleetIndexTb={1,2,3}
    -- 新军团战清除镜像
    self.allianceWar2TempTanks={} 
    -- 区域战清除镜像
    self.localWarTempTanks={} 
    -- 异元战场清除镜像
    self.dimensionalWarTempTanks={}
    -- 清理军团跨服战当前部队
    self.serverWarTeamCurTanks={}
    self.serverWarTeamTempTanks={}
    -- 清理异星武器的临时部队
    self.alienWeaponTempTanks = {}
    self.championshipWarTempTanks={}

    self.peakArenaDefenseFleet = {{},{},{},{},{},{}}
    self.peakArenaAttackFleet = {{},{},{},{},{},{}}
    self.otherTankTroops={}

    self:clearPlatWarFleets()
    self:clearDefenceEnemyFleets()

    self.fleetBuyPool = {}
end

--生产完后添加坦克
function tankVoApi:addTank(itemId,count,isRefresh)
    if self.allTanks[itemId]==nil then
         self.allTanks[itemId]={count}
    else
         self.allTanks[itemId][1]=self.allTanks[itemId][1]+count
    end
    -- if(tankCfg[itemId].inWarehouse)then
    --     print("tankVoApi:addTank() ----------")
        -- eventDispatcher:dispatchEvent("tank.addToWarehouse")
    -- end
    if isRefresh==true then
        portScene:initTanks()
    end
end

function tankVoApi:refreshUpgradedTanks(itemId,count)
    if self.allTanks[itemId-1]~=nil then
        if #self.allTanks[itemId-1]>0 then
             self.allTanks[itemId-1][1]=self.allTanks[itemId-1][1]-count
        end
    end
    portScene:initTanks()

end

--改装完后添加添加坦克

function tankVoApi:addUpgradedTank(itemId,count)

    --添加改装后的
    if self.allTanks[itemId+1]==nil then
         self.allTanks[itemId+1]={count}
    else
         self.allTanks[itemId+1][1]=self.allTanks[itemId+1][1]+count
    end
    --if(tankCfg[itemId].inWarehouse)then
        --eventDispatcher:dispatchEvent("tank.addToWarehouse")
    --end
    portScene:initTanks()
end

function tankVoApi:getTankCountByItemId(itemId)
    if self.allTanks[itemId]~=nil then
        return self.allTanks[itemId][1]
    else
        return 0
    end
end
--取改装坦克所需要的资源
function tankVoApi:getUpgradedTankResources(id)
    local r1,r2,r3,r4,UpgradedTime=0,0,0,0,0;
    r1=tonumber(tankCfg[id].upgradeMetalConsume)
    r2=tonumber(tankCfg[id].upgradeOilConsume)
    r3=tonumber(tankCfg[id].upgradeSiliconConsume)
    r4=tonumber(tankCfg[id].upgradeUraniumConsume)
    UpgradedTime=tonumber(tankCfg[id].upgradeTimeConsume)
    
    return r1,r2,r3,r4,UpgradedTime;
end
--取建造坦克所需要的资源
function tankVoApi:getProduceTankResources(id)
    local r1,r2,r3,r4,UpgradedTime=0,0,0,0,0;
    r1=tonumber(tankCfg[id].metalConsume)
    r2=tonumber(tankCfg[id].oilConsume)
    r3=tonumber(tankCfg[id].siliconConsume)
    r4=tonumber(tankCfg[id].uraniumConsume)
    UpgradedTime=tonumber(tankCfg[id].timeConsume)

    return r1,r2,r3,r4,UpgradedTime;
end
--取加成的各项数值攻击血量等
function tankVoApi:getTankAddProperty(id)
    --异星科技属性加成
    --精准,闪避,暴击,装甲,攻击力,生命值,暴击伤害增加,暴击伤害减少,防护,击破,增加技能等级，异星buff增加攻击，异星buff增加血量
    local accurateAlienAdd,avoidAlienAdd,criticalAlienAdd,decriticalAlienAdd,baseAttackAlienAdd,baseLifeAlienAdd,critDmgAlienAdd,decritDmgAlienAdd,armorAlienAdd,penetrateAlienAdd,skillAlienAdd,alienBuffAttackAdd,alienBuffLifeAdd=0,0,0,0,0,0,0,0,0,0,0,0,0
    if base.alien==1 and base.richMineOpen==1 and alienTechVoApi and alienTechVoApi.getAlienAddAttr then
        accurateAlienAdd,avoidAlienAdd,criticalAlienAdd,decriticalAlienAdd,baseAttackAlienAdd,baseLifeAlienAdd,critDmgAlienAdd,decritDmgAlienAdd,armorAlienAdd,penetrateAlienAdd,skillAlienAdd,alienBuffAttackAdd,alienBuffLifeAdd=alienTechVoApi:getAlienAddAttr(id)
    end

    local warTechAddAtk, warTechAddLife = 0, 0
    if warTechVoApi:checkOpen(false) == true then
        local aTb = warTechVoApi:getBaseAttAddTb(id)
        if aTb.dmg then
            warTechAddAtk = aTb.dmg
        end
        if aTb.maxhp then
            warTechAddLife = aTb.maxhp
        end
    end

    local baseAttack=tonumber(tankCfg[id].attack)+baseAttackAlienAdd+warTechAddAtk
    local baseLife=tonumber(tankCfg[id].life)+baseLifeAlienAdd+warTechAddLife

    -- 异星buff增加攻击（百分比，不加载基础攻击力上）
    alienBuffAttackAdd = baseAttack*alienBuffAttackAdd
    -- 异星buff增加血量（百分比，不加载基础血量上）
    alienBuffLifeAdd = baseLife*alienBuffLifeAdd

    local attack,life,accurate,avoid,critical,decritical,armor,penetrate,critDmg,decritDmg,baseAttackAdd,baseLifeAdd,skillAdd=0,0,0,0,0,0,0,0,0,0,0,0,0;
    
    local tankType=tonumber(tankCfg[id].type)
    for sid,sVo in pairs(skillVoApi:getAllSkills()) do
        local flag=false
        for k,v in pairs(sVo.cfg.skillBaseType) do
            if(v==tankType)then
                flag=true
                break
            end
        end
        if(flag)then
            local attributeType=sVo.cfg.attributeType
            local addValue=skillVoApi:getSkillAddPerById(sid)
            if(attributeType==100)then
                attack=addValue*tonumber(baseAttack)
            elseif(attributeType==102)then
                accurate=addValue*100
            elseif(attributeType==103)then
                avoid=addValue*100
            elseif(attributeType==104)then
                critical=addValue*100
            elseif(attributeType==105)then
                decritical=addValue*100
            elseif(attributeType==106)then
                critical=addValue*100
            elseif(attributeType==107)then
                decritical=addValue*100
            elseif(attributeType==108)then
                life=addValue*tonumber(baseLife)
            elseif(attributeType==109)then
            elseif(attributeType==110)then
                critDmg=addValue*100
            elseif(attributeType==111)then
                decritDmg=addValue*100
            elseif(attributeType==201)then
                armor=addValue
            elseif(attributeType==202)then
                penetrate=addValue
            end
        end
    end

    local per=0
    local addPerZ1=0
    local addPerZ2=0
    if tankCfg[id].type=="1" then
        addPerZ1=technologyVoApi:getAddPerById(1)
        addPerZ2=technologyVoApi:getAddPerById(2)
    elseif tankCfg[id].type=="2" then
        addPerZ1=technologyVoApi:getAddPerById(3)
        addPerZ2=technologyVoApi:getAddPerById(4)
        
    elseif tankCfg[id].type=="4" then
        addPerZ1=technologyVoApi:getAddPerById(5)
        addPerZ2=technologyVoApi:getAddPerById(6)

    elseif tankCfg[id].type=="8" then
        addPerZ1=technologyVoApi:getAddPerById(7)
        addPerZ2=technologyVoApi:getAddPerById(8)
    end

    local addNum=0
    local buffData18 = G_findBuffData("b18")
    if buffData18 then
        addNum=buffData18.rate
    end
    addPerZ1=math.floor(addPerZ1*(1+addNum))
    addPerZ2=math.floor(addPerZ2*(1+addNum))
    
    attack=attack + addPerZ1*tonumber(baseAttack)/100
    life=life + addPerZ2*tonumber(baseLife)/100
    
    local alliacnePer1,alliacnePer2,alliacnePer3,alliacnePer4=0,0,0,0
    if allianceSkillVoApi:getSkillLevel(11)>0 then
        alliacnePer1=tonumber(allianceSkillCfg[11]["value"][allianceSkillVoApi:getSkillLevel(11)])
    end
    if allianceSkillVoApi:getSkillLevel(12)>0 then
        alliacnePer2=tonumber(allianceSkillCfg[12]["value"][allianceSkillVoApi:getSkillLevel(12)])
    end
    if allianceSkillVoApi:getSkillLevel(13)>0 then
        alliacnePer3=tonumber(allianceSkillCfg[13]["value"][allianceSkillVoApi:getSkillLevel(13)])
    end
    if allianceSkillVoApi:getSkillLevel(14)>0 then
        alliacnePer4=tonumber(allianceSkillCfg[14]["value"][allianceSkillVoApi:getSkillLevel(14)])
    end

    accurate=accurate+alliacnePer1
    print("军团增加命中：",alliacnePer1)
    avoid=avoid+alliacnePer2
    critical=critical+alliacnePer3
    decritical=decritical+alliacnePer4

    --配件关卡科技和军衔属性加成
    local attackAdd,lifeAdd,accurateAdd,avoidAdd,criticalAdd,decriticalAdd,armorAdd,penetrateAdd,critAccesoryAdd,decritAccesoryAdd=self:getTankAddNum(id,baseAttackAlienAdd+warTechAddAtk,baseLifeAlienAdd+warTechAddLife)
    --print("攻击加成",attackAdd,alienBuffAttackAdd)
    --print("血量加成",lifeAdd,alienBuffLifeAdd)
    attack=attack+attackAdd+alienBuffAttackAdd
    life=life+lifeAdd+alienBuffLifeAdd
    accurate=accurate+accurateAdd+accurateAlienAdd
    avoid=avoid+avoidAdd+avoidAlienAdd
    critical=critical+criticalAdd+criticalAlienAdd

    -- 装甲属性的处理
    decritical=decritical+decriticalAdd+decriticalAlienAdd

    local baseDecritical = tonumber(tankCfg[id].decritical)
    if decritical < 0 then
        if baseDecritical == 0 then
            decritical = math.max(0, decritical)
        else
            decritical = math.max(-1*baseDecritical, decritical)
        end
    end

    local baseCritical = tonumber(tankCfg[id].critical)
    if critical < 0 then
        if baseCritical == 0 then
            critical = math.max(0, critical)
        else
            critical = math.max(-1*baseCritical, critical)
        end
    end

    local baseAvoid = tonumber(tankCfg[id].avoid)
    if avoid < 0 then
        if baseAvoid == 0 then
            avoid = math.max(0, avoid)
        else
            avoid = math.max(-1*baseAvoid, avoid)
        end
    end

    armor=armor+armorAdd+armorAlienAdd
    penetrate=penetrate+penetrateAdd+penetrateAlienAdd
    critDmg=critDmg+critDmgAlienAdd+critAccesoryAdd
    decritDmg=decritDmg+decritDmgAlienAdd+decritAccesoryAdd
    baseAttackAdd=baseAttackAdd+baseAttackAlienAdd+warTechAddAtk
    baseLifeAdd=baseLifeAdd+baseLifeAlienAdd+warTechAddLife
    skillAdd=skillAdd+skillAlienAdd

    return attack,life,accurate,avoid,critical,decritical,armor,penetrate,critDmg,decritDmg,baseAttackAdd,baseLifeAdd,skillAdd;
end

--获取配件关卡科技和军衔对坦克属性加成数据,{攻击，血量，精准，闪避，暴击，装甲，防护，击破}
function tankVoApi:getTankAddNum(id,baseAttackAlienAdd,baseLifeAlienAdd)
    local baseAttack=tonumber(tankCfg[id].attack)
    local baseLife=tonumber(tankCfg[id].life)
    if baseAttackAlienAdd and tonumber(baseAttackAlienAdd) then
        baseAttack=baseAttack+tonumber(baseAttackAlienAdd)
    end
    if baseLifeAlienAdd and tonumber(baseLifeAlienAdd) then
        baseLife=baseLife+tonumber(baseLifeAlienAdd)
    end


    local attackAdd,lifeAdd,accurateAdd,avoidAdd,criticalAdd,decriticalAdd,armorAdd,penetrateAdd,critAccesoryAdd,decritAccesoryAdd=0,0,0,0,0,0,0,0,0,0
    --配件对坦克属性加成数据
    if base.ifAccessoryOpen==1 then
        if id and accessoryVoApi then
            if tankCfg and tankCfg[id] and tankCfg[id].type then
                local equipAddTab=accessoryVoApi:getTankAttAdd(tankCfg[id].type)
                local eAttackAdd=tonumber(equipAddTab[1]) or 0
                local eLifeAdd=tonumber(equipAddTab[2]) or 0
                local eArmorAdd=tonumber(equipAddTab[3]) or 0
                local ePenetrateAdd=tonumber(equipAddTab[4]) or 0
                critAccesoryAdd=tonumber(equipAddTab[5]) or 0
                decritAccesoryAdd=tonumber(equipAddTab[6]) or 0
                eAttackAdd=(eAttackAdd/100)*baseAttack
                eLifeAdd=(eLifeAdd/100)*baseLife
                --保留2位小数
                eAttackAdd=G_keepNumber(eAttackAdd,2)
                eLifeAdd=G_keepNumber(eLifeAdd,2)

                attackAdd=attackAdd+eAttackAdd
                lifeAdd=lifeAdd+eLifeAdd
                armorAdd=armorAdd+eArmorAdd
                penetrateAdd=penetrateAdd+ePenetrateAdd
            end

            -- 配件反应堆属性加成
            if reactorVoApi:isOpen() == true then
                local reactorAtt = reactorVoApi:getFleetAddAtt()
                if reactorAtt.dmg then 
                    attackAdd = attackAdd + baseAttack * reactorAtt.dmg
                end
                if reactorAtt.hp then 
                    lifeAdd = lifeAdd + baseLife * reactorAtt.hp
                end
                if reactorAtt.accuracy then 
                    accurateAdd = accurateAdd + 100 * reactorAtt.accuracy
                end
                if reactorAtt.evade then 
                    avoidAdd = avoidAdd + 100 * reactorAtt.evade
                end
                if reactorAtt.crit then
                    criticalAdd = criticalAdd + 100 * reactorAtt.crit
                end
                if reactorAtt.anticrit then
                    decriticalAdd = decriticalAdd + 100 * reactorAtt.anticrit
                end
                if reactorAtt.arp then
                    penetrateAdd = penetrateAdd + reactorAtt.arp
                end
                if reactorAtt.armor then
                    armorAdd = armorAdd + reactorAtt.armor
                end
                if reactorAtt.critDmg then
                    critAccesoryAdd = critAccesoryAdd + 100 * reactorAtt.critDmg
                end
                if reactorAtt.decritDmg then
                    decritAccesoryAdd= decritAccesoryAdd + 100 * reactorAtt.decritDmg
                end
            end
        end
    end

    --关卡科技对坦克属性加成数据,{资源，攻击，血量，精准，闪避，暴击，装甲}
    if checkPointVoApi then
        local techAddTab=checkPointVoApi:getTechAddNum()
        if techAddTab and SizeOfTable(techAddTab)>0 then
            local techAttackAdd=G_keepNumber((tonumber(techAddTab[2]) or 0)*baseAttack,2)
            local techLifeAdd=G_keepNumber((tonumber(techAddTab[3]) or 0)*baseLife,2)
            local techAccurateAdd=tonumber(techAddTab[4])*100 or 0
            local techAvoidAdd=tonumber(techAddTab[5])*100 or 0
            local techCriticalAdd=tonumber(techAddTab[6])*100 or 0
            local techDeCriticalAdd=tonumber(techAddTab[7])*100 or 0

            attackAdd=attackAdd+techAttackAdd
            lifeAdd=lifeAdd+techLifeAdd
            accurateAdd=accurateAdd+techAccurateAdd
            print("关卡科技增加命中：",techAccurateAdd)
            avoidAdd=avoidAdd+techAvoidAdd
            criticalAdd=criticalAdd+techCriticalAdd
            decriticalAdd=decriticalAdd+techDeCriticalAdd
        end
    end

    --军衔对于属性的加成 
    local rankAttAdd=playerVoApi:getRankAttAdd()
    local rankAttackAdd
    local rankHpAdd
    if(rankAttAdd[1])then
        rankAttackAdd=G_keepNumber(baseAttack*rankAttAdd[1],2)
    else
        rankAttackAdd=0
    end
    if(rankAttAdd[2])then
        rankHpAdd=G_keepNumber(baseLife*rankAttAdd[2],2)
    else
        rankHpAdd=0
    end
    attackAdd=attackAdd+rankAttackAdd
    lifeAdd=lifeAdd+rankHpAdd

    if base.tenderSwitch==1 then
        local tenderAttUp = tenderVoApi:getAttAdd()
        if tenderAttUp.maxhp then
            lifeAdd=lifeAdd+baseLife*tenderAttUp.maxhp
        end
        if tenderAttUp.dmg then
            attackAdd=attackAdd+baseAttack*tenderAttUp.dmg
        end
        if tenderAttUp.accuracy then
            accurateAdd=accurateAdd+100*tenderAttUp.accuracy
        end
        if tenderAttUp.evade then
            avoidAdd=avoidAdd+100*tenderAttUp.evade
        end
        if tenderAttUp.crit then
            criticalAdd=criticalAdd+100*tenderAttUp.crit
        end
        if tenderAttUp.anticrit then
            decriticalAdd=decriticalAdd+100*tenderAttUp.anticrit
        end
        if tenderAttUp.arp then
            penetrateAdd=penetrateAdd+tenderAttUp.arp
        end
        if tenderAttUp.armor then
            armorAdd=armorAdd+tenderAttUp.armor
        end
        if tenderAttUp.critDmg then
            critAccesoryAdd=critAccesoryAdd+100*tenderAttUp.critDmg
        end
        if tenderAttUp.decritDmg then
            decritAccesoryAdd=decritAccesoryAdd+100*tenderAttUp.decritDmg
        end
    end
    --战争塑像的加成
    if base.warStatueSwitch == 1 then
        local battleBuff,skillBuff=warStatueVoApi:getTotalWarStatueAddedBuff()

        if battleBuff.maxhp then
            lifeAdd=lifeAdd+baseLife*battleBuff.maxhp
        end
        if battleBuff.dmg then
            attackAdd=attackAdd+baseAttack*battleBuff.dmg
        end
        if battleBuff.accuracy then
            accurateAdd=accurateAdd+100*battleBuff.accuracy
            -- print("战争塑像增加命中：",battleBuff.accuracy*100)
        end
        if battleBuff.evade then
            avoidAdd=avoidAdd+100*battleBuff.evade
        end
        if battleBuff.crit then
            criticalAdd=criticalAdd+100*battleBuff.crit
        end
    end

    if base.medalSwitch == 1 then--指挥官徽章
        local tankType=tonumber(tankCfg[id].type)
        local attTb = medalVoApi:getEquipedAttr(tankType)
        if attTb[1] then
            attackAdd=attackAdd+baseAttack*attTb[1]
        end
        if attTb[2] then
            lifeAdd=lifeAdd+baseLife*attTb[2]
        end
        if attTb[3] then
            accurateAdd=accurateAdd+100*attTb[3]
        end
        if attTb[4] then
            avoidAdd=avoidAdd+100*attTb[4]
        end
        if attTb[5] then
            criticalAdd=criticalAdd+100*attTb[5]
        end
        if attTb[6] then
            decriticalAdd=decriticalAdd+100*attTb[6]
        end
    end

    -- 异星战略加成
    if alienArmsVoApi:isOpen()==true then
        local fleetType=tonumber(tankCfg[id].type)
        local attTb = alienArmsVoApi:getAddAttByFleetType(id)
        if attTb.dmg then
            attackAdd=attackAdd+baseAttack*attTb.dmg
        end
        if attTb.maxhp then
            lifeAdd=lifeAdd+baseLife*attTb.maxhp
        end
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
        if attTb.critDmg then
            critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
        end
        if attTb.decritDmg then
            decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
        end
    end

    if base.baseSkinSwitch2 == 1 then
        local tankType
        if tankCfg and tankCfg[id] and tankCfg[id].type then
            tankType = tonumber(tankCfg[id].type)
        end
        local attTb = baseSkinVoApi:getTotalBaseAtt(tankType)
        if attTb then
            if attTb.maxhp then
                lifeAdd=lifeAdd+baseLife*attTb.maxhp
            end
            if attTb.dmg then
                attackAdd=attackAdd+baseAttack*attTb.dmg
            end
            if attTb.accuracy then
                accurateAdd=accurateAdd+100*attTb.accuracy
            end
            if attTb.evade then
                avoidAdd=avoidAdd+100*attTb.evade
            end
            if attTb.crit then
                criticalAdd=criticalAdd+100*attTb.crit
            end
            if attTb.anticrit then
                decriticalAdd=decriticalAdd+100*attTb.anticrit
            end
            if attTb.arp then
                penetrateAdd=penetrateAdd+attTb.arp
            end
            if attTb.armor then
                armorAdd=armorAdd+attTb.armor
            end
            if attTb.critDmg then
                critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
            end
            if attTb.decritDmg then
                decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
            end
        end
    end

    if base.baseWallSwitch == 1 then
        local tankType
        if tankCfg and tankCfg[id] and tankCfg[id].type then
            tankType = tonumber(tankCfg[id].type)
        end
        local attTb = baseWallVoApi:getTotalBaseAtt(tankType)
        if attTb then
            if attTb.maxhp then
                lifeAdd=lifeAdd+baseLife*attTb.maxhp
            end
            if attTb.dmg then
                attackAdd=attackAdd+baseAttack*attTb.dmg
            end
            if attTb.accuracy then
                accurateAdd=accurateAdd+100*attTb.accuracy
            end
            if attTb.evade then
                avoidAdd=avoidAdd+100*attTb.evade
            end
            if attTb.crit then
                criticalAdd=criticalAdd+100*attTb.crit
            end
            if attTb.anticrit then
                decriticalAdd=decriticalAdd+100*attTb.anticrit
            end
            if attTb.arp then
                penetrateAdd=penetrateAdd+attTb.arp
            end
            if attTb.armor then
                armorAdd=armorAdd+attTb.armor
            end
            if attTb.critDmg then
                critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
            end
            if attTb.decritDmg then
                decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
            end
        end
    end

    -- 战舰涂装加成
    if boatSkinVoApi:isOpen()==true then
        local attTb = boatSkinVoApi:getAttUpByFleetKey(id)
        if attTb.dmg then
            attackAdd=attackAdd+baseAttack*attTb.dmg
        end
        if attTb.maxhp then
            lifeAdd=lifeAdd+baseLife*attTb.maxhp
        end
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
        if attTb.critDmg then
            critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
        end
        if attTb.decritDmg then
            decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
        end
    end

    if tenderTechVoApi:checkOpen() == true then
        --补给舰科技加成
        local tankType=tonumber(tankCfg[id].type)
        local techAddTb = tenderTechVoApi:getShipAdd(tankType)
        if techAddTb and SizeOfTable(techAddTb) > 0 then
            if techAddTb.dmg then
                attackAdd=attackAdd+baseAttack*techAddTb.dmg
            end
            if techAddTb.maxhp then
                lifeAdd=lifeAdd+baseLife*techAddTb.maxhp
            end
            if techAddTb.accuracy then
                accurateAdd=accurateAdd+100*techAddTb.accuracy
            end
            if techAddTb.evade then
                avoidAdd=avoidAdd+100*techAddTb.evade
            end
            if techAddTb.crit then
                criticalAdd=criticalAdd+100*techAddTb.crit
            end
            if techAddTb.anticrit then
                decriticalAdd=decriticalAdd+100*techAddTb.anticrit
            end
            if techAddTb.arp then
                penetrateAdd=penetrateAdd+techAddTb.arp
            end
            if techAddTb.armor then
                armorAdd=armorAdd+techAddTb.armor
            end
        end
    end
    

    -- 战争指挥部建筑属性加成
    if warDirectorVoApi:isOpen()==true then
        local attTb = warDirectorVoApi:getSystemAddAtt(warDirectorVoApi:getBuildLevel(),true)
        if attTb.dmg then
            attackAdd=attackAdd+baseAttack*attTb.dmg
        end
        if attTb.maxhp then
            lifeAdd=lifeAdd+baseLife*attTb.maxhp
        end
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
        if attTb.critDmg then
            critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
        end
        if attTb.decritDmg then
            decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
        end
    end

    -- 精锐训练场属性加成
    if eliteShipVoApi:isOpen()==true then
        local attTb = eliteShipVoApi:getBuildProperty(nil,nil,"a"..id)
        if attTb.dmg then
            attackAdd=attackAdd+baseAttack*attTb.dmg
        end
        if attTb.maxhp then
            lifeAdd=lifeAdd+baseLife*attTb.maxhp
        end
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
        if attTb.critDmg then
            critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
        end
        if attTb.decritDmg then
            decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
        end
    end

    -- 协同指挥属性加成
    if coordinationCommandVoApi:checkSwitchOpen(false) == true and coordinationCommandVoApi:checkStarCountEnough(false) == true then
        local attrbuteInfo = coordinationCommandVoApi:getMainAttInfo()
        local attTb = attrbuteInfo.cur or {}
        if attTb.dmg then
            attackAdd=attackAdd+baseAttack*attTb.dmg
        end
        if attTb.maxhp then
            lifeAdd=lifeAdd+baseLife*attTb.maxhp
        end
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
        if attTb.critDmg then
            critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
        end
        if attTb.decritDmg then
            decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
        end
    end

    -- 战争传记
    if warTaleVoApi:isOpen() == true then
        local attTb = warTaleVoApi:getSysBuff()

        if attTb.maxhp then
            lifeAdd=lifeAdd+baseLife*attTb.maxhp
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.dmg then
            attackAdd=attackAdd+baseAttack*attTb.dmg
        end
    end

    if dormitoryVoApi:isOpen() == true then
        local tankType=tonumber(tankCfg[id].type)
        local attTb = dormitoryVoApi:getTotalAttr()
        -- print("军旅宿舍能力加成：")
        -- G_dayin(attTb)
        local spAttTb = dormitoryVoApi:getTotalSpAttr()
        if attTb.dmg then
            attackAdd=attackAdd+baseAttack*attTb.dmg
        end
        if attTb.hp then
            lifeAdd=lifeAdd+baseLife*attTb.hp
        end
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
        if attTb.critDmg then
            critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
        end
        if attTb.decritDmg then
            decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
        end
        if spAttTb["t"..tankType] ~= nil then
            local attTb = spAttTb["t"..tankType]
            if attTb.dmg then
                attackAdd=attackAdd+baseAttack*attTb.dmg
            end
            if attTb.hp then
                lifeAdd=lifeAdd+baseLife*attTb.hp
            end
            if attTb.accuracy then
                accurateAdd=accurateAdd+100*attTb.accuracy
            end
            if attTb.evade then
                avoidAdd=avoidAdd+100*attTb.evade
            end
            if attTb.crit then
                criticalAdd=criticalAdd+100*attTb.crit
            end
            if attTb.anticrit then
                decriticalAdd=decriticalAdd+100*attTb.anticrit
            end
            if attTb.arp then
                penetrateAdd=penetrateAdd+attTb.arp
            end
            if attTb.armor then
                armorAdd=armorAdd+attTb.armor
            end
            if attTb.critDmg then
                critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
            end
            if attTb.decritDmg then
                decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
            end
        end
    end

    -- 军装制作技术属性加成
    if armyUniformTechVoApi:checkOpen(false) == true then
        local attTb = armyUniformTechVoApi:getCurAttInfo()
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
    end

    -- 天梯科技属性加成
    if warTechVoApi:checkOpen(false) == true then
        local warTechAttUp = warTechVoApi:getAttTb()
        if warTechAttUp.maxhp then
            lifeAdd=lifeAdd+baseLife*warTechAttUp.maxhp
        end
        if warTechAttUp.dmg then
            attackAdd=attackAdd+baseAttack*warTechAttUp.dmg
        end
        if warTechAttUp.accuracy then
            accurateAdd=accurateAdd+100*warTechAttUp.accuracy
        end
        if warTechAttUp.evade then
            avoidAdd=avoidAdd+100*warTechAttUp.evade
        end
        if warTechAttUp.crit then
            criticalAdd=criticalAdd+100*warTechAttUp.crit
        end
        if warTechAttUp.anticrit then
            decriticalAdd=decriticalAdd+100*warTechAttUp.anticrit
        end
        if warTechAttUp.arp then
            penetrateAdd=penetrateAdd+warTechAttUp.arp
        end
        if warTechAttUp.armor then
            armorAdd=armorAdd+warTechAttUp.armor
        end
    end

    -- 负熵
    if entropyVoApi:checkSwitchOpen() == true then
        local tankType
        if tankCfg and tankCfg[id] and tankCfg[id].type then
            tankType = tonumber(tankCfg[id].type)
        end
        local attTb = entropyVoApi:getTotalAtt(tankType)
        if attTb then
            if attTb.maxhp then
                lifeAdd=lifeAdd+baseLife*attTb.maxhp
            end
            if attTb.dmg then
                attackAdd=attackAdd+baseAttack*attTb.dmg
            end
            if attTb.accuracy then
                accurateAdd=accurateAdd+100*attTb.accuracy
            end
            if attTb.evade then
                avoidAdd=avoidAdd+100*attTb.evade
            end
            if attTb.crit then
                criticalAdd=criticalAdd+100*attTb.crit
            end
            if attTb.anticrit then
                decriticalAdd=decriticalAdd+100*attTb.anticrit
            end
            if attTb.arp then
                penetrateAdd=penetrateAdd+attTb.arp
            end
            if attTb.armor then
                armorAdd=armorAdd+attTb.armor
            end
            if attTb.critDmg then
                critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
            end
            if attTb.decritDmg then
                decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
            end
        end
    end


    -- vip14以上所有舰队属性加成
    local vipAddAttr = playerVoApi:getVipAddAttrForFleet()
    if SizeOfTable(vipAddAttr) > 0 then
        if vipAddAttr.dmg then
            attackAdd = attackAdd + baseAttack * vipAddAttr.dmg
        end
        if vipAddAttr.maxhp then
            lifeAdd = lifeAdd + baseLife * vipAddAttr.maxhp
        end
        if vipAddAttr.arp then
            penetrateAdd = penetrateAdd + vipAddAttr.arp
        end
        if vipAddAttr.armor then
            armorAdd = armorAdd + vipAddAttr.armor
        end
    end

    -- 王者之争科技属性加成
    if kingBattleVoApi:isOpen() == true then
        local attTb = kingBattleVoApi:getTechAddAtt()
        if attTb.dmg then
            attackAdd=attackAdd+baseAttack*attTb.dmg
        end
        if attTb.maxhp then
            lifeAdd=lifeAdd+baseLife*attTb.maxhp
        end
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
        if attTb.critDmg then
            critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
        end
        if attTb.decritDmg then
            decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
        end
    end

    -- 船坞改造厂加成
    if dockRefitVoApi:checkOpen()==true then
        local attTb = dockRefitVoApi:getAllAtt()
        if attTb.dmg then
            attackAdd=attackAdd+baseAttack*attTb.dmg
        end
        if attTb.maxhp then
            lifeAdd=lifeAdd+baseLife*attTb.maxhp
        end
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
        if attTb.critDmg then
            critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
        end
        if attTb.decritDmg then
            decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
        end
    end

    -- 战舰档案加成
    if shipArcVoApi:checkSysOpen() == true then
        local attTb = shipArcVoApi:getShipAttByType(tonumber(tankCfg[id].type), true)
        if attTb.dmg then
            attackAdd=attackAdd+baseAttack*attTb.dmg
        end
        if attTb.hp then
            lifeAdd=lifeAdd+baseLife*attTb.hp
        end
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
        if attTb.critDmg then
            critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
        end
        if attTb.decritDmg then
            decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
        end
    end

    -- 间谍系统
    if spyVoApi:isOpen()==true then
        local attTb = spyVoApi:getSysAtt()
        if attTb.dmg then
            attackAdd=attackAdd+baseAttack*attTb.dmg
        end
        if attTb.maxhp then
            lifeAdd=lifeAdd+baseLife*attTb.maxhp
        end
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
        if attTb.critDmg then
            critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
        end
        if attTb.decritDmg then
            decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
        end
    end

    if baseMoveVoApi:checkOpen() == true then
        local attTb = baseMoveVoApi:getTotalAtt()
        if attTb then
            if attTb.maxhp then
                lifeAdd=lifeAdd+baseLife*attTb.maxhp
            end
            if attTb.dmg then
                attackAdd=attackAdd+baseAttack*attTb.dmg
            end
            if attTb.accuracy then
                accurateAdd=accurateAdd+100*attTb.accuracy
            end
            if attTb.evade then
                avoidAdd=avoidAdd+100*attTb.evade
            end
            if attTb.crit then
                criticalAdd=criticalAdd+100*attTb.crit
            end
            if attTb.anticrit then
                decriticalAdd=decriticalAdd+100*attTb.anticrit
            end
            if attTb.arp then
                penetrateAdd=penetrateAdd+attTb.arp
            end
            if attTb.armor then
                armorAdd=armorAdd+attTb.armor
            end
            if attTb.critDmg then
                critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
            end
            if attTb.decritDmg then
                decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
            end
        end
    end

    -- 深海秘宝
    if relicVoApi:checkOpen()==true then
        local attTb = relicVoApi:getAttByFleetId(id)
        if attTb.dmg then
            attackAdd=attackAdd+baseAttack*attTb.dmg
        end
        if attTb.maxhp then
            lifeAdd=lifeAdd+baseLife*attTb.maxhp
        end
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
        if attTb.critDmg then
            critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
        end
        if attTb.decritDmg then
            decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
        end
    end

    -- 战地孤岛
    if warLandVoApi:checkOpen() == true then
        local tankType
        if tankCfg and tankCfg[id] and tankCfg[id].type then
            tankType = tonumber(tankCfg[id].type)
        end
        local attTb = warLandVoApi:getTotalAtt(tankType)
        if attTb then
            if attTb.maxhp then
                lifeAdd=lifeAdd+baseLife*attTb.maxhp
            end
            if attTb.dmg then
                attackAdd=attackAdd+baseAttack*attTb.dmg
            end
            if attTb.accuracy then
                accurateAdd=accurateAdd+100*attTb.accuracy
            end
            if attTb.evade then
                avoidAdd=avoidAdd+100*attTb.evade
            end
            if attTb.crit then
                criticalAdd=criticalAdd+100*attTb.crit
            end
            if attTb.anticrit then
                decriticalAdd=decriticalAdd+100*attTb.anticrit
            end
            if attTb.arp then
                penetrateAdd=penetrateAdd+attTb.arp
            end
            if attTb.armor then
                armorAdd=armorAdd+attTb.armor
            end
            if attTb.critDmg then
                critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
            end
            if attTb.decritDmg then
                decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
            end
        end
    end

    --b16全体部队增加攻击x%
    local buffNum=G_addBuff("b16") or 0
    attackAdd=attackAdd+baseAttack*buffNum
    --b66全体部队装甲增加x%（基础值+加成1+加成2+……）
    local buffNum=G_addBuff("b66") or 0
    decriticalAdd=decriticalAdd+100*buffNum
    --b67全体部队命中增加x%（基础值+加成1+加成2+……）
    local buffNum=G_addBuff("b67") or 0
    accurateAdd=accurateAdd+100*buffNum
    --b68全体部队暴击增加x%（基础值+加成1+加成2+……）
    local buffNum=G_addBuff("b68") or 0
    criticalAdd=criticalAdd+100*buffNum
    --b69全体部队血量增加x%：公式=基础属性*（1+加成1+加成2……）
    local buffNum=G_addBuff("b69") or 0
    lifeAdd=lifeAdd+baseLife*buffNum

    local buffNum=nil
    -- 1"战列舰",2"潜艇",4"护卫舰",8"航空母舰",
    if tankCfg[id].type=="1" then
        --b70全体战列舰全属性增加x%（六维属性）
        buffNum=G_addBuff("b70")
    elseif tankCfg[id].type=="2" then
        --b71全体潜艇全属性增加x%（六维属性）
        buffNum=G_addBuff("b71")
    elseif tankCfg[id].type=="4" then
        --b72全体护卫舰全属性增加x%（六维属性）
        buffNum=G_addBuff("b72")
    elseif tankCfg[id].type=="8" then
        --b73全体航空母舰全属性增加x%（六维属性）
        buffNum=G_addBuff("b73")
    end
    if buffNum then
        attackAdd=attackAdd+baseAttack*buffNum --攻击
        decriticalAdd=decriticalAdd+100*buffNum --装甲
        accurateAdd=accurateAdd+100*buffNum --命中
        criticalAdd=criticalAdd+100*buffNum --暴击
        lifeAdd=lifeAdd+baseLife*buffNum --血量
        avoidAdd=avoidAdd+100*buffNum --机动
        -- penetrateAdd=penetrateAdd+buffNum --击破
        -- armorAdd=armorAdd+buffNum --防护
    end

     -- 人物形象属性加成
    if armyUniformVoApi then
        local attTb=armyUniformVoApi:getPlayerPhotoAttr(tankCfg[id].type)
        if attTb.dmg then
            attackAdd=attackAdd+baseAttack*attTb.dmg
        end
        if attTb.maxhp then
            lifeAdd=lifeAdd+baseLife*attTb.maxhp
        end
        
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
        if attTb.critDmg then
            critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
        end
        if attTb.decritDmg then
            decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
        end
    end

    -- 名片属性加成
    if playerVoApi:checkCardOpen(false) then
        local attTb = playerVoApi:getCardUseAtt(tankCfg[id].type)
        if attTb.dmg then
            attackAdd=attackAdd+baseAttack*attTb.dmg
        end
        if attTb.maxhp then
            lifeAdd=lifeAdd+baseLife*attTb.maxhp
        end
        
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
        if attTb.critDmg then
            critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
        end
        if attTb.decritDmg then
            decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
        end
    end

    -- b82所有舰队增加击破
    local arpBuff = G_addBuff("b82")
    if arpBuff then
        penetrateAdd = penetrateAdd + arpBuff
    end
    -- b83所有舰队增加防护
    local armorBuff = G_addBuff("b83")
    if armorBuff then
        armorAdd = armorAdd + armorBuff
    end
    -- b84所有舰队增加暴伤
    local critDmgBuff = G_addBuff("b84")
    if critDmgBuff then
        critAccesoryAdd = critAccesoryAdd + 100 * critDmgBuff
    end
    -- b85所有舰队增加韧性
    local decritDmgBuff = G_addBuff("b85")
    if decritDmgBuff then
        decritAccesoryAdd = decritAccesoryAdd + 100 * decritDmgBuff
    end

     --//////////// 【战略中心技能属性】 start
     for i = 1, 2 do
        local scAddValue
        if i == 1 then
            scAddValue = strategyCenterVoApi:getAttributeValue(1)--基础属性
        else
            if tankCfg[id].type == "1" then --坦克
                scAddValue = strategyCenterVoApi:getAttributeValue(4)--坦克属性增加
            elseif tankCfg[id].type == "2" then --歼击车
                scAddValue = strategyCenterVoApi:getAttributeValue(7)--歼击车属性增加
            elseif tankCfg[id].type == "4" then --自行火炮
                scAddValue = strategyCenterVoApi:getAttributeValue(5)--火炮属性增加
            elseif tankCfg[id].type == "8" then --火箭车
                scAddValue = strategyCenterVoApi:getAttributeValue(6)--火箭车属性增加
            end
        end
        if scAddValue then
            if scAddValue["atk"] then --攻击
                if scAddValue["atk"].percent == 1 then
                    attackAdd = attackAdd + baseAttack * (scAddValue["atk"].value or 0)
                else
                    attackAdd = attackAdd + (scAddValue["atk"].value or 0)
                end
            end
            if scAddValue["hp"] then --血量
                if scAddValue["hp"].percent == 1 then
                    lifeAdd = lifeAdd + baseLife * (scAddValue["hp"].value or 0)
                else
                    lifeAdd = lifeAdd + (scAddValue["hp"].value or 0)
                end
            end
            if scAddValue["accuracy"] then --精准
                if scAddValue["accuracy"].percent == 1 then
                    accurateAdd = accurateAdd + (scAddValue["accuracy"].value or 0) * 100
                else
                    accurateAdd = accurateAdd + (scAddValue["accuracy"].value or 0)
                end
            end
            if scAddValue["evade"] then --闪避
                if scAddValue["evade"].percent == 1 then
                    avoidAdd = avoidAdd + (scAddValue["evade"].value or 0) *100
                else
                    avoidAdd = avoidAdd + (scAddValue["evade"].value or 0)
                end
            end
            if scAddValue["crit"] then --暴击
                if scAddValue["crit"].percent == 1 then
                    criticalAdd = criticalAdd + (scAddValue["crit"].value or 0) * 100
                else
                    criticalAdd = criticalAdd + (scAddValue["crit"].value or 0)
                end
            end
            if scAddValue["anticrit"] then --装甲
                if scAddValue["anticrit"].percent == 1 then
                    decriticalAdd = decriticalAdd + (scAddValue["anticrit"].value or 0) * 100
                else
                    decriticalAdd = decriticalAdd + (scAddValue["anticrit"].value or 0)
                end
            end
            if scAddValue["arp"] then --击破
                if scAddValue["arp"].percent == 1 then
                    penetrateAdd = penetrateAdd + penetrateAdd * (scAddValue["arp"].value or 0)
                else
                    penetrateAdd = penetrateAdd + (scAddValue["arp"].value or 0)
                end
            end
            if scAddValue["armor"] then --防护
                if scAddValue["armor"].percent == 1 then
                    armorAdd = armorAdd + armorAdd * (scAddValue["armor"].value or 0)
                else
                    armorAdd = armorAdd + (scAddValue["armor"].value or 0)
                end
            end
            if scAddValue["critDmg"] then --暴伤
                if scAddValue["critDmg"].percent == 1 then
                    critAccesoryAdd = critAccesoryAdd + (scAddValue["critDmg"].value or 0) * 100
                else
                    critAccesoryAdd = critAccesoryAdd + (scAddValue["critDmg"].value or 0)
                end
            end
            if scAddValue["decritDmg"] then --韧性
                if scAddValue["decritDmg"].percent == 1 then
                    decritAccesoryAdd = decritAccesoryAdd + (scAddValue["decritDmg"].value or 0) * 100
                else
                    decritAccesoryAdd = decritAccesoryAdd + (scAddValue["decritDmg"].value or 0)
                end
            end
        end
    end
    --//////////// 【战略中心技能属性】 end


     --舰队编制属性加成
     if shipFormationVoApi and shipFormationVoApi:isOpen2() then
        local attTb=shipFormationVoApi:getShipFormationAttr(tankCfg[id].type)
        if attTb.dmg then
            attackAdd=attackAdd+baseAttack*attTb.dmg
        end
        if attTb.maxhp then
            lifeAdd=lifeAdd+baseLife*attTb.maxhp
        end
        
        if attTb.accuracy then
            accurateAdd=accurateAdd+100*attTb.accuracy
        end
        if attTb.evade then
            avoidAdd=avoidAdd+100*attTb.evade
        end
        if attTb.crit then
            criticalAdd=criticalAdd+100*attTb.crit
        end
        if attTb.anticrit then
            decriticalAdd=decriticalAdd+100*attTb.anticrit
        end
        if attTb.arp then
            penetrateAdd=penetrateAdd+attTb.arp
        end
        if attTb.armor then
            armorAdd=armorAdd+attTb.armor
        end
        if attTb.critDmg then
            critAccesoryAdd=critAccesoryAdd+100*attTb.critDmg
        end
        if attTb.decritDmg then
            decritAccesoryAdd=decritAccesoryAdd+100*attTb.decritDmg
        end
    end

    attackAdd = tonumber(string.format("%.3f", attackAdd))
    lifeAdd = tonumber(string.format("%.3f", lifeAdd))

    local function checkZero(key, value)
        local baseValue=tonumber(tankCfg[id][key] or 0)*-1
        if key == "decritical" or key == "critical" then
            return value
        else
            return value>baseValue and value or baseValue
        end
    end
    print("add #8888# ===",attackAdd,lifeAdd,accurateAdd,avoidAdd,criticalAdd,decriticalAdd,armorAdd,penetrateAdd,critAccesoryAdd,decritAccesoryAdd)

    return checkZero("attack", attackAdd),checkZero("life", lifeAdd),checkZero("accurate", accurateAdd),checkZero("avoid", avoidAdd),checkZero("critical", criticalAdd),checkZero("decritical", decriticalAdd),checkZero("armor", armorAdd),checkZero("penetrate", penetrateAdd),checkZero("critAccesory", critAccesoryAdd),checkZero("decritAccesory", decritAccesoryAdd)
end


--取所有现在拥有的坦克按从牛逼到二逼的顺序排列(不包含已经出征的坦克)
function tankVoApi:getAllTanksInByType(type)
    local tankTb={}
    --type 1:进攻坦克 2:关卡坦克 3:防守坦克 4:军团战 5:竞技场 7,8,9:跨服个人战第1,2,3场 12:世界boss，13，14，15：世界争霸部队1，2，3
    if type==1 then
        tankTb=self.attackTanks
    elseif type==2 then
        tankTb=self.storyTanks
    elseif type==3 then
        tankTb=self.defenseTanks
    elseif type==4 then
        tankTb=self.allianceWarTanks
    elseif type==5 then
        tankTb=self.arenaTanks
    elseif type==12 then
        tankTb=self.bossbattleTanks
    elseif type==7 then
        tankTb=self.serverWarTanks1
    elseif type==8 then
        tankTb=self.serverWarTanks2
    elseif type==9 then
        tankTb=self.serverWarTanks3
    elseif type==10 then
        tankTb=self.serverWarTeamTanks
    elseif type==11 then
        tankTb=self.expeditionTanks
    elseif type==13 then
        tankTb=self.worldWarTanks1
    elseif type==14 then
        tankTb=self.worldWarTanks2
    elseif type==15 then
        tankTb=self.worldWarTanks3
    elseif type==16 then
        tankTb=self.alienMinesTanks
    elseif type==17 then
        tankTb=self.localWarTanks
    elseif type==18 then
        tankTb=self.localWarCurTanks
    elseif type==19 then
        tankTb=self.swAttackTanks
    elseif type==20 then
        tankTb=self.swDefenceTanks
    elseif type==24 then
        tankTb=self.serverWarLocalTanks1
    elseif type==25 then
        tankTb=self.serverWarLocalTanks2
    elseif type==26 then
        tankTb=self.serverWarLocalTanks3
    elseif type==27 then
        tankTb=self.serverWarLocalCurTanks1
    elseif type==28 then
        tankTb=self.serverWarLocalCurTanks2
    elseif type==29 then
        tankTb=self.serverWarLocalCurTanks3
    elseif type==30 then
        tankTb=self.newYearBossTanks
    elseif type==31 then
        tankTb=self.allianceWar2CurTanks
    elseif type==32 then
        tankTb=self.allianceWar2Tanks
    elseif type==33 then
        tankTb=self.dimensionalWarTanks
    elseif type==34 then
        tankTb=self.serverWarTeamCurTanks
    elseif type==35 then
        tankTb=self.alienWeaponTanks1
    elseif type==36 then
        tankTb=self.alienWeaponTanks2
    elseif type==37 then
        tankTb=self.alienWeaponTanks3
    elseif type==38 then
        tankTb=self.alienWeaponRobTanks
    elseif type==39 then
        tankTb=self.alienWeaponExploreTanks
    elseif type==40 then
        tankTb=self.killRaceTanks
    elseif type==100 then
        tankTb=self.showTanks
    elseif type==41 then
        tankTb=self.oceanExpeditionFleet
    elseif type==42 then
        tankTb=self.medalTanks
    elseif type==43 then
        tankTb=self.greatRouteFleet
    elseif type==44 then
        tankTb=self.alienTowerFleet
    elseif type==45 then
        tankTb=self.championshipWarPersonalTanks
    elseif type==46 then
        tankTb=self.championshipWarTanks
    elseif type==47 then
        tankTb=self.playChallengeTanks
    elseif type==48 then
        tankTb=self.playEliteTanks
    elseif type==49 then
        tankTb=self.playExploreTanks
    elseif type==50 then
        tankTb=self.playMedalTanks
    elseif type==51 then
        tankTb=self.medalAcTanks
    elseif type==G_FIGHT_TYPE_4TH then
        tankTb=self.ac4thTanks
    elseif type==G_warDirector_fleetType then
        tankTb=self.warDirectFleets
    elseif type==G_troopType_unionDrill1 then
        tankTb=self.unionDrillDenfenseFleet
    elseif type==G_troopType_unionDrill2 then
        tankTb=self.unionDrillAttackFleet
    elseif type==G_troopType_peakArena1 then
        tankTb=self.peakArenaDefenseFleet
    elseif type==G_troopType_peakArena2 then
        tankTb=self.peakArenaAttackFleet
    elseif type==G_troopType_platWarTroop1 then
        tankTb=self.platWarTanks1
    elseif type==G_troopType_platWarTroop2 then
        tankTb=self.platWarTanks2
    elseif type==G_troopType_platWarTroop3 then
        tankTb=self.platWarTanks3
    elseif type==G_troopType_defenceEnemy_troop1 then
        tankTb=self.defenceEnemyTanks1
    elseif type==G_troopType_defenceEnemy_troop2 then
        tankTb=self.defenceEnemyTanks2
    elseif type==G_troopType_defenceEnemy_troop3 then
        tankTb=self.defenceEnemyTanks3
    elseif type==G_troopType_defenceEnemy_troop4 then
        tankTb=self.defenceEnemyTanks4
    elseif G_checkAutoType(type) then
        tankTb=self:getTankTroopsByType(type)
    end

    
    local tab={}
    local num=0;

    if type==11 then
        local tTb = G_clone(self.allTanks)
        for k,v in pairs(tTb) do
            num=v[1]
            local tb1,tb2=expeditionVoApi:getDeadTank()
            local dnum=tb2["a"..k]
            if dnum~=nil then
                v[1]=v[1]-dnum
                if v[1]<0 then
                    v[1]=0
                end
            end
        end


        for k,v in pairs(tTb) do
             if #tankTb~=0 then
                num=v[1];
                for i,j in pairs(tankTb) do
                    if j[1]==k then
                        num=num-j[2]
                    end
                end
                if num~=0 then
                    tab[k]={num}
                end
            else
                tab[k]=v
            end
      
        end
    elseif type==G_troopType_defenceEnemy_troop1 or type==G_troopType_defenceEnemy_troop2 or type==G_troopType_defenceEnemy_troop3 or type==G_troopType_defenceEnemy_troop4 then
        local tTempTanks=self:getDefenceEnemyTempTanks()
        -- 上次设置部队剩余的船
        local temTanksAll = G_clone(defenceEnemyVoApi:getAllFreeShip())
        local tb={}
        for k1,v1 in pairs(temTanksAll) do
            local tankid = tonumber(RemoveFirstChar(k1))
            if v1~=0 then
                tb[tankid]={v1}
            end
        end
        local allTb = tb
        
        if tTempTanks then
            temTanks=tb
            for k,v in pairs(tTempTanks) do
                if v and v[1] and v[2] then
                    local tid=v[1]
                    local num=tonumber(v[2]) or 0
                    if allTb[tid] then
                        if allTb[tid][1] then
                            allTb[tid][1]=allTb[tid][1]+num
                        else
                            allTb[tid][1]=num
                        end
                    else
                        allTb[tid]={num}
                    end
                end
            end
        end
        for k,v in pairs(allTb) do
            local num=v[1]
            if #tankTb~=0 then
                for i,j in pairs(tankTb) do
                    if j[1]==k then
                        num=num-j[2]
                    end
                end
                if num~=0 then
                    tab[k]={num}
                end
            else
                tab[k]={num}
            end
        end
    elseif type==7 or type==8 or type==9 or type==13 or type==14 or type==15 or type==24 or type==25 or type==26 or type==46 or type==G_troopType_platWarTroop1 or type==G_troopType_platWarTroop2 or type==G_troopType_platWarTroop3 then
        local tTempTanks
        local rate=1
        if type==7 or type==8 or type==9 then
            tTempTanks=self:getServerWarTempTanks()
            if serverWarPersonalCfg and serverWarPersonalCfg.tankeTransRate then
                rate=serverWarPersonalCfg.tankeTransRate
            end
        elseif type==13 or type==14 or type==15 then
            tTempTanks=self:getWorldWarTempTanks()
            if worldWarCfg and worldWarCfg.tankeTransRate then
                rate=worldWarCfg.tankeTransRate
            end
        elseif type==24 or type==25 or type==26 then
            tTempTanks=self:getServerWarLocalTempTanks()
            if serverWarLocalCfg and serverWarLocalCfg.tankeTransRate then
                rate=serverWarLocalCfg.tankeTransRate
            end
        elseif type==46 then --军团锦标赛军团战个人设置部队
            tTempTanks=self.championshipWarTempTanks
            if championshipWarVoApi then
                local warCfg=championshipWarVoApi:getWarCfg()
                if warCfg and warCfg.tankeTransRate then
                    rate=warCfg.tankeTransRate
                end
            end
        elseif type==G_troopType_platWarTroop1 or type==G_troopType_platWarTroop2 or type==G_troopType_platWarTroop3 then
            tTempTanks=self:getPlatWarTempTanks()
            if platWarCfg and platWarCfg.tankeTransRate then
                rate=platWarCfg.tankeTransRate
            end
        end
        local allTb = G_clone(self.allTanks)
        for k,v in pairs(allTb) do
            v[1]=v[1]*rate
        end
        if tTempTanks then
            for k,v in pairs(tTempTanks) do
                if v and v[1] and v[2] then
                    local tid=v[1]
                    local num=tonumber(v[2]) or 0
                    if allTb[tid] then
                        if allTb[tid][1] then
                            allTb[tid][1]=allTb[tid][1]+num
                        else
                            allTb[tid][1]=num
                        end
                    else
                        allTb[tid]={num}
                    end
                end
            end
        end
        for k,v in pairs(allTb) do
            num=v[1]
            if #tankTb~=0 then
                for i,j in pairs(tankTb) do
                    if j[1]==k then
                        -- num=num-math.ceil(j[2]/rate)*rate
                        num=num-j[2]
                    end
                end
                if num~=0 then
                    tab[k]={num}
                end
            else
                tab[k]={num}
            end
        end
    elseif type==17 or type==32 or type== 33 or type==10 or type==41 or (type==G_FIGHT_TYPE_ServerSea1 and serverSeaWarTeamVoApi:checkRate()) or type==G_FIGHT_TYPE_ServerSea2 or (type==G_FIGHT_TYPE_kingBattle1 and kingBattleVoApi:checkRate()) or type==G_FIGHT_TYPE_kingBattle2 or type == G_FIGHT_TYPE_narrowBattle or type==G_FIGHT_TYPE_hhzf1 or type==G_FIGHT_TYPE_hhzf2 or type==G_FIGHT_TYPE_hhzf3 or type==G_FIGHT_TYPE_hhzfb1 or type==G_FIGHT_TYPE_hhzfb2 or type==G_FIGHT_TYPE_hhzfb3 then
        local allTb = G_clone(self.allTanks)
        local tTempTanks
        local rate=1
        if type==17 then
            tTempTanks=self:getLocalWarTempTanks()
            if localWarCfg and localWarCfg.tankeTransRate then
                rate=localWarCfg.tankeTransRate
            end
        elseif type==32 then
            tTempTanks=self:getAllianceWar2TempTanks()
            if allianceWar2Cfg and allianceWar2Cfg.tankeTransRate then
                rate=allianceWar2Cfg.tankeTransRate
            end
        elseif type==33 then
            tTempTanks=self:getDimensionalWarTempTanks()
            if userWarCfg and userWarCfg.tankeTransRate then
                rate=userWarCfg.tankeTransRate
            end
        elseif type==10 then
            tTempTanks=self:getServerWarTeamTempTanks()
            if serverWarTeamCfg and serverWarTeamCfg.tankeTransRate then
                rate=tonumber(serverWarTeamCfg.tankeTransRate)
            end
        elseif type==41 then
            tTempTanks=self:getOceanExpeditionTmpFleets()
            if oceanExpeditionCfg and oceanExpeditionCfg.ratio then
                rate=oceanExpeditionCfg.ratio
            end
        elseif type==G_FIGHT_TYPE_ServerSea1 or type==G_FIGHT_TYPE_ServerSea2 then
            tTempTanks=tankVoApi:getOtherWarTempTanks(type)
            rate = type==G_FIGHT_TYPE_ServerSea1 and serverSeaWarTeamVoApi:getCfg("exchangeATroops") or serverSeaWarTeamVoApi:getCfg("exchangeTroops")
        elseif type==G_FIGHT_TYPE_kingBattle1 or type==G_FIGHT_TYPE_kingBattle2 then
            tTempTanks=tankVoApi:getOtherWarTempTanks(type)
            rate = type==G_FIGHT_TYPE_kingBattle1 and kingBattleVoApi:getCfg("exchangeATroops") or kingBattleVoApi:getCfg("exchangeTroops")
        elseif type==G_FIGHT_TYPE_narrowBattle then
            tTempTanks=tankVoApi:getOtherWarTempTanks(type)
            rate = narrowBattleVoApi:getCfg("exchangeRate")
        end
        for k,v in pairs(allTb) do
            v[1]=v[1]*rate
        end
        if type == G_FIGHT_TYPE_ServerSea1 or type==G_FIGHT_TYPE_ServerSea2 then
            allTb = serverSeaWarTeamVoApi:fleetFilter(allTb,type)
        elseif type == G_FIGHT_TYPE_kingBattle1 or type==G_FIGHT_TYPE_kingBattle2 then
            allTb = kingBattleVoApi:fleetFilter(allTb,type)
        elseif type == G_FIGHT_TYPE_narrowBattle then
            allTb = narrowBattleVoApi:fleetFilter(allTb,type)
        elseif type==G_FIGHT_TYPE_hhzf1 or type==G_FIGHT_TYPE_hhzf2 or type==G_FIGHT_TYPE_hhzf3 then
            local vo = acHhzfVoApi:getAcVo()
            local cfg = acHhzfVoApi:getCfg()
            allTb = acHhzfVoApi:fleetFilter(allTb, cfg.troopLevel)
            rate = cfg.exchangeRate or 1
            tTempTanks=tankVoApi:getOtherWarTempTanks(type)
            for k,v in pairs(allTb) do
                v[1]=v[1]*rate
            end
        elseif type==G_FIGHT_TYPE_hhzfb1 or type==G_FIGHT_TYPE_hhzfb2 or type==G_FIGHT_TYPE_hhzfb3 then
            local vo = acHhzfVoApi:getAcVo()
            local cfg = acHhzfVoApi:getCfg()
            allTb = {}
            for k,v in pairs(vo.troops) do
                allTb[tonumber(RemoveFirstChar(k))] = {tonumber(v)}
            end
            tTempTanks=tankVoApi:getOtherWarTempTanks(type)
        end
        
        if tTempTanks then
            for k,v in pairs(tTempTanks) do
                if v and v[1] and v[2] then
                    local tid=v[1]
                    local num=tonumber(v[2]) or 0
                    if allTb[tid] then
                        if allTb[tid][1] then
                            allTb[tid][1]=allTb[tid][1]+num
                        else
                            allTb[tid][1]=num
                        end
                    else
                        allTb[tid]={num}
                    end
                end
            end
        end
        
        for k,v in pairs(allTb) do
            num=v[1]
            if #tankTb~=0 then
                for i,j in pairs(tankTb) do
                    if j[1]==k then
                        -- num=num-math.ceil(j[2]/rate)*rate
                        num=num-j[2]
                    end
                end
                if num~=0 then
                    tab[k]={num}
                end
            else
                tab[k]={num}
            end
        end
    elseif type==100 then
        for k,v in pairs(self.allTanks) do
            if #tankTb~=0 then
                num=v[1];
                for i,j in pairs(tankTb) do
                    if tonumber(j)==tonumber(k) and num~=0 then
                        tab[k]={num}
                    end
                end
            end
        end
    else

        local tmpAllFleets = self.allTanks --- 注意！！！！修改tmpAllFleets之前需要G_clone一下，否则就是直接修改self.allTanks，玩家的船数量会错乱
        -- 联合军演使用独立战舰池(副本开始时，copy一份所有战舰的镜像)
        if type==G_troopType_unionDrill1 or type==G_troopType_unionDrill2 then
            tmpAllFleets = unionDrillVoApi:getAllMyFleets()
        end

        -- 资源战，减去排除的3个队列的船
        if type==G_FIGHT_TYPE_rewourceWar1 or type==G_FIGHT_TYPE_rewourceWar2 or type==G_FIGHT_TYPE_rewourceWar3 then
            local tTempTanks1=self:getTankTroopsByType(G_FIGHT_TYPE_rewourceWar1)
            local tTempTanks2=self:getTankTroopsByType(G_FIGHT_TYPE_rewourceWar2)
            local tTempTanks3=self:getTankTroopsByType(G_FIGHT_TYPE_rewourceWar3)

            local function delTroops(tanks)
                for k,v in pairs(tmpAllFleets) do
                    for m,n in pairs(tanks) do
                        if "a"..k==n[1] then
                            tmpAllFleets[k][1]=math.max(v[1]-n[2], 0)
                        end
                    end
                end
            end
            delTroops(tTempTanks1)
            delTroops(tTempTanks2)
            delTroops(tTempTanks3)
        end

        -- 三支部队不能重复使用的情况，需要扣除掉已经上阵的部队
        --- 注意！！！！修改tmpAllFleets之前需要G_clone一下，否则就是直接修改self.allTanks，玩家的船数量会错乱
        tmpAllFleets = self:getCanUseTroop(type, tmpAllFleets)

        for k,v in pairs(tmpAllFleets) do
        
            if #tankTb~=0 then
                num=v[1];
                for i,j in pairs(tankTb) do
                    if j[1]==k then
                        num=num-j[2]
                    end
                end
                if num~=0 then
                    tab[k]={num}
                end
            else
                tab[k]=v
            end
        end
    end

    
    
        
    local keyTb={}
    local keyTb2={}
    for k,v in pairs(tab) do
        table.insert(keyTb,{key=k})
    
    end
    local bcfg=buildingCfg[6]
    local proSid=Split(bcfg.buildPropSids,",")
    local resultType={}
    for kk=1,#proSid do
        if kk%2==0 then
            table.insert(resultType,tonumber(proSid[kk]))
        end
    end
    for kk=1,#playerCfg.addedTanks do
        table.insert(resultType,tonumber(playerCfg.addedTanks[kk]))
    end

    for kk=#resultType,1,-1 do
        
        for k,v in pairs(keyTb) do
            if tonumber(resultType[kk])==v.key and tab[v.key][1]>0 then
                local sortId=tonumber(tankCfg[v.key].sortId)
                table.insert(keyTb2,{v,sortId})
            end
        end
    end

    --按sortId排序
    local sortTb=function(a,b)
        return a[2]>b[2]
    end
    table.sort(keyTb2,sortTb)
    local tempTb={}
    for k,v in pairs(keyTb2) do
        table.insert(tempTb,v[1])
    end


    return tempTb,tab

end

--取出坦克载重量
function tankVoApi:getAttackTanksCarryResource(tankTb)
    local carryResource=0
    if SizeOfTable(tankTb)>0 then

        local fleetTypeAdd = {} -- 按战舰类型加成
        if dockRefitVoApi:checkOpen() then
            fleetTypeAdd = dockRefitVoApi:getTroopCarryAddBuff()
        end

        for k,v in pairs(tankTb) do
            if v~=nil and SizeOfTable(v)>0 then
                local perCarry = tonumber(tankCfg[v[1]].carryResource)

                -- 军团技能加成(独立加成)
                local perAllianceSkill = 0
                local allianceDomainBuff = allianceDomainVoApi:getCapacityBuff()
                if allianceSkillVoApi:getSkillLevel(5)>0 then
                    perAllianceSkill = tonumber(allianceSkillCfg[5]["capacityValue"][allianceSkillVoApi:getSkillLevel(5)])
                end
                perCarry=perCarry*((100+perAllianceSkill)/100 + allianceDomainBuff)

                -- 累积加成
                local addPercent = 0
                -- 个人技能加成
                local skillAdd=skillVoApi:getSkillAddPerById("s202")
                if skillAdd and skillAdd > 0 then
                    addPercent = addPercent + skillAdd
                end

                -- 战争塑像的加成
                local tmp,skillBuff=warStatueVoApi:getTotalWarStatueAddedBuff("capacityBonus")
                if skillBuff and skillBuff.capacityBonus and skillBuff.capacityBonus > 0 then
                    addPercent = addPercent + skillBuff.capacityBonus
                end

                -- 基地皮肤加成
                if base.baseSkinSwitch2 == 1 then
                    local buffValue = baseSkinVoApi:getBuffValueByKey("capacityBonus")
                    if buffValue and buffValue > 0 then
                        addPercent = addPercent + buffValue
                    end
                end

                -- 基地围墙
                if G_checkSwitchOpen("baseWallSwitch") == true then
                    local buffValue = baseWallVoApi:getCurWallCapacityBonus("capacityBonus")
                    if buffValue and buffValue > 0 then
                        addPercent = addPercent + buffValue
                    end
                end

                -- 称号系统
                if roleTitleVoApi:checkOpen() then
                    local buffValue = roleTitleVoApi:getBuffCapacityBonus()
                    if buffValue and buffValue > 0 then
                        addPercent = addPercent + buffValue
                    end
                end

                -- b86 载重增加
                local carryBuff = G_addBuff("b86")
                if carryBuff and carryBuff > 0 then
                    addPercent = addPercent  + carryBuff
                end

                -- 机甲控制室第四个仪器加成
                local mechaControlAdd = mechaVoApi:getControlBuffValue(4)
                if mechaControlAdd and mechaControlAdd > 0 then
                    addPercent = addPercent + mechaControlAdd
                end

                local fleetType = tankCfg[v[1]].type
                if fleetTypeAdd[fleetType] and fleetTypeAdd[fleetType] > 0 then
                    addPercent = addPercent + fleetTypeAdd[fleetType]
                end

                if(addPercent>0)then
                    perCarry = perCarry * (1 + addPercent)
                end

                carryResource = carryResource + perCarry * v[2]
            end
        end
    end
    
    return carryResource
end

--清理修理的坦克
function tankVoApi:clearRepairTanks()
    for k,v in pairs(self.allTanks) do
        v[3]=0
    end
end

--添加需要修理的坦克
function tankVoApi:setRepairTanks(id,num)
    
    if self.allTanks[id]==nil then
        self.allTanks[id]={0,0,num}
    else
        self.allTanks[id][3]=num
    end
    
    
end
--取出需要修理的坦克
function tankVoApi:getRepairTanks()
    local repairTanks={}
    
    for k,v in pairs(self.allTanks) do
        if v[3]~=nil and v[3]>0 then
            table.insert(repairTanks,{k,v[3]})
        end
    end
    return repairTanks

end

--更改固定防守坦克
function tankVoApi:setTemDefenseTanks(id,tid,num)
    if num and num==0 then
        self.temDefenseTanks[id]={}
    else
        self.temDefenseTanks[id]={tid,num}
    end
end
--清空固定防守坦克
function tankVoApi:clearTemDefenseTanks()
    self.temDefenseTanks={}
    self.temDefenseTanks={{},{},{},{},{},{}}
end
--取出固定防守坦克
function tankVoApi:getTemDefenseTanks()

    return self.temDefenseTanks;
end

--计算最大战斗力公式
function tankVoApi:getBestTanksFighting(id,num,superEquipId)
    local fightAll=0
    fightAll=self:getSingleTankFighting(id,superEquipId)*math.pow(num,0.7)
    return fightAll
end

--取出当前拥有的单体战斗力最高的坦克
--return tankID or nil, nil表示没有坦克
function tankVoApi:getBestTankOwn()
    local bestPower=0
    local bestID
    for k,v in pairs(self.allTanks) do
        local fight=self:getBestTanksFighting(k,1)
        if(fight>bestPower)then
            bestPower=fight
            bestID=k
        end
    end
    return bestID
end

--type:7,8,9   个人跨服战，本场比赛可以选择的坦克
function tankVoApi:getServerWarTanksByType(type)
    local tankTb={}
    for i=1,3 do
        if type-6~=i then
            if self["serverWarTanks"..i] then
                for k,v in pairs(self["serverWarTanks"..i]) do
                    if v and v[1] and v[2] and v[2]>0 then
                        local isHas=false
                        for m,n in pairs(tankTb) do
                            if n and n[1] and n[2] and v[1]==n[1] then
                                tankTb[m][2]=tankTb[m][2]+v[2]
                                isHas=true
                            end 
                        end
                        if isHas==false then
                            table.insert(tankTb,{v[1],v[2]})
                        end
                    end
                end
            end
        end
    end 
    local tab={}
    local num=0;
    for k,v in pairs(self.allTanks) do
        
        if #tankTb~=0 then
            num=v[1];
            for i,j in pairs(tankTb) do
                if j[1]==k then
                    num=num-j[2]
                end
            end
            if num~=0 then
                tab[k]={num}
            end
        else
            tab[k]=v
        end
    end
    return tab
end

--取出最大战斗力坦克队列
--type:7,8,9 个人跨服战坦克，3场不能复用
function tankVoApi:getBestTanks(tType,troopNum)

    -- 判断超级武器开关，选择强度最高的超级武器
    local maxSuperEquipId = nil
    if superEquipVoApi:checkIfHadEquip() == true and G_checkSystemIsForbid(tType,"sequip") == false then
        maxSuperEquipId = superEquipVoApi:getMaxStrongEquip(tType)
        superEquipVoApi:setTmpEquip(maxSuperEquipId,tType)
    end
    local maxEquipSkillStr = nil
    -- 判断超级装备科技树开关，选择最强的装备技能
    if redEquipVoApi:techTreeOpen()==true and G_checkSystemIsForbid(tType,"sequip") == false then
        maxEquipSkillStr = redEquipVoApi:getMaxEquipSkill(tType)
        redEquipVoApi:setTmpEquipSkill(maxEquipSkillStr)
    end
    -- 判断飞机开关，选择强度最高的飞机
    local maxPlanePos = nil
    if base.plane==1 and planeVoApi:getPlaneTotalNum()>0 and G_checkSystemIsForbid(tType,"plane") == false then
        maxPlanePos = planeVoApi:getMaxStrongEquip(tType)
        planeVoApi:setTmpEquip(maxPlanePos,tType)
    end
    -- 最大战力
    local bestTab={}
    local temTanks={}
    -- 联合军演使用独立战舰池(副本开始时，copy一份所有战舰的镜像)
    if tType and (tType==G_troopType_unionDrill1 or tType==G_troopType_unionDrill2) then
        temTanks = unionDrillVoApi:getAllMyFleets()
    elseif tType and tType==11 then
        local tab={}
        local num=0;
        for k,v in pairs(self.allTanks) do
            num=v[1];
            local tb1,tb2=expeditionVoApi:getDeadTank()
            local dnum=tb2["a"..k]
            if dnum~=nil then
                num=num-dnum
                if num<0 then
                    num=0
                end
            end
            if num~=0 then
                tab[k]={num}
            end

        end
        temTanks=tab
    elseif tType and (tType==G_troopType_defenceEnemy_troop1 or tType==G_troopType_defenceEnemy_troop2 or tType==G_troopType_defenceEnemy_troop3 or tType==G_troopType_defenceEnemy_troop4) then
        local tTempTanks=self:getDefenceEnemyTempTanks()
        -- 上次设置部队剩余的船
        local temTanksAll = G_clone(defenceEnemyVoApi:getAllFreeShip())

        local tb={}
        for k1,v1 in pairs(temTanksAll) do
            local tankid = tonumber(RemoveFirstChar(k1))
            if v1~=0 then
                tb[tankid]={v1}
            end
        end
        
        if tTempTanks then
            temTanks=tb
            for k,v in pairs(tTempTanks) do
                if v and v[1] and v[2] then
                    local tid=v[1]
                    local num=tonumber(v[2])
                    if temTanks[tid] and temTanks[tid][1] then
                        temTanks[tid][1]=temTanks[tid][1]+num
                    else
                        if temTanks[tid]==nil then
                            temTanks[tid]={}
                        end
                        temTanks[tid][1]=num
                    end
                end
            end
        else
            temTanks=tb
        end
    elseif tType and (tType==7 or tType==8 or tType==9 or tType==13 or tType==14 or tType==15 or tType==24 or tType==25 or tType==26 or tType==G_troopType_platWarTroop1 or tType==G_troopType_platWarTroop2 or tType==G_troopType_platWarTroop3) then --世界争霸和平台战 最大数量为坦克数量*配置比例
        local rate=1
        local tTempTanks
        if tType==7 or tType==8 or tType==9 then
            tTempTanks=self:getServerWarTempTanks()
            if serverWarPersonalCfg and serverWarPersonalCfg.tankeTransRate then
                rate=serverWarPersonalCfg.tankeTransRate
            end
        elseif tType==13 or tType==14 or tType==15 then
            if worldWarCfg and worldWarCfg.tankeTransRate then
                rate=tonumber(worldWarCfg.tankeTransRate)
            end
            tTempTanks=self:getWorldWarTempTanks()
        elseif tType==G_troopType_platWarTroop1 or tType==G_troopType_platWarTroop2 or tType==G_troopType_platWarTroop3 then
            if platWarCfg and platWarCfg.tankeTransRate then
                rate=tonumber(platWarCfg.tankeTransRate)
            end
            tTempTanks=self:getPlatWarTempTanks()
        elseif tType==24 or tType==25 or tType==26 then
            if serverWarLocalCfg and serverWarLocalCfg.tankeTransRate then
                rate=tonumber(serverWarLocalCfg.tankeTransRate)
            end
            tTempTanks=self:getServerWarLocalTempTanks()
        end
        if tTempTanks and rate then
            temTanks=G_clone(self.allTanks)
            for k,v in pairs(temTanks) do
                temTanks[k][1]=temTanks[k][1]*rate
            end
            for k,v in pairs(tTempTanks) do
                if v and v[1] and v[2] then
                    local tid=v[1]
                    local num=tonumber(v[2])
                    if temTanks[tid] and temTanks[tid][1] then
                        temTanks[tid][1]=temTanks[tid][1]+num
                    else
                        if temTanks[tid]==nil then
                            temTanks[tid]={}
                        end
                        temTanks[tid][1]=num
                    end
                end
            end
        else
            temTanks=self.allTanks
        end
    elseif tType==G_FIGHT_TYPE_hhzf1 or tType==G_FIGHT_TYPE_hhzf2 or tType==G_FIGHT_TYPE_hhzf3 then
        local vo = acHhzfVoApi:getAcVo()
        local cfg = acHhzfVoApi:getCfg()
        local keyTb,shipTb=G_getAllShipByLeveUp( cfg.troopLevel )
        for k,v in pairs(keyTb) do
            if temTanks[v.key]==nil then
                temTanks[v.key] = {}
            end
            temTanks[v.key][1]=tonumber(shipTb[v.key][1])*(cfg.exchangeRate or 1)
            
        end
    elseif tType and (tType==17 or tType==32 or tType==33 or tType==10 or tType==41 or tType==46 or (tType==G_FIGHT_TYPE_ServerSea1 and serverSeaWarTeamVoApi:checkRate()) or tType==G_FIGHT_TYPE_ServerSea2 or (tType==G_FIGHT_TYPE_kingBattle1 and kingBattleVoApi:checkRate()) or tType==G_FIGHT_TYPE_kingBattle2) or tType==G_FIGHT_TYPE_narrowBattle then --区域战，军团战, 异元战场报名,军团跨服战：最大数量为坦克数量*配置比例
        local rate=1
        if tType==17 then
            if localWarCfg and localWarCfg.tankeTransRate then
                rate=tonumber(localWarCfg.tankeTransRate)
            end
        elseif tType==32 then
            if allianceWar2Cfg and allianceWar2Cfg.tankeTransRate then
                rate=tonumber(allianceWar2Cfg.tankeTransRate)
            end
        elseif tType==33 then
            if userWarCfg and userWarCfg.tankeTransRate then
                rate=tonumber(userWarCfg.tankeTransRate)
            end
        elseif tType==10 then
            if serverWarTeamCfg and serverWarTeamCfg.tankeTransRate then
                rate=tonumber(serverWarTeamCfg.tankeTransRate)
            end
        elseif tType==41 then
            if oceanExpeditionCfg and oceanExpeditionCfg.ratio then
                rate=oceanExpeditionCfg.ratio
            end
        elseif tType==46 then --军团锦标赛军团战个人设置部队
            if championshipWarVoApi then
                local warCfg=championshipWarVoApi:getWarCfg()
                if warCfg and warCfg.tankeTransRate then
                    rate=tonumber(warCfg.tankeTransRate)
                end
            end
        elseif tType==G_FIGHT_TYPE_ServerSea1 or tType==G_FIGHT_TYPE_ServerSea2 then
            rate = tType==G_FIGHT_TYPE_ServerSea1 and serverSeaWarTeamVoApi:getCfg("exchangeATroops") or serverSeaWarTeamVoApi:getCfg("exchangeTroops")
        elseif tType==G_FIGHT_TYPE_kingBattle1 or tType==G_FIGHT_TYPE_kingBattle2 then
            rate = tType==G_FIGHT_TYPE_kingBattle1 and kingBattleVoApi:getCfg("exchangeATroops") or kingBattleVoApi:getCfg("exchangeTroops")
        elseif tType == G_FIGHT_TYPE_narrowBattle then
            rate = narrowBattleVoApi:getCfg("exchangeRate")
        end
        if rate then
            temTanks=G_clone(self.allTanks)
            for k,v in pairs(temTanks) do
                temTanks[k][1]=temTanks[k][1]*rate
            end
        else
            temTanks=self.allTanks
        end
        if tType==G_FIGHT_TYPE_ServerSea1 or tType==G_FIGHT_TYPE_ServerSea2 then
            temTanks = serverSeaWarTeamVoApi:fleetFilter(temTanks,tType)
        elseif tType==G_FIGHT_TYPE_kingBattle1 or tType==G_FIGHT_TYPE_kingBattle2 then
            temTanks = kingBattleVoApi:fleetFilter(temTanks,tType)
        elseif tType == G_FIGHT_TYPE_narrowBattle then
            temTanks = narrowBattleVoApi:fleetFilter(temTanks,tType)
        end
    else
        temTanks=self.allTanks --- 注意！！！！修改temTanks之前需要G_clone一下，否则就是直接修改self.allTanks，玩家的船数量会错乱

        -- 三支部队不能重复使用的情况，需要扣除掉已经上阵的部队
        temTanks = self:getCanUseTroop(tType, temTanks)
    end

    local singleTankFighting={}
    for k,v in pairs(temTanks) do
        singleTankFighting[k]=self:getSingleTankFighting(k)
        local numTank=v[1]
        local num= troopNum or playerVoApi:getTotalTroops(tType)
        if numTank>num then
            local count=math.floor(numTank/num)
            if count>6 then
                count=6
            end
            for i=1,count,1 do
                table.insert(bestTab, {k,num,math.pow(num,0.7)*singleTankFighting[k]})
            end
            local otherCount=numTank%num
            if otherCount>0 then
                table.insert(bestTab, {k,otherCount,math.pow(otherCount,0.7)*singleTankFighting[k]})
            end
            

        else
            if numTank>0 then
                table.insert(bestTab, {k,numTank,math.pow(numTank,0.7)*singleTankFighting[k]})
            end
        end
    end
    local typeTb=self:getAllTankTypeAndCoutByBid(11)
    

    local sortTb=function(a,b)
        return a[3]>b[3]
    end
    table.sort(bestTab,sortTb)

    
    local resultTb={}
    for k,v in pairs(bestTab) do
        if k<=6 and v[2]>0 then
            table.insert(resultTb,k,v)
        end
    
    end

    local heroTb={0,0,0,0,0,0}
    if G_checkSystemIsForbid(tType,"hero")==false then
        heroTb = heroVoApi:bestHero(tType,resultTb)
    end
    
    -- 战争指挥部
    if tType ~= G_warDirector_fleetType then
        -- 新增将领技能可以增加带兵量
        for k, v in pairs(heroTb) do
            if resultTb[k] and next(resultTb[k]) then
                local tankId, num = resultTb[k][1], resultTb[k][2]
                local ret, addTroops = heroVoApi:isHeroHasAddTroopsSkill(v, tankId)
                if ret and addTroops > 0 and temTanks[tankId] then
                    local totalNum = 0
                    for m, n in pairs(resultTb) do
                        if n and n[1] == tankId then
                            totalNum = totalNum + (n[2] or 0)
                        end
                    end
                    local ownNum = temTanks[tankId][1] or 0
                    if ownNum > totalNum then
                        resultTb[k][2] = (resultTb[k][2] or 0) + math.min(addTroops, (ownNum - totalNum))
                    end
                end
            end
        end
    end

    local AITroops={0,0,0,0,0,0}
    if G_checkSystemIsForbid(tType,"aitroops") == false then
        AITroops = AITroopsFleetVoApi:bestAITroops(tType, resultTb)
    end
    
    local warAirShipId=nil
    if G_checkSystemIsForbid(tType,"airship") == false then
        warAirShipId = warAirShipTroopsVoApi:getBestAirShipId(tType)
    end

    return resultTb,heroTb,maxSuperEquipId,maxPlanePos,maxEquipSkillStr,AITroops,warAirShipId

end

--取出最大载重坦克队列
--type:7,8,9 个人跨服战坦克，3场不能复用
function tankVoApi:getMaxCarryTanks(tType)
    if tType ~= 2 then
        return nil
    end
    -- 最大战力
    local bestTab={}
    local temTanks=self.allTanks
    local singleTankCarry={}
    for k,v in pairs(temTanks) do
        singleTankCarry[k]=tonumber(tankCfg[k].carryResource)
        local numTank=v[1]
        local num=playerVoApi:getTotalTroops(tType)
        if numTank>num then
            local count=math.floor(numTank/num)
            if count>6 then
                count=6
            end
            for i=1,count,1 do
                table.insert(bestTab, {k,num,num*singleTankCarry[k]})
            end
            local otherCount=numTank%num
            if otherCount>0 then
                table.insert(bestTab, {k,otherCount,otherCount*singleTankCarry[k]})
            end            
        else
            if numTank>0 then
                table.insert(bestTab, {k,numTank,numTank*singleTankCarry[k]})
            end
        end
    end    

    local sortTb=function(a,b)
        return a[3]>b[3]
    end
    table.sort(bestTab,sortTb)

    
    local resultTb={}
    for k,v in pairs(bestTab) do
        if k<=6 and v[2]>0 then
            table.insert(resultTb,k,v)
        end
    
    end

    local heroTb=heroVoApi:bestHero(tType,resultTb)

    return resultTb,heroTb

end

--取出最大战力表（按格式）
function tankVoApi:getBestTankTb()
    local tankTb={{},{},{},{},{},{}}
    local bestTb=self:getBestTanks()
    for k,v in pairs(bestTb) do
        tankTb[k][1]=v[1]
        tankTb[k][2]=v[2]
    end
    return tankTb
end



--军团板子是否该显示叹号
function tankVoApi:checkIsIconShow()
    local num1=0
    for k,v in pairs(self.allianceWarHoldTanks) do
        if v[1]==nil then
            num1=num1+1
        end
    end
    local num2=0
    for k,v in pairs(self.allianceWarTanks) do
        if v[1]==nil then
            num2=num2+1
        end
    end
    if num1==6 and num2==6 then
        return true
    else
        return false
    end
end




--获取基地里面的坦克
function tankVoApi:getAllTanksInBase()
    local baseTanks={}
    for k,v in pairs(self.allTanks) do
        if(tankCfg[k].inWarehouse~=true)then
            baseTanks[k]=v
        end
    end
    return baseTanks
end

-- (精英坦克和普通坦克重合，只在坦克info中区别数量)
function tankVoApi:getTanksInBase()
    -- local baseTanks=self:getAllTanksInBase()
    -- local putongTanks = {}
    -- for k,v in pairs(baseTanks) do
    --     if k==G_pickedList(k) then
    --         local danduV = G_clone(v)
    --         danduV[1]=danduV[1]+self:getTankCountByItemId(k+40000)
    --         putongTanks[k]=danduV
    --     else
    --         local tid = G_pickedList(k)
    --         if self:getTankCountByItemId(tid)==0 then
    --             local danduV = G_clone(v)
    --             putongTanks[tid]=danduV
    --         end
    --     end
    -- end
    -- return putongTanks
end

--获取地库里面的坦克
function tankVoApi:getAllTanksInWarehouse()
    local warehouseTanks={}
    for k,v in pairs(self.allTanks) do
        if(tankCfg[k].inWarehouse)then
            warehouseTanks[k]=v
        end
    end
    return warehouseTanks
end

-- (精英坦克和普通坦克重合，只在坦克info中区别数量)
function tankVoApi:getTanksInWarehouse()
    -- local warehouseTanks=self:getAllTanksInWarehouse()
    -- local putongTanks = {}
    -- for k,v in pairs(warehouseTanks) do
    --     if k==G_pickedList(k) then
    --         local danduV = G_clone(v)
    --         danduV[1]=danduV[1]+self:getTankCountByItemId(k+40000)
    --         putongTanks[k]=danduV
    --     else
    --         local tid = G_pickedList(k)
    --         if self:getTankCountByItemId(tid)==0 then
    --             local danduV = G_clone(v)
    --             putongTanks[tid]=danduV
    --         end
    --     end
    -- end
    -- return putongTanks
end

--获取坦克工厂对应等级解锁的坦克
function tankVoApi:getUnlockTankByBarrackLv(level)
    local bcfg=buildingCfg[6]
    local proSid=Split(bcfg.buildPropSids,",")
    for kk=1,#proSid do
        if kk%2==0 then
            if level and tonumber(proSid[kk-1])==tonumber(level) then
                return tonumber(proSid[kk])
            end
        end
    end
    return nil
end

--获取玩家可以制造的战斗力最高的坦克
function tankVoApi:getBestTankCanProduce()
    local bVo=buildingVoApi:getBuildingVoByLevel(6)
    if(bVo==nil)then
        return nil
    end
    local allTanks,lockTanks,countTanks=self:getAllTankTypeAndCoutByBid(bVo.id)
    local maxPower=0
    local maxID
    for k,v in pairs(allTanks) do
        if(lockTanks[k]==0)then
            local power=self:getBestTanksFighting(v,1)
            if(power>=maxPower)then
                maxPower=power
                maxID=v
            end
        end
    end
    return maxID,maxPower
end

--获取玩家当前等级可以达到的最大战力
function tankVoApi:getPlayerPowerLimit()
    local bVo=buildingVoApi:getBuildingVoByLevel(6)
    if(bVo==nil)then
        return 0
    end
    local allTanks,lockTanks,countTanks=self:getAllTankTypeAndCoutByBid(bVo.id)
    local maxPower=0
    local maxID
    for k,v in pairs(allTanks) do
        if(lockTanks[k]==0)then
            local basePower=tonumber(tankCfg[v].fighting)
            if(basePower>maxPower)then
                maxPower=basePower
                maxID=v
            end
        end
    end
    if(maxID==nil)then
        return 0
    end
    local honorCfg=Split(playerCfg.commander_troops,",")
    local maxTroopsNum=(honorCfg[playerVoApi:getPlayerLevel()]+playerVoApi:getTroopsLvNum())*6

    local allianceAdd1=tonumber(allianceSkillCfg[11]["value"][allianceVoApi.allianceMaxLevel])
    local allianceAdd2=tonumber(allianceSkillCfg[12]["value"][allianceVoApi.allianceMaxLevel])
    local allianceAdd3=tonumber(allianceSkillCfg[13]["value"][allianceVoApi.allianceMaxLevel])
    local allianceAdd4=tonumber(allianceSkillCfg[14]["value"][allianceVoApi.allianceMaxLevel])

    local skillCfg=Split(playerSkillCfg[1].value,",")
    local skillAdd=skillCfg[playerVoApi:getPlayerLevel()+1]
    local addPer1=skillAdd+allianceAdd1
    skillCfg=Split(playerSkillCfg[2].value,",")
    skillAdd=skillCfg[playerVoApi:getPlayerLevel()+1]
    local addPer2=skillAdd+allianceAdd2
    skillCfg=Split(playerSkillCfg[3].value,",")
    skillAdd=skillCfg[playerVoApi:getPlayerLevel()+1]
    local addPer3=skillAdd+allianceAdd3
    skillCfg=Split(playerSkillCfg[4].value,",")
    skillAdd=skillCfg[playerVoApi:getPlayerLevel()+1]
    local addPer4=skillAdd+allianceAdd4

    local per=0
    local tankID
    local skillIDHp
    local skillIDAtt
    local techIDHp
    local techIDAtt
    local addPer5
    local addPer6
    if (maxID>=10001 and maxID<=10005) or (maxID>=10071 and maxID<=10075) then
        tankID=1
        skillIDHp=5
        skillIDAtt=9
        techIDHp=1
        techIDAtt=2
    elseif (maxID>=10011 and maxID<=10015) or (maxID>=10051 and maxID<=10055) then
        tankID=2
        skillIDHp=6
        skillIDAtt=10
        techIDHp=3
        techIDAtt=4
    elseif (maxID>=10021 and maxID<=10025) or (maxID>=10041 and maxID<=10045) or (maxID>=10061 and maxID<=10065) then
        tankID=3
        skillIDHp=7
        skillIDAtt=11
        techIDHp=5
        techIDAtt=6
    elseif (maxID>=10031 and maxID<=10035) or (maxID>=10081 and maxID<=10085)  then
        tankID=4
        skillIDHp=8
        skillIDAtt=12
        techIDHp=7
        techIDAtt=8
    end
    skillCfg=Split(playerSkillCfg[skillIDHp].value,",")
    skillAdd=skillCfg[playerVoApi:getPlayerLevel()+1]
    local lv,cur,next = playerVoApi:getHonorInfo()
    local techLimit=math.min(playerVoApi:getMaxLvByKey("techMaxLevel"),lv)
    local technologyAddHp=tonumber(Split(techCfg[techIDHp].value,",")[techLimit])
    if(technologyAddHp==nil)then
        technologyAddHp=0
    end
    addPer5=skillAdd+technologyAddHp
    skillCfg=Split(playerSkillCfg[skillIDAtt].value,",")
    skillAdd=skillCfg[playerVoApi:getPlayerLevel()+1]
    local technologyAddAtt=tonumber(Split(techCfg[techIDAtt].value,",")[techLimit])
    if(technologyAddAtt==nil)then
        technologyAddAtt=0
    end
    addPer6=skillAdd+technologyAddAtt

    local accessoryPerTb={0,0,0,0}
    local maxQuality = accessoryVoApi:getMaxQuality()
    for k,v in pairs(accessoryCfg.aCfg) do
        if(v.tankID==tostring(tankID) and v.quality==tostring(maxQuality))then
            require "luascript/script/game/gamemodel/accessory/accessoryVo"
            local aVo=accessoryVo:new()
            aVo:initWithData({v.aid,math.min(playerVoApi:getMaxLvByKey("roleMaxLevel"),playerVoApi:getPlayerLevel()),accessoryCfg.smeltMaxRank})
            local att=aVo:getAttWithSuccinct(true)
            -- local attType=aVo:getConfigData("attType")
            -- for k1,v1 in pairs(attType) do
            --     accessoryPerTb[tonumber(v1)]=accessoryPerTb[tonumber(v1)]+att[k1]
            -- end
            for k1,v1 in pairs(att) do
                accessoryPerTb[k1]=accessoryPerTb[k1]+v1
            end
        end
    end
    addPer5=addPer5+accessoryPerTb[1]
    addPer6=addPer6+accessoryPerTb[2]

    local perTotal=(1+addPer1/400)*(1+addPer2/400)*(1+addPer3/400)*(1+addPer4/400)*(1+addPer5/400)*(1+addPer6/400)*(1+accessoryPerTb[3]/200)*(1+accessoryPerTb[4]/200)
    local result=math.pow(maxTroopsNum,0.7)*perTotal*maxPower
    return result
end


--type 1:防守坦克 3:关卡坦克
--清空坦克tb
function tankVoApi:clearTanksTbByType(type)
    if type==1 then
        self.defenseTanks={}
        self.defenseTanks={{},{},{},{},{},{}}
    elseif type==2 then
        self.attackTanks={}
        self.attackTanks={{},{},{},{},{},{}}
    elseif type==3 then
        self.storyTanks={}
        self.storyTanks={{},{},{},{},{},{}}
    elseif type==4 then
        self.allianceWarTanks={}
        self.allianceWarTanks={{},{},{},{},{},{}}
    elseif type==5 then
        self.arenaTanks={}
        self.arenaTanks={{},{},{},{},{},{}}
    elseif type==6 then
        self.allianceWarHoldTanks={}
        self.allianceWarHoldTanks={{},{},{},{},{},{}}
    elseif type==7 then
        self.serverWarTanks1={}
        self.serverWarTanks1={{},{},{},{},{},{}}
    elseif type==8 then
        self.serverWarTanks2={}
        self.serverWarTanks2={{},{},{},{},{},{}}
    elseif type==9 then
        self.serverWarTanks3={}
        self.serverWarTanks3={{},{},{},{},{},{}}
    elseif type==10 then
        self.serverWarTeamTanks={}
        self.serverWarTeamTanks={{},{},{},{},{},{}}
    elseif type==11 then
        self.expeditionTanks={}
        self.expeditionTanks={{},{},{},{},{},{}}
    elseif type==12 then
        self.bossbattleTanks={}
        self.bossbattleTanks={{},{},{},{},{},{}}
    elseif type==13 then
        self.worldWarTanks1={}
        self.worldWarTanks1={{},{},{},{},{},{}}
    elseif type==14 then
        self.worldWarTanks2={}
        self.worldWarTanks2={{},{},{},{},{},{}}
    elseif type==15 then
        self.worldWarTanks3={}
        self.worldWarTanks3={{},{},{},{},{},{}}
    elseif type==16 then
        self.alienMinesTanks={}
        self.alienMinesTanks={{},{},{},{},{},{}}
    elseif type==17 then
        self.localWarTanks={}
        self.localWarTanks={{},{},{},{},{},{}}
    elseif type==18 then
        self.localWarCurTanks={}
        self.localWarCurTanks={{},{},{},{},{},{}}
    elseif type==19 then
        self.swAttackTanks={}
        self.swAttackTanks={{},{},{},{},{},{}}
    elseif type==20 then
        self.swDefenceTanks={}
        self.swDefenceTanks={{},{},{},{},{},{}}
    elseif type==24 then
        self.serverWarLocalTanks1={}
        self.serverWarLocalTanks1={{},{},{},{},{},{}}
    elseif type==25 then
        self.serverWarLocalTanks2={}
        self.serverWarLocalTanks2={{},{},{},{},{},{}}
    elseif type==26 then
        self.serverWarLocalTanks3={}
        self.serverWarLocalTanks3={{},{},{},{},{},{}}
    elseif type==27 then
        self.serverWarLocalCurTanks1={}
        self.serverWarLocalCurTanks1={{},{},{},{},{},{}}
    elseif type==28 then
        self.serverWarLocalCurTanks2={}
        self.serverWarLocalCurTanks2={{},{},{},{},{},{}}
    elseif type==29 then
        self.serverWarLocalCurTanks3={}
        self.serverWarLocalCurTanks3={{},{},{},{},{},{}}
    elseif type==30 then
        self.newYearBossTanks={}
        self.newYearBossTanks={{},{},{},{},{},{}}
    elseif type==31 then
        self.allianceWar2CurTanks={}
        self.allianceWar2CurTanks={{},{},{},{},{},{}}
    elseif type==32 then
        self.allianceWar2Tanks={}
        self.allianceWar2Tanks={{},{},{},{},{},{}}
    elseif type==33 then
        self.dimensionalWarTanks={}
        self.dimensionalWarTanks={{},{},{},{},{},{}}
    elseif type==34 then
        self.serverWarTeamCurTanks={}
        self.serverWarTeamCurTanks={{},{},{},{},{},{}}
    elseif type==35 then
        self.alienWeaponTanks1={{},{},{},{},{},{}}
    elseif type==36 then
        self.alienWeaponTanks2={{},{},{},{},{},{}}
    elseif type==37 then
        self.alienWeaponTanks3={{},{},{},{},{},{}}
    elseif type==38 then
        self.alienWeaponRobTanks={{},{},{},{},{},{}}
    elseif type==39 then
        self.alienWeaponExploreTanks={{},{},{},{},{},{}}
    elseif type==40 then
        self.killRaceTanks={{},{},{},{},{},{}}
    elseif type==41 then
        self.oceanExpeditionFleet = {{},{},{},{},{},{}}
    elseif type==43 then
        self.greatRouteFleet = {{},{},{},{},{},{}}
    elseif type==42 then
        self.medalTanks = {{},{},{},{},{},{}}
    elseif type==44 then
        self.alienTowerFleet = {{},{},{},{},{},{}}
    elseif type==45 then
        self.championshipWarPersonalTanks={}
        self.championshipWarPersonalTanks={{},{},{},{},{},{}}
    elseif type==46 then
        self.championshipWarTanks={}
        self.championshipWarTanks={{},{},{},{},{},{}}
    elseif type==47 then
        self.playChallengeTanks = {{},{},{},{},{},{}}
    elseif type==48 then
        self.playEliteTanks = {{},{},{},{},{},{}}
    elseif type==49 then
        self.playExploreTanks = {{},{},{},{},{},{}}
    elseif type==50 then
        self.playMedalTanks = {{},{},{},{},{},{}}
    elseif type==51 then
        self.medalAcTanks={}
        self.medalAcTanks={{},{},{},{},{},{}}
    elseif type==G_FIGHT_TYPE_4TH then
        self.ac4thTanks={}
        self.ac4thTanks={{},{},{},{},{},{}}
    elseif type==G_warDirector_fleetType then
        self.warDirectFleets = {{},{},{},{},{},{}}
    elseif type==G_troopType_unionDrill1 then
        self.unionDrillDenfenseFleet={}
        self.unionDrillDenfenseFleet={{},{},{},{},{},{}}
    elseif type==G_troopType_unionDrill2 then
        self.unionDrillAttackFleet={}
        self.unionDrillAttackFleet={{},{},{},{},{},{}}
    elseif type==G_troopType_peakArena1 then
        self.peakArenaDefenseFleet={}
        self.peakArenaDefenseFleet={{},{},{},{},{},{}}
    elseif type==G_troopType_peakArena2 then
        self.peakArenaAttackFleet={}
        self.peakArenaAttackFleet={{},{},{},{},{},{}}
    elseif type==G_troopType_platWarTroop1 then
        self.platWarTanks1={}
        self.platWarTanks1={{},{},{},{},{},{}}
    elseif type==G_troopType_platWarTroop2 then
        self.platWarTanks2={}
        self.platWarTanks2={{},{},{},{},{},{}}
    elseif type==G_troopType_platWarTroop3 then
        self.platWarTanks3={}
        self.platWarTanks3={{},{},{},{},{},{}}
    elseif type==G_troopType_defenceEnemy_troop1 then
        self.defenceEnemyTanks1={}
        self.defenceEnemyTanks1={{},{},{},{},{},{}}
    elseif type==G_troopType_defenceEnemy_troop2 then
        self.defenceEnemyTanks2={}
        self.defenceEnemyTanks2={{},{},{},{},{},{}}
    elseif type==G_troopType_defenceEnemy_troop3 then
        self.defenceEnemyTanks3={}
        self.defenceEnemyTanks3={{},{},{},{},{},{}}
    elseif type==G_troopType_defenceEnemy_troop4 then
        self.defenceEnemyTanks4={}
        self.defenceEnemyTanks4={{},{},{},{},{},{}}
    elseif G_checkAutoType(type) then
        self.otherTankTroops[type]={}
        self.otherTankTroops[type]={{},{},{},{},{},{}}
    end
end

--取出坦克tb
function tankVoApi:getTanksTbByType(type,params)
    if type==1 then
        return self.defenseTanks
    elseif type==2 then
        return self.attackTanks
    elseif type==3 or type==42 or type==47 or type==48 or type==49 or type==50 or type==51 or type==G_FIGHT_TYPE_4TH then
        local selectedTank
        if type==3 then
            selectedTank = self.storyTanks
        elseif type==42 then
            selectedTank = self.medalTanks
        elseif type==47 then--47关卡扫荡部队
            selectedTank = self.playChallengeTanks
        elseif type==48 then--48剧情战役扫荡部队
            selectedTank = self.playEliteTanks
        elseif type==49 then--49装备探索扫荡部队
            selectedTank = self.playExploreTanks
        elseif type==50 then--50徽章副本扫荡部队
            selectedTank = self.playMedalTanks
        elseif type==51 then
            selectedTank = self.medalAcTanks
        elseif type==G_FIGHT_TYPE_4TH then
            selectedTank = self.ac4thTanks
        end
        local tab = nil
        if selectedTank ~= nil then
            tab={}

            local tanks = G_clone(self.allTanks)
            for k,v in pairs(selectedTank) do
                tab[k]={}
                if SizeOfTable(v) > 0 then
                    local num = v[2]
                    for k1,v1 in pairs(tanks) do
                        if k1 == v[1] then
                            if v1[1] < num then
                                num = v1[1]
                            end
                            tanks[k1][1]= v1[1] - num
                            if num > 0 then
                                tab[k]={v[1],num}
                            end
                        end 
                    end
                end
            end
        end
        return tab
    elseif type==4 then
        return self.allianceWarTanks
    elseif type==5 then
        return self.arenaTanks
    elseif type==6 then
        return self.allianceWarHoldTanks
    elseif type==7 then
        return self.serverWarTanks1
    elseif type==8 then
        return self.serverWarTanks2
    elseif type==9 then
        return self.serverWarTanks3
    elseif type==10 then
        return self.serverWarTeamTanks
    elseif type==11 then
        return self.expeditionTanks
    elseif type==12 then
        return self.bossbattleTanks
    elseif type==13 then
        return self.worldWarTanks1
    elseif type==14 then
        return self.worldWarTanks2
    elseif type==15 then
        return self.worldWarTanks3
    elseif type==16 then
        return self.alienMinesTanks
    elseif type==17 then
        return self.localWarTanks
    elseif type==18 then
        return self.localWarCurTanks
    elseif type==19 then
        return self.swAttackTanks
    elseif type==20 then
        return self.swDefenceTanks
    elseif type==24 then
        return self.serverWarLocalTanks1
    elseif type==25 then
        return self.serverWarLocalTanks2
    elseif type==26 then
        return self.serverWarLocalTanks3
    elseif type==27 then
        return self.serverWarLocalCurTanks1
    elseif type==28 then
        return self.serverWarLocalCurTanks2
    elseif type==29 then
        return self.serverWarLocalCurTanks3
    elseif type==30 then
        return self.newYearBossTanks
    elseif type==31 then
        return self.allianceWar2CurTanks
    elseif type==32 then
        return self.allianceWar2Tanks
    elseif type==33 then
        return self.dimensionalWarTanks
    elseif type==34 then
        return self.serverWarTeamCurTanks
    elseif type==35 then
        return self.alienWeaponTanks1
    elseif type==36 then
        return self.alienWeaponTanks2
    elseif type==37 then
        return self.alienWeaponTanks3
    elseif type==38 then
        return self.alienWeaponRobTanks
    elseif type==39 then
        return self.alienWeaponExploreTanks
    elseif type==40 then
        return self.killRaceTanks
    elseif type==41 then
        return self.oceanExpeditionFleet
    elseif type==42 then
        local tab = nil
        if self.medalTanks ~= nil then
            tab={}

            local tanks = G_clone(self.allTanks)
            for k,v in pairs(self.medalTanks) do
                tab[k]={}
                if SizeOfTable(v) > 0 then
                    local num = v[2]
                    for k1,v1 in pairs(tanks) do
                        if k1 == v[1] then
                            if v1[1] < num then
                                num = v1[1]
                            end
                            tanks[k1][1]= v1[1] - num
                            if num > 0 then
                                tab[k]={v[1],num}
                            end
                        end 
                    end
                end
            end
        end
        return tab
        -- return self.medalTanks
    elseif type==43 then
        return self.greatRouteFleet
    elseif type==44 then
        return self.alienTowerFleet
    elseif type==45 then --军团锦标赛个人战部队
        return self.championshipWarPersonalTanks
    elseif type==46 then --军团锦标赛军团战个人部队
        return self.championshipWarTanks
    elseif type==G_warDirector_fleetType then 
        return self.warDirectFleets
    elseif type==G_troopType_unionDrill1 then
        return self.unionDrillDenfenseFleet
    elseif type==G_troopType_unionDrill2 then
        return self.unionDrillAttackFleet
    elseif type==G_troopType_peakArena1 then 
        return self.peakArenaDefenseFleet
    elseif type==G_troopType_peakArena2 then 
        return self.peakArenaAttackFleet
    elseif type==G_troopType_platWarTroop1 then 
        return self.platWarTanks1
    elseif type==G_troopType_platWarTroop2 then 
        return self.platWarTanks2
    elseif type==G_troopType_platWarTroop3 then 
        return self.platWarTanks3
    elseif type==G_troopType_defenceEnemy_troop1 then 
        return self.defenceEnemyTanks1
    elseif type==G_troopType_defenceEnemy_troop2 then 
        return self.defenceEnemyTanks2
    elseif type==G_troopType_defenceEnemy_troop3 then 
        return self.defenceEnemyTanks3
    elseif type==G_troopType_defenceEnemy_troop4 then 
        return self.defenceEnemyTanks4
    elseif G_checkAutoType(type) then
        local noCheck = params ~= nil and params.noCheck or nil
        return self:getTankTroopsByType(type,noCheck)
    end
end

--更改坦克tb
function tankVoApi:setTanksByType(type,id,tid,num)
    if type==1 then
        self.defenseTanks[id]={tid,num}
    elseif type==2 then
        self.attackTanks[id]={tid,num}
    elseif type==3 then
        self.storyTanks[id]={tid,num}
    elseif type==4 then
        self.allianceWarTanks[id]={tid,num}
    elseif type==5 then
        self.arenaTanks[id]={tid,num}
    elseif type==6 then
        self.allianceWarHoldTanks[id]={tid,num}
    elseif type==7 then
        self.serverWarTanks1[id]={tid,num}
    elseif type==8 then
        self.serverWarTanks2[id]={tid,num}
    elseif type==9 then
        self.serverWarTanks3[id]={tid,num}
    elseif type==10 then
        self.serverWarTeamTanks[id]={tid,num}
    elseif type==11 then
        self.expeditionTanks[id]={tid,num}
    elseif type==12 then
        self.bossbattleTanks[id]={tid,num}
    elseif type==13 then
        self.worldWarTanks1[id]={tid,num}
    elseif type==14 then
        self.worldWarTanks2[id]={tid,num}
    elseif type==15 then
        self.worldWarTanks3[id]={tid,num}
    elseif type==16 then
        self.alienMinesTanks[id]={tid,num}
    elseif type==17 then
        self.localWarTanks[id]={tid,num}
    elseif type==18 then
        self.localWarCurTanks[id]={tid,num}
    elseif type==19 then
        self.swAttackTanks[id]={tid,num}
    elseif type==20 then
        self.swDefenceTanks[id]={tid,num}
    elseif type==24 then
        self.serverWarLocalTanks1[id]={tid,num}
    elseif type==25 then
        self.serverWarLocalTanks2[id]={tid,num}        
    elseif type==26 then
        self.serverWarLocalTanks3[id]={tid,num}
    elseif type==27 then
        self.serverWarLocalCurTanks1[id]={tid,num}
    elseif type==28 then
        self.serverWarLocalCurTanks2[id]={tid,num}
    elseif type==29 then
        self.serverWarLocalCurTanks3[id]={tid,num}
    elseif type==30 then
        self.newYearBossTanks[id]={tid,num}
    elseif type==31 then
        self.allianceWar2CurTanks[id]={tid,num}
    elseif type==32 then
        self.allianceWar2Tanks[id]={tid,num}
    elseif type==33 then
        self.dimensionalWarTanks[id]={tid,num}
    elseif type==34 then
        self.serverWarTeamCurTanks[id]={tid,num}
    elseif type==35 then
        self.alienWeaponTanks1[id]={tid,num}
    elseif type==36 then
        self.alienWeaponTanks2[id]={tid,num}
    elseif type==37 then
        self.alienWeaponTanks3[id]={tid,num}
    elseif type==38 then
        self.alienWeaponRobTanks[id]={tid,num}
    elseif type==39 then
        self.alienWeaponExploreTanks[id]={tid,num}
    elseif type==40 then
        self.killRaceTanks[id]={tid,num}
    elseif type==41 then
        self.oceanExpeditionFleet[id] = {tid,num}
    elseif type==42 then
        self.medalTanks[id] = {tid,num}
    elseif type==43 then
        self.greatRouteFleet[id] = {tid,num}
    elseif type==44 then
        self.alienTowerFleet[id] = {tid,num}
    elseif type==45 then --军团锦标赛个人战部队
        self.championshipWarPersonalTanks[id]={tid,num}
    elseif type==46 then --军团锦标赛军团战个人参战部队
        self.championshipWarTanks[id]={tid,num}
    elseif type==47 then
        self.playChallengeTanks[id]={tid,num}
    elseif type==48 then
        self.playEliteTanks[id]={tid,num}
    elseif type==49 then
        self.playExploreTanks[id]={tid,num}
    elseif type==50 then
        self.playMedalTanks[id]={tid,num}
    elseif type==51 then
        self.medalAcTanks[id]={tid,num}
    elseif type==G_FIGHT_TYPE_4TH then
        self.ac4thTanks[id]={tid,num}
    elseif type==G_warDirector_fleetType then
        self.warDirectFleets[id]={tid,num}
    elseif type==G_troopType_unionDrill1 then
        self.unionDrillDenfenseFleet[id]={tid,num}
    elseif type==G_troopType_unionDrill2 then
        self.unionDrillAttackFleet[id]={tid,num}
    elseif type==G_troopType_peakArena1 then
        self.peakArenaDefenseFleet[id]={tid,num}
    elseif type==G_troopType_peakArena2 then
        self.peakArenaAttackFleet[id]={tid,num}
    elseif type==G_troopType_platWarTroop1 then
        self.platWarTanks1[id]={tid,num}
    elseif type==G_troopType_platWarTroop2 then
        self.platWarTanks2[id]={tid,num}
    elseif type==G_troopType_platWarTroop3 then
        self.platWarTanks3[id]={tid,num}
    elseif type==G_troopType_defenceEnemy_troop1 then
        self.defenceEnemyTanks1[id]={tid,num}
    elseif type==G_troopType_defenceEnemy_troop2 then
        self.defenceEnemyTanks2[id]={tid,num}
    elseif type==G_troopType_defenceEnemy_troop3 then
        self.defenceEnemyTanks3[id]={tid,num}
    elseif type==G_troopType_defenceEnemy_troop4 then
        self.defenceEnemyTanks4[id]={tid,num}
    elseif G_checkAutoType(type) then
        self:setTankTroopsByPos(id, {tid,num}, type)
    end
end

--删除坦克tb
function tankVoApi:deleteTanksTbByType(type,id)
    if type==1 then
        self.defenseTanks[id]=nil
        self.defenseTanks[id]={}
    elseif type==2 then
        self.attackTanks[id]=nil
        self.attackTanks[id]={}
    elseif type==3 then
        self.storyTanks[id]=nil
        self.storyTanks[id]={}
    elseif type==4 then
        self.allianceWarTanks[id]=nil
        self.allianceWarTanks[id]={}

    elseif type==5 then
        self.arenaTanks[id]=nil
        self.arenaTanks[id]={}
    elseif type==6 then
        self.allianceWarHoldTanks[id]=nil
        self.allianceWarHoldTanks[id]={}
    elseif type==7 then
        self.serverWarTanks1[id]=nil
        self.serverWarTanks1[id]={}
    elseif type==8 then
        self.serverWarTanks2[id]=nil
        self.serverWarTanks2[id]={}
    elseif type==9 then
        self.serverWarTanks3[id]=nil
        self.serverWarTanks3[id]={}
    elseif type==10 then
        self.serverWarTeamTanks[id]=nil
        self.serverWarTeamTanks[id]={}
    elseif type==11 then
        self.expeditionTanks[id]=nil
        self.expeditionTanks[id]={}  
    elseif type==12 then
        self.bossbattleTanks[id]=nil
        self.bossbattleTanks[id]={}
    elseif type==13 then
        self.worldWarTanks1[id]=nil
        self.worldWarTanks1[id]={}
    elseif type==14 then
        self.worldWarTanks2[id]=nil
        self.worldWarTanks2[id]={}
    elseif type==15 then
        self.worldWarTanks3[id]=nil
        self.worldWarTanks3[id]={}
    elseif type==16 then
        self.alienMinesTanks[id]=nil
        self.alienMinesTanks[id]={}
    elseif type==17 then
        self.localWarTanks[id]=nil
        self.localWarTanks[id]={}
    elseif type==18 then
        self.localWarCurTanks[id]=nil
        self.localWarCurTanks[id]={}
    elseif type==19 then
        self.swAttackTanks[id]=nil
        self.swAttackTanks[id]={}
    elseif type==20 then
        self.swDefenceTanks[id]=nil
        self.swDefenceTanks[id]={}
    elseif type==24 then
        self.serverWarLocalTanks1[id]=nil
        self.serverWarLocalTanks1[id]={}
    elseif type==25 then
        self.serverWarLocalTanks2[id]=nil
        self.serverWarLocalTanks2[id]={}
    elseif type==26 then
        self.serverWarLocalTanks3[id]=nil
        self.serverWarLocalTanks3[id]={}
    elseif type==27 then
        self.serverWarLocalCurTanks1[id]=nil
        self.serverWarLocalCurTanks1[id]={}
    elseif type==28 then
        self.serverWarLocalCurTanks2[id]=nil
        self.serverWarLocalCurTanks2[id]={}
    elseif type==29 then
        self.serverWarLocalCurTanks3[id]=nil
        self.serverWarLocalCurTanks3[id]={}
    elseif type==30 then
        self.newYearBossTanks[id]=nil
        self.newYearBossTanks[id]={}
    elseif type==31 then
        self.allianceWar2CurTanks[id]=nil
        self.allianceWar2CurTanks[id]={}
    elseif type==32 then
        self.allianceWar2Tanks[id]=nil
        self.allianceWar2Tanks[id]={}
    elseif type==33 then
        self.dimensionalWarTanks[id]=nil
        self.dimensionalWarTanks[id]={}
    elseif type==34 then
        self.serverWarTeamCurTanks[id]=nil
        self.serverWarTeamCurTanks[id]={}
    elseif type==35 then
        self.alienWeaponTanks1[id]=nil
        self.alienWeaponTanks1[id]={}
    elseif type==36 then
        self.alienWeaponTanks2[id]=nil
        self.alienWeaponTanks2[id]={}
    elseif type==37 then
        self.alienWeaponTanks3[id]=nil
        self.alienWeaponTanks3[id]={}
    elseif type==38 then
        self.alienWeaponRobTanks[id]=nil
        self.alienWeaponRobTanks[id]={}
    elseif type==39 then
        self.alienWeaponExploreTanks[id]=nil
        self.alienWeaponExploreTanks[id]={}
    elseif type==40 then
        self.killRaceTanks[id]=nil
        self.killRaceTanks[id]={}
    elseif type==41 then
        self.oceanExpeditionFleet[id]=nil
        self.oceanExpeditionFleet[id]={}
    elseif type==42 then
        self.medalTanks[id] = nil
        self.medalTanks[id] = {}
    elseif type==43 then
        self.greatRouteFleet[id]=nil
        self.greatRouteFleet[id]={}
    elseif type==44 then
        self.alienTowerFleet[id]=nil
        self.alienTowerFleet[id]={}
    elseif type==45 then --军团锦标赛个人战部队
        self.championshipWarPersonalTanks[id]=nil
        self.championshipWarPersonalTanks[id]={}
    elseif type==46 then --军团锦标赛军团战个人部队
        self.championshipWarTanks[id]=nil
        self.championshipWarTanks[id]={}
    elseif type==47 then
        self.playChallengeTanks[id]=nil
        self.playChallengeTanks[id] = {}
    elseif type==48 then
        self.playEliteTanks[id] = nil
        self.playEliteTanks[id] = {}
    elseif type==49 then
        self.playExploreTanks[id] = nil
        self.playExploreTanks[id] = {}
    elseif type==50 then
        self.playMedalTanks[id] = nil
        self.playMedalTanks[id] = {}
    elseif type==51 then
        self.medalAcTanks[id]=nil
        self.medalAcTanks[id]={}
    elseif type==G_FIGHT_TYPE_4TH then
        self.ac4thTanks[id]=nil
        self.ac4thTanks[id]={}
    elseif type==G_warDirector_fleetType then
        self.warDirectFleets[id] = nil
        self.warDirectFleets[id] = {}
    elseif type==G_troopType_unionDrill1 then
        self.unionDrillDenfenseFleet[id]=nil
        self.unionDrillDenfenseFleet[id]={}
    elseif type==G_troopType_unionDrill2 then
        self.unionDrillAttackFleet[id]=nil
        self.unionDrillAttackFleet[id]={}
    elseif type==G_troopType_peakArena1 then
        self.peakArenaDefenseFleet[id]=nil
        self.peakArenaDefenseFleet[id]={}
    elseif type==G_troopType_peakArena2 then
        self.peakArenaAttackFleet[id]=nil
        self.peakArenaAttackFleet[id]={}
    elseif type==G_troopType_platWarTroop1 then
        self.platWarTanks1[id]=nil
        self.platWarTanks1[id]={}
    elseif type==G_troopType_platWarTroop2 then
        self.platWarTanks2[id]=nil
        self.platWarTanks2[id]={}
    elseif type==G_troopType_platWarTroop3 then
        self.platWarTanks3[id]=nil
        self.platWarTanks3[id]={}
    elseif type==G_troopType_defenceEnemy_troop1 then
        self.defenceEnemyTanks1[id]=nil
        self.defenceEnemyTanks1[id]={}
    elseif type==G_troopType_defenceEnemy_troop2 then
        self.defenceEnemyTanks2[id]=nil
        self.defenceEnemyTanks2[id]={}
    elseif type==G_troopType_defenceEnemy_troop3 then
        self.defenceEnemyTanks3[id]=nil
        self.defenceEnemyTanks3[id]={}
    elseif type==G_troopType_defenceEnemy_troop4 then
        self.defenceEnemyTanks4[id]=nil
        self.defenceEnemyTanks4[id]={}
    elseif G_checkAutoType(type) then
        self:setTankTroopsByPos(id, {}, type)
    end
end

--部队对应场次关系,如{1,3,2} 第一场对应部队1的，第二场对应部队3，第三场对应部队2
function tankVoApi:getServerWarFleetIndexTb()
    return self.serverWarFleetIndexTb
end

function tankVoApi:setServerWarFleetIndexTb(fleetIndexTb)
    self.serverWarFleetIndexTb=fleetIndexTb
end

function tankVoApi:getServerWarFleetIndex(index)
    return self.serverWarFleetIndexTb[index]
end

--index1和index2场的部队调换，如把第1场和第2场的部队调换
function tankVoApi:setServerWarFleetIndex(index1,index2,fleetIndexTb)
    if fleetIndexTb then
        local temp=fleetIndexTb[index2]
        fleetIndexTb[index2]=fleetIndexTb[index1]
        fleetIndexTb[index1]=temp
    else
        local temp=self:getServerWarFleetIndex(index2)
        self.serverWarFleetIndexTb[index2]=self:getServerWarFleetIndex(index1)
        self.serverWarFleetIndexTb[index1]=temp
    end
end

--根据场次取部队
function tankVoApi:getServerWarFleetByIndex(index,fleetIndexTab)
    local idx=self:getServerWarFleetIndex(index)
    if fleetIndexTab and fleetIndexTab[index] then
        idx=fleetIndexTab[index]
    end
    return self["serverWarTanks"..idx]
end

--设置哪一场的部队
function tankVoApi:setServerWarFleetByIndex(index,fleetInfo,fleetIndexTab)
    local idx=self:getServerWarFleetIndex(index)
    if fleetIndexTab and fleetIndexTab[index] then
        idx=fleetIndexTab[index]
    end
    self["serverWarTanks"..idx]=fleetInfo
end

--显示1~6位置第一个有tank的tankId
--根据场次取部队
function tankVoApi:getFirstTankIdByIndex(index,fleetIndexTab)
    local tankId=nil
    local tanksTab=self:getServerWarFleetByIndex(index,fleetIndexTab)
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

--世界争霸是否至少设置一支部队
function tankVoApi:serverWarIsSetFleet()
    local isSet=false
    for i=1,3 do
        if self["serverWarTanks"..i] then
            local serverWarTanks=self["serverWarTanks"..i]
            for k,v in pairs(serverWarTanks) do
                if v and SizeOfTable(v)>0 then
                    isSet=true
                end
            end
        end
    end
    return isSet
end

function tankVoApi:serverWarAllSetFleet()
    local isSet=true
    for i=1,3 do
        if self["serverWarTanks"..i] then
            local tanks=self["serverWarTanks"..i]
            if SizeOfTable(tanks)==0 then
                isSet=false
            elseif SizeOfTable(tanks)>0 then
                local tempIsSet=false
                for k,v in pairs(tanks) do
                    if v and SizeOfTable(v)>0 then
                        tempIsSet=true
                    end
                end
                if tempIsSet==false then
                    isSet=false
                end
            end
        end
    end
    return isSet
end

function tankVoApi:serverWarTeamIsSetFleet()
    local isSet=true
    if self.serverWarTeamTanks then
        local tanks=self.serverWarTeamTanks
        if SizeOfTable(tanks)==0 then
            isSet=false
        elseif SizeOfTable(tanks)>0 then
            local tempIsSet=false
            for k,v in pairs(tanks) do
                if v and SizeOfTable(v)>0 then
                    tempIsSet=true
                end
            end
            if tempIsSet==false then
                isSet=false
            end
        end
    end
    return isSet
end

function tankVoApi:getProductTime(tankid,bid,addValue)
    local alienTechSpeedUp=0
    if tankid and base.richMineOpen==1 and base.alien==1 and alienTechVoApi and alienTechVoApi.getProduceSpeedUpTb then
        local speedUpTb=alienTechVoApi:getProduceSpeedUpTb()
        local techId=speedUpTb["a"..tankid]
        local tLevel=alienTechVoApi:getTechLevel(techId) or 0
        if alienTechCfg and alienTechCfg.talent and alienTechCfg.talent[techId] and alienTechCfg.talent[techId][alienTechCfg.keyCfg.value] and techId and tLevel>0 then
            local valueTb=alienTechCfg.talent[techId][alienTechCfg.keyCfg.value]
            if valueTb[tLevel] and valueTb[tLevel][200] then
                alienTechSpeedUp=valueTb[tLevel][200] or 0
            end
        end
    end
    local productTankSpeed=playerCfg.productTankSpeed[playerVoApi:getVipLevel()+1]
    --区域战buff
    local buffValue=0
    if localWarVoApi then
        local buffType=6
        local buffTab=localWarVoApi:getSelfOffice()
        if G_getHasValue(buffTab,buffType)==true then
            buffValue=G_getLocalWarBuffValue(buffType)
        end
    end
    --超级装备技能提升
    local sEquipValue = 0
    if base.superEquipSwitch == 1 then
        sEquipValue = superEquipVoApi:getSkillValue(2)
    end

    if addValue then
        sEquipValue=sEquipValue+addValue
    end

    local battleBuff,skillBuff=warStatueVoApi:getTotalWarStatueAddedBuff("madeShipSpeed")
    local warStatueBuff=skillBuff.madeShipSpeed or 0 --战争塑像的加成
    
    local timeConsume=math.ceil((tonumber(tankCfg[tankid].timeConsume)-alienTechSpeedUp)/(1+(buildingVoApi:getBuildiingVoByBId(bid).level-1)*0.05+productTankSpeed+buffValue+sEquipValue+warStatueBuff))
    return timeConsume
end

function tankVoApi:getTankUpgradeTime(tankid,bid,addValue)
    local alienTechSpeedUp=0
    if tankid and base.richMineOpen==1 and base.alien==1 and alienTechVoApi and alienTechVoApi.getProduceSpeedUpTb then
        local speedUpTb=alienTechVoApi:getProduceSpeedUpTb()
        local techId=speedUpTb["a"..tankid]
        local tLevel=alienTechVoApi:getTechLevel(techId) or 0
        if alienTechCfg and alienTechCfg.talent and alienTechCfg.talent[techId] and alienTechCfg.talent[techId][alienTechCfg.keyCfg.value] and techId and tLevel>0 then
            local valueTb=alienTechCfg.talent[techId][alienTechCfg.keyCfg.value]
            if valueTb[tLevel] and valueTb[tLevel][200] then
                alienTechSpeedUp=valueTb[tLevel][200] or 0
            end
        end
    end
    local refitTankSpeed=playerCfg.refitTankSpeed[playerVoApi:getVipLevel()+1]
    --区域战buff
    local buffValue=0
    if localWarVoApi then
        local buffType=6
        local buffTab=localWarVoApi:getSelfOffice()
        if G_getHasValue(buffTab,buffType)==true then
            buffValue=G_getLocalWarBuffValue(buffType)
        end
    end
    --超级装备技能提升
    local sEquipValue = 0
    if base.superEquipSwitch == 1 then
        sEquipValue = superEquipVoApi:getSkillValue(3)
    end

    if addValue then
        sEquipValue=sEquipValue+addValue
    end

    local battleBuff,skillBuff=warStatueVoApi:getTotalWarStatueAddedBuff("madeShipSpeed")
    local warStatueBuff=skillBuff.madeShipSpeed or 0 --战争塑像的加成
    
    local timeConsume=math.ceil((tonumber(tankCfg[tankid].upgradeTimeConsume)-alienTechSpeedUp)/(1+(buildingVoApi:getBuildiingVoByBId(bid).level-1)*0.05+refitTankSpeed+buffValue+sEquipValue+warStatueBuff))

    return timeConsume
end

-------------------世界争霸以下-------------------
--部队对应场次关系,如{1,3,2} 第一场对应部队1的，第二场对应部队3，第三场对应部队2
function tankVoApi:getFleetIndexTb()
    return self.worldWarFleetIndexTb
end
function tankVoApi:setFleetIndexTb(fleetIndexTb)
    self.worldWarFleetIndexTb=fleetIndexTb
end
function tankVoApi:getFleetIndex(index)
    return self.worldWarFleetIndexTb[index]
end
--index1和index2场的部队调换，如把第1场和第2场的部队调换
function tankVoApi:setFleetIndex(index1,index2,fleetIndexTb)
    if fleetIndexTb then
        local temp=fleetIndexTb[index2]
        fleetIndexTb[index2]=fleetIndexTb[index1]
        fleetIndexTb[index1]=temp
    else
        local temp=self:getFleetIndex(index2)
        self.worldWarFleetIndexTb[index2]=self:getFleetIndex(index1)
        self.worldWarFleetIndexTb[index1]=temp
    end
end
--根据场次取部队
function tankVoApi:getFleetByIndex(index,fleetIndexTab)
    local idx=self:getFleetIndex(index)
    if fleetIndexTab and fleetIndexTab[index] then
        idx=fleetIndexTab[index]
    end
    return self["worldWarTanks"..idx]
end
--设置哪一场的部队
function tankVoApi:setFleetByIndex(index,fleetInfo,fleetIndexTab)
    local idx=self:getFleetIndex(index)
    if fleetIndexTab and fleetIndexTab[index] then
        idx=fleetIndexTab[index]
    end
    self["worldWarTanks"..idx]=fleetInfo
end
--世界争霸是否至少设置一支部队
function tankVoApi:worldWarIsSetFleet()
    local isSet=false
    for i=1,3 do
        if self["worldWarTanks"..i] then
            local worldWarTanks=self["worldWarTanks"..i]
            for k,v in pairs(worldWarTanks) do
                if v and SizeOfTable(v)>0 then
                    isSet=true
                end
            end
        end
    end
    return isSet
end
--世界争霸扣除坦克数 -- 此方法与setFleetCostTanks一模一样，以后都使用setFleetCostTanks
--oldTanks：原有阵型，newTanks：新阵型
function tankVoApi:worldWarCostTanks(oldTanks,newTanks)
    return self:setFleetCostTanks(oldTanks,newTanks)
end
--显示1~6位置第一个有tank的tankId
--根据场次取部队
function tankVoApi:getTankIdByIndex(index,fleetIndexTab,fleetType)
    local tankId=nil
    local tanksTab
    if fleetType >= G_FIGHT_TYPE_WORLDWAR1 and fleetType <= G_FIGHT_TYPE_WORLDWAR3 then
        tanksTab = self:getFleetByIndex(index,fleetIndexTab)
    elseif fleetType >= G_troopType_platWarTroop1 and fleetType <= G_troopType_platWarTroop3 then
        tanksTab = self:getPlatWarFleetByIndex(index,fleetIndexTab)
    elseif fleetType >= G_troopType_defenceEnemy_troop1 and fleetType <= G_troopType_defenceEnemy_troop4 then
        tanksTab = self:getDefenceEnemyFleetByIndex(index,fleetIndexTab)
    end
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

function tankVoApi:getWorldWarTempTanks()
    if self.worldWarTempTanks then
        return self.worldWarTempTanks
    else
        return {}
    end
end
function tankVoApi:setWorldWarTempTanks(worldWarTempTanks)
    self.worldWarTempTanks=G_clone(worldWarTempTanks)
end

-- 清空世界争霸的舰队
function tankVoApi:clearWorldWarFleets()
    tankVoApi:clearTanksTbByType(13)
    tankVoApi:clearTanksTbByType(14)
    tankVoApi:clearTanksTbByType(15)
    self.worldWarTempTanks={}
    self.worldWarFleetIndexTb={1,2,3}
end

-------------------世界争霸以上-------------------
function tankVoApi:isHasTank()
    if SizeOfTable(self.allTanks)>0 then
        return true
    else
        return false
    end

end


--扣除坦克数
--oldTanks：原有阵型，newTanks：新阵型
-- 注意！！！！！判断船阵型是否有变化有新的单一函数：tankVoApi:checkFleetChanged()
function tankVoApi:setFleetCostTanks(oldTanks,newTanks)
    local showCostTanks={}
    local costTanks={}
    local isSame=true
    for k,v in pairs(newTanks) do
        if v and v[1] and v[2] then
            local tid=v[1]
            local num=v[2]
            if num and num>0 then
                if costTanks[tid] then
                    costTanks[tid]=costTanks[tid]+num
                else
                    costTanks[tid]=num
                end
            end
        end
    end
    for k,v in pairs(oldTanks) do
        if newTanks[k] then
            local newTank=newTanks[k]
            if v[1]~=newTank[1] or v[2]~=newTank[2] then
                isSame=false
            end
        else
            isSame=false
        end
        if v and v[1] and v[2] then
            local tid=v[1]
            local num=v[2]
            if costTanks[tid] then
                costTanks[tid]=costTanks[tid]-num
                if costTanks[tid]<0 then
                    costTanks[tid]=0
                end
            end
        end
    end
    for k,v in pairs(costTanks) do
        if v and v>0 then
            table.insert(showCostTanks,{k,v})
        end
    end
    if showCostTanks and SizeOfTable(showCostTanks)>0 then
        local function sortFunc(a,b)
            if a and b and a[1] and b[1] then
                local aid=(tonumber(a[1]) or tonumber(RemoveFirstChar(a[1])))
                local bid=(tonumber(b[1]) or tonumber(RemoveFirstChar(b[1])))
                return tonumber(tankCfg[aid].sortId)>tonumber(tankCfg[bid].sortId)
            end
        end
        table.sort(showCostTanks,sortFunc)
    end
    return showCostTanks,isSame
end

-- 普通坦克升级成精英坦克面板
function tankVoApi:showTankUpgrade(layerNum,data,callBack)
    require "luascript/script/game/scene/gamedialog/commonUpEliteSmallDialog"
    local dialog = commonUpEliteSmallDialog:new(data)
    dialog:init(layerNum,callBack)
end

--获取单个坦克的战斗力，这个方法与上面的getBestTanksFighting的区别是与后台逻辑保持一致
function tankVoApi:getSingleTankFighting(tankID,superEquipId)
    local fighting=tonumber(tankCfg[tankID].fighting)
    local per = {}
    local tankType = tonumber(tankCfg[tankID].type)
    --技能加成
    for key,cfg in pairs(playerSkillCfg.skillList) do
        local flag=false
        for k,v in pairs(cfg.skillBaseType) do
            if(v==tankType)then
                flag=true
                break
            end
        end
        if(flag)then
            local attributeType = tonumber(cfg.attributeType)
            if(attributeType)then
                if(attributeType==201 or attributeType==202)then
                    per[attributeType] = (per[attributeType] or 1) + skillVoApi:getSkillAddPerById(key)/200
                else
                    per[attributeType] = (per[attributeType] or 1) + skillVoApi:getSkillAddPerById(key)/4
                end
            end
        end
    end
    --军团技能加成，只有11~14才加战斗力
    for i=1,4 do
        local id=10 + i
        local lv=allianceSkillVoApi:getSkillLevel(id)
        if(lv>0)then
            local attributeType=tonumber(allianceSkillCfg[id]["attributeType"])
            per[attributeType] = (per[attributeType] or 1) +  tonumber(allianceSkillCfg[id]["value"][lv])/400
        end
    end
    --科技加成
    for key,cfg in pairs(techCfg) do
        if(cfg.baseType==tankType)then
            local attributeType = tonumber(cfg.attributeType)
            per[attributeType] = (per[attributeType] or 1) +  technologyVoApi:getAddPerById(cfg.sid)/400
        end
    end
    --配件加成
    if(base.ifAccessoryOpen==1)then
        local acc2TankType = {[1]=1,[2]=2,[4]=3,[8]=4}
        local accAttMap={[1]=100,[2]=108,[3]=201,[4]=202,[5]=110,[6]=111,[7]=211,[8]=212,[9]=213,[10]=214,[11]=221,[12]=222,[13]=223,[14]=224}
        local accAtt=accessoryVoApi:getTankAttAdd(tankType)
        for key,value in pairs(accAtt) do
            local attributeType=accAttMap[key]
            if(attributeType==201 or attributeType==202)then
                per[attributeType] = (per[attributeType] or 1) + value/200
            elseif(attributeType==110 or attributeType==111 or attributeType==100 or attributeType==108)then
                per[attributeType] = (per[attributeType] or 1) + value/400
            --这几个属性不算战斗力
            elseif(attributeType==211 or attributeType==212 or attributeType==213 or attributeType==214 or attributeType==221 or attributeType==222 or attributeType==223 or attributeType==224)then
            else
                per[attributeType] = (per[attributeType] or 1) + value/4
            end
        end
    end
    --军衔加成
    require "luascript/script/config/gameconfig/rankCfg"
    if(playerVoApi:getRank()>0 and rankCfg.rank[playerVoApi:getRank()])then
        per[100] = (per[100] or 1) + (rankCfg.rank[playerVoApi:getRank()].attAdd[1])/4
        per[108] = (per[108] or 1) + (rankCfg.rank[playerVoApi:getRank()].attAdd[2])/4
    end
    --关卡buff加成
    local checkpointAdd=checkPointVoApi:getTechAddNum()
    for cid,addvalue in pairs(checkpointAdd) do
        local attributeType=challengeTechCfg["c"..cid].attributeType
        if(attributeType)then
            per[attributeType] = (per[attributeType] or 1) +  addvalue/4
        end
    end
    --异星科技加成
    local accuracy,evade,crit,anticrit,dmg,maxhp,critDmg,decritDmg,armor,arp,skill,alienBuffAttackAdd,alienBuffLifeAdd=0,0,0,0,0,0,0,0,0,0,0,0,0
    if base.alien==1 and base.richMineOpen==1 and alienTechVoApi and alienTechVoApi.getAlienAddAttr then
        accuracy,evade,crit,anticrit,dmg,maxhp,critDmg,decritDmg,armor,arp,skill,alienBuffAttackAdd,alienBuffLifeAdd=alienTechVoApi:getAlienAddAttr(tankID)
    end
    if warTechVoApi:checkOpen(false) == true then
        local aTb = warTechVoApi:getBaseAttAddTb(tankID)
        if aTb.maxhp then
            maxhp = maxhp + aTb.maxhp*warTechVoApi:getConfig("pr")
        end
        if aTb.dmg then
            dmg = dmg + aTb.dmg*warTechVoApi:getConfig("pr")
        end
    end

    -- 异星buff加成,不加在基础值上
    per[100] = (per[100] or 1) + alienBuffAttackAdd/4
    per[108] = (per[108] or 1) + alienBuffLifeAdd/4

    -- 异星战略加成
    if alienArmsVoApi:isOpen()==true then
        local attTb = alienArmsVoApi:getAddAttByFleetType(tankID)
        if attTb.dmg then -- 异星战略攻击加成,不加在基础值上
            per[100] = (per[100] or 1) + attTb.dmg/4
        end
        if attTb.maxhp then -- 异星战略血量加成,不加在基础值上
            per[108] = (per[108] or 1) + attTb.maxhp/4
        end
        if attTb.accuracy then
            accuracy = accuracy + attTb.accuracy*100
        end
        if attTb.evade then
            evade = evade + attTb.evade*100
        end
        if attTb.crit then
            crit = crit + attTb.crit*100
        end
        if attTb.anticrit then
            anticrit = anticrit + attTb.anticrit*100
        end
        if attTb.arp then
            arp = arp + attTb.arp
        end
        if attTb.armor then
            armor = armor + attTb.armor
        end
        if attTb.critDmg then
            critDmg = critDmg + attTb.critDmg*100
        end
        if attTb.decritDmg then
            decritDmg = decritDmg + attTb.decritDmg*100
        end
    end

    -- 战舰涂装
    if boatSkinVoApi:isOpen()==true then
        local attTb = boatSkinVoApi:getAttUpByFleetKey(tankID)
        if attTb.dmg then -- 战舰涂装攻击加成,不加在基础值上
            per[100] = (per[100] or 1) + attTb.dmg/4
        end
        if attTb.maxhp then -- 战舰涂装血量加成,不加在基础值上
            per[108] = (per[108] or 1) + attTb.maxhp/4
        end
        if attTb.accuracy then
            accuracy = accuracy + attTb.accuracy*100
        end
        if attTb.evade then
            evade = evade + attTb.evade*100
        end
        if attTb.crit then
            crit = crit + attTb.crit*100
        end
        if attTb.anticrit then
            anticrit = anticrit + attTb.anticrit*100
        end
        if attTb.arp then
            arp = arp + attTb.arp
        end
        if attTb.armor then
            armor = armor + attTb.armor
        end
        if attTb.critDmg then
            critDmg = critDmg + attTb.critDmg*100
        end
        if attTb.decritDmg then
            decritDmg = decritDmg + attTb.decritDmg*100
        end
    end

    -- 战争指挥部
    if warDirectorVoApi:isOpen()==true then
        local attTb = warDirectorVoApi:getSystemAddAtt(warDirectorVoApi:getBuildLevel(),true)
        if attTb.dmg then -- 战舰涂装攻击加成,不加在基础值上
            per[100] = (per[100] or 1) + attTb.dmg/4
        end
        if attTb.maxhp then -- 战舰涂装血量加成,不加在基础值上
            per[108] = (per[108] or 1) + attTb.maxhp/4
        end
        if attTb.accuracy then
            accuracy = accuracy + attTb.accuracy*100
        end
        if attTb.evade then
            evade = evade + attTb.evade*100
        end
        if attTb.crit then
            crit = crit + attTb.crit*100
        end
        if attTb.anticrit then
            anticrit = anticrit + attTb.anticrit*100
        end
        if attTb.arp then
            arp = arp + attTb.arp
        end
        if attTb.armor then
            armor = armor + attTb.armor
        end
        if attTb.critDmg then
            critDmg = critDmg + attTb.critDmg*100
        end
        if attTb.decritDmg then
            decritDmg = decritDmg + attTb.decritDmg*100
        end
    end

    -- 精锐训练场
    if eliteShipVoApi:isOpen()==true then
        local attTb = eliteShipVoApi:getBuildProperty(nil,nil,"a"..tankID)
        if attTb.dmg then -- 战舰涂装攻击加成,不加在基础值上
            per[100] = (per[100] or 1) + attTb.dmg/4
        end
        if attTb.maxhp then -- 战舰涂装血量加成,不加在基础值上
            per[108] = (per[108] or 1) + attTb.maxhp/4
        end
        if attTb.accuracy then
            accuracy = accuracy + attTb.accuracy*100
        end
        if attTb.evade then
            evade = evade + attTb.evade*100
        end
        if attTb.crit then
            crit = crit + attTb.crit*100
        end
        if attTb.anticrit then
            anticrit = anticrit + attTb.anticrit*100
        end
        if attTb.arp then
            arp = arp + attTb.arp
        end
        if attTb.armor then
            armor = armor + attTb.armor
        end
        if attTb.critDmg then
            critDmg = critDmg + attTb.critDmg*100
        end
        if attTb.decritDmg then
            decritDmg = decritDmg + attTb.decritDmg*100
        end
    end

    -- 配件反应堆加成
    if reactorVoApi:isOpen()==true then
        local attTb = reactorVoApi:getFleetAddAtt()
        if attTb.dmg then -- 异星战略攻击加成,不加在基础值上
            per[100] = (per[100] or 1) + attTb.dmg/4
        end
        if attTb.hp then -- 异星战略血量加成,不加在基础值上
            per[108] = (per[108] or 1) + attTb.hp/4
        end
        if attTb.accuracy then
            accuracy = accuracy + attTb.accuracy*100
        end
        if attTb.evade then
            evade = evade + attTb.evade*100
        end
        if attTb.crit then
            crit = crit + attTb.crit*100
        end
        if attTb.anticrit then
            anticrit = anticrit + attTb.anticrit*100
        end
        if attTb.arp then
            arp = arp + attTb.arp
        end
        if attTb.armor then
            armor = armor + attTb.armor
        end
        if attTb.critDmg then
            critDmg = critDmg + attTb.critDmg*100
        end
        if attTb.decritDmg then
            decritDmg = decritDmg + attTb.decritDmg*100
        end
    end

    -- 协同指挥
    if coordinationCommandVoApi:checkSwitchOpen(false) == true and coordinationCommandVoApi:checkStarCountEnough(false) == true then
        local attrbuteInfo = coordinationCommandVoApi:getMainAttInfo()
        local attTb = attrbuteInfo.cur or {}
        if attTb.dmg then -- 战舰涂装攻击加成,不加在基础值上
            per[100] = (per[100] or 1) + attTb.dmg/4
        end
        if attTb.maxhp then -- 战舰涂装血量加成,不加在基础值上
            per[108] = (per[108] or 1) + attTb.maxhp/4
        end
        if attTb.accuracy then
            accuracy = accuracy + attTb.accuracy*100
        end
        if attTb.evade then
            evade = evade + attTb.evade*100
        end
        if attTb.crit then
            crit = crit + attTb.crit*100
        end
        if attTb.anticrit then
            anticrit = anticrit + attTb.anticrit*100
        end
        if attTb.arp then
            arp = arp + attTb.arp
        end
        if attTb.armor then
            armor = armor + attTb.armor
        end
        if attTb.critDmg then
            critDmg = critDmg + attTb.critDmg*100
        end
        if attTb.decritDmg then
            decritDmg = decritDmg + attTb.decritDmg*100
        end
    end

    -- 军装制作技术
    if armyUniformTechVoApi:checkOpen(false) == true then
        local attTb = armyUniformTechVoApi:getCurAttInfo()
        if attTb.accuracy then
            accuracy = accuracy + attTb.accuracy*100
        end
        if attTb.evade then
            evade = evade + attTb.evade*100
        end
        if attTb.crit then
            crit = crit + attTb.crit*100
        end
        if attTb.anticrit then
            anticrit = anticrit + attTb.anticrit*100
        end
        if attTb.arp then
            arp = arp + attTb.arp
        end
        if attTb.armor then
            armor = armor + attTb.armor
        end
    end

    -- 战争传记
    if warTaleVoApi:isOpen() == true then
        local attTb = warTaleVoApi:getSysBuff()

        if attTb.maxhp then
            per[108] = (per[108] or 1) + attTb.maxhp/4
        end
        if attTb.anticrit then
            anticrit = anticrit + attTb.anticrit*100
        end
        if attTb.evade then
            evade = evade + attTb.evade*100
        end
        if attTb.armor then
            armor = armor + attTb.armor
        end
        if attTb.arp then
            arp = arp + attTb.arp
        end
        if attTb.accuracy then
            accuracy = accuracy + attTb.accuracy*100
        end
        if attTb.crit then
            crit = crit + attTb.crit*100
        end
        if attTb.dmg then
            per[100] = (per[100] or 1) + attTb.dmg/4
        end
    end

    -- 天梯科技
    if warTechVoApi:checkOpen(false) == true then
        local warTechAttUp = warTechVoApi:getAttTb()
        if warTechAttUp.maxhp then
            per[108] = (per[108] or 1) + warTechAttUp.maxhp/4
        end
        if warTechAttUp.dmg then
            per[100] = (per[100] or 1) + warTechAttUp.dmg/4
        end
        if warTechAttUp.accuracy then
            accuracy = accuracy + warTechAttUp.accuracy*100
        end
        if warTechAttUp.evade then
            evade = evade + warTechAttUp.evade*100
        end
        if warTechAttUp.crit then
            crit = crit + warTechAttUp.crit*100
        end
        if warTechAttUp.anticrit then
            anticrit = anticrit + warTechAttUp.anticrit*100
        end
        if warTechAttUp.arp then
            arp = arp + warTechAttUp.arp
        end
        if warTechAttUp.armor then
            armor = armor + warTechAttUp.armor
        end
    end

    -- vip14以上所有舰队属性加成
    local vipAddAttr = playerVoApi:getVipAddAttrForFleet()
    if SizeOfTable(vipAddAttr) > 0 then
        if vipAddAttr.dmg then
            per[100] = (per[100] or 1) + vipAddAttr.dmg/4
        end
        if vipAddAttr.maxhp then
            per[108] = (per[108] or 1) + vipAddAttr.maxhp/4
        end
        if vipAddAttr.arp then
            arp = arp + vipAddAttr.arp
        end
        if vipAddAttr.armor then
            armor = armor + vipAddAttr.armor
        end

    end

    -- 王者之争科技属性加成
    if kingBattleVoApi:isOpen() == true then
        local attTb = kingBattleVoApi:getTechAddAtt()
        if attTb.dmg then -- 异星战略攻击加成,不加在基础值上
            per[100] = (per[100] or 1) + attTb.dmg/4
        end
        if attTb.hp then -- 异星战略血量加成,不加在基础值上
            per[108] = (per[108] or 1) + attTb.hp/4
        end
        if attTb.accuracy then
            accuracy = accuracy + attTb.accuracy*100
        end
        if attTb.evade then
            evade = evade + attTb.evade*100
        end
        if attTb.crit then
            crit = crit + attTb.crit*100
        end
        if attTb.anticrit then
            anticrit = anticrit + attTb.anticrit*100
        end
        if attTb.arp then
            arp = arp + attTb.arp
        end
        if attTb.armor then
            armor = armor + attTb.armor
        end
        if attTb.critDmg then
            critDmg = critDmg + attTb.critDmg*100
        end
        if attTb.decritDmg then
            decritDmg = decritDmg + attTb.decritDmg*100
        end
    end

    -- 船坞改造厂加成
    if dockRefitVoApi:checkOpen()==true then
        local attTb = dockRefitVoApi:getAllAtt()
        if attTb.dmg then -- 异星战略攻击加成,不加在基础值上
            per[100] = (per[100] or 1) + attTb.dmg/4
        end
        if attTb.hp then -- 异星战略血量加成,不加在基础值上
            per[108] = (per[108] or 1) + attTb.hp/4
        end
        if attTb.accuracy then
            accuracy = accuracy + attTb.accuracy*100
        end
        if attTb.evade then
            evade = evade + attTb.evade*100
        end
        if attTb.crit then
            crit = crit + attTb.crit*100
        end
        if attTb.anticrit then
            anticrit = anticrit + attTb.anticrit*100
        end
        if attTb.arp then
            arp = arp + attTb.arp
        end
        if attTb.armor then
            armor = armor + attTb.armor
        end
        if attTb.critDmg then
            critDmg = critDmg + attTb.critDmg*100
        end
        if attTb.decritDmg then
            decritDmg = decritDmg + attTb.decritDmg*100
        end
    end

    -- 战舰档案加成
    if shipArcVoApi:checkSysOpen() == true then
        local attTb = shipArcVoApi:getShipAttByType(tankType, true)
        if attTb.dmg then
            per[100] = (per[100] or 1) + attTb.dmg/4
        end
        if attTb.hp then
            per[108] = (per[108] or 1) + attTb.hp/4
        end
        if attTb.accuracy then
            accuracy = accuracy + attTb.accuracy*100
        end
        if attTb.crit then
            crit = crit + attTb.crit*100
        end
        if attTb.arp then
            arp = arp + attTb.arp
        end
        if attTb.evade then
            evade = evade + attTb.evade*100
        end
        if attTb.anticrit then
            anticrit = anticrit + attTb.anticrit*100
        end
        if attTb.armor then
            armor = armor + attTb.armor
        end
        if attTb.critDmg then
            critDmg = critDmg + attTb.critDmg*100
        end
        if attTb.decritDmg then
            decritDmg = decritDmg + attTb.decritDmg*100
        end
    end

    -- 间谍系统
    if spyVoApi:isOpen()==true then
        local attTb = spyVoApi:getSysAtt()
        if attTb.dmg then -- 异星战略攻击加成,不加在基础值上
            per[100] = (per[100] or 1) + attTb.dmg/4
        end
        if attTb.hp then -- 异星战略血量加成,不加在基础值上
            per[108] = (per[108] or 1) + attTb.hp/4
        end
        if attTb.accuracy then
            accuracy = accuracy + attTb.accuracy*100
        end
        if attTb.evade then
            evade = evade + attTb.evade*100
        end
        if attTb.crit then
            crit = crit + attTb.crit*100
        end
        if attTb.anticrit then
            anticrit = anticrit + attTb.anticrit*100
        end
        if attTb.arp then
            arp = arp + attTb.arp
        end
        if attTb.armor then
            armor = armor + attTb.armor
        end
        if attTb.critDmg then
            critDmg = critDmg + attTb.critDmg*100
        end
        if attTb.decritDmg then
            decritDmg = decritDmg + attTb.decritDmg*100
        end
    end

    -- 名片
    if playerVoApi:checkCardOpen(false) then
        local attTb = playerVoApi:getCardUseAtt(tankCfg[tankID].type)
        if attTb.dmg then
            per[100] = (per[100] or 1) + attTb.dmg/4
        end
        if attTb.maxhp then
            per[108] = (per[108] or 1) + attTb.maxhp/4
        end
        
        if attTb.accuracy then
            accuracy = accuracy + attTb.accuracy*100
        end
        if attTb.evade then
            evade = evade + attTb.evade*100
        end
        if attTb.crit then
            crit = crit + attTb.crit*100
        end
        if attTb.anticrit then
            anticrit = anticrit + attTb.anticrit*100
        end
        if attTb.arp then
            arp = arp + attTb.arp
        end
        if attTb.armor then
            armor = armor + attTb.armor
        end
        if attTb.critDmg then
            critDmg = critDmg + attTb.critDmg*100
        end
        if attTb.decritDmg then
            decritDmg = decritDmg + attTb.decritDmg*100
        end
    end

    -- 负熵
    if entropyVoApi:checkSwitchOpen() == true then
        local tankType
        if tankCfg and tankCfg[tankID] and tankCfg[tankID].type then
            tankType = tonumber(tankCfg[tankID].type)
        end
        local attTb = entropyVoApi:getTotalAtt(tankType)
        if attTb then
            if attTb.dmg then -- 异星战略攻击加成,不加在基础值上
                per[100] = (per[100] or 1) + attTb.dmg/4
            end
            if attTb.hp then -- 异星战略血量加成,不加在基础值上
                per[108] = (per[108] or 1) + attTb.hp/4
            end
            if attTb.accuracy then
                accuracy = accuracy + attTb.accuracy*100
            end
            if attTb.evade then
                evade = evade + attTb.evade*100
            end
            if attTb.crit then
                crit = crit + attTb.crit*100
            end
            if attTb.anticrit then
                anticrit = anticrit + attTb.anticrit*100
            end
            if attTb.arp then
                arp = arp + attTb.arp
            end
            if attTb.armor then
                armor = armor + attTb.armor
            end
            if attTb.critDmg then
                critDmg = critDmg + attTb.critDmg*100
            end
            if attTb.decritDmg then
                decritDmg = decritDmg + attTb.decritDmg*100
            end
        end
    end
    
    -- 深海秘宝
    if relicVoApi:checkOpen()==true then
        local attTb = relicVoApi:getAttByFleetId(tankID)
        if attTb.dmg then -- 异星战略攻击加成,不加在基础值上
            per[100] = (per[100] or 1) + attTb.dmg/4
        end
        if attTb.hp then -- 异星战略血量加成,不加在基础值上
            per[108] = (per[108] or 1) + attTb.hp/4
        end
        if attTb.accuracy then
            accuracy = accuracy + attTb.accuracy*100
        end
        if attTb.evade then
            evade = evade + attTb.evade*100
        end
        if attTb.crit then
            crit = crit + attTb.crit*100
        end
        if attTb.anticrit then
            anticrit = anticrit + attTb.anticrit*100
        end
        if attTb.arp then
            arp = arp + attTb.arp
        end
        if attTb.armor then
            armor = armor + attTb.armor
        end
        if attTb.critDmg then
            critDmg = critDmg + attTb.critDmg*100
        end
        if attTb.decritDmg then
            decritDmg = decritDmg + attTb.decritDmg*100
        end
    end

    -- 战地孤岛
    if warLandVoApi:checkOpen()==true then
        local tankType
        if tankCfg and tankCfg[tankID] and tankCfg[tankID].type then
            tankType = tonumber(tankCfg[tankID].type)
        end
        local attTb = warLandVoApi:getTotalAtt(tankType)
        if attTb.dmg then -- 异星战略攻击加成,不加在基础值上
            per[100] = (per[100] or 1) + attTb.dmg/4
        end
        if attTb.hp then -- 异星战略血量加成,不加在基础值上
            per[108] = (per[108] or 1) + attTb.hp/4
        end
        if attTb.accuracy then
            accuracy = accuracy + attTb.accuracy*100
        end
        if attTb.evade then
            evade = evade + attTb.evade*100
        end
        if attTb.crit then
            crit = crit + attTb.crit*100
        end
        if attTb.anticrit then
            anticrit = anticrit + attTb.anticrit*100
        end
        if attTb.arp then
            arp = arp + attTb.arp
        end
        if attTb.armor then
            armor = armor + attTb.armor
        end
        if attTb.critDmg then
            critDmg = critDmg + attTb.critDmg*100
        end
        if attTb.decritDmg then
            decritDmg = decritDmg + attTb.decritDmg*100
        end
    end

    local life=tonumber(tankCfg[tankID].life)
    local attack=tonumber(tankCfg[tankID].attack)
    per[102]=(per[102] or 1) + accuracy/4/100
    per[103]=(per[103] or 1) + evade/4/100
    per[104]=(per[104] or 1) + crit/4/100
    per[105]=(per[105] or 1) + anticrit/4/100
    per[100]=(per[100] or 1) + dmg/attack/4
    per[108]=(per[108] or 1) + maxhp/life/4
    per[110]=(per[110] or 1) + critDmg/5/100
    per[111]=(per[111] or 1) + decritDmg/5/100
    per[201]=(per[201] or 1) + armor/200
    per[202]=(per[202] or 1) + arp/200
    if(skill>0)then
        per["skill"]=1 + 0.2
    end
    local tPer=1
    for k,v in pairs(per) do
        tPer=tPer*v
    end
    return fighting*tPer
end


-------------------抵抗叛军以下-------------------
--部队对应场次关系,如{1,3,2} 第一场对应部队1的，第二场对应部队3，第三场对应部队2
function tankVoApi:getDefenceEnemyFleetIndexTb()
    return self.defenceEnemyFleetIndexTb
end
function tankVoApi:setDefenceEnemyFleetIndexTb(fleetIndexTb)
    self.defenceEnemyFleetIndexTb=fleetIndexTb
end
function tankVoApi:getDefenceEnemyFleetIndex(index)
    return self.defenceEnemyFleetIndexTb[index]    
end
--index1和index2场的部队调换，如把第1场和第2场的部队调换
function tankVoApi:setDefenceEnemyFleetIndex(index1,index2,fleetIndexTb)
    if fleetIndexTb then
        local temp=fleetIndexTb[index2]
        fleetIndexTb[index2]=fleetIndexTb[index1]
        fleetIndexTb[index1]=temp
    else
        local temp=self:getDefenceEnemyFleetIndex(index2)
        self.defenceEnemyFleetIndexTb[index2]=self:getDefenceEnemyFleetIndex(index1)
        self.defenceEnemyFleetIndexTb[index1]=temp
    end
end

--根据场次取部队
function tankVoApi:getDefenceEnemyFleetByIndex(index,fleetIndexTab)
    local idx=self:getDefenceEnemyFleetIndex(index)
    if fleetIndexTab and fleetIndexTab[index] then
        idx=fleetIndexTab[index]
    end
    return self["defenceEnemyTanks"..idx]
end

--抵抗叛军是否至少设置一支部队
function tankVoApi:defenceEnemyIsSetFleet()
    local isSet=false
    for i=1,3 do
        if self["defenceEnemyTanks"..i] then
            local platWarTanks=self["defenceEnemyTanks"..i]
            for k,v in pairs(platWarTanks) do
                if v and SizeOfTable(v)>0 then
                    isSet=true
                end
            end
        end
    end
    return isSet
end

function tankVoApi:getDefenceEnemyTempTanks()
    if self.defenceEnemyTempTanks then
        return self.defenceEnemyTempTanks
    else
        return {}
    end
end

function tankVoApi:setDefenceEnemyTempTanks(tempTanks)
    self.defenceEnemyTempTanks=G_clone(tempTanks)
end

-- 清空抵抗叛军的舰队
function tankVoApi:clearDefenceEnemyFleets()
    tankVoApi:clearTanksTbByType(G_troopType_defenceEnemy_troop1)
    tankVoApi:clearTanksTbByType(G_troopType_defenceEnemy_troop2)
    tankVoApi:clearTanksTbByType(G_troopType_defenceEnemy_troop3)
    tankVoApi:clearTanksTbByType(G_troopType_defenceEnemy_troop4)
    self.defenceEnemyTempTanks = {}
    self.defenceEnemyFleetIndexTb={1,2,3}
end

-------------------抵抗叛军以上-------------------

-------------------群雄争霸以下-------------------
function tankVoApi:getServerWarLocalTempTanks()
    if self.serverWarLocalTempTanks then
        return self.serverWarLocalTempTanks
    else
        return {}
    end
end
function tankVoApi:setServerWarLocalTempTanks(tempTanks)
    self.serverWarLocalTempTanks=G_clone(tempTanks)
end
--3支部队设置情况
--返回：isAllSet是否都设置了，isSetOne至少了设置一个
function tankVoApi:serverWarLocalIsAllSetFleet()
    local isAllSet,isSetOne=true,false
    for i=1,3 do
        local isSet=false
        if self["serverWarLocalTanks"..i] then
            local serverWarLocalTanks=self["serverWarLocalTanks"..i]
            for k,v in pairs(serverWarLocalTanks) do
                if v and SizeOfTable(v)>0 then
                    isSet=true
                    isSetOne=true
                end
            end
        end
        if isSet==false then
            isAllSet=false
        end
    end
    return isAllSet,isSetOne
end
-------------------群雄争霸以上-------------------

-------------------平台战以下-------------------
--部队对应场次关系,如{1,3,2} 第一场对应部队1的，第二场对应部队3，第三场对应部队2
function tankVoApi:getPlatWarFleetIndexTb()
    return self.platWarFleetIndexTb
end
function tankVoApi:setPlatWarFleetIndexTb(fleetIndexTb)
    self.platWarFleetIndexTb=fleetIndexTb
end
function tankVoApi:getPlatWarFleetIndex(index)
    return self.platWarFleetIndexTb[index]
end
--index1和index2场的部队调换，如把第1场和第2场的部队调换
function tankVoApi:setPlatWarFleetIndex(index1,index2,fleetIndexTb)
    if fleetIndexTb then
        local temp=fleetIndexTb[index2]
        fleetIndexTb[index2]=fleetIndexTb[index1]
        fleetIndexTb[index1]=temp
    else
        local temp=self:getPlatWarFleetIndex(index2)
        self.platWarFleetIndexTb[index2]=self:getPlatWarFleetIndex(index1)
        self.platWarFleetIndexTb[index1]=temp
    end
end
--根据场次取部队
function tankVoApi:getPlatWarFleetByIndex(index,fleetIndexTab)
    local idx=self:getPlatWarFleetIndex(index)
    if fleetIndexTab and fleetIndexTab[index] then
        idx=fleetIndexTab[index]
    end
    return self["platWarTanks"..idx]
end

--平台战是否至少设置一支部队
function tankVoApi:platWarIsSetFleet()
    local isSet=false
    for i=1,3 do
        if self["platWarTanks"..i] then
            local platWarTanks=self["platWarTanks"..i]
            for k,v in pairs(platWarTanks) do
                if v and SizeOfTable(v)>0 then
                    isSet=true
                end
            end
        end
    end
    return isSet
end

function tankVoApi:getPlatWarTempTanks()
    if self.platWarTempTanks then
        return self.platWarTempTanks
    else
        return {}
    end
end
function tankVoApi:setPlatWarTempTanks(platWarTempTanks)
    self.platWarTempTanks=G_clone(platWarTempTanks)
end

-- 清空平台战的舰队
function tankVoApi:clearPlatWarFleets()
    tankVoApi:clearTanksTbByType(G_troopType_platWarTroop1)
    tankVoApi:clearTanksTbByType(G_troopType_platWarTroop2)
    tankVoApi:clearTanksTbByType(G_troopType_platWarTroop3)
    self.platWarTempTanks={}
    self.platWarFleetIndexTb={1,2,3}
end

-------------------平台战以上-------------------

-------------------所有镜像舰队的临时table-----------------
function tankVoApi:getServerWarTempTanks()
    if self.serverWarTempTanks then
        return self.serverWarTempTanks
    else
        return {}
    end
end

function tankVoApi:setServerWarTempTanks(tempTanks)
    self.serverWarTempTanks=G_clone(tempTanks)
end

function tankVoApi:getAllianceWar2TempTanks()
    if self.allianceWar2TempTanks then
        return self.allianceWar2TempTanks
    else
        return {}
    end
end

function tankVoApi:setAllianceWar2TempTanks(tempTanks)
    self.allianceWar2TempTanks=G_clone(tempTanks)
end

function tankVoApi:getLocalWarTempTanks()
    if self.localWarTempTanks then
        return self.localWarTempTanks
    else
        return {}
    end
end

function tankVoApi:setLocalWarTempTanks(tempTanks)
    self.localWarTempTanks=G_clone(tempTanks)
end



function tankVoApi:getDimensionalWarTempTanks()
    if self.dimensionalWarTempTanks then
        return self.dimensionalWarTempTanks
    else
        return {}
    end
end

function tankVoApi:setDimensionalWarTempTanks(tempTanks)
    self.dimensionalWarTempTanks=G_clone(tempTanks)
end

function tankVoApi:getServerWarTeamTempTanks()
    if self.serverWarTeamTempTanks then
        return self.serverWarTeamTempTanks
    else
        return {}
    end
end

function tankVoApi:setServerWarTeamTempTanks(tempTanks)
    self.serverWarTeamTempTanks=G_clone(tempTanks)
end
---------------------------------------------------------

-- onlyCheck：true=拖拽交换将领（增加带兵量）之后，需要检查两个位置的舰队数量，并修正，并不会交换船的号位
function tankVoApi:exchangeTanksByType(type,id1,id2,onlyCheck) 
    local tempTab
    if type==3 then
        tempTab = self.storyTanks
    elseif type==42 then
        tempTab = self.medalTanks
    elseif type==47 then--47关卡扫荡部队
        tempTab = self.playChallengeTanks
    elseif type==48 then--48剧情战役扫荡部队
        tempTab = self.playEliteTanks
    elseif type==49 then--49装备探索扫荡部队
        tempTab = self.playExploreTanks
    elseif type==50 then--50徽章副本扫荡部队
        tempTab = self.playMedalTanks
    elseif type==51 then
        tempTab = self.medalAcTanks
    elseif type==G_FIGHT_TYPE_4TH then
        tempTab = self.ac4thTanks
    elseif type==G_troopType_peakArena1 then
        tempTab = self.peakArenaDefenseFleet
    elseif type==G_troopType_peakArena2 then
        tempTab = self.peakArenaAttackFleet
    else
        tempTab = self:getTanksTbByType(type)
    end
    
    if onlyCheck ~= true then
        local tab1 = G_clone(tempTab[id1])
        tempTab[id1] = tempTab[id2]
        tempTab[id2] = tab1
    end

    tempTab = heroVoApi:checkHeroAddTroopNum(type,tempTab,id1,id2)
end

function tankVoApi:getAlienWeaponTempTanks()
    if self.alienWeaponTempTanks then
        return self.alienWeaponTempTanks
    else
        return {}
    end
end

function tankVoApi:setAlienWeaponTempTanks(tempTanks)
    self.alienWeaponTempTanks=G_clone(tempTanks)
end


function tankVoApi:getFightingByTanksAndHero(tankTb,heroTb,superEquipId)
    local myFight = 0
    local armorPower=armorMatrixVoApi:getUsedArmorFighting()
    for i=1,6 do
        if tankTb and tankTb[i] and SizeOfTable(tankTb[i])>0 then
            local tankID = tankTb[i][1]
            local tankNum = tankTb[i][2]
            local singFight = self:getBestTanksFighting(tankID,tankNum,superEquipId)
            if heroTb and heroTb[i] ~= 0 then
                local heroFight = heroVoApi:getFightingByHeros(heroTb[i])
                if heroFight > 0 then
                    singFight = singFight + singFight*heroFight/2000
                end
            end

            -- 装甲加成
            if armorPower[i]~=nil and armorPower[i]>0 then
                singFight = singFight + singFight*armorPower[i]/2000
            end

            myFight = myFight + singFight
        end
    end
    if myFight then
        myFight = math.floor(myFight)
    end
    return myFight
end

-- 获取远洋出征临时部队
function tankVoApi:getOceanExpeditionTmpFleets()
    return self.oceanExpeditionTmpFleet or {}
end

-- 设置远洋出征临时部队
function tankVoApi:setOceanExpeditionTempTanks(tempTanks)
    self.oceanExpeditionTmpFleet=G_clone(tempTanks)
end

-- 获取伟大航线临时部队
function tankVoApi:getGreatRouteTmpFleets()
    return self.greatRouteTmpFleet or {}
end

-- 设置伟大航线临时部队
function tankVoApi:setGreatRouteTempTanks(tempTanks)
    self.greatRouteTmpFleet=G_clone(tempTanks)
end

function tankVoApi:getBagNumForItem(item)
    local tankTb=self:getAllTanks() or {}
    for k,v in pairs(tankTb) do
        if "a"..k==item.key then
            return v[1]
        end
    end
    return 0
end

function tankVoApi:setChampionshipWarTempTanks(tempTanks)
    self.championshipWarTempTanks=tempTanks
end


-- 获取船的图片精灵 船头朝右上
function tankVoApi:getFleetPicSp2(fleetId,cb,noSkin)
    local sprite, skinPlist
    local boatSkinType=1
    local shipKey = type(fleetId)=="number" and "a"..fleetId or fleetId
    local skinId = noSkin == true and nil or boatSkinVoApi:getInUseSkinOfFleet(shipKey)
    local tankFrameName, showSkinFlag = boatSkinVoApi:getFleetPicWithSkin(boatSkinType, shipKey, skinId, true)

    if showSkinFlag == true then
        skinPlist = boatSkinVoApi:loadBattleSkinPlist(shipKey)
    else
        local fid = GetTankOrderByTankId(fleetId)
        local plist = "boatImage/pressedPkg/newBoat/boat"..fid.."Image.plist"
        local png = "boatImage/pressedPkg/newBoat/boat"..fid.."Image.png"
        spriteController:addPlist(plist)
        spriteController:addTexture(png)
        skinPlist = {plist=plist,png=png}
    end
    if cb ~= nil then
        sprite = LuaCCSprite:createWithSpriteFrameName(tankFrameName, cb)
    else
        sprite = CCSprite:createWithSpriteFrameName(tankFrameName)
    end
    sprite:setFlipX(true)
    sprite:setAnchorPoint(ccp(0.5,0.5))

    -- print("jfsdlfjdslfjdslf", fleetId, tankFrameName, shipKey)

    return sprite, skinPlist
end

-- 获取船的图片精灵
-- boatSkinType: 1=战斗左侧 2=战斗右侧 3=详情大图 4=icon图标
-- showStarFlag: 战舰星级标识，此变量非空则显示星级，并且如果是number则为需要显示的星级
-- skinPlist,effectPlist：这是需要加载的图片，一定要接住，然后在dispose里面判断非空之后施放掉资源
function tankVoApi:getFleetPicSp(fleetId,handler,boatSkinType,showStarFlag,boatSkinId,boatSkinNoCheckHide,starPosY,params)
    local shipKey = type(fleetId)=="number" and "a"..fleetId or fleetId
    local iconPic,showSkinFlag = boatSkinVoApi:getFleetPicWithSkin(boatSkinType,shipKey,boatSkinId,boatSkinNoCheckHide)
    local skinPlist,effectPlist = nil
    if showSkinFlag==true and boatSkinType==3 then
        skinPlist = boatSkinVoApi:loadInfoSkinPlist(shipKey)
    end
    local fleetSp = LuaCCSprite:createWithSpriteFrameName(iconPic, handler or (function()end))
    -- 显示战舰星级（精英战舰）
    if base.eliteShipSwitch==1 and showStarFlag~=nil and eliteShipVoApi:isShowFleetStar(shipKey)==true then
        local starNum = type(showStarFlag)=="number" and showStarFlag or eliteShipVoApi:getFleetStar(shipKey)
        local starMax = eliteShipVoApi:getFleetStarMax()
        local posXTb = nil
        local posY = nil
        if boatSkinType==3 then
            posXTb = G_getIconSequencePosx(1,30,fleetSp:getContentSize().width/2+230-(starMax-1)*30,starMax)
            posY = fleetSp:getContentSize().height/2 - 120
        else
            posXTb = G_getIconSequencePosx(2,28,fleetSp:getContentSize().width/2,starMax)
            posY = 28/2 - 4
        end
        if type(showStarFlag)=="number" then -- 目前只有战报会传星级，把星星显示在图标上方
            posY = 28/2 + fleetSp:getContentSize().height + 5
        end
        if starPosY then
            posY = starPosY
        end
        for k=1,starMax do
            local starIdx = k<=starNum and 2 or 1
            local starSp = CCSprite:createWithSpriteFrameName("eliteShip_star"..starIdx..".png")
            starSp:setPosition(posXTb[k],posY)
            starSp:setTag(520+k)
            fleetSp:addChild(starSp)
        end
        if boatSkinType==4 and params and params.showSkill==1 then
            local tmp1,skillIconPic,tmp2,tmp3,equipSkillFlag = eliteShipVoApi:getFleetSkillSmallIconInfo(shipKey)
            if equipSkillFlag==1 then
                -- 显示当前战舰装备的精锐技能
                local eliteSkillIcon = CCSprite:createWithSpriteFrameName(skillIconPic)
                eliteSkillIcon:setPosition(params.skillX,params.skillY)
                eliteSkillIcon:setScale(0.6)
                fleetSp:addChild(eliteSkillIcon)
            end
        end
    end
    -- 显示隐藏皮肤的彩色光圈
    local flagSp = boatSkinVoApi:showSkinFlagInFleetIcon(fleetId,fleetSp,boatSkinId,boatSkinNoCheckHide)
    if boatSkinType==3 and flagSp then
        flagSp:setPosition(fleetSp:getContentSize().width/2+200,fleetSp:getContentSize().height/2+150)
    end
    if flagSp and boatSkinType<4 then
        effectPlist = boatSkinVoApi:addSkinEffect(shipKey,boatSkinType,fleetSp)
    end
    return fleetSp,skinPlist,effectPlist
end

-- 获取舰船tankAgainst描述（tankcfg里面的tankAgainst,tankAgainst1）
function tankVoApi:getTankAgainstValueStr(buffType,buffValue)
    local tmpValue = buffValue
    local buffId = domainTechVoApi:getConfig("fleetAgainstMapBuff")[buffType]
    if buffId then -- 舰船克制需要显示加成
        tmpValue = tmpValue * (1 + (G_addBuff(buffId) or 0))
    end
    return getlocal("tank_kz_des_"..buffType,{tmpValue})
end

-- 三支部队不可重复上阵，获取可使用的所有船 
function tankVoApi:getCanUseTroop(tType,tmpFleets)

    --- ！！！！注意！！！！修改tmpFleets之前需要G_clone一下，否则就是直接修改self.allTanks，玩家的船数量会错乱
    local tmpAllFleets = G_clone(tmpFleets)

    local function delTroops(tanks)
        for k,v in pairs(tmpAllFleets) do
            for m,n in pairs(tanks) do
                if k==n[1] then
                    tmpAllFleets[k][1]=math.max(v[1]-n[2], 0)
                end
            end
        end
    end

    local tTypeTb = nil
    -- 跨服军演需要处理 (****如果添加新的类型，复制此段逻辑即可****)
    if tType==G_FIGHT_TYPE_crossDrill1 or tType==G_FIGHT_TYPE_crossDrill2 or tType==G_FIGHT_TYPE_crossDrill3 then
        tTypeTb = {G_FIGHT_TYPE_crossDrill1, G_FIGHT_TYPE_crossDrill2, G_FIGHT_TYPE_crossDrill3}
    elseif tType==G_FIGHT_TYPE_tradeWar_pTrade1 or tType==G_FIGHT_TYPE_tradeWar_pTrade2 or tType==G_FIGHT_TYPE_tradeWar_pTrade3 or tType==G_FIGHT_TYPE_tradeWar_pTrade4 or tType==G_FIGHT_TYPE_tradeWar_pTrade5 then
        tTypeTb = {G_FIGHT_TYPE_tradeWar_pTrade1, G_FIGHT_TYPE_tradeWar_pTrade2, G_FIGHT_TYPE_tradeWar_pTrade3, G_FIGHT_TYPE_tradeWar_pTrade4, G_FIGHT_TYPE_tradeWar_pTrade5}
    elseif tType==G_FIGHT_TYPE_tradeWar_aTrade1 or tType==G_FIGHT_TYPE_tradeWar_aTrade2 or tType==G_FIGHT_TYPE_tradeWar_aTrade3 then
        tTypeTb = {G_FIGHT_TYPE_tradeWar_aTrade1, G_FIGHT_TYPE_tradeWar_aTrade2, G_FIGHT_TYPE_tradeWar_aTrade3}
    elseif tType==G_FIGHT_TYPE_tradeWar_aRob1 or tType==G_FIGHT_TYPE_tradeWar_aRob2 or tType==G_FIGHT_TYPE_tradeWar_aRob3 then
        tTypeTb = {G_FIGHT_TYPE_tradeWar_aRob1, G_FIGHT_TYPE_tradeWar_aRob2, G_FIGHT_TYPE_tradeWar_aRob3}
    elseif tType==G_FIGHT_TYPE_trioWar1 or tType==G_FIGHT_TYPE_trioWar2 or tType==G_FIGHT_TYPE_trioWar3 then
        tTypeTb = {G_FIGHT_TYPE_trioWar1, G_FIGHT_TYPE_trioWar2, G_FIGHT_TYPE_trioWar3}
    elseif tType==G_FIGHT_TYPE_hhzf1 or tType==G_FIGHT_TYPE_hhzf2 or tType==G_FIGHT_TYPE_hhzf3 then
        tTypeTb = {G_FIGHT_TYPE_hhzf1, G_FIGHT_TYPE_hhzf2, G_FIGHT_TYPE_hhzf3}
    elseif tType==G_FIGHT_TYPE_hhzfb1 or tType==G_FIGHT_TYPE_hhzfb2 or tType==G_FIGHT_TYPE_hhzfb3 then
        tTypeTb = {G_FIGHT_TYPE_hhzfb1, G_FIGHT_TYPE_hhzfb2, G_FIGHT_TYPE_hhzfb3}
    end

    if tTypeTb then
        for k, v in pairs(tTypeTb) do
            if v == tType then
            else
                local tmp = self:getTankTroopsByType(v)
                delTroops(tmp)
            end
        end
    end

    return tmpAllFleets
end

function tankVoApi:setFleetBuyPool(troopType,data)
    self.fleetBuyPool[tostring(troopType)] = data
end

function tankVoApi:getFleetBuyPool(troopType)
    return self.fleetBuyPool[tostring(troopType)] or {}
end

-- 判断新旧阵型的船是不是一样
--old：原有阵型，new：新阵型
function tankVoApi:checkFleetChanged(old,new)
    local isSame=true
    for k,v in pairs(old) do
        if new[k] then
            local tmp=new[k]
            if v[1]~=tmp[1] or v[2]~=tmp[2] then
                isSame=false
            end
        else
            isSame=false
        end
    end
    return isSame
end

-- 海域争霸新的兑换逻辑，玩家兑换过的船可以重复使用，有历史兑换池，只要目前阵型所用船的数量没超过池内数量，就不需要再兑换新船
-- troopType：战斗类型
-- newFleet：新设置的阵型
function tankVoApi:checkFleetPoolEnough(troopType,newFleet,format)
    -- print("checkFleetPoolEnough ==== ",troopType)
    -- G_dayin(newFleet)
    local pool = self:getFleetBuyPool(troopType)
    -- G_dayin(pool)
    local bRet = G_clone(newFleet)
    if pool then
        for k,v in pairs(bRet) do
            if v[1] and v[2] then
                local key = "a" .. v[1]
                if pool[key] then
                    if pool[key] >= v[2] then
                        pool[key] = pool[key] - v[2]
                        v[2] = 0
                    else
                        v[2] = v[2] - pool[key]
                        pool[key] = 0
                    end
                end
            end
        end
    end
    -- print("return ==== ")
    -- G_dayin(bRet)
    if format == true then
        local tmp = {}
        for k,v in pairs(bRet) do
            if v[1] and v[2] and v[2] > 0 then
                if tmp[v[1]] == nil then
                    tmp[v[1]] = v[2]
                else
                    tmp[v[1]] = v[2] + tmp[v[1]]
                end
            end
        end
        bRet = {}
        for k,v in pairs(tmp) do
            table.insert(bRet, {k,v}) 
        end
    end
    return bRet
end



