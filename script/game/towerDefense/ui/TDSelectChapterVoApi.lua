TDSelectChapterVoApi={
    chaptInfoTb={},
    lastChapterIdTb={1,10001},
}

function TDSelectChapterVoApi:reqInit(callFun)
    self.lastChapterIdTb={1,10001} --当前完成的关卡进度，最后一个通关关卡id {简单的，困难的}
    self.chaptInfoTb={} --所有关卡信息
    self.hasTowerTb={1,2,3} --当前拥有的塔
    self.lastGetRewardTime=0-- 上次收集挂机奖励的时间

    local function initData(data)
        self:update(data)

        if callFun then
            callFun()
        end
    end

    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.towerDefence then
            initData(sData.data.towerDefence)
        end
    end
    socketHelper:towerDefence_refresh(realSwitchSubTab)
end

function TDSelectChapterVoApi:showDialog(chapterId)
    require "luascript/script/game/towerDefense/ui/TDSelectChapterDialog"
    if TDGuideMgr:isOver()==true then
        TDSelectChapterDialog:showDialog(3, chapterId)
    else
        self:tdGuidFight()
    end
end

function TDSelectChapterVoApi:getTowerLockTb()
    return self.towerLockTb
end

function TDSelectChapterVoApi:isOpen()
    return base.towerDefence==1-- and checkPointVoApi:getUnlockChapterNum()>3
end

function TDSelectChapterVoApi:getUseTowerb()
    return self.useTowerb
end

function TDSelectChapterVoApi:update(data)
    self.towerLockTb=data.info.u
    self.useTowerb=data.info.s
    local levelCfg=towerDefenceCfg.levelList
    for k,v in pairs(levelCfg) do
        self.chaptInfoTb[k]={}
        for k2,v2 in pairs(v) do
            local info={}
            info.cfg=v2
            info.starNum=data.info.l[k][k2][1]
            info.boxIdx=data.info.l[k][k2][2]
            self.chaptInfoTb[k]["c"..v2.level]=info
        end
    end

    -- 获取解锁信息，需要查找前置关卡是否解锁，遍历是乱序的，所以做了处理
    for k,v in pairs(self.chaptInfoTb) do
        for k2,v2 in pairs(v) do
            if v2.isLock==nil then
                v2.isLock=self:isLock(v2.cfg.level)
            end
        end
    end

    for k,v in pairs(self.chaptInfoTb) do
        for k2,v2 in pairs(v) do
            if v2.isLock==false then
                -- 找当前的关卡进度
                self.lastChapterIdTb[k]=math.max(self.lastChapterIdTb[k], v2.cfg.level)
            end
        end
    end

    if data.info and data.info.hookts then
        self.lastGetRewardTime = data.info.hookts
    end
end

-- 获取当前拥有的塔
function TDSelectChapterVoApi:canDrawReward(chapterId)
    local diff=chapterId>10000 and 2 or 1
    local info=self.chaptInfoTb[diff]["c"..chapterId]
    if info then
        return info.starNum>info.boxIdx
    else
        return false
    end
end

-- 获取最大的通过的关卡
function TDSelectChapterVoApi:getMaxPassChapterId(diff)
    local tb=self.chaptInfoTb[diff] or {}
    local chapterId=0
    local levelCfg=towerDefenceCfg.levelList[diff]
    local passNum = 0 -- 通关的总数量
    for i=1,#levelCfg do
        local cid="c"..(levelCfg[i] and levelCfg[i].level or "")
        if tb[cid] and tb[cid].starNum>0 then
            chapterId=levelCfg[i].level
            passNum = passNum + 1
        end
    end
    return chapterId, passNum
end

-- 获取当前阶段累计的通关数量
function TDSelectChapterVoApi:getTotalPassLevel()
    local totalPassNum = 0
    -- 困难模式数量
    local modelNum = SizeOfTable(self:getConfig("levelList"))
    for i = 1, modelNum, 1 do
        local maxChapterId, passNum = self:getMaxPassChapterId(i)
        totalPassNum = totalPassNum + passNum
    end
    return totalPassNum
end

function TDSelectChapterVoApi:getLastChapterIdTb(diff)
    return self.lastChapterIdTb[diff]
end

function TDSelectChapterVoApi:getChaptInfoTbByDiff(diff)
    return self.chaptInfoTb[diff]
end

-- 根据id获取相关信息，难度要自己判断，因为可能会传错，比如获取上一个解锁关卡可能会跨难度
function TDSelectChapterVoApi:getChaptInfoById(chapterId)
    if TDMapSceneVoApi:getIsOther()~=nil then
        return {cfg=TDMapSceneVoApi:getTdCfg().levelList[TDMapSceneVoApi:getIdx()]}
    end

    if chapterId>10000 then
        return self.chaptInfoTb[2]["c"..chapterId]
    else
        return self.chaptInfoTb[1]["c"..chapterId]
    end
end

function TDSelectChapterVoApi:getConfig(key)
    local cfg
    if key and towerDefenceCfg[key] then
        cfg = towerDefenceCfg[key]
    else
        cfg = towerDefenceCfg
    end
    return cfg
end

