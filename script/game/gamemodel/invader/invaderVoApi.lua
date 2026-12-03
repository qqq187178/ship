--国土保卫战/入侵军的voapi
invaderVoApi={
    fromServerId=nil,--入侵者所在服务器
    totalEnemy=0,--总入侵数量
    killed=0,--已击杀数量
    startTime=nil,--入侵开始时间
    endTime=nil,--入侵结束时间
    killedRewardHadState={0,0,0},--nil,--击杀奖励领取状态
    buffTb=nil,--后端返回的保卫期buff配置，0 buff效果未开放 >0 buff效果开放，
               --{玩家对入侵军发起的队伍进行加速时钻石消耗打折,玩家所有定点迁城的钻石消耗打折,当前击杀比例未达到制定档位时所有内矿和野外矿点产出资源速度降低折扣}
    rewardVersion = nil,--奖励版本号
    myScore = 0,--我的积分
    myAllianceScore = 0,--我的军团积分

    dauArea = 0,--生产DAU倍数区间
    rankReward = 0,--排行榜奖励领取标识

    allianceRankTb=nil,--军团排名列表
    personRankTb=nil,--个人排名列表

    isInit = false,--是否已初始化数据
    lastInitTs = 0,--最近一次刷新数据的时间
    lastSatus = -1,--最近一次刷新数据时的战斗状态

    invaderInfo = nil,--入侵军界面展示信息以及当前部队详情
    searchTb = nil,--搜索到的入侵军集合（按圈划分，圈内排序,最后整合）

    miniMapData = nil,--小地图展示信息

    lastGetWantedTs = nil,--上一次获取悬赏榜的时间
    wantedTb = nil,--获取的悬赏榜数据

    BUFF_TYPE_1=1,--玩家对入侵军发起的队伍进行加速时钻石消耗
    BUFF_TYPE_2=2,--玩家所有定点迁城的钻石消耗打折
    BUFF_TYPE_3=3,--当前击杀比例未达到制定档位时所有内矿和野外矿点产出资源速度降低折扣
    require "luascript/script/config/gameconfig/invaderCfg"
}


--功能是否开启：-1：未配置活动时间，0：已配置活动时间，但未在活动时间内 1：在活动时间内 2：等级不够
function invaderVoApi:isOpen()
    if self.startTime and self.endTime and self.startTime > 0 and self.endTime > 0 then
        if base.serverTime > self.startTime and base.serverTime < self.endTime then
            local openLevel=self:getPermitLevel()
            local playerLv=playerVoApi:getPlayerLevel()
            if playerLv<openLevel then
                return 2,openLevel
            end
            return 1
        end
        return 0
    end
    return -1
end

function invaderVoApi:getPermitLevel()
    return invaderCfg.main.levelLimit
end

--个人积分排名上榜限制
function invaderVoApi:getPRankLimit()
    return invaderCfg.main.pRankLimit
end
--军团积分排名上榜限制
function invaderVoApi:getARankLimit()
    return invaderCfg.main.aRankLimit
end
--领取击杀奖励的个人积分限制
function invaderVoApi:getServerGiftLimit()
    return invaderCfg.main.serverGiftLimit
end

function invaderVoApi:getMultiKillBonus()
    return invaderCfg.main.multiKillBonus
end

function invaderVoApi:getBeginTime()
    return invaderCfg.main.beginTime[2]
end

function invaderVoApi:getBuffCfgValueByType(buffType)
    if buffType == self.BUFF_TYPE_1 then
        return invaderCfg.main.buff1
    elseif buffType == self.BUFF_TYPE_2 then
        return invaderCfg.main.buff2
    elseif buffType == self.BUFF_TYPE_3 then
        return invaderCfg.main.debuff1
    end
    return 0
end

function invaderVoApi:isSpecialPlatForm()
    -- if G_curPlatName() =="0" then
    --     do return true end
    -- end
    local platFormTb = invaderCfg.main.platform
    if platFormTb then
        for k,v in pairs(platFormTb) do
            if G_curPlatName() == v then
                do return true end
            end
        end
    end
    return false
