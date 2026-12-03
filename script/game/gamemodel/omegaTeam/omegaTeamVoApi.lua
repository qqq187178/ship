require "luascript/script/config/gameconfig/omegaTeamCfg"
omegaTeamVoApi = {
    lastWeekAllRankInfo = {}, -- 上周排行信息（前端展示）
    lastWeekMyRankNum = 0, -- 上周自己的排名（前端展示）
    lastWeekHurtValue = 0, -- 上周的伤害值（前端展示）
    bossTypeTb = {}, -- boss 类型 用于取昨日boss 1:昨日boss类型，2:当日boss类型
    bossAttackNum = 0, -- 可用进攻次数
    buyAttackNum = 0, -- 已购买次数
    recoverTimer = 0, -- 进攻次数恢复时间
    lastBuyTs = 0, -- 上次购买进攻次数时的时间戳
    Initialized = nil, -- 是否初始化
    lastRefreshTime = nil, -- 上次刷新排行榜的时间
    bid=0, -- 当前是第几周
    posX=nil, -- 小队x坐标
    posY=nil, -- 小队y坐标

    rewardBid=0, -- 领取的是哪期的奖励
    positionInfo = nil,
    sendChatFlag = false
}

function omegaTeamVoApi:initData(data)

    if data then
        if data.awardts then
            self.awardts = data.awardts
        end

        if data.attnum then
            self.bossAttackNum = data.attnum
        end
        if data.buynum then
            self.buyAttackNum = data.buynum 
        end
        if data.attnumts then
            self.recoverTimer = data.attnumts
        end
        if data.buyts then
            self.lastBuyTs = data.buyts 
        end

        if data.bid then
            self.bid = data.bid
        end

        self.Initialized = true
    end
end

-- 小队坐标信息
function omegaTeamVoApi:initTeamData(data)
    if data then
        if data.x then
            self.posX = data.x
        end

        if data.y then
            self.posY = data.y
        end

        if data.eTs then -- 小队过期时间
            self.ets = data.eTs
        end
    end

end

function omegaTeamVoApi:getTeamPos()
    if self.posX and self.posY then
        return ccp(self.posX, self.posY)
    end
end

function omegaTeamVoApi:getTeamEts()
    return self.ets
end

-- 各期奖励领取状态（里面放的是领过的）
function omegaTeamVoApi:getAwardStatusTb()
    return self.awardts
end

-- 排行奖励领取状态
function omegaTeamVoApi:getRankRewardState()
    local state = 0 -- 0 没领过 1 领过
    local rewardBid = self:getRewardBid()
    local getStatusTb = self:getAwardStatusTb()
    if type(getStatusTb) == "table" then
        for k, v in pairs(getStatusTb) do
            if v == rewardBid then -- 领过了
                state = 1
                do break end
            end
        end
    end
    return state
end


-- 当前应该领取的是哪期的奖励
function omegaTeamVoApi:getRewardBid()
    return self.rewardBid
end

function omegaTeamVoApi:updateRewardBid(rewardBid)
    self.rewardBid = rewardBid
end

-- 更新上周的排行数据
function omegaTeamVoApi:updateLastWeekRankData(rankData)
    self.lastWeekAllRankInfo = rankData
end

-- 更新小队位置信息
function omegaTeamVoApi:updatePosInfo(teamInfo)
    self:initTeamData(teamInfo)
    self.positionInfo = teamInfo
end

function omegaTeamVoApi:getPosInfo()
    return self.positionInfo
end

function omegaTeamVoApi:setSendFlag(flag)
    self.sendChatFlag = flag
end

function omegaTeamVoApi:getSendFlag()
    return self.sendChatFlag
end

function omegaTeamVoApi:getLastWeekRankData()
    return self.lastWeekAllRankInfo
end

-- 更新自己上周排行的排名
function omegaTeamVoApi:updateLastWeekRankNum(rankNum)
    self.lastWeekMyRankNum = rankNum
end

function omegaTeamVoApi:getLastWeekRankNum()
    return self.lastWeekMyRankNum
end

-- 更新上周的伤害值
function omegaTeamVoApi:updateLastWeekHurtValue(hurtValue)
    self.lastWeekHurtValue = hurtValue
