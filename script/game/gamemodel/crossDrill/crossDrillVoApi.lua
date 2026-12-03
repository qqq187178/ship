require "luascript/script/config/gameconfig/competitionCfg"
-- require "luascript/script/config/gameconfig/competitionDeCfg"
-- 跨服军演
crossDrillVoApi=
{   
    gradeMap = {"S","A","B","C","D"}, -- 定义段位等级映射
    startTime = 0, -- 活动开始时间
    crossIp = nil, -- 跨服ip地址
    leftTimes = 0, -- 剩余挑战次数
    buyTimes = 0, -- 今日已购买挑战次数
    myScore = 0, -- 我的积分
    myGrade = 0, -- 我的当前段位
    myRank = 0, -- 当前段位中排名
    opponentList = nil, -- 可挑战列表
    shopBuyList = nil, -- 商店购买次数
    serverList = nil, -- 服务器列表
    rankList = {}, -- 排行榜
    troopOrder = {1, 2, 3}, -- 部队的出站顺序，默认123顺序出战
    refreshCdTime = 0, -- 换一批的cd时间
    boxCurScore = 0, -- 当前宝箱的积分
    boxScoreTime = 0, -- 上次领取积分的时间戳
    boxScoreGetTime = 0, -- 玩家领取积分宝箱的时间戳 前端独有
    dataRefreshTime = 0, -- 数据时间戳，用于零点刷新
}

-- 清理数据
function crossDrillVoApi:clear()
    self.gradeMap = {"S","A","B","C","D"} -- 定义段位等级映射
    self.startTime = 0 -- 活动开始时间
    self.crossIp = nil -- 跨服ip地址
    self.leftTimes = 0 -- 剩余挑战次数
    self.buyTimes = 0 -- 今日已购买挑战次数
    self.myScore = 0 -- 我的积分
    self.myGrade = 0 -- 我的当前段位
    self.myRank = 0 -- 当前段位中排名
    self.opponentList = nil -- 可挑战列表
    self.shopBuyList = nil -- 商店购买次数
    self.serverList = nil -- 服务器列表
    self.rankList = {} 
    self.troopOrder = {1, 2, 3}
    self.refreshCdTime = 0
    self.boxCurScore = 0
    self.boxScoreTime = 0
    self.boxScoreGetTime = 0
    self.dataRefreshTime = 0
end

function crossDrillVoApi:initData(retData)
    if retData.reportURL then
        self:setCrossServerIp(retData.reportURL)
    end
    if retData.scoret then
        self.boxScoreTime = retData.scoret
    end
    if retData.exscore then
        self:setBoxCurScore(retData.exscore)
    end
    local data = retData.usercrossmilitary
    if data then
        if data.bid then
            self.bid = data.bid
        end
        if data.atnum then
            self.leftTimes = data.atnum
        end
        if data.rank then
            self:initMyRank(data.rank)
        end
        if data.bnum then
            self.buyTimes = data.bnum
        end
        if data.score then
            self.myScore = data.score
        end
        if data.shop then
            self.shopBuyList = data.shop
        end
        if data.shop then
            self.shopBuyList = data.shop
        end
        if data.chrt then
            self.refreshCdTime = data.chrt
        end
        if data.reft then
            self.dataRefreshTime = data.reft
        end
        if data.t1 or data.t2 or data.t3 then
            self:formatTroopInfo(data, G_FIGHT_TYPE_crossDrill1)
        end
    end
end

-- 请求初始化数据
function crossDrillVoApi:requestInitData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:crossDrillInit(requestCallBack)
end

-- 请求对手的部队信息
function crossDrillVoApi:requestOpponentInfo(callBack,troopId)
    local function formatHandler(data)
        self:formatTroopInfo(data,G_troopType_crossDrill_other1,true)
        if callBack then
            callBack()
        end
    end
    local troopInfo = self:getOpponentTroopInfo(troopId)
    if troopInfo~=nil then
        formatHandler(troopInfo)
    else
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self:addOpponentTroopInfo(troopId,sData.data.info)
                formatHandler(sData.data.info)
            end
        end
        socketHelper:crossDrillGetOtherTroop(requestCallBack,troopId)
    end
end

-- 请求参赛服务器数据
function crossDrillVoApi:requestServerListData(callBack)
    if self:getServerList()==nil then
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self.serverList = sData.data.crosscfg.servers
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper:crossDrillServerList(requestCallBack)
    else
        if callBack then
            callBack()
        end
    end
end

-- 请求排行榜
function crossDrillVoApi:requestRankListData(callBack,rk1,rk2)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.list then
                self:initRankList(rk1,rk2,sData.data.list)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:crossDrillRank(requestCallBack,rk1,rk2)
end

-- 请求挑战列表
function crossDrillVoApi:requestGetUserList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.matchs then
                self.opponentList = sData.data.matchs
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:crossDrillGetUserList(requestCallBack)
end