end

-- function invaderVoApi:getSetRateByIndex(mIndex)
--     if mIndex and mIndex > 0 and mIndex <= SizeOfTable(invaderCfg.main.setRate) then
--         return invaderCfg.main.setRate[mIndex]
--     end
--     return invaderCfg.main.setRate[1]
-- end

function invaderVoApi:getWantedPoint(wIndex)
    if wIndex and wIndex > 0 and wIndex <= SizeOfTable(invaderCfg.main.wantedMul) then
        return invaderCfg.main.wantedMul[wIndex]
    end
    return 0
end

--解除入侵buff所需击杀率
function invaderVoApi:getReleaseBuffCfg()
    local baseRate = self:getKilledRateBase()
    return  math.floor(invaderCfg.main.cancelRate * baseRate)
end

--index  配置索引
function invaderVoApi:getKilledRewardCfg()
    local index = self:getRewardVersion()
    return invaderCfg["cfg"..index].server
end

function invaderVoApi:getAllianceRankCfg()
    local index = self:getRewardVersion()
    return invaderCfg["cfg"..index].alliance
end

function invaderVoApi:getPersonRankCfg()
    local index = self:getRewardVersion()
    return invaderCfg["cfg"..index].person
end

function invaderVoApi:getRewardByStall(stall)
    local serverCfg = self:getKilledRewardCfg()
    if serverCfg then
        for k,v in pairs(serverCfg) do
            if v and v.stall == stall then
                return v.gift
            end
        end
    end
    return nil
end

function invaderVoApi:getMaxGrade()
    return invaderCfg.main.maxGrade
end

-- 设置起始结束时间
function invaderVoApi:setTime(st,et)
    self.startTime = st
    self.endTime = et
end

function invaderVoApi:getTime()
    return self.startTime,self.endTime
end

--数据是否已初始化
function invaderVoApi:checkIfInited()
    return self.isInit
end

--获取入侵数据
function invaderVoApi:getInvaderData(callBack)
    local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.invasion~=nil then
                    self:update(sData.data.invasion)
                end
                if callBack then
                    callBack()
                end
            end
    end
    socketHelper:getInvaderData(onRequestEnd)
end


--更新技能数据
function invaderVoApi:update(data)
    if data then
        if data.serverId then--服务器id
            self.fromServerId = data.serverId
        end
        if data.enemy then--入侵敌军数
            self.totalEnemy = data.enemy
        end
        if data.dead then--已击杀
            self.killed = data.dead
        end
        if data.st then--起始时间
            self.startTime = data.st
        end
        if data.et then--结束时间
            self.endTime = data.et
        end

        if self.killedRewardHadState == nil then--击杀奖励table
            self.killedRewardHadState = {0,0,0}
        end
        if data.krewarded1 then--击杀奖励1领奖标识
            self.killedRewardHadState[1] = data.krewarded1
        end
        if data.krewarded2 then--击杀奖励2领奖标识
            self.killedRewardHadState[2] = data.krewarded2
        end
        if data.krewarded3 then--击杀奖励3领奖标识
            self.killedRewardHadState[3] = data.krewarded3
        end
        if data.score then--个人积分
            self.myScore = data.score
        end
        if data.daumul then--dau区间
            self.dauArea = data.daumul
        end
        if data.rrewarded then--排行榜奖励领取标识
            self.rankReward = data.rrewarded
        end
        if data.switches then
            self.buffTb = data.switches
        end
        if data.cfg then
            self.rewardVersion = data.cfg
        end
        local initFlag = false--是否是第一次初始化
        if self.isInit == false then
            self.isInit = true
            initFlag = true
        end
        if mainUI and mainUI.updateInvader then
            if initFlag == true then
                mainUI:updateInvader(true,true)--第一次初始化后弹出展示条+面板（战斗期和结算期才有面板）
            else
                mainUI:updateInvader()--非第一次初始化后则刷新显示
            end
        end
        eventDispatcher:dispatchEvent("invader.data.update")
    end