end

function omegaTeamVoApi:getLastWeekHurtValue()
    return self.lastWeekHurtValue
end

function omegaTeamVoApi:clear()
    self.lastWeekAllRankInfo = {}
    self.lastWeekMyRankNum = 0
    self.lastWeekHurtValue = 0
    self.bossAttackNum = 0
    self.buyAttackNum = 0
    self.recoverTimer = nil
    self.lastBuyTs = 0
    self.Initialized = nil
    self.lastRefreshTime = nil
    self.positionInfo = nil
    self.sendChatFlag = false
    -- self.bid = nil
    self.posX = nil
    self.posY = nil 
    if self == nil then
        do return end
    end
end

-- 本期排行可领奖的开始时间
function omegaTeamVoApi:getRewardBeginTime()
    local weekDay = G_getFormatWeekDay(base.serverTime) -- 现在是周几
    -- 本周周一的零点时间戳
    local mondaySt = G_getWeeTs(base.serverTime)-(weekDay-1)*86400

    local beginDay = self:getOmegaTeamCfg("rewardTime")
    local beginTime = mondaySt + (beginDay - 1) * 86400
    if weekDay >= beginDay then
        beginTime = beginTime + 7 * 86400
    end
    return beginTime
end

function omegaTeamVoApi:isOpen()
    return G_checkSwitchOpen("omegaTeamSwitch")
end

-- 第几期的标识
function omegaTeamVoApi:getBid()
    return self.bid
end

--获取开启等级
function omegaTeamVoApi:getOpenLv()
    return self:getOmegaTeamCfg("openLv")
end

--获取配置
function omegaTeamVoApi:getOmegaTeamCfg(key)
    local cfg
    if key and omegaTeamCfg[key] then
        cfg = omegaTeamCfg[key]
    else
        cfg = omegaTeamCfg
    end
    return cfg
end

function omegaTeamVoApi:isCanEnter(isShowTips)
    if self:isOpen() == false then -- 开关没开
        if isShowTips then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage180"),30)
        end
        return false
    end
    local openLv = self:getOpenLv()
    if playerVoApi:getPlayerLevel() < openLv then -- 等级不足
        if isShowTips then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv", {openLv}),30)
        end
        return false
    end
    return true
end

-- 排行奖励配置
function omegaTeamVoApi:getBossRankAward(rankIdx)    
    local rankTb = self:getOmegaTeamCfg("Rank")[rankIdx].rankReward    
    local lastAwardTb = FormatItem(rankTb, nil, true)
    return lastAwardTb
end

-- 排行奖励领取剩余时间
function omegaTeamVoApi:getLastWeekRankAwardTime()
    -- if true then -- 第一期 todo
    --     do return "" end
    -- end

    -- local leftTime = G_getWeeTs(base.serverTime) + 86400 - base.serverTime
    local leftTime = self:getRewardBeginTime() - base.serverTime
    return getlocal("activity_shareHappiness_lastTimeTitle").." : "..GetTimeForItemStr(leftTime)
end

function omegaTeamVoApi:getLastDayRankFormatAward(idx)
    local rankAwardInfo = self:getOmegaTeamCfg("Rank")[idx]
    local rankArea, rankAwardTb = rankAwardInfo.rank, self:getBossRankAward(idx)
    return rankArea, rankAwardTb
end

---昨日排行所有数据
function omegaTeamVoApi:getLastDayAllRankInfoInCell(idx)
    local rankArea, rankAwardTb = self:getLastDayRankFormatAward(idx)
    return rankArea, rankAwardTb
end
--获取自身排名对应的奖励等级
function omegaTeamVoApi:getMyRankAwardIdx(rankIdx)
    
    local rankCfg = self:getOmegaTeamCfg("Rank")
    if rankIdx > 0 then
        for k, v in pairs(rankCfg) do
            local rankArea = v.rank
            if k < 5 and rankIdx >= rankArea[1] and rankIdx <= rankArea[2] then
                return k
            elseif k == 4 then
                return k
            end
        end
    end
    return "999+"
end

