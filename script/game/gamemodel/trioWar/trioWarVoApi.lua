require "luascript/script/config/gameconfig/trioWarCfg"

-- 贸易战（跨服战斗） api
trioWarVoApi=
{   
    initTime = nil, -- 是否初始化
    startTime = nil, -- 开始时间
    endTime = nil, -- 结束时间
    bid = nil, -- 战场id
    curTurn = nil, -- 当前轮次
    teamId = nil, -- 当前队伍id
    teamList = nil, -- 队伍列表
    teamDataTb = nil, -- 存储队伍数据哈希表 key是teamId(string类型)
    refreshTimesData = nil, -- 刷新挑战列表次数的数据
    rankData = nil, -- 排行榜数据
    recordList = nil, -- 战报列表
    recordDetailTb = nil, -- 战报report临时存储，防止重复请求
    rewardData = nil, -- 奖励数据
    historyScore = nil, -- 历史最高积分（每个赛季重置）

    sendChatTime = nil, -- 上次发送聊天的时间
    loadingLayer = nil, -- 挑战中动画的layer

}

-- 清理数据
function trioWarVoApi:clear()
    self.initTime = nil
    self.startTime = nil
    self.endTime = nil
    self.bid = nil
    self.curTurn = nil
    self.teamId = nil
    self.teamList = nil
    self.teamDataTb = nil
    self.refreshTimesData = nil
    self.rankData = nil
    self.recordList = nil
    self.recordDetailTb = nil
    self.rewardData = nil
    self.historyScore = nil

    self.sendChatTime = nil
    self.loadingLayer = nil

end

-- 本服数据同步
function trioWarVoApi:initData(data)

    if data then

        self.initTime = base.serverTime

        if data.usertriowar then

            if data.usertriowar.rcount then
                self.refreshTimesData = data.usertriowar.rcount
            end

            if data.usertriowar.shoplist then
                self.shopData = data.usertriowar.shoplist
            end
            
            if data.usertriowar.dtpool then
                self:initTroopData(data.usertriowar.dtpool)
            end

            if data.usertriowar.mscore then
                self.historyScore = tonumber(data.usertriowar.mscore)
            end
        end

        if data.triowarcfg then

            self:setStartAndEndTime(data.triowarcfg.st, data.triowarcfg.et)

            if data.triowarcfg.bid then
                self.bid = tonumber(data.triowarcfg.bid)
            end

            if data.triowarcfg.stage then
                self.curTurn = tonumber(data.triowarcfg.stage)
            end
        end
    end
end

-- 跨服直连的数据同步
function trioWarVoApi:initData2(data)

    if data then

        if data.triowarserver then

            if data.triowarserver.bid then
                self.bid = tonumber(data.triowarserver.bid)
            end
            
            if data.triowarserver.stage then
                self.curTurn = tonumber(data.triowarserver.stage)
            end

            if data.triowarserver.teamid then
                self.teamId = tonumber(data.triowarserver.teamid)
            end

            if data.triowarserver.dtroops then
                self:initTroopData(data.triowarserver.dtroops)
            end

            if data.triowarserver.rankf then
                self.rewardData = data.triowarserver.rankf
            end
        end

    end
end

-- 请求初始化数据（本服商店，领奖，刷新次数）
function trioWarVoApi:requestGetData(callBack, flag)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    if self.initTime == nil or flag == true then
        socketHelper:trioWar_get(requestCallBack)
    else
        if callBack then
            callBack()
        end
    end
end

-- 请求初始化数据(跨服直连)
function trioWarVoApi:requestInitData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            if sData.data and sData.data.trioWar then
                self:initData2(sData.data.trioWar)
            end
            if callBack then
                callBack()
            end
        end
    end

    local function sCallBack()
        socketHelper2:trioWar_init(requestCallBack,self:getBid(),kingBattleVoApi:getPlatId(),self:getCurTurn())
    end
    kingBattleVoApi:checkNeedConnectSocket2(sCallBack)
end

-- 设置部队
function trioWarVoApi:requestSetTroop(callBack,tb,parent)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:trioWar_setTroop(requestCallBack,tb)
end

