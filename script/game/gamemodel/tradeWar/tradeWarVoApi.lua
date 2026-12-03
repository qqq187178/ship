require "luascript/script/config/gameconfig/tradeWarCfg"

-- 贸易战（跨服战斗） api
tradeWarVoApi=
{   
    initTime = nil, -- 是否初始化
    socketInfo = nil, -- socket2的ip
    socketFlag = nil, -- socket2是否已经连接
    httpHost = nil, -- http服务器地址
    pTradeRwdType = nil, -- 单人护航选择的奖励类型
    pTradeList = nil, -- 个人护航任务列表
    usedSkinId = nil, -- 当前使用的皮肤id
    skinData = nil, -- 皮肤数据
    robList = nil, -- 可掠夺列表
    pTradeRefreshNum = nil, -- 单人护航任务刷新次数
    aTradeData = nil, -- 军团护航数据
    memberList = nil, -- 军团玩家信息列表
    leaderUid = nil, -- 列车长uid
    robNumData = nil, -- 抢夺次数数据 {剩余抢夺次数，购买次数} 注意！！第一位数据已废弃，使用新字段leftRobNum
    recordList = {}, -- 报告列表
    recordDetailTb = {}, -- 报告详情列表
    mapDataCache = {}, -- 存储地图数据，以起点、终点、开始和结束时间为key，数据为value，存储在本地文件，避免重复请求带来不同数据
    tradeLog = {}, -- 护航日志
    badBoyList = {}, -- 今日打过我的玩家列表（成功掠夺）
    otherSysTb = {}, -- 别的目标部队屏蔽数据
    rwdSortCfg = nil, -- 奖励排序配置（哈希表）
    aTradeRwData = nil, -- 当前正在军团护航的奖励数据（显示被掠夺的奖励）
    leftRobNum = 0, -- 剩余掠夺次数
    usemskin = nil, -- 地图行军皮肤
    newRewardTb = nil, -- 新奖励
}

-- 清理数据
function tradeWarVoApi:clear()
    self:removeSocket2()
    self.initTime = nil
    self.socketInfo = nil
    self.socketFlag = nil
    self.httpHost = nil
    self.pTradeRwdType = nil
    self.pTradeList = nil
    self.usedSkinId = nil  -- 当前使用的皮肤id
    self.skinData = nil
    self.robList = nil
    self.pTradeRefreshNum = nil
    self.aTradeData = nil
    self.memberList = nil
    self.leaderUid = nil
    self.robNumData = nil
    self.recordList = {}
    self.recordDetailTb = {}
    self.mapDataCache = {}
    self.tradeLog = {}
    self.badBoyList = {}
    self.otherSysTb = {}
    self.rwdSortCfg = nil
    self.aTradeRwData = nil
    self.leftRobNum = nil
    self.usemskin = nil
    self.newRewardTb = nil
end

function tradeWarVoApi:initData(data)

    if data then

        self.initTime = base.serverTime

        if data.address then
            self.socketInfo = data.address
        end

        if data.http then
            self.httpHost = data.http
        end

        if data.ptype then
            self.pTradeRwdType = data.ptype
        end

        if data.trade then
            self.pTradeList = data.trade
            self:syncPersonTradeTroops()
        end

        if data.useskin then
            self.usedSkinId = data.useskin
        end

        if data.shipskin then
            self.skinData = data.shipskin
        end

        if data.sinrnum then
            self.pTradeRefreshNum = data.sinrnum
        end
        
        if data.members then
            self.memberList = data.members
        end

        if data.brobnum then
            self.robNumData = data.brobnum
        end

        if data.refrobnum then
            self.robListRefreshNum = data.refrobnum
        end
        
        if data.attacknum then
            self.pTradeCreateNum = data.attacknum
        end

        if data.usemskin then
            self.usemskin = data.usemskin
        end
    end
end

function tradeWarVoApi:getUsemSkinId()
    if G_checkSwitchOpen("tradeWorldSkinSwitch") == false then
        return nil
    end
    return self.usemskin or self:getDefaultUsemSkinId() -- 
end

function tradeWarVoApi:getDefaultUsemSkinId()
    local shipskin = self:getCfg("shipskin")
    for k, v in pairs(shipskin) do
        if v.free == 1 and v.ws == 1 then
            return v.id
        end
    end
    return 1
end


function tradeWarVoApi:checkUsemSkin(id)
    if G_checkSwitchOpen("tradeWorldSkinSwitch") == false then
        return false
    end
    local cfg = self:getSkinCfgById(id)
    local ws = cfg.ws

    if not ws or ws == 0 then
        return false
    end

    if cfg.free == 1 then
        return true
    end

    if self.skinData and self.skinData[tostring(id)] then
        return true
    end
end


-- 请求初始化数据
function tradeWarVoApi:requestInitData(callBack,flag)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            
        end
        if callBack then
            callBack()
        end
    end
    if flag == true or self.initTime == nil then
        socketHelper:tradeWar_init(requestCallBack)
    else
        if callBack then
            callBack()
        end
    end
end

-- 请求 选择个人护航奖励模块  如果不选择，则无法生成个人护航任务
function tradeWarVoApi:requestPersonTradeSelectRwdType(callBack,idTb)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("tradeWar_pTradePrompt5"))
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tradeWar_pTradeSelectRwdType(requestCallBack,idTb)
end