function omegaTeamVoApi:isHasLastWeekRankToGet()
    -- 伤害排名
    local rankNum = self:getLastWeekRankNum() or 0 -- 排名
    local hurtValue = self:getLastWeekHurtValue() or 0 -- 伤害值
    local rewardIdx = self:getMyRankAwardIdx(rankNum)
    local getStatus = self:getRankRewardState()

    local canReward, rankData, hasGet
    if tonumber(rewardIdx) then
        if getStatus == 0 then
            canReward = true
            rankData = {rankNum, hurtValue,rewardIdx}
            hasGet = false
        elseif getStatus == 1 then
            canReward = false
            rankData = {rankNum, hurtValue,rewardIdx}
            hasGet = true
        end
    else
        canReward = false
        rankData = {}
    end

    self:setTip(canReward == true and 1 or 0, self:getRewardBid())

    return canReward, rankData, hasGet
end

-- npc配置数据
function omegaTeamVoApi:getNPCCfg(groupIndex, bossIndex)
    local allCfg = self:getOmegaTeamCfg()
    if allCfg.Boss[groupIndex][bossIndex] then
        return allCfg.Boss[groupIndex][bossIndex]
    end
end

-- NPC部队船的数据
function omegaTeamVoApi:getBossShipInfo(groupIndex, bossIndex)
    if bossIndex == nil then
        return
    end
    local cfg = self:getOmegaTeamCfg()
    local bossCfg = self:getNPCCfg(groupIndex, bossIndex)
    if bossCfg then
        return bossCfg.tank
    end
end

-- NPC部队将领的数据
function omegaTeamVoApi:getBossHeroInfo(groupIndex, bossIndex)
    if bossIndex == nil then
        return
    end
    local cfg = self:getOmegaTeamCfg()
    local bossCfg = self:getNPCCfg(groupIndex, bossIndex)
    if bossCfg then
        return bossCfg.hero
    end
end

-- 进攻次数
function omegaTeamVoApi:getBossCurAttackNum()
    return self.bossAttackNum or 0
end

-- 最大进攻次数
function omegaTeamVoApi:getBossMaxAttackNum()
    return self:getOmegaTeamCfg("mul")
end

-- 可存储的最大进攻次数
function omegaTeamVoApi:getBossMaxSaveAttackNum()
    return self:getOmegaTeamCfg("bMax")
end

-- 下次攻击次数回复时间
function omegaTeamVoApi:getBossAtkRecoverTimer()
    if self.recoverTimer == nil or self.recoverTimer == 0 then
        return
    end
    local cfg = self:getOmegaTeamCfg()
    return (self.recoverTimer + cfg.bCD) - base.serverTime
end

--购买一次boss攻击次数获得体力数
function omegaTeamVoApi:getBossAttackOfBuyNum()
    return self:getOmegaTeamCfg("bCount")
end

-- 购买攻击次数的花费
function omegaTeamVoApi:getBossAttackOfBuyCost()
    local buyNum = self.buyAttackNum or 0
    if G_getWeeTs(self.lastBuyTs or 0) ~= G_getWeeTs(base.serverTime) then --跨天了
        buyNum = 0 --重置购买次数
    end
    local cfg = self:getOmegaTeamCfg()
    if cfg.bCost[buyNum + 1] then
        return cfg.bCost[buyNum + 1]
    else
        return cfg.bCost[SizeOfTable(cfg.bCost)]
    end
end

-- 攻击boss会获得的奖励
function omegaTeamVoApi:getBossAttackReward(bossType)
    local cfg = self:getOmegaTeamCfg()
    local bossCfg = cfg.boss[bossType]
    if bossCfg then
        local rewardTb = FormatItem(bossCfg, nil, true)
        return rewardTb
    end
end

-- 排行榜伤害门槛
function omegaTeamVoApi:getRankMinDamage()
    return self:getOmegaTeamCfg("rDmg")
end

-- boss图片
function omegaTeamVoApi:getBossIconPic(bossType)
    return "omg_bossIcon_1.png"
end

-- Omega小队名字
function omegaTeamVoApi:getOmegaTeamName()
    return getlocal("omegaTeam_lb1")
end

-- boss名字
function omegaTeamVoApi:getOmegaTeamBossName(type)
    return getlocal("omegaTeam_bossNameType" ..type)