-- 可获得的挂机收益奖励配置信息（curLv 当前通关数量）
function TDSelectChapterVoApi:getHookIncomeInfo(level)
    local hookList = self:getConfig("hookList")
    local infoTb = {}
    local playerLevel = playerVoApi:getPlayerLevel()
    local showTime = self:getConfig("showTime") -- 单位

    -- isPool 是不是宝箱掉落奖励
    local function formatInfo(realShowTime, interval, itemCfg, needLv, isPool)
        local data
        local timeUnit = realShowTime/showTime
        if playerLevel >= needLv then
            local itemData
            local itemNum
            if isPool == true then
                local showData = {}
                showData["tdHook"]={}
                showData["tdHook"][itemCfg] = 1
                itemData = FormatItem(showData)[1] -- 道具信息
                itemNum = 1
            else
                itemData = FormatItem(itemCfg)[1] -- 道具信息
                itemNum = itemData.num
            end
            local speedValue = showTime/interval * itemNum-- 生产速率
            data = {speedValue=speedValue, itemData=itemData, isPool=isPool, timeUnit=timeUnit}
        end
        return data
    end

    for k, v in pairs(hookList) do
        -- 通关数量限制
        if level >= v.levels[1] and level <= v.levels[2] then
            -- 普通道具（对应r字段里面的两个奖励配置）
            local reward = v.r -- 奖励信息
            local lvLimit1 = v.lvLimit1 -- 对应的玩家等级限制
            local intervalTime1 = v.intervalTime1
            local showTime1 = v.showTime1
            for i = 1, #reward, 1 do
                local incomeInfo = formatInfo(showTime1[i], intervalTime1[i], reward[i], lvLimit1[i], false)
                if incomeInfo ~= nil then
                    table.insert(infoTb, incomeInfo)
                end
            end

            -- 宝箱奖励
            local poolReward = v.pool
            local lvLimit2 = v.lvLimit2
            local intervalTime2 = v.intervalTime2
            local showTime2 = v.showTime2
            for i1 = 1, #poolReward, 1 do
                local incomeInfo = formatInfo(showTime2[i1], intervalTime2[i1], poolReward[i1], lvLimit2[i1], true)
                if incomeInfo ~= nil then
                    table.insert(infoTb, incomeInfo)
                end
            end
        end
    end
    return infoTb
end

-- 挂机奖励领取的最低通关需求配置
function TDSelectChapterVoApi:getHookNeedMinLv()
    return self:getConfig("hookLevel")
end

-- 当前已经累计收集奖励的时间
function TDSelectChapterVoApi:getTotalCollectTime()
    local totalTime = 0
    if self.lastGetRewardTime and self.lastGetRewardTime ~= 0 then
        totalTime = base.serverTime - self.lastGetRewardTime
    end
    return totalTime
end

-- 判断是不是有可以收集的挂机奖励
function TDSelectChapterVoApi:checkHasHookReward()
    local hasReward = false
    -- 总收集时间
    local totalCollectTime = self:getTotalCollectTime()
    -- 单次收集最小时间间隔
    local hookWaitTime = self:getConfig("hookWaitTime")
    if totalCollectTime >= hookWaitTime then
        hasReward = true
    end
    return hasReward
end

-- 挂机奖励收集弹板
function TDSelectChapterVoApi:showRewardCollectSD(layerNum, callback)
    -- 弹板
    require "luascript/script/game/towerDefense/ui/TDRewardCollectSD"
    local td = TDRewardCollectSD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("towerDefence_lbHook_btn"), width = 540, height = 560, dataTb={callback=callback}}
    td:init(params)
end

-- 收取挂机奖励收取以及展示 isShow == 1 展示 否则就是收取 
function TDSelectChapterVoApi:getHookReward(isShow, callFunc)
    local function reqCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.towerDefence then
            TDSelectChapterVoApi:update(sData.data.towerDefence)
            
            if callFunc then
                callFunc(sData)
            end

            if isShow == nil then
                -- 奖励飘板
                if sData and sData.data and sData.data.rewards then
                    local rewardData = sData.data.rewards
                    FormatItem2(rewardData, true, true)
                end
            end
        end
    end
    socketHelper:towerDefence_collectReward(isShow, reqCallBack)
end

function TDSelectChapterVoApi:isLock(chapterId)
    local diff=chapterId>10000 and 2 or 1
    -- preLv=前置关卡id，needPlayerLv=解锁关卡需要玩家等级（可以没有等级限制）
    local cfg=self.chaptInfoTb[diff]["c"..chapterId].cfg
    if chapterId==1 then
        return false
    else
        local preInfo=self:getChaptInfoById(cfg.preLv)
        if preInfo.isLock==nil then
            self.chaptInfoTb[diff]["c"..cfg.preLv].isLock=self:isLock(cfg.preLv)
        end
        local preisLock=preInfo.isLock
        local isLv=playerVoApi:getPlayerLevel()>=cfg.needPlayerLv
        local isStar=preInfo.starNum>0

        return preisLock or isLv==false or isStar==false
    end
    return true
end

function TDSelectChapterVoApi:tdGuidFight()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.towerDefence then
            TDSelectChapterVoApi:update(sData.data.towerDefence)
            
            require "luascript/script/game/towerDefense/ui/TDBagDialog"
            require "luascript/script/game/towerDefense/ui/TDTowerSp"
            require "luascript/script/game/towerDefense/ui/TDTowerTip"
            require "luascript/script/game/towerDefense/ui/TDTowerSpVo"

            require "luascript/script/game/towerDefense/core/TDMapScene"
            TDMapScene:showDialog(3, 1)

            StopBackGroundMusic()
            PlayBackGroundEffect(audioCfg.battleGround)
        end
    end
    socketHelper:towerDefence_start(1, 1, realSwitchSubTab)
end

