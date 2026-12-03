require "luascript/script/game/gamemodel/platWar/platWarBattleVo"
require "luascript/script/game/gamemodel/platWar/platWarPlayerVo"
require "luascript/script/game/gamemodel/platWar/platWarBetVo"
require "luascript/script/game/gamemodel/platWar/platWarShopVo"
require "luascript/script/game/gamemodel/platWar/platWarPointDetailVo"
require "luascript/script/game/gamemodel/platWar/platWarRankVo"
require "luascript/script/game/gamemodel/platWar/platWarBattleReportVo"
require "luascript/script/config/gameconfig/platWarCfg"
platWarVoApi =
{
    platWarUrl = nil, --平台战域名
    initFlag = nil, --是否初始化数据
    initBuildingFlag = false, --建筑头顶是否已经显示了图标
    platWarId = nil, --比赛id
    startTime = nil, --平台战开始时间
    endTime = nil, --平台战结束时间
    serverList = nil, --参与平台战的服务器列表
    playerList = nil, --淘汰赛选手列表
    battleList = nil, --淘汰赛的对阵表
    tmatchTimeTb = nil, --一个table, 里面存的是淘汰赛每轮战斗的开启时间戳
    pmatchTimeTb = {}, --一个table,里面存的是积分赛每轮战斗的开始时间戳
    
    scheduleExpireTime = 0, --淘汰赛对阵表过期时间
    warInfoExpireTime = 0, --初始化信息的过期时间
    
    betList = nil, --淘汰赛每一轮的送花记录
    commonList = nil, --道具列表
    rareList = nil, --珍品列表
    point = 0, --积分
    pointDetail = {}, --积分明细
    detailExpireTime = 0, --积分明细过期时间
    buyStatus = 0, --可以购买商店道具状态，0：都未开启，1：只有道具开启，2：道具和珍品都开启
    
    rankList = {{}, {}, {}, {}}, --排行榜
    rankExpireTime = {0, 0, 0, 0}, --排行榜过期时间，1，2积分大师，精英，3，4淘汰大师，精英
    lastSetFleetTime = {0, 0, 0},
    lastSetStrategyTime = 0, --上次设置战术和上阵顺序的时间
    
    signStatus = nil, --报名的是那种比赛，1是NB赛，2是SB赛，nil是没报名
    myRank = 0, --我的排名
    -- isRewardRank=false,--是否领取过排行奖励
    pMatchRank = 0, --积分赛排名
    pMatchTotalPlayer = 0, --积分赛总人数
    pMatchWinMatch = 0, --玩家自己的积分赛胜场数
    pMatchLoseMatch = 0, --玩家自己的积分赛败场数
    pMatchResultTb = {}, --每个元素表示积分赛每场战斗的结果, 0123分别是大败小败小胜大胜
    shopFlag = -1, --是否初始化商店数据,-1:未初始化，1:已经初始化
    pointDetailFlag = -1, --是否初始化积分明细,-1:未初始化，0:需要刷新面板，1:已经初始化
    -- rankFlag=-1,--是否初始化排行榜数据,-1:未初始化，1:已经初始化
    -- troopsFlag=-1,--是否初始化部队数据,-1:未初始化，1:已经初始化
    
    propertyIndexTab = {1, 2, 3}, --3场对应的属性位置
    tmatchDays = 0, --淘汰赛一共要打几天，这个是根据淘汰赛人数和组数动态算出来的
    
    messageTab = {{}, {}}, --连胜信息
    messageExpireTime = {0, 0}, --连胜信息过期时间，1全部，2个人
    myReportList = {}, --积分赛的我的战报列表
    myReportExpireTime = 0, --积分赛的我的战报列表过期时间
    reportNum = 0, --积分赛的我的战报总数
    reportHasMore = false, --积分赛战报分页显示，是否还有更多
    reportFlag = -1, --积分赛战报标示
    landtype = {}, --下场战斗地形
    championChatInit = false, --是否已经初始化过冠军聊天刷屏
    
    pMatchEndFlag = false, -- 积分赛结束时，请求数据的标记
    secondTroopsFlag = false, -- 是否已经设置淘汰赛的参赛舰队
    setTroopsPrompt = -1, -- 是否已经提示玩家设置淘汰赛的参赛舰队   1:已经设置   0：未设置  -1：已淘汰或未报名
    winnerName = nil, -- 冠军的服务器名+昵称
    
    -- 新增
    auctionData = nil, -- 竞拍数据
    trainingData = nil, -- 集训数据
    totalTrainingLv = nil, -- 集训总等级
    momentumData = nil, -- 声势比拼数据
    momentumRank = nil, -- 声势比拼排行
    momentumTask = nil, -- 声势任务
    platMemberList = {}, -- 平台入围名单
    trainingNum = 0, -- 集训累积次数
    memoryData = {}, -- 纪念碑数据
    memoryPlayerBattleLog = nil, -- 纪念碑最近一届前八的战斗记录
    myPlatKey = nil, -- 我的平台key
    myDonateMomentum = 0, -- 我贡献的声势
    rankBuffData = nil, -- 排名增加buff数据
}

function platWarVoApi:clear()
    self.initFlag = nil
    self.initBuildingFlag = false
    self.platWarId = nil
    self.startTime = nil
    self.endTime = nil
    self.totalPlayerNum1 = 0
    self.serverList = nil
    self.playerList = nil
    self.battleList = nil
    self.tmatchTimeTb = nil
    self.pmatchTimeTb = {}
    
    self.scheduleExpireTime = 0
    self.warInfoExpireTime = 0
    
    self.betList = nil
    self.commonList = nil
    self.rareList = nil
    self.point = 0
    self.pointDetail = {}
    self.detailExpireTime = 0
    self.buyStatus = 0
    
    self.rankList = {{}, {}, {}, {}}
    self.rankExpireTime = {0, 0, 0, 0}
    self.lastSetFleetTime = {0, 0, 0}
    self.lastSetStrategyTime = 0
    
    self.signStatus = nil
    self.myRank = 0
    self.pMatchRank = 0
    self.pMatchTotalPlayer = 0
    self.pMatchWinMatch = 0
    self.pMatchLoseMatch = 0
    self.pMatchResultTb = {}
    self.shopFlag = -1
    self.pointDetailFlag = -1
    self.propertyIndexTab = {1, 2, 3}
    self.tmatchDays = 0
    
    self.messageTab = {{}, {}}
    self.messageExpireTime = {0, 0}
    self.myReportList = {}
    self.myReportExpireTime = 0
    self.reportNum = 0
    self.reportHasMore = false
    self.reportFlag = -1
    self.landtype = {}
    self.championChatInit = false
    
    self.pMatchEndFlag = false
    self.secondTroopsFlag = false
    self.setTroopsPrompt = -1
    self.winnerName = nil
    
    self.auctionData = nil
    self.trainingData = nil
    self.totalTrainingLv = nil
    self.momentumData = nil
    self.momentumRank = nil
    self.momentumTask = nil
    self.platMemberList = {}
    self.trainingNum = 0
    self.memoryData = {}
    self.memoryPlayerBattleLog = nil
    self.myPlatKey = nil
    self.myDonateMomentum = 0
    self.rankBuffData = nil
end

--是否初始化平台战数据
function platWarVoApi:getInitFlag()
    return self.initFlag
end
function platWarVoApi:setInitFlag(initFlag)
    self.initFlag = initFlag
end

--平台战id
function platWarVoApi:getPlatWarId()
    return self.platWarId
end
function platWarVoApi:setPlatWarId(platWarId)
    self.platWarId = platWarId
end

--3场对应的属性位置
function platWarVoApi:getPropertyIndexTab()
    return self.propertyIndexTab
end
function platWarVoApi:setPropertyIndexTab(propertyIndexTab)
    self.propertyIndexTab = propertyIndexTab
end
function platWarVoApi:getPropertyIndex(index)
    return self.propertyIndexTab[index]
end
--交换2个场次的属性加成
function platWarVoApi:setPropertyIndex(index1, index2, indexTab)
    if indexTab then
        local temp = indexTab[index2]
        indexTab[index2] = indexTab[index1]
        indexTab[index1] = temp
    else
        local temp = self.propertyIndexTab[index2]
        self.propertyIndexTab[index2] = self.propertyIndexTab[index1]
        self.propertyIndexTab[index1] = temp
    end
end

--获取参加本次平台战的各个平台的ID和名字
--return 一个table, table的每个元素又是一个table B, table B的第一个元素是服务器的ID, 第二个元素是服务器的名称
function platWarVoApi:getServerList()
    if(self.serverList)then
        return self.serverList
    else
        return {}
    end
end

--获取所有的选手信息
--return 一个table, table里面的元素是platWarPlayerVo
function platWarVoApi:getPlayerList()
    if(self.playerList)then
        return self.playerList
    else
        return {}
    end
end

--获取积分赛每轮的战斗时间表
function platWarVoApi:getPointBattleTimeList()
    return self.pmatchTimeTb
end

--获取淘汰赛每轮的战斗时间表
--return 一个table, table里面是每轮战斗的时间戳
function platWarVoApi:getBattleTimeList()
    return self.tmatchTimeTb
end

--获取淘汰赛对阵表
function platWarVoApi:getBattleList()
    if self["battleList"] then
        return self["battleList"]
    else
        return {}
    end
end

--获取送花记录
function platWarVoApi:getBetList()
    if self.betList then
        return self.betList
    else
        return {}
    end
end

--玩家自己的积分赛胜场数
function platWarVoApi:getPMatchWinMatch()
    return self.pMatchWinMatch
end

--玩家自己的积分赛败场数
function platWarVoApi:getPMatchLoseMatch()
    return self.pMatchLoseMatch
end

--积分赛排位分
--是根据配置用胜场数和败场数算出来的
function platWarVoApi:getPMatchScore()
    local result = platWarCfg.tmatchRankBasePt
    local length = #self.pMatchResultTb
    local conWinNum = 0
    for i = 1, length do
        local battleResult = self.pMatchResultTb[i]
        if(battleResult > 1)then
            conWinNum = conWinNum + 1
        else
            conWinNum = 0
        end
        if(conWinNum >= platWarCfg.conWinTime)then
            result = result + platWarCfg.tmatchRankPt[battleResult] + platWarCfg.conWinPoint
        else
            result = result + platWarCfg.tmatchRankPt[battleResult]
        end
    end
    return result
end

--积分赛排名
function platWarVoApi:getPMatchRank()
    return self.pMatchRank
end

--积分赛总人数
function platWarVoApi:getPMatchPlayers()
    return self.pMatchTotalPlayer
end

--根据battleIndex和roundID获取淘汰赛阶段比赛所在的分组ID
--param roundID: 比赛的轮次ID
--param battleIndex: 比赛在轮次内的index
--return 1~4, 这场比赛在哪个组
--return a~d, 1~4对应的abcd
function platWarVoApi:getGroupIDByBIDAndRID(roundID, battleIndex)
    local roundBattleNum = platWarCfg.tmatchplayer / math.pow(2, roundID)
    local space = roundBattleNum / platWarCfg.tmatchgroup
    local groupID = math.floor((battleIndex - 1) / space) + 1
    local map = {"A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P"}
    return groupID, map[groupID]
end

--根据传来的淘汰赛轮次获取该轮比赛的状态
--param roundID: 比赛的轮次
--param isSetFleet: 是否是设置部队的状态
--return 0: 下次比赛不是该轮次, 该轮比赛还处于不可献花的状态
--return 10: 可献花的状态
--return 11: 开赛前五分钟, 不可献花的状态
--return 21: 战斗中, 正在进行第1场
--return 22: 战斗中, 正在进行第2场
--return 23: 战斗中, 正在进行第3场
--return 30: 战斗已结束
function platWarVoApi:getRoundStatus(roundID, isSetFleet)
    local inoperableTime
    if isSetFleet and isSetFleet == true then
        inoperableTime = platWarCfg.setTroopsLimit
    else
        inoperableTime = platWarCfg.betTime
    end
    local timeTb = self["tmatchTimeTb"]
    if(base.serverTime >= timeTb[roundID] + platWarCfg.battleTime * 3)then
        return 30
    elseif(base.serverTime >= timeTb[roundID] + platWarCfg.battleTime * 2)then
        return 23
    elseif(base.serverTime >= timeTb[roundID] + platWarCfg.battleTime)then
        return 22
    elseif(base.serverTime >= timeTb[roundID])then
        return 21
    elseif(base.serverTime >= timeTb[roundID] - inoperableTime)then
        return 11
    else
        if(roundID == 1)then
            local zeroTime = G_getWeeTs(self["tmatchTimeTb"][1]) - 86400
            local lastPMatchTime = zeroTime + self:getPMatchEndTime(1) * 3600 + self:getPMatchEndTime(2) * 60
            if(base.serverTime > lastPMatchTime)then
                return 10
            else
                return 0
            end
        else
            if(self:getRoundStatus(roundID - 1) == 30)then
                return 10
            else
                return 0
            end
        end
    end
end

--淘汰赛，献花的状态
--param isSetFleet: 是否是设置部队的状态
function platWarVoApi:getSendFlowerStatus(isSetFleet)
    local warStatus = self:checkStatus()
    if warStatus >= 30 and warStatus < 40 then
        local timeTb = self.tmatchTimeTb
        if timeTb and SizeOfTable(timeTb) > 0 then
            local isOver = true
            local num = SizeOfTable(timeTb)
            for i = 1, num do
                local status = self:getRoundStatus(i, isSetFleet)
                if status > 0 and status < 30 then
                    return status
                end
                if status == 30 then
                else
                    isOver = false
                end
            end
            if isOver == true then
                return 30
            end
        end
    end
    return - 1
end

--弹出主面板
--param layerNum: 面板所在的层级
function platWarVoApi:showMainDialog(layerNum)
    if playerVoApi:getPlayerLevel() < self:getPlatWarCfg("openLv") then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("platWar_joinNeedLv",{self:getPlatWarCfg("openLv")}), 28)
        do return end
    end
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarDialog"
    local td = platWarDialog:new()
    local tbArr = {getlocal("world_war_sub_title1"), getlocal("world_war_sub_title2"), getlocal("platWar_tab_title3")}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("platWar_title"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
    return td
end

function platWarVoApi:showRewardInfoDialog(layerNum, tab)
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarRewardInfoDialog"
    local td = platWarRewardInfoDialog:new()
    local tbArr = {getlocal("world_war_master_reward"), getlocal("world_war_elite_reward")}
    local vd = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("world_war_reward_info_title"), true, layerNum)
    sceneGame:addChild(vd, layerNum)
    if(tab)then
        td:tabClick(tab)
        td:tabClickColor(tab)
    end
end

--弹出报名面板
--param type: 1是NB赛，2是SB赛
function platWarVoApi:showSignDialog(type, layerNum)
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarSignSmallDialog"
    local sd = platWarSignSmallDialog:new(type)
    sd:init(layerNum)