-- 创建队伍
function trioWarVoApi:createTeam(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            if sData.data then
                if sData.data.trioWar and sData.data.trioWar then
                    self:initData2(sData.data.trioWar)
                end
                if sData.data.teamList and sData.data.teamList[1] then
                    self:setTeamData(self:getTeamId(),sData.data.teamList[1])
                end
            end
            if callBack then
                callBack()
            end
        end
    end
    local function sCallBack()
        socketHelper2:trioWar_createTeam(requestCallBack,self:getBid(),kingBattleVoApi:getPlatId(),self:getCurTurn())
    end
    kingBattleVoApi:checkNeedConnectSocket2(sCallBack)
end

-- 队伍列表
function trioWarVoApi:requestTeamList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            if sData.data then
                if sData.data.trioWar and sData.data.trioWar then
                    self:initData2(sData.data.trioWar)
                end
                if sData.data.teamList then
                    self:setTeamList(sData.data.teamList)
                end
            end
            if callBack then
                callBack()
            end
        end
    end
    local function sCallBack()
        socketHelper2:trioWar_teamInfo(requestCallBack,self:getBid(),kingBattleVoApi:getPlatId(),self:getCurTurn())
    end
    kingBattleVoApi:checkNeedConnectSocket2(sCallBack)
end

-- 队伍信息
function trioWarVoApi:requestTeamInfo(callBack,teamId)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            if sData.data then
                if sData.data.trioWar and sData.data.trioWar then
                    self:initData2(sData.data.trioWar)
                end
                if sData.data.teamList and sData.data.teamList[1] then
                    self:setTeamData(teamId,sData.data.teamList[1])
                end
            end
            if callBack then
                callBack()
            end
        end
    end
    local function sCallBack()
        local flag = nil -- 战斗期，请求当前所在队伍的数据，flag为true，后端就会直接把挑战列表带回来
        if self:getStatus() == 3 and G_checkIsSameNumber(self:getTeamId(), teamId) == true then
            flag = true
        end
        socketHelper2:trioWar_teamInfo(requestCallBack,self:getBid(),kingBattleVoApi:getPlatId(),self:getCurTurn(),teamId,flag) -- 战斗期需要加个参数，后端会直接返回挑战列表
    end
    kingBattleVoApi:checkNeedConnectSocket2(sCallBack)
end

-- 加入队伍
function trioWarVoApi:requestJoinTeam(callBack,teamId)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            if sData.data then
                if sData.data.trioWar and sData.data.trioWar then
                    self:initData2(sData.data.trioWar)
                end
                if sData.data.teamList and sData.data.teamList[1] then
                    self:setTeamData(teamId,sData.data.teamList[1])
                end
            end
            if callBack then
                callBack()
            end
        end
    end
    local function sCallBack()
        socketHelper2:trioWar_teamJoin(requestCallBack,self:getBid(),kingBattleVoApi:getPlatId(),self:getCurTurn(),teamId)
    end
    kingBattleVoApi:checkNeedConnectSocket2(sCallBack)
end

-- 退出队伍
function trioWarVoApi:requestExitTeam(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            if sData.data and sData.data.trioWar then
                self:initData2(sData.data.trioWar)
            end
            if callBack then
                callBack()
            end
        end
    end
    local function sCallBack()
        socketHelper2:trioWar_teamExit(requestCallBack,self:getBid(),kingBattleVoApi:getPlatId(),self:getCurTurn())
    end
    kingBattleVoApi:checkNeedConnectSocket2(sCallBack)
end

-- 踢出队伍
function trioWarVoApi:requestRemovePerson(callBack,muid,teamId)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            if sData.data.trioWar and sData.data.trioWar then
                self:initData2(sData.data.trioWar)
            end
            if sData.data.teamList and sData.data.teamList[1] then
                self:setTeamData(teamId,sData.data.teamList[1])
            end
            if callBack then
                callBack()
            end
        end
    end
    local function sCallBack()
        socketHelper2:trioWar_teamRemove(requestCallBack,self:getBid(),kingBattleVoApi:getPlatId(),self:getCurTurn(),muid)
    end
    kingBattleVoApi:checkNeedConnectSocket2(sCallBack)
end

-- 改变出站顺序
function trioWarVoApi:requestChangeIdx(callBack,teamId,seq)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            if sData.data.trioWar and sData.data.trioWar then
                self:initData2(sData.data.trioWar)
            end
            if sData.data.teamList and sData.data.teamList[1] then
                self:setTeamData(teamId,sData.data.teamList[1])
            end
            if callBack then
                callBack()
            end
        end
    end
    local function sCallBack()
        socketHelper2:trioWar_teamChangeIdx(requestCallBack,self:getBid(),kingBattleVoApi:getPlatId(),self:getCurTurn(),seq)
    end
    kingBattleVoApi:checkNeedConnectSocket2(sCallBack)
end

-- get挑战列表
function trioWarVoApi:requestRefreshBattleList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            if sData.data.trioWar and sData.data.trioWar then
                self:initData2(sData.data.trioWar)
            end
            if sData.data.teamList and sData.data.teamList[1] then
                self:setTeamData(self:getTeamId(),sData.data.teamList[1])
            end
            if callBack then
                callBack()
            end
        end
    end
    local function sCallBack()
        socketHelper2:trioWar_battleList(requestCallBack,self:getBid(),kingBattleVoApi:getPlatId(),self:getCurTurn())
    end
    kingBattleVoApi:checkNeedConnectSocket2(sCallBack)
end

-- 挑战目标
function trioWarVoApi:requestBattle(callBack,idx)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            if sData.data and sData.data.atkinfo then
                trioWarVoApi:syncTeamData(self:getTeamId(), sData.data.atkinfo)
                if sData.data.aKey then
                    local tmp = sData.data.atkinfo[sData.data.aKey]
                    if tmp ~= nil and tmp[1] ~= nil then
                        if callBack then
                            callBack(tmp[1] == 1 or tmp[1] == 0, sData.data.battleDetail) -- 1或0是打完有结果了
                        end
                    end
                end
            end
        else
            if callBack then
                callBack(true)
            end
        end
    end
    local function sCallBack()
        socketHelper2:trioWar_teamBattle(requestCallBack,self:getBid(),kingBattleVoApi:getPlatId(),self:getCurTurn(),idx)
    end
    kingBattleVoApi:checkNeedConnectSocket2(sCallBack)
end

-- 刷新挑战列表（手动刷新）
function trioWarVoApi:requestRefreshList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.teamList and sData.data.teamList[1] then
                self:setTeamData(self:getTeamId(),sData.data.teamList[1])
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:trioWar_refreshBattleList(requestCallBack)
end

-- 获取排行榜
function trioWarVoApi:requestRankList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            if sData.data and sData.data.list then
                self.rankData = sData.data.list
            end
            if callBack then
                callBack()
            end
        end
    end
    local function sCallBack()
        socketHelper2:trioWar_rankList(requestCallBack,self:getBid(),kingBattleVoApi:getPlatId(),self:getCurTurn())
    end
    kingBattleVoApi:checkNeedConnectSocket2(sCallBack)
end

-- 商店购买
function trioWarVoApi:requestShopBuy(callBack,idx,num)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.reward then
                FormatItem2(sData.data.reward, true, true)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:trioWar_ShopBuy(requestCallBack,idx,num)
end

-- 领取排名奖励
function trioWarVoApi:requestRankReward(callBack,stage,day,rank)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.reward then
                FormatItem2(sData.data.reward, true, true)
            end
            if sData.data and sData.data.trioWar then
                self:initData2(sData.data.trioWar)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:trioWar_rankReward(requestCallBack,stage,day,rank)
end

-- 获取战斗记录界面
function trioWarVoApi:requestRecordList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            if sData.data.reportList then
                self.recordList = sData.data.reportList
            end
            if callBack then
                callBack()
            end
        end
    end
    local function sCallBack()
        socketHelper2:trioWar_recordList(requestCallBack,self:getBid(),kingBattleVoApi:getPlatId(),self:getCurTurn(),self:getTeamId())
    end
    kingBattleVoApi:checkNeedConnectSocket2(sCallBack)
end

-- 获取战报详情
function trioWarVoApi:requestRecordDetailData(callBack,rkey,index)
    local function requestHandler()
        local httpUrl="http://"..kingBattleVoApi:getCrossServerIp().."/tank-server/public/index.php/triowar/report/detail"
        local reqTb = {zoneid=base.curZoneID,uid=playerVoApi:getUid(),rkey=rkey,index=index}
        local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
        if(retStr~="")then
            print("retStr===",retStr)
            local retData=G_Json.decode(retStr)
            if retData and retData.ret==0 then
                if retData.data.report and SizeOfTable(retData.data.report) > 0 then 
                    self:setRecordDetailData(rkey,index, retData.data.report)
                end
                if callBack then
                    callBack(retData.data.report)
                end
            end
        end
    end
    local data = self:getRecordDetailData(rkey,index)
    if data then
        if callBack then
            callBack(data)
        end
    else
        requestHandler()
    end
end

-- 主界面
function trioWarVoApi:showMainDialog(layerNum)
    if self:checkOpenLv()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_unlockTip",{getlocal("trioWar_title"),self:getOpenLv()}),28)
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/trioWar/trioWarMainDialog"
        local td=trioWarMainDialog:new()
        local tabs=nil
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabs,nil,nil,getlocal("trioWar_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestInitData(showDialog)
end

-- 队伍界面
function trioWarVoApi:showTeamDialog(layerNum,teamId,listDialog)
    local function showDialog()
        if trioWarVoApi:getTeamData(teamId) == nil then
            G_showTipsDialog(getlocal("backstage36101"))
            do return end
        end
        require "luascript/script/game/scene/gamedialog/trioWar/trioWarTeamDialog"
        local td=trioWarTeamDialog:new(teamId,listDialog)
        local tabs=nil
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabs,nil,nil,"",nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestTeamInfo(showDialog,teamId)
end

-- 设置部队
function trioWarVoApi:showSetTroopDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/trioWar/trioWarSetTroopDialog"
        local td=trioWarSetTroopDialog:new()
        local tabs=nil
        if self:getCanSetTroopNum() > 1 then
            tabs = {}
            for i = 1, self:getCanSetTroopNum(), 1 do
                table.insert(tabs,getlocal("world_war_sub_title2"..(i+1)))
            end
        end
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabs,nil,nil,getlocal("ac_hglx_lb3"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 队伍列表界面
function trioWarVoApi:showTeamListSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/trioWar/trioWarTeamListSD"
        local td = trioWarTeamListSD:new()
        local initData = {layerNum = layerNum, parent=parent, width = 530, height = 580, titleStr = getlocal("trioWar_joinTeam"), list=list}
        td:init(initData)
    end
    self:requestTeamList(showDialog)
end

-- 挑战目标列表界面
function trioWarVoApi:showBattleListSD(layerNum,parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/trioWar/trioWarBattleListSD"
        local td = trioWarBattleListSD:new()
        local initData = {layerNum = layerNum, parent=parent, width = 540, height = 700, titleStr = getlocal("trioWar_battleTitle")}
        td:init(initData)
    end
    self:requestGetData(showDialog, true)
end

-- 排行榜
function trioWarVoApi:showRankDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/trioWar/trioWarRankDialog"
        local td=trioWarRankDialog:new()
        local tabs=nil
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabs,nil,nil,getlocal("mainRank"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestRankList(showDialog)
end

-- 商店
function trioWarVoApi:showShopDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/trioWar/trioWarShopDialog"
        local td=trioWarShopDialog:new()
        local tabs=nil
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabs,nil,nil,getlocal("market"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestGetData(showDialog, true)
end

-- 奖励小界面
function trioWarVoApi:showRewardSD(layerNum,parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/trioWar/trioWarRewardSD"
        local td = trioWarRewardSD:new()
        local initData = {layerNum = layerNum, parent=parent, width = 540, height = 630, titleStr = getlocal("award")}
        td:init(initData)
    end
    showDialog()
    -- self:requestInitData(showDialog)
end

-- 战斗结果小界面
function trioWarVoApi:showBattleResultSD(layerNum,parent,resultData)
    require "luascript/script/game/scene/gamedialog/trioWar/trioWarBattleResultSD"
    local td = trioWarBattleResultSD:new()
    local initData = {layerNum = layerNum, parent=parent, width=540, height=580, resultData=resultData, bkg="BlackBg.png", bkgRect=CCRect(2, 2, 1, 1), noTouch=true}
    td:init(initData)
end

-- 战斗记录
function trioWarVoApi:showRecordDialog(layerNum)
    if self:getTeamId() == nil then
        G_showTipsDialog(getlocal("trioWar_prompt2"))
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/trioWar/trioWarRecordDialog"
        local td=trioWarRecordDialog:new()
        local tabs=nil
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabs,nil,nil,getlocal("arena_fightRecord"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    trioWarVoApi:requestRecordList(showDialog)
end

function trioWarVoApi:getCfg(key)
    if key then
        return trioWarCfg[key]
    else
        return trioWarCfg
    end
end

-- 系统开启等级
function trioWarVoApi:getOpenLv()
    return self:getCfg("levelLimit")
end

function trioWarVoApi:checkOpenLv()
    return playerVoApi:getPlayerLevel() >= self:getOpenLv()
end

function trioWarVoApi:setStartAndEndTime(st, et)
    self.startTime = st or 0
    self.endTime = et or 0
end

function trioWarVoApi:getStartAndEndTime()
    return self.startTime or 0, self.endTime or 0
end

-- 检查开启时间
function trioWarVoApi:checkOpenTime()
    local st, et = self:getStartAndEndTime()
    if base.serverTime >= st and base.serverTime <= et then
        return true
    else
        return false
    end
end

function trioWarVoApi:checkOpen()
    if self:checkOpenLv() == true and self:getStatus() > 0 then
        return true
    else
        return false
    end
end

function trioWarVoApi:getOpenDays()
    local st, et = self:getStartAndEndTime()
    return math.ceil((et - st) / 86400)
end

-- 获取第几天是什么期 1=准备期 2=战斗期(战斗期每天有战斗时间，不是全天可以战斗) 3=领奖期
function trioWarVoApi:getDayStatus(dayIdx)
    local p = self:getCfg("prepareTime")
    local b = self:getCfg("fightTime")
    local totalTurn = self:getCfg("ShopRefresh")
    local totalDayNum = totalTurn * (p + b)
    if dayIdx > totalDayNum then
        return 3 -- 领奖期
    end
    local tmp = (dayIdx - 1) % (p + b)
    if tmp < p then
        return 1 -- 准备期
    else
        return 2 -- 战斗期
    end
end

-- 获取当前是赛季第几天
function trioWarVoApi:getCurDayIdx()
    local st, et = self:getStartAndEndTime()
    local time = base.serverTime - st
    local dayIdx = math.floor(time / 86400) + 1
    return dayIdx
end

-- 获取当前比赛状态 0=未开启 1=准备期 2=战斗期（非战斗时间）3=战斗期（战斗时间） 4=领奖期
function trioWarVoApi:getStatus()
    local bRet = 0
    if self:checkOpenTime() == true then
        local dayIdx = self:getCurDayIdx()
        bRet = self:getDayStatus(dayIdx)
        if bRet == 3 then
            bRet = 4
        elseif bRet == 2 then -- 战斗期需要判断是否在战斗时间
            local cfg = self:getCfg("battleTime")
            local st = cfg[1][1] * 3600 + cfg[1][2] * 60
            local et = cfg[2][1] * 3600 + cfg[2][2] * 60
            local cur = base.serverTime - G_getWeeTs(base.serverTime)
            if cur >= st and cur < et then
                bRet = 3
            end
        end
    elseif kingBattleVoApi:isOpen() == true then
        bRet = 4
    end
    return bRet
end

function trioWarVoApi:getTeamId()
    if self.teamId and tonumber(self.teamId) ~= 0 then
        return self.teamId
    end
end

-- 获取自己在队伍的状态 0=没队伍 1=有队伍
function trioWarVoApi:getTeamStatus()
    local bRet = 0
    if trioWarVoApi:getTeamId() ~= nil then
        bRet = 1
    end
    return bRet
end

function trioWarVoApi:getCurTurn()
    return self.curTurn or 1
end

function trioWarVoApi:getForbidSys()
    return self:getCfg("forbidden")[trioWarVoApi:getCurTurn()]
end

-- 获取可以禁用的系统
function trioWarVoApi:getCanForbidSystems()
    local bRet = {}
    local cfg = self:getCfg("sys")
    local lvCfg = self:getCfg("syslv")
    for k, v in pairs(cfg) do
        local vo = {k, v}
        table.insert(bRet, vo)
    end
    return bRet
end

-- 是否报名（设置部队，3支都设置了）
function trioWarVoApi:checkSetTroop()
    local bRet = true
    for i = 1, self:getCanSetTroopNum(), 1 do
        local fleetInfo = tankVoApi:getTanksTbByType(G_FIGHT_TYPE_trioWar1 + i - 1)
        local setNum = 0
        for k, v in pairs(fleetInfo) do
            if v and v[1] and v[2] and v[2] > 0 then
                setNum = setNum + 1
            end
        end
        if setNum == 0 then
            bRet = false
            break
        end
    end
    return bRet
end

function trioWarVoApi:setTeamData(teamId,data)
    if self.teamDataTb == nil then
        self.teamDataTb = {}
    end
    self.teamDataTb[tostring(teamId)] = data
end

function trioWarVoApi:syncTeamData(teamId,atkInfo)
    local teamData = self:getTeamData(teamId,true)
    if teamData then
        teamData.atkinfo = atkInfo
    end
end

function trioWarVoApi:getTeamData(teamId,noFormat)
    local bRet = nil
    if self.teamDataTb and self.teamDataTb[tostring(teamId)] then
        if noFormat == true then
            bRet = self.teamDataTb[tostring(teamId)]
        else
            bRet = self:formatTeamData(self.teamDataTb[tostring(teamId)])
        end
    end
    return bRet
end

function trioWarVoApi:getBattleList(teamId)
    local teamData = self:getTeamData(teamId, true)
    local bRet = nil
    if teamData and teamData.atklist then
        bRet = teamData.atklist
    end
    return bRet
end

function trioWarVoApi:checkIsLeader(teamData)
    if teamData then
        for k, v in pairs(teamData) do
            if G_checkIsSameString(v.uid, playerVoApi:getUid()) and G_checkIsSameString(v.zid, base.curZoneID) and G_checkIsSameString(v.platId, kingBattleVoApi:getPlatId()) then
                return G_checkIsSameString(v.mType, "l")
            end
        end
    end
    return false
end

function trioWarVoApi:setTeamList(data)
    self.teamList = data
end

function trioWarVoApi:getTeamList()
    return self.teamList
end

function trioWarVoApi:getFormatTeamList()
    local bRet = {}
    local list = self:getTeamList()
    if list then
        for k, v in pairs(list) do
            local tmp = {}
            tmp.name = getlocal("trioWar_teamName",{v.teaml.nickname})
            tmp.power = tonumber(v.fc)
            tmp.teamId = tonumber(v.id)
            tmp.teamData = self:formatTeamData(v)
            table.insert(bRet,tmp)
        end
    end
    return bRet
end

function trioWarVoApi:formatTeamData(data)
    local bRet = {}
    if data.atkseq then
        local function addMember(tmpData,mType)
            if tmpData then
                local tmp = {}
                tmp.uid = tonumber(tmpData.uid)
                tmp.name = tmpData.nickname
                tmp.power = tonumber(tmpData.fc)
                tmp.pic = tmpData.pic
                tmp.bPic = tmpData.bpic
                tmp.aPic = tmpData.apic
                tmp.troop = tmpData.dtroops
                tmp.mType = mType
                tmp.platId = tmpData.platid
                tmp.zid = tonumber(tmpData.zid)
                table.insert(bRet,tmp)
            end
        end

        for k, v in pairs(data.atkseq) do
            if G_checkIsSameString(v, "l") == true then -- 队长
                addMember(data.teaml, v)
            else
                local idx = tonumber(RemoveFirstChar(v))
                if data.teamm then
                    local tmpData = data.teamm[idx]
                    addMember(tmpData, v)
                end
            end
        end
    end
    return bRet
end

-- 发送军团通知，让大伙来报名选座
function trioWarVoApi:sendToChat(layerNum,teamId,leaderName)
      
    local sender=playerVoApi:getUid()
    local senderName=playerVoApi:getPlayerName()
    local message=getlocal("trioWar_chatInvite",{leaderName})
    local params = playerVoApi:getPlayerDataForChatMsg(3,2,message)
    params.trioWarTeamId = teamId

    local function sendReportHandle(tag,object)
        base.lastSendTime = base.serverTime
        self.sendChatTime = base.serverTime
        local channelType = tag or 1
        if channelType==1 then
            chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
            G_showTipsDialog(getlocal("ac_movgazh1_sendSuccess"))
        else
            local selfAlliance=allianceVoApi:getSelfAlliance()
            if selfAlliance and selfAlliance.aid then
                chatVoApi:sendChatMessage(selfAlliance.aid+1,sender,senderName,0,"",params)
                G_showTipsDialog(getlocal("ac_movgazh1_sendSuccess"))
            else
                G_showTipsDialog(getlocal("allianceDomain_war_sign_no_alliance")) 
            end
        end
    end
    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
    allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,layerNum,sendReportHandle)
end

function trioWarVoApi:formatBattleList(data)
    local bRet = {}
    for k, v in pairs(data) do
        local tmp = {}
        tmp.rank = v[5] or 0
        tmp.name = getlocal("trioWar_teamName",{v[2] or ""})
        tmp.power = v[3]
        tmp.score = v[4]
        tmp.idx = k
        if v[6] and v[6][1] then
            tmp.key = (v[6][1][1] or 0) .. "_" .. (v[6][1][2] or 0) .. "_" .. (v[6][1][3] or 0)
        end
        tmp.isOver = trioWarVoApi:checkIsOver(tmp.key)
        table.insert(bRet, tmp)
    end
    local function sortHandler(a, b)
        if a and b then
            if a.isOver == true and b.isOver == false then
                return false
            elseif a.isOver == false and b.isOver == true then
                return true
            else
                return a.idx < b.idx
            end
        end
        return false
    end
    table.sort(bRet, sortHandler)
    return bRet
end

-- 已刷新次数
function trioWarVoApi:getRefreshTimes()
    local bRet = 0
    if self.refreshTimesData then
        bRet = self.refreshTimesData[1] or 0
        if self.refreshTimesData[2] and G_isToday(self.refreshTimesData[2]) == false then
            bRet = 0
        end
    end
    return bRet
end

function trioWarVoApi:getRefreshCostGems()
    local bRet = 0
    local refreshTimes = self:getRefreshTimes()
    local times = refreshTimes - self:getCfg("refreshFreeNums")
    if times >= 0 then
        local cfg = self:getCfg("refreshCost")
        bRet = cfg[times + 1] or cfg[#cfg]
    end
    return bRet
end

function trioWarVoApi:getRankList()
    local bRet = {}
    if self.rankData and self.rankData[1] then
        for k, v in pairs(self.rankData[1]) do
            local tmp = {}
            tmp.rank = v[5]
            tmp.name = getlocal("trioWar_teamName",{v[2] or ""})
            tmp.power = v[3]
            tmp.score = v[4]
            table.insert(bRet, tmp)
        end
    end
    return bRet
end

function trioWarVoApi:getMyRankData()
    local bRet = nil
    if self:getTeamId() ~= nil and self.rankData ~= nil and self.rankData[2] ~= nil and next(self.rankData[2]) ~= nil then
        bRet = {}
        bRet.rank = self.rankData[2][1]
        bRet.name = getlocal("trioWar_teamName",{self.rankData[2][2] or ""})
        bRet.power = self.rankData[2][3]
        bRet.score = self.rankData[2][4]
    end
    return bRet
end

function trioWarVoApi:getShopList()
    return self:getCfg("shopList")
end

function trioWarVoApi:getShopRefreshLeftTime()
    local st, et = self:getStartAndEndTime()
    return et - base.serverTime
end

function trioWarVoApi:getCoinItem()
    local item = FormatItem(self:getCfg("shopProp"))[1]
    return item
end

function trioWarVoApi:getCoinNum()
    return bagVoApi:getItemNumId(self:getCoinItem().id)
end

function trioWarVoApi:useCoinNum(num)
    bagVoApi:useItemNumId(self:getCoinItem().id,num)
end

function trioWarVoApi:getShopBuyNum(idx)
    local num = 0
    if self.shopData and self.shopData["i"..idx] then
        num = self.shopData["i"..idx]
    end
    return num
end

function trioWarVoApi:getShopLeftNum(idx)
    local cfg = self:getShopList()[idx]
    if cfg and cfg.limit then
        return cfg.limit - self:getShopBuyNum(idx)
    end
    return 99999999
end

-- 获取上榜最低名次
function trioWarVoApi:getMinRank()
    local cfg = self:getCfg("rankList")
    cfg = cfg[#cfg]
    return cfg.rank[2]
end

function trioWarVoApi:getRewardList()
    local bRet = {}
    if self.rewardData then
        local name = self.rewardData[1] or {}
        local list = self.rewardData[2] or {}
        local flag = self.rewardData[3] or {}
        local prepareDayNum = self:getCfg("prepareTime")
        local minRank = self:getMinRank()
        for stage, l in pairs(list) do
            local s = tonumber(RemoveFirstChar(stage))
            if s == self:getCurTurn() or s == (self:getCurTurn() - 1) then
                for day = (1 + prepareDayNum), (self:getCfg("fightTime") + prepareDayNum), 1 do
                    local dayKey = "d"..day
                    if l[dayKey] and l[dayKey] <= minRank then
                        local tmp = {}
                        tmp.rank = l[dayKey]
                        local nameStr = ""
                        if name[stage] then
                            nameStr = name[stage]
                        end
                        tmp.stage = s
                        tmp.day = day
                        tmp.name = getlocal("trioWar_teamName",{nameStr})
                        tmp.rwd = trioWarVoApi:getRankReward(tmp.rank)
                        tmp.canRwd = true
                        if flag[stage] and flag[stage][dayKey] == 1 then
                            tmp.canRwd = false
                        end
                        table.insert(bRet,tmp)
                    end
                end
            end
        end
    end
    return bRet
end

function trioWarVoApi:getRankReward(rank)
    local cfg = self:getCfg("rankList")
    for k, v in pairs(cfg) do
        if rank >= v.rank[1] and rank <= v.rank[2] then
            return FormatItem(v.item)
        end
    end
end

function trioWarVoApi:formatRecordList(list)
    local bRet = {}
    for k, v in pairs(list) do
        local tmp = self:formatBattleResultData(v, true)
        if tmp ~= nil and type(tmp) == "table" then
            table.insert(bRet, 1, tmp)
        end
    end
    return bRet
end

-- 可以设置几支部队
function trioWarVoApi:getCanSetTroopNum()
    return self:getCfg("teamMax")
end

function trioWarVoApi:showLoadingAction(removeFlag)
    
    if G_isNull(self.loadingLayer) == true then
        
        self.loadingLayer = CCLayer:create()
        self.loadingLayer:setContentSize(CCSizeMake(G_SW, G_SH))
        self.loadingLayer:setPosition(0,0)
        sceneGame:addChild(self.loadingLayer, 99)

        local function removeHandler()
            
        end

        G_addScale9Sp(self.loadingLayer, ccp(0,0), "newUI_bkg1.png", CCRect(19, 19, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=0, layerNum=99, touchNum=9, opacity=0, callFun=removeHandler})

        local loadingBgSp = G_addSp(self.loadingLayer, ccp(G_SW/2,G_SH/2), "trioWar_loading.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        
        local bgWidth, bgHeight = G_getW(loadingBgSp), G_getH(loadingBgSp)

        G_addWrapLb(loadingBgSp, ccp(bgWidth/2, 60), getlocal("trioWar_battling"), G_getLS(20,16), 600,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

        G_addOneEff(loadingBgSp, ccp(bgWidth/2, bgHeight-150), 10, "trioWar_eff_circle", {anchorCcp=ccp(0.5,0.625), delay = 0.1, scale = 2, childNum=2, blendInfo={GL_SRC_ALPHA,GL_ONE}})

        local lShipSp = G_addSp(loadingBgSp, ccp(120,125), "trioWar_eff_ship1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

        local acMove1 = CCMoveTo:create(1, ccp(G_getPx(lShipSp), G_getPy(lShipSp)+3))
        local acMove2 = CCMoveTo:create(1, ccp(G_getPx(lShipSp), G_getPy(lShipSp)))
        local seq1 = CCSequence:createWithTwoActions(acMove1, acMove2)
        lShipSp:runAction(CCRepeatForever:create(seq1))

        local acRotate1 = CCRotateTo:create(0.5, 1.5)
        local acRotate2 = CCRotateTo:create(1, -1.5)
        local acRotate3 = CCRotateTo:create(0.5, 0)
        local seq2 = G_getActionSequence({acRotate1, acRotate2, acRotate3})
        lShipSp:runAction(CCRepeatForever:create(seq2))

        G_addOneEff(loadingBgSp, ccp(bgWidth/2, bgHeight/2-50), 10, "trioWar_eff_leftThunder", {anchorCcp=ccp(0.5,0.5), delay = 0.1, scale = 1, childNum=2, blendInfo={GL_SRC_ALPHA,GL_ONE}})

        local rShipSp = G_addSp(loadingBgSp, ccp(bgWidth-120,G_getPy(lShipSp)), "trioWar_eff_ship2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        G_addOneEff(loadingBgSp, ccp(bgWidth/2-10, bgHeight/2-50), 10, "trioWar_eff_rightThunder", {anchorCcp=ccp(0.5,0.5), delay = 0.1, scale = 1, childNum=2, blendInfo={GL_SRC_ALPHA,GL_ONE}})

        local acMove3 = CCMoveTo:create(1, ccp(G_getPx(rShipSp), G_getPy(rShipSp)-3))
        local acMove4 = CCMoveTo:create(1, ccp(G_getPx(rShipSp), G_getPy(rShipSp)))
        local seq3 = CCSequence:createWithTwoActions(acMove3, acMove4)
        rShipSp:runAction(CCRepeatForever:create(seq3))

        local acRotate4 = CCRotateTo:create(0.5, 1.5)
        local acRotate5 = CCRotateTo:create(1, -1.5)
        local acRotate6 = CCRotateTo:create(0.5, 0)
        local seq4 = G_getActionSequence({acRotate4, acRotate5, acRotate6})
        rShipSp:runAction(CCRepeatForever:create(seq4))

        local lFireSp = G_addSp(loadingBgSp, ccp(bgWidth/2,bgHeight/2-50), "trioWar_eff_fire1_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, opacity=0})

        local lHitSp = G_addSp(lShipSp, ccp(G_getW(lShipSp)/2+15,G_getH(lShipSp)/2+35), "trioWar_eff_hit1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, opacity=0})

        local rFireSp = G_addSp(loadingBgSp, ccp(bgWidth/2,bgHeight/2-60), "trioWar_eff_fire2_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, opacity=0})

        local rHitSp = G_addSp(rShipSp, ccp(G_getW(rShipSp)/2,G_getH(rShipSp)/2+35), "trioWar_eff_hit1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, opacity=0})

        local acDelay1 = CCDelayTime:create(0.6)
        local fade1 = CCFadeIn:create(0.01)
        local function playHit()
            if G_isNull(self.loadingLayer) == true then
                do return end
            end
            if G_isNull(rHitSp) == false then
                local hitDelay = CCDelayTime:create(1.3)
                local hitFadeIn = CCFadeIn:create(0.01)
                local acHit = G_getImageSequenceAnimate("trioWar_eff_hit",1,9,0.1,false)
                local hitFadeOut = CCFadeIn:create(0.01)
                local hitSeq = G_getActionSequence({hitDelay, hitFadeIn, acHit, hitFadeOut})
                rHitSp:runAction(hitSeq)
            end
        end
        local acFunc1 = CCCallFunc:create(playHit)
        local acFire1 = G_getImageSequenceAnimate("trioWar_eff_fire1_",1,14,0.1,false)
        local fade2 = CCFadeOut:create(0.01)
        local acDelay2 = CCDelayTime:create(1.6)
        local function playRight()
            if G_isNull(self.loadingLayer) == true then
                do return end
            end
            if G_isNull(rFireSp) == false then
                local rFadeIn = CCFadeIn:create(0.01)
                local function lHitHandler()
                    if G_isNull(lHitSp) == false then
                        local hitDelay = CCDelayTime:create(1.3)
                        local hitFadeIn = CCFadeIn:create(0.01)
                        local acHit = G_getImageSequenceAnimate("trioWar_eff_hit",1,9,0.1,false)
                        local hitFadeOut = CCFadeIn:create(0.01)
                        local hitSeq = G_getActionSequence({hitDelay, hitFadeIn, acHit, hitFadeOut})
                        lHitSp:runAction(hitSeq)
                    end
                end
                local lHitFunc = CCCallFunc:create(lHitHandler)
                local acFire2 = G_getImageSequenceAnimate("trioWar_eff_fire2_",1,14,0.1,false)
                local rFadeOut = CCFadeOut:create(0.01)
                local rFireSeq = G_getActionSequence({rFadeIn, lHitFunc, acFire2, rFadeOut})
                rFireSp:runAction(rFireSeq)
            end
        end
        local acFunc2 = CCCallFunc:create(playRight)
        local acDelay3 = CCDelayTime:create(2)
        local lFireSeq = G_getActionSequence({acDelay1, fade1, acFunc1, acFire1, fade2, acDelay2, acFunc2, acDelay3})
        lFireSp:runAction(CCRepeatForever:create(lFireSeq))
    else
        if removeFlag == true then
            if G_isNull(self.loadingLayer) == false then
                self.loadingLayer:removeFromParentAndCleanup(true)
                self.loadingLayer = nil
            end
        end
    end
end

-- 挑战处理(分三次请求，防止单次请求处理时间长导致超时)
-- flag:循环标识，递归调用才为true
function trioWarVoApi:battleHander(cb,idx,flag)
    
    if flag ~= true then
        self:showLoadingAction()
    end

    local function rCallBack(isOver,battleDetail)
        if isOver == true then
            self:showLoadingAction(true)
            if cb and battleDetail then
                cb(battleDetail)
            end
        else
            self:battleHander(cb,idx,true)
        end
    end
    self:requestBattle(rCallBack,idx)
end

function trioWarVoApi:initTroopData(data)
    if data then
        for i = 1, self:getCfg("teamMax"), 1 do
            local v = data[i] or {}
            local troopType = G_FIGHT_TYPE_trioWar1 + i - 1
            G_syncTroopData(troopType, v)
        end
    end
end

-- 战场id
function trioWarVoApi:getBid()
    return self.bid or 0
end

-- 是否已经挑战了
function trioWarVoApi:checkIsOver(key)
    local teamData = self:getTeamData(self:getTeamId(), true)
    if teamData and teamData.atkinfo then
        local tmp = teamData.atkinfo[key]
        if tmp and (tmp[1] == 1 or tmp[1] == 0) then
            return true
        end
    end
    return false
end

function trioWarVoApi:getUncompleteBattleIdx()
    local teamData = self:getTeamData(self:getTeamId(), true)
    if teamData and teamData.atkinfo then
        for k, v in pairs(teamData.atkinfo) do
            if v[1] == -1 then
                local list = self:getBattleList(self:getTeamId())
                if list then
                    local atkList = self:formatBattleList(list)
                    if atkList then
                        for kk, vv in pairs(atkList) do
                            if G_checkIsSameString(vv.key, k) == true then
                                return vv.idx
                            end
                        end
                    end
                end
            end
        end
    end
end

function trioWarVoApi:checkUncompleteBattle(layerNum,cb)
    local idx = self:getUncompleteBattleIdx()
    if idx then
        local function rCallBack(battleDetail)
            local resultData = trioWarVoApi:formatBattleResultData(battleDetail)
            self:showBattleResultSD(layerNum,nil,resultData)
        end
        self:battleHander(rCallBack,idx)
    else
        if cb then
            cb()
        end
    end
end

function trioWarVoApi:formatBattleResultData(data, isReplay)
    local bRet = {}
    bRet.isReplay = isReplay -- 是否播放动画
    bRet.rid = data[1]
    bRet.rType = data[2] == 1 and 1 or 2 -- 1：我是攻击方  2：我是防守方
    bRet.myName = data[7] or ""
    bRet.enemyName = data[4] or ""
    bRet.time = data[5]
    bRet.br = data[3]
    bRet.win = bRet.br[#bRet.br] == 1 and 1 or 0
    if data[6] and data[6][1] and data[6][1][1] and data[6][1][2] then
        bRet.myScore = data[6][1][1]
        bRet.myScoreDiff = data[6][1][2]
    else
        return nil -- 没打完，缺数据，过滤战报
    end
    if data[6] and data[6][2] and data[6][2][1] and data[6][2][2] then
        bRet.enemyScore = data[6][2][1]
        bRet.enemyScoreDiff = data[6][2][2]
    else
        return nil -- 没打完，缺数据，过滤战报
    end
    return bRet
end

function trioWarVoApi:getRecordLocalKey(data)
    return data.time..data.enemyName..data.rType..data.win
end

-- 战报是否已读，存前端
function trioWarVoApi:getRecordIsRead(data)
    local key = self:getRecordLocalKey(data)
    return G_commonStringCheck(key) == false and 1 or 0
end

function trioWarVoApi:setRecordIsRead(data)
    local key = self:getRecordLocalKey(data)
    G_commonStringSave(key)
end

function trioWarVoApi:setRecordDetailData(rkey,index,data)
    if self.recordDetailTb == nil then
        self.recordDetailTb = {}
    end
    self.recordDetailTb[rkey..index] = data
end

function trioWarVoApi:getRecordDetailData(rkey,index)
    if self.recordDetailTb == nil then
        self.recordDetailTb = {}
    end
    if self.recordDetailTb[rkey..index] then
        return self.recordDetailTb[rkey..index]
    end
end

function trioWarVoApi:getRecordList()
    return self:formatRecordList(self.recordList)
end

function trioWarVoApi:getNewBattleIdx(teamId, mType, isUp)
    local teamData = self:getTeamData(teamId, true)
    if teamData and teamData.atkseq then
        local bRet = G_clone(teamData.atkseq)
        for k, v in pairs(bRet) do
            if G_checkIsSameString(mType, v) == true then
                if isUp then
                    local tmp = bRet[k-1]
                    bRet[k-1] = mType
                    bRet[k] = tmp
                else
                    local tmp = bRet[k+1]
                    bRet[k+1] = mType
                    bRet[k] = tmp
                end
                return bRet
            end
        end
    end
end

function trioWarVoApi:checkCanReward()
    if self.rewardData then
        local list = self.rewardData[2] or {}
        local flag = self.rewardData[3] or {}
        local prepareDayNum = self:getCfg("prepareTime")
        local minRank = self:getMinRank()
        for stage, l in pairs(list) do
            local s = tonumber(RemoveFirstChar(stage))
            if s == self:getCurTurn() or s == (self:getCurTurn() - 1) then
                for day = (1 + prepareDayNum), (self:getCfg("fightTime") + prepareDayNum), 1 do
                    local dayKey = "d"..day
                    if l[dayKey] and l[dayKey] <= minRank then -- 有奖励
                        if flag[stage] and flag[stage][dayKey] == 1 then
                        else -- 未领取
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

function trioWarVoApi:getHistoryScore()
    return self.historyScore or 0
end

function trioWarVoApi:showTeamHandler(layerNum,teamId)
    local function sCallBack()
        G_closeAllCommonDialog()
        self:showTeamDialog(layerNum, teamId)
    end
    kingBattleVoApi:checkInit(sCallBack)
end