-- 请求换一批挑战列表
function crossDrillVoApi:requestRefreshUserList(callBack)
    local function refreshHandler()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.matchs then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                    self.opponentList = sData.data.matchs
                end
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper:crossDrillRefreshUser(requestCallBack)
    end
    if (base.serverTime-self.refreshCdTime)<self:getConfig("changeInterval") then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("peakArena_refreshCd",{self:getConfig("changeInterval")-(base.serverTime-self.refreshCdTime)}),28)
    else
        refreshHandler()
    end
end

-- 请求部队信息
function crossDrillVoApi:requestGetTroop(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:crossDrillGetTroop(requestCallBack)
end

-- 挑战玩家
function crossDrillVoApi:requestBattle(callBack,tuid,rank,order,layerNum,troop)
    local oldRank = self:getMyRank()
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local resultData = sData.data
            if resultData.reward then
                FormatItem2(resultData.reward, true, true)
            end
            resultData.allTroop = troop
            if resultData.bresult.rank then
                self:initMyRank(resultData.bresult.rank)
            end
            self:showBattleResultSmallDialog(layerNum,nil,nil,resultData,nil,oldRank)
            
            G_dadian2("crossDrill_battleTimes", 1)
            local function refreshDrillDialog(noRank)
                eventDispatcher:dispatchEvent("crossDrill.main.refresh",{noRank=noRank})
            end
            if resultData.bresult.win == 1 and self:getMyRank() <= self:getOnePageNum() then
                self:getNewRankData(refreshDrillDialog)
            else
                refreshDrillDialog(true)
            end
            if callBack then
                callBack()
            end
        elseif sData.ret == - 31020 then -- 对手数据发生变化，需要重新刷新数据
            if callBack then
                callBack()
            end
            self:showSelectUserDialog(layerNum-2)
        end
    end
    socketHelper:crossDrillBattle(requestCallBack,tuid,rank,order)
end

-- 领取代币
function crossDrillVoApi:requestGetCoin(callBack)
    if crossDrillVoApi:getBoxStatus() ~= 2 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("crossDrill_getScorePrompt1"),28)
        do return end
    end
    local function getHandler()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self.boxScoreGetTime = base.serverTime + 20
                local reward = { self:getCoinFormatItem(sData.data.getscore) }
                G_showRewardTip(reward,true)
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper:crossDrillGetCoin(requestCallBack)
    end
    if self.boxScoreGetTime>base.serverTime then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("peakArena_refreshCd",{self.boxScoreGetTime-base.serverTime}),28)
    else
        getHandler()
    end
end

-- 保存舰队
function crossDrillVoApi:requestSaveTroop(callBack,tIdx,fleetInfo,hero,equipId,planePos,equipSkillStr,aiTb,heroList)
    if self:checkCanSetTroops() == false then
        do return end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            eventDispatcher:dispatchEvent("crossDrill.troopTab.refresh")
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),28)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:crossDrillSetTroop(requestCallBack,tIdx,fleetInfo,hero,equipId,planePos,equipSkillStr,aiTb,heroList)
end

-- 获取战报列表
function crossDrillVoApi:requestRecordListData(callBack)
    local httpUrl="http://"..self:getCrossServerIp().."/tank-server/public/index.php/api/crossmilitary/battlereport/list"
    local reqTb = {bid=self.bid,uid=playerVoApi:getUid()}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
        print("retStr===",retStr)
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            if callBack then
                callBack(retData.data.list)
            end
        end
    end
end

-- 获取战报双方部队
function crossDrillVoApi:requestRecordTroopData(callBack,rid)
    local httpUrl="http://"..self:getCrossServerIp().."/tank-server/public/index.php/api/crossmilitary/battlereport/detail"
    local reqTb = {id=rid}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
        print("retStr===",retStr)
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            if callBack then
                callBack(retData.data.detail)
            end
        end
    end
end

-- 获取战报某一轮次的战斗动画
function crossDrillVoApi:requestRecordBattleReplay(callBack,rid,round)
    local httpUrl="http://"..self:getCrossServerIp().."/tank-server/public/index.php/api/crossmilitary/battlereport/replay"
    local reqTb = {id=rid,round=round}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
        print("retStr===",retStr)
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            if callBack then
                callBack(retData.data.report)
            end
        end
    end
end