end

function invaderVoApi:tick()
    if self:isOpen() < 0 then
        do return end
    end
    if worldScene and worldScene.clayer and worldScene.clayer:isVisible() == true then
        local status = self:getBattleStatus()
        if self.isInit == false and status >= 0 then--初始化
            if base.serverTime > self.lastInitTs + 60 then--如果后端没有返回值则每60s请求1次
                self.lastInitTs = base.serverTime
                self:getInvaderData()
            end
        elseif self.isInit == true then
            if status ~= self.lastSatus then--状态发生变化时
                self.lastSatus = status
                self.lastInitTs = base.serverTime
                self:getInvaderData()
                if worldScene then
                    worldScene:updateInvaderSp()
                end
            elseif status == 1 and base.serverTime > self.lastInitTs + 60 then--保卫期 定时刷新
                self.lastInitTs = base.serverTime
                self:getInvaderData()            
            end
        end
    end
end

function invaderVoApi:getRewardVersion()
    if self.rewardVersion then
        return self.rewardVersion
    end
    return 1
end

function invaderVoApi:getTotalEnemy()
    return self.totalEnemy
end

function invaderVoApi:getKilledEnemy()
    return self.killed
end

function invaderVoApi:updateKilledEnemy(dead)
    if dead and self.killed ~= dead then
        self.killed = dead
        if mainUI and mainUI.updateInvader then
            mainUI:updateInvader(false)
        end
        eventDispatcher:dispatchEvent("invader.data.update",{initFlag = false})
    end
end

--获得击杀奖励满奖励比例基础
function invaderVoApi:getKilledRateBase()
    local rewardParaCfg = invaderCfg.main.rewardPara
    if self:isSpecialPlatForm() == true then
        rewardParaCfg = invaderCfg.main.spRewardPara
    end
    return math.max(math.ceil(rewardParaCfg[1]-math.pow(self.dauArea,2)/rewardParaCfg[2]),0)
end

--根据奖励档位得出当前档位所需击杀率 stall 奖励档位
function invaderVoApi:getStallRateByStall(stall)
    if stall and stall > 0 and stall <= SizeOfTable(invaderCfg.main.stallRate) then
        local baseRate = self:getKilledRateBase()
        if baseRate then
            return  math.floor(invaderCfg.main.stallRate[stall] * baseRate)
        end
    end
    return 100
end

function invaderVoApi:getKilledPercent()
    if self.totalEnemy > 0 and self.killed > 0 then
        local per = self.killed/self.totalEnemy
        if per >= 1 then
            return 100
        end
        return per * 100
    end
    return 0
end
function invaderVoApi:getFromServerName(serverId)
    if serverId then
        return GetServerNameByID(serverId)
    elseif self.fromServerId then
        return GetServerNameByID(self.fromServerId)
    end
    return "--"
end

--保卫期结束倒计时
function invaderVoApi:getEndCd()
    if self:isOpen() > 0 then
        local status,cdTime = self:getBattleStatus()
        if status == 1 and cdTime then
            return cdTime
        end
        if status ==0 then
            return -1
        end
    end
    return 0
end

--是否在保卫期内
function invaderVoApi:checkIfInBattle()
    if self:isOpen() > 0 and self:getBattleStatus() == 1 then
        return true
    end
    return false
end

--保卫期持续时间
function invaderVoApi:getBattleTotalTime()
    local guardTimeCfg = invaderCfg.main.guardTime
    if self:isSpecialPlatForm() == true then
        guardTimeCfg = invaderCfg.main.spGuardTime
    end
    if self.dauArea then
        return self.dauArea * guardTimeCfg[1] * 3600 + guardTimeCfg[2] * 3600
    else
        return invaderCfg.main.dauMul[2] * guardTimeCfg[1] * 3600 + guardTimeCfg[2] * 3600
    end
end