end

function omegaTeamVoApi:getBossWorldMapTankId(group, bossIndex)
    local troopsData = self:getBossShipInfo(group, bossIndex)
    if troopsData then
        for k, v in ipairs(troopsData) do
            if v[1] then
                return tonumber(RemoveFirstChar(v[1]))
            end
        end
    end
end

--小队数据是否初始化
function omegaTeamVoApi:hasInitialized()
    if self.Initialized == nil or self.Initialized == false then
        return false
    end
    return true
end

-- 刷新按钮点击的CD处理
function omegaTeamVoApi:getLastRefreshTime()
    return self.lastRefreshTime
end

function omegaTeamVoApi:setLastRefreshTime()
    self.lastRefreshTime = base.serverTime
end

function omegaTeamVoApi:getRefreshCD()
    return tonumber(self:getOmegaTeamCfg("rankCD"))
end

-- 登陆之后位置信息处理
function omegaTeamVoApi:sendLoginPosInfo(omegaTeamInfo)
    self:initTeamData(omegaTeamInfo)

    if omegaTeamInfo and omegaTeamInfo.x and omegaTeamInfo.y then
        local dataTb = {
            bossMine={
                {
                    {omegaTeamInfo.x, omegaTeamInfo.y}
                }
            }
        }
        if omegaTeamInfo.eTs and base.serverTime < omegaTeamInfo.eTs then
            omegaTeamVoApi:sendChatMessage(dataTb)
        end
    end
end

-- 小队位置消息推送处理
function omegaTeamVoApi:sendChatMessage(paramsData)
    for kk, vv in pairs(paramsData.bossMine) do
        if vv[1] then
            local xPox, yPox = vv[1][1], vv[1][2]
            local posStr =  "(" .. xPox .. "," .. yPox .. ")"
            
            local paramTab = {}
            paramTab.functionStr = "map"
            paramTab.omegaTeamBoss = {xPox, yPox}
            paramTab.addStr = "go_attack"

            local paramsData = {subType = 4, contentType = 3, message = {key = "chatSystemMessage30", param = {posStr}}, ts = base.serverTime, paramTab = paramTab}
            chatVoApi:addChat(1, 0, "", 0, "", paramsData, base.serverTime)
        end
    end
end

-- 联动核心外边的奖励红点提示
function omegaTeamVoApi:setTip(flag, bid)
    local cacheKey="omegaTeam.reward.getFlag@"..playerVoApi:getUid()
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, tostring(flag).."_"..bid)
end

function omegaTeamVoApi:getTip()
	local cacheKey="omegaTeam.reward.getFlag@"..playerVoApi:getUid()
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

-- 通过本地存的数据判断有没有奖励
function omegaTeamVoApi:checkLocalHasReward()
    local hasReward = false -- 有没有奖励
    local str = omegaTeamVoApi:getTip()
    if str == "" or str == nil then
        hasReward = true
    else

        local dataTb = Split(str,"_")
        local flag = 0 -- 0 没奖励、1有奖励
        local bid = bid
        if dataTb[1] then
            flag = dataTb[1]
        end

        if dataTb[2] then
            bid = dataTb[2]
        end

        local weekDay = G_getFormatWeekDay(base.serverTime) -- 现在是周几
        -- 本周周一的零点时间戳
        local mondaySt = G_getWeeTs(base.serverTime)-(weekDay-1)*86400
        
        local localRewardBid = "b"..mondaySt
        local rewardDay = self:getOmegaTeamCfg("rewardTime")
        if weekDay < rewardDay then -- 取上一期的开始时间戳
            localRewardBid = "b"..(mondaySt - 7 * 86400)
        end

        if localRewardBid ~= bid then
            hasReward = true
        else
            hasReward = flag == 1 and true or false
        end 
        
    end
    return hasReward
end

---------------------接口开始---------------------

-- 初始化数据
function omegaTeamVoApi:requestInit(callback)
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData and sData.data then
                self:initData(sData.data)
                if type(callback) == "function" then
                    callback()
                end
            end
        end
    end
    socketHelper:omegaTeamRefresh(socketCallback)
end