end

--弹出个人信息面板
function platWarVoApi:showPlayerDetailDialog(data, layerNum)
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarPlayerDetailDialog"
    local detailDialog = platWarPlayerDetailDialog:new(data)
    detailDialog:init(layerNum)
end

--弹出对战面板
--param data: platWarBattleVo
--param isPointMatch: true是积分赛, 非true是淘汰赛
function platWarVoApi:showBattleDialog(data, isPointMatch, layerNum, reportData, isMemory)
    if(data.player1 and data.player2)then
        require "luascript/script/game/scene/gamedialog/platWarDialog/platWarBattleDialog"
        local battleDialog = platWarBattleDialog:new(data, isPointMatch, reportData, isMemory)
        battleDialog:init(layerNum + 1)
    else
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("world_war_battle_empty_tip"), 28)
    end
end

--弹出战报列表面板
--param matchType: 1积分赛 2淘汰赛
function platWarVoApi:showReportListDialog(matchType, layerNum)
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarReportDialog"
    local td = platWarReportDialog:new(matchType)
    local tbArr = {}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("arena_fightRecord"), true, layerNum + 1)
    sceneGame:addChild(dialog, layerNum + 1)
end

--弹出献花面板
--param data: platWarBattleVo
function platWarVoApi:showFlowerDialog(data, layerNum)
    if(data.player1 and data.player2)then
        require "luascript/script/game/scene/gamedialog/platWarDialog/platWarFlowerDialog"
        local flowerDialog = platWarFlowerDialog:new(data)
        flowerDialog:init(layerNum + 1)
    end
end

