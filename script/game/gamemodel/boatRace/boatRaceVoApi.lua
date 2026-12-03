require "luascript/script/config/gameconfig/boatRaceCfg"

boatRaceVoApi=
{   
    -- 公共数据
    everyDayTime = 0, -- 每天重置时间戳
    shopAtTime = 0, -- 判断限定商店刷新购买次数
    mysteryShopTime = 0, -- 神秘商店时间戳
    limitShopTime = 0, -- 限定商店时间戳
    hasEndDataFlag = false, -- 是否已获得终结数据

    boatInfo = nil, -- 船的数据
    report = nil, -- 比赛数据
    raceEndTime = nil, -- 比赛真实的结束时间
    randRequestTime = 0, -- 随机的请求时间戳
    lastRaceOdds = {}, -- 未领奖赛季的赔率
    boatBetValueTotal = 0, -- 总下注数量

    -- 个人数据
    lastRaceId = 0, -- 最近一次的比赛
    lastBetNum = 0, -- 最近一次比赛下注的量
    lastBetBoatId = 0, -- 最近一次比赛下注的船
    lastRaceWinner = nil, -- 最近一次比赛结果
    lastRaceSpeedTimes = 0, -- 最近一次比赛下注船的加速次数
    lastRaceTroubleTimes = 0, -- 最近一次比赛下注船的减速次数
    hasAwarded = 0, -- 是否已经领奖
    taskList = nil, -- 当前任务列表
    leftJetton = 0, -- 剩余筹码
    jettonBuyTimes = 0, -- 兑换筹码次数
    extraReward = 0, -- 额外奖励标识

    shopList = nil, -- 商店货品需要后端同步
    leftCoin = 0, -- 剩余的兑换币
    limitBuyTimes = nil, -- 限购商店购买次数
    mysteryBuyTimes = nil, -- 神秘商店购买次数

    reportRound = {}, -- 存储当前赛跑数据的轮次 分四个船存储
    reportStartTimeMill = 0, -- 后端传过来的毫秒级时间戳
    localCheckTimeMill = 0, -- 本地存储的校验时间 毫秒级

    troubleId = 0, -- 当前已申请捣乱的船id
}

-- 清理数据
function boatRaceVoApi:clear()

    self.everyDayTime = 0
    self.shopAtTime = 0
    self.mysteryShopTime = 0
    self.limitShopTime = 0
    self.hasEndDataFlag = false

    self.boatInfo = nil
    self.report = nil
    self.raceEndTime = nil
    self.randRequestTime = 0
    self.lastRaceOdds = {}
    self.boatBetValueTotal = 0

    -- 个人数据
    self.lastRaceId = 0
    self.lastBetNum = 0
    self.lastBetBoatId = 0
    self.lastRaceWinner = nil
    self.lastRaceSpeedTimes = 0
    self.lastRaceTroubleTimes = 0
    self.hasAwarded = 0
    self.taskList = nil
    self.leftJetton = 0
    self.jettonBuyTimes = 0
    self.extraReward = 0

    self.shopList = nil
    self.leftCoin = 0
    self.limitBuyTimes = nil
    self.mysteryBuyTimes = nil

    self.reportRound = {}
    self.reportStartTimeMill = 0
    self.localCheckTimeMill = 0
    
    self.troubleId = 0
end