function invaderVoApi:getInvaderDisappearTime()
    return self.startTime + invaderCfg.main.beginTime[2] * 3600 + self:getBattleTotalTime()
end

--return -1 非战斗期/战斗尚未开始 -2 战斗已结束  0准备期  1保卫期 2结算期
function invaderVoApi:getBattleStatus()
    if self.startTime and self.endTime and self.startTime > 0 and self.endTime > 0 then
        if base.serverTime < self.startTime then
            return -1, self.startTime - base.serverTime--未开始
        elseif base.serverTime > self.endTime then --已结束
            return -2,0
        else
            local time1 = self.startTime + invaderCfg.main.beginTime[2] * 3600
            -- print("~~~~~~~~~getBattleStatus: ", time1, self.startTime, base.serverTime)
            if base.serverTime < time1 then--准备期
                -- print("~~~~~~~准备期")
                return 0, time1 - base.serverTime
            end
            time1 = time1 + self:getBattleTotalTime()
            -- print("~~~~~~~~~getBattleStatus2: ", time1, base.serverTime)
            if base.serverTime < time1 then--保卫期
                -- print("~~~~~~~保卫期")
                return 1, time1- base.serverTime
            end
            -- print("~~~~~~~结算期")
            return 2, self.endTime - base.serverTime
        end
    end
    return -1,0
end

--获得buff生效数值(0 buff效果未开放 >0 buff效果开放)   buffType buff类型
function invaderVoApi:checkIfBuffEffected(buffType,show)
    --保卫期内
    if self:checkIfInBattle() == true or show == true then
        if self.buffTb and buffType and self.buffTb[buffType] then
            local buffValue = self.buffTb[buffType]
            if buffValue > 0 then
                if buffType == invaderVoApi.BUFF_TYPE_3 then
                    if self:getKilledPercent() < self:getReleaseBuffCfg() then
                        return true
                    else
                        return false
                    end
                else
                    return true
                end
            end
        end
    end
    return false
end

--stall击杀奖励档位 返回值 0 未领取 1 已领取
function invaderVoApi:getKilledRewardHadState(stall)
    if self.killedRewardHadState and self.killedRewardHadState[stall] then
        return self.killedRewardHadState[stall]
    end
    return 0
end

--某档位的击杀奖励是否可以领取
function invaderVoApi:checkIfKilledRewardCanGet(stall)
    local rate = self:getStallRateByStall(stall)
    if math.floor(self:getKilledPercent()) >= rate then
        return true
    end
    return false
end

function invaderVoApi:getMyScore()
    return self.myScore
end

function invaderVoApi:getMyAllianceScore()
    if self.myAllianceScore then
        return self.myAllianceScore
    end
    return 0
end

function invaderVoApi:getMiniMapData()
    if self:checkIfInBattle() == true and self.miniMapData  then
        return self.miniMapData
    end
    return nil
end

-- 设置当前小地图的起始和结束idx
function invaderVoApi:setMiniMapIndex(starIdx,endIdx)
    self.miniMapStart = starIdx
    self.miniMapEnd = endIdx
end

-- 获取当前小地图的起始和结束idx
function invaderVoApi:getMiniMapIndex()
    return self.miniMapStart,self.miniMapEnd
end

function invaderVoApi:getAllianceRankTb()
    return self.allianceRankTb
end

function invaderVoApi:getPersonRankTb()
    return self.personRankTb
end

function invaderVoApi:getAllianceRankTbByRank(rank)
    if rank and rank > 0 and self.allianceRankTb and rank <= SizeOfTable(self.allianceRankTb) then
        return self.allianceRankTb[rank]
    end
    return nil
end

function invaderVoApi:getPersonRankTbByRank(rank)
    if rank and rank > 0 and self.personRankTb and rank <= SizeOfTable(self.personRankTb) then
        return self.personRankTb[rank]
    end
    return nil
end