function crossDrillVoApi:showHelloDialog(layerNum)
    if playerVoApi:getPlayerLevel()<self:getConfig("unlocklevel") then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{self:getConfig("unlocklevel")}),28)
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillHelloDialog"
        local td=crossDrillHelloDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("crossDrill_name"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- -- 段位排名变化，显示动画
-- function crossDrillVoApi:showGradeChangeHandler(layerNum,oldGrade,oldRank,cType)
--     if cType==1 and (oldGrade<self:getMyGrade() or (oldGrade==self:getMyGrade() and oldRank<self:getMyRank())) then
--         self:showGradeChangeSmallDialog(layerNum,nil,function()end,oldGrade,oldRank,self:getMyGrade(),self:getMyRank())
--     elseif cType==2 and (oldGrade>self:getMyGrade() or (oldGrade==self:getMyGrade() and oldRank>self:getMyRank())) then
--         self:showGradeChangeSmallDialog(layerNum,nil,function()end,oldGrade,oldRank,self:getMyGrade(),self:getMyRank())
--     end
-- end

function crossDrillVoApi:showMainDialog(layerNum)
    if playerVoApi:getPlayerLevel()<self:getConfig("unlocklevel") then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{self:getConfig("unlocklevel")}),28)
        do return end
    end
    if self:checkCanOperate() == false then
        do return end
    end
    local function callBack(oldGrade,oldRank)
        require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillDialog"
        local td=crossDrillDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("peakArena_arenaBtn"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end

    local function getRankCallBack()
        self:getNewRankData(callBack)
    end
    self:requestInitData(getRankCallBack)
end

-- 跨服军演 设置部队
function crossDrillVoApi:showSetTroopDialog(layerNum,targetInfo,parent)
    if self:checkCanSetTroops() == false then
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillSetTroopDialog"
        local td=crossDrillSetTroopDialog:new(targetInfo,parent)
        local tabStr = {getlocal("world_war_sub_title22"),getlocal("world_war_sub_title23"),getlocal("world_war_sub_title24")}
        if targetInfo ~= nil then
            table.insert(tabStr,getlocal("world_war_sub_title21"))
        end
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("fleetCard"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    if targetInfo then
        self:requestOpponentInfo(showDialog,targetInfo[1])
    else
        self:requestGetTroop(showDialog)
    end
end

-- 跨服军演 介绍（规则和参赛服务器）
function crossDrillVoApi:showIntroduceDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillIntroduceDialog"
        local td=crossDrillIntroduceDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("peakArena_introduce"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 对手部队详情
function crossDrillVoApi:showTroopDetailSmallDialog(layerNum,parent,callBack,userInfo,infoType)
    if self:checkCanOperate() == false then
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillOtherTroopInfoSD"
        local td=crossDrillOtherTroopInfoSD:new()
        td:init(layerNum,parent,callBack,userInfo,infoType)
    end
    local tmp = self:formatOtherInfoData(userInfo,infoType)
    self:requestOpponentInfo(showDialog,tmp.troopId)
end

-- -- 段位或排名变化
-- function crossDrillVoApi:showGradeChangeSmallDialog(layerNum,parent,callBack,oldGrade,oldRank,newGrade,newRank)
--     require "luascript/script/game/scene/gamedialog/peakArena/peakArenaGradeChangeSD"
--     local td=peakArenaGradeChangeSD:new()
--     td:init(layerNum,parent,callBack,oldGrade,oldRank,newGrade,newRank)
-- end

-- 跨服军演 竞技记录
function crossDrillVoApi:showRecordDialog(layerNum)
    if self:checkCanOperate() == false then
        do return end
    end
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillRecordListDialog"
        local td=crossDrillRecordListDialog:new(list)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("peakArena_record"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    local function ipCallBack()
        self:requestRecordListData(showDialog)
    end
    if self:getCrossServerIp()==nil then
        self:requestInitData(ipCallBack)
    else
        ipCallBack()
    end
end

-- 跨服军演 商店
function crossDrillVoApi:showShopDialog(layerNum)
    if self:checkOpen() == false then
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillShopDialog"
        local td = crossDrillShopDialog:new()
        local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("market"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            showDialog()
        end
    end
    socketHelper:crossDrillShopInit(requestCallBack)
end

function crossDrillVoApi:showSelectUserDialog(layerNum)
    if self:checkStatus(1) == false then
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillSelectUserDialog"
        local td=crossDrillSelectUserDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("sham_fightTitle"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestGetUserList(showDialog)
end

-- 段位奖励
function crossDrillVoApi:showGradeRewardSmallDialog(layerNum,parent,callBack)
    if self:checkOpen() == false then
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillGradeRewardSD"
        local td=crossDrillGradeRewardSD:new()
        td:init(layerNum,parent,callBack)
    end
    if self:checkStatus(0,true) then
        showDialog()
    else
        self:requestInitData(showDialog)
    end
end

-- 战斗结果面板
function crossDrillVoApi:showBattleResultSmallDialog(layerNum,parent,callBack,data,isRecord,oldRank)
    require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillBattleResultSD"
    local td=crossDrillBattleResultSD:new()
    td:init(layerNum,parent,callBack,data,isRecord,oldRank)
end

function crossDrillVoApi:showShopBuySmallDialog(layerNum,item,callBack,cellData)
    local function selectCallBack(selectNum)
        if selectNum > 0 then
            local function buyCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    local rewardTb = G_clone(FormatItem(cellData.r))
                    for k,v in pairs(rewardTb) do
                        v.num = v.num*selectNum
                        G_addPlayerAward(v.type,v.key,v.id,v.num)
                    end
                    G_showRewardTip(rewardTb, true)
                    if callBack then
                        callBack()
                    end
                    G_dadian2("crossDrill_shop_"..item.key,selectNum)
                end
            end
            socketHelper:crossDrillShopBuy(buyCallBack,cellData.iid,selectNum,selectNum*cellData.cost)
        end
    end
    local costItem = {num = cellData.cost,pic = self:getCoinPic()}
    local btnStr = getlocal("code_gift")
    local btnPic = "newUI_btn2.png"
    local selectNumMax = math.floor(self:getMyScore() / cellData.cost)
    selectNumMax = math.min(selectNumMax,cellData.limit-self:getShopBuyTimes(cellData.iid))
    local selectNumMin = selectNumMax > 0 and 1 or selectNumMax
    require "luascript/script/game/scene/gamedialog/crossDrill/crossDrillShopBuySD"
    local td = crossDrillShopBuySD:new(item,selectCallBack,selectNumMax,costItem,selectNumMin,btnStr,btnPic)
    local params = {layerNum = layerNum, titleStr = getlocal("code_gift"), width = 560, height = 380}
    td:init(params)
end

function crossDrillVoApi:getConfig(key)
    local cfg = competitionCfg
    -- if G_isGermony() == true then
    --     cfg = competitionDeCfg
    -- end
    if key then
        return cfg[key]
    else
        return cfg
    end
end

function crossDrillVoApi:getOpenLevel()
    return self:getConfig("unlocklevel")
end

function crossDrillVoApi:setStartTime(time)
    self.startTime = time or 0
end

function crossDrillVoApi:getStartTime()
    return self.startTime
end

function crossDrillVoApi:getOpenTime()
    return self:getStartTime(),self:getStartTime() + (self:getConfig("prepareDay") + self:getConfig("battleDay") + self:getConfig("giftDay"))*86400
end

function crossDrillVoApi:getBattleDayEndTime()
    return self:getStartTime() + (self:getConfig("prepareDay") + self:getConfig("battleDay"))*86400
end

function crossDrillVoApi:isOpen()
    if G_checkSwitchOpen("crossDrillSwitch") == false then
        return false
    end
    local st,et = self:getOpenTime()
    if st and et and base.serverTime>=st and base.serverTime<=et then
        return true
    else
        return false
    end
end

-- 获取竞争对手列表
function crossDrillVoApi:getOpponentList()
    return self.opponentList
end

-- -- 获取晋级对手列表
-- function crossDrillVoApi:getUpgradeOpponentList()
--     return self.upgradeOppoList
-- end

function crossDrillVoApi:getGrade(rank)
    local grade = #self.gradeMap -- 默认最低段位
    if rank and rank > 0 then
        local cfg = self:getConfig("section")
        for k, v in pairs(cfg) do
            if rank <= v[2] and rank >= v[1] then
                grade = k
                do break end
            end
        end
    end
    return grade
end

function crossDrillVoApi:initMyGrade()
    self.myGrade = self:getGrade(self:getMyRank())
end

-- 获取我的段位
function crossDrillVoApi:getMyGrade()
    return self.myGrade
end

function crossDrillVoApi:initMyRank(rank)
    self.myRank = rank
    self:initMyGrade()
end

-- 获取我的段位排名
function crossDrillVoApi:getMyRank()
    return self.myRank
end

function crossDrillVoApi:getMyRankStr()
    local rank = self:getMyRank()
    if rank <= 0 or rank > 9999 then
        return getlocal("crossDrill_peopleMax")
    else
        return rank
    end
end

-- 获取我的参战场次
function crossDrillVoApi:getMyBattleTimes()
    return self.battleTimes
end

-- 获取我的获胜场次
function crossDrillVoApi:getMyWinTimes()
    return self.winTimes
end

-- 获取当前赛期状态
function crossDrillVoApi:getStatusAndLeftTime()
    local st = self:getStartTime()
    local cfg = self:getConfig()
    local time1 = st + cfg.prepareDay*86400 -- 预热期
    local time2 = time1 + cfg.battleDay*86400 -- 战斗期
    local time3 = time2 + cfg.giftDay*86400 -- 领奖期
    local status = 100
    local leftTime = 0
    if base.serverTime>st then
        if base.serverTime<time1  then
            status = 0
            leftTime = time1 - base.serverTime
        elseif base.serverTime<time2 then
            status = 1
            leftTime = time2 - base.serverTime
        elseif base.serverTime<time3 then
            status = 2
            leftTime = time3 - base.serverTime
        end
    else
        leftTime = st - base.serverTime
    end
    return status,leftTime,getlocal("crossDrill_status_"..status)
end

-- noLvFont:不要“级”字
function crossDrillVoApi:getGradeStr(grade,noLvFont)
    local str = self.gradeMap[grade]
    if noLvFont==true then
        return str
    else
        return getlocal("ac_ryml_lb2",{str})
    end
end

-- 获取段位排名的文字
function crossDrillVoApi:getGradeAndRank(grade,rank)
    local rankStr = rank
    if grade==0 or rankStr==0 then
        return getlocal("dimensionalWar_out_of_rank")
    end
    return getlocal("peakArena_gradeRank",{self:getGradeStr(grade),rank})
end

-- 设置剩余的挑战次数
function crossDrillVoApi:setLeftTimes(times)
    self.leftTimes = times or 0
end

-- 获取剩余的挑战次数
function crossDrillVoApi:getLeftTimes()
    local st = self:getStartTime()
    local otherAddNum = warTechVoApi:getAddNumByDes(20, st)
    return self.leftTimes,self:getConfig("freeChance")+otherAddNum
end

-- 比较段位 自己和竞争对手的
-- true: 比自己段位排名高
function crossDrillVoApi:checkOpponentGradeWithMe(grade,rank)
    if self:getMyGrade()==0 or self:getMyRank()==0 then
        do return true end
    end
    if tonumber(grade)>self:getMyGrade() then
        return false
    elseif tonumber(grade)<self:getMyGrade() then
        return true
    else
        if tonumber(rank)>self:getMyRank() then
            return false
        else
            return true
        end
    end
    return true
end

function crossDrillVoApi:addOpponentTroopInfo(troopId,info)
    if self.opponentList and self.opponentList[troopId] then
            self.opponentList[troopId].detail = info
        end
end

function crossDrillVoApi:getOpponentTroopInfo(troopId)
    if self.opponentList and self.opponentList[troopId] then
        return self.opponentList[troopId].detail
    end
end

function crossDrillVoApi:getServerList()
    return self.serverList
end

-- 帮助文字
function crossDrillVoApi:getHelpContentList(showType)
    local list = {}
    local colorList = {}
    local temNum = 20
    local headStr = "crossDrill_help"
    -- if showType==2 then
    --     headStr = "oceanExpedition_battle"
    -- end
    for titleIndex=1,temNum do
        local title=getlocal(headStr.."_title_"..titleIndex)
        if string.find(title,headStr)==nil then
            local tb = {}
            tb.title=title
            for subtitleIndex=1,temNum do
                local function addContent()
                    local subtitle = getlocal(headStr.."_subtitle_"..titleIndex.."_"..subtitleIndex)
                    if string.find(subtitle,headStr)==nil then
                        tb["subtitle"..subtitleIndex]=subtitle
                        for contentIndex=1,temNum do
                            local param = {}
                            if titleIndex==2 and subtitleIndex==2 and contentIndex==2 then
                                local leftTime, freeNum = self:getLeftTimes()
                                param = {freeNum}
                            elseif titleIndex==2 and subtitleIndex==1 and contentIndex==1 then
                                param = {self:getConfig("prepareDay")}
                            elseif titleIndex==2 and subtitleIndex==2 and contentIndex==1 then
                                param = {self:getConfig("battleDay")}
                            elseif titleIndex==2 and subtitleIndex==3 and contentIndex==1 then
                                param = {self:getConfig("giftDay")}
                            end
                            local content = getlocal(headStr.."_content_"..titleIndex.."_"..subtitleIndex.."_"..contentIndex,param)
                            if string.find(content,headStr)==nil then
                                tb["content"..subtitleIndex.."_"..contentIndex]=content
                            end
                        end
                    end
                end
                addContent()
            end
            table.insert(list,tb)
        end
    end
    return list,colorList
end

-- 获取任务进度
function crossDrillVoApi:getTaskSchedule(idx)
    local num = 0
    if self.taskList and self.taskList[idx] then
        num = self.taskList[idx][1] or 0
    end
    return num
end

-- 获取任务领奖次数
function crossDrillVoApi:getTaskRewardTimes(idx)
    local num = 0
    if self.taskList and self.taskList[idx] then
        num = self.taskList[idx][2] or 0
    end
    return num
end

function crossDrillVoApi:buyChallengeTimes(layerNum,callBack)
    local costGems = self:getConfig("buyPrice")[self.buyTimes+1] or self:getConfig("buyPrice")[#self:getConfig("buyPrice")]
    if costGems>playerVoApi:getGems() then
        GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),layerNum+1,costGems)
        do return end
    else
        local function confirm()
            local function buyCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_goumai_success"),28)
                    playerVoApi:setGems(playerVoApi:getGems()-costGems)
                    if callBack then
                        callBack()
                    end
                    G_dadian2("crossDrill_buyBattleTimes", 1)
                end
            end
            socketHelper:crossDrillBuyTimes(buyCallBack,costGems)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("peakArena_buyTimes",{costGems,peakArenaCfg.main.buyNum}),nil,layerNum)
    end
end

function crossDrillVoApi:getGradePicBg(grade)
    return "public/crossDrill/gradeBanner/crossDrill_banner"..grade..".jpg"
end

function crossDrillVoApi:getGradePic(grade)
    return "crossDrill_grade"..grade..".png"
end

function crossDrillVoApi:getGradeIconPic(grade)
    return "crossDrill_gradeIcon"..grade..".png"
end

function crossDrillVoApi:checkMyGradeMax()
    if self:getMyGrade()==1 then
        return true
    else
        return false
    end
end

-- 获取竞技记录
function crossDrillVoApi:getReportData()
    return self.recordList
end

-- 获取段位排名变化文字
function crossDrillVoApi:getGradeChangeStr(grade,rank)
    local str = nil
    local flag = 2
    if grade~=0 then
        local str1 = nil
        if grade>0 then
            str1 = getlocal("peakArena_up")
            flag = 1
        else
            str1 = getlocal("peakArena_down")
        end
        str = getlocal("peakArena_gradeChange1",{str1,self:getGradeStr(math.abs(grade))})
    elseif rank~=0 then
        local str1 = nil
        if rank>0 then
            str1 = getlocal("peakArena_up")
            flag = 1
        else
            str1 = getlocal("peakArena_down")
        end
        str = getlocal("peakArena_gradeChange2",{str1,math.abs(rank)})
    else
        str = getlocal("peakArena_gradeChange3")
        flag = 0
    end
    return str,flag
end

function crossDrillVoApi:getMyScore()
    return self.myScore
end

function crossDrillVoApi:getShopBuyTimes(propKey)
    local times = 0
    if self.shopBuyList and self.shopBuyList[propKey] then
        times = self.shopBuyList[propKey]
    end
    return times
end

function crossDrillVoApi:getBuffAttUp(buffKey)
    local cfg = self:getBuffCfg(buffKey)
    local attUp = G_clone(cfg.att)
    local buffLv = self:getBuffLevel(buffKey)
    if buffLv<=0 then
        for k,v in pairs(attUp) do
            attUp[k] = 0
        end
    else
        for k,v in pairs(attUp) do
            attUp[k] = v*buffLv
        end
    end
    return attUp
end

-- 获取http服务器地址
function crossDrillVoApi:getCrossServerIp()
    return self.crossIp
end

-- 设置http服务器地址
function crossDrillVoApi:setCrossServerIp(ip)
    self.crossIp = ip
end

function crossDrillVoApi:getMyDonate()
    return self.myDonate
end

function crossDrillVoApi:getMyVMedal()
    return self.myVMedal
end

function crossDrillVoApi:getMyServerPopularyRank()
    return self.myServerPopularyRank
end

function crossDrillVoApi:getMyServerPopulary()
    return self.myServerPopulary
end

-- 解析昵称，是否有机器人
function crossDrillVoApi:getChallengerName(name,uid,sid)
    local bRet = name
    if uid then
        if uid < 10000 then -- 机器人
            local nameId = uid * 123 + 123
            nameId = nameId % 1000
            local bai = math.floor(nameId/100) + 1
            local shi = math.floor((nameId%100)/10) + 1
            local ge = nameId%10 + 1
            bRet = getlocal("alienWeapon_npc_name_1_"..bai)..getlocal("alienWeapon_npc_name_2_"..shi)..getlocal("alienWeapon_npc_name_3_"..ge)
        end
    end
    if sid then
        bRet = getlocal("crossDrill_nameFormat",{sid,bRet})
    end
    return bRet
end

-- 检查是否为某个状态 status = 0，1，2，100
function crossDrillVoApi:checkStatus(status,noTips)
    if self:getStatusAndLeftTime()~=status then
        local str = getlocal("peakArena_statusPrompt1",{getlocal("crossDrill_status_"..status)})
        if noTips~=true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
        end
        return false
    end
    do return true  end
end

-- 判断是否可以挑战
function crossDrillVoApi:checkCanBattle()
        
    -- 检查是否为挑战期
    if self:checkStatus(1) == false then
        return false
    end

    for tIdx=1,3,1 do
        -- 检车是否设置防守部队
        local defenseTroop = tankVoApi:getTanksTbByType(G_FIGHT_TYPE_crossDrill1-1+tIdx)
        local nullNum = 0
        for k,v in pairs(defenseTroop) do
            if SizeOfTable(v)==0 then
                nullNum = nullNum + 1
            end
        end
        if nullNum==6 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("crossDrill_nullTroopPrompt",{getlocal("world_war_sub_title2"..(tIdx+1))}),28)
            return false
        end
    end

    -- 检查剩余挑战次数
    if crossDrillVoApi:getLeftTimes()<=0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("peakArena_battlePrompt2"),28)
        return false
    end

    do return true end
end

function crossDrillVoApi:getShopPropList()
    local retTb = {}
    local shopList = self:getConfig("scoreShop")

    for k, v in pairs(shopList) do
        table.insert(retTb, v)
    end

    local function sortFunc(a,b)
        if a and b and a.index and b.index then
            return a.index<b.index
        end
    end
    table.sort(retTb,sortFunc)

    return retTb
end

function crossDrillVoApi:getCanUseFleetNum(id)
    local tmp1,tmp2 = tacticalVoApi:getCanSelectShips()
    local hasFleetNum = 0
    if tmp2 and tmp2[id] then
        hasFleetNum = tmp2[id][1]
    end
    return hasFleetNum
end


------------------------ 新增 ---------------------------

function crossDrillVoApi:getCoinPic()
    return "crossDrill_coin.png"
end

function crossDrillVoApi:getCoinSp()
    local sp = CCSprite:createWithSpriteFrameName(self:getCoinPic())
    return sp
end

function crossDrillVoApi:getCoinOutput(targetRank, addRate)
    local bRet = 0
    local rank = targetRank or self:getMyRank()
    local grade = self:getGrade(rank)
    local outCfg = self:getConfig("scoreGet")[grade]
    if outCfg then
        bRet = outCfg[1] - math.floor((rank - outCfg[2]) / outCfg[3]) * outCfg[4]
    end

    local st = self:getStartTime()
    local coinAddRate = warTechVoApi:getAddNumByDes(21, st)
    if addRate then
        coinAddRate = addRate
    end
    if bRet < 0 then
        bRet = 0
    else
        bRet = math.ceil(bRet*(1+coinAddRate))
    end
    return bRet
end

function crossDrillVoApi:getCoinOutputStr(targetRank, addRate)
    local rank = targetRank or self:getMyRank()
    local output = crossDrillVoApi:getCoinOutput(rank, addRate)
    return output..getlocal("schedule_hours")
end

function crossDrillVoApi:getNewRankData(callBack,pageIdx)
    -- local si, ei = self:getPageStartAndEndIdx(pageIdx)
    self:requestRankListData(callBack,1,self:getOnePageNum())
end

function crossDrillVoApi:getOnePageNum()
    return 20
end

function crossDrillVoApi:initRankList(idx1,idx2,list)
    -- if #self.rankList > idx1 then
    --     do return end
    -- end
    -- for k, v in pairs(list) do
    --     table.insert(self.rankList, v)
    -- end
    self.rankList = list
end

function crossDrillVoApi:getPageStartAndEndIdx(pageIdx)
    pageIdx = pageIdx or 0
    return pageIdx * self:getOnePageNum() + 1, (pageIdx + 1) * self:getOnePageNum()
end

-- 获取排行榜
function crossDrillVoApi:getRankList(idx)
    local bRet = {}
    local si, ei = self:getPageStartAndEndIdx(idx)
    for k = si, ei, 1 do
        table.insert(bRet, self.rankList[k])
    end
    return bRet
end

-- 检测是否有该页数据
function crossDrillVoApi:checkRankListHasData(idx)
    local si, ei = self:getPageStartAndEndIdx(idx)
    if self.rankList and self.rankList[si] and self.rankList[ei] then
        return true
    else
        return false
    end
end

function crossDrillVoApi:getRankPageData(pageIdx, callBack)
    -- if self:checkRankListHasData(pageIdx) == true then
    --     callBack()
    -- else 
        self:getNewRankData(callBack,pageIdx)
    -- end
end

function crossDrillVoApi:getScoreMax()
    return self:getConfig("maxScore")
end

function crossDrillVoApi:setBoxCurScore(score)
    self.boxCurScore = score
end

function crossDrillVoApi:getBoxCurScore()
    local output = self:getCoinOutput()
    local targetTime = base.serverTime
    if self.boxScoreTime >= self:getBattleDayEndTime() then -- 如果最近一次领取时间大于竞赛期结束时间，则累积积分为0。（只有竞赛期间才会产生积分）
        targetTime = self.boxScoreTime
    elseif targetTime >= self:getBattleDayEndTime() then -- 如果当前时间大于竞赛期结束时间，则目标时间改为竞赛期结束时间，来计算可领取积分
        targetTime = self:getBattleDayEndTime()
    end
    local curNum = self.boxCurScore + math.floor((targetTime - self.boxScoreTime) * output / 3600)
    if curNum > self:getScoreMax() then
        curNum = self:getScoreMax()
    end
    return curNum
end

function crossDrillVoApi:getBoxStatus()
    if self:getBoxCurScore() > 0 then
        return 2
    else
        return 1
    end
end

function crossDrillVoApi:getTroopInfo(troopType)
    local bRet = {}
    bRet.troops = tankVoApi:getTanksTbByType(troopType)
    bRet.hero = heroVoApi:getHeroTroopsByType(troopType)
    bRet.equip = superEquipVoApi:getBattleEquip(troopType)
    bRet.plane = planeVoApi:getBattleEquip(troopType)
    bRet.equipSkill = redEquipVoApi:getBattleEquipSkill(troopType)
    bRet.aitroops = AITroopsFleetVoApi:getAITroopsByType(troopType)
    bRet.airship = warAirShipTroopsVoApi:getAirShipId(troopType)
    bRet.heroList = heroVoApi:getHeroListForDisplay(troopType)
    return bRet
end

function crossDrillVoApi:clearTroopInfo(troopType)
    tankVoApi:clearOtherTroops(troopType)
    heroVoApi:clearOtherHeroTroops(troopType)
    superEquipVoApi:clearOtherEquipTroops(troopType)
    redEquipVoApi:clearBattleEquipSkill(troopType)
    planeVoApi:clearOtherPlaneTroops(troopType)
    AITroopsFleetVoApi:clearAITroops()
    warAirShipTroopsVoApi:setAirShipId(troopType, nil)
end

function crossDrillVoApi:formatTroopInfo(data, troopType, isOtherFlag)
    local troopTb = { airship={}, mecha={} }
    for tIdx = 1, 3, 1 do
        crossDrillVoApi:clearTroopInfo(troopType+tIdx-1)
        local tmpTroop = data["t"..tIdx]
        -- print("formatTroopInfo",tIdx,troopType+tIdx-1)
        -- G_dayin(tmpTroop)
        if tmpTroop then 
            if tmpTroop.fleetInfo then
                for k, v in pairs(tmpTroop.fleetInfo) do
                    if v and v[1] and v[2] then
                        local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                        local num=tonumber(v[2])
                        tankVoApi:setTanksByType(troopType+tIdx-1,k,tid,num)
                    else
                        tankVoApi:deleteTanksTbByType(troopType+tIdx-1,k)
                    end
                end
            end
            if tmpTroop.hero then
                for k, v in pairs(tmpTroop.hero) do
                    heroVoApi:setTroopsByPos(k,v,troopType+tIdx-1)
                end
            end
            if tmpTroop.heroList then
                heroVoApi:setHeroListForDisplay(troopType+tIdx-1,tmpTroop.heroList)
            end
            if tmpTroop.equip then
                superEquipVoApi:setBattleEquip(troopType+tIdx-1,tmpTroop.equip)
            end
            if tmpTroop.plane then
                planeVoApi:setBattleEquip(troopType+tIdx-1,tmpTroop.plane)
            end
            if tmpTroop.sequipSkill then
                redEquipVoApi:setBattleEquipSkill(troopType+tIdx-1,tmpTroop.sequipSkill)
            end
            if tmpTroop.aitroops then
                AITroopsFleetVoApi:setAITroopsByType(troopType+tIdx-1, tmpTroop.aitroops)
            end
            if tmpTroop.airship then
                troopTb.airship[tIdx] = tmpTroop.airship
            end
            if tmpTroop.mecha then
                troopTb.mecha[tIdx] = tmpTroop.mecha
            else
                mechaTroopsVoApi:setMechaId(troopType+tIdx-1, nil)
            end
        end
    end
    GF_setTroops(troopType-1, troopTb, true)
end

function crossDrillVoApi:getGradeRewardCfg(grade)
    return FormatItem(self:getConfig("overReward")[grade],nil,true)
end

function crossDrillVoApi:getTroopFleetInfo(troopId,tIdx)
    local troopType = G_FIGHT_TYPE_crossDrill1-1+tIdx
    if troopId then
        troopType = G_troopType_crossDrill_other1-1+tIdx
    end
    local fleetInfo = tankVoApi:getTanksTbByType(troopType)
    return fleetInfo
end

function crossDrillVoApi:formatOtherInfoData(cellData,dataType)
    local bRet = nil
    if dataType == 1 then
        local userServerId = cellData[1]
        local userId = cellData[2]
        local userRank = cellData[3]
        local userPower = cellData[4]
        local userHeadPic = cellData[5]
        local headBorder = cellData[6]
        local headAdd = cellData[7]
        local userNickName = cellData[8]
        local troopId = cellData[9]
        local coinAddRate = cellData[10] or 0
        bRet = {userServerId=userServerId, userId=userId, userRank=userRank, userPower=userPower, userHeadPic=userHeadPic, headBorder=headBorder, headAdd=headAdd, userNickName=userNickName, troopId=troopId, coinAddRate=coinAddRate}
    else
        local troopId = cellData[1]
        local userServerId = cellData[2]
        local userId = cellData[3]
        local userRank = cellData[4]
        local userPower = cellData[5]
        local userHeadPic = cellData[8]
        local headBorder = cellData[9]
        local headAdd = cellData[10]
        local userNickName = cellData[11]
        local coinAddRate = cellData[12] or 0
        bRet = {userServerId=userServerId, userId=userId, userRank=userRank, userPower=userPower, userHeadPic=userHeadPic, headBorder=headBorder, headAdd=headAdd, userNickName=userNickName, troopId=troopId, coinAddRate=coinAddRate}
    end
    return bRet
end

function crossDrillVoApi:showReportBattle(rid,round,layerNum,callBack)
    local function requestCallBack(report)
        local isAttacker=false
        if report.type==1 then
            isAttacker=true
        end
        local battleData={data={report=report},isAttacker=isAttacker,isReport=true}
        battleData.battleType=G_FIGHT_TYPE_crossDrill1
        battleScene:initData(battleData)
    end
    self:requestRecordBattleReplay(requestCallBack,rid,round)
end

function crossDrillVoApi:formatRobotName(name)
    local str = string.sub(name,1,8)
    if str=="cdRobot_" then
        local uid = tonumber(string.sub(name,9))
        return self:getChallengerName(name,uid)
    else
        return name
    end
end

function crossDrillVoApi:getCoinFormatItem(num)
    local bRet = { pic = crossDrillVoApi:getCoinPic(), name = "", num = num, type = "p"}
    return bRet
end

-- 是否为挑战期或者领奖期
function crossDrillVoApi:checkCanOperate()
    if self:checkStatus(1,true) == false and self:checkStatus(2,true) == false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("crossDrill_statusPrompt"),28)
        return false
    else
        return true
    end
end

-- 是否为预热期或者挑战期
function crossDrillVoApi:checkCanSetTroops()
    if self:checkStatus(0,true) == false and self:checkStatus(1,true) == false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("crossDrill_statusPrompt2"),28)
        return false
    else
        return true
    end
end

-- 是否开启
function crossDrillVoApi:checkOpen()
    if self:checkStatus(100,true) == true then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("crossDrill_statusPrompt1"),28)
        return false
    else
        return true
    end
end
