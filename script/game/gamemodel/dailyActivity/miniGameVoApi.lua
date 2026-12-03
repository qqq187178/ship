require "luascript/script/config/gameconfig/minigameCfg"

miniGameVoApi=
{   
    -- 公共数据
    initTime = 0, -- 初始化时间
    gameId = 0, -- 游戏id

    todayMaxScore = 0, -- 当前最高成绩
    todayLastScore = 0, -- 上一次成绩
    scorePercent = 0, -- 超过百分之几的人

    todayGameTimes = 0, -- 今日玩游戏的次数
    todayBuyTimes = 0, -- 今日购买游戏次数

    targetTaskList = nil, -- 当前成就任务进度
}

-- 清理数据
function miniGameVoApi:clear()

    self.initTime = 0
    self.gameId = 0
    
    self.todayMaxScore = 0  -- 当前最高成绩
    self.todayLastScore = 0  -- 上一次成绩
    self.scorePercent = 0  -- 超过百分之几的人

    self.todayGameTimes = 0  -- 今日玩游戏的次数
    self.todayBuyTimes = 0  -- 今日购买游戏次数

    self.targetTaskList = {}
end

function miniGameVoApi:initData(data)
    if data then
         
        self.initTime = base.serverTime

        if data.gameId then
            self.gameId = data.gameId
        end

        if data.highestscore then
            self.todayMaxScore = tonumber(data.highestscore)
        end

        if data.buytime then
            self.todayBuyTimes = tonumber(data.buytime)
        end

        if data.playnum then
            self.todayGameTimes = tonumber(data.playnum)
        end

        if data.todayLastScore then
            self.todayLastScore = tonumber(data.todayLastScore)
        end

        if data.scorePercent then
            self.scorePercent = tonumber(data.scorePercent)
        end

        if data.tasklist then
            self.targetTaskList = data.tasklist
        end
    end
end

-- 请求初始化数据
function miniGameVoApi:requestInitData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:miniGameInit(requestCallBack)
end

function miniGameVoApi:getGameParamCfg(gameId)
    return minigameCfg.miniGame[gameId]
end

function miniGameVoApi:showCenterDialog(layerNum)
    if miniGameVoApi:checkOpen()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),28)
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/miniGame/miniGameCenterDialog"
        local td=miniGameCenterDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("miniGame_title"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestInitData(showDialog)
end

function miniGameVoApi:showGameDialog(layerNum,callBack,gameType,gameId,beforeStart)
    if gameType==1 then -- 海底探索 （kep running）
        require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteFleetGoDialog"
        local td = greatRouteFleetGoDialog:new(callBack,gameId)
        local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("fleet_go_title"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    elseif gameType==2 then -- 机电维修 （打地鼠）
        require "luascript/script/game/scene/gamedialog/miniGame/miniGameLightRepairDialog"
        local td = miniGameLightRepairDialog:new(callBack,gameId,beforeStart)
        local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("lightRepair_title"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
end

function miniGameVoApi:showTargetRewardSmallDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/miniGame/miniGameTargetRewardSD"
    local td=miniGameTargetRewardSD:new()
    td:init(layerNum)
end

-- -- 活动是否开启
function miniGameVoApi:checkOpen()
    if base.miniGame==1 then
        local todayGameId = self:getTodayGameId()
        if todayGameId and todayGameId~=0 then
            return true
        end
    end
    return false
end

-- 获取今日最高分
function miniGameVoApi:getTodayMaxScore()
    return self.todayMaxScore
end

-- 获取今日最高分
function miniGameVoApi:getTodayLastScore()
    return self.todayLastScore
end

-- 获取今日最高分
function miniGameVoApi:getScorePercent()
    return self.scorePercent
end

-- 获取当日游戏免费次数
function miniGameVoApi:getGameFreeTimes()
    return minigameCfg.freeTime
end

-- 获取当日最大次数
function miniGameVoApi:getGameTimesMax()
    return self:getGameFreeTimes()+self:getTodayBuyTimes()
end

-- 获取当日已玩游戏次数
function miniGameVoApi:getTodayGameTimes()
    return self.todayGameTimes
end

-- 获取最大购买次数
function miniGameVoApi:getBuyTimesMax()
    return minigameCfg.buyTime
end

-- 获取当日剩余次数
function miniGameVoApi:getLeftGameTimes()
    return (self:getGameTimesMax()-self:getTodayGameTimes())
end

-- 获取当日已购买游戏次数
function miniGameVoApi:getTodayBuyTimes()
    return self.todayBuyTimes
end

-- 获取初始化时间戳
function miniGameVoApi:getInitTime()
    return self.initTime
end

-- 跨天之后重置数据
function miniGameVoApi:crossSkyResetData(callBack)

    self.initTime = base.serverTime+1

    self.todayMaxScore = 0  -- 当前最高成绩
    self.todayLastScore = 0  -- 上一次成绩
    self.scorePercent = 0  -- 超过百分之几的人

    self.todayGameTimes = 0  -- 今日玩游戏的次数
    self.todayBuyTimes = 0  -- 今日购买游戏次数

    if callBack then
        callBack()
    end
end

-- 获取今天的gameId
function miniGameVoApi:getTodayGameId()
    local weekDay = G_getFormatWeekDay(base.serverTime)
    return minigameCfg.circulation[weekDay]
end

-- 通过gameId获取游戏配置
function miniGameVoApi:getMiniGameCfg(gameId)
    return minigameCfg.miniGame[gameId]
end

function miniGameVoApi:getGameType(gameId)
    local gameCfg = self:getGameParamCfg(gameId)
    return gameCfg.type
end

-- 获取当前成就任务list
function miniGameVoApi:getTargetTaskList()
    local taskList = {}
    local gameId = self:getTodayGameId()
    if gameId and gameId~=0 then
        local gameType = self:getGameType(gameId)
        local list = minigameCfg.achieveList[gameType]
        for k,v in pairs(list) do
            for kk,vv in pairs(v) do
                if self.targetTaskList and self.targetTaskList[k] then
                    local hasRewardNum = self.targetTaskList[k][2] or 0
                    if hasRewardNum>=vv.maxNum then -- 此系列任务都已完成并领奖
                        local tmp = G_clone(v[vv.maxNum])
                        tmp.nowNum = self.targetTaskList[k][1] or 0
                        tmp.hasReward = true
                        table.insert(taskList,tmp)
                        do break end
                    else
                        local tmp = G_clone(vv)
                        tmp.nowNum = self.targetTaskList[k][1] or 0
                        tmp.hasReward = false
                        if kk>hasRewardNum then
                            tmp.achieveId = kk
                            table.insert(taskList,tmp)
                            do break end
                        end
                    end
                else
                    local tmp = G_clone(vv)
                    tmp.nowNum = 0
                    tmp.hasReward = false
                    table.insert(taskList,tmp)
                    do break end
                end
            end
        end
    end
    return taskList
end

function miniGameVoApi:getWeekFlag()
    local str = ""
    for k=1,7 do
        if minigameCfg.circulation[k] and minigameCfg.circulation[k]~=0 then
            str = str..G_weekDayStr(k)..", "
        end
    end
    local len = string.len(str)
    str = string.sub(str,1,len-1)
    return str
end

function miniGameVoApi:getTopDescStr(gameId)
    local firstChar = string.sub(gameId,1,1)
    if firstChar=="g" then
        local cfg = greatRouteVoApi:getMiniGameCfg(gameId)
        return getlocal("lightRepair_topDesc",{cfg.require})
    else
        return getlocal("miniGame_lightTopDesc")
    end
end