--根据军团id得到该军团的排名和积分信息
function invaderVoApi:getAllianceRankByAid(aid)
    if self.allianceRankTb then
        local len = SizeOfTable(self.allianceRankTb)
        if len > 0 then
            for i=1,len do
                if self.allianceRankTb[i] and self.allianceRankTb[i][1] and self.allianceRankTb[i][1] == aid then
                    return i,self.allianceRankTb[i]
                end
            end
        end
    end
    return nil
end

function invaderVoApi:getInvaderInfoForShow()
    return self.invaderInfo
end

--得到当前搜索到的入侵军坐标
function invaderVoApi:getSearchPos(searchTimes)
    if self.searchTb then
        -- print("~~~~~~~~~~getSearchPos: ", SizeOfTable(self.searchTb))
        if searchTimes > 0 and searchTimes <= SizeOfTable(self.searchTb) then
            local posData = self.searchTb[searchTimes]
            if posData then
                return posData[1],posData[2]
            end 
        end
    end 
    return nil
end


-- 获取机器人镜像名字
function invaderVoApi:getRobotNameStr(name)
    local firstStr = string.sub(name,1,4)
    if firstStr=="npc_" then
        local robId = string.sub(name,5,string.len(name))
        robId = robId%1000
        -- 个位
        local geWei = math.floor(robId%10) + 1
        -- 十位
        local shiWei = math.floor((robId%100)/10) + 1
        -- 百位
        local baiWei = math.floor(robId/100) + 1
        baiWei = (geWei+shiWei+baiWei)%10 + 1 -- 百位数字容易重复，所以再加一层算法
        local robName = getlocal("alienWeapon_npc_name_1_"..geWei)..getlocal("alienWeapon_npc_name_2_"..shiWei)..getlocal("alienWeapon_npc_name_3_"..baiWei)
        return robName
    else
        return name
    end
end

function invaderVoApi:getWantedNum()
    if self.wantedTb then
        return SizeOfTable(self.wantedTb)
    end
    return 0
end

function invaderVoApi:getWantedDataByIndex(wIndex)
    -- return {悬赏排名，等级, 战力，当前血量，总血量，头像，头像框，头像挂件，击杀者名字}—是否已击杀通过当前血量是否为0来判断
    if self.wantedTb and wIndex > 0 and wIndex <= SizeOfTable(self.wantedTb) then
        return self.wantedTb[wIndex]
    end
    return nil
end

function invaderVoApi:resetLastWantedTs()
    self.lastGetWantedTs = 0
end

function invaderVoApi:showDialog(layer,layerNum)
    local status = invaderVoApi:getBattleStatus()
    -- if status > 0 then
    if status >= 0 then            
        require "luascript/script/game/scene/gamedialog/invader/invaderDialog"
        local td=invaderDialog:new()
        local mainDialog=td:init(layerNum)
        layer:addChild(mainDialog,layerNum)
    -- elseif status == 0 then--准备期按钮不可点击，自动跳转时也不用弹出提示
    else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("invader_gameOver"),30)
    end
end

function invaderVoApi:showSearchDialog(layer,layerNum)
    require "luascript/script/game/scene/gamedialog/invader/invaderSearchDialog"
    local td=invaderSearchDialog:new()
    local mainDialog=td:init(layerNum)
    layer:addChild(mainDialog,layerNum)
end

function invaderVoApi:showEnemyInfoSmallDialog(layerNum,data)
    require "luascript/script/game/scene/gamedialog/shambattleDialog/enemyInfoSmallDialog"

    local sd=enemyInfoSmallDialog:new(layerNum,nil,data,1)
    local dialog= sd:init(callback)
end

function invaderVoApi:showWantedSmallDialog(layerNum)
    local function showSDialog()
        require "luascript/script/game/scene/gamedialog/invader/invaderWantedSDialog"
        local sd=invaderWantedSDialog:new()
        local dialog= sd:init(layerNum)
    end
    if self.wantedTb and self.lastGetWantedTs and base.serverTime - self.lastGetWantedTs < 10 then
        showSDialog()
    else
        self:getInvaderWanted(showSDialog)
    end
end