-- 购买攻击次数
function omegaTeamVoApi:requestBuyAttackNum(callback)
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData and sData.data then
                -- 打点
                G_dadian2("omegaTeam_buyAttack", 1)
                self:initData(sData.data)
                if callback then
                    callback()
                end
            end
        end
    end
    socketHelper:omegaTeamBuyAttack(socketCallback)
end

--上周排行奖励领取接口
function omegaTeamVoApi:socketGetLastDayReward(callback)
    local rewardBid = self:getRewardBid()
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData and sData.data and sData.data.reward then
                FormatItem2(sData.data.reward, true, true)
                if callback then
                    callback()
                end

                omegaTeamVoApi:setTip(0, rewardBid)
            end
        end
    end
    socketHelper:omegaTeamGetRankReward(rewardBid, socketCallback)
end

-- 本周伤害排行数据
function omegaTeamVoApi:socketGetHurtRankData(callback)
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData and sData.data then
                if sData.data.shiprank then

                    local weekDay = G_getFormatWeekDay(base.serverTime)
                    local beginDay = self:getOmegaTeamCfg("rewardTime")
                    if weekDay >= beginDay then -- 本周周五及周五之后
                        -- 排行
                        if sData.data.shiprank[1] then
                            self:updateLastWeekRankData(sData.data.shiprank[1])
                        end

                        -- 自己的排名信息
                        if sData.data.shiprank[2] and sData.data.shiprank[2][1] then
                            self:updateLastWeekRankNum(sData.data.shiprank[2][1])
                        end

                        -- 伤害值
                        if sData.data.shiprank[2] and sData.data.shiprank[2][2] then
                            self:updateLastWeekHurtValue(sData.data.shiprank[2][2])
                        end

                    end

                    if callback then
                        callback(sData)
                    end
                end

                -- 领奖期数更新
                if sData.data.bid then
                    self:updateRewardBid(sData.data.bid)
                end
            end
        end
    end
    socketHelper:omegaTeamGetThisWeekRank(socketCallback)
end

-- 上周伤害排行数据
function omegaTeamVoApi:socketGetLastWeekHurtRankData(callback)
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData then
                if sData.data.ranklist then -- 排行数据
                    self:updateLastWeekRankData(sData.data.ranklist)
                end

                if sData.data.myrank then -- 自己的排行
                    self:updateLastWeekRankNum(sData.data.myrank)
                end

                if sData.data.mydmg then -- 伤害值
                    self:updateLastWeekHurtValue(sData.data.mydmg)
                end

                -- 领奖期数更新
                if sData.data.bid then
                    self:updateRewardBid(sData.data.bid)
                end

                if callback then
                    callback()
                end
            end
        end
    end
    socketHelper:omegaTeamGetLastWeekRank(socketCallback)
end

---------------------接口结束---------------------

---------------------界面开始---------------------

-- 世界地图欧米伽小队部队数据以及今日伤害信息
function omegaTeamVoApi:showOmegaTeamMainDialog(landData, layerNum)
    require "luascript/script/game/scene/gamedialog/omegaTeam/omegaTeamMainDialog"
    local td = omegaTeamMainDialog:new(landData, layerNum)
    local tbArr = {getlocal("omegaTeam_tab_title_1"), getlocal("omegaTeam_tab_title_2")}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("omegaTeam_lb1"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

-- 联动核心伤害排行榜和排行奖励（昨日排行）
function omegaTeamVoApi:showLastWeekRankInfoDialog(layerNum, closeCallback)
    require "luascript/script/game/scene/gamedialog/omegaTeam/omegaTeamLastWeekRankDialog"
    local td = omegaTeamLastWeekRankDialog:new(layerNum, closeCallback)
    local tbArr = {getlocal("oceanExpedition_reward_tab_1"),getlocal("omegaTeam_lb15")}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("omegaTeam_lb1"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

-- 奖励预览弹板
function omegaTeamVoApi:showRewardPreviewSD(layerNum, rewardBtnStr, rewardTb)
    require "luascript/script/game/scene/gamedialog/omegaTeam/worldAirShipSmallDialog"
    worldAirShipSmallDialog:showAttackReward(layerNum, rewardBtnStr, rewardTb)
end
---------------------界面结束---------------------