function boatRaceVoApi:initData(data)
    if data then

        if data.mts then
            self.localCheckTimeMill = G_getCurDeviceMillTime()
            self.reportStartTimeMill = math.floor(data.mts*1000)
        end

        if data.race then
            self.boatInfo = data.race

            self.boatBetValueTotal = 0
            for k,v in pairs(self.boatInfo) do
                self.boatBetValueTotal = self.boatBetValueTotal + (v[3] or 0)
            end
        end

        if data.bonusrate then
            self.lastRaceOdds = data.bonusrate
        end

        if data.report then
            self.report = data.report
            self:computeRaceEndTime()
        end

        local status,leftTime = self:getStatus()
        if status==3 and leftTime<30 then
            self.hasEndDataFlag = true
        end

        if data.items then
            self.shopList = data.items
        end

        if data.winner then
            self.lastRaceWinner = data.winner
        end

        if data.acceleratedtimes then
            self.lastRaceSpeedTimes = data.acceleratedtimes
        end

        if data.trickedtimes then
            self.lastRaceTroubleTimes = data.trickedtimes
        end

        if data.nextRefresh then
            self.mysteryShopTime = data.nextRefresh[1] or 0
            self.limitShopTime = data.nextRefresh[2] or 0
        end

        self.randRequestTime = math.random(1,15)

        if data.user then

            if data.user.raceid then
                self.lastRaceId = data.user.raceid
            end

            if data.user.bet then
                self.lastBetNum = data.user.bet
            end

            if data.user.boat and data.user.boat then
                self.lastBetBoatId = data.user.boat
            end
            
            if data.user.jetton then
                self.leftJetton = data.user.jetton
            end

            if data.user.coin then
                self.leftCoin = data.user.coin
            end

            if data.user.awarded then
                self.hasAwarded = data.user.awarded
            end

            if data.user.task then
                self.taskList = data.user.task
            end

            if data.user.exchanges then
                self.jettonBuyTimes = data.user.exchanges
            end

            if data.user.limitshop then
                self.limitBuyTimes = data.user.limitshop
            end

            if data.user.mysteryshop then
                self.mysteryBuyTimes = data.user.mysteryshop
            end

            if data.user.day_at then
                self.everyDayTime = data.user.day_at
            end

            if data.user.shop_at then
                self.shopAtTime = data.user.shop_at
            end

            if data.user.extrareward then
                self.extraReward = data.user.extrareward
            end
            
            if data.user.trickId then
                self.troubleId = data.user.trickId
            end
        end
    end
end

-- 请求初始化数据
function boatRaceVoApi:requestInitData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    local status = self:getStatus()
    local flag = nil
    if status==2 or status==3 then
        flag = 1
    end
    socketHelper:boatRaceInit(requestCallBack,self:getRaceId(),flag)
end

-- 离开比赛
function boatRaceVoApi:requestLeaveRace(callBack)
    local status = self:getStatus()
    if status==3 then
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper:boatRaceLeave(requestCallBack,self:getRaceId())
    end
end