function invaderVoApi:getKilledReward(stall,callBack)
    local openFlag = self:isOpen()
    if openFlag == 2 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_baifudali_levelLimit"),30)
        do return end
    end
    if openFlag == 1 then
        if self.myScore < self:getServerGiftLimit() then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("invader_scoreNotEnoughtTip",{FormatNumber(self:getServerGiftLimit())}),30)
            do return end
        end
        local function onRequestEnd(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.invasion~=nil then
                        self:update(sData.data.invasion)
                        local reward = self:getRewardByStall(stall)
                        if reward~=nil then
                            local award=FormatItem(reward) or {}
                            for k,v in pairs(award) do
                                G_addPlayerAward(v.type,v.key,v.id,v.num)
                            end
                            G_showRewardTip(award, true)
                        end
                    end
                    if callBack then
                        callBack()
                    end
                end
        end
        socketHelper:getInvaderKilledReward(stall,onRequestEnd)
    end
end


function invaderVoApi:requestMiniMap(callback)
    if self:checkIfInBattle() == true then
        local function getMapDataHandler(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.minimap then
                    self.miniMapData = sData.data.minimap
                end
                if callback then
                    callback()
                end
            end
        end
        socketHelper:invaderMiniMap(getMapDataHandler)
    else
        if callback then
            callback()
        end
    end
end

--根据难度搜索附近入侵军
function invaderVoApi:searchByGrade(grade,callback)
    if self:checkIfInBattle()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("invader_search_noTip"),30)
        do return end
    end
    local function getInvaderHandler(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.invaders then
                self.searchTb = {}
                local searchTb1,searchIndexTb = {},{}
                local myX,myY = playerVoApi:getMapX(),playerVoApi:getMapY()
                local invaders = sData.data.invaders
                local xdis,ydis = 0,0--x,y差值
                local maxDis = 0--x,y最大差值
                for k,v in pairs(invaders) do
                    if v and (grade == 0 or (grade > 0 and v[3] == grade))then
                        xdis = v[1]-myX
                        ydis = v[2]-myY
                        maxDis =  math.max(math.floor(math.abs(xdis)),math.floor(math.abs(ydis)))
                        if maxDis > 0 then
                            if searchTb1["d"..maxDis] == nil then
                                searchTb1["d"..maxDis] = {}
                                table.insert(searchIndexTb,maxDis)
                            end
                            local angle
                            if xdis ~= 0 then
                                local angle1 = math.deg(math.atan(math.abs(ydis)/math.abs(xdis)))
                                if xdis > 0 then
                                    if ydis < 0 then
                                        angle = 90 - angle1
                                    elseif ydis == 0 then
                                        angle = 90
                                    elseif ydis > 0 then
                                        angle = 90 + angle1
                                    end
                                elseif xdis < 0 then
                                    if ydis < 0 then
                                        angle = 270 + angle1
                                    elseif ydis == 0 then
                                        angle = 270
                                    elseif ydis > 0 then
                                        angle = 270 - angle1
                                    end
                                end
                                -- print("~~~~~~~~~angle1: ", xdis, ydis, angle1,angle)
                            elseif xdis == 0 then
                                if ydis < 0 then
                                    angle = 0
                                elseif ydis == 0 then
                                    angle = nil
                                elseif ydis > 0 then
                                    angle = 180
                                end
                            end
                            if angle then
                                v[4] = angle
                                table.insert(searchTb1["d"..maxDis],v)
                            end
                        end
                    end
                end
                                
                local function sortFunc(a,b)
                    if a and b and a[4] and b[4] then
                        return a[4]<b[4]
                    end
                end

                for k1,v1 in pairs(searchTb1) do
                    if v1 then
                        table.sort(v1,sortFunc)
                        -- print("~~k1: ",k1)
                        -- for kt,vt in pairs(v1) do
                        --     print("~~~~~~kt: ",kt)
                        --     if vt then
                        --         print("~~~~~~~~~~~~vt: ", vt[1], vt[2], vt[3], vt[4])
                        --     end
                        -- end
                    end
                end

                local function sortIndexFunc(a,b)
                    return a<b
                end
                table.sort(searchIndexTb,sortIndexFunc)

                if searchIndexTb and searchTb1 then
                    local index
                    for i=1,SizeOfTable(searchIndexTb) do
                        index = searchIndexTb[i]
                        if searchTb1["d"..index] then
                            local len = SizeOfTable(searchTb1["d"..index])
                            for j=1,len do
                                if searchTb1["d"..index][j] then
                                    table.insert(self.searchTb,searchTb1["d"..index][j])
                                end
                            end
                        end
                    end
                end 

                if callback then
                    callback()
                end
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("invader_findNull"),30)
            end
        end
    end
    socketHelper:searchInvaderByDifficult(playerVoApi:getMapX(),playerVoApi:getMapY(),grade,getInvaderHandler)
end

--获取入侵军的信息和当前的兵力情况
function invaderVoApi:getInvaderInfoNow(mid,callback)
    local function getInvaderHandler(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.invader then
                self.invaderInfo = sData.data.invader
                if self.invaderInfo and self.invaderInfo.x and self.invaderInfo.y then
                    worldBaseVoApi:setBaseInvaderInfo(tonumber(self.invaderInfo.x),tonumber(self.invaderInfo.y),self.invaderInfo)
                end
            end

            -- "troops":[["a10083",638],["a10083",638],["a10083",638],["a10083",638],["a10083",638],["a10083",638]],
            -- "hero":["h15-4-1","h6-4-1","h2-4-60","h10-4-1",0,0],
            -- "se":"e41"

            if callback then
                callback()
            end
        end
    end
    socketHelper:getInvaderInfo(mid,getInvaderHandler)
end

--获取军团排名情况
function invaderVoApi:getInvaderRank(callback)
    local function getRankHandler(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.rankingList then
                local rankList = sData.data.rankingList
                if rankList.a then
                    --{{2200007,200000,"静候轮回"},{2200002,100000,"最佳拍档"}}--军团击杀榜{军团id,击杀数,军团名}
                    self.allianceRankTb = rankList.a
                end
                if rankList.u then
                    --{{25007270,2947050,"华夏战神","59","",""},{22000005,100000,"拉风老男人","17","","b53"}}--个人击杀榜{uid,击杀数,昵称,pic,apic,bpic}
                    self.personRankTb = rankList.u
                end
                if rankList.ma then
                    self.myAllianceScore = tonumber(rankList.ma)
                end
            end

            if callback then
                callback()
            end
        end
    end
    local selfAlliance=allianceVoApi:getSelfAlliance()
    if selfAlliance then
        socketHelper:getInvaderRank(selfAlliance.aid,getRankHandler)
    else
        socketHelper:getInvaderRank(nil,getRankHandler)
    end
end

function invaderVoApi:getInvaderWanted(callback)
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.wantedList~=nil then
                self.wantedTb = sData.data.wantedList
                self.lastGetWantedTs = base.serverTime
                if callback then
                    callback()
                end
            end
        -- elseif sData.ret==-1105 then
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage1105"),28)
        end
    end
    socketHelper:getInvaderWanted(onRequestEnd)
end

function invaderVoApi:clear()
    self.fromServerId=nil--入侵者所在服务器
    self.totalEnemy=0--总入侵数量
    self.killed=0--已击杀数量
    self.startTime=nil--入侵开始时间
    self.endTime=nil--入侵结束时间
    self.killedRewardHadState = nil
    self.buffTb = nil
    self.rewardVersion = nil

    self.myScore = 0
    self.myAllianceScore = 0

    self.dauArea = nil
    self.rankReward = 0
    
    self.allianceRankTb = nil
    self.personRankTb = nil

    self.isInit = false
    self.lastInitTs = 0
    self.lastSatus = -1

    self.invaderInfo = nil
    self.searchTb = nil

    self.miniMapData = nil
    self.lastGetWantedTs = nil
    self.wantedTb = nil
end