-- 请求 刷新个人护航任务 0=全刷 大于0则为护航任务下标
function tradeWarVoApi:requestPersonTradeRefresh(callBack,tradeid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if tradeid ~= 0 then
                G_showTipsDialog(getlocal("alliance_successfulOperation"))
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tradeWar_pTradeRefresh(requestCallBack,tradeid)
end

-- 请求 使用皮肤
function tradeWarVoApi:requestUseSkin(callBack,skinId)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tradeWar_useSkin(requestCallBack,skinId)
end

-- 请求 刷新掠夺列表
function tradeWarVoApi:requestRefreshRobList(callBack,gems)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            playerVoApi:setGems(playerVoApi:getGems()-gems)
            if sData.data and sData.data.roblist then
                self.robList = sData.data.roblist
            end
            if sData.data and sData.data.badlist then
                self.badBoyList = sData.data.badlist
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tradeWar_refreshRobList(requestCallBack,gems)
end

-- 请求 发起个人护航任务
function tradeWarVoApi:requestCreatePersonTrade(callBack,tb)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if tb.gems then
                playerVoApi:setGems(playerVoApi:getGems()-tb.gems)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tradeWar_pTradeCreate(requestCallBack,tb)
end

-- 请求 领取个人护航奖励
function tradeWarVoApi:requestPersonTradeReward(callBack,pQueueIdx)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.reward then
                FormatItem2(sData.data.reward,true,true)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tradeWar_pTradeReward(requestCallBack,pQueueIdx)
end

-- 请求 指定列车长（发起军团护航）
function tradeWarVoApi:requestAllianceTradeCreate(callBack,trainuid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tradeWar_aTradeCreate(requestCallBack,trainuid)
end

-- 请求 列车长选择车厢奖励
function tradeWarVoApi:requestSelectBoxReward(callBack,idx,rwid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tradeWar_aTradeSelectRwd(requestCallBack,idx,rwid)
end

-- 请求 列车长设置部队
function tradeWarVoApi:requestAllianceTradeSetTroop(callBack,tb)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tradeWar_aTradeSetTroop(requestCallBack,tb)
end

-- 请求 列车车厢报名
function tradeWarVoApi:requestAllianceTradeSignUp(callBack,idx)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tradeWar_aTradeSignUp(requestCallBack,idx)
end

-- 请求 购买抢夺次数
function tradeWarVoApi:requestBuyRobNum(callBack,gems)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            playerVoApi:setGems(playerVoApi:getGems()-gems)
            self:addLeftRobNum()
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tradeWar_buyRobNum(requestCallBack,gems)
end

-- 请求 掠夺个人 设置部队
function tradeWarVoApi:requestPersonRobSetTroop(callBack,tb,parent)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        elseif sData.ret == -39028 or sData.ret == -39011 then -- 数据过期，刷新列表
            local function outTimeHandler()
                local function robListHandler()
                    G_showTipsDialog(getlocal("ac_jhsr_lb7"))
                    eventDispatcher:dispatchEvent("tradeWar.main.refresh2")
                end
                self:requestGetRobList(robListHandler)
                if parent then
                    parent:close()
                end
            end
            G_showSureSD(getlocal("tradeWar_robPrompt8"), nil, outTimeHandler)
        end
    end
    socketHelper:tradeWar_pRobSetTroop(requestCallBack,tb)
end

-- 请求 掠夺火车 设置部队
function tradeWarVoApi:requestAllianceRobSetTroop(callBack,tb,parent)
    local troop = G_clone(tb)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            troop.fleetInfo = troop.fleetinfo
            troop.aitroops = troop.at
            G_syncTroopData(G_FIGHT_TYPE_tradeWar_aRob1+troop.idx-1,troop)
            if callBack then
                callBack()
            end
        elseif sData.ret == -39028 or sData.ret == -39011 then -- 数据过期，刷新列表
            local function outTimeHandler()
                local function robListHandler()
                    G_showTipsDialog(getlocal("ac_jhsr_lb7"))
                    eventDispatcher:dispatchEvent("tradeWar.main.refresh2")
                end
                self:requestGetRobList(robListHandler)
                if parent then
                    parent:close()
                end
            end
            G_showSureSD(getlocal("tradeWar_robPrompt8"), nil, outTimeHandler)
        end
    end
    socketHelper:tradeWar_aRobSetTroop(requestCallBack,troop)
end

-- 请求 掠夺之后，通知后端发奖
function tradeWarVoApi:requestRobGotoReward(callBack,targetId)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tradeWar_robGotoReward(requestCallBack,targetId)
end

-- 请求 列车长结束备车，直接进入选座阶段
function tradeWarVoApi:requestAllianceTradePrepareOver(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tradeWar_aTradePrepareOver(requestCallBack)
end

-- 获取战报列表
function tradeWarVoApi:requestRecordListData(callBack)
    local httpUrl="http://"..self.httpHost.."/tank-server/public/index.php/kuafu/tradewar/list"
    local reqTb = {zoneid=base.curZoneID,uid=playerVoApi:getUid()}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
        print("retStr===",retStr)
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            if callBack then
                self.recordList = retData.data.list
                callBack()
            end
        end
    end
end

-- 获取战报详情
function tradeWarVoApi:requestRecordDetailData(callBack,id,round)
    local function requestHandler()
        local httpUrl="http://"..self.httpHost.."/tank-server/public/index.php/kuafu/tradewar/replay"
        local reqTb = {zoneid=base.curZoneID,id=id,round=round}
        local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
        if(retStr~="")then
            print("retStr===",retStr)
            local retData=G_Json.decode(retStr)
            if retData and retData.ret==0 then
                if retData.data.report and SizeOfTable(retData.data.report) > 0 then 
                    self:setRecordDetailData(id,round,retData.data)
                end
                if callBack then
                    callBack(retData.data)
                end
            end
        end
    end
    local data = self:getRecordDetailData(id,round)
    if data then
        if callBack then
            callBack(data)
        end
    else
        requestHandler()
    end
end

-- 设置战报已读
function tradeWarVoApi:requestRecordSetRead(callBack,id)
    local httpUrl="http://"..self.httpHost.."/tank-server/public/index.php/kuafu/tradewar/read"
    local reqTb = {zoneid=base.curZoneID,id=id}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
        print("retStr===",retStr)
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            if callBack then
                callBack()
            end
        end
    end
end

-- 请求(跨服直连) 获取掠夺列表
function tradeWarVoApi:requestGetRobList(callBack)
    local function requestHandler()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true then
                if sData.data.roblist then
                    self.robList = sData.data.roblist
                end
                if sData.data and sData.data.badlist then
                    self.badBoyList = sData.data.badlist
                end
                if sData.data and sData.data.robnum then
                    self.leftRobNum = sData.data.robnum
                end
            end
            if callBack then
                callBack()
            end
        end
        socketHelper2:tradeWar_getRobList(requestCallBack,playerVoApi:getPlayerLevel(),playerVoApi:getPlayerAid())
    end
    self:checkNeedConnectSocket2(requestHandler)
end

-- 请求(跨服直连) 获取个人护航任务信息
function tradeWarVoApi:request2GetPersonTradeInfo(callBack,params)
    local function requestHandler()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true then
                if callBack then
                    callBack(sData.data.tradewarserver.robInfo)
                end
            elseif sData.ret == -39028 then -- 数据过期，刷新列表
                local function outTimeHandler()
                    local function robListHandler()
                        G_showTipsDialog(getlocal("ac_jhsr_lb7"))
                        eventDispatcher:dispatchEvent("tradeWar.main.refresh2")
                    end
                    self:requestGetRobList(robListHandler)
                end
                G_showSureSD(getlocal("tradeWar_robPrompt6"), nil, outTimeHandler)
            end
        end
        socketHelper2:tradeWar_getPersonTradeInfo(requestCallBack,params)
    end
    self:checkNeedConnectSocket2(requestHandler)
end

-- 请求(跨服直连) 获取军团护航任务信息
function tradeWarVoApi:request2GetAllianceTradeInfo(callBack,params)
    local function requestHandler()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true then
                if callBack then
                    callBack(sData.data.tradewarserver.trainInfo)
                end
            elseif sData.ret == -39028 then -- 数据过期，刷新列表
                local function outTimeHandler()
                    local function robListHandler()
                        G_showTipsDialog(getlocal("ac_jhsr_lb7"))
                        eventDispatcher:dispatchEvent("tradeWar.main.refresh2")
                    end
                    self:requestGetRobList(robListHandler)
                end
                G_showSureSD(getlocal("tradeWar_robPrompt6"), nil, outTimeHandler)
            end
        end
        socketHelper2:tradeWar_getAllianceTradeInfo(requestCallBack,params)
    end
    self:checkNeedConnectSocket2(requestHandler)
end

-- 请求(跨服直连) 获取贸易地图数据
function tradeWarVoApi:request2GetMapData(callBack,x1,x2,y1,y2)
    local function requestHandler()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true then
                if callBack then
                    callBack(sData.data.tradewarserver.warmap)
                end
            end
        end
        socketHelper2:tradeWar_getMapData(requestCallBack,x1,x2,y1,y2)
    end
    self:checkNeedConnectSocket2(requestHandler)
end

-- 请求(跨服直连) 获取贸易地图数据
function tradeWarVoApi:request2GetMapDataNew(callBack,rob,flag,user,skinType)
    local function requestHandler()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true then
                if callBack then
                    callBack(sData.data)
                end
            end
        end
        socketHelper2:tradeWar_getMapDataNew(requestCallBack,rob,flag,user,skinType)
    end
    self:checkNeedConnectSocket2(requestHandler)
end

-- 请求(跨服直连) 掠夺战斗
function tradeWarVoApi:request2RobBattle(callBack,targetId,isAlliance)
    local function requestHandler()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true then
                if sData.data.robnum then
                    self.leftRobNum = sData.data.robnum
                end
                if callBack then
                    callBack(sData.data.tradewarserver)
                end
            elseif sData.ret == -39028 or sData.ret == -39011 then -- 数据过期，刷新列表
                local function outTimeHandler()
                    local function robListHandler()
                        G_showTipsDialog(getlocal("ac_jhsr_lb7"))
                        eventDispatcher:dispatchEvent("tradeWar.main.refresh2")
                    end
                    self:requestGetRobList(robListHandler)
                    if callBack then
                        callBack(nil)
                    end
                end
                G_showSureSD(getlocal("tradeWar_robPrompt8"), nil, outTimeHandler)
            end
        end
        if isAlliance == true then
            socketHelper2:tradeWar_aBattle(requestCallBack,targetId)
        else
            socketHelper2:tradeWar_pBattle(requestCallBack,targetId)
        end
    end
    self:checkNeedConnectSocket2(requestHandler)
end

-- 请求(跨服直连) 获取本人的护航日志
-- isTarget:是否请求目标的日志
function tradeWarVoApi:request2GetTradeLog(callBack,rob)
    local function requestHandler()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true then
                if sData.data.tradewarserver.logs then
                    if rob ~= nil then
                        if callBack and sData.data.tradewarserver.logs[1] then
                            callBack(sData.data.tradewarserver.logs[1])
                        end
                        do return end
                    end
                    self.tradeLog = sData.data.tradewarserver.logs
                end
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper2:tradeWar_tradeLog(requestCallBack,rob)
    end
    self:checkNeedConnectSocket2(requestHandler)
end

-- 请求(跨服直连) 获取部队信息
function tradeWarVoApi:request2GetPersonTroopInfo(callBack,rob)
    local function requestHandler()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true then
                if sData.data.tradewarserver.robInfo.trade.tinfo then
                    local tmp = sData.data.tradewarserver.robInfo.trade.tinfo
                    tmp.sys = sData.data.tradewarserver.robInfo.trade.sys
                    self:setDisplayTroopData(1, tmp)
                end
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper2:tradeWar_pTroopInfo(requestCallBack,rob)
    end
    self:checkNeedConnectSocket2(requestHandler)
end

-- 主界面
-- tabIdx = 1:护航 2:掠夺
-- showType = （护航） 1:个人 2:军团
function tradeWarVoApi:showMainDialog(layerNum,tabIdx,showType)
    if self:checkOpenLv()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_unlockTip",{getlocal("tradeWar_title"),self:getOpenLv()}),28)
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarMainDialog"
        local td=tradeWarMainDialog:new(tabIdx,showType)
        local tabs={getlocal("tradeWar_trade"),getlocal("help4_t3_t3")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabs,nil,nil,getlocal("tradeWar_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestInitData(showDialog,true)
end

-- 选择个人护航奖励类型 小界面
function tradeWarVoApi:showSelectPersonTradeRwdSD(layerNum,parent,cb)
    require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarSelectTradeRwdSD"
    local td = tradeWarSelectTradeRwdSD:new()
    local staticRwdTb = FormatItem(self:getCfg("static"),nil,true)
    local dataList = self:getPersonTradeCanSelectRwdType()
    local height = 50+40+10+90+math.ceil(#dataList/4)*140+200+10+130+10
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("tradeWar_tradeSelectRwd"), width = 540, height = height, noTouch = true, closeCallBack = cb, dataList = dataList}
    td:init(initData)
end

-- 报告
function tradeWarVoApi:showReportDialog(layerNum,tabIdx)
    require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarReportDialog"
    local td=tradeWarReportDialog:new(tabIdx)
    local tabs={getlocal("tradeWar_reportTitle1"),getlocal("tradeWar_reportTitle2")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabs,nil,nil,getlocal("email_report"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 显示护航信息小界面
function tradeWarVoApi:showTradeInfoSD(layerNum,parent,data,isRob)
    local function showDialog(tradeData)
        require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarTradeInfoSD"
        local td = tradeWarTradeInfoSD:new()
        local initData = {layerNum = layerNum, parent=parent, titleStr=getlocal("tradeWar_tradeRwdTitle"), tradeData=tradeData, bkg="tradeWar_infoBg.png", bkgRect=CCRect(0, 190, 551, 1), isRob=isRob}
        td:init(initData)
    end
    if data.slot or (data.bs and data.bs > 0) then -- 掠夺目标或者自己已经出发的护航任务，才需要拉跨服数据
        local function cb(cbData)
            if isRob ~= true then
                cbData.utype = 1
            end
            showDialog(cbData)
        end
        self:getTradeInfoData(cb,data)
    else
        showDialog(data)
    end
end

-- 显示军团护航结算小界面
function tradeWarVoApi:showAllianceRobResultSD(layerNum,parent,resultData)
    require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarAllianceRobResultSD"
    local td = tradeWarAllianceRobResultSD:new()
    local initData = {layerNum = layerNum, parent=parent, width=540, height=580, resultData=resultData, bkg="BlackBg.png", bkgRect=CCRect(2, 2, 1, 1), noTouch=true}
    td:init(initData)
end

function tradeWarVoApi:getTradeInfoData(cb,data)
    local function dataCallBack(cbData)
        cbData.slot = data.slot or data.pQueueIdx
        cbData.pQueueIdx = data.pQueueIdx
        cbData.utype = data.utype
        if cbData.nickname == nil then
            cbData.nickname = data.name
        end
        cb(cbData)
    end

    local params = {}
    params.zid = data.serverId or base.curZoneID
    params.bs = data.endTime or data.bs
    if data.isBig == true then
        params.aid = data.uid
        self:request2GetAllianceTradeInfo(dataCallBack, params)
    else
        params.uid = data.uid or playerVoApi:getUid()
        params.slot = data.slot or data.pQueueIdx
        params.utype = data.utype or 1
        self:request2GetPersonTradeInfo(dataCallBack, params)
    end
end

-- 护航状态详情
function tradeWarVoApi:showTradeDetailDialog(layerNum,tradeData,userData)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarTradeDetailDialog"
        local td=tradeWarTradeDetailDialog:new(tradeData,userData)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("tradeWar_tradeDetail"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 个人任务设置部队 tType: 1=护航 2=掠夺 3=查看剩余部队
function tradeWarVoApi:showPersonSetTroopDialog(layerNum,tType,tradeData)
    if tType == 2 and self:getLeftRobNum() <= 0 then
        G_showTipsDialog(getlocal("tradeWar_robPrompt4"))
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarPersonSetTroopDialog"
        local td=tradeWarPersonSetTroopDialog:new(tType,tradeData)
        local titleStr = tType == 3 and getlocal("narrowBattle_troopInfo") or getlocal("ac_hglx_lb3")
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,titleStr,nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
    -- self:requestInitData(showDialog,true)
end

-- 选择军团护航奖励配置 小界面  boxIdx: 1=列车长 2~5=4节珍贵车厢
function tradeWarVoApi:showSelectTrainRwdSD(layerNum,parent,cb,boxIdx)
    if self:checkLeaderIsSelected(playerVoApi:getUid()) == false then
        G_showTipsDialog(getlocal("tradeWar_aTradePrompt2"))
        do return end
    end
    require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarSelectTrainRwdSD"
    local td = tradeWarSelectTrainRwdSD:new()
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("tradeWar_trainSelectRwd"), width = 540, height = 500, noTouch = true, operateCallBack = cb, boxIdx = boxIdx}
    td:init(initData)
end

-- 军团护航列车升级小界面
function tradeWarVoApi:showTrainUpgradeSD(layerNum,parent,cb)
    if self:checkTrainIsUpgrade() == true then
        do return end
    end
    if self:checkLeaderIsSelected(playerVoApi:getUid()) == false then
        G_showTipsDialog(getlocal("tradeWar_aTradePrompt2"))
        do return end
    end
    require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarTrainUpgradeSD"
    local td = tradeWarTrainUpgradeSD:new()
    local initData = {layerNum = layerNum, parent=parent, width = 640, height = 574, closeCallBack = cb, bkg="newUI_bkg6.png", bkgRect=CCRect(13, 13, 2, 2), noTouch=true}
    td:init(initData)
end

-- 设置部队屏蔽系统小界面
function tradeWarVoApi:showForbidSystemSD(layerNum,parent,cb,tradeData,oldSelectTb,onlyShow)
    require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarForbidSystemSD"
    local td = tradeWarForbidSystemSD:new()
    local initData = {layerNum = layerNum, parent=parent, width = 362, closeCallBack = cb, bkg="newUI_bkg6.png", bkgRect=CCRect(13, 13, 2, 2), tradeData=tradeData, oldSelectTb=oldSelectTb, onlyShow=onlyShow}
    td:init(initData)
end

-- 指定列车长
function tradeWarVoApi:showSelectLeaderSD(layerNum,parent,cb)
    if allianceVoApi:getSelfAlliance() == nil then
        do return end
    end
    if allianceVoApi:checkIsAllianceManager() == false then
        G_showTipsDialog(getlocal("bestMixer_allot_prompt"))
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarSelectLeaderSD"
        local td = tradeWarSelectLeaderSD:new()
        local initData = {layerNum = layerNum, parent=parent, width = 540, height = 530, closeCallBack = cb, titleStr = getlocal("tradeWar_aTradeSelectLeader")}
        td:init(initData)
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            showDialog()
        end
    end
    socketHelper:tradeWar_getMemberList(requestCallBack)
end

-- 军团任务设置部队 tType: 1=护航 2=掠夺 3=查看剩余部队
function tradeWarVoApi:showAllianceSetTroopDialog(layerNum,tType,troopIdx,tradeData)
    if tType == 1 and self:checkLeaderIsSelected(playerVoApi:getUid()) == false then
        G_showTipsDialog(getlocal("tradeWar_aTradePrompt2"))
        do return end
    end
    local function showDialog()
        if tType == 1 then -- 同步部队数据
            self:initAllianceTradeTroopData()
        end
        require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarAllianceSetTroopDialog"
        if tType == 2 then
            troopIdx = 4
        end
        local td=tradeWarAllianceSetTroopDialog:new(tType,troopIdx,tradeData)
        local tabs = {getlocal("world_war_sub_title22"),getlocal("world_war_sub_title23"),getlocal("world_war_sub_title24")}
        if tType == 2 then
            table.insert(tabs,getlocal("world_war_sub_title21"))
        end
        local titleStr = tType == 3 and getlocal("narrowBattle_troopInfo") or getlocal("ac_hglx_lb3")
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabs,nil,nil,titleStr,nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
    -- self:requestInitData(showDialog,true)
end

-- 进入贸易地图
function tradeWarVoApi:showTradeMapDialog(layerNum,tradeData)
    local data = tradeData.trade ~= nil and tradeData.trade or tradeData
    local sPos, ePos = ccp(data.coord[1].x, data.coord[1].y), ccp(data.coord[2].x, data.coord[2].y)
    local st, et = data.st, data.bs
    local targetData = {sPos=sPos, ePos=ePos, st=st, et=et, tradeData=tradeData}

    local function showDialog(mapData)
        
        if mapData ~= nil then
            -- mapData : 后端返回的真实玩家数据，前端自己随机生成虚拟的行军路线，只为了展示玩家的皮肤
            self:setMapData(targetData, mapData)
        end

        require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarTradeMapDialog"
        local td=tradeWarTradeMapDialog:new(targetData)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,nil,nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end

    local params = {}
    params.zid = tradeData.zid
    params.bs = tradeData.trade.bs
    params.slot = tradeData.slot
    params.utype = data.utype
    params.aid = tradeData.aid
    params.uid = tradeData.uid

    local user = {zid=base.curZoneID, level=playerVoApi:getPlayerLevel(), uid=playerVoApi:getUid()}
    local skinId = tradeData.trade.skin
    local skinCfg = self:getSkinCfgById(skinId)
    local mapData = self:getMapData(targetData)
    if mapData == nil then
        self:request2GetMapDataNew(showDialog, params, 1, user, skinCfg.skinBgType)
    else
        showDialog()
    end
end

function tradeWarVoApi:getCfg(key)
    if key then
        return tradeWarCfg[key]
    else
        return tradeWarCfg
    end
end

-- 系统开启等级
function tradeWarVoApi:getOpenLv()
    return tradeWarVoApi:getCfg("levelLimit")
end

function tradeWarVoApi:checkOpenLv()
    return playerVoApi:getPlayerLevel() >= self:getOpenLv()
end

-- 检查开关
function tradeWarVoApi:checkSwitch()
    return G_checkSwitchOpen("tradeWarSwitch")
end

function tradeWarVoApi:checkOpen()
    if self:checkSwitch() == true and self:checkOpenLv() == true then
        return true
    else
        return false
    end
end

-- 个人护航次数上线
function tradeWarVoApi:getPersonTradeMaxNum()
    return self:getCfg("limseize")
end

function tradeWarVoApi:getPersonTradeSelectRwdType()
    return self.pTradeRwdType or {}
end

-- 是否已选择个人护航的奖励类型
function tradeWarVoApi:checkSelectPersonTradeRwdType()
    local data = self:getPersonTradeSelectRwdType()
    if data and #data > 0 then
        return true
    end
    return false
end

-- 个人护航任务状态 0=未开始 1=进行中 2=已完成未领奖
function tradeWarVoApi:getPersonTradeQueueStatus(pQueueIdx)
    local status, leftTime = 0, 0
    local data = self:getPersonTradeData(pQueueIdx)
    if data then
        if data.st and data.bs then
            status = 1
            leftTime = data.bs - base.serverTime
            if leftTime <= 0 then
                status = 2
                leftTime = 0
            end
        end
    end
    return status, leftTime
end

function tradeWarVoApi:getPersonTradeQueueStatusStr(pQueueIdx)
    local bRet = ""
    local status, leftTime = self:getPersonTradeQueueStatus(pQueueIdx)
    if status == 0 then
        if self:checkIsTradeTime() == true then
            bRet = getlocal("tradeWar_pTradeNotStart")
        else
            bRet = getlocal("tradeWar_tradeStop")
        end
    elseif status == 1 then
        bRet = GetTimeStrForFleetSlot(leftTime)
    elseif status == 2 then
        bRet = getlocal("taskCompleted")
    end
    return bRet
end

function tradeWarVoApi:getUseSkinId()
    return self.usedSkinId or 1
end

function tradeWarVoApi:getSkinCfgById(id)
    return self:getCfg("shipskin")[id]
end

function tradeWarVoApi:getSkinDataById(id)
    local cfg = self:getSkinCfgById(id)
    if cfg.free == 1 then
        return 0
    end
    if self.skinData and self.skinData[tostring(id)] then
        return self.skinData[tostring(id)]
    end
end

function tradeWarVoApi:getUseSkinAtt()
    local skinId = sefl:getUseSkinId()
    if skinId then
        local skinCfg = self:getSkinCfgById(skinId)
        local statusCd = self:getSkinDataById(skinId)
        if skinCfg and statusCd then
            if statusCd == 0 or (statusCd > 0 and skinCfg.useAttExist and skinCfg.useAttExist == 1) then
                return skinCfg.attUp1, skinCfg.shipType1
            end
        end
    end
    return nil
end

-- 返回护航皮肤类型 1=大海  2=陆地
function tradeWarVoApi:getTradeSkinType(skinId)
    if skinId then
        local cfg = self:getSkinCfgById(skinId)
        if cfg then
            return cfg.skinBgType
        end
    end
    return 1
end

function tradeWarVoApi:getMyTradeSkinType()
    return self:getTradeSkinType(self:getUseSkinId())
end

function tradeWarVoApi:getSkinPicByCfgId(skinId)
    return self:getSkinCfgById(skinId).pic
end

-- 小船小车皮肤展示（仅UI层使用）
function tradeWarVoApi:getSkinSpByCfgId(skinId)

    skinId = tonumber(skinId)
    local cfg = self:getSkinCfgById(skinId)
    local plistTb = {}
    local plistName = "public/tradeWar/tradeWarSkinUi/tradeWarSkinImageUi_"..skinId
    G_ap(plistName)
    table.insert(plistTb, plistName)
    if skinId==6 then
        local plistName2 = "public/tradeWar/tradeWarSkinUi/tradeWarSkinImageUi_6b"
        table.insert(plistTb, plistName2)
    end

    local sp = CCSprite:createWithSpriteFrameName(cfg.pic)

    if skinId == 3 then
        G_addSp(sp, getCenterPoint(sp), "tradeWar_skin3_ui0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        G_addOneEff(sp, getCenterPoint(sp), 13, "tradeWar_skin3_ui1_", {delay = 0.1, scale = 1, childNum=1, isblend=false})
        G_addOneEff(sp, getCenterPoint(sp), 13, "tradeWar_skin3_ui2_", {delay = 0.1, scale = 1, childNum=1, isblend=false})
    elseif skinId == 4 then
        G_addSp(sp, getCenterPoint(sp), "tradeWar_skin_4.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        G_addOneEff(sp, getCenterPoint(sp), 13, "tradeWar_skin4_ui", {delay = 0.1, scale = 1, childNum=1, isblend=false})
    elseif skinId == 5 then
        sp:setOpacity(0)
        G_addOneEff(sp, ccp(415,640 - 285), 8, "tradeWar_skin5_tw_", {rotation = 60,delay = 0.1, scale = 1.2,isblend=false})
        G_addOneEff(sp, getCenterPoint(sp), 8, "tradeWar_skin5_ui", {delay = 0.1, scale = 1, childNum=1, isblend=false})
        G_addOneEff(sp, ccp(372,640 - 180), 8, "tradeWar_skin5_lizi_", {delay = 0.1, scale = 1, childNum=1, isblend=false})
    elseif skinId == 6 then
        sp:setOpacity(0)
        G_addOneEff(sp, ccp(320,640 - 345+120), 10, "tradeWar_skin6_star_", {delay = 0.1, scale = 1,isblend=false})
        local shipSp = G_addOneEff(sp, ccp(315, 640 - 388+120), 16, "tradeWar_skin6_ui", {delay = 0.2, scale = 1, childNum=1, isblend=false})
        local glowSp = G_addOneEff(sp, ccp(315,640 - 388+120), 10, "tradeWar_skin6_glow_", {delay = 0.1, scale = 1, childNum=1, isblend=false})

        local ccMoveBy1=CCMoveBy:create(0.5,ccp(0,-2))
        local ccMoveBy2=CCMoveBy:create(0.5,ccp(0,2))
        local acArr1 = CCArray:create()
        acArr1:addObject(ccMoveBy1)
        acArr1:addObject(ccMoveBy2)
        shipSp:runAction(CCRepeatForever:create(CCSequence:create(acArr1)))

        local ccMoveBy1=CCMoveBy:create(0.5,ccp(0,-2))
        local ccMoveBy2=CCMoveBy:create(0.5,ccp(0,2))
        local acArr1 = CCArray:create()
        acArr1:addObject(ccMoveBy1)
        acArr1:addObject(ccMoveBy2)
        glowSp:runAction(CCRepeatForever:create(CCSequence:create(acArr1)))
    elseif skinId == 7 then
        sp:setOpacity(0)
        G_addOneEff(sp, ccp(320,451), 10, "tradeWar_skin7_bw_", {delay = 0.1, scale = 1, childNum=1, isblend=false, anchorCcp=ccp(0.5, 402/640)})
        local shipSp = G_addOneEff(sp, ccp(332,520), 10, "tradeWar_skin7_ui", {delay = 0.1, scale = 1, childNum=1, isblend=false, anchorCcp=ccp(0.5, 402/640)})

        local ccRotate1 = CCRotateBy:create(0.5, 0.5)
        local ccMoveBy1=CCMoveBy:create(0.5,ccp(0,-2))
        local ccRotate2 = CCRotateBy:create(0.5, -0.5)
        local ccMoveBy2=CCMoveBy:create(0.5,ccp(0,2))

        local acArr1 = CCArray:create()
        acArr1:addObject(ccRotate1)
        acArr1:addObject(ccMoveBy1)
        acArr1:addObject(ccRotate2)
        acArr1:addObject(ccMoveBy2)
        shipSp:runAction(CCRepeatForever:create(CCSequence:create(acArr1)))
    elseif skinId == 8 then
        sp:setOpacity(0)
        local shipSp = G_addOneEff(sp, getCenterPoint(sp), 10, "tradeWar_skin8_ui", {delay = 0.1, scale = 1, childNum=1, isblend=false, anchorCcp=ccp(0.5, 0.5)})
    elseif skinId == 9 then
        sp:setOpacity(0)
        local shipSp = G_addOneEff(sp, getCenterPoint(sp), 10, "tradeWar_skin9_ui", {delay = 0.1, scale = 1, childNum=1, isblend=false, anchorCcp=ccp(0.5, 0.5)})
    elseif skinId == 10 then
        sp:setOpacity(0)
        local shipSp = G_addOneEff(sp, getCenterPoint(sp), 10, "tradeWar_skin10_ui", {delay = 0.1, scale = 1, childNum=1, isblend=false, anchorCcp=ccp(0.5, 0.5)})
    elseif skinId == 11 then
        sp:runAction(G_getImageSequenceAnimate("tradeWar_skin11_ui", 1, 10, 0.1, true))
    elseif skinId == 12 then
        sp:runAction(G_getImageSequenceAnimate("tradeWar_skin12_ui", 1, 10, 0.1, true))
    elseif skinId == 13 then
        sp:runAction(G_getImageSequenceAnimate("tradeWar_skin13_ui", 1, 10, 0.1, true))
    elseif skinId == 14 then
        sp:runAction(G_getImageSequenceAnimate("tradeWar_skin14_ui", 1, 10, 0.1, true))
    elseif skinId == 15 then
        sp:runAction(G_getImageSequenceAnimate("tradeWar_skin15_ui", 1, 10, 0.1, true))
        local moveBy = CCMoveBy:create(1.2,ccp(0,6))
        sp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(moveBy,moveBy:reverse())))
    elseif skinId == 16 then
        sp:runAction(G_getImageSequenceAnimate("tradeWar_skin16_ui", 1, 8, 0.1, true))
    end

    return sp, plistTb
end

function tradeWarVoApi:getTroopsAdd()
    local troopsAdd = 0
    local attUpForAll,spAttUpAll = self:getTotalAtt()
    if spAttUpAll and spAttUpAll.add then
        troopsAdd = spAttUpAll.add
    end
    return troopsAdd
end

function tradeWarVoApi:getTotalAtt()
    local attUpForAll = {}
    local spAttUpAll = {}
    if self.skinData then
        for k,v in pairs(self.skinData) do
            if v and v == 0 then
                local skinCfg = self:getSkinCfgById(tonumber(k))
                if skinCfg then
                    if skinCfg.attUp2 then
                        for k2,v2 in pairs(skinCfg.attUp2) do
                            if attUpForAll[k2] == nil then
                                attUpForAll[k2] = v2
                            else
                                attUpForAll[k2] = attUpForAll[k2] + v2
                            end
                        end
                    end

                    -- if skinCfg.spAttUp2 then
                    --     for k2,v2 in pairs(skinCfg.spAttUp2) do
                    --         if spAttUpAll[k2] == nil then
                    --             spAttUpAll[k2] = v2
                    --         else
                    --             spAttUpAll[k2] = spAttUpAll[k2] + v2
                    --         end
                    --     end
                    -- end
                end
            end
        end
    end
    return attUpForAll,spAttUpAll
end

function tradeWarVoApi:getTotalBuffDescStr()
    local descTb = {}
    local attUpForAll,spAttUpAll = self:getTotalAtt()
    if attUpForAll then
        for k,v in pairs(attUpForAll) do
            local strTb = G_getBuffDesc(k,v,true)
            if strTb and SizeOfTable(strTb) > 0 then
                table.insert(descTb,{strTb[1].."+"..strTb[2]})
            end
        end
    end
    if spAttUpAll then
        for k,v in pairs(spAttUpAll) do
            local strTb = G_getBuffDesc(k,v,true)
            if strTb and SizeOfTable(strTb) > 0 then
                table.insert(descTb,{strTb[1].."+"..strTb[2]})
            end
        end
    end
    return descTb
end

function tradeWarVoApi:getBuffValueByKey(buffName)
    local buffValue = 0
    local attUpForAll,spAttUpAll = self:getTotalAtt()
    if spAttUpAll and spAttUpAll[buffName] then
        buffValue = spAttUpAll[buffName]
    end
    return buffValue
end


function tradeWarVoApi:getTotalBaseAtt(tankType)
    local attUpForAll,spAttUpAll = self:getTotalAtt()
    local useAtt,useShipType = self:getUseSkinAtt()
    if useAtt then
        local useActive = true
        if useShipType then
            useActive = false
            for k,v in pairs(useShipType) do
                if v == tonumber(tankType) then
                    useActive = true
                    break
                end
            end
        end
        for k,v in pairs(useAtt) do
            if attUpForAll[k] then
                attUpForAll[k] = attUpForAll[k] + v
            else
                attUpForAll[k] = v
            end
        end
    end
    return attUpForAll
end

function tradeWarVoApi:getShowSkinIndexTb()
    local skinTb = {1, 2}--0代表默认皮肤
    local skinCfgList = self:getCfg("shipskin")
    if skinCfgList then
        for i = 3, #skinCfgList, 1 do
            local v = skinCfgList[i]
            if v.areaShow == 0 or (G_isZhCNorZhTW() == false and v.areaShow == 2) or (G_isZhCNorZhTW() == true and v.areaShow == 1) then
                if v.id and v.isShow == 1 then
                    table.insert(skinTb, 3, v.id)
                end
            end
        end
    end
    return skinTb
end

function tradeWarVoApi:getSkinDayCfg(skinId,dayIndex)
    if skinId and dayIndex and skinId > 0 and dayIndex > 0 then
        local skinCfg = self:getSkinCfgById(skinId)
        if skinCfg and skinCfg.days and dayIndex <= SizeOfTable(skinCfg.days) then
            return skinCfg.days[dayIndex]
        end
    end
    return nil
end

--获得某皮肤的使用属性
-- 使用属性包含shipType1、attUp1两个字段，当当前皮肤生效（永久型的被选中，或限时皮肤生效且useAttExist=1），则相应shipType1的船类型（如果没有shipType1字段则表示对所有舰船生效）战斗时将增加attUp1相应的属性。
function tradeWarVoApi:getUseAtt(skinId,day)
    if skinId and day then
        local skinCfg = self:getSkinCfgById(skinId)
        if skinCfg then
            if day == 0 or (day > 0 and skinCfg.useAttExist and skinCfg.useAttExist == 1) then
                return skinCfg.attUp1, skinCfg.shipType1, skinCfg.spAttUp1
            end
        end
    end
    return nil
end

--获得某皮肤的拥有属性
-- 拥有属性包含shipType2、attUp2、spAttUp三个字段，
-- 当玩家获得永久皮肤时即生效，
-- 对于shipType2的船类型（如果没有shipType2字段则表示对所有舰船生效）直接加上相应的attUp2相应的属性（注意与使用属性的区别，这个是类似养成线一样累加加上。）另外如果有spAttUp则相应增加数值。
function tradeWarVoApi:getOwnAtt(skinId,day)
    if skinId and day and day == 0 then
        local skinCfg = self:getSkinCfgById(skinId)
        if skinCfg then
            return skinCfg.attUp2, skinCfg.shipType2, skinCfg.spAttUp2
        end
    end
    return nil
end

-- 获取抢夺战报列表
function tradeWarVoApi:getRobReportList()
    return self.recordList
end

-- 获取运送报告列表
function tradeWarVoApi:getTradeReportList()
    return self.tradeLog
end

-- 设置其他人部队信息，troopIdx=1时，代表单人部队或者三支部队的第一支
function tradeWarVoApi:setDisplayTroopData(troopIdx,tmpTroop)
    local tmpMap = {G_FIGHT_TYPE_tradeWar_other1,G_FIGHT_TYPE_tradeWar_other2,G_FIGHT_TYPE_tradeWar_other3}
    local troopType = tmpMap[troopIdx]
    self.otherSysTb[tostring(troopType)] = tmpTroop.sys
    G_syncTroopData(troopType,tmpTroop or {},true)
end

function tradeWarVoApi:getOtherSysTb(troopType)
    return self.otherSysTb[tostring(troopType)]
end

-- 选择个人护航奖励类型
function tradeWarVoApi:getPersonTradeCanSelectRwdType()
    local tb = {}
    local cfg = self:getCfg("type")
    for k, v in pairs(cfg) do
        local needLv = self:getCfg("tylv")[k]
        if playerVoApi:getPlayerLevel() >= needLv then
            table.insert(tb, v)
        end
    end
    return tb
end

-- 是否可以修改个人护航奖励类型（有正在护航的任务不行）
function tradeWarVoApi:checkCanChangePersonTradeRwdType()
    return true
end

-- 是否可以发起护航任务（8点到23点）
function tradeWarVoApi:checkIsTradeTime()
    local zeroTime = G_getWeeTs(base.serverTime)
    local sHour, eHour = self:getCfg("sinclose")[2], self:getCfg("sinclose")[1]
    local st = zeroTime + sHour * 3600
    local et = zeroTime + eHour * 3600
    if base.serverTime >= st and base.serverTime < et then
        return true
    else
        return false
    end
end

function tradeWarVoApi:getPersonTradeList()
    return self.pTradeList
end

function tradeWarVoApi:getPersonTradeData(pQueueIdx)
    local tb = self:getPersonTradeList()
    if tb and tb[pQueueIdx] then
        local vo = tb[pQueueIdx]
        vo.pQueueIdx = pQueueIdx
        return vo
    end
end

function tradeWarVoApi:getPersonTradeCfg(tid)
    return self:getCfg("taskList")[tid]
end

-- 军团护航今日剩余次数
function tradeWarVoApi:getAllianceTradeLeftNum()
    local maxNum = self:getCfg("fanum")
    local completeNum = 0
    local aTradeData = self:getAllianceTradeData()
    if aTradeData and aTradeData.fanum then
        completeNum = aTradeData.fanum
    end
    local leftNum = maxNum - completeNum
    if leftNum < 0 then
        leftNum = 0
    end
    return leftNum
end

-- 获取军团护航列车长的信息
function tradeWarVoApi:getCurSelectLeaderInfo()
    local info = self:getBoxUserInfo(1)
    if info then
        return info
    end
    local selectUid = self:getTrainLeaderUid()
    if selectUid ~= nil then
        local list = self:getAllianceMemberList()
        for k, v in pairs(list) do
            if G_checkIsSameNumber(v[1], selectUid) then
                local vo = {}
                vo[1] = v[1]
                vo[2] = v[2]
                vo[3] = v[5]
                vo[4] = v[6]
                vo[5] = v[7]
                vo[6] = v[4]
                vo[7] = v[3]
                return vo
            end
        end
    end
end

-- 获取此节车厢的用户信息
function tradeWarVoApi:getBoxUserInfo(boxIdx)
    local aTradeData = self:getAllianceTradeData()
    if aTradeData and aTradeData.trade and aTradeData.trade.userList then
        if aTradeData.trade.userList[boxIdx] and aTradeData.trade.userList[boxIdx][1] then
            return aTradeData.trade.userList[boxIdx][1]
        end
    end
end

-- 获取我选择的车厢id
function tradeWarVoApi:getMySelectBoxIdx()
    local tradeData = self:getAllianceTradeData()
    if tradeData and tradeData.apply then
        for k, v in pairs(tradeData.apply) do
            for kk, vv in pairs(v) do
                if G_checkIsSameNumber(vv[1], playerVoApi:getUid()) == true then
                    return k
                end
            end
        end
    end
end

function tradeWarVoApi:getTrainBoxSignNum(boxId)
    local bRet = 0
    local tradeData = self:getAllianceTradeData()
    if tradeData and tradeData.apply and tradeData.apply[boxId] then
        bRet = #tradeData.apply[boxId]
    end
    return bRet
end

-- 军团列车护航任务是否升级
function tradeWarVoApi:checkTrainIsUpgrade()
    local aTradeData = self:getAllianceTradeData()
    if aTradeData and aTradeData.trade and aTradeData.trade.zg == 1 then
        return true
    else
        return false
    end
end

-- 军团列车护航的车厢配置
function tradeWarVoApi:getTrainCfg(boxIdx)
    return self:getCfg("fastcar")[boxIdx]
end

-- 军团列车护航的车厢奖励列表
function tradeWarVoApi:getTrainBoxRewardList(boxIdx)
    local boxCfg = self:getTrainCfg(boxIdx)
    local poolKey = boxCfg.choose
    if self:checkTrainIsUpgrade() == true then
        poolKey = boxCfg.chooseup
        if acBjhhVoApi and acBjhhVoApi:isOpen() == true then
            poolKey = boxCfg.acchooseup
        end
    end
    local bRet = {}
    local rwdPool = self:getCfg(poolKey)
    if rwdPool then
        bRet = FormatItem(rwdPool, nil, true)
    end
    return bRet
end

function tradeWarVoApi:getTrainBoxSelectRwdIdx(boxIdx)
    local bRet = nil
    local aTradeData = self:getAllianceTradeData()
    if aTradeData and aTradeData.trade and aTradeData.trade.rw then
        if aTradeData.trade.rw[boxIdx] and aTradeData.trade.rw[boxIdx].rwid then
            bRet = aTradeData.trade.rw[boxIdx].rwid
        end
    end
    return bRet
end

function tradeWarVoApi:getTrainBoxSelectRwdTb(boxIdx)
    local selectTb = self:getTrainBoxSelectRwdIdx(boxIdx)
    if selectTb then
        local bRet = {}
        local boxCfg = self:getTrainCfg(boxIdx)
        local poolKey = boxCfg.choose
        if self:checkTrainIsUpgrade() == true then
            poolKey = boxCfg.chooseup
            if acBjhhVoApi and acBjhhVoApi:isOpen() == true then
                poolKey = boxCfg.acchooseup
            end
        end
        local tmp = self:getCfg(poolKey)
        if tmp then
            local tb = FormatItem(tmp, nil, true)
            for k, v in pairs(selectTb) do
                local item = tb[v]
                if item then
                    if self:checkAllianceTradeReawrdIsRobed(boxIdx,k) == true then
                        item.robFlag = true
                    end
                    table.insert(bRet, item)
                end
            end
        end
        return bRet
    end
end

function tradeWarVoApi:checkNeedConnectSocket2(callBack)
    if self.socketFlag == true then
        if callBack then
            callBack()
        end
    else
        require "luascript/script/netapi/socketHelper2"
		local function connectHandler(...)
			print("贸易战 成功连接socket2!")
			self.socketFlag = true
			if callBack then
                callBack()
            end
		end
		socketHelper2:socketConnect(self.socketInfo[1],self.socketInfo[2],connectHandler)
    end
end

-- 退出该功能，断开socket2连接
function tradeWarVoApi:removeSocket2()
    if self.socketFlag == true then
        self.socketFlag = nil
        require "luascript/script/netapi/socketHelper2"
        socketHelper2:disConnect()
        socketHelper2:dispose()
    end
end

function tradeWarVoApi:getRobList()
    return self.robList
end

-- 获取掠夺列表的刷新次数
function tradeWarVoApi:getRobListRefreshNum()
    return self.robListRefreshNum
end

-- 增加掠夺列表的刷新次数
function tradeWarVoApi:addRobListRefreshNum()
    self.robListRefreshNum = self.robListRefreshNum + 1
end

function tradeWarVoApi:getPersonTradeRefreshNum(taskIdx)
    local bRet = 0
    if self.pTradeRefreshNum and self.pTradeRefreshNum[taskIdx] then
        bRet = self.pTradeRefreshNum[taskIdx]
    end
    return bRet
end

-- 获取军团护航任务状态 0=选列车长阶段(未开始) 1=列车长备车 2=团员选车厢 3=已出发 4=已结束 5=停航期（只有当天任务没做才显示）
function tradeWarVoApi:getAllianceTradeStatus()
    local bRet = 0
    local leftTime = 0
    local aTradeData = self:getAllianceTradeData()
    if aTradeData and aTradeData.trade then
        local data = aTradeData.trade
        if data.bc and data.sz and data.bs then
            if base.serverTime < data.bc then -- 列车长备车
                bRet = 1
                leftTime = data.bc - base.serverTime
            elseif base.serverTime < data.sz then -- 团员选车厢
                bRet = 2
                leftTime = data.sz - base.serverTime
            elseif base.serverTime < data.bs then -- 已出发
                bRet = 3
                leftTime = data.bs - base.serverTime
            elseif base.serverTime >= data.bs then -- 已结束
                bRet = 4
            end
        end
    end
    if bRet == 0 and self:checkIsTradeTime() == false then
        bRet = 5
    end
    return bRet, leftTime
end

-- 解析护航奖励
function tradeWarVoApi:formatPersonTradeReward(tradeData)
    local bRet = {}
    if tradeData.cr then
        if tradeData.cr[1] then -- 固定奖励 掠夺按百分比损失
            for k, v in pairs(tradeData.cr[1]) do
                local vo = FormatItem(v,nil,true)[1]
                if tradeData.qgd and tradeData.qgd[k] then -- 固定奖励 被抢的数量
                    vo.num = vo.num - tradeData.qgd[k]
                end
                table.insert(bRet, vo)
            end
        end
        if tradeData.cr[2] then
            local function checkRobFlag(poolIdx,idx)
                if tradeData.qr and tradeData.qr[poolIdx] then
                    for k, v in pairs(tradeData.qr[poolIdx]) do
                        if G_checkIsSameNumber(idx, v) == true then
                            return true
                        end
                    end
                end
                return false
            end
            for poolIdx, poolData in pairs(tradeData.cr[2]) do
                for k, v in pairs(poolData) do
                    local vo = FormatItem(v,nil,true)[1]
                    if checkRobFlag(poolIdx,k) == true then
                        vo.robFlag = true
                    end
                    table.insert(bRet, vo)
                end
            end 
        end
    end
    return bRet
end

-- flag:是否过滤掉车头奖励
function tradeWarVoApi:formatAllianceTradeReward(data,flag)
    local rwdTb = {}
    local function checkRobFlag(qr, idx)
        if qr  then
            for k, v in pairs(qr) do
                if G_checkIsSameNumber(idx, v) == true then
                    return true
                end
            end
        end
        return false
    end
    -- 遍历所有车厢
    for k, v in pairs(data) do
        local tmp = true
        if k == 1 and flag == true then
            tmp = false
        end
        if tmp and v.cr then
            for kk, vv in pairs(v.cr) do
                local tmp = FormatItem(vv,nil,true)[1]
                if tmp then
                    if checkRobFlag(v.qr, kk) == true then
                        tmp.robFlag = true
                    end
                    table.insert(rwdTb, tmp)
                end
            end
        end
    end
    return rwdTb
end

-- 获取可以禁用的系统
function tradeWarVoApi:getCanForbidSystems()
    local bRet = {}
    local cfg = self:getCfg("sys")
    local lvCfg = self:getCfg("syslv")
    for k, v in pairs(cfg) do
        local vo = {k, v}
        table.insert(bRet, vo)
    end
    return bRet
end

function tradeWarVoApi:forbidSystemToEditTroopsLayer(troopType, sysTb)
    local tmp = G_editLayer[troopType]
    if tmp then
        local forbidSystem = {}
        for k, v in pairs(sysTb) do
            local sysKey = tradeWarVoApi:getCfg("sys")[v]
            if v then
                forbidSystem[k] = sysKey
            end
        end
        tmp:forbidSystemHandler(forbidSystem)
    end
end

-- 获取军团护航任务设置的部队信息
function tradeWarVoApi:getAllianceTradeTroopInfo(idx)
    local aTradeData = self:getAllianceTradeData()
    if aTradeData and aTradeData["tinfo"..idx] then
        return aTradeData["tinfo"..idx]
    end
end

-- 检测uid是否已被指定为列车长
function tradeWarVoApi:checkLeaderIsSelected(uid)
    local selectUidInfo = self:getBoxUserInfo(1)
    if selectUidInfo and selectUidInfo[1] == uid then
        return true
    end
    return false
end

function tradeWarVoApi:getAllianceMemberList()
    return self.memberList
end

-- 选择列车长uid（临时数据，重新登录就清）
function tradeWarVoApi:setTrainLeaderUid(uid)
    self.leaderUid = uid
end

-- 获取列车长uid（临时数据，重新登录就清）
function tradeWarVoApi:getTrainLeaderUid()
    return self.leaderUid
end

function tradeWarVoApi:setAllianceTradeData(data)
    self.aTradeData = data
end

function tradeWarVoApi:getAllianceTradeData()
    return self.aTradeData
end

function tradeWarVoApi:initAllianceTradeTroopData()
    for i = 1, 3, 1 do
        local troopInfo = self:getAllianceTradeTroopInfo(i)
        local troopType = G_FIGHT_TYPE_tradeWar_aTrade1 + i - 1
        G_syncTroopData(troopType,troopInfo or {})
    end
end

function tradeWarVoApi:addLeftRobNum()
    if self.leftRobNum then
        self.leftRobNum = self.leftRobNum + 1
    end
end

function tradeWarVoApi:getLeftRobNum()
    if self.leftRobNum then
        return self.leftRobNum
    end
    return 0
end

function tradeWarVoApi:getRobNumBuyTimes()
    if self.robNumData and self.robNumData[2] then
        return self.robNumData[2]
    end
    return 0
end

-- 获取护航队列当前在地图上的坐标
function tradeWarVoApi:getTradeSlotMapPosNow(sPos, ePos, st, et, noFloor)
    local totalTime = et - st
    local time = base.serverTime - st
    local dx = ePos.x - sPos.x
    local dy = ePos.y - sPos.y
    local vx = dx / totalTime
    local vy = dy / totalTime
    local x = sPos.x + vx * time
    local y = sPos.y + vy * time
    return noFloor == true and ccp(x,y) or ccp(math.floor(x), math.floor(y))
end

-- 通过中心点，计算当前可视区域的xy范围
function tradeWarVoApi:getMapViewPosRange(x, y)
    local height = G_SH - 79
    local width = G_SW
    local cellSize = CCSizeMake(172, 110)
    local x1 = x - math.ceil((width / 2) / cellSize.width)
    local x2 = x + math.ceil((width / 2) / cellSize.width)
    local y1 = y - math.ceil((height / 2) / cellSize.height)
    local y2 = y + math.ceil((height / 2) / cellSize.height)
    x1 = x1 < 1 and 1 or x1
    x2 = x2 > 600 and 600 or x2
    y1 = y1 < 1 and 1 or y1
    y2 = y2 > 600 and 600 or y2
    -- print("中心点 ====== ",x,y)
    -- print("x1,x2,y1,y2 ====== ",x1,x2,y1,y2)
    return x1, x2, y1, y2
end

function tradeWarVoApi:toPiexl(point)
    return ccp((2 * point.x - 1) * 86, point.y * 110)  --海面小图片可视大小172, 110
end

-- 通过起点和终点，计算出方向id 1=0度 2=45度 3=90度 4=135度 5=180度 6=225度 7=270度 8=315度
function tradeWarVoApi:getMapDirectId(tradeData)
    local sMapPos = ccp(tradeData[2][1].x, tradeData[2][1].y)  -- 出发点 地图坐标
    local eMapPos = ccp(tradeData[2][2].x, tradeData[2][2].y)  -- 到达点 地图坐标
    local sPos = self:toPiexl(sMapPos)  -- 出发点像素坐标
    sPos.y = 600*110 - sPos.y -- y轴坐标需要翻转
    local ePos = self:toPiexl(eMapPos)  -- 到达点像素坐标
    ePos.y = 600*110 - ePos.y -- y轴坐标需要翻转
    local distanceX = ePos.x-sPos.x
    local distanceY = ePos.y-sPos.y
    local tanYX = distanceY / distanceX
    -- 旋转弧度
    local radian = math.atan(tanYX)
    -- 转换成旋转角度
    local angle = math.deg(radian)
    if distanceX < 0 then
        angle = angle + 180
    else
        if distanceY < 0 then
            angle = angle + 360
        end
    end
    local id
    if angle == 0 then
        id = 1
    elseif angle > 0 and angle < 90 then
        id = 2
    elseif angle == 90 then
        id = 3
    elseif angle > 90 and angle < 180 then
        id = 4
    elseif angle == 180 then
        id = 5
    elseif angle > 180 and angle < 270 then
        id = 6
    elseif angle == 270 then
        id = 7
    elseif angle > 270 and angle < 360 then
        id = 8
    elseif angle == 360 then
        id = 0
    end
    return id
end

function tradeWarVoApi:getWorldMapDirectId(sPos,ePos)
    local distanceX = ePos.x-sPos.x
    local distanceY = ePos.y-sPos.y
    local tanYX = distanceY / distanceX
    -- 旋转弧度
    local radian = math.atan(tanYX)
    -- 转换成旋转角度
    local angle = math.deg(radian)
    if distanceX < 0 then
        angle = angle + 180
    else
        if distanceY < 0 then
            angle = angle + 360
        end
    end
    local id
    if angle == 0 then
        id = 1
    elseif angle > 0 and angle < 90 then
        id = 2
    elseif angle == 90 then
        id = 3
    elseif angle > 90 and angle < 180 then
        id = 4
    elseif angle == 180 then
        id = 5
    elseif angle > 180 and angle < 270 then
        id = 6
    elseif angle == 270 then
        id = 7
    elseif angle > 270 and angle < 360 then
        id = 8
    elseif angle == 360 then
        id = 0
    end
    return id
end

function tradeWarVoApi:getAngleByDirectId(directId)
    if directId == 1 then
        return 0
    elseif directId == 2 then
        return 30
    elseif directId == 3 then
        return 90
    elseif directId == 4 then
        return 150
    elseif directId == 5 then
        return 180
    elseif directId == 6 then
        return 210
    elseif directId == 7 then
        return 270
    elseif directId == 8 then
        return 330
    end
end

-- robNum:被掠夺次数
function tradeWarVoApi:getMapSkinSp(skinId,utype,directId,robNum)
    local skinCfg = self:getSkinCfgById(skinId)
    local plistName
    local sp
    if utype == 3 then
        local skinType = skinCfg.skinBgType
        sp = CCSprite:createWithSpriteFrameName("tradeWar_bigCar"..skinType.."_map"..directId..".png")

        if skinType == 1 then
            local posTb1 = {ccp(250,50),ccp(180,141),ccp(7,200),ccp(30,122),ccp(50,14),ccp(65,24),ccp(42,52),ccp(229,60)}
            G_addOneEff(sp, posTb1[directId], 10, "tradeWar_eff_wave1_", {delay=0.1, childNum=-1, anchorCcp=ccp(0.95, 0.5), isblend=false, scale=1, rotation=-self:getAngleByDirectId(directId)})

            local posTb2 = {ccp(250,13),ccp(215,112),ccp(42,200),ccp(66,150),ccp(50,51),ccp(38,59),ccp(8,52),ccp(193,22)}
            local waveSp = G_addOneEff(sp, posTb2[directId], 10, "tradeWar_eff_wave1_", {delay=0.1, scale=1, childNum=-1, anchorCcp=ccp(0.95, 0.5), isblend=false, rotation=-self:getAngleByDirectId(directId)})
            waveSp:setFlipY(true)
        else
            local posTb = {ccp(457,32),ccp(449,289),ccp(22,458),ccp(9,273),ccp(12,32),ccp(28,49),ccp(20,23),ccp(425,34)}
            G_addOneEff(sp, posTb[directId], 10, "tradeWar_eff_smoke1_", {delay=0.1, childNum=1, anchorCcp=ccp(0.95, 0.5), isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, scale=1, rotation=-self:getAngleByDirectId(directId)})
        end

        if robNum and robNum > 0 then
            local posTb = {
                {
                    {ccp(G_getW(sp)*2/7,G_getH(sp)/2),ccp(G_getW(sp)*4/7,G_getH(sp)/2),ccp(G_getW(sp)*6/7,G_getH(sp)/2)},
                    {ccp(55,57),ccp(123,95),ccp(186,131)},
                    {ccp(G_getW(sp)/2,G_getH(sp)*2/7),ccp(G_getW(sp)/2,G_getH(sp)*4/7),ccp(G_getW(sp)/2,G_getH(sp)*6/7)},
                    {ccp(59,140),ccp(126,103),ccp(193,66)},
                    {ccp(G_getW(sp)*2/7,G_getH(sp)/2),ccp(G_getW(sp)*4/7,G_getH(sp)/2),ccp(G_getW(sp)*6/7,G_getH(sp)/2)},
                    {ccp(55,57),ccp(123,95),ccp(186,131)},
                    {ccp(G_getW(sp)/2,G_getH(sp)*2/7),ccp(G_getW(sp)/2,G_getH(sp)*4/7),ccp(G_getW(sp)/2,G_getH(sp)*6/7)},
                    {ccp(59,140),ccp(126,103),ccp(193,66)},
                },
                {
                    {ccp(G_getW(sp)*2/7,G_getH(sp)/2),ccp(G_getW(sp)*4/7,G_getH(sp)/2),ccp(G_getW(sp)*6/7,G_getH(sp)/2)},
                    {ccp(81,81),ccp(213,159),ccp(322,221)},
                    {ccp(G_getW(sp)/2,G_getH(sp)*2/7),ccp(G_getW(sp)/2,G_getH(sp)*4/7),ccp(G_getW(sp)/2,G_getH(sp)*6/7)},
                    {ccp(144,198),ccp(245,138),ccp(368,61)},
                    {ccp(G_getW(sp)*2/7,G_getH(sp)/2),ccp(G_getW(sp)*4/7,G_getH(sp)/2),ccp(G_getW(sp)*6/7,G_getH(sp)/2)},
                    {ccp(190,145),ccp(300,206),ccp(398,259)},
                    {ccp(G_getW(sp)/2,G_getH(sp)*2/7),ccp(G_getW(sp)/2,G_getH(sp)*4/7),ccp(G_getW(sp)/2,G_getH(sp)*6/7)},
                    {ccp(70,240),ccp(167,186),ccp(266,130)},
                },
            }
            for i = 1, 3, 1 do
                G_addOneEff(sp, posTb[skinType][directId][i], 10, "tradeWar_eff_fire_", {delay = 0.1, scale = 1, childNum=1, anchorCcp=ccp(0.5, 0.5), isblend=false})
            end
        end
    else
        plistName = "public/tradeWar/tradeWarSkinMap/tradeWarSkinImageMap_"..skinId
        G_ap(plistName)
        local picHead = "tradeWar_skin"..skinId.."_map"..directId
        if skinId > 2 then
            picHead = picHead.."_"
            sp = CCSprite:createWithSpriteFrameName(picHead.."1.png")
            local endIdx, frameTime, scale
            -- local anchor = ccp(0.5,0.5)
            if skinId == 3 then
                endIdx = 6
                frameTime = 0.25
                scale = 1.3
                -- if directId == 1 or directId == 5 then
                --     anchor = ccp(0.5,0.4)
                -- elseif directId == 2 or directId == 7 then
                -- else
                --     anchor = ccp(0.5,0.45)
                -- end
            elseif skinId == 4 then
                endIdx = 8
                frameTime = 0.125
                scale = 1.3
            elseif skinId == 5 then
                endIdx = 8
                frameTime = 0.125
                scale = 1
            elseif skinId == 6 then
                endIdx = 8
                frameTime = 0.125
                scale = 1
            elseif skinId == 7 then
                endIdx = 8
                frameTime = 0.125
                scale = 1
            elseif skinId == 8 then
                endIdx = 8
                frameTime = 0.125
                scale = 1
            elseif skinId == 9 then
                endIdx = 10
                frameTime = 0.1
                scale = 1
            elseif skinId == 10 then
                endIdx = 10
                frameTime = 0.1
                scale = 1
            elseif skinId == 16 then
                endIdx = 8
                frameTime = 0.1
                scale = 1
            else
                endIdx = 10
                frameTime = 0.1
                scale = 1
            end
            -- sp:setAnchorPoint(anchor)
            sp:setScale(scale)
            local action = G_getImageSequenceAnimate(picHead,1,endIdx,frameTime,true)
            sp:runAction(action)
        else
            sp = CCSprite:createWithSpriteFrameName(picHead..".png")
        end
        if skinCfg.skinBgType == 1 then
            G_addOneEff(sp, ccp(G_getW(sp)/2, G_getH(sp)/2), 10, "tradeWar_eff_wave2_", {delay=0.1, childNum=-1, anchorCcp=ccp(0.9, 0.5), isblend=false, rotation=-self:getAngleByDirectId(directId), scale=1/sp:getScale()})
        else
            G_addOneEff(sp, ccp(G_getW(sp)/2, G_getH(sp)/2), 10, "tradeWar_eff_smoke2_", {delay=0.1, childNum=-1, anchorCcp=ccp(0.75, 0.5), isblend=false, rotation=-self:getAngleByDirectId(directId), scale=1/sp:getScale()})
        end
        if robNum and robNum > 0 then
            G_addOneEff(sp, ccp(G_getW(sp)/2, G_getH(sp)/2), 10, "tradeWar_eff_fire_", {delay = 0.1, scale = 1, childNum=1, anchorCcp=ccp(0.5, 0.5), isblend=false})
        end
    end
    return sp, plistName
end

function tradeWarVoApi:getWorldSkinSp(skinId,directId)
    local skinCfg = self:getSkinCfgById(skinId)
    local plistName
    local sp,spStr = nil,nil
    plistName = "public/tradeWar/tradeWarSkinMap/tradeWarSkinImageMap_"..skinId
    G_ap(plistName)
    local picHead = "tradeWar_skin"..skinId.."_map"..directId
    if skinId > 2 then
        picHead = picHead.."_"
        spStr = picHead.."1.png"
        sp = CCSprite:createWithSpriteFrameName(picHead.."1.png")
        local endIdx, frameTime, scale
        if skinId == 3 then
            endIdx = 6
            frameTime = 0.25
            scale = 1.3
        elseif skinId == 4 then
            endIdx = 8
            frameTime = 0.125
            scale = 1.3
        elseif skinId == 5 then
            endIdx = 8
            frameTime = 0.125
            scale = 1
        elseif skinId == 6 then
            endIdx = 8
            frameTime = 0.125
            scale = 1
        elseif skinId == 7 then
            endIdx = 8
            frameTime = 0.125
            scale = 1
        elseif skinId == 8 then
            endIdx = 8
            frameTime = 0.125
            scale = 1
        elseif skinId == 9 then
            endIdx = 10
            frameTime = 0.1
            scale = 1
        elseif skinId == 10 then
            endIdx = 10
            frameTime = 0.1
            scale = 1
        elseif skinId == 16 then
            endIdx = 8
            frameTime = 0.1
            scale = 0.8
        else
            endIdx = 10
            frameTime = 0.1
            scale = 1
        end
        sp:setScale(scale)
        local action = G_getImageSequenceAnimate(picHead,1,endIdx,frameTime,true)
        sp:runAction(action)
    else
        spStr = picHead..".png"
        sp = CCSprite:createWithSpriteFrameName(picHead..".png")
    end
    return sp, spStr
end

-- 获取小车or大车的皮肤（仅地图层）
function tradeWarVoApi:getMapTargetSp(tradeData)
    
    local utype = tradeData[1]
    local quality = tradeData[10] == 0 and 4 or tradeData[10]  -- 任务品质(颜色)
    local directId = self:getMapDirectId(tradeData)
    
    local sp, plistName = self:getMapSkinSp(tradeData[8],utype,directId,tradeData[14])

    G_addOneEff(sp, ccp(G_getW(sp)/2, G_getH(sp)/2), 10, "tradeWar_eff_circle_"..quality.."_", {delay = 0.1, scale = 1/sp:getScale(), childNum=-1, anchorCcp=ccp(0.5, 0.5), isblend=false, blendInfo={GL_SRC_ALPHA,GL_ONE}})

    local nameBgSp = G_addSp(sp, ccp(G_getW(sp)/2,G_getH(sp)), "tradeWar_nameBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})
    nameBgSp:setScale(1/sp:getScale())

    G_addWrapLb(nameBgSp, ccp(G_getW(nameBgSp)/2, G_getH(nameBgSp)+1), "S-"..tradeData[3], G_getLS(18,16), G_getW(nameBgSp),{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top",childNum=1,fColor=G_subTitleColor})

    G_addWrapLb(nameBgSp, ccp(G_getW(nameBgSp)/2, -1), alienWeaponTradeVoApi:getRobotNameStr(tradeData[5] or ""), G_getLS(18,16), G_getW(nameBgSp),{anchorCcp=ccp(0.5,0),lbType="center",lbTypeV="bottom",childNum=1})

    return sp, plistName
end

function tradeWarVoApi:setRecordDetailData(emailId,roundId,data)
    self.recordDetailTb[tostring(emailId)..roundId] = data
end

function tradeWarVoApi:getRecordDetailData(emailId,roundId)
    if self.recordDetailTb[tostring(emailId)..roundId] then
        return self.recordDetailTb[tostring(emailId)..roundId]
    end
end

function tradeWarVoApi:playRecordBattle(emailId,troopIdx)
    local function getCallBack(data)
        if data.report then
            if SizeOfTable(data.report) <= 0 then
                G_showTipsDialog(getlocal("oceanExpedition_battle_prompt_3"))
                do return end
            end
            local battleData={data={report=data.report},isAttacker=true,isReport=true}
            battleData.battleType=G_FIGHT_TYPE_tradeWar_pRob
            battleScene:initData(battleData)
        end
    end
    self:requestRecordDetailData(getCallBack,emailId,troopIdx)
end

function tradeWarVoApi:requestUsemSkin(skinId,callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("alliance_successfulOperation"))
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:tradeWar_usemskin(skinId,requestCallBack)
end


function tradeWarVoApi:getPropList(skinId)
    local temp = {}
    local temp1 = {}        --去重
    local statusCd = self:getSkinDataById(skinId)
    local skinCfg = self:getSkinCfgById(skinId)
    if skinCfg then
        local useDays = skinCfg.days
        local useProps = skinCfg.itemId
        for key, value in pairs(useDays) do
            local p = {}
            p[useProps[key]] = 1
            local state = -1  --未拥有
            local propNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(useProps[key]))) or 0
            if propNum > 0 then
                state = 1     --已经拥有
            end
            if not temp1[value] then
                temp1[value] = value
                temp[#temp + 1] = {pro = {p = p},day = value,state = state,propId = useProps[key]}
            end
        end
    end
    table.sort(temp,function(t1,t2)
        return t1.day < t2.day
    end)
    return temp
end

--返回道具获取方式的组织格式
function tradeWarVoApi:getListByPropId(propId)
    local getList = {}
    table.insert(getList,{"tradeWar","tradeWar"})--后续活动产出
    return getList
end

--使用道具获得新皮肤
function tradeWarVoApi:changeSkinByUseProp(skinId,propId,callback,layerNum)
    if skinId and propId then
        local propNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(propId))) or 0
        if propNum <= 0 then--道具不足
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noenough_prop1"),30)
            do return end
        end
        -- 使用皮肤类道具
        if propCfg[propId].useGetTrade == nil then
            do return end
        end

        -- 准备使用的装扮id
        local useSkinId = propCfg[propId].useGetTrade.id
        local nowSkinId = self:getUseSkinId()

        local function usePropsCallback()
            local function callbackUseProc(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    --统计使用物品
                    statisticsHelper:useItem(propId,1)
                    local str = getlocal("use_prop_success",{getlocal(propCfg[propId].name)})
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
                    if sData and sData.data then
                        if sData.data.reward then
                            local reward=FormatItem(sData.data.reward,false)
                            G_showRewardTip(reward)
                        end
                    end
                    if callback then
                        callback()
                    end
                end
            end
            socketHelper:useProc(tonumber(RemoveFirstChar(propId)),nil,callbackUseProc)
        end
        if useSkinId~=nowSkinId and nowSkinId ~= 0 then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),usePropsCallback,getlocal("dialog_title_prompt"),getlocal("tradeWar_useSkin_prompt",{getlocal(propCfg[propId].name)}),nil,layerNum+1)
        else
            usePropsCallback()
        end
    end
end

-- 根据真实目标数据，随机生成虚拟的护航路线
function tradeWarVoApi:getMapUnrealTradeTimeAndPos(targetData,vo)
    local cfg = vo[1] == 3 and self:getCfg("fastcar")[1] or self:getCfg("taskList")[vo[10]]
    local time, d = cfg.time, cfg.distance
    vo[12] = vo[11] + time * 60

    local curPos = self:getTradeSlotMapPosNow(targetData.sPos, targetData.ePos, targetData.st, targetData.et)
    local x1, x2, y1, y2 = self:getMapViewPosRange(curPos.x, curPos.y)
    y1 = y1 + 2 -- 减小上下的随机范围
    y2 = y2 - 2 -- 减小上下的随机范围
    local x, y
    while(true) do
        x = math.random(x1, x2)
        y = math.random(y1, y2)
        if x ~= curPos.x and y ~= curPos.y then
            do break end
        end
    end
    
    local r_degrees = math.random(0, 359) -- 假设r是45度
    local r_radians = math.rad(r_degrees) -- 将度数转换为弧度
    -- 计算新坐标
    local deltaX = d * math.cos(r_radians)
    local deltaY = d * math.sin(r_radians)
    local ex = x + deltaX
    local ey = y + deltaY
    vo[2] = {{x=x, y=y}, {x=ex, y=ey}}
    return vo
end

function tradeWarVoApi:createMapUnrealTradeData(data,targetData)
    local bRet = {}
    if data == nil or type(data) ~= "table" then
        return bRet
    end
    local len = #data
    local time, cfgNum = self:getCfg("gapboat")[1], self:getCfg("gapboat")[2]
    local num = math.random(cfgNum-2,cfgNum)
    local totalTime = targetData.et - targetData.st
    local times = math.floor(totalTime / time)
    local idx = math.random(1, len)
    for m = 0, times - 1, 1 do
        local st = targetData.st + m * time
        for n = 1, num, 1 do
            local tmp = data[idx]
            if tmp then
                local vo = {}
                vo[1] = tmp[4] == 2 and 3 or 1 -- utype 1:人 2:机器人 3:军团
                vo[3] = tmp[1] -- 服务器id
                vo[4] = 0 -- 军团id
                vo[5] = tmp[2] -- 名字
                vo[6] = 0 -- 等级
                vo[7] = "" -- 军团名字
                vo[8] = tmp[3] -- 皮肤id
                vo[9] = 0 -- slot
                vo[10] = tmp[4] == 2 and 4 or math.random(1, 4) -- 任务品质
                vo[11] = st -- 开始时间
                vo = self:getMapUnrealTradeTimeAndPos(targetData,vo)
                table.insert(bRet, vo)
            end

            idx = idx + 1
            if idx > len then
                idx = 1
            end
        end        
    end
    return bRet
end

function tradeWarVoApi:setMapData(targetData,data)
    local key = targetData.sPos.x .. "_" .. targetData.sPos.y .. "_" .. targetData.ePos.x .. "_" .. targetData.ePos.y .. "_" .. targetData.st .. "_" .. targetData.et
    self.mapDataCache[key] = self:createMapUnrealTradeData(data,targetData)
    G_setCache("tradeWarMap_"..key, G_Json.encode(self.mapDataCache[key]))
end

function tradeWarVoApi:getMapData(targetData)
    local key = targetData.sPos.x .. "_" .. targetData.sPos.y .. "_" .. targetData.ePos.x .. "_" .. targetData.ePos.y .. "_" .. targetData.st .. "_" .. targetData.et
    if self.mapDataCache[key] == nil then
        local str = G_getCache("tradeWarMap_"..key)
        if str and str ~= "" then
            local data = G_Json.decode(str)
            if data and type(data) == "table" then
                self.mapDataCache[key] = data
                return self.mapDataCache[key]
            end
        end
    else
        return self.mapDataCache[key]
    end
end

-- 个人护航剩余次数
function tradeWarVoApi:getPersonTradeLeftNum()
    local bRet = 0
    local maxNum = self:getPersonTradeMaxNum()
    bRet = maxNum - (self.pTradeCreateNum or 0)
    return bRet
end

-- 当前任务中的个人护航
function tradeWarVoApi:getPersonTradingCurNum()
    local bRet = 0
    local maxNum = self:getPersonTradeMaxNum()
    for i = 1, maxNum, 1 do
        if self:getPersonTradeQueueStatus(i) ~= 0 then
            bRet = bRet + 1
        end
    end
    return bRet
end

-- 当前可领奖的个人护航
function tradeWarVoApi:getPersonTradeCanRewardNum()
    local bRet = 0
    local maxNum = self:getPersonTradeMaxNum()
    for i = 1, maxNum, 1 do
        if self:getPersonTradeQueueStatus(i) == 2 then
            bRet = bRet + 1
        end
    end
    return bRet
end

function tradeWarVoApi:getTroopInfo(cb,data)
    local function callBack()
        if cb then
            cb()
        end
    end
    local rob = {uid=data.uid,zid=data.zid,slot=data.slot,utype=data.utype}
    self:request2GetPersonTroopInfo(callBack,rob)
end

function tradeWarVoApi:getAllianceTradeSkinId()
    local aData = self:getAllianceTradeData()
    if aData and aData.trade and aData.trade.skin then
        return aData.trade.skin
    end
end

function tradeWarVoApi:getMyAllianceTradeSkinType()
    local id = self:getAllianceTradeSkinId()
    if id then
        return self:getTradeSkinType(id)
    end
    return 1
end

function tradeWarVoApi:checkIsMySelf(zid,uid)
    if G_checkIsSameNumber(uid, playerVoApi:getUid()) and G_checkIsSameNumber(zid, base.curZoneID) == true then
        return true
    end
    return false
end

function tradeWarVoApi:checkUserRobedMine(zid,uid)
    if self.badBoyList then
        for k, v in pairs(self.badBoyList) do
            if G_checkIsSameNumber(v[1], zid) and G_checkIsSameNumber(v[2], uid) then
                return true
            end
        end
    end
    return false
end

function tradeWarVoApi:getTradeDetailRewardTb(cellData)
    local rwdTb = {}
    local uType = cellData[1]
    if uType == 3 then
        rwdTb = self:formatAllianceTradeReward(cellData[6])
    else
        local tmpData = {cr=cellData[6], qgd=cellData[11][1], qr=cellData[11][2]}
        local tmp = self:formatPersonTradeReward(tmpData)
        for kk, vv in pairs(tmp) do
            table.insert(rwdTb, vv)
        end
    end
    rwdTb = self:sortRewardTb(rwdTb,uType)
    return rwdTb
end

function tradeWarVoApi:sortRewardTb(rwdTb,uType)

    if self.rwdSortCfg == nil then
        self.rwdSortCfg = {}

        if uType == 3 then
            local tmp = FormatItem(self:getCfg("fastshow"), nil, true)
            for kk, vv in pairs(tmp) do
                self.rwdSortCfg[vv.key] = kk
            end
        else
            local staticMap = {}
            local staticTmp = FormatItem(self:getCfg("static"), nil, true)
            for k, v in pairs(staticTmp) do
                staticMap[v.key] = k
            end

            for k, v in pairs(self:getCfg("type")) do
                local tmp = FormatItem(self:getCfg("show"..v), nil, true)
                for kk, vv in pairs(tmp) do
                    if staticMap[vv.key] ~= nil then
                        self.rwdSortCfg[vv.key] = 1000 + staticMap[vv.key]
                    else
                        self.rwdSortCfg[vv.key] = kk
                    end
                end
            end
        end
    end

    local function sortHandler(a,b)
        if a and a.key and b and b.key and self.rwdSortCfg[a.key] and self.rwdSortCfg[b.key] then
            return self.rwdSortCfg[a.key] < self.rwdSortCfg[b.key]
        end
        return false
    end
    table.sort(rwdTb, sortHandler)
    return rwdTb
end

function tradeWarVoApi:syncAllianceTradeRewardData(data)
    if data and data.trade and data.trade.rw then
        self.aTradeRwData = data.trade.rw
    end
end

function tradeWarVoApi:checkAllianceTradeReawrdIsRobed(boxId,rwdIdx)
    if self.aTradeRwData and self.aTradeRwData[boxId] and self.aTradeRwData[boxId].qr then
        for k, v in pairs(self.aTradeRwData[boxId].qr) do
            if G_checkIsSameNumber(v, rwdIdx) == true then
                return true
            end
        end
    end
    return false
end

-- 私聊列车长备车
function tradeWarVoApi:sendChatToAllianceTradeLeader(uid,username)
    if G_checkIsSameNumber(uid, playerVoApi:getUid()) == true then
        do return end
    end
    local params=playerVoApi:getPlayerDataForChatMsg(2,1,getlocal("tradeWar_aTradeChatMsg1"))
    chatVoApi:sendChatMessage(0,playerVoApi:getUid(),playerVoApi:getPlayerName(),uid,username,params)
end

-- 发送军团通知，让大伙来报名选座
function tradeWarVoApi:sendChatToAllianceForSignup()
    local selfAlliance=allianceVoApi:getSelfAlliance()
    local channelType=selfAlliance.aid+1      
    local sender=playerVoApi:getUid()
    local senderName=playerVoApi:getPlayerName()
    local message=getlocal("tradeWar_aTradeChatMsg2")
    local params = playerVoApi:getPlayerDataForChatMsg(3,2,message)
    params.isTradeWarAlliance = true
    chatVoApi:sendChatMessage(channelType,sender,senderName,0,"",params)
end

-- 收到备车完毕的推送，自己加一条军团聊天
function tradeWarVoApi:sendChatBySelft()
    local selfAlliance=allianceVoApi:getSelfAlliance()
    local channelType=selfAlliance.aid+1
    local message=getlocal("tradeWar_aTradeChatMsg2")
    chatVoApi:addChat(channelType,0,"",0,"",{subType=3,contentType=2,message=message,isTradeWarAlliance=true})
end

-- 是否有选座报名的提示红点（军团护航）
function tradeWarVoApi:checkShowSignUpTip()
    if self:getAllianceTradeStatus() == 2 then
        if tradeWarVoApi:getMySelectBoxIdx() == nil and tradeWarVoApi:checkLeaderIsSelected(playerVoApi:getUid()) == false then
            return true
        end
    end
    return false 
end

-- 检查备车是否已经选择完部队和奖励
function tradeWarVoApi:checkAllianceTradePrepareOk()
    
    local flag = true
    for i = 1, 3, 1 do
        local troop = self:getAllianceTradeTroopInfo(i)
        if troop and troop.fleetInfo then
            local tmp = false
            for k, v in pairs(troop.fleetInfo) do
                if v[1] and v[2] and v[2] > 0 then
                    tmp = true
                end
            end
            if tmp == false then
                flag = false
            end
        else
            flag = false
        end
    end
    if flag == false then
        return false
    end

    local personNum = tradeWarVoApi:getCfg("bossnum")[1] + tradeWarVoApi:getCfg("highnum")[1]
    for i = 1, personNum, 1 do
        local rwdTb = tradeWarVoApi:getTrainBoxSelectRwdTb(i)
        if rwdTb == nil or #rwdTb <= 0 then
            return false
        end
    end

    return true
end

function tradeWarVoApi:checkIsDoubleTime()
    local cfg = self:getCfg("sindouble")
    local curTime = base.serverTime - G_getWeeTs(base.serverTime)
    if curTime >= cfg[1]*3600 and curTime < cfg[2]*3600 then
        return true
    end
    return false
end

function tradeWarVoApi:syncPersonTradeTroops()
    local list = self:getPersonTradeList()
    if list then
        for k, v in pairs(list) do
            G_syncTroopData(G_FIGHT_TYPE_tradeWar_pTrade1+k-1, v.tinfo or {})
        end
    end
end

function tradeWarVoApi:getAllianceTradeLeftFreeNum()
    local aTradeData = self:getAllianceTradeData()
    if aTradeData and aTradeData.cnum then
        return aTradeData.cnum
    end
    return 0
end

-- 检查是否可以军团护航，验证军团活跃等级
function tradeWarVoApi:checkCanAllianceTrade()
    if allianceVoApi:getActiveLevel() >= self:getCfg("unionlv") then
        return true
    end
    return false
end

function tradeWarVoApi:checkSkinDataInit()
    if self.skinData == nil then
        return false
    end
    return true
end

function tradeWarVoApi:getSkinBuffValue(buffKey)
    local skinId = self:getUseSkinId()
    local statusCd = self:getSkinDataById(skinId)
    if statusCd then
        local useAtt,useShipType,useAtt2 = self:getUseAtt(skinId,statusCd)
        if useAtt2 and useAtt2[buffKey] then
            return useAtt2[buffKey]
        end
    end
end

-- 获取个人护航所需运送时间（加上皮肤buff）
function tradeWarVoApi:getPersonTradeTime(tradeCfg)
    local time = tradeCfg.time * 60
    local buffValue = self:getSkinBuffValue("shiptime") or 0
    local addNum = G_addBuff("b56") or 0
    time = math.ceil(time / (1 + buffValue + addNum))
    return time
end

function tradeWarVoApi:checkIsNewReward(item)
    if self.newRewardTb == nil then
        self.newRewardTb = {}
        local tb = FormatItem(self:getCfg("acProp"), nil, true)
        for k, v in pairs(tb) do
            self.newRewardTb[v.type..v.key] = 1
        end
    end
    if self.newRewardTb and self.newRewardTb[item.type..item.key] == 1 then
        return true
    end
    return false
end