-- 商店数据初始化
function boatRaceVoApi:requestShopInit(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if self.limitShopTime~=self.shopAtTime then
                self.limitBuyTimes = nil
            end
            if callBack then
                callBack()
            end
        end
    end
    local function initCallBack()
        socketHelper:boatRaceLimitShop(requestCallBack)
    end
    if self.taskList~=nil then -- 如果已经初始化user数据
        initCallBack()
    else
        boatRaceVoApi:requestInitData(initCallBack)
    end
end

function boatRaceVoApi:showMainDialog(layerNum)
    if playerVoApi:getPlayerLevel()<boatRaceCfg.main.level then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{boatRaceCfg.main.level}),30)
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/boatRace/boatRaceDialog"
        local td=boatRaceDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("boatRace_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    boatRaceVoApi:requestInitData(showDialog)
end

-- 下注小面板
function boatRaceVoApi:showBetSmallDialog(layerNum,parent,callBack,select)
    if self:getStatus()~=1 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage9411"),28)
        do return end
    end
    require "luascript/script/game/scene/gamedialog/boatRace/boatRaceBetSD"
    local td=boatRaceBetSD:new()
    td:init(layerNum,parent,callBack,select)
end

-- 比赛结果小面板
function boatRaceVoApi:showRaceResultSmallDialog(layerNum,parent,callBack)
    require "luascript/script/game/scene/gamedialog/boatRace/boatRaceResultSD"
    local td=boatRaceResultSD:new()
    td:init(layerNum,parent,callBack)
end

-- 任务小面板
function boatRaceVoApi:showRaceTaskSmallDialog(layerNum,parent,callBack)
    require "luascript/script/game/scene/gamedialog/boatRace/boatRaceTaskSD"
    local td=boatRaceTaskSD:new()
    td:init(layerNum,parent,callBack)
end

-- 商店
function boatRaceVoApi:showShopDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/boatRace/boatRaceShopDialog"
        local td=boatRaceShopDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("boatRace_shopTitle"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestShopInit(showDialog)
end

-- 下注领奖记录面板
function boatRaceVoApi:showBetRewardLogDialog(layerNum,logData)
    require "luascript/script/game/scene/gamedialog/boatRace/boatRaceBetRewardLogDialog"
    local td=boatRaceBetRewardLogDialog:new(logData)
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("serverwar_point_record"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

function boatRaceVoApi:getBoatRaceRequestParams()
    local status = self:getStatus()
    local flag = nil
    if status==2 or status==3 then
        flag = 1
    end
    local params={rid=self:getRaceId(),flag=flag}
    return params
end

-- 计算比赛最短时间
function boatRaceVoApi:computeRaceEndTime()
    if self.report then
        for k,v in pairs(self.report) do
            local len = #v
            if v[len] then
                if self.raceEndTime==nil then
                    self.raceEndTime = v[len][2]
                elseif self.raceEndTime>v[len][2] then
                    self.raceEndTime = v[len][2]
                end
            end
        end
    end
end

function boatRaceVoApi:getRoadLength()
    return boatRaceCfg.main.courseLength
end

-- 获取比赛时间，如果
function boatRaceVoApi:getRaceTime()
    return self.raceEndTime or 600
end

-- 获取当前状态
function boatRaceVoApi:getStatus()
    local time0 = G_getWeeTs(base.serverTime)

    -- 下注开始时间点
    local time1 = time0 + boatRaceCfg.main.betOpen[1][1]*3600 + boatRaceCfg.main.betOpen[1][2]*60
    -- 停止下注，准备时间点
    local time2 = time1 + boatRaceCfg.main.betTime
    -- 比赛开始时间点
    local time3 = time2 + boatRaceCfg.main.prepareTime
    -- 比赛结束时间点
    local time4 = time3 + self:getRaceTime()

    local time5 = time0 + boatRaceCfg.main.betOpen[2][1]*3600 + boatRaceCfg.main.betOpen[2][2]*60
    local time6 = time5 + boatRaceCfg.main.betTime
    local time7 = time6 + boatRaceCfg.main.prepareTime
    local time8 = time7 + self:getRaceTime()

    -- 状态，剩余时间，轮次
    local status,leftTime,round = 0,0,1
    if base.serverTime<time1 then
        status = 0 -- 等待下注
        leftTime = time1 - base.serverTime
        round = 1
    elseif base.serverTime>=time1 and base.serverTime<time2 then
        status = 1 -- 下注期间
        leftTime = time2 - base.serverTime
        round = 1
    elseif base.serverTime>=time2 and base.serverTime<time3 then
        status = 2 -- 等待比赛
        leftTime = time3 - base.serverTime
        round = 1
    elseif base.serverTime>=time3 and base.serverTime<time4 then
        status = 3 -- 正在比赛
        leftTime = time4 - base.serverTime
        round = 1
    elseif base.serverTime>=time4 and base.serverTime<time5 then
        status = 0 
        leftTime = time5 - base.serverTime
        round = 2
    elseif base.serverTime>=time5 and base.serverTime<time6 then
        status = 1
        leftTime = time6 - base.serverTime
        round = 2
    elseif base.serverTime>=time6 and base.serverTime<time7 then 
        status = 2
        leftTime = time7 - base.serverTime
        round = 2
    elseif base.serverTime>=time7 and base.serverTime<time8 then 
        status = 3
        leftTime = time8 - base.serverTime
        round = 2
    elseif base.serverTime>=time8 then 
        status = 4
        leftTime = time0 + 86400 - base.serverTime
        round = 1
    end
    return status,leftTime,round
end

-- 获取比赛的开始时间
function boatRaceVoApi:getRaceStartTime()
    local s,l,r = self:getStatus()
    if s==3 then
        local time0 = G_getWeeTs(base.serverTime)
        if r==1 then
            return time0 + boatRaceCfg.main.betOpen[1][1]*3600 + boatRaceCfg.main.betOpen[1][2]*60 + boatRaceCfg.main.betTime + boatRaceCfg.main.prepareTime
        else
            return time0 + boatRaceCfg.main.betOpen[2][1]*3600 + boatRaceCfg.main.betOpen[2][2]*60 + boatRaceCfg.main.betTime + boatRaceCfg.main.prepareTime
        end
    end
    return 0
end

function boatRaceVoApi:getBoatReport(boatId)
    return self.report[boatId]
end

-- 获取船的动画数据
function boatRaceVoApi:getBoatActionNow(boatId)
    local raceSt = self:getRaceStartTime()
    if raceSt>0 then
        local boatReport = self:getBoatReport(boatId)
        if boatReport then
            local nowTimeMill = self:getServerTimeMill()
            local len = #boatReport
            local round = boatRaceVoApi:getReportRound(boatId)
            for k=round-1,len do
                local v = boatReport[k]
                if v then
                    local endTime = raceSt+v[2]
                    if nowTimeMill<endTime then
                        local vo = {}
                        vo.time = endTime - nowTimeMill
                        vo.sPos = boatReport[k-1]~=nil and boatReport[k-1][1] or 0
                        vo.ePos = v[1]
                        vo.action = v[3]
                        self:setReportRound(boatId,round+1)
                        return vo
                    end
                end
            end
        end
    end
end

function boatRaceVoApi:getRaceId()
    local status,l,round = self:getStatus()
    local date
    if status==4 then
        date = G_getDate(base.serverTime+86400)
    else
        date = G_getDate(base.serverTime)
    end
    local day = date.day*10
    local month = date.month*1000
    local year = date.year*100000
    local raceId = year + month + day + round
    return raceId
end

function boatRaceVoApi:troubleHandler(data)
    if data and data.report and self.report then
        for k,v in pairs(data.report) do
            if v and v~=0 then
                self.report[k] = v
                eventDispatcher:dispatchEvent("boatRace.trouble.refresh",{boatId=k})
                if self:getTroubleId()==k then
                    self:setTroubleId(0)
                end
                do return end
            end
        end
    end
end

function boatRaceVoApi:getMyBetBoatId()
    return self.lastBetBoatId,self.lastBetNum
end

-- 获取船只幸运值
function boatRaceVoApi:getBoatLuckyValue(boatId)
    local value = 0
    if self.boatInfo and self.boatInfo[boatId] and self.boatInfo[boatId][1] then
        value = self.boatInfo[boatId][1]
    end
    return value
end

-- 获取船只赔率
function boatRaceVoApi:getBoatOddsValue(boatId)
    local value = 0
    if self.boatInfo and self.boatInfo[boatId] and self.boatInfo[boatId][2] then
        value = self.boatInfo[boatId][2]
    end
    return value
end

function boatRaceVoApi:getLeftJettonNum()
    return self.leftJetton
end

-- 是否有未领取的奖励
function boatRaceVoApi:checkHasReward()
    if self.lastRaceId>0 and self.lastRaceId~=self:getRaceId() and self.hasAwarded==0 then
        return true
    else
        return false
    end
end

-- 下注结束，请求比赛数据
function boatRaceVoApi:checkRequestReportData(callBack)

    local status,leftTime = self:getStatus()

    if self.boatInfo==nil then
        if status==1 then
            self.boatInfo = {}
            self:requestInitData(callBack)
            do return end
        end
    end

    if self.report==nil then
        if status==2 then
            if (boatRaceCfg.main.prepareTime-leftTime)>=self.randRequestTime then
                self:requestInitData(callBack)
                do return end
            end
        end
    end

    if self.boatInfo and self.report and self.hasEndDataFlag==false then
        if status==3 and leftTime<30 then
            self.hasEndDataFlag = true
            self:requestInitData(callBack)
            do return end
        end
    end

    if self.everyDayTime>0 then
        local time = G_getWeeTs(self.everyDayTime + 100000) + boatRaceCfg.main.refreshShop[1]*3600 + boatRaceCfg.main.refreshShop[2]*60
        if base.serverTime>time then
            print("self.everyDayTime",time,base.serverTime)
            self:requestInitData(callBack)
        end
    end
end

-- 获取可领的奖励
function boatRaceVoApi:getMyReward()
    local bRet = FormatItem(boatRaceCfg.main.baseReward)
    local odds = 0 -- 赔率
    local betId,betNum = self:getMyBetBoatId()
    print("betId,betNum",betId,betNum)
    if self:checkLastRaceIsWin()==true then
        odds = self.lastRaceOdds[betId] or 1
    else
        odds = boatRaceCfg.main.loseRate
    end
    if bRet[1] then
        bRet[1].num = math.ceil(bRet[1].num*odds*(betNum/100))
    end

    --竞猜获得代币提升x%
    local resAdd=G_addBuff("b46") or 0
    bRet[1].num = math.floor(bRet[1].num*(1+resAdd))
    
    if self.extraReward and self.extraReward>0 then
        local extraRewardTb = FormatItem(boatRaceCfg.pool[boatRaceCfg.main.extrapool],nil,true)
        if extraRewardTb[self.extraReward] then
            table.insert(bRet,extraRewardTb[self.extraReward])
        end
    end
    return bRet
end

-- 自己是否押对了
function boatRaceVoApi:checkLastRaceIsWin()
    if self.lastRaceWinner and self.lastBetBoatId and self.lastRaceWinner==self.lastBetBoatId then
        return true
    else
        return false
    end
end

-- 获取任务配置
function boatRaceVoApi:getTaskList()
    local bRet = {}
    for k,v in pairs(boatRaceCfg.task) do
        v.key = k
        table.insert(bRet,v)
    end
    local function sortAsc(a, b)
        if a.index and b.index then
            return a.index < b.index
        end
    end
    table.sort(bRet,sortAsc)
    return bRet
end



-- 获取任务进度和领奖次数
function boatRaceVoApi:getTaskRewardInfo(key)
    local schedule,times = 0,0
    if self.taskList and self.taskList[key] then
        schedule = self.taskList[key][1]
        times = self.taskList[key][2]
    end
    return schedule,times
end

-- 获取兑换筹码的价格
function boatRaceVoApi:getExchangeJettonPrice(num)
    local price = 0
    local times = self:getJettonBuyTimes()
    local len = #boatRaceCfg.main.changePrice
    for k=1,num do
        price = price + (boatRaceCfg.main.changePrice[k+times] or boatRaceCfg.main.changePrice[len])
    end
    return price
end

-- 筹码兑换次数
function boatRaceVoApi:getJettonBuyTimes()
    return self.jettonBuyTimes
end

-- 增加筹码兑换次数
function boatRaceVoApi:addJettonBuyTimes(num)
    self.jettonBuyTimes = self.jettonBuyTimes + num
end

-- 获取VIP额外赠送筹码
function boatRaceVoApi:getVIPFreeJetton()
    local vipLv = playerVoApi:getVipLevel()
    return (boatRaceCfg.main.jettonGive[vipLv] or 0)
end

-- 获取商店道具配置
function boatRaceVoApi:getShopPropList()
    local bRet = {}
    if self.shopList then
        for k,v in pairs(self.shopList) do
            bRet[k] = {}
            for kk,vv in pairs(v) do
                local cfg = boatRaceCfg.commodity[vv]
                if cfg then
                    cfg.key = vv
                    table.insert(bRet[k],cfg)
                end
            end
        end
    end
    return bRet
end

-- 获取剩余兑换币
function boatRaceVoApi:getLeftCoin()
    return self.leftCoin
end

-- 获取商店购买次数
function boatRaceVoApi:getShopBuyTimes(shopType,id)
    local bRet = 0
    if shopType==1 then
        if self.mysteryBuyTimes and self.mysteryBuyTimes[id] then
            bRet = self.mysteryBuyTimes[id]
        end
    else
        if self.limitBuyTimes and self.limitBuyTimes[id] then
            bRet = self.limitBuyTimes[id]
        end
    end
    return bRet
end

-- 检查跨天重置商店数据
function boatRaceVoApi:checkRefreshShop(callBack,times)
    local need = false
    if self.mysteryShopTime>0 and base.serverTime>self.mysteryShopTime then
        self.mysteryBuyTimes = nil
        need = true
    end
    if self.limitShopTime>0 and base.serverTime>self.limitShopTime then
        need = true
    end
    if need==true then
        times = times + 1
        self:requestShopInit(callBack)
    end
    return times
end

function boatRaceVoApi:getShopLeftTime(shopType)
    if shopType==1 then
        return self.mysteryShopTime - base.serverTime
    else
        return self.limitShopTime - base.serverTime
    end
end

function boatRaceVoApi:resetReportRound()
    self.reportRound = {}
end

function boatRaceVoApi:getReportRound(boatId)
    if self.reportRound and self.reportRound[boatId] then
        return self.reportRound[boatId]
    else
        return 1
    end
end

function boatRaceVoApi:setReportRound(boatId,round)
    if self.reportRound and self.reportRound[boatId] then
        self.reportRound[boatId] = round
    end
end

-- 获取服务器时间戳 毫秒级
function boatRaceVoApi:getServerTimeMill()
    local num = string.format("%.1f",(self.reportStartTimeMill + G_getCurDeviceMillTime() - self.localCheckTimeMill)/1000)
    return tonumber(num)
end

-- 当前是否可以领奖
function boatRaceVoApi:checkTaskCanReward()
    local bRet = false 
    for k,v in pairs(boatRaceCfg.task) do
        local schedule,getTimes = boatRaceVoApi:getTaskRewardInfo(k)
        if k=="dl2" then
            if getTimes<v.limit then
                bRet = true
                do break end
            end
        else
            if math.floor(schedule/v.para)>getTimes and getTimes<v.limit then
                bRet = true
                do break end
            end
        end
    end
    return bRet
end

-- 获取任务剩余领取数量
function boatRaceVoApi:getTaskLeftRewardNum()
    local leftNum, maxNum = 0,0 
    for k,v in pairs(boatRaceCfg.task) do
        maxNum = maxNum + v.limit
        local schedule,getTimes = boatRaceVoApi:getTaskRewardInfo(k)
        leftNum = leftNum + v.limit - getTimes
    end
    return leftNum, maxNum
end

function boatRaceVoApi:setTroubleId(id)
    self.troubleId = id
end

function boatRaceVoApi:getTroubleId()
    return self.troubleId
end

function boatRaceVoApi:isOpen()
    if base.boatRaceSwitch==1 and playerVoApi:getPlayerLevel()>=boatRaceCfg.main.level then
        return true
    else
        return false
    end
end

function boatRaceVoApi:checkShowBetPrompt()
    if self:getStatus()==1 then
        if boatRaceVoApi:getMyBetBoatId()>0 then
            return false
        else
            return true
        end
    else
        return false
    end
end

function boatRaceVoApi:checkShowRacePrompt()
    if self:getStatus()==3 then
        return true
    else
        return false
    end
end

function boatRaceVoApi:saveShareTime()
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local key = "boatRaceShare@"..zoneId.."@"..uid.."@"..self:getRaceId()
    CCUserDefault:sharedUserDefault():setStringForKey(key,tostring(base.serverTime))
    CCUserDefault:sharedUserDefault():flush()
end

function boatRaceVoApi:checkCanShare()
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local key = "boatRaceShare@"..zoneId.."@"..uid.."@"..self:getRaceId()
    local valueStr = CCUserDefault:sharedUserDefault():getStringForKey(key)
    if valueStr and valueStr~="" and valueStr~=0 then
        local time = tonumber(valueStr)
        if time then
            if (base.serverTime-time)>60 then
                return true
            else
                return false
            end
        else
            return true
        end
    else
        return true
    end
end

-- 分享我的下注信息
function boatRaceVoApi:shareMyBetInfo(layerNum)
    if self:getStatus()>=1 and self:getStatus()<=3 then
        local function sendHandler(channelType)
            local sender=playerVoApi:getUid()
            local senderName=playerVoApi:getPlayerName()
            base.lastSendTime=base.serverTime
            local str1 = nil
            if self:getMyBetBoatId()>0 then
                str1 = getlocal("boatRace_sharePrompt1",{self:getMyBetBoatId()})
            end
            local message=getlocal("boatRace_sharePrompt",{getlocal("boatRace_sharePromptStatus"..self:getStatus()),str1 or ""})
            local params = playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
            params.boatRaceShare = true
            if channelType==1 then
                chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
            else
                local aid=playerVoApi:getPlayerAid()
                if aid then
                    chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
                end
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),28)
            boatRaceVoApi:saveShareTime()
        end
        if allianceVoApi:isHasAlliance()==true then
            sendHandler(3)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4005"),28)
        end
    end
end

-- 获取船只支持人数
function boatRaceVoApi:getBoatBetValue(boatId)
    local value = 0
    if self.boatInfo and self.boatInfo[boatId] and self.boatInfo[boatId][3] then
        value = self.boatInfo[boatId][3]
    end
    return value
end

-- 获取支持率
function boatRaceVoApi:getBoatBetPercent(boatId)
    local value = self:getBoatBetValue(boatId)
    local percent = string.format("%.1f",(value/self.boatBetValueTotal)*100)
    percent = value>0 and percent.."%" or 0
    return percent
end

-- 获取最近一次比赛下注船的加速次数
function boatRaceVoApi:getLastRaceSpeedTimes()
    return self.lastRaceSpeedTimes
end

-- 获取最近一次比赛下注船的减速次数
function boatRaceVoApi:getLastRaceTroubleTimes()
    return self.lastRaceTroubleTimes
end

function boatRaceVoApi:showBetRewardLog(layerNum)
    local function logCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.log then
                self:showBetRewardLogDialog(layerNum,sData.data.log)
            end
        end
    end
    socketHelper:boatRaceBetRewardLog(logCallBack)
end