--弹出说明面板
function platWarVoApi:showIntroduceDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarIntroDialog"
    local td = platWarIntroDialog:new()
    local tbArr = {}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("activity_baseLeveling_ruleTitle"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

function platWarVoApi:getWarInfoExpireTime()
    return self.warInfoExpireTime
end

function platWarVoApi:initWarInfoData(sData)
    local warData, commonData
    if sData and sData.data then
        if sData.data.crossplatwarinfo then
            warData = sData.data.crossplatwarinfo
        end
        if sData.data.platWarInit then
            commonData = sData.data.platWarInit
        end
    end
    print("initWarInfoData 111")
    G_dayin(sData)
    
    if commonData then -- 同步通用数据
        
        if commonData and commonData.url then
            self.platWarUrl = commonData.url
        end
        
        local warId
        if commonData and commonData.matchId then
            warId = commonData.matchId
        end
        if(warId == nil or commonData.st == nil)then
            do return end
        end
        self:setPlatWarId(warId)
        
        if commonData.plats then
            self:initPlatKey(commonData.plats)
        end
        
        if(commonData.joincount)then
            self.pMatchTotalPlayer = tonumber(commonData.joincount)
        end

        if(commonData.myplat)then
            self.myPlatKey = commonData.myplat
        end
        
    end
    
    if warData == nil then
        do return end
    end
    
    -------- 新增 --------
    -- 集训数据
    if warData.exercise then
        self.trainingData = warData.exercise
        self.totalTrainingLv = nil
    end
    
    if warData.exernum then
        self.trainingNum = warData.exernum
    end
    
    -- 声势任务
    if warData.task then
        self.momentumTask = warData.task
        self:initMomentumTaskList()
    end
    
    if(warData.momentum)then
        self.myDonateMomentum = warData.momentum
    end
    -------- 以上新增 --------
    
    -- 接受积分战结束是否需要提醒玩家设置部队
    if warData and warData.eliminateTroopsFlag then
        local flag = tonumber(warData.eliminateTroopsFlag)
        if flag then
            self:setSecondTroopsFlag(flag)
        end
    end
    
    --先算淘汰赛的轮数, 最后要加上两轮总决赛
    local tmatchRounds = tonumber(string.format("%.0f", math.log(platWarCfg.tmatchplayer / platWarCfg.tmatchgroup) / math.log(2))) + 2
    --一天打两轮，所以除以2
    self.tmatchDays = tmatchRounds / 2
    self.tmatchTimeTb = {}
    local tmatchStartZeroTime = self:getAuctionEndTime() + platWarCfg.pmatchdays * 86400
    for i = 1, tmatchRounds do
        if(i % 2 == 1)then
            self.tmatchTimeTb[i] = tmatchStartZeroTime + math.floor(i / 2) * 86400 + platWarCfg.tmatch1starttime[1] * 3600 + platWarCfg.tmatch1starttime[2] * 60
            self.tmatchTimeTb[i] = tmatchStartZeroTime + math.floor(i / 2) * 86400 + platWarCfg.tmatch1starttime[1] * 3600 + platWarCfg.tmatch1starttime[2] * 60
        else
            self.tmatchTimeTb[i] = tmatchStartZeroTime + (i / 2 - 1) * 86400 + platWarCfg.tmatch2starttime[1] * 3600 + platWarCfg.tmatch2starttime[2] * 60
            self.tmatchTimeTb[i] = tmatchStartZeroTime + (i / 2 - 1) * 86400 + platWarCfg.tmatch2starttime[1] * 3600 + platWarCfg.tmatch2starttime[2] * 60
        end
    end
    
    self.pmatchTimeTb = {}
    local pmst = self:getPMatchStartTime()
    local pmet = self:getPMatchEndTime()
    local signupDays = platWarCfg.signuptime
    local firstBattleTime = G_getWeeTs(self:getStarttime()) + 86400 * signupDays + pmst[1] * 3600 + pmst[2] * 60
    local perbattleDuringTime = platWarCfg.battleTime * 3
    local battleDuringTotalTime = pmet[1] * 3600 + pmet[2] * 60 - (pmst[1] * 3600 + pmst[2] * 60)
    local dailyBattleNum = battleDuringTotalTime / perbattleDuringTime
    -- print("~~~~~~~~~~dailyBattleNum:",dailyBattleNum)
    for i = 1, platWarCfg.pmatchdays do
        for k = 1, dailyBattleNum do
            local time = firstBattleTime + k * perbattleDuringTime + (i - 1) * 86400
            table.insert(self.pmatchTimeTb, time)
        end
    end
    
    self.signStatus = nil
    if warData.isplat == 1 then -- 已获得参赛资格
        self.signStatus = 1
    end
    
    if(warData.tinfo)then
        
        local tinfo = warData.tinfo
        local troops = tinfo.troops or {}
        for k, v in pairs(troops) do
            local tType = k + G_troopType_platWarTroop1 - 1
            for m, n in pairs(v) do
                if n and n[1] and n[2] then
                    local tid = (tonumber(n[1]) or tonumber(RemoveFirstChar(n[1])))
                    tankVoApi:setTanksByType(tType, m, tid, tonumber(n[2]))
                else
                    tankVoApi:deleteTanksTbByType(tType, m)
                end
            end
        end
        
        if base.heroSwitch == 1 then
            local hero = tinfo.hero or {}
            for k, v in pairs(hero) do
                if v and SizeOfTable(v) > 0 then
                    heroVoApi:setPlatWarHeroList(k, v)
                end
            end
        end
        
        if base.AITroopsSwitch == 1 then
            local aitroops = tinfo.aitroops or {}
            for k, v in pairs(aitroops) do
                if v and SizeOfTable(v) > 0 then
                    AITroopsFleetVoApi:setAITroopsByType(k + G_troopType_platWarTroop1 - 1, v)
                end
            end
        end
        
        -- 超级装备
        local equip = tinfo.equip or {}
        for k, v in pairs(equip) do
            superEquipVoApi:setBattleEquip(k + G_troopType_platWarTroop1 - 1, v)
        end
        
        -- 飞机
        local planePos = tinfo.plane or {}
        for k, v in pairs(planePos) do
            planeVoApi:setBattleEquip(k + G_troopType_platWarTroop1 - 1, v)
        end
        
        -- 装备科技技能
        local sequipSkill = tinfo.sequipSkill or {}
        for k, v in pairs(sequipSkill) do
            if v ~= 0 then
                redEquipVoApi:setBattleEquipSkill(k + G_troopType_platWarTroop1 - 1, v)
            end
        end
        
        local ts = tinfo.ts or {}
        for k, v in pairs(ts) do
            self:setLastSetFleetTime(k, tonumber(v))
        end
        
        if tinfo.sts then
            local lastSetStrategyTime = tonumber(tinfo.sts) or 0
            self:setLastSetStrategyTime(lastSetStrategyTime)
        end
    end
    
    if(warData.line)then
        local line = warData.line
        if line and SizeOfTable(line) > 0 then
            tankVoApi:setPlatWarFleetIndexTb(line)
        end
    end
    
    if(warData.strategy)then
        local strategy = warData.strategy
        if strategy and SizeOfTable(strategy) > 0 then
            self:setPropertyIndexTab(strategy)
        end
    end
    
    if(warData.point)then
        self.point = tonumber(warData.point)
    else
        self.point = 0
    end
    
    --献花信息
    self.betList = {}
    if(warData.bet)then
        if(warData.bet and warData.bet[self:getPlatWarId()])then
            for key, betRecord in pairs(warData.bet[self:getPlatWarId()]) do
                if(key ~= "et")then
                    local keyArr = Split(key, "_")
                    local roundID = tonumber(keyArr[2])
                    local battleID = tonumber(string.sub(keyArr[3], 2, string.len(keyArr[3])))
                    local betData = {roundID, battleID, betRecord["uid"], betRecord["idx"], betRecord["isGet"], betRecord["plat"]}
                    local betVo = platWarBetVo:new()
                    betVo:init(betData)
                    if self["betList"][roundID] == nil then
                        self["betList"][roundID] = {}
                    end
                    self["betList"][roundID][battleID] = betVo
                end
            end
        end
    end
    
    if self.playerList == nil then
        self.playerList = {}
    end

    if warData and warData.shopinfo then
        self:getShopInfo(nil, warData.shopinfo)
    end

    self.warInfoExpireTime = base.serverTime + 10

    if(self:getRoundStatus(1) == 0)then
        local zeroTime = G_getWeeTs(self.tmatchTimeTb[1]) - 86400
        self.scheduleExpireTime = zeroTime + self:getPMatchEndTime(1) * 3600 + self:getPMatchEndTime(2) * 60 --+ 240
    end
    self:setInitFlag(1)
    self:setPointDetailFlag(-1)
end

--获取平台战的整体信息
--param callback: 获取之后的回调函数
function platWarVoApi:getWarInfo(callback, noCheck)
    if noCheck == true or base.serverTime >= self.warInfoExpireTime then
        local function onRequestEnd(fn, data)
            local ret, sData = base:checkServerData(data)
            if(ret == true)then
                self:initWarInfoData(sData)
                if(callback)then
                    callback()
                end
            end
        end
        socketHelper:platWarInit(onRequestEnd)
    elseif(callback)then
        callback()
    end
end

--获取对阵列表信息
function platWarVoApi:getScheduleInfo(callback)
    if(base.serverTime >= self.scheduleExpireTime)then
        local function requestCallBack(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                if(sData.data.crossuser)then
                    for k, serverData in pairs(sData.data.crossuser) do
                        local playerData = {zid = serverData[1], uid = serverData[2], fc = serverData[3], nickname = serverData[4], level = serverData[5], pic = serverData[6], aname = serverData[7], topRank = serverData[8], rank = serverData[9], bpic = serverData[10], apic = serverData[11], platId = serverData[12], betNum = serverData[13]}
                        local playerVo = platWarPlayerVo:new()
                        playerVo:init(playerData)
                        local flag = false
                        for k, v in pairs(self.playerList) do
                            if(v.id == playerVo.id)then
                                flag = true
                                v:init(playerData)
                                break
                            end
                        end
                        if(flag == false)then
                            table.insert(self.playerList, playerVo)
                        end
                    end
                end
                self["battleList"] = {}
                self:initBattleList(sData.data.schedule or {})
                if(sData.data.landform)then
                    local selfID = playerVoApi:getUid() .. "-"..base.curZoneID
                    local landform = sData.data.landform
                    for k, v in pairs(landform) do
                        if v and v[4] and SizeOfTable(v[4]) > 0 then
                            local isSet = false
                            for m, n in pairs(v[4]) do
                                if n and n == selfID then
                                    isSet = true
                                end
                            end
                            if isSet == true then
                                for m, n in pairs(v) do
                                    if m <= 3 then
                                        self:setFleetLandType(m, n)
                                    end
                                end
                            end
                        end
                    end
                end
                local flag = false
                local tmatchRounds = #self["tmatchTimeTb"]
                for i = 1, tmatchRounds do
                    local roundStatus = self:getRoundStatus(i)
                    if(roundStatus < 20)then
                        self.scheduleExpireTime = self["tmatchTimeTb"][i] + 240
                        flag = true
                        break
                    end
                end
                if(flag == false)then
                    self.scheduleExpireTime = self:getEndtime()
                end
                if(callback)then
                    callback()
                end
            end
        end
        socketHelper:platWarSchedule(requestCallBack)
    elseif(callback)then
        callback()
    end
end

--根据后台数据初始化对阵信息
--param data: 后台传来的原始数据
function platWarVoApi:initBattleList(data)
    local tmpBattleList = {}
    for roundID, roundTb in pairs(data) do
        tmpBattleList[roundID] = {}
        local roundLength = platWarCfg.tmatchplayer / math.pow(2, roundID)
        --最后一轮除了决出总冠军之外还需要加一场季军赛, 所以要加1
        if(roundLength == 1)then
            roundLength = roundLength + 1
        end
        for i = 1, roundLength do
            if(roundTb["g"..i] ~= nil)then
                roundTb["g"..i][7] = roundID
                roundTb["g"..i][8] = i
                table.insert(tmpBattleList[roundID], roundTb["g"..i])
            else
                local battleData = {"", "", ""}
                battleData[7] = roundID
                battleData[8] = i
                table.insert(tmpBattleList[roundID], battleData)
            end
        end
    end
    if(#tmpBattleList >= 2)then
        tmpBattleList = self:checkFormatRoundPlayer(tmpBattleList)
    end
    for roundIndex, roundTb in pairs(tmpBattleList) do
        self["battleList"][roundIndex] = {}
        for battleIndex, battleData in pairs(roundTb) do
            local battleVo = platWarBattleVo:new()
            battleVo:init(battleData)
            self["battleList"][roundIndex][battleIndex] = battleVo
        end
    end
end

--因为后台返回的下一轮选手的分组不一定能保持与上一轮一致的顺序, 而且格式与前台所需的也有所差别, 所以格式化一下
function platWarVoApi:checkFormatRoundPlayer(battleList)
    local totalLength = #battleList
    for i = 1, totalLength - 1 do
        local roundLength = #battleList[i]
        for j = 1, roundLength, 2 do
            local winnerID = battleList[i][j][3] or ""
            local nextRoundLength = #battleList[i + 1]
            local nextStartPos = math.ceil(j / 2)
            for k = nextStartPos, nextRoundLength do
                local nextID1 = battleList[i + 1][k][1]
                local nextID2 = battleList[i + 1][k][2]
                if(nextID1 == winnerID or nextID2 == winnerID)then
                    if(nextID2 == winnerID)then
                        local tmp = battleList[i + 1][k][1]
                        battleList[i + 1][k][1] = battleList[i + 1][k][2]
                        battleList[i + 1][k][2] = tmp
                        if(battleList[i + 1][k][6] and battleList[i + 1][k][6][1])then
                            tmp = battleList[i + 1][k][6][1]
                            battleList[i + 1][k][6][1] = battleList[i + 1][k][6][2]
                            battleList[i + 1][k][6][2] = tmp
                        end
                    end
                    local tmp = battleList[i + 1][nextStartPos]
                    battleList[i + 1][nextStartPos] = battleList[i + 1][k]
                    battleList[i + 1][k] = tmp
                    break
                end
            end
        end
    end
    return battleList
end

--报名
--param type: 要报名哪组, 1是NB赛, 2是SB赛
--param callback: 报名完成之后的回调
function platWarVoApi:signUp(type, callback)
    local function onRequestEnd(fn, data)
        local ret, sData = base:checkServerData(data)
        if(ret == true)then
            self.signStatus = type
            if(callback)then
                callback()
            end
        end
    end
    socketHelper:platWarSign(type, onRequestEnd)
end

--积分赛根据rid获取report
function platWarVoApi:getBattleReportByRid(rid)
    local list = self:getMyReportList(1)
    for k, v in pairs(list) do
        if v and v.rid == rid and v.battleData and v.battleData.report then
            return v.battleData.report
        end
    end
    return {}
end

function platWarVoApi:getMyPMatchBattleData(rid)
    local list = self:getMyReportList(1)
    for k, v in pairs(list) do
        if v and v.rid == rid and v.battleData then
            return v.battleData
        end
    end
    return {}
end
--从后台获取战报, 观看战斗
--param type: 1积分，2淘汰
--param roundIndex: 比赛轮次
--param battleID: 比赛的ID
--param battleIndex: 一场比赛有三局, 要观看的是第几局
function platWarVoApi:getBattleReport(type, roundIndex, battleID, battleIndex, rid, memoryBid, memoryBattleVo)
    if type == 1 then
        if rid then
            local battleData = self:getMyPMatchBattleData(rid)
            if(battleData and battleData.report and battleData.report[battleIndex] and SizeOfTable(battleData.report[battleIndex]) > 0)then
                self:showBattleScene(roundIndex, battleData.report[battleIndex], battleData.landType[battleIndex])
            elseif self.platWarUrl then
                local httpUrl = "http://"..self.platWarUrl.."/tank-server/public/index.php/api/crossplatwar/pointMatchReport/detail"
                -- print("httpUrl", httpUrl)
                -- local reqStr="rid="..rid
                local reqTb = {rid = rid}
                local retStr = G_sendHttpRequestPost(G_getIsMustHttps(httpUrl), "", reqTb)
                -- deviceHelper:luaPrint("libaoret:"..retStr)
                if(retStr ~= "")then
                    local retData = G_Json.decode(retStr)
                    if retData and retData.ret == 0 then
                        if retData.data and retData.data.detail then
                            local reportList = retData.data.detail or {}
                            for k, v in pairs(reportList) do
                                self:setBattleInfo(type, rid, nil, nil, k, v)
                                if battleIndex == k then
                                    self:showBattleScene(roundIndex, v, battleData.landType[battleIndex])
                                end
                            end
                        end
                    end
                end
            end
        end
    else
        local function getReportHandler(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                if sData and sData.data and sData.data.report then
                    local reportData = sData.data.report
                    local report = reportData.info
                    if report and SizeOfTable(report) > 0 then
                        self:setBattleInfo(type, roundIndex, roundIndex, battleID, battleIndex, report, bType)
                        local battleVo = memoryBattleVo or platWarVoApi:getBattleData(roundIndex, battleID)
                        self:showBattleScene(roundIndex, report, battleVo.landType[battleIndex])
                    end
                end
            end
        end
        local battleVo = platWarVoApi:getBattleData(roundIndex, battleID)
        if battleVo and battleVo.report and battleVo.report[battleIndex] and SizeOfTable(battleVo.report[battleIndex]) > 0 then
            local report = battleVo.report[battleIndex]
            self:showBattleScene(roundIndex, report, battleVo.landType[battleIndex])
        else
            --比赛Id
            local bid = memoryBid or self:getPlatWarId()
            if bid then
                local pos = "g"..battleID
                socketHelper:platWarReport(bid, roundIndex, pos, battleIndex, getReportHandler)
            end
        end
    end
end

function platWarVoApi:setBattleInfo(type, rid, roundIndex, battleID, battleIndex, report, bType)
    if type == 1 then
        if self.myReportList and SizeOfTable(self.myReportList) > 0 then
            for k, v in pairs(self.myReportList) do
                if v and v.rid == rid then
                    if(self.myReportList[k].battleData.report == nil)then
                        self.myReportList[k].battleData.report = {}
                    end
                    if(report)then
                        self.myReportList[k].battleData.report[battleIndex] = report
                    end
                end
            end
        end
    else
        if bType and self["battleList"] and roundIndex and self["battleList"][roundIndex] then
            for k, v in pairs(self["battleList"][roundIndex]) do
                if v and v.battleID == battleID then
                    if self["battleList"][roundIndex][k].report == nil then
                        self["battleList"][roundIndex][k].report = {}
                    end
                    self["battleList"][roundIndex][k].report[battleIndex] = report
                end
            end
        end
    end
end

function platWarVoApi:showBattleScene(roundIndex, report, landType)
    local data = {data = {report = report}, isReport = true}
    if(landType)then
        data.landform = {landType, landType}
    end
    battleScene:initData(data)
end

--获取某场比赛在battleList中的数据
--param type: 1是NB赛, 2是SB赛
--param roundID: 比赛所在的轮次,
--param battleID: 比赛的ID
--return 一个platWarBattleVo或者nil
function platWarVoApi:getBattleData(roundID, battleID)
    local battleList = self["battleList"]
    if(battleList)then
        local roundList = battleList[roundID]
        if(roundList)then
            for k, v in pairs(roundList) do
                if(v.battleID == battleID)then
                    return v
                end
            end
        end
    end
    return nil
end

--获取某一轮的献花数据
--param roundIndex: 要获取第几轮的数据
--return 一个platWarBetVo或者nil
function platWarVoApi:getBetData(roundIndex, battleID)
    if self.betList and self.betList[roundIndex] then
        if battleID and self.betList[roundIndex][battleID] then
            return self.betList[roundIndex][battleID]
        else
            return self.betList[roundIndex]
        end
    end
    return nil
end

--根据ID获取玩家的数据vo
--param id: 要获取数据的id(zoneid+uid), 只有进入淘汰赛阶段才能取到其他人的数据
function platWarVoApi:getPlayer(id)
    if(id == nil)then
        return nil
    end
    if id and self.playerList then
        for k, v in pairs(self.playerList) do
            if(v.id == id)then
                return v
            end
        end
    end
    return nil
end

--给某场比赛送花
--param roundID: 轮次ID
--param battleID: 场次ID
--param playerID: 给哪个选手送花
function platWarVoApi:bet(roundID, battleID, playerID, betCallBack, ratioIdx, plat)
    local function onRequestEnd(fn, data)
        local ret, sData = base:checkServerData(data)
        if(ret == true)then
            self:initWarInfoData(sData)
            self.scheduleExpireTime = 0
            local function scheduleCallBack()
                if betCallBack then
                    betCallBack()
                end
            end
            self:getScheduleInfo(scheduleCallBack)
        end
    end
    local matchId = self:getPlatWarId()
    local detailId = self:getConnectId(matchId, roundID, battleID)
    socketHelper:platWarBet(matchId, detailId, playerID, onRequestEnd, ratioIdx, plat)
end

function platWarVoApi:getFleetLandType(fleetIndex)
    if self.landtype == nil then
        self.landtype = {}
    end
    if fleetIndex and self.landtype[fleetIndex] then
        return self.landtype[fleetIndex]
    end
    return 0
end
function platWarVoApi:setFleetLandType(fleetIndex, landtype)
    if self.landtype == nil then
        self.landtype = {}
    end
    if fleetIndex then
        self.landtype[fleetIndex] = landtype
    end
end
function platWarVoApi:getLastSetStrategyTime()
    return self.lastSetStrategyTime
end
function platWarVoApi:setLastSetStrategyTime(time)
    self.lastSetStrategyTime = time
end

function platWarVoApi:getLastSetFleetTime(index)
    if index then
        return self.lastSetFleetTime[index]
    end
    return 0
end
function platWarVoApi:setLastSetFleetTime(index, time)
    if index and time and self.lastSetFleetTime and self.lastSetFleetTime[index] then
        self.lastSetFleetTime[index] = time
    end
end

function platWarVoApi:getIsCanSetFleet(index, layerNum, isShowTip)
    if isShowTip == nil then
        isShowTip = true
    end
    local lastTime = self:getLastSetFleetTime(index)
    if lastTime then
        local leftTime = platWarCfg.settingTroopsLimit - (base.serverTime - lastTime)
        if leftTime > 0 then
            do return false end
        end
    end
    
    local isEable = true
    local num = 0;
    local type = index + G_troopType_platWarTroop1 - 1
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

-- 0 可以设置
-- world_war_cannot_set_fleet1="比赛尚未开启，无法进行部队设置！",
-- world_war_cannot_set_fleet2="战斗即将开始，无法设置部队",
-- world_war_cannot_set_fleet3="战斗进行中，无法设置部队!",
-- world_war_cannot_set_fleet4="战斗已结束，无法设置部队！",
-- world_war_cannot_set_fleet5="您未参加平台战，无法进行部队设置！",
-- world_war_cannot_set_fleet6="您已被淘汰，无法设置部队！",
function platWarVoApi:getSetFleetStatus()
    local status = self:checkStatus()
    local signStatus = self:getSignStatus()
    -- print("status",status)
    -- print("signStatus",signStatus)
    if signStatus == nil then
        return 5
    elseif status >= 10 and status < 20 then
        return 0
    elseif status >= 20 and status < 30 then
        local pMatchStatus = self:checkPMatchStatus(signStatus)
        -- print("pMatchStatus",pMatchStatus)
        if pMatchStatus > 0 and pMatchStatus < 10 then
            return 0
        elseif pMatchStatus >= 10 and pMatchStatus < 20 then
            return 2
        elseif pMatchStatus >= 20 and pMatchStatus < 30 then
            return 3
        elseif pMatchStatus >= 30 then
            local lastPMatchTime = G_getWeeTs(self:getStarttime()) + (platWarCfg.signuptime + platWarCfg.pmatchdays - 1) * 86400 + self:getPMatchEndTime(1) * 3600 + self:getPMatchEndTime(2) * 60
            if base.serverTime > lastPMatchTime then
                if self:checkIsPlayer() == false then
                    return 6
                end
            end
            return 0
        end
    elseif status >= 30 and status < 40 then
        if self:checkIsPlayer() == false then
            return 6
        else
            local setFleetStatus = self:getSendFlowerStatus(true)
            if setFleetStatus > 20 and setFleetStatus < 30 then
                return 3
            elseif self:checkIsOut(signStatus) == true then
                return 6
            elseif setFleetStatus == 10 then
                return 0
            elseif setFleetStatus == 11 then
                return 2
            elseif setFleetStatus == 30 then
                return 4
            else
                return 1
            end
        end
    elseif status >= 40 then
        return 4
    end
    return 1
end

--根据第几轮和献花次数，获得献花数量,isPoint:是否是取获得的积分
--type:1 大师，2 精英
function platWarVoApi:getSendFlowerNum(type, roundID, num, isPoint, isWin)
    if type and roundID and num then
        local cfgIndex = platWarCfg["betStyle4Round1"][roundID]
        if cfgIndex then
            local winnerCfg = platWarCfg["winner_"..cfgIndex]
            local failerCfg = platWarCfg["failer_"..cfgIndex]
            if isPoint == true then
                local cfg
                if isWin ~= nil then
                    if isWin == true then
                        cfg = winnerCfg
                    else
                        cfg = failerCfg
                    end
                    if cfg and cfg[num] then
                        return cfg[num]
                    end
                end
            else
                if winnerCfg and winnerCfg[num] then
                    return winnerCfg[num]
                end
            end
        end
    end
    return 0
end

-- ------------以下平台战商店----------------
--平台战商店开启后，是否打开过,true：不显示，false：显示
function platWarVoApi:getShopHasOpen()
    -- local status = self:getShopShowStatus()
    -- if status > 0 then
    --     local dataKey = "platWarShopHasOpen@"..tostring(playerVoApi:getUid()) .. "@"..tostring(base.curZoneID) .. "@"..tostring(self:getPlatWarId())
    --     local localData = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    --     if (localData ~= nil and localData ~= "") then
    --         return true
    --     else
    --         return false
    --     end
    -- end
    -- return true
end
function platWarVoApi:setShopHasOpen()
    -- local status = self:getShopShowStatus()
    -- if status > 0 then
    --     local dataKey = "platWarShopHasOpen@"..tostring(playerVoApi:getUid()) .. "@"..tostring(base.curZoneID) .. "@"..tostring(self:getPlatWarId())
    --     local localData = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    --     CCUserDefault:sharedUserDefault():setStringForKey(dataKey, "open")
    -- end
end
--普通道具配置
function platWarVoApi:getShopCommonItems()
    return platWarCfg.pShopItems
end
--珍品配置
function platWarVoApi:getShopRareItems()
    return platWarCfg.aShopItems
end
function platWarVoApi:getShopFlag()
    return self.shopFlag
end
function platWarVoApi:setShopFlag(shopFlag)
    self.shopFlag = shopFlag
end

function platWarVoApi:getShopShowStatus()
    local status = self:checkStatus()
    if status and status >= 40 then
        if self:getSignStatus() ~= nil and self:checkIsPlayer() == true then
            return 2
        else
            return 1
        end
    end
    return 0
end

--根据id获取道具的配置
function platWarVoApi:getItemById(id)
    local item = nil
    if id then
        local commonList = self:getShopCommonItems()
        local rareList = self:getShopRareItems()
        local key = string.sub(id, 1, 1)
        if key == "i" then
            if commonList[id] then
                item = commonList[id]
            end
        elseif key == "a" then
            if rareList[id] then
                item = rareList[id]
            end
        end
    end
    return item
end
--初始化平台战的商店信息
function platWarVoApi:initShopInfo()
    local commonItems = self:getShopCommonItems()
    local rareItems = self:getShopRareItems()
    self.commonList = {}
    self.rareList = {}
    for k, v in pairs(commonItems) do
        local vo = platWarShopVo:new()
        vo:initWithData(k, 0)
        table.insert(self.commonList, vo)
    end
    for k, v in pairs(rareItems) do
        local vo = platWarShopVo:new()
        vo:initWithData(k, 0)
        table.insert(self.rareList, vo)
    end
    local function sortAsc(a, b)
        if a and b and a.id and b.id then
            local aid = (tonumber(a.id) or tonumber(RemoveFirstChar(a.id)))
            local bid = (tonumber(b.id) or tonumber(RemoveFirstChar(b.id)))
            if aid and bid then
                return aid < bid
            end
        end
    end
    table.sort(self.commonList, sortAsc)
    table.sort(self.rareList, sortAsc)
end
--获取平台战的商店信息
--param callback: 获取之后的回调函数
function platWarVoApi:getShopInfo(callback, data)
    local shopFlag = self:getShopFlag()
    if shopFlag == -1 then
        self:initShopInfo()
        self:setShopFlag(1)
    end
    
    if data then
        if self.commonList == nil or self.rareList == nil then
            self:initShopInfo()
        end
        for k, v in pairs(data) do
            local key = string.sub(k, 1, 1)
            if key == "i" then
                for m, n in pairs(self.commonList) do
                    if n and n.id == k then
                        self.commonList[m].num = v
                    end
                end
            elseif key == "a" then
                for m, n in pairs(self.rareList) do
                    if n and n.id == k then
                        self.rareList[m].num = v
                    end
                end
            end
        end
    end
    
    if(callback)then
        callback()
    end
end

function platWarVoApi:getPointDetailFlag()
    return self.pointDetailFlag
end
function platWarVoApi:setPointDetailFlag(pointDetailFlag)
    self.pointDetailFlag = pointDetailFlag
end

function platWarVoApi:getDetailExpireTime()
    return self.detailExpireTime
end
function platWarVoApi:setDetailExpireTime(detailExpireTime)
    self.detailExpireTime = detailExpireTime
end

function platWarVoApi:clearPointDetail()
    if self.pointDetail ~= nil then
        for k, v in pairs(self.pointDetail) do
            self.pointDetail[k] = nil
        end
        self.pointDetail = nil
    end
    self.pointDetail = {}
    -- self.page=0
    -- self.hasMore=false
    self.pointDetailFlag = -1
    self.detailExpireTime = 0
end
--初始化积分明细
function platWarVoApi:formatPointDetail(callback)
    local function getRecordHandler(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local pdData = sData.data
            if pdData and SizeOfTable(pdData) > 0 then
                self.pointDetail = nil
                self.pointDetail = {}
                
                --积分赛战斗获得积分
                local splog = pdData.scorepointlog
                local scorepointlog = {}
                if splog then
                    if type(splog) == "string" then
                        local arr = Split(splog, ",")
                        scorepointlog = arr
                    else
                        scorepointlog = splog
                    end
                end
                local winNum = 0
                local loseNum = 0
                self.pMatchResultTb = {}
                local curRound = self:getPMatchCurRound()
                if self.signStatus and scorepointlog and SizeOfTable(scorepointlog) > 0 then
                    for k, v in pairs(scorepointlog) do
                        local vv = tonumber(v)
                        if(k <= curRound and vv)then
                            if(vv == platWarCfg["tmatchPoint"][0])then
                                table.insert(self.pMatchResultTb, 0)
                                loseNum = loseNum + 1
                            elseif(vv == platWarCfg["tmatchPoint"][1])then
                                table.insert(self.pMatchResultTb, 1)
                                loseNum = loseNum + 1
                            elseif(vv == platWarCfg["tmatchPoint"][2])then
                                table.insert(self.pMatchResultTb, 2)
                                winNum = winNum + 1
                            elseif(vv == platWarCfg["tmatchPoint"][3])then
                                table.insert(self.pMatchResultTb, 3)
                                winNum = winNum + 1
                            end
                        end
                        local type, time, message, color = self:formatMessage({vv, k}, 0)
                        if type and time and message then
                            local isInsert = false
                            if (type == 3 or type == 4) then
                                if base.serverTime >= time then
                                    isInsert = true
                                end
                            else
                                isInsert = true
                            end
                            if isInsert == true then
                                local vo = platWarPointDetailVo:new()
                                vo:initWithData(type, time, message, color)
                                table.insert(self.pointDetail, vo)
                            end
                        end
                    end
                end
                self.pMatchWinMatch = winNum
                self.pMatchLoseMatch = loseNum
                
                --淘汰赛献花和战斗获得积分
                -- local record=sData.data.record
                local record = pdData.record
                if record and record.add and SizeOfTable(record.add) > 0 then
                    for k, v in pairs(record.add) do
                        local type, time, message, color, roundNum = self:formatMessage(v, 1)
                        if type and time and message then
                            local vo = platWarPointDetailVo:new()
                            vo:initWithData(type, time, message, color, (type == 1 or type == 2) and roundNum or nil)
                            table.insert(self.pointDetail, vo)
                        end
                    end
                end
                if record and record.buy and SizeOfTable(record.buy) > 0 then
                    for k, v in pairs(record.buy) do
                        local type, time, message, color = self:formatMessage(v, 2)
                        if type and time and message then
                            local vo = platWarPointDetailVo:new()
                            vo:initWithData(type, time, message, color)
                            table.insert(self.pointDetail, vo)
                        end
                    end
                end
                local function sortAsc(a, b)
                    if a and b and a.time and b.time and tonumber(a.time) and tonumber(b.time) then
                        return tonumber(a.time) > tonumber(b.time)
                    end
                end
                table.sort(self.pointDetail, sortAsc)
                
                if self.pointDetail then
                    while SizeOfTable(self.pointDetail) > platWarCfg.militaryrank do
                        table.remove(self.pointDetail, platWarCfg.militaryrank + 1)
                    end
                end
                if(pdData.ranking)then
                    --后端的排名是从0开始的, 所以要加1
                    self.pMatchRank = tonumber(pdData.ranking) + 1
                else
                    self.pMatchRank = 0
                end
                
                local checkStatus = self:checkStatus()
                if(checkStatus < 20)then
                    self.detailExpireTime = self:getPMatchExpireTime(true)
                elseif checkStatus >= 20 and checkStatus < 30 then
                    self.detailExpireTime = self:getPMatchExpireTime(true)
                elseif checkStatus >= 30 and checkStatus < 40 then
                    self.detailExpireTime = self:getTMatchExpireTime()
                else
                    self.detailExpireTime = self:getEndtime()
                end
            end
            self:setPointDetailFlag(1)
            
            if(callback)then
                callback()
            end
        end
    end
    if self:getPointDetailFlag() == -1 then
        local function getScheduleInfoHandler1()
            socketHelper:platWarRecord(getRecordHandler)
        end
        self:getScheduleInfo(getScheduleInfoHandler1)
    else
        if(callback)then
            callback()
        end
    end
end

--获取淘汰赛的轮次描述
--roundID 轮次
--battleID 战斗id
function platWarVoApi:getRoundTitleStr(roundID, battleID)
    local roundStr = ""
    local areaStr = ""
    local bTypeStr = ""
    if roundID then
        roundStr = self:getRoundStr(roundID, false)
        if battleID then
            local groupID, groupStr = self:getGroupIDByBIDAndRID(roundID, battleID)
            areaStr = groupStr
        end
    end
    local str = ""
    if roundID >= 5 then
        str = ""
    else
        str = getlocal("world_war_scheduleTitle", {bTypeStr, areaStr})
    end
    local areaRoundStr = getlocal("world_war_exclude_report", {str, roundStr})
    return areaRoundStr
end

function platWarVoApi:formatMessage(data, mType)
    local id
    local type = nil
    local time = 0
    local point = 0
    local targetName = ""
    local fType
    local roundNum = 0
    local battleIndex = 1
    local color = G_ColorGreen
    local rank = 0
    if mType == 0 then
        point = tonumber(data[1]) or 0
        battleIndex = data[2]
        local index = 0
        for k, v in pairs(platWarCfg.tmatchPoint) do
            if point == v then
                index = k
            end
        end
        if index >= 2 and index < 4 then
            type = 3
        else
            type = 4
        end
        if battleIndex then
            local pmatchTimeTb = self:getPointBattleTimeList()
            time = pmatchTimeTb[battleIndex]
        end
    elseif mType == 1 then
        if data and SizeOfTable(data) > 0 then
            point = tonumber(data[1]) or 0
            fType = tonumber(data[2])
            id = data[3]
            time = tonumber(data[4]) or 0
        end
        if fType == 2 then
            type = 8
            rank = tonumber(data[5]) or 0
        else
            local warId, roundID, battleID = self:getFormatId(id)
            local battleVo = self:getBattleData(roundID, battleID)
            roundNum = roundID
            battleIndex = battleID
            if fType == 0 then
                local betVo = self:getBetData(roundID, battleID)
                if betVo then
                    local targetId = betVo.playerID
                    if targetId then
                        local playerVo = self:getPlayer(targetId)
                        if playerVo then
                            targetName = playerVo.name or ""
                        end
                        if targetId and battleVo and battleVo.winnerID then
                            if tostring(targetId) == tostring(battleVo.winnerID) then
                                type = 1
                            else
                                type = 2
                            end
                        end
                    end
                end
            elseif fType == 1 then
                if battleVo then
                    local targetId
                    local selfID = playerVoApi:getUid() .. "-"..base.curZoneID
                    if battleVo.id1 and battleVo.id1 == selfID then
                        targetId = battleVo.id2
                    elseif battleVo.id2 and battleVo.id2 == selfID then
                        targetId = battleVo.id1
                    end
                    if targetId then
                        local playerVo = self:getPlayer(targetId)
                        if playerVo then
                            targetName = playerVo.name or ""
                        end
                    end
                    if battleVo.winnerID and battleVo.winnerID == selfID then
                        type = 5
                    else
                        type = 6
                    end
                end
            end
        end
        if point == 0 then
            color = G_ColorWhite
        end
    elseif mType == 2 then
        if data and data[1] then
            type = 7
            color = G_ColorRed
            itemId = data[1]
            time = tonumber(data[2]) or 0
            local cfg = self:getItemById(itemId)
            if cfg then
                if cfg.reward then
                    local rewardTb = FormatItem(cfg.reward)
                    local item = rewardTb[1]
                    targetName = item.name.."x"..item.num
                end
                if cfg.price then
                    point = tonumber(cfg.price)
                end
            end
        end
    end
    local params = {}
    local message = ""
    local isEmpty = false
    if type then
        if type == 1 or type == 2 then
            params = {targetName, point}
        elseif type == 3 or type == 4 then
            params = {battleIndex, point}
        elseif type == 5 or type == 6 then
            local areaRoundStr = self:getRoundTitleStr(roundNum, battleIndex)
            if type == 5 and (targetName == nil or targetName == "") then
                isEmpty = true
                params = {areaRoundStr, point}
            else
                params = {areaRoundStr, targetName, point}
            end
        elseif type == 7 then
            params = {targetName, point}
        elseif type == 8 then
            params = {rank, point}
        end
        if type == 5 and isEmpty == true then
            message = getlocal("platWar_point_desc_"..type.."1", params)
        else
            message = getlocal("platWar_point_desc_"..type, params)
        end
    end
    return type, time, message, color, roundNum
end
function platWarVoApi:addPointDetail(data, mType)
    if self:getPointDetailFlag() == -1 then
        local function callback()
            self:setPointDetailFlag(0)
        end
        self:formatPointDetail(callback)
        do return end
    end
    
    local type, time, message, color
    if mType == 1 then
        self:setPointDetailFlag(-1)
        do return end
    elseif mType == 2 then
        type, time, message, color = self:formatMessage(data, 2)
    elseif mType == 3 then
        type, time, message, color = self:formatMessage(data, 1)
    end
    if type and time and message then
        local isInsert = false
        if (type == 3 or type == 4) then
            if base.serverTime >= time then
                isInsert = true
            end
        else
            isInsert = true
        end
        if isInsert == true then
            local vo = platWarPointDetailVo:new()
            vo:initWithData(type, time, message, color)
            table.insert(self.pointDetail, vo)
            
            local function sortAsc(a, b)
                if a and b and a.time and b.time and tonumber(a.time) and tonumber(b.time) then
                    return tonumber(a.time) > tonumber(b.time)
                end
            end
            table.sort(self.pointDetail, sortAsc)
            
            self:setPointDetailFlag(0)
        end
    end
    
    if self.pointDetail then
        while SizeOfTable(self.pointDetail) > platWarCfg.militaryrank do
            table.remove(self.pointDetail, platWarCfg.militaryrank + 1)
        end
    end
end

function platWarVoApi:getTimeStr(time)
    local date = G_getDataTimeStr(time)
    return date
end

--购买物品 type:1：道具，2：珍品 id：物品id
function platWarVoApi:buyItem(type, id, callback)
    local function buyHandler(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if type == 1 then
                local commonItems = self:getShopCommonItems()
                for k, v in pairs(self.commonList) do
                    if v.id == id then
                        self.commonList[k].num = self.commonList[k].num + 1
                    end
                end
                local cfg = commonItems[id]
                local rewardTb = FormatItem(cfg.reward)
                local price = cfg.price
                self:setPoint(price)
                for k, v in pairs(rewardTb) do
                    G_addPlayerAward(v.type, v.key, v.id, v.num, nil, true)
                end
                G_showRewardTip(rewardTb, true)
                
                local addData = {id, sData.ts}
                self:addPointDetail(addData, 2)
            elseif type == 2 then
                local rareItems = self:getShopRareItems()
                for k, v in pairs(self.rareList) do
                    if v.id == id then
                        self.rareList[k].num = self.rareList[k].num + 1
                    end
                end
                local cfg = rareItems[id]
                local rewardTb = FormatItem(cfg.reward)
                local price = cfg.price
                self:setPoint(price)
                for k, v in pairs(rewardTb) do
                    G_addPlayerAward(v.type, v.key, v.id, v.num, nil, true)
                end
                G_showRewardTip(rewardTb, true)
                
                local addData = {id, sData.ts}
                self:addPointDetail(addData, 2)
            end
            if callback then
                callback()
            end
        end
    end
    local sType
    if type == 1 then
        sType = "pShopItems"
    elseif type == 2 then
        sType = "aShopItems"
    end
    local matchId = self:getPlatWarId()
    if matchId and sType and id then
        socketHelper:platWarBuy(matchId, sType, id, buyHandler)
    end
end

--获取商店里面的道具列表
function platWarVoApi:getCommonList()
    if (self.commonList) then
        return self.commonList
    end
    return {}
end
--获取商店里面的珍品列表
function platWarVoApi:getRareList()
    if (self.rareList) then
        return self.rareList
    end
    return {}
end
--获取积分明细
function platWarVoApi:getPointDetail()
    if (self.pointDetail) then
        return self.pointDetail
    end
    return {}
end
function platWarVoApi:getShopProp()
    local cfg = self:getPlatWarCfg("shopProp")
    cfg = FormatItem(cfg)
    return cfg[1]
end
function platWarVoApi:getShopPropId()
    return self:getShopProp()["id"]
end
--积分
function platWarVoApi:getPoint()
    return bagVoApi:getItemNumId(self:getShopPropId())
end
function platWarVoApi:setPoint(point)
    bagVoApi:useItemNumId(self:getShopPropId(), point)
end
--我的排名
function platWarVoApi:getMyRank()
    return self.myRank
end
function platWarVoApi:setMyRank(myRank)
    self.myRank = myRank
end
--自己根据排名，可以领取的积分
function platWarVoApi:getRewardPoint()
    local point = 0
    local myRank = self:getMyRank()
    if myRank and myRank > 0 then
        for k, v in pairs(platWarCfg.rankReward) do
            local minRank = v.range[1]
            local maxRank = v.range[2]
            if myRank >= minRank and myRank <= maxRank then
                point = v.point
            end
        end
    end
    return point
end
--是否已经领取过排行奖励
-- function platWarVoApi:getIsRewardRank()
-- return self.isRewardRank
-- end
-- function platWarVoApi:setIsRewardRank(isRewardRank)
-- self.isRewardRank=isRewardRank
-- end
--领取排行榜奖励
-- function platWarVoApi:rewardRank(callback)
-- local function rewardCallback(fn,data)
-- local ret,sData=base:checkServerData(data)
-- if ret==true then
--         self:setIsRewardRank(true)
--         local point=self:getPoint()
--         local rewardPoint=self:getRewardPoint()
--         self:setPoint(point+rewardPoint)

--         local myRank=self:getMyRank()
-- local data={rewardPoint,2,"",sData.ts,myRank}
--         self:addPointDetail(data,3)

--         if callback then
-- callback()
-- end
--     end
-- end
--    socketHelper:crossGetrankingreward(rewardCallback)
-- end
-- ------------以上平台战商店----------------

-- ------------以下排行榜----------------
-- --排行榜开启后，是否打开过,打开过true：不显示，未开过false：显示
-- function platWarVoApi:getRankHasOpen()
-- local status=self:checkStatus()
-- if status and status>=30 then
-- local dataKey="serverWarRankHasOpen@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID).."@"..tostring(self:getPlatWarId())
-- local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
-- if (localData~=nil and localData~="") then
--         return true
--     else
--         return false
--     end
-- end
-- return true
-- end
-- function platWarVoApi:setRankHasOpen()
-- local status=self:checkStatus()
-- if status and status>=30 then
-- local dataKey="serverWarRankHasOpen@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID).."@"..tostring(self:getPlatWarId())
-- local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
-- CCUserDefault:sharedUserDefault():setStringForKey(dataKey,"open")
-- end
-- end

-- function platWarVoApi:getRankFlag()
-- return self.rankFlag
-- end
-- function platWarVoApi:setRankFlag(rankFlag)
-- self.rankFlag=rankFlag
-- end

function platWarVoApi:getRankExpireTime(type)
    if type and self.rankExpireTime then
        return self.rankExpireTime[type]
    else
        return - 1
    end
end
--战斗结束后排行榜
function platWarVoApi:clearRankList()
    self.rankList = {{}, {}, {}, {}}
end
function platWarVoApi:formatRankList(type, callback)
    local isSuccess = false
    local status = self:checkStatus()
    if base.serverTime > self.rankExpireTime[type] then
        if type == 1 then -- 积分赛
            local round = self:getPMatchCurRound()
            if status >= 20 and self.platWarUrl and round and round > 0 then
                local httpUrl = "http://"..self.platWarUrl.."/tank-server/public/index.php/api/crossplatwar/pointMatchRanking"
                -- print("httpUrl", httpUrl)
                local platWarId = self:getPlatWarId()
                local matchType = type
                -- local reqStr="uid="..playerVoApi:getUid().."&zoneid="..base.curZoneID.."&bid="..platWarId.."&round="..round.."&matchType="..matchType
                -- print("reqStr",reqStr)
                local reqTb = {uid = playerVoApi:getUid(), zoneid = base.curZoneID, bid = platWarId, round = round, matchType = matchType}
                local retStr = G_sendHttpRequestPost(G_getIsMustHttps(httpUrl), "", reqTb)
                -- deviceHelper:luaPrint("libaoret:"..retStr)
                if(retStr ~= "")then
                    local retData = G_Json.decode(retStr)
                    if retData and retData.ret == 0 and retData.data and retData.data.pointMatchRank then
                        self.rankList[type] = {}
                        local pointMatchRank = retData.data.pointMatchRank
                        for k, v in pairs(pointMatchRank) do
                            if v then
                                local id = tonumber(v.uid)
                                local name = v.nickname
                                local server = self:getServerName(v.zid)
                                if v.plat then
                                    server = self:getPlatNameStr(v.plat) .. " " .. server
                                end
                                local rank = tonumber(k)
                                local power = tonumber(v.fc) or 0
                                local value = tonumber(v.score) or 0
                                local vo = platWarRankVo:new()
                                vo:initWithData(id, name, server, rank, value, power)
                                table.insert(self.rankList[type], vo)
                            end
                        end
                        local function sortAsc(a, b)
                            if a and b then
                                if a.value and b.value and a.value ~= b.value then
                                    return a.value > b.value
                                else
                                    if a.rank and b.rank and a.rank ~= b.rank then
                                        return a.rank < b.rank
                                    else
                                        if a.power and b.power and a.power ~= b.power then
                                            return a.power > b.power
                                        else
                                            return a.id < b.id
                                        end
                                    end
                                end
                            end
                        end
                        table.sort(self.rankList[type], sortAsc)
                    end
                    
                    self.rankExpireTime[type] = self:getPMatchExpireTime(true)
                    -- self:setRankFlag(1)
                    isSuccess = true
                end
            end
            if callback then
                callback(isSuccess)
            end
        elseif type == 2 then -- 淘汰赛
            local function getScheduleInfoHandler()
                self.rankList[type] = {}
                local playerList = self:getPlayerList()
                for k, v in pairs(playerList) do
                    if v then
                        local id = v.uid
                        local name = v.name
                        local server = getlocal("local_war_time",{self:getPlatNameStr(v.platId), self:getServerName(v.serverID)}) 
                        local rank = v.topRank
                        local value = v.power
                        local power = v.power
                        local vo = platWarRankVo:new()
                        vo:initWithData(id, name, server, rank, value, power)
                        table.insert(self.rankList[type], vo)
                    end
                end
                local function sortAsc(a, b)
                    if a and b and a.rank and b.rank and tonumber(a.rank) and tonumber(b.rank) then
                        return tonumber(a.rank) < tonumber(b.rank)
                    end
                end
                table.sort(self.rankList[type], sortAsc)
                if callback then
                    callback(true)
                end
            end
            
            if status >= 40 then
                local sType = type - 2
                self:getScheduleInfo(getScheduleInfoHandler)
                self.rankExpireTime[type] = self:getTMatchExpireTime()
            else
                local sType = type - 2
                local timeList = platWarVoApi:getBattleTimeList(sType)
                if timeList and SizeOfTable(timeList) > 0 then
                    self.rankExpireTime[type] = timeList[SizeOfTable(timeList)] + platWarCfg.battleTime * 3
                end
                if callback then
                    callback()
                end
            end
        end
    elseif callback then
        callback()
    end
end
function platWarVoApi:getRankList(type)
    if type and self.rankList and self.rankList[type] then
        return self.rankList[type]
    end
    return {}
end
function platWarVoApi:getRankRewardCfg(type)
    if type and platWarCfg["rankReward"..type] then
        return platWarCfg["rankReward"..type]
    else
        return {}
    end
end
-- ------------以上排行榜----------------

--格式化后台的id获取数据 b319_1_g1
-- b319_1_g1：matchId_第几轮_战斗id(g1)
function platWarVoApi:getFormatId(id)
    if id then
        local arr = Split(id, "_")
        if arr and SizeOfTable(arr) >= 3 then
            local warId = arr[1] --平台战id
            local roundIndex = tonumber(arr[2]) --第几轮
            local battleIDStr = arr[3]--第几场战斗
            local battleID = (tonumber(battleIDStr) or tonumber(RemoveFirstChar(battleIDStr)))
            return warId, roundIndex, battleID
        end
    end
    return nil
end

--组合id
function platWarVoApi:getConnectId(warId, roundID, battleID)
    local detailId = tostring(warId) .. "_"..tostring(roundID) .. "_g"..tostring(battleID)
    return detailId
end

--检查是否要显示平台战
function platWarVoApi:checkShowplatWar()
    if self:getStarttime() and self:getEndtime() then
        if base.serverTime > self:getStarttime() and base.serverTime < self:getEndtime() then
            return true
        end
    end
    return false
end

--检查当前参赛玩家是否参加平台战淘汰赛
function platWarVoApi:checkIsPlayer()
    if(self.playerList == nil)then
        return false
    end
    for k, v in pairs(self.playerList) do
        if G_checkIsSameString(v.uid, playerVoApi:getUid()) and G_checkIsSameString(v.serverID, base.curZoneID) and G_checkIsSameString(v.platId, self:getMyPlatKey()) then
            return true
        end
    end
    return false
end
--检查当前参赛玩家是否已经淘汰
function platWarVoApi:checkIsOut(type)
    local selfID = playerVoApi:getUid() .. "-"..base.curZoneID
    local bList = self:getBattleList(type)
    if bList and SizeOfTable(bList) > 0 then
        if bList[SizeOfTable(bList)] then
            local curRoundBList = bList[SizeOfTable(bList)]
            for k, v in pairs(curRoundBList) do
                if v and SizeOfTable(v) > 0 then
                    if v.id1 and v.id1 == selfID then
                        return false
                    elseif v.id2 and v.id2 == selfID then
                        return false
                    end
                end
            end
        end
    end
    return true
end

--检查积分赛的状态
--return 0~9: 0就是还没到积分赛阶段, 大于0表示积分赛的第几天的准备阶段, 可以设置部队什么的
--return 10~19: 每天的开战前N分钟, 不可以设置部队了
--return 20~29: 积分赛战斗中, 21表示第一天的下午几点到几点的战斗阶段, 22表示第二天的下午几点到几点的战斗阶段
--return 30~39: 第X天的积分赛赛后到当晚24点的战后阶段
--return 40: 积分赛阶段已经结束
function platWarVoApi:checkPMatchStatus()
    local status = self:checkStatus()
    if(status < 20)then
        return 0
    elseif(status < 30)then
        if(base.serverTime < G_getWeeTs(base.serverTime) + platWarVoApi:getPMatchStartTime(1) * 3600 + platWarVoApi:getPMatchStartTime(2) * 60 - platWarCfg.setTroopsLimit)then
            return status - 20
        elseif(base.serverTime < G_getWeeTs(base.serverTime) + platWarVoApi:getPMatchStartTime(1) * 3600 + platWarVoApi:getPMatchStartTime(2) * 60)then
            return status - 20 + 10
        elseif(base.serverTime < G_getWeeTs(base.serverTime) + self:getPMatchEndTime(1) * 3600 + self:getPMatchEndTime(2) * 60)then
            return status
        else
            return status - 20 + 30
        end
    else
        return 40
    end
end

--平台战的状态
--return 0: 没有比赛或者不在显示时间, 这时候啥都看不到
--return 10~19: 报名阶段, 返回十几就表示是报名阶段的第几天,例如11表示报名阶段第一天, 12表示报名阶段第二天
--return 20~29: 积分赛阶段, 返回二十几就setSpecialIconVisible表示是积分赛第几天, 同上
--return 30~39: 淘汰赛阶段, 返回三十几就表示是淘汰赛第几天, 同上
--return 40: 领奖阶段
function platWarVoApi:checkStatus()
    if(self:getStarttime() == nil or base.serverTime < self:getStarttime())then
        return 0
    elseif(base.serverTime < self:getAuctionEndTime())then
        for i = 1, platWarCfg.signuptime do
            if(base.serverTime < self:getStarttime() + i * 86400)then
                return 10 + i
            end
        end
        return 10
    elseif(base.serverTime < self:getAuctionEndTime() + platWarCfg.pmatchdays * 86400)then
        for i = 1, platWarCfg.pmatchdays do
            if(base.serverTime < self:getAuctionEndTime() + i * 86400)then
                return 20 + i
            end
        end
        return 20
    else
        if(self.tmatchTimeTb)then
            local lastBattleTime = self.tmatchTimeTb[#self.tmatchTimeTb]
            if(lastBattleTime and base.serverTime < lastBattleTime + platWarCfg.battleTime * 3)then
                for i = 1, self.tmatchDays do
                    if(base.serverTime < self:getAuctionEndTime() + platWarCfg.pmatchdays * 86400 + i * 86400)then
                        return 30 + i
                    end
                end
                return 30
            elseif(base.serverTime < self:getEndtime())then
                return 40
            else
                return 0
            end
        else
            return 0
        end
    end
end

--检查是否为竞拍期
function platWarVoApi:checkCanSign()
    local warStatus = self:checkStatus()
    if(warStatus >= 10 and warStatus < 20)then
        return true
    else
        return false
    end
end

--获取自己的报名状态，1为报了，nil为没报名
function platWarVoApi:getSignStatus()
    return self.signStatus
end

function platWarVoApi:getPlatWarCfg(key)
    if key then
        return platWarCfg[key]
    else
        return platWarCfg
    end
end

-- 设置活动开始时间
function platWarVoApi:setStarttime(t)
    self.startTime = t
    self.endTime = self.startTime + (self:getPlatWarCfg("signuptime") + self:getPlatWarCfg("pmatchdays") + self:getPlatWarCfg("knockoutTime") + self:getPlatWarCfg("shoppingtime")) * 86400
end

--获取活动开始时间
function platWarVoApi:getStarttime()
    return self.startTime
end

--获取活动结束时间
function platWarVoApi:getEndtime()
    return self.endTime
end

function platWarVoApi:tick()
    if self and self:getStarttime() then
        
        -- 积分赛最后一场结束(21:00)之后，请求数据战场数据初始化
        local pmatchTime = G_getWeeTs(self:getStarttime()) + (platWarCfg.signuptime + platWarCfg.pmatchdays - 1) * 86400 + (self:getPMatchEndTime(1) * 3600 + self:getPMatchEndTime(2) * 60)
        if self.pMatchEndFlag == false and base.serverTime >= pmatchTime and base.serverTime < pmatchTime + 60 then
            self.pMatchEndFlag = true
            -- 积分赛结束，清空部队
            tankVoApi:clearplatWarFleets()
            heroVoApi:clearplatWarTroops()
            superEquipVoApi:setTmpEquip(nil)
            superEquipVoApi:setBattleEquip(G_troopType_platWarTroop1, nil)
            superEquipVoApi:setBattleEquip(G_troopType_platWarTroop2, nil)
            superEquipVoApi:setBattleEquip(G_troopType_platWarTroop3, nil)
            
            redEquipVoApi:setTmpEquipSkill(nil)
            redEquipVoApi:setBattleEquipSkill(G_troopType_platWarTroop1, nil)
            redEquipVoApi:setBattleEquipSkill(G_troopType_platWarTroop2, nil)
            redEquipVoApi:setBattleEquipSkill(G_troopType_platWarTroop3, nil)
            -- print("tick getWarInfo()", self:checkStatus(), pmatchTime)
            self:getWarInfo()
        end
        
        -- -- 淘汰赛最后一场打完  21：15时  请求数据
        -- local time = G_getWeeTs(self:getStarttime()) + (platWarCfg.signuptime + platWarCfg.pmatchdays + platWarCfg.knockoutTime - 1) * 86400 + (platWarCfg.tmatch2starttime[1] * 3600 + platWarCfg.tmatch2starttime[2] * 60) + platWarCfg.battleTime * 3
        -- if self.championChatInit == false and base.serverTime >= time and base.serverTime < time + 600 then
        --     local function callback()
        --         local function callback1()
        --             self.championChatInit = true
        --             local pList = self:getPlayerList()
        --             for k, v in pairs(pList) do
        --                 if v and v.type and v.type == 1 then
        --                     local topRank = tonumber(v.topRank) or 0
        --                     if topRank > 0 and topRank <= 3 then
        --                         local chatMsgType = 21 + topRank
        --                         local name = v.name or ""
        --                         local serverName = v.serverName or ""
        --                         local params = {subType = 4, contentType = 3, message = {key = "chatSystemMessage"..chatMsgType, param = {name, serverName}}, ts = base.serverTime, isSystem = 1}
        --                         chatVoApi:addChat(1, 0, "", 0, "", params, base.serverTime)
        --                         -- 冠军产生时，需要显示远洋中心的LED显示屏
        --                         if topRank == 1 then
        --                             -- 设置冠军的vo
        --                             self:setWinnerName(name, serverName)
        --                             -- 刷新远洋中心的LED
        --                             self:refreshOceanCenterLED()
        --                         end
        --                     end
        --                 end
        --             end
        --         end
        --         local bType = 1 --只算大师的前3名
        --         self:getScheduleInfo(callback1)
        --     end
        --     self:getWarInfo(callback)
        -- end
    end
    
    -- -- 初始化建筑头顶图标
    -- if(self.initBuildingFlag == false and self:checkShowplatWar())then
    --     self.initBuildingFlag = true
    --     self:refreshOceanCenterLED()
    -- end
end

---------------------以下连胜记录------------------------

function platWarVoApi:getMessageExpireTime(type)
    if self.messageExpireTime and type then
        return self.messageExpireTime[type]
    else
        return - 1
    end
end
function platWarVoApi:formatMessageTab(type, callback)
    local isSuccess = false
    local round = self:getPMatchCurRound()
    local matchType = self:getSignStatus()
    if base.serverTime > self.messageExpireTime[type] and round > 0 and matchType ~= nil and self.platWarUrl then
        local httpUrl = "http://"..self.platWarUrl.."/tank-server/public/index.php/api/crossplatwar/pointMatchEvents"
        local platWarId = self:getPlatWarId()
        local eventType
        if type == 1 then
            eventType = 2
        else
            eventType = 1
        end
        -- local reqStr="uid="..playerVoApi:getUid().."&zoneid="..base.curZoneID.."&bid="..platWarId.."&matchType="..matchType.."&eventType="..eventType.."&round="..round
        -- print("pointMatchEvents_reqStr ##### ",httpUrl.."?"..reqStr)
        local reqTb = {uid = playerVoApi:getUid(), zoneid = base.curZoneID, bid = platWarId, matchType = matchType, eventType = eventType, round = round}
        local retStr = G_sendHttpRequestPost(G_getIsMustHttps(httpUrl), "", reqTb)
        -- print("retStr === ",retStr)
        if(retStr ~= "")then
            local retData = G_Json.decode(retStr)
            if retData and retData.ret == 0 then
                if retData.data and retData.data.eventDatas then
                    local eventDatas = retData.data.eventDatas
                    for k, v in pairs(eventDatas) do
                        self:addMessage(type, v)
                    end
                    if self.messageTab and self.messageTab[type] then
                        while SizeOfTable(self.messageTab[type]) > platWarCfg.streakMaxNum do
                            table.remove(self.messageTab[type], platWarCfg.streakMaxNum + 1)
                        end
                    end
                end
                
                self.messageExpireTime[type] = self:getPMatchExpireTime()
                isSuccess = true
            end
        end
    end
    if callback then
        callback(isSuccess)
    end
end

function platWarVoApi:getMessageTab(type)
    if type and self.messageTab and self.messageTab[type] then
        return self.messageTab[type]
    else
        return self.messageTab
    end
end

function platWarVoApi:addMessage(type, mData)
    if type and mData and SizeOfTable(mData) > 0 then
        local mType = tonumber(mData[1])
        local serverId = mData[2]
        local name = mData[3]
        local platId = mData[4]
        local serverName = self:getServerName(serverId)
        local platName = self:getPlatNameStr(platId)
        -- print("mType",mType)
        -- print("serverId",serverId)
        -- print("name",name)
        local winNum = 0
        local color = G_ColorWhite
        for k, v in pairs(platWarCfg.winningStreak) do
            if mType and mType == v then
                winNum = k
            end
        end
        if winNum > 0 then
            color = G_ColorGreen
        else
            color = G_ColorRed
        end
        if mType then
            local str
            if mType == 1 then
                str = getlocal("world_war_winning_streak_"..mType, {platName.." "..serverName, name})
            else
                str = getlocal("world_war_winning_streak_"..mType, {platName.." "..serverName, name, winNum})
            end
            local lb = GetTTFLabelWrap(str, 22, CCSizeMake(550, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            local cellHeight = lb:getContentSize().height + 5
            local msgData = {str, cellHeight, color}
            -- if type and type==2 then
            -- table.insert(self.messageTab[2],msgData)
            -- end
            table.insert(self.messageTab[type], msgData)
        end
    end
end

---------------------以上连胜记录------------------------

---------------------以下积分赛战报------------------------
function platWarVoApi:getMyReportExpireTime()
    return self.myReportExpireTime
end
function platWarVoApi:getReportNum()
    return self.reportNum
end
function platWarVoApi:setReportNum(num)
    self.reportNum = num
end
function platWarVoApi:formatMyReportList(callback)
    local isSuccess = false
    local round = self:getPMatchCurRound()
    if base.serverTime > self.myReportExpireTime and round > 0 and self.platWarUrl then
        self.myReportList = {}
        
        -- http://192.168.8.213/tank-server/public/index.php/api/platWar/pointMatchReport/list?uid=1000002&zoneid=1&bid=b25&round=4&matchType=1
        local httpUrl = "http://"..self.platWarUrl.."/tank-server/public/index.php/api/crossplatwar/pointMatchReport/list"
        -- print("httpUrl", httpUrl)
        local platWarId = self:getPlatWarId()
        
        local matchType = self:getSignStatus()
        -- local reqStr="uid="..playerVoApi:getUid().."&zoneid="..base.curZoneID.."&bid="..platWarId.."&round="..round.."&matchType="..matchType
        -- print("reqStr",reqStr)
        local reqTb = {uid = playerVoApi:getUid(), zoneid = base.curZoneID, bid = platWarId, round = round, matchType = matchType}
        local retStr = G_sendHttpRequestPost(G_getIsMustHttps(httpUrl), "", reqTb)
        -- deviceHelper:luaPrint("libaoret:"..retStr)
        if(retStr ~= "")then
            local retData = G_Json.decode(retStr)
            if retData and retData.ret == 0 then
                if retData.data and retData.data.pointMatchReportlist then
                    local pointMatchReportlist = retData.data.pointMatchReportlist
                    self:addReport(pointMatchReportlist)
                    -- for k,v in pairs(pointMatchReportlist) do
                    -- print("k~~~",k,v,v[1],v[5],type(v[5]))
                    -- end
                end
                
                self.myReportExpireTime = self:getPMatchExpireTime()
                isSuccess = true
            end
        end
    end
    if callback then
        callback(isSuccess)
    end
end
function platWarVoApi:addReport(data)
    if data and SizeOfTable(data) > 0 then
        self.myReportList = {}
        for k, v in pairs(data) do
            local rid = v[1]
            local pData1 = v[2] or {}
            local pData2 = v[3] or {}
            local winnerID = v[4] or ""
            local resultTb = v[5] or {}
            if v[5] and type(v[5]) == "string" then
                resultTb = G_Json.decode(v[5])
            end
            local roundIndex = v[6] or 1
            local landType = v[7] or {}
            local selfID = playerVoApi:getUid() .. "-"..base.curZoneID
            local strategy = {}
            local point = 0
            local rankPoint = 0
            if type(landType) == "string" then
                landType = Split(landType, ",")
            elseif type(landType) ~= "table" then
                landType = {}
            end
            local isRead = 1
            if type(pData1) ~= "table" then
                pData1 = {}
            end
            if type(pData2) ~= "table" then
                pData2 = {}
            end
            if type(winnerID) ~= "string" then
                winnerID = ""
            end
            
            local id1
            local id2
            local player1
            if pData1 then
                local pData = pData1
                local serverID = tostring(pData[1]) or ""
                local uid = tonumber(pData[2])
                if uid then
                    local id = uid.."-"..serverID
                    id1 = uid.."-"..serverID
                    local nickname = tostring(pData[3]) or ""
                    local point1 = tonumber(pData[4]) or 0
                    local rankPoint1 = tonumber(pData[5]) or 0
                    local pic = tonumber(pData[6]) or 1
                    local rank = tonumber(pData[7]) or 1
                    local level = tonumber(pData[8]) or 1
                    local fc = tonumber(pData[9]) or 0
                    local allianceName = tostring(pData[10]) or ""
                    local serverName = self:getServerName(serverID) or ""
                    -- local bpic = pData[13]
                    -- local apic = pData[14]
                    local platId = pData[13]
                    strategy[1] = pData[12] or {1, 2, 3}
                    if type(strategy[1]) ~= "table" then
                        strategy[1] = {1, 2, 3}
                    end
                    if selfID == id then
                        point = point1
                        rankPoint = rankPoint1
                    end
                    local data = {uid = uid, zid = serverID, id = id, nickname = nickname, allianceName = allianceName, pic = pic, rank = rank, level = level, fc = fc, serverName = serverName, bpic = bpic, apic = apic, platId = platId, betNum = betNum}
                    player1 = platWarPlayerVo:new()
                    player1:init(data)
                end
            end
            local player2
            if pData2 then
                local pData = pData2
                local serverID = tostring(pData[1]) or ""
                local uid = tonumber(pData[2])
                if uid then
                    local id = uid.."-"..serverID
                    id2 = uid.."-"..serverID
                    local nickname = tostring(pData[3]) or ""
                    local point2 = tonumber(pData[4]) or 0
                    local rankPoint2 = tonumber(pData[5]) or 0
                    local pic = tonumber(pData[6]) or 1
                    local rank = tonumber(pData[7]) or 1
                    local level = tonumber(pData[8]) or 1
                    local fc = tonumber(pData[9]) or 0
                    local allianceName = tostring(pData[10]) or ""
                    local serverName = self:getServerName(serverID) or ""
                    -- local bpic = pData[13]
                    -- local apic = pData[14]
                    local platId = pData[13]
                    strategy[2] = pData[12] or {1, 2, 3}
                    if type(strategy[2]) ~= "table" then
                        strategy[2] = {1, 2, 3}
                    end
                    if selfID == id then
                        point = point2
                        rankPoint = rankPoint2
                    end
                    local data = {uid = uid, zid = serverID, id = id, nickname = nickname, allianceName = allianceName, pic = pic, rank = rank, level = level, fc = fc, serverName = serverName, bpic = bpic, apic = apic, platId = platId, betNum = betNum}
                    player2 = platWarPlayerVo:new()
                    player2:init(data)
                end
            end
            
            local bType = self:getSignStatus()
            local battleData = {id1, id2, winnerID, resultTb, landType, strategy, nil, nil, bType, rid, isRead}
            local battleVo = platWarBattleVo:new()
            battleVo:init(battleData, player1, player2)
            local reportData = {battleData = battleVo, point = point, isRead = isRead, rid = rid, rankPoint = rankPoint, roundIndex = roundIndex}
            local reportVo = platWarBattleReportVo:new()
            reportVo:init(reportData)
            table.insert(self.myReportList, reportVo)
        end
        local function sortFunc(a, b)
            return a.rid > b.rid
        end
        table.sort(self.myReportList, sortFunc)
        
        -- if SizeOfTable(self.myReportList)>=self:getReportNum() then
        -- self:setReportHasMore(false)
        -- else
        -- self:setReportHasMore(true)
        -- end
    end
end
--type：1积分赛，2淘汰赛
function platWarVoApi:getMyReportList(type)
    if type == nil or type == 1 then
        return self.myReportList
    else
        local reportList = {}
        local btype = self:getSignStatus()
        if btype ~= nil then
            local bList = self:getBattleList(btype)
            local selfID = playerVoApi:getUid() .. "-"..base.curZoneID
            for k, v in pairs(bList) do
                if v then
                    for m, n in pairs(v) do
                        local rid = n.roundID
                        local roundIndex = n.roundID
                        if roundIndex and roundIndex > 0 then
                            local roundStatus = self:getRoundStatus(roundIndex)
                            if roundStatus == 30 then
                                local rankPoint = 0
                                local point = 0
                                local winNum = 0
                                if n.resultTb then
                                    for k, v in pairs(n.resultTb) do
                                        if selfID == v then
                                            winNum = winNum + 1
                                        end
                                    end
                                end
                                -- if platWarCfg["tmatchPoint"] and platWarCfg["tmatchPoint"][winNum] then
                                --     point = platWarCfg["tmatchPoint"][winNum]
                                -- end
                                local isRead = 1
                                if (n.id1 and n.id1 == selfID) or (n.id2 and n.id2 == selfID) then
                                    local reportData = {battleData = n, point = point, isRead = isRead, rid = rid, rankPoint = rankPoint, roundIndex = roundIndex}
                                    local reportVo = platWarBattleReportVo:new()
                                    reportVo:init(reportData)
                                    table.insert(reportList, reportVo)
                                end
                            end
                        end
                    end
                end
            end
            if reportList and SizeOfTable(reportList) > 0 then
                local function sortFunc(a, b)
                    return a.rid > b.rid
                end
                table.sort(reportList, sortFunc)
            end
        end
        return reportList
    end
end
--type：1积分赛，2淘汰赛
function platWarVoApi:getMyReportNum(type)
    local num = 0
    local list = self:getMyReportList(type)
    if list then
        num = SizeOfTable(list)
    end
    return num
end

function platWarVoApi:setIsRead(rid)
    local list = self:getMyReportList()
    for k, v in pairs(list) do
        if v.rid == rid then
            self.myReportList[k].isRead = 1
        end
    end
end

function platWarVoApi:getMinAndMaxRid()
    local minId, maxId = 0, 0
    local list = self:getMyReportList()
    local num = SizeOfTable(list)
    if list[1] and list[num] then
        if list[1].rid then
            maxId = list[1].rid
        end
        if list[num].rid then
            minId = list[num].rid
        end
    end
    return minId, maxId
end

function platWarVoApi:getReportHasMore()
    return self.reportHasMore
end
function platWarVoApi:setReportHasMore(reportHasMore)
    self.reportHasMore = reportHasMore
end

function platWarVoApi:getReportFlag()
    return self.reportFlag
end
function platWarVoApi:setReportFlag(reportFlag)
    self.reportFlag = reportFlag
end

---------------------以上积分赛战报------------------------
--积分赛当前的轮次，第几场，过了积分赛取最后一轮
function platWarVoApi:getPMatchCurRound()
    local roundIndex = 0
    local pmatchTimeTb = self:getPointBattleTimeList()
    local checkStatus = self:checkStatus()
    if checkStatus >= 20 and checkStatus < 30 then
        for k, v in pairs(pmatchTimeTb) do
            local pTime = tonumber(v)
            if base.serverTime < pTime then
                break
            end
            roundIndex = k
        end
    elseif checkStatus >= 30 then
        roundIndex = SizeOfTable(pmatchTimeTb)
    end
    return roundIndex
end
--获取积分赛过期时间
function platWarVoApi:getPMatchExpireTime(includeTMatch)
    local time = 0
    local checkStatus = self:checkStatus()
    local lastTime = self:getEndtime()
    if includeTMatch == true then
        local bType = self:getSignStatus()
        lastTime = self:getTMatchExpireTime() or self:getEndtime()
    end
    if(checkStatus < 20)then
        time = self:getPointBattleTimeList()[1] or lastTime
    elseif checkStatus >= 20 and checkStatus < 30 then
        local flag = false
        local pmatchTimeTb = self:getPointBattleTimeList()
        for k, v in pairs(pmatchTimeTb) do
            local pTime = tonumber(v)
            if base.serverTime < pTime then
                time = pTime
                flag = true
                break
            end
        end
        if(flag == false)then
            time = lastTime
        end
    else
        time = lastTime
    end
    return time
end
--获取淘汰赛过期时间
function platWarVoApi:getTMatchExpireTime()
    local time = 0
    local warStatus = self:checkStatus()
    if(warStatus < 30)then
        time = self["tmatchTimeTb"][1] + platWarCfg.battleTime * 3
    elseif(warStatus >= 40)then
        time = self:getEndtime()
    else
        local tmatchRounds = #self["tmatchTimeTb"]
        for i = 1, tmatchRounds do
            local roundStatus = self:getRoundStatus(i)
            if(roundStatus < 30)then
                time = self["tmatchTimeTb"][i]
                break
            end
        end
        if time > 0 then
            time = time + platWarCfg.battleTime * 3
        else
            time = self:getEndtime()
        end
    end
    return time
end
function platWarVoApi:getRoundStr(roundID, isShowGroup)
    if isShowGroup == nil then
        isShowGroup = true
    end
    local roundStr = ""
    if roundID >= 5 then
        if isShowGroup then
            local groupStr = ""
            if roundID == 5 then
                roundStr = getlocal("world_war_semifinal", {groupStr})
            elseif roundID == 6 then
                roundStr = getlocal("world_war_typeFinal", {groupStr})
            end
        else
            if roundID == 5 then
                roundStr = getlocal("world_war_semi_final_battle")
            elseif roundID == 6 then
                roundStr = getlocal("world_war_final_battle")
            end
        end
    else
        local index = 5 - roundID
        if index then
            if index == 1 then
                roundStr = getlocal("world_war_groupChampion")
            else
                roundStr = getlocal("world_war_knockOutDesc", {math.pow(2, index), math.pow(2, index - 1)})
            end
        end
    end
    return roundStr
end

-- 设置提醒玩家设置部队的标记
function platWarVoApi:setTroopsPromptFlag(flag)
    self.setTroopsPrompt = flag
end

-- 获取提醒玩家设置部队的标记
function platWarVoApi:getTroopsPromptFlag()
    return self.setTroopsPrompt
end

-- 积分赛结束，淘汰赛开始之前，参赛舰队会被清空，需要玩家重新设置
-- 设置玩家设置参赛舰队的标记
function platWarVoApi:setSecondTroopsFlag(flag)
    self.secondTroopsFlag = flag
end

-- 获取玩家设置参赛舰队的标记
function platWarVoApi:getSecondTroopsFlag()
    return self.secondTroopsFlag
end

-- 判断当前时间是否在积分赛结束，淘汰赛未开始的时间段内，此段时间内，玩家登陆游戏，需要提示玩家设置参赛部队
function platWarVoApi:checkNeedSetTroops()
    if platWarCfg == nil or self:getTroopsPromptFlag() == true then
        return false
    end
    -- 积分赛持续的天数
    local pointDays = platWarCfg.pmatchdays
    -- 积分赛最后一天几点结束
    local pointEndHours = self:getPMatchEndTime(1)
    -- 积分赛结束的时间戳   开始时间 + 报名时间 + 积分赛结束时间
    local pointEndTimes = self:getStarttime() + (pointDays - 1) * 86400 + pointEndHours * 3600
    -- 淘汰赛开始时间戳
    local knockoutStartHours = platWarCfg.tmatch1starttime[1]
    -- 淘汰赛开始前五分钟的时间戳 开始时间 + 报名时间 + 积分赛时间 + 淘汰赛开始前五分钟
    local knockoutStartTimes = self:getAuctionEndTime() + pointDays * 86400 + knockoutStartHours * 3600 - platWarCfg.setTroopsLimit
    if(base.serverTime > pointEndTimes and base.serverTime < knockoutStartTimes)then
        -- 提醒玩家设置部队标记
        self:setTroopsPromptFlag(true)
        return true
    else
        return false
    end
end

-- 设置冠军的vo
function platWarVoApi:setWinnerName(name, serverName)
    if self.winnerName == nil then
        self.winnerName = {}
    end
    self.winnerName["name"] = name
    self.winnerName["serverName"] = serverName
end

-- 获取冠军的vo  只可以取名字和服务器
function platWarVoApi:getWinnerName()
    if self.winnerName == nil then
        self.winnerName = {}
    end
    return self.winnerName
end

-- 刷新远洋中心头顶图标
function platWarVoApi:refreshOceanCenterLED()
    -- if base.oceanCenterSwitch ~= 1 then
    --     do return end
    -- end
    -- -- 是否刷新远洋中心的led
    -- if self:checkStatus() >= 10 and self:checkStatus() < 50 then
    --     if(buildings.allBuildings)then
    --         for k, v in pairs(buildings.allBuildings) do
    --             if(v:getType() == 102)then
    --                 -- 显示LED时，2：白天LED 3：夜晚LED
    --                 local showFlag = (portScene:checkNightLight() == false and 2 or 3)
    --                 v:setSpecialIconVisible(3, true, 102, showFlag)
    --                 do break end
    --             end
    --         end
    --     end
    -- end
end

------------- 新增 -------------

-- 竞拍 选择钻石数
function platWarVoApi:showSelectGemsSmallDialog(layerNum, parent, callback, minNum, maxNum)
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarAuctionSelectSD"
    local sd = platWarAuctionSelectSD:new()
    sd:init(layerNum, parent, callback, minNum, maxNum)
end

-- 竞拍记录
function platWarVoApi:showAuctionRecordDialog(layerNum)
    
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/platWarDialog/platWarAuctionRecordDialog"
        local td = platWarAuctionRecordDialog:new(list)
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("platWar_auctionRecord"), true, layerNum)
        sceneGame:addChild(dialog, layerNum)
    end
    
    local function onRequestEnd(fn, data)
        local ret, sData = base:checkServerData(data)
        if(ret == true)then
            showDialog(sData.data.log)
        end
    end
    socketHelper:platWarAuctionRecord(onRequestEnd)
end

-- 战术集训
function platWarVoApi:showTrainingSmallDialog(layerNum, parent, callback)
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarTrainingSD"
    local sd = platWarTrainingSD:new()
    sd:init(layerNum, parent, callback)
end

-- 声势比拼
function platWarVoApi:showMomentumDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/platWarDialog/platWarMomentumDialog"
        local td = platWarMomentumDialog:new()
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("platWar_momentum"), true, layerNum)
        sceneGame:addChild(dialog, layerNum)
    end
    self:getWarInfo(showDialog)
end

-- 显示竞拍界面
function platWarVoApi:showAuctionDialog(layerNum)
    
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/platWarDialog/platWarAuctionDialog"
        local td = platWarAuctionDialog:new()
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("platWar_auction"), true, layerNum)
        sceneGame:addChild(dialog, layerNum)
    end
    
    local function onRequestEnd(fn, data)
        local ret, sData = base:checkServerData(data)
        if(ret == true)then
            self:initAuctionData(sData.data.auction)
            showDialog()
        end
    end
    socketHelper:platWarAuctionInit(onRequestEnd)
end

-- 参赛信息
function platWarVoApi:showMatchInfoSmallDialog(layerNum, parent)
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarMatchInfoSD"
    local sd = platWarMatchInfoSD:new()
    sd:init(layerNum, parent)
end

-- 入围名单
function platWarVoApi:showMemberListDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarMemberListDialog"
    local td = platWarMemberListDialog:new()
    local tabTb = self:getPlatNameStrList()
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal("platWar_indexBtnName2"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

-- 排名奖励
function platWarVoApi:showRankRewardDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarRewardDialog"
    local td = platWarRewardDialog:new()
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("platWar_indexBtnName3"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

-- 竞猜记录
function platWarVoApi:showBetRecordSmallDialog(layerNum, parent, callback)
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarBetRecordSD"
    local sd = platWarBetRecordSD:new()
    sd:init(layerNum, parent, callback)
end

-- 纪念碑
function platWarVoApi:showMemoryMainDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/platWarDialog/platWarMemoryMainDialog"
        local td = platWarMemoryMainDialog:new()
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("platWar_memory"), true, layerNum)
        sceneGame:addChild(dialog, layerNum)
    end
    self:requestRankData(showDialog)
end

-- 历届名单
function platWarVoApi:showMemoryPlayerListDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarMemoryPlayerDialog"
    local td = platWarMemoryPlayerDialog:new()
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("platWar_listBtn"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

-- 入场券展示面板
function platWarVoApi:showTicketSmallDialog(layerNum, parent)
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarDisplayTicketSD"
    local sd = platWarDisplayTicketSD:new()
    sd:init(layerNum, parent)
end

-- 跨平台聊天
function platWarVoApi:showPlatChatDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/platWarDialog/platChatDialog"
    local td = platChatDialog:new()
    local tabTb = {getlocal("platWar_chat1"), getlocal("platWar_chat2")}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal("platWar_chat"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

-- 纪念碑战报列表
function platWarVoApi:showMemoryReportDialog(layerNum, rank)
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarMemoryReportDialog"
    local td = platWarMemoryReportDialog:new(rank)
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("arena_fightRecord"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

-- 竞拍
function platWarVoApi:requestAuction(callBack, id, gem, buy)
    local function onRequestEnd(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            self:initAuctionData(sData.data.auction)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:platWarAuctionBuy(onRequestEnd, id, gem, buy)
end

-- 声势比拼数据
function platWarVoApi:requestMomentum(callBack)
    local function onRequestEnd(fn, data)
        local ret, sData = base:checkServerData(data)
        if(ret == true)then
            self:initMomentumData(sData.data.platWar_momentum)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:platWarMomentumList(onRequestEnd)
end

-- 获取平台的入围名单数据
function platWarVoApi:requestPlatMemberList(callBack, platKey)
    local function onRequestEnd(fn, data)
        local ret, sData = base:checkServerData(data)
        if(ret == true)then
            self.platMemberList[platKey] = sData.data.list
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:platWarMemberList(onRequestEnd, platKey)
end

-- 纪念碑数据
function platWarVoApi:requestRankData(callBack)
    local function httpRequestCallBack()
        local httpUrl = "http://"..self.platWarUrl.."/tank-server/public/index.php/api/crossplatwar/monument/list"
        local reqTb = {}
        local retStr = G_sendHttpRequestPost(G_getIsMustHttps(httpUrl), "", reqTb)
        if(retStr ~= "")then
            local retData = G_Json.decode(retStr)
            if retData and retData.ret == 0 then
                self:initMemoryData(retData.data.list)
                if callBack then
                    callBack()
                end
            end
        end
    end
    self:requestPlatGetIp(httpRequestCallBack)
end

-- 获取平台的入围名单数据
function platWarVoApi:requestPlatGetIp(callBack)
    if self.platWarUrl == nil then
        local function onRequestEnd(fn, data)
            local ret, sData = base:checkServerData(data)
            if(ret == true)then
                self.platWarUrl = sData.data.url
                self:initPlatKey(sData.data.plats)
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper:platWarGetIp(onRequestEnd)
    else
        if callBack then
            callBack()
        end
    end
end

-- 当前平台战是否开启
function platWarVoApi:checkOpen()
    if self:getStarttime() and self:getEndtime() and base.serverTime >= self:getStarttime() and base.serverTime < self:getEndtime() then
        return true
    else
        return false
    end
end

-- 获取积分赛每天开始时间
function platWarVoApi:getPMatchStartTime(idx)
    if idx then
        return self:getPlatWarCfg("pmatchstarttime")[idx]
    else
        return self:getPlatWarCfg("pmatchstarttime")
    end
end

-- 获取积分赛每天结束时间
function platWarVoApi:getPMatchEndTime(idx)
    if idx then
        return self:getPlatWarCfg("pmatchendtime")[idx]
    else
        return self:getPlatWarCfg("pmatchendtime")
    end
end

-- 获取竞拍时间
function platWarVoApi:getAuctionTime()
    return self:getStarttime(), self:getAuctionEndTime()
end

-- 获取竞拍结束时间
function platWarVoApi:getAuctionEndTime()
    return self:getStarttime() + platWarCfg.signuptime * 86400
end

function platWarVoApi:initAuctionData(data)
    local tmp = {}
    if data and SizeOfTable(data) > 0 then
        for k, v in pairs(data) do
            v[4] = k
            table.insert(tmp, v)
        end
    else
        for k = 1, self:getPlatWarCfg("auctionLimit") do
            local v = {{}, 0, 0}
            v[4] = k
            table.insert(tmp, v)
        end
    end
    if SizeOfTable(tmp) > 0 then
        local function sortFunc(a, b)
            if a and b and a[3] and b[3] then
                if a[3] == b[3] then
                    return a[4] < b[4]
                else
                    return a[3] < b[3]
                end
            else
                return false
            end
        end
        table.sort(tmp, sortFunc)
    end
    self.auctionData = tmp
end

-- 竞拍数据
function platWarVoApi:getAuctionData()
    return self.auctionData
end

-- 获取集训等级
function platWarVoApi:getTrainingLevel(id)
    local bRet = 0
    if self.trainingData and self.trainingData[id] then
        bRet = self.trainingData[id]
    end
    return bRet
end

-- 获取集训消耗钻石
function platWarVoApi:getTrainingCostGems()
    local cfg = self:getPlatWarCfg("trainCost")
    local cfgLen = SizeOfTable(cfg)
    local index = self.trainingNum + 1
    if index > cfgLen then
        return cfg[cfgLen]
    else
        return cfg[index]
    end
end

-- 获取集训总等级
function platWarVoApi:getTrainingLevelTotal()
    if self.totalTrainingLv == nil then
        self.totalTrainingLv = 0
        for k, v in pairs(self:getPlatWarCfg("trainList")) do
            self.totalTrainingLv = self.totalTrainingLv + self:getTrainingLevel(v.type)
        end
    end
    return self.totalTrainingLv
end

-- 获取声势比拼数据
function platWarVoApi:getMomentumData(key)
    if key then
        return self.momentumData[key] or 0
    else
        return self.momentumData
    end
end

function platWarVoApi:getMomentumMaxValue()
    local list = self:getServerList()
    local bRet = 0
    for k, v in pairs(list) do
        bRet = bRet + self:getMomentumData(v[1])
    end
    return bRet
end

function platWarVoApi:initMomentumTaskList()
    self.momentumTaskList = {}
    if self.momentumTask and self.momentumTask.tk then
        for k, v in pairs(self.momentumTask.tk) do
            for kk, vv in pairs(v) do
                local tmp = {}
                tmp.group = k
                tmp.index = vv.i
                table.insert(self.momentumTaskList, tmp)
            end
        end
    end
end

-- 获取显示的任务列表
function platWarVoApi:getMomentumTaskList()
    return self.momentumTaskList or {}
end

-- 获取任务配置
function platWarVoApi:getMomentumTaskCfg(group, index)
    return self:getPlatWarCfg("taskList")[group][index]
end

function platWarVoApi:getMomentumTkData(group, index)
    local tmp = self.momentumTask.tk[group]
    if tmp then
        for k, v in pairs(tmp) do
            if v.i == index then
                return v
            end
        end
    end
end

-- 获取任务进度
function platWarVoApi:getMomentumTaskNow(group, index)
    local bRet = 0
    if self.momentumTask and self.momentumTask.tk then
        local data = self:getMomentumTkData(group, index)
        if data then
            bRet = data.cur
        end
    end
    return bRet
end

-- 获取任务可领取次数
function platWarVoApi:getMomentumTaskRewardNum(group, index)
    local bRet = 0
    if self.momentumTask and self.momentumTask.tk then
        local data = self:getMomentumTkData(group, index)
        if data then
            bRet = data.n
        end
    end
    return bRet
end

-- 获取任务已领取次数
function platWarVoApi:getMomentumTaskRewardGetNum(group, index)
    local bRet = 0
    if self.momentumTask and self.momentumTask.tk then
        local data = self:getMomentumTkData(group, index)
        if data then
            bRet = data.n1
        end
    end
    return bRet
end

-- 任务是否已领完
function platWarVoApi:checkMomentumTaskRewardComplete(group, index)
    local bRet = false
    if self.momentumTask and self.momentumTask.tk then
        local data = self:getMomentumTkData(group, index)
        local cfg = self:getMomentumTaskCfg(group, index)
        if data and data.n1 >= cfg.limit then
            bRet = true
        end
    end
    return bRet
end

-- 获取本轮已经押注的数量和最大押注数量
function platWarVoApi:getFlowerBetNumAndRoundMaxNum(round)
    local maxNum = self:getPlatWarCfg("supportList")[round]["supportLimit"]
    local betNum = 0
    local betData = self:getBetData(round)
    return SizeOfTable(betData), maxNum
end

function platWarVoApi:getPlatKey(idx)
    local tmp = self:getServerList()[idx]
    return tmp[1]
end

-- 获取平台名list
function platWarVoApi:getPlatNameStrList()
    local tmp = {}
    for k, v in pairs(self:getServerList()) do
        table.insert(tmp, v[2])
    end
    return tmp
end

function platWarVoApi:getPlatNameStr(key)
    local str = ""
    if key and key ~= "" then
        if self:getServerList() then
            for k, v in pairs(self:getServerList()) do
                if v[1] == key then
                    str = v[2]
                    do break end
                end
            end
        else
            str = getlocal("platWar_"..key)
        end
    end
    return str 
end

-- 获取各个平台的入围名单
function platWarVoApi:getPlatMemberList(platKey)
    return self.platMemberList[platKey]
end

-- 是否可以竞拍
function platWarVoApi:checkCanAuction(cellStatus)
    -- 是否在竞拍期
    if self:checkCanSign() == false then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("platWar_auctionPrompt2"), 28)
        return false
    end
    -- 是否已经拥有资格
    if self:getSignStatus() ~= nil then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("platWar_auctionPrompt3"), 28)
        return false
    end
    -- 是否被一口价购买
    if cellStatus == 2 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("platWar_auctionPrompt4"), 28)
        return false
    end
    return true
end

-- 是否显示纪念碑入口
function platWarVoApi:checkShowMemoryBtn()
    if base.platWarMemorySwitch == 1 then
        return true
    else
        return false
    end
end

-- 竞猜记录数据列表
function platWarVoApi:getBetRecordList()
    local bRet = {}
    for roundID = 1, 6 do -- 6轮
        local battleList = self:getBetData(roundID)
        bRet[roundID] = {}
        if battleList then
            for battleId, betVo in pairs(battleList) do
                local groupID, groupStr = self:getGroupIDByBIDAndRID(roundID, battleId)
                local recordVo = {}
                recordVo[1] = platWarVoApi:getPlayer(betVo.playerID)
                recordVo[2] = groupStr
                recordVo[3] = self:getPlatWarCfg("guessRate")[betVo.ratioIdx]
                recordVo[4] = 1
                table.insert(bRet[roundID], recordVo)
            end
        end
    end
    return bRet
end

-- 获取服务器名称 例：S23
function platWarVoApi:getServerName(serverId)
    return "S"..(serverId or "")
end

-- 初始化纪念碑数据
function platWarVoApi:initMemoryData(data)
    self.memoryData = {}
    for k, v in pairs(data) do
        local vo = {}
        vo.dateIdx = tonumber(RemoveFirstChar(k))
        for kk, vv in pairs(v) do
            vo[tostring(kk)] = vv
        end
        table.insert(self.memoryData, vo)
    end
    local function sortHandler(a, b)
        if a and b and a.dateIdx and b.dateIdx then
            return a.dateIdx < b.dateIdx
        else
            return false
        end
    end
    table.sort(self.memoryData, sortHandler)
end

-- 初始化纪念碑前八的所有战报
function platWarVoApi:initMemoryPlayerBattleLog(data)

    local function getPlayerVo(playerData)
        local tmp = {uid = tonumber(playerData[1]), zid = tonumber(playerData[3]), nickname = playerData[5], pic = tonumber(playerData[6]), level = tonumber(playerData[4]), fc = tonumber(playerData[9]), bpic = playerData[7], apic = playerData[8], platId = tonumber(playerData[2])}
        local playerVo = platWarPlayerVo:new()
        playerVo:init(tmp)
        return playerVo
    end

    self.memoryPlayerBattleLog = {}
    for k, v in pairs(data) do
        if tonumber(k) ~= nil and v.log then -- 过滤掉赛期的值
            self.memoryPlayerBattleLog[k] = {}
            for kk, vv in pairs(v.log) do
                local player1 = getPlayerVo(vv[7][1])
                local player2 = getPlayerVo(vv[7][2])
                -- 战斗结果
                local resultTb = {player2.id, player2.id, player2.id}
                local victoryNum = 0
                for kk, vv in pairs(vv[4]) do
                    resultTb[kk] = player1.id
                    victoryNum = victoryNum + 1
                end
                local winnerID = victoryNum > 1 and player1.id or player2.id
                local strategy = {player1.strategy, player2.strategy}
                local battleData = {player1.id, player2.id, winnerID, resultTb, vv[5], strategy, vv[1], tonumber(RemoveFirstChar(vv[2]))}
                local battleVo = platWarBattleVo:new()
                battleVo:init(battleData, player1, player2)

                table.insert(self.memoryPlayerBattleLog[k], battleVo)
            end
        end
    end
end

-- 获取纪念碑中一名玩家的战报列表
function platWarVoApi:getMemoryPlayerBattleLog(rank)
    if self.memoryPlayerBattleLog then
        return self.memoryPlayerBattleLog[tostring(rank)]
    end
end

-- 获得上一届前八名单
function platWarVoApi:getLastMemoryPlayerList()
    local len = #self.memoryData
    local bRet = self.memoryData[len] or {}
    return bRet, bRet.dateIdx or 0
end

-- 获得历届名单
function platWarVoApi:getMemoryPlayerList()
    return self.memoryData
end

function platWarVoApi:initMomentumData(data)
    if data.list then
        self.momentumData = data.list
    end
    if data.ranklist then
        self.momentumRank = data.ranklist
    end
end

-- 当前是否进入淘汰赛
function platWarVoApi:checkIsTMatch()
    if self:checkStatus() < 30 then
        return false
    else
        return true
    end
end

-- 声势比拼结束时间
function platWarVoApi:getMomentumEndTime()
    return self:getAuctionEndTime() + self:getPlatWarCfg("pmatchdays") * 86400
end

-- 获取我的平台key
function platWarVoApi:getMyPlatKey()
    return self.myPlatKey
end

-- 获取我贡献的声势
function platWarVoApi:getMyDonateMomentum()
    return self.myDonateMomentum
end

-- 是否有声势可以领奖
function platWarVoApi:checkMomentumTaskCanReward()
    if (platWarVoApi:getMomentumEndTime() - base.serverTime) <= 0 then
        return false
    end
    -- 声势任务
    local list = self:getMomentumTaskList()
    for k, v in pairs(list) do
        -- 有任务可以领奖
        if self:getMomentumTaskRewardNum(v.group, v.index) > 0 then
            return true
        end
    end
    return false
end

-- 是否需要设置部队
function platWarVoApi:checkHasTroopsNotSet()
    if self:getSetFleetStatus() ~= 0 then
        return false
    end
    for k = 0, 2 do
        local num=0
        local fleetInfo = tankVoApi:getTanksTbByType(G_troopType_platWarTroop1 + k)
        for k,v in pairs(fleetInfo) do
            if SizeOfTable(v) == 0 then
                num = num + 1
            end
        end
        if num==6 then
            return true
        end
    end
    return false
end

-- 王者商店（普通）可以买东西
function platWarVoApi:checkCommonShopCanBuy()
    if platWarVoApi:getShopShowStatus() <= 0 then
        do return false end
    end
    local voList = self:getCommonList()
    local cfgList = self:getShopCommonItems()
    local propNum = self:getPoint()
    for k, v in pairs(voList) do
        local cfg = cfgList[v.id]
        if v.num < cfg.buynum and propNum >= cfg.price then
            return true
        end
    end
    return false
end

-- 王者商店（珍品）可以买东西
function platWarVoApi:checkRareShopCanBuy()
    if platWarVoApi:getShopShowStatus() ~= 2 then
        do return false end
    end
    local voList = self:getRareList()
    local cfgList = self:getShopRareItems()
    local propNum = self:getPoint()
    for k, v in pairs(voList) do
        local cfg = cfgList[v.id]
        if v.num < cfg.buynum and propNum >= cfg.price then
            return true
        end
    end
    return false
end

-- 检查入口图标是否显示红点
function platWarVoApi:checkMainIconShowRedPoint()
    local bRet = false
    if self.initFlag == 1 then

        bRet = self:checkMomentumTaskCanReward()
        if bRet then return bRet end

        bRet = self:checkHasTroopsNotSet()
        if bRet then return bRet end

        bRet = self:checkCommonShopCanBuy()
        if bRet then return bRet end

        bRet = self:checkRareShopCanBuy()
        if bRet then return bRet end

    end
    return bRet
end

-- 按声势排名高低获取平台keylist
function platWarVoApi:getPlatListByMomentum()
    return self.momentumRank
end

-- 初始化排名buff数据
function platWarVoApi:initRankBuffData(data)
    self.rankBuffData = data
end

function platWarVoApi:getRankBuffData()
    local bRet = {}
    if self.rankBuffData then
        for k, v in pairs(self.rankBuffData) do
            local vo = {}
            local cfg = self:getPlatWarCfg("rankBuffReward")[v[1]]
            vo.icon = "platWar_rankBuff" .. cfg.bid .. ".png"
            vo.name = getlocal("platWar_rankBuffName" .. cfg.bid,{cfg.bid == 1 and cfg.value or cfg.value*100})
            vo.time = v[2] + cfg.lastTime
            if vo.time > base.serverTime then
                table.insert(bRet, vo)
            end
        end
    end
    return bRet
end

-- 获取采集速度提升的buff
function platWarVoApi:getCollectBuff()
    local addRate = 0
    if self.rankBuffData then
        for k, v in pairs(self.rankBuffData) do
            local cfg = self:getPlatWarCfg("rankBuffReward")[v[1]]
            local time = v[2] + cfg.lastTime
            if cfg and cfg.type == 2 and time > base.serverTime then
                addRate = addRate + cfg.value
            end
        end
    end
    return addRate
end

function platWarVoApi:initPlatKey(data)
    self.serverList = {}
    for k, v in pairs(data) do
        local tmp = {}
        tmp[1] = tostring(v) -- id
        tmp[2] = getlocal("platWar_"..v) -- 平台名
        self.serverList[k] = tmp
    end
end

function platWarVoApi:getMailProp()--从配置文件中获取入场券道具
    return FormatItem(platWarCfg.mailProp)[1]
end

-------------------------------




