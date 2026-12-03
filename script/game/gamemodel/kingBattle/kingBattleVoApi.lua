-- 王者之争（跨平台的海域争霸战）
kingBattleVoApi=
{   
    initTime = 0, -- 是否初始化
    st=0, --活动开始时间
    warCfg = nil,
    allianceData = nil,
    userData = nil,
    scoreData = nil,
    mapData = nil, -- 存储当前打开的地图数据
    memberList= nil, -- 成员列表
    crossIp = nil, -- 跨服ip
    taskData = nil, -- 对阵数据 任务数据
    rankList = nil, -- 排行榜数据
    buffList = nil, -- 后端传的所有buff数据
    curBuffList = nil, -- 当前生效的buff数据
    roadMemberNum = nil, -- 没条路线选择的人数
    troopNeedRefresh = nil, -- 守备部队是否需要刷新

    teamScheduleList = nil, -- 小组赛 赛程表
    kingScheduleList = nil, -- 淘汰赛 赛程表
    signRankList = nil, -- 报名排行
    betWinAllGuess = nil, -- 猜胜负 全局数据
    betVictorAllGuess = nil, -- 猜冠军 全局数据
    honorData = nil, -- 荣耀厅数据
    orderVo = nil, -- 战令数据
    heaterTipFlag = true, -- 熔炉空闲提示，上线之后只显示一次，进入界面之后，此变量置为false

    mapDataLastTime = nil, -- 上一次请求地图或建筑数据的时间戳
    socketFlag = nil, -- socket2连接标识
    socketInfo = nil, -- socket2的ip和端口
    battleCfg = nil, -- 后端传来的战场数据
}

-- 清理数据
function kingBattleVoApi:clear()
    self.initTime = 0
    self.st = 0  --活动开始时间
    self.warCfg = nil
    self.allianceData = nil
    self.userData = nil
    self.scoreData = nil
    self.mapData = nil
    self.memberList = nil
    self.crossIp = nil
    self.taskData = nil
    self.rankList = nil
    self.buffList = nil
    self.curBuffList = nil
    self.roadMemberNum = nil
    self.troopNeedRefresh = nil

    self.teamScheduleList = nil
    self.kingScheduleList = nil
    self.signRankList = nil
    self.betWinAllGuess = nil
    self.betVictorAllGuess = nil
    self.honorData = nil
    self.orderVo = nil
    self.heaterTipFlag = true
    self.mapDataLastTime = nil
    self.socketFlag = nil
    self.socketInfo = nil
    self.battleCfg = nil
end

function kingBattleVoApi:initData(data)

    if data then

        self.initTime = base.serverTime

        if data.kingbattlecfg then
            self.warCfg = data.kingbattlecfg
        end

        if data.battlecfg then
            self.battleCfg = data.battlecfg
        end

        if data.kingbattlealliance then
            self.allianceData = data.kingbattlealliance
        end

        if data.userkingbattle then
            self.userData = data.userkingbattle
            if self.userData.warorder then
                self:initOrderVo(self.userData.warorder)
            end
            self:initTroopInfo()
            self:initTroopPool()
        end

        if data.bothsidesinfo then
            self.scoreData = data.bothsidesinfo
        end

        if data.mapinfo then
            self:refreshMapData(data.mapinfo)
        end

        if data.members then
            self.memberList = data.members
        end

        if data.http then
            self.crossIp = data.http
        end

        if data.address then
            self.socketInfo = data.address
        end

        if data.relist then
            self.taskData = data.relist
        end

        if data.ranklist then
            self.rankList = data.ranklist
        end

        if data.skillForClient then
            self.buffList = data.skillForClient
            self:refreshCurBuffList()
        end

        if data.mainbu then
            self:addMainBuildData(data.mainbu)
        end

        
        if data.roadInfo then
            self.roadMemberNum = data.roadInfo
        end

        self:initKingData(data)
    end
end

-- 请求初始化数据
function kingBattleVoApi:requestInitData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:kingBattleInit(requestCallBack)
end

-- 保存舰队
function kingBattleVoApi:requestSetTroop(callBack,tIdx,fleetInfo,hero,equipId,planePos,equipSkillStr,aiTb,heroList)
    if self:checkCanSetTroops() == false then
        do return end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            -- eventDispatcher:dispatchEvent("crossDrill.troopTab.refresh")
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),28)
            if callBack then
                callBack()
            end
        end
    end
    if tIdx==1 then
        socketHelper:kingBattleSetTroop1(requestCallBack,fleetInfo,hero,equipId,planePos,equipSkillStr,aiTb,heroList)
    elseif tIdx==2 then
        socketHelper:kingBattleSetTroop2(requestCallBack,fleetInfo,hero,equipId,planePos,equipSkillStr,aiTb,heroList)
    elseif tIdx==3 then
        socketHelper:kingBattleSetTroop3(requestCallBack,fleetInfo)
    end
end

-- 操作技能
-- opt: 1=装备技能 0=卸载技能 2=使用技能 
function kingBattleVoApi:requestSkill(callBack,sid,opt,buildKey,road)
    local tType, realRoad = self:getTypeByRoad(road)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            if opt == 2 and road and (sid == 16 or sid == 2) then -- 使用某些技能后，需要刷新地图数据
                local function mapCallback()
                    local buildList = {}
                    if sid == 16 then
                        table.insert(buildList, buildKey)
                    elseif sid == 2 then
                        buildList = self:getRoadAllFireBuildKey(realRoad)
                    end
                    eventDispatcher:dispatchEvent("kingBattle.map.refresh",{flag=1, buildList=buildList})
                end
                self:requestInitMap(mapCallback,realRoad,nil,tType==2 and 1 or nil,true)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:kingBattleSkill(requestCallBack,"s"..sid,opt,buildKey,realRoad)
end

-- 地图初始化
function kingBattleVoApi:requestInitMap(callBack,line,build,d,noCheck)
    if noCheck ~= true and self.mapDataLastTime ~= nil and (base.serverTime - self.mapDataLastTime) <= 3 then
        G_showTipsDialog(getlocal("kingBattle_requestMapPrompt1"))
        do return end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            if noCheck ~= true then
                self.mapDataLastTime = base.serverTime
            end
            if callBack then
                callBack()
            end
        end
    end
    local matchInfo = nil
    if d == 1 then
        matchInfo = self.allianceData.matchinfo
    end
    local function realSocket()
        socketHelper2:kingBattle_getmapview(requestCallBack,self.warCfg.bid,self:getPlatId(),self.allianceData.aid,build,line,matchInfo,d)
    end
    self:checkNeedConnectSocket2(realSocket)
end

-- 获取本军团成员列表
function kingBattleVoApi:requestMemberList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:kingBattleMapMemberList(requestCallBack)
end

-- 钻石恢复进攻部队
function kingBattleVoApi:requestRecover(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            playerVoApi:setGems(playerVoApi:getGems() - self:getCfg("recoverCost"))
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:kingBattleResume(requestCallBack)
end

-- 设置 取消 防守成员
-- uidOldBuildKey：mid这个玩家之前所在建筑key
function kingBattleVoApi:requestSetDefender(callBack,bid,mid,rg,uidOldBuildKey)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local list = {bid}
            if rg == 1 and uidOldBuildKey and uidOldBuildKey ~= "" then 
                table.insert(list, uidOldBuildKey)
                self:removeBuildDefender(uidOldBuildKey)
            end
            eventDispatcher:dispatchEvent("kingBattle.map.refresh",{flag=1, buildList=list})
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:kingBattleSetDefender(requestCallBack,bid,mid,rg)
end

-- 攻击
function kingBattleVoApi:requestAttack(callBack,bid)
    print("requestAttack == ",bid)
    if self:checkCanAttack() == false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_buildPrompt5"),28)
        do return false end
    end
    local selectRoad = self:getBuildRoad(bid)
    -- 判断路线
    if selectRoad < 4 and G_checkIsSameNumber(self:getCurSelectRoad(), selectRoad) == false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_buildPrompt3"),28)
        do return false end
    end
    if self:checkBuildInMyRoad(bid) == false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_buildPrompt10"),28)
        do return false end
    end
    local buildStatus = self:getBuildStatus(bid)
    -- 判断建筑解锁
    if buildStatus == 0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_buildPrompt4"),28)
        do return false end
    end
    -- 判断建筑燃烧 摧毁
    if buildStatus > 2 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_buildPrompt"..(5+buildStatus)),28)
        do return false end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            local report = sData.data.kingBattle.report
            local dbuild = sData.data.kingBattle.dbuild
            local fleetInfo = sData.data.kingBattle.atroops.fleetInfo
            local repair = sData.data.kingBattle.repair
            if report and SizeOfTable(report) ~= {} then
                local battleData={data={report=report},isAttacker=true}
                battleData.battleType=G_FIGHT_TYPE_kingBattle1
                battleScene:initData(battleData)
            end
            
            -- 通知后端刷新本服数据
            local function fireCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                end
            end
            socketHelper:kingBattleBuildFireToServer(fireCallBack,self.warCfg.bid,self.allianceData.aid,bid,self.allianceData.matchinfo,dbuild,fleetInfo,repair)
            
            -- 通知军团成员
            local paramTb = {mapInfo={}}
            local buildData = self:getBuildData(bid)
            paramTb.mapInfo[bid] = buildData
            self:syncData(201,paramTb)

            -- 地图刷新
            eventDispatcher:dispatchEvent("kingBattle.map.refresh",{flag=1, buildList={bid}})

            if callBack then
                callBack()
            end
        end
    end
    local function realSocket()
        socketHelper2:kingBattle_attack(requestCallBack,self.warCfg.bid,self:getPlatId(),self.allianceData.aid,bid,self.allianceData.matchinfo)
    end
    self:checkNeedConnectSocket2(realSocket)
    return true
end

-- 我方所有buff
function kingBattleVoApi:requestBuffList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:kingBattleBuffList(requestCallBack)
end

-- 获取战报列表
function kingBattleVoApi:requestRecordListData(callBack,zoneid,aid,daid,platid,dplatid)
    local httpUrl="http://"..self:getCrossServerIp().."/tank-server/public/index.php/kingbattle/report/list"
    local reqTb = {bid=self.warCfg.bid,zoneid=zoneid,aid=aid,uid=playerVoApi:getUid(),daid=daid,platid=platid,dplatid=dplatid}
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

-- 获取战报详情
function kingBattleVoApi:requestRecordDetailData(callBack,zoneid,aid,buildKey)
    local httpUrl="http://"..self:getCrossServerIp().."/tank-server/public/index.php/kingbattle/report/detail"
    local reqTb = {bid=self.warCfg.bid,zoneid=zoneid,aid=aid,build=buildKey,uid=playerVoApi:getUid(),platid=self:getPlatId()}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
        -- print("retStr===",retStr)
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            if callBack then
                callBack(retData.data.detail)
            end
        end
    end
end

function kingBattleVoApi:showMainDialog(layerNum)
    if self:isOpen()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_unlockTip",{getlocal("unionDrill_title"),unionDrillCfg.main.unlocklevel}),28)
        do return end
    end
    if allianceVoApi:isHasAlliance()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_alliancePrompt"),28)
        do return end
    end

    local function showCallBack()
        local function showDialog()
            require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleSeaDialog"
            local td=kingBattleSeaDialog:new()
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("serverSeaWarTeam_title"),nil,layerNum)
            sceneGame:addChild(dialog,layerNum)
        end
        self:requestInitData(showDialog)
    end
    self:checkShowLoading(showCallBack)
end

-- 海域争霸积分界面
function kingBattleVoApi:showJFPanel(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleSeaJFPanel"
        local td = kingBattleSeaJFPanel:new()
        local params = {width = 600, height = 700, layerNum = layerNum, titleStr = getlocal("serverSeaWarTeam_main_rankBtn")}
        td:init(params)
    end

    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            showDialog()
        end
    end
    local function realSocket()
        socketHelper2:kingBattle_ranklist(requestCallBack,self.warCfg.bid,self.battleCfg.battleType,self.battleCfg.session,self:getPlatId(),self.allianceData.aid,self.allianceData.matchinfo)
    end
    self:checkNeedConnectSocket2(realSocket)
end

-- 海域争霸战线选择界面
function kingBattleVoApi:showFightLineSelectPanel(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleSeaFightLineSelectPanel"
        local td = kingBattleSeaFightLineSelectPanel:new()
        local params = {needRefresh=true, width = 538, height = 660, layerNum = layerNum, titleStr = getlocal("serverSeaWarTeam_main_fightLineSelectTitle"), noTouch=true}
        td:init(params)
    end

    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            showDialog()
        end
    end
    socketHelper:kingBattleRoadInfo(requestCallBack)
end

-- 海域争霸战报列表界面
function kingBattleVoApi:showReportPanel(layerNum)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleSeaReportDialog"
        local td=kingBattleSeaReportDialog:new(list)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("serverSeaWarTeam_reportList"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    local function requestCallBack(list)
        showDialog(self:formatReportList(list))
    end
    local selfData,otherData = self:getAllianceInfo()
    local daid = 0
    if otherData and otherData[3] then
        daid = otherData[3]
    end
    local dplatid = 0
    if otherData and otherData[1] then
        dplatid = otherData[1]
    end
    self:requestRecordListData(requestCallBack,base.curZoneID,playerVoApi:getPlayerAid(),daid,selfData[1],dplatid)
end

-- 海域争霸战报详细界面
function kingBattleVoApi:showReportDetailSD(layerNum,zoneid,aid,buildKey,tType)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleSeaReportDetailSD"
        local td = kingBattleSeaReportDetailSD:new(list,tType)
        local params = {width = 560, height = 700, layerNum = layerNum, titleStr = getlocal("serverSeaWarTeam_reportDetail")}
        td:init(params)
    end
    local function requestCallBack(list)
        showDialog(list)
    end
    self:requestRecordDetailData(requestCallBack,zoneid,aid,buildKey)
end

-- 海域争霸技能界面
function kingBattleVoApi:showSkillPanel(layerNum,useSkillCallBack,road)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleSeaSkillPanel"
        local td = kingBattleSeaSkillPanel:new()
        local params = {width = 540, height = 680, layerNum = layerNum, titleStr = getlocal("serverSeaWarTeam_skill_title"), useSkillCallBack=useSkillCallBack, noTouch=true, jpgBg=true, kingBattleRoad=road}
        td:init(params)
    end

    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            showDialog()
        end
    end
    socketHelper:kingBattleGetSkill(requestCallBack)
end

-- 海域争霸奖励界面
function kingBattleVoApi:showRewardDialog(layerNum)
    local function showDialog( ... )
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleSeaRewardDialog"
        local td=kingBattleSeaRewardDialog:new()
        local tabTb = {getlocal("serverSeaWarTeam_main_reawardTab1"),getlocal("serverSeaWarTeam_main_reawardTab2")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("serverSeaWarTeam_main_reawardBtn"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
        td:tabClick(0)
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            showDialog()
        end
    end
    local function realSocket()
        socketHelper2:kingBattle_getrelist(requestCallBack,self.warCfg.bid,self:getPlatId(),self.allianceData.aid)
    end
    self:checkNeedConnectSocket2(realSocket)
end

-- 海域争霸设置部队界面
function kingBattleVoApi:showSetTroopDialog(layerNum)
    local function showDialog( ... )
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleSeaSetTroopDialog"
        local td=kingBattleSeaSetTroopDialog:new()
        local tabTb = {getlocal("serverSeaWarTeam_troopTab1"),getlocal("serverSeaWarTeam_troopTab2"),getlocal("serverSeaWarTeam_troopTab3")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("ac_hglx_lb3"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
        td:tabClick(0)
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            showDialog()
        end
    end
    socketHelper:kingBattleGetTroop(requestCallBack)
end

-- 显示兑换信息
function kingBattleVoApi:showFleetPoolSD(layerNum,troopType)
    local data = self:getFleetPoolForDisplay(troopType)
    G_showRewardSmallDialog2(layerNum, data, nil, getlocal("serverSeaWarTeam_poolTitle"), nil, getlocal("serverSeaWarTeam_poolTopDesc",{getlocal("serverSeaWarTeam_troopTab"..(troopType-80))}), 650, {lType=kCCTextAlignmentCenter,showName=true,cellHeight = 160})
end

-- 海域争霸战斗地图界面
function kingBattleVoApi:showMapDialog(layerNum,road)
    local function showCallBack()
        local initData = {road = road}
        local function showDialog()
            require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleSeaMapDialog"
            local td=kingBattleSeaMapDialog:new(initData)
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("serverSeaWarTeam_main_reawardBtn"),nil,layerNum)
            sceneGame:addChild(dialog,layerNum)
        end
        local tType, realRoad = self:getTypeByRoad(road)
        self:requestInitMap(showDialog,realRoad,nil,tType==2 and 1 or nil,true)
    end
    self:checkShowLoading(showCallBack)
end

-- 显示建筑信息小面板
function kingBattleVoApi:showBuildInfoSD(layerNum,tType,buildKey)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleSeaBuildInfoDialog"
        local td = kingBattleSeaBuildInfoDialog:new()
        local params = {layerNum = layerNum, width = 568, height = 840, kingBattleBuildInfo = {tType=tType,buildKey=buildKey}}
        td:init(params)
    end
    self:requestInitMap(showDialog,self:getBuildCfg(buildKey).route,buildKey,tType==2 and 1 or nil)
end

-- 选择驻守玩家
function kingBattleVoApi:showSelectDefenderSD(layerNum,buildKey,closeCallBack)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleSeaSelectDefenderDialog"
        local td = kingBattleSeaSelectDefenderDialog:new()
        local params = {layerNum = layerNum, titleStr = getlocal("serverSeaWarTeam_selectDefender"), width = 540, height = 660, memberList = self:getMemberList(), buildKey=buildKey, closeCallBack=closeCallBack}
        td:init(params)
    end
    self:requestMemberList(showDialog)
end

-- （规则和参赛服务器）
function kingBattleVoApi:showIntroduceDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleSeaIntroduceDialog"
        local td=kingBattleSeaIntroduceDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("peakArena_introduce"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

function kingBattleVoApi:showSelfAllBuffSD(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleSeaBuffListSD"
        local td = kingBattleSeaBuffListSD:new()
        local params = {width = 540, height = 680, layerNum = layerNum, titleStr = getlocal("serverSeaWarTeam_buffBtn",{self:getSelfBuffNum()}), noTouch=true,}
        td:init(params)
    end
    self:requestBuffList(showDialog)
end

-- 科技加工炉小界面（新版）
function kingBattleVoApi:showTechEnergyProduceSD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleTechEnergySD"
    local td = kingBattleTechEnergySD:new()
    local initData = {layerNum = layerNum, parent=parent, width = 538, height = 800, bkg="kingBattle_energyBg.png", bkgRect=CCRect(0, 715, 538, 2)}
    td:init(initData)
end

-- 显示建筑的buff
function kingBattleVoApi:showBuildBuffSD(layerNum,buffList)
    local sd=smallDialog:new()
    local tabStr={"\n"}
    local colorTb = {G_ColorWhite}
    if self:getBuffCfg(buffList[2]) then -- 防守buff
        table.insert(tabStr,getlocal("serverSeaWarTeam_buffActive1"))
        table.insert(colorTb,G_ColorGreen)
        table.insert(tabStr,"\n")
        table.insert(colorTb,G_ColorWhite)
        table.insert(tabStr,self:getBuffDescStr(buffList[2]))
        table.insert(colorTb,G_ColorWhite)
        table.insert(tabStr,"\n")
        table.insert(colorTb,G_ColorWhite)
    end

    if self:getBuffCfg(buffList[1]) then -- 进攻buff
        table.insert(tabStr,getlocal("serverSeaWarTeam_buffActive2"))
        table.insert(colorTb,G_ColorRed)
        table.insert(tabStr,"\n")
        table.insert(colorTb,G_ColorWhite)
        table.insert(tabStr,self:getBuffDescStr(buffList[1]))
        table.insert(colorTb,G_ColorWhite)
        table.insert(tabStr,"\n")
        table.insert(colorTb,G_ColorWhite)
    end

    tabStr = G_reverseTable(tabStr)
    colorTb = G_reverseTable(colorTb)
    
    local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum+1,tabStr,G_getLS(22,18),colorTb,nil,nil,isRich)
    sceneGame:addChild(dialogLayer,layerNum+1)
    dialogLayer:setPosition(ccp(0,0))
end

function kingBattleVoApi:refreshMapData(mapData)
    if self.mapData == nil then
        self.mapData = {}
    end
    for k, v in pairs(mapData) do
        self.mapData[k] = v
    end
end

function kingBattleVoApi:initTroopInfo()
    if self.userData then

        local function setHandler(troopType, tmpTroop)
            if tmpTroop.fleetInfo then
                for k, v in pairs(tmpTroop.fleetInfo) do
                    if v and v[1] and v[2] then
                        local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                        local num=tonumber(v[2])
                        tankVoApi:setTanksByType(troopType,k,tid,num)
                    else
                        tankVoApi:deleteTanksTbByType(troopType,k)
                    end
                end
            else
                for i=1,6 do
                    tankVoApi:deleteTanksTbByType(troopType,i)
                end
            end

            if tmpTroop.hero then
                for k, v in pairs(tmpTroop.hero) do
                    heroVoApi:setTroopsByPos(k,v,troopType)
                end
            else
                for i=1,6 do
                    heroVoApi:deletTroopsByPos(i,troopType)
                end
            end

            if tmpTroop.heroList then
                heroVoApi:setHeroListForDisplay(troopType,tmpTroop.heroList)
            end

            if tmpTroop.equip then
                superEquipVoApi:setBattleEquip(troopType,tmpTroop.equip)
            else
                superEquipVoApi:setBattleEquip(troopType,nil)
            end

            if tmpTroop.plane then
                planeVoApi:setBattleEquip(troopType,tmpTroop.plane)
            else
                planeVoApi:setBattleEquip(troopType,nil)
            end

            if tmpTroop.sequipSkill then
                redEquipVoApi:setBattleEquipSkill(troopType,tmpTroop.sequipSkill)
            else
                redEquipVoApi:setBattleEquipSkill(troopType,nil)
            end

            if tmpTroop.aitroops then
                AITroopsFleetVoApi:setAITroopsByType(troopType, tmpTroop.aitroops)
            else
                AITroopsFleetVoApi:setAITroopsByType(troopType, {0,0,0,0,0,0})
            end

            GF_setTroops(troopType, tmpTroop)

            if tmpTroop.airship == nil then
                warAirShipTroopsVoApi:setAirShipId(troopType, nil)
            end

            if tmpTroop.mecha == nil then
                mechaTroopsVoApi:setMechaId(troopType, nil)
            end
        end

        -- 攻击部队
        if self.userData.atroops then
            setHandler(G_FIGHT_TYPE_kingBattle1, self.userData.atroops)
        end

        -- 防守部队
        if self.userData.dtroops then
            setHandler(G_FIGHT_TYPE_kingBattle2, self.userData.dtroops)

            -- 初始化后备部队
            local tmp = {}
            tmp.fleetInfo = self.userData.dtroops.fleetInfo
            setHandler(G_FIGHT_TYPE_kingBattle3, tmp)
        end
        
        -- 防守后备部队
        if self.userData.reserve then
            local tmp = tankVoApi:getTanksTbByType(G_FIGHT_TYPE_kingBattle3)
            for k,v in pairs(tmp) do
                if v and v[1] and v[2] then
                    local fleet = self.userData.reserve[k]
                    if fleet and fleet[2] and fleet[2] > 0 then
                        -- 跟当前相同, 修改数量就行
                        if G_checkIsSameString(fleet[1],"a"..v[1]) then
                            v[2] = fleet[2]
                        else
                            -- 不同船，直接覆盖数据
                            v = fleet
                            self:setTroop3RefreshFlag(true)
                        end
                    else
                        -- 之前此为止设置船了，需要通知界面刷新
                        if v[2] > 0 then
                            self:setTroop3RefreshFlag(true)
                        end
                        v[2] = 0
                    end
                end
            end

            local troop = {}
            troop.fleetInfo = G_clone(tmp)
            setHandler(G_FIGHT_TYPE_kingBattle3, troop)
        end

    end
end

function kingBattleVoApi:getCfg(key)
    if kingBattleCfg == nil then
        require "luascript/script/config/gameconfig/kingBattleCfg"
    end
    local cfg = kingBattleCfg
    if key then
        return cfg[key]
    else
        return cfg
    end
end

function kingBattleVoApi:getStartTime()
    local bRet = 0
    local status, leftTime, totalTime, battleSt, teamTurnSt = self:getStatus()
    if self:getBattleStatus() == 1 then -- 小组赛
        bRet = teamTurnSt
    elseif self:getBattleStatus() == 2 then -- 淘汰赛
        bRet = battleSt
    end
    return bRet
end

-- 是否开启
function kingBattleVoApi:isOpen()
    local st = self:getMatchSt()
    if st > 0 then
        local et = st + self:getCfg("allDays") * self:getOneDayTimes()
        if base.serverTime >= st and base.serverTime < et then
            return true
        end
    end
    return false
end

-- 是否进行中
function kingBattleVoApi:isStart()
    return self:getTimeLV() > 0
end

-- 当前阶段 0未开启 1准备期 大于10为战斗期
function kingBattleVoApi:getTimeLV()
    if self:isOpen() == false then
        return 0, 0
    end
    local cfg=self:getCfg()
    local oneDayTimes = 3600 * 24
    local curTime = base.serverTime
    local time1 = self:getStartTime() + cfg.prepareDays * oneDayTimes -- 准备期截止时间
    local time2 = time1 + (cfg.fightDays - 1) * oneDayTimes + cfg.fightTime[2][1] * 3600 + cfg.fightTime[2][2] * 60 -- 战斗期截止时间(最后一天的22点)
    -- 0=未开启 1=准备期 2=展示期 大于10为战斗期
    local status, leftTime, totalTime = 0, 0, 0
    if curTime < self:getStartTime() then -- 未开启
    elseif curTime < time1 then -- 准备期
        status = 1
        leftTime = time1 - curTime
    elseif curTime < time2 then -- 战斗期 status大于10就是战斗期 11为第一天的休战期 12为第一天的开战期 以此类推 51为第五天的休战期 .... 
        status = 11 -- 默认休战
        for day = 1, cfg.fightDays, 1 do
            -- 当天的零点
            local tmp = G_getWeeTs(time1 + (day - 1) * oneDayTimes)
            -- 当天的24点
            local tmpEnd = tmp + oneDayTimes
            local fightStartTime = tmp + cfg.fightTime[1][1] * 3600 + cfg.fightTime[1][2] * 60
            local fightEndTime = tmp + cfg.fightTime[2][1] * 3600 + cfg.fightTime[2][2] * 60
            if curTime >= tmp and curTime < tmpEnd then
                if curTime >= fightStartTime and curTime < fightEndTime then -- 开战期
                    status = day * 10 + 2
                    leftTime = fightEndTime - curTime
                else -- 休战期
                    status = day * 10 + 1
                    if curTime < fightStartTime then
                        leftTime = fightStartTime - curTime
                    elseif curTime > fightEndTime then
                        local lastFightStartTime = fightStartTime + oneDayTimes
                        leftTime = lastFightStartTime - curTime
                    end
                end
                do break end
            end 
        end
    end
    -- print(" 海域争霸 当前赛场状态 = ",status,GetTimeStrForFleetSlot(leftTime))
    return status, leftTime, totalTime
end

function kingBattleVoApi:getTimeScheduleTotal()
    local bRet = 1 -- 准备期压缩到一个格子
    bRet = bRet + self:getCfg("fightDays")
    return bRet
end

function kingBattleVoApi:getTimeSchedule()
    local oneDayTimes = 3600 * 24
    local total = self:getTimeScheduleTotal() * oneDayTimes -- 准备期压缩到一个格子
    local status, leftTime, totalTime = self:getTimeLV()
    local bRet = 0
    if status and status > 0 then
        if status == 1 then -- 准备期
            local time = base.serverTime - self:getStartTime()
            time = time / self:getCfg("prepareDays")
            bRet = time / total
        else
            -- 准备期减去1天，对应格子数量
            bRet = (base.serverTime - self:getStartTime() - (self:getCfg("prepareDays") - 1)*oneDayTimes) / total
        end
    end
    return bRet
end

function kingBattleVoApi:getScheduleBarPic()
    return "seaWar_proBkg4.png","seaWar_pro4.png",170
end

function kingBattleVoApi:getStatusStr()
    local bRet = ""
    local status, leftTime = self:getTimeLV()
    if status > 0 then
        bRet = getlocal("serverSeaWarTeam_timeLeft", {GetTimeStrForFleetSlot(leftTime)})
    else
        bRet = getlocal("serverSeaWarTeam_notOpen")
    end
    return bRet
end

function kingBattleVoApi:checkIsPrepare()
    if self:getTimeLV() == 1 then
        return true
    else
        return false
    end
end

-- 是否进入战斗期 战斗期分 1休战期 2开战期
function kingBattleVoApi:checkIsBattle()
    if self:getTimeLV() > 10 then
        return true
    else
        return false
    end
end

-- 是否可以攻击 判断开战期和休战期  休战期无法进攻
function kingBattleVoApi:checkCanAttack()
    local status = self:getTimeLV()
    if status < 10 then -- 非战斗期
        return false
    end
    local statusSub = status % 10
    if statusSub == 2 then
        -- 查看名单
        if self:checkIsMember() == false then
            return false
        end
        return true
    else
        return false -- 休战期
    end
end

-- 获取当前为战斗期第几天,如果不是战斗期返回0
function kingBattleVoApi:getBattleCurDay()
    if self:checkIsBattle() then
        return math.floor(self:getTimeLV() / 10)
    end
    return 0
end

-- 是否进入展示期
function kingBattleVoApi:checkIsDisplay()
    if self:getTimeLV() == 2 then
        return true
    else
        return false
    end
end

-- 在玩法开启，匹配完成，战斗开启，这三个阶段会播放一个的特效提示
function kingBattleVoApi:getBtnEffState()
    return nil
end

function kingBattleVoApi:getSelfTotalScore()
    local bRet = 0
    for i=1,2 do
        bRet = bRet + self:getDayScore(1, i)
    end
    return bRet
end

-- 获取攻击部队预设的船数量 idx为空则返回6个位置的船数量
function kingBattleVoApi:getSetTroopNum(targetTime,idx)
    local bRet = {0,0,0,0,0,0}
    if self.userData and self.userData.mtroops then
        local addNum = self:getAddTroopsNum(targetTime)
        for k, v in pairs(self.userData.mtroops) do
            bRet[k] = v + addNum
        end
    end
    if idx then
        return bRet[idx]
    else
        return bRet
    end
end

-- 获取首次造成损耗的时间戳,如果恢复完成，则时间戳会重置为0
function kingBattleVoApi:getLastRepairTime()
    local bRet = 0
    if self.userData and self.userData.repair then
        bRet = self.userData.repair
    end
    return bRet
end

-- 获取进攻部队恢复的时间周期 (全局生效，所以不用判断生效时间)
function kingBattleVoApi:getRecoverTime()
    local time = self:getCfg("recoverTroops")[1]
    if self:checkBuffActive("bf222") then
        local cfg = self:getBuffCfg("bf222")
        time = time - cfg.value[1]
    end
    return time
end

function kingBattleVoApi:getRecoverMaxNum()
    local cfgNum = self:getCfg("recoverTroops")[2]
    return math.ceil(1 / cfgNum)
end

-- 获取进攻部队目标时间的恢复量
-- troopIdx:阵型几号位 
-- targetTime:目标时间
function kingBattleVoApi:getRecoverNum(troopIdx,targetTime,prepareSet)
    local cfgNum = self:getCfg("recoverTroops")[2]
    if troopIdx == nil then
        return cfgNum
    end
    local total = nil 
    if prepareSet and prepareSet[troopIdx] then
        total = prepareSet[troopIdx]
    else
        total = self:getSetTroopNum(targetTime,troopIdx)
    end
    local recoverNum = total * cfgNum
    if recoverNum > 0 and recoverNum < 1 then
        recoverNum = 1
    else
        recoverNum = math.floor(recoverNum)
    end
    for k,v in pairs(self:getCfg("extraRecoverBuff")) do
        if self:checkBuffActive(v, targetTime) then
            local cfg = self:getBuffCfg(v)
            recoverNum = recoverNum + cfg.value[1]
        end   
    end
    return recoverNum
end

function kingBattleVoApi:getAddTroopsNum(targetTime)
    local bRet = 0
    for k,v in pairs(self:getCfg("addTroopBuff")) do
        if self:checkBuffActive(v, targetTime) then
            local cfg = self:getBuffCfg(v)
            bRet = bRet + cfg.value[1]
        end   
    end
    return bRet
end

-- 是否显示攻击部队恢复倒计时
function kingBattleVoApi:checkShowTroopResume(targetTroops)
    local time = self:getLastRepairTime()
    if time > 0 and self:checkCanSetTroops(true) == false then
        -- 距离战损的时间间隔
        local goneTime = base.serverTime - time
        -- 恢复一次需要的时间
        local recoverTime = self:getRecoverTime()
        -- 恢复的次数
        local resumeTimes = math.floor(goneTime / recoverTime)
        -- 当前的部队数量
        local curTroops = targetTroops or tankVoApi:getTankTroopsByType(G_FIGHT_TYPE_kingBattle1, true)
        -- 每个号位恢复的总数量
        local bRet = {0,0,0,0,0,0}
        local allRepair = true
        -- 恢复次数大于0
        -- print("恢复次数 == ",resumeTimes,recoverTime,goneTime)
        if resumeTimes > 0 then
            if resumeTimes > self:getRecoverMaxNum() then
                resumeTimes = self:getRecoverMaxNum()
            end
            -- 遍历恢复次数
            for times = 1, resumeTimes, 1 do
                local targetTime = time + (times * recoverTime)
                -- 预设部队的原始数量
                local totalTroops = self:getSetTroopNum(targetTime)
                -- 遍历6个号位
                for troopIdx, troopNum in pairs(totalTroops) do
                    -- 当前部队此号位的船数量
                    local curTroopNum = curTroops[troopIdx][2]
                    if curTroopNum then
                        if troopNum > 0 and curTroopNum < troopNum then
                            -- 此次的恢复量
                            local recoverNum = self:getRecoverNum(troopIdx,targetTime,totalTroops)
                            -- print("此次的恢复量 == ",recoverNum,troopNum,troopIdx,times,targetTime)
                            bRet[troopIdx] = bRet[troopIdx] + recoverNum
                            if (curTroopNum + bRet[troopIdx]) > troopNum then
                                bRet[troopIdx] = troopNum - curTroopNum
                            end
                        end
                        if times == resumeTimes then -- 最后一次 判断此号位是否恢复满
                            -- print("最后一次 == ",curTroopNum,bRet[troopIdx],troopNum)
                            if (curTroopNum + bRet[troopIdx]) < troopNum then
                                allRepair = false
                            end
                        end
                    end
                end
            end
        else
            -- 预设部队的原始数量
            local totalTroops = self:getSetTroopNum(base.serverTime)
            -- 遍历6个号位
            for troopIdx, troopNum in pairs(totalTroops) do
                -- 当前部队此号位的船数量
                local curTroopNum = curTroops[troopIdx][2]
                if curTroopNum and curTroopNum < troopNum then
                    allRepair = false
                    do break end
                end
            end
        end
        return allRepair == false, bRet
    end
    return false
end

-- 获取攻击部队增加的带兵量
function kingBattleVoApi:getAddTroopNum(targetTime)
    local bRet = 0
    local buffList = self:getCfg("addTroop")
    for k,v in pairs(buffList) do
        if self:checkBuffActive(v, targetTime) == true then
            local cfg = self:getBuffCfg(v)
            bRet = bRet + cfg.value[1]
        end
    end
    return bRet
end

-- 获取进攻部队恢复时间
function kingBattleVoApi:getResumeTroopTime()
    local time = -100
    local times = nil
    local recoverTime = self:getRecoverTime()
    local recoverNum = self:getRecoverNum() * 100
    if self:checkShowTroopResume() then
        local goneTime = base.serverTime - self:getLastRepairTime()
        time = recoverTime - (goneTime % recoverTime)
        times = math.floor(goneTime / recoverTime)
    end
    return time, recoverNum, recoverTime, times
end

function kingBattleVoApi:checkCanSetTroops(noTip)
    if self:checkIsMember() == false then
        if noTip ~= true then
            G_showTipsDialog(getlocal("kingBattle_matchPrompt1"))
        end
        return false
    end
    if self:checkIsPrepare() == false then
        if noTip ~= true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_autoDefenderPrompt"),28)
        end
        return false
    end
    return true
end

function kingBattleVoApi:initTroopPool()
    if self.userData and self.userData.atpool then
        tankVoApi:setFleetBuyPool(G_FIGHT_TYPE_kingBattle1,self.userData.atpool)
    end
    if self.userData and self.userData.dtpool then
        tankVoApi:setFleetBuyPool(G_FIGHT_TYPE_kingBattle2,self.userData.dtpool)
    end
    if self.userData and self.userData.respool then
        tankVoApi:setFleetBuyPool(G_FIGHT_TYPE_kingBattle3,self.userData.respool)
    end
end

-- 获取防守后备可以使用的所有舰队
function kingBattleVoApi:getTroop3CanUseFleets()
    local bRet = {}
    local rate = self:getCfg("exchangeTroops")
    local all = tankVoApi:getAllTanks()
    local pool = tankVoApi:getFleetBuyPool(G_FIGHT_TYPE_kingBattle3) -- 防守后备部队池，已经兑换过的，不需要再消耗
    for id, v in pairs(all) do
        bRet["a"..id] = v[1] * rate -- 目前拥有的舰队，可以按rate倍数兑换
    end
    for key, v in pairs(pool) do
        if bRet[key] == nil then
            bRet[key] = v
        else
            bRet[key] = v + bRet[key]
        end
    end
    return bRet
end

-- 获取用于展示的舰队池数据 将哈希表转换成FormatItem
function kingBattleVoApi:getFleetPoolForDisplay(troopType)
    local pool = tankVoApi:getFleetBuyPool(troopType)
    local tb = {}
    for k,v in pairs(pool) do
        local vo = {}
        vo[k]=v
        local id = tonumber(RemoveFirstChar(k))
        vo.index = tonumber(tankCfg[id].sortId or 0) * (-1)
        table.insert(tb, vo)
    end
    local tmp = {}
    tmp.o = tb
    return FormatItem(tmp)
end

-- 返回的第一位数据是自己军团的，第二位是对方军团
function kingBattleVoApi:getAllianceInfo(checkFlag)
    local selfData, otherData = nil, nil
    if self.scoreData then
        for k,v in pairs(self.scoreData) do
            if G_checkIsSameString(v[1],self:getPlatId()) and G_checkIsSameString(v[2],base.curZoneID) and G_checkIsSameString(v[3],playerVoApi:getPlayerAid()) then
                selfData = v
            else
                otherData = v
            end
        end
    end
    if checkFlag == true then
        if selfData == nil or self:isStart() == false then
            selfData = self:getNullData()
        end
        if otherData == nil then
            otherData = self:getNullData()
        end
    end
    return selfData, otherData
end

-- 活动不可参加的状态码
function kingBattleVoApi:getUnlockStatus()
    local bRet = 0
    if self:isStart() == false then -- 未到开启时间
        bRet = 1
    elseif self:getAllianceInfo() == nil then
        bRet = 2
    end
    local promptStr = getlocal("serverSeaWarTeam_lockPrompt"..bRet)
    return bRet, promptStr
end

function kingBattleVoApi:checkShow(showTip)
    local status, promptStr = self:getUnlockStatus()
    if status > 0 then
        if showTip == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),promptStr,28)
        end
        return false
    else
        return true
    end
end

function kingBattleVoApi:addBuiding(parent, info, clickBuildHandler, layerNum, beKilled)
    local buildPos = ccp(info.pos.x-25, info.pos.y)
    if beKilled ~= nil then
        if G_SH == 1250 then
            buildPos.y = buildPos.y + 60
        elseif G_SH == 1136 then
            buildPos.y = buildPos.y - 15
        end
    end
    local idx=info.index
    local eType = idx < 5 and 1 or 2 -- 1=我方 2=敌方
    local bType = idx % 4 == 0 and 1 or 2 -- 1=大建筑 2=小建筑

    local buildSp=G_addSp(parent, buildPos, "seaWar_mainBuild"..eType..bType..".png", {tag=idx, layerNum=layerNum, touchNum=3, callFun=clickBuildHandler, anchorCcp=ccp(0.5, 0.5), childNum=1})

    local numBkg=G_addSp(buildSp, ccp(G_getW(buildSp)*0.5, G_getH(buildSp)*0.2), "seaWar_main_lbBkg.png", {tag=idx, layerNum=layerNum, touchNum=3, callFun=clickBuildHandler, anchorCcp=ccp(0.5, 1), childNum=1})
    G_addLb(numBkg, G_getC(numBkg), info.numStr, 20, {anchorCcp=ccp(0.5,0.5)})
    if info.numStr == "" then
        numBkg:setVisible(false)
    end
    if beKilled then
        buildSp:setColor(G_ColorGray)
    end

    local nameBkg=G_addSp(buildSp, ccp(G_getW(buildSp)*0.5, G_getPy(numBkg)-G_getH(numBkg)), "seaWar_main_nameBkg"..eType..".png", {tag=idx, layerNum=layerNum, touchNum=3, callFun=clickBuildHandler, anchorCcp=ccp(0.5, 1), childNum=1})
    G_addWrapLb(nameBkg, ccp(30, G_getH(nameBkg)*0.5), getlocal("serverSeaWarTeam_main_roadName"..idx), G_getLS(20,14), G_getW(nameBkg)-32, {anchorCcp=ccp(0,0.5), lbType="center"})

    local rbkg=G_addSp(nameBkg, ccp(0, G_getH(nameBkg)*0.5), "seaWar_main_icon"..eType..".png", {tag=idx, layerNum=layerNum, touchNum=3, callFun=clickBuildHandler, anchorCcp=ccp(0.5, 0.5), childNum=1})
    G_addSp(rbkg, getCenterPoint(rbkg), "seaWar_buildFlag"..(3-bType)..".png", {noTouch=true, scale=0.7,anchorCcp=ccp(0.5, 0.5), childNum=1})

    return buildSp
end

-- 获取当前选择的路线id
function kingBattleVoApi:getCurSelectRoad()
    local bRet = 0
    if self.userData and self.userData.line and self.userData.line[1] then
        bRet = self.userData.line[1]
    end
    return bRet
end

-- 获取上次选择路线的cd结束时间
function kingBattleVoApi:getLastSelectRoadTime()
    local bRet = 0
    if self.userData and self.userData.line and self.userData.line[2] then
        bRet = self.userData.line[2]
    end
    return bRet
end

function kingBattleVoApi:getSelectRoadLeftTime()
    local last = self:getLastSelectRoadTime()
    local bRet = last - base.serverTime
    return bRet
end

function kingBattleVoApi:getAllianceCitySchedule(data)
    local selfData, otherData = self:getAllianceInfo()
    local function handler(target)
        local cur,total = 0,0
        if target and target[7] then
            total = SizeOfTable(target[7])
            cur = total
            for k, v in pairs(target[7]) do
                if v[1] and v[1] > 0 and v[1] < base.serverTime then
                    cur = cur - 1
                end
            end
        end
        return cur, total
    end
    if selfData and data[1] == selfData[1] and data[2] == selfData[2] and data[3] == selfData[3] then
        return handler(selfData)
    else
        return handler(otherData)
    end
end

function kingBattleVoApi:getEquipSkillList()
    local bRet = {}
    if self.allianceData and self.allianceData.skill then
        bRet = self.allianceData.skill
    end
    return bRet
end

function kingBattleVoApi:getSkillSelected(sid)
    local equip = self:getEquipSkillList()
    local key = tonumber(sid) == nil and sid or "s"..sid
    if equip[key] then
        return true
    else
        return false
    end
end

function kingBattleVoApi:getCurEnergy()
    local bRet = 0
    if self.allianceData and self.allianceData.energy then
        bRet = self.allianceData.energy
    end
    local time = base.serverTime - self:getEnergyLastTime()
    local cfg = self:getCfg("recoverEnergy")
    local addNum = math.floor(time / cfg[1]) * cfg[2]
    bRet = bRet + addNum
    if bRet >= self:getCfg("maxEnergy") then
        bRet = self:getCfg("maxEnergy")
    end
    return bRet
end

function kingBattleVoApi:getEnergyLastTime()
    local bRet = 0
    if self.allianceData and self.allianceData.energycd then
        bRet = self.allianceData.energycd
    end
    return bRet
end

function kingBattleVoApi:getEnergySchedule()
    local time = base.serverTime - self:getEnergyLastTime()
    local cfg = self:getCfg("recoverEnergy")
    local totalTime = cfg[1]
    local goneTime = time % cfg[1]
    local bRet = goneTime / totalTime
    if self:getCurEnergy() >= self:getCfg("maxEnergy") then
        bRet = 1
    end
    return bRet
end

function kingBattleVoApi:getSkillStatus(sid)
    local list = self:getEquipSkillList()
    local key = tonumber(sid) == nil and sid or "s"..sid
    local skill = list[key]
    if skill and skill[1] and skill[1]>0 and skill[1]>base.serverTime then
        return 1, skill[1]-base.serverTime
    end
    return 0 -- 未使用
end

function kingBattleVoApi:getSkillCfg(sid)
    local cfg = self:getCfg("skillList")
    if cfg[1][sid] then
        return cfg[1][sid]
    end
    if cfg[2][sid] then
        return cfg[2][sid]
    end
end

function kingBattleVoApi:getSkillNameStr(sid)
    return getlocal("serverSeaWarTeam_skillName_"..sid)
end

function kingBattleVoApi:getShopResetTime()
    local time = 0
    if self.userData and self.userData.shopt then
        time = self.userData.shopt + self:getCfg("shopRefreshDays") * 86400
    end
    return time
end

function kingBattleVoApi:getShopRefreshLeftTime()
    local time = self:getShopResetTime()
    local bRet = time - base.serverTime
    if bRet < 0 then
        bRet = 0
    end
    return bRet
end

function kingBattleVoApi:refreshShopResetTime()
    if self:getShopResetTime() < base.serverTime then
        if self.userData and self.userData.shopt then
            self.userData.shopt = self.userData.shopt + self:getCfg("shopRefreshDays") * 86400
            self.userData.shop = {}
        end
    end
end

function kingBattleVoApi:getCoinNum()
    local coins = 0
    if self.userData and self.userData.coins then
        coins = self.userData.coins
    end
    return coins
end

function kingBattleVoApi:getShopBuyNum(key)
    local num = 0
    if self.userData and self.userData.shop and self.userData.shop[key] then
        num = self.userData.shop[key]
    end
    return num
end

function kingBattleVoApi:getBothData(tType)
    local data1, data2 = self:getAllianceInfo()
    if tType == 1 then
        return data1
    else
        return data2
    end
end

-- 获取路线内据点战败情况数字
function kingBattleVoApi:getCityNumStatus(tType,road)
    local roadCfg = self:getCfg("overviewMap")[road]
    local total = roadCfg.buildingNums
    local cur = total
    local function checkFire(buildKey)
        local data = self:getBothData(tType)
        local bRet = false
        if data and data[7] then
            local cityData = data[7][buildKey]
            if cityData and cityData[1] and cityData[1] > 0 and cityData[1] < base.serverTime then
                bRet = true
            end
        end
        return bRet
    end
    for k,v in pairs(roadCfg.buildings) do
        if checkFire(v) == true then
            cur = cur - 1
        end
    end
    return cur, total
end

-- idx: 取第几位数据
function kingBattleVoApi:getBuildData(buildKey, idx)
    local bRet = nil
    if self.mapData and self.mapData[buildKey] then
        if idx and self.mapData[buildKey][idx] then
            bRet = self.mapData[buildKey][idx]
        else
            bRet = self.mapData[buildKey]
        end
    end
    return bRet
end

function kingBattleVoApi:setBuildData(buildKey,idx,value)
    if self.mapData and self.mapData[buildKey] and self.mapData[buildKey][idx] then
        self.mapData[buildKey][idx] = value
    end
end

-- 获取建筑的显示状态，0=未解锁 1=守军 2=漂雷 3=燃烧 4=摧毁
function kingBattleVoApi:getBuildStatus(buildKey)
    local bRet = self:getBuildData(buildKey, 1)
    if bRet == nil then
        return 0
    end
    if bRet > 2 then
        return bRet
    end
    local cfg = self:getBuildCfg(buildKey)
    local okNum = 0
    if cfg.preBid then
        for k, v in pairs(cfg.preBid) do
            if self:getBuildData(v, 1) == 4 then
                okNum = okNum + 1
                if okNum >= cfg.preNeed then
                    do break end
                end
            end
        end
        if okNum < cfg.preNeed then
            bRet = 0
        end
    end
    return bRet
end

-- 获取
function kingBattleVoApi:getBuildStatusStr(buildKey)
    local status = self:getBuildStatus(buildKey)
    return getlocal("serverSeaWarTeam_buildStatus"..status)
end

function kingBattleVoApi:getLineShow(buildKey)
    if self:getBuildStatus(buildKey) == 4 then
        return true
    else
        return false
    end
end

function kingBattleVoApi:getMapHeadBgType(buildKey)
    local uid = self:getBuildData(buildKey, 2)
    if uid == 0 then
        return 1
    end
    if uid == playerVoApi:getUid() then
        return 2
    end
    return 3
end

function kingBattleVoApi:getBuildCfg(buildKey)
    return self:getCfg("buildingList")[buildKey]
end

function kingBattleVoApi:getBuildType(buildKey)
    local cfg = self:getBuildCfg(buildKey)
    return cfg.bType
end

function kingBattleVoApi:getSelfBuffNum()
    local tmp = self:getCurBuffList()
    if tmp then
        return SizeOfTable(tmp)
    end
    return 0
end

function kingBattleVoApi:getBuildName(buildKey)
    return getlocal("serverSeaWarTeam_mapBuildName_"..buildKey)
end

function kingBattleVoApi:getBuildTypeStr(buildType)
    return getlocal("serverSeaWarTeam_buildType_"..buildType)
end

function kingBattleVoApi:setDisplayTroopData(tmpTroop)
    if tmpTroop == nil then
        tmpTroop = {}
    end
    if tmpTroop then 
        if tmpTroop.fleetInfo then
            for k, v in pairs(tmpTroop.fleetInfo) do
                if v and v[1] and v[2] then
                    local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                    local num=tonumber(v[2])
                    tankVoApi:setTanksByType(G_troopType_kingBattle_other,k,tid,num)
                else
                    tankVoApi:deleteTanksTbByType(G_troopType_kingBattle_other,k)
                end
            end
        else
            for k=1,6,1 do
                tankVoApi:deleteTanksTbByType(G_troopType_kingBattle_other,k)
            end
        end
        if tmpTroop.hero then
            for k, v in pairs(tmpTroop.hero) do
                heroVoApi:setTroopsByPos(k,v,G_troopType_kingBattle_other)
            end
        else
            for k=1,6,1 do
                heroVoApi:deletTroopsByPos(k,G_troopType_kingBattle_other)
            end
        end
        if tmpTroop.heroList then
            heroVoApi:setHeroListForDisplay(G_troopType_kingBattle_other,tmpTroop.heroList)
        end
        if tmpTroop.se then
            superEquipVoApi:setBattleEquip(G_troopType_kingBattle_other,tmpTroop.se)
        else
            superEquipVoApi:setBattleEquip(G_troopType_kingBattle_other,nil)
        end
        if tmpTroop.plane then
            planeVoApi:setBattleEquip(G_troopType_kingBattle_other,tmpTroop.plane)
        else
            planeVoApi:setBattleEquip(G_troopType_kingBattle_other,nil)
        end
        if tmpTroop.sequipSkill then
            redEquipVoApi:setBattleEquipSkill(G_troopType_kingBattle_other,tmpTroop.sequipSkill)
        else
            redEquipVoApi:setBattleEquipSkill(G_troopType_kingBattle_other,nil)
        end
        if tmpTroop.aitroops then
            AITroopsFleetVoApi:setAITroopsByType(G_troopType_kingBattle_other, tmpTroop.aitroops)
        else
            AITroopsFleetVoApi:deleteAITroopsByType(G_troopType_kingBattle_other)
        end

        GF_setTroops(G_troopType_kingBattle_other, tmpTroop)

        if tmpTroop.airship == nil then
            warAirShipTroopsVoApi:setAirShipId(G_troopType_kingBattle_other, nil)
        end
        if tmpTroop.mecha == nil then
            mechaTroopsVoApi:setMechaId(G_troopType_kingBattle_other, nil)
        end
    end
end

function kingBattleVoApi:getBuildSp(buildKey,callFunc)
    local buildCfg = self:getBuildCfg(buildKey)
    local buildSp = nil
    if callFunc then
        buildSp = LuaCCSprite:createWithSpriteFrameName("seaWar_mapBuild"..buildCfg.bPic..".png",callFunc)
    else
        buildSp = CCSprite:createWithSpriteFrameName("seaWar_mapBuild"..buildCfg.bPic..".png")
    end
    return buildSp
end

function kingBattleVoApi:getMemberList()
    return self.memberList
end

function kingBattleVoApi:getBuffCfg(buffKey)
    return self:getCfg("buffList")[buffKey]
end

function kingBattleVoApi:getBuffValueStr(buffKey)
    local cfg = self:getBuffCfg(buffKey)
    local params = {}
    if cfg.value then
        for k,v in pairs(cfg.value) do
            local str = nil
            -- valueType=buff参数类型（1=数值型，2=百分比型，3=建筑id,4=建筑类型
            if cfg.valueType[k] == 1 then
                str = v
            elseif cfg.valueType[k] == 2 then
                str = (v*100).."%%"
            elseif cfg.valueType[k] == 3 then
                str = self:getBuildName(v)
            elseif cfg.valueType[k] == 4 then
                str = self:getBuildTypeStr(v)
            end
            if str then
                table.insert(params,str)
            end
        end
    end
    return params
end

function kingBattleVoApi:getBuffDescStr(buffKey,paramTb)
    local cfg = self:getBuffCfg(buffKey)
    local str = ""
    if cfg then
        local params = self:getBuffValueStr(buffKey)
        if paramTb then
            if paramTb.buildKey ~= nil then
                params[9] = self:getBuildName(paramTb.buildKey)
            end
        end
        if cfg.attrType then
            params[10] = getlocal("property_"..cfg.attrType) -- 属性名
        end
        str = getlocal("serverSeaWarTeam_buffDesc_"..cfg.bfType,params)
    end
    return str
end

function kingBattleVoApi:getSkillDescStr(skillKey)
    local cfg = self:getSkillCfg(skillKey)
    local bRet = self:getBuffDescStr(cfg.buffId)
    if cfg.desc then
        local param1 = cfg.useTime and math.floor(cfg.useTime/60) or nil
        local param2 = self:getBuffValueStr(cfg.buffId)[1]
        local tmp = getlocal("serverSeaWarTeam_skillDesc_"..cfg.desc,{param1, param2})
        if cfg.desc == 1 then
            bRet = bRet .. tmp
        else
            bRet = tmp
        end
    end
    return bRet
end

function kingBattleVoApi:checkShowBuffBtnForBuildInfo(buffList)
    for k,v in pairs(buffList) do
        if self:getBuffCfg(v) ~= nil then
            return true
        end
    end
    return false
end

function kingBattleVoApi:getCrossServerIp()
    return self.crossIp
end

function kingBattleVoApi:formatReportList(list)
    local bRet = {}
    for tType, data in pairs(list) do
        if data[3] then
            for k, v in pairs(data[3]) do
                local vo = {}
                vo.zoneid = data[1]
                vo.aid = data[2]
                vo.tType = tType
                vo.uid = v[1]
                vo.name = v[2]
                vo.score = v[3]
                vo.build = v[4]
                vo.time = v[5]
                table.insert(bRet, vo)
            end
        end
    end
    local function sortFunc(a, b)
        if a and b and a.time and b.time then
            return tonumber(a.time) > tonumber(b.time)
        end
        return false
    end
    table.sort(bRet, sortFunc)
    return bRet
end

function kingBattleVoApi:getCoinItem()
    local item = FormatItem(self:getCfg("shopProp"))[1]
    return item
end

function kingBattleVoApi:getTaskData()
    return self.taskData
end

function kingBattleVoApi:checkTaskCompleted(key,idx)
    local data = self:getTaskData()
    local cur,total = 0,0
    local cfg = self:getCfg("taskList")[key][idx]
    total = cfg.value
    if data and data[3] and data[3][key] then
        local times = data[3][key]
        if G_checkIsSameString(key, "t9") == true then
            cur = times["v"..cfg.bType] or 0
            if cur >= total then
                return true,cur,total
            end
        else
            cur = times
            if cur >= total then
                return true,cur,total
            end
        end
    end
    return false,cur,total
end

-- 获取任务状态   0=未完成 1=可领奖 2=已领奖
function kingBattleVoApi:getTaskStatus(key,idx)
    local bRet = 0
    -- 先判断是否已领奖
    if self.userData and self.userData.task and self.userData.task[key] and #self.userData.task[key] > 0 then
        for k, v in pairs(self.userData.task[key]) do
            if G_checkIsSameNumber(idx, v) == true then
                bRet = 2
                do break end
            end
        end
    end
    -- 未领奖，判断是否完成
    if bRet ~= 2 and self:checkTaskCompleted(key,idx)==true then
        bRet = 1
    end
    return bRet
end

function kingBattleVoApi:checkTaskHasReward(key)
    local list = self:getCfg("taskList")[key]
    for k,v in pairs(list) do
        if self:getTaskStatus(key,v.index) == 1 then
            return true
        end
    end
    return false
end

function kingBattleVoApi:checkTaskCanReward()
    local list = self:getCfg("taskList")
    for k,v in pairs(list) do
        if self:checkTaskHasReward(k) == true then
            return true
        end
    end
    return false
end

-- 获取积分
-- 1天2天 3=总和
-- isAlliance：是否为军团
function kingBattleVoApi:getDayScore(tType, day, isAlliance)
    local bRet = 0
    local data = self:getTaskData()
    local dataIdx = isAlliance == true and 5 or 6
    if data and data[tType] then
        if day == 3 then
            for i=1,2,1 do
                bRet = bRet + data[tType][dataIdx][i] or 0
            end
        else
            bRet = data[tType][dataIdx][day] or 0
        end
    end
    return bRet
end

function kingBattleVoApi:getRankList(tType,idx)
    local bRet = {}
    if self.rankList and self.rankList[tType] and self.rankList[tType][idx] then
        bRet = self.rankList[tType][idx]
    end
    return bRet
end

function kingBattleVoApi:getMyRankData()
    local list = self:getRankList(1,1)
    for k, v in pairs(list) do
        if G_checkIsSameNumber(v[1], playerVoApi:getUid()) == true then
            local tmp = G_clone(v)
            tmp[8] = k
            return tmp
        end
    end
    -- 默认自己的数据
    local pic2 = playerVoApi:getPicOther()
    return {playerVoApi:getUid(), playerVoApi:getPlayerName(), playerVoApi:getPic(), pic2[1] or "", pic2[2] or "", playerVoApi:getPlayerPower(), 0}
end

-- idx: 积分明细 1~4为分类 5=总和
function kingBattleVoApi:getRankVsScore(tType,idx,mySelf)
    local data = self:getRankList(tType,mySelf == true and 3 or 2)
    local bRet = 0
    if data then
        for k,v in pairs(data) do
            if idx == 5 then -- 军团才有总和，3类，自己的明细是四类
                for i=1,3,1 do
                    bRet = bRet + (v["i"..i] or 0)
                end
            else
                bRet = bRet + (v["i"..idx] or 0)
            end
        end
    end
    return bRet
end

-- 帮助文字
function kingBattleVoApi:getHelpContentList(showType)
    local list = {}
    local colorList = {}
    local temNum = 20
    local headStr = "kingBattle_help"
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
                            if titleIndex==2 and subtitleIndex==2 and contentIndex==1 then
                                param = {peakArenaCfg.main.settlementTime[1],peakArenaCfg.main.settlementTime[2],"0","00"}
                            elseif titleIndex==2 and subtitleIndex==2 and contentIndex==2 then
                                param = {peakArenaCfg.main.freeChance}
                            elseif titleIndex==2 and subtitleIndex==4 and contentIndex==2 then
                                param = {0}
                            elseif titleIndex==2 and subtitleIndex==6 and contentIndex==1 then
                                param = {peakArenaCfg.main.attLimit}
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

-- 检测该建筑是否可以被使用技能
function kingBattleVoApi:checkCanBeSkilled(buildKey)
    if self:getBuildStatus(buildKey) == 1 or self:getBuildStatus(buildKey) == 2 then
        return true
    end
    return false
end

-- 设置攻击部队  是否兑换
function kingBattleVoApi:checkRate()
    if self:getCfg("exchangeATroops") == -1 then
        return false
    else
        return true
    end
end

-- 过滤掉5.5级以下的船
-- troopType:此参数非空，则需要增加已兑换的船
function kingBattleVoApi:fleetFilter(troop,troopType)
    local lv = self:getCfg("troopMinLv")
    local bRet = {}
    for k,v in pairs(troop) do
        local cfg = tankCfg[k]
        if cfg.troopLevel >= lv then
            bRet[k] = v
        end
    end
    if troopType then
        local pool = tankVoApi:getFleetBuyPool(troopType)
        for k,v in pairs(bRet) do
            local key = "a"..k
            if pool[key] then
                v[1] = v[1] + pool[key]
            end
        end
    end
    return bRet
end

-- 刷新当前生效的buff，失效的过滤掉
function kingBattleVoApi:refreshCurBuffList()
    self.curBuffList = {}
    local tmp = self:getBuffList()
    for k, v in pairs(tmp) do
        if self:checkBuffActive(k) == true then
            self.curBuffList[k] = v
        end
    end  
end

-- 获取原始buff数据
function kingBattleVoApi:getBuffList(buffKey)
    if self.buffList then
        if buffKey then
            return self.buffList[buffKey]
        else
            return self.buffList
        end
    end
end

-- 获取当前生效的buff
function kingBattleVoApi:getCurBuffList(buffKey)
    if buffKey then
        return self.curBuffList[buffKey]
    else
        return self.curBuffList
    end
end

-- 获取buff配置的持续时间
function kingBattleVoApi:getBuffDuration(buffKey)
    local cfg = self:getBuffCfg(buffKey)
    return cfg.duration
end

function kingBattleVoApi:getBuffStartTime(buffKey)
    local vo = self:getBuffList(buffKey)
    if vo then
        return vo[1]
    end
end

-- 获取buff结束时间，如果是永久生效则返回nil
function kingBattleVoApi:getBuffEndTime(buffKey,st)
    local d = self:getBuffDuration(buffKey)
    if d then
        return st + d
    end
end

-- 判断buff是否生效
function kingBattleVoApi:checkBuffActive(buffKey, targetTime)
    local vo = self:getBuffList(buffKey)
    if vo then
        -- targetTime：判断的目标时间，如果没传则用当前时间戳
        local time = targetTime or base.serverTime
        local st = vo[1] -- 生效时间
        if st > 0 then
            if time >= st then
                local et = self:getBuffEndTime(buffKey,st)
                if et then
                    if time < et then
                        return true
                    end
                else
                    -- 永久生效
                    return true
                end
            end
        else
            -- 永久生效
            return true
        end
    end
    return false
end

function kingBattleVoApi:checkCanUseSkill(sid,noTips)
    local skillKey = "s" .. sid
    local cfg = self:getSkillCfg(skillKey)
    if cfg.isActive ~= 1 then
        return false
    end
    if cfg.needEnergy and self:getCurEnergy() < cfg.needEnergy then
        if noTips ~= true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_skillPrompt2"),28)
        end
        return false
    else
        return true
    end
end

function kingBattleVoApi:removeBuildDefender(buildKey)
    -- print("removeBuildDefender == ",buildKey)
    if buildKey then
        local buildData = self:getBuildData(buildKey)
        -- G_dayin(self.mapData)
        if buildData then
            buildData[2] = 0
        end
        -- G_dayin(self.mapData)
    end
end

function kingBattleVoApi:addMainBuildData(data)   
    local tmp = {}
    for k,v in pairs(data) do
        if v == 1 then
            tmp[k] = {4} -- 已摧毁
        else
            tmp[k] = {2} -- 未摧毁
        end
    end
    self:refreshMapData(tmp)
end

function kingBattleVoApi:getBuildRoad(buildKey)
    return self:getBuildCfg(buildKey)["route"]
end

-- 前端发送同步消息 201
function kingBattleVoApi:syncData(sType,paramTb)
    -- 给军团其他玩家同步数据
    local params={aid=playerVoApi:getPlayerAid(),uid=playerVoApi:getUid()}
    if sType==201 then -- 建筑燃烧
        params.mapInfo = paramTb.mapInfo
    end
    local channelType = playerVoApi:getPlayerAid()+1
    chatVoApi:sendUpdateMessage(sType,params,channelType)
end

-- 前端收取同步消息 201
function kingBattleVoApi:reciveData(sType,params)
    print("海域争霸 收到消息",sType)
    G_dayin(params)
    if G_checkIsSameNumber(params.aid,playerVoApi:getPlayerAid())==false then
        print("该消息非本军团成员发送，不同步")
        do return end
    end
    if G_checkIsSameNumber(params.uid,playerVoApi:getUid())==true then
        print("该消息为自己发送，不同步")
        do return end
    end
    if sType==201 then -- 建筑燃烧
        if params.mapInfo then
            self:refreshMapData(params.mapInfo)
            local buildList = {}
            for k,v in pairs(params.mapInfo) do
                table.insert(buildList,k)
            end
            local data = {flag=1, buildList=buildList}
            eventDispatcher:dispatchEvent("kingBattle.map.refresh",data)
        end
    end 
end

function kingBattleVoApi:getBattleEnemyName(name)
    if string.sub(name,1,4) == "sswt" then
        return getlocal("serverSeaWarTeam_battleNpc"),true
    else
        return name
    end
end

-- 准备期不显示对手数据，用空对手
function kingBattleVoApi:getNullData()
    return { 0, 0, 0, getlocal("world_war_landType_unknow"), {1,1,1,1}, 0, "-/-" }
end

function kingBattleVoApi:getAllianceNameStr(data,noNextLine)
    local bRet = ""
    if data then
        if data[1] and data[2] and data[1] ~= 0 and data[2] ~= 0 then -- 平台名和服务器id
            bRet = self:getPlatNameStr(data[1]) .. "-S" .. data[2]
        end
        if data[4] then
            if bRet ~= "" then
                if noNextLine == true then
                    bRet = bRet .. " "
                else
                    bRet = bRet .. "\n"
                end
            end
            bRet = bRet .. data[4]
        end
    end
    return bRet
end

-- 获取没条路线选择的人数和上限
function kingBattleVoApi:getRoadMemberNum(road)
    local bRet1, bRet2 = 0, 0
    if road < 4 then
        if self.roadMemberNum and self.roadMemberNum[road] then
            bRet1 = self.roadMemberNum[road]
        end
        bRet2 = self:getCfg("overviewMap")[road]["memberLimit"]
    end
    return bRet1, bRet2
end

function kingBattleVoApi:getBuffIconPic(buffkey)
    local cfg = self:getBuffCfg(buffkey)
    if cfg then
        if cfg.icon then
            return "seaWar_buffIcon_"..cfg.icon..".png", "seaWar_skillIcon_bg"..cfg.effectObj..".png"
        end
        if cfg.skill then
            local skillCfg = self:getSkillCfg(cfg.skill)
            return "seaWar_skillIcon_"..cfg.skill..".png", "seaWar_skillIcon_bg"..skillCfg.showType..".png"
        end
    end

end


function kingBattleVoApi:checkBuildInMyRoad(buildKey)
    if self:getCurSelectRoad() > 0 then
        local contains = self:getCfg("overviewMap")[self:getCurSelectRoad()].containBid
        for k,v in pairs(contains) do
            if G_checkIsSameString(v, buildKey) == true then
                return true
            end
        end
    end
    return false
end

function kingBattleVoApi:setTroop3RefreshFlag(flag)
    self.troopNeedRefresh = flag
end

function kingBattleVoApi:getTroop3RefreshFlag()
    return self.troopNeedRefresh
end

function kingBattleVoApi:addTroopInfoBtn(parent,layerNum,pos)
    local rate1=self:getCfg("bdRate")*100
    local rate2=self:getCfg("singleAddRate1")*100
    local rate3=self:getCfg("singleAddRate2")*100
    local rate4=self:getCfg("exchangeATroops")
    local rate5=self:getCfg("exchangeTroops")
    local maxTroopNum = self:getCfg("addLimit")
    local paramTb = {nil, {rate1}, nil, {rate2,rate3}, {maxTroopNum},{rate4,rate5,rate5}}
    G_addInfoBtn(parent, layerNum, pos, 7, "serverSeaWarTeam_setTroop3Info", {paramTb = paramTb, anchorCcp = ccp(0, 1)})
end

-- 通过路线id计算出当前地图的归属方
function kingBattleVoApi:getTypeByRoad(road)
    if road == nil then
        do return end
    end
    local tType = road > 4 and 2 or 1 -- 路线id大于4则为敌方, tType=1代表我方
    local roadNew = road
    if tType == 2 then
        roadNew = road - 4 -- 敌方路线id需要-4
    end
    return tType, roadNew
end

-- 获取当前地图中所有燃烧的建筑key
function kingBattleVoApi:getRoadAllFireBuildKey(road)
    local bRet = {}
    local list = self:getCfg("overviewMap")[road].buildings
    for k,v in pairs(list) do
        if self:getBuildStatus(v) == 3 then
            table.insert(bRet, v)
        end
    end
    return bRet
end

-- 燃烧到时，手动设置成以摧毁
function kingBattleVoApi:fireEndToDestroy(buildKey)
    if self:getBuildStatus(buildKey) == 3 then
        local buildData = self:getBuildData(buildKey)
        if buildData and buildData[4] and tonumber(buildData[4][1]) then
            local time = tonumber(buildData[4][1])
            if time and time <= base.serverTime then
                self:setBuildData(buildKey, 1, 4)
            end
        end
    end
end

-- 检查地方123地图是否打通，mainBuild摧毁就是打通
function kingBattleVoApi:checkEnemyRoadPass(road)
    local data = self:getBothData(2)
    local bRet = false
    if data and data[7] then
        local mainBuild = self:getCfg("overviewMap")[road]["mainBuilding"]
        local cityData = data[7][mainBuild]
        if cityData and cityData[1] and cityData[1] > 0 and cityData[1] < base.serverTime then
            bRet = true
        end
    end
    return bRet
end

-- 目标建筑摧毁，判断后置建筑是否需要解锁，返回需要的建筑
function kingBattleVoApi:getTargetUnlockBuilds(buildKey)
    local list = {}
    local buildList = self:getCfg("buildingList")
    for k,v in pairs(buildList) do
        local hasTarget = false
        local allDestroy = true
        if v.preBid then
            for kk,vv in pairs(v.preBid) do
                if G_checkIsSameString(vv, buildKey) then
                    hasTarget = true
                end
                if self:getBuildStatus(vv) ~= 4 then
                    allDestroy = false
                end
            end
        end
        if hasTarget == true and allDestroy == true then
            table.insert(list, k)
        end
    end
    return list
end

-- 获取是否已经设置攻击和防守部队 
function kingBattleVoApi:checkSetAllTroops()
    local function checkFunc(troopType)
        local troops = tankVoApi:getTanksTbByType(troopType,{noCheck=true})
        for k,v in pairs(troops) do
            if v and type(v) == "table" and #v > 0 then
                return true
            end
        end
        return false
    end
    local flag1 = checkFunc(G_FIGHT_TYPE_kingBattle1)
    local flag2 = checkFunc(G_FIGHT_TYPE_kingBattle2)
    return flag1 and flag2
end

-- 获取海域争霸内部奖励，小组赛和淘汰赛奖励不同
function kingBattleVoApi:getRewardList()
    if self:getBattleStatus() == 1 then
        return self:getCfg("teamRewardList")
    else
        return self:getCfg("kingRewardList")
    end
end

------------------------------ 以下为王者之争新增接口 ------------------------------
-- 外围主界面入口
function kingBattleVoApi:showEnterDialog(layerNum)
    if self:isOpen()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_unlockTip",{getlocal("unionDrill_title"),unionDrillCfg.main.unlocklevel}),28)
        do return end
    end
    -- if allianceVoApi:isHasAlliance()==false then
    --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_alliancePrompt"),28)
    --     do return end
    -- end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleMainDialog"
        local td=kingBattleMainDialog:new()
        local dialog=td:init("kingBattle_dialogBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(0, 90, G_SW, 20),nil,nil,{"kingBattle_btnClose.png","kingBattle_btnClose.png"},getlocal("kingBattle_title"),nil,layerNum,{bgUseParam=true})
        sceneGame:addChild(dialog,layerNum)
    end
    local function initCallBack()
        if self:getBattleStatus() == 2 then
            self:requestScheduleKing(showDialog)
        else
            showDialog()
        end
    end
    self:requestInitData(initCallBack)
end

-- 赛程表
function kingBattleVoApi:showScheduleDialog(layerNum)
    -- if self:getStatus() >= 0 and self:getStatus() <= 2 then
    --     G_showTipsDialog(getlocal("kingBattle_schedulePrompt1"))
    --     do return end
    -- end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleScheduleDialog"
        local td=kingBattleScheduleDialog:new()
        local tabs = {getlocal("kingBattle_scheduleTab1"),getlocal("kingBattle_scheduleTab2"),getlocal("kingBattle_scheduleTab3"),getlocal("kingBattle_scheduleTab4"),}
        local dialog=td:init("kingBattle_dialogBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(0, 90, G_SW, 20),tabs,nil,{"kingBattle_btnClose.png","kingBattle_btnClose.png"},getlocal("kingBattle_funcBtnName1"),nil,layerNum,{bgUseParam=true})
        sceneGame:addChild(dialog,layerNum)

        td:tabClick(0)
    end
    showDialog()
end

-- 竞猜
function kingBattleVoApi:showBetDialog(layerNum)
    local status = self:getBattleStatus()
    if status == 0 then
        G_showTipsDialog(getlocal("kingBattle_betRecordPrompt2"))
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleBetDialog"
        local td=kingBattleBetDialog:new()
        local tabs = {getlocal("kingBattle_betTab1"),getlocal("kingBattle_betTab2")}
        local dialog=td:init("kingBattle_dialogBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(0, 90, G_SW, 20),tabs,nil,{"kingBattle_btnClose.png","kingBattle_btnClose.png"},getlocal("kingBattle_betTitle"),nil,layerNum,{bgUseParam=true,tabPicType=1})
        sceneGame:addChild(dialog,layerNum)
        td:tabClick(0)
    end
    local function scheduleCallBack()
        self:requestBetInit(showDialog)
    end
    if status == 1 then
        kingBattleVoApi:requestScheduleTeam(scheduleCallBack)
    elseif status == 2 then
        kingBattleVoApi:requestScheduleKing(scheduleCallBack,true)
    end
end

-- 竞猜记录
function kingBattleVoApi:showBetRecordSD(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleBetRecordSD"
        local td = kingBattleBetRecordSD:new()
        local params = {layerNum = layerNum, titleStr = getlocal("kingBattle_betRecord"), width = 538, height = 720,}
        td:init(params)
    end
    showDialog()
end

-- 竞猜小界面
function kingBattleVoApi:showBetDownSD(layerNum,allianceInfo,gType,operateCallBack,cellData)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleBetSD"
        local td = kingBattleBetSD:new(gType)
        local params = {layerNum = layerNum, titleStr = getlocal("kingBattle_bet"), width = 538, height = 530, allianceInfo=allianceInfo, cellData=cellData, operateCallBack=operateCallBack}
        td:init(params)
    end
    showDialog()
end

-- 报名排名
function kingBattleVoApi:showSignRankDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleSignRankDialog"
        local td=kingBattleSignRankDialog:new()
        local dialog=td:init("kingBattle_dialogBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(0, 90, G_SW, 20),nil,nil,{"kingBattle_btnClose.png","kingBattle_btnClose.png"},getlocal("kingBattle_signRankTitle"),nil,layerNum,{bgUseParam=true})
        sceneGame:addChild(dialog,layerNum)
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            showDialog()
        end
    end
    socketHelper:kingBattleSignRank(requestCallBack)
end

-- 荣耀厅
function kingBattleVoApi:showHonorDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleHonorDialog"
        local td=kingBattleHonorDialog:new()
        local dialog=td:init("kingBattle_dialogBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(0, 90, G_SW, 20),nil,nil,{"kingBattle_btnClose.png","kingBattle_btnClose.png"},getlocal("kingBattle_honor"),nil,layerNum,{bgUseParam=true})
        sceneGame:addChild(dialog,layerNum)
    end
    if self:getHonorList() == nil then
        self:requestHonorData(showDialog)
    else
        showDialog()
    end
end

-- 战令
function kingBattleVoApi:showOrderDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleOrderDialog"
        local td=kingBattleOrderDialog:new()
        local tabs = {getlocal("kingBattle_orderTab1"), getlocal("kingBattle_orderTab2"), getlocal("kingBattle_orderTab3"), getlocal("kingBattle_orderTab4"), getlocal("kingBattle_orderTab5")}
        local dialog=td:init("kingBattle_dialogBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(0, 90, G_SW, 20),tabs,nil,{"kingBattle_btnClose.png","kingBattle_btnClose.png"},getlocal("kingBattle_order"),nil,layerNum,{bgUseParam=true})
        sceneGame:addChild(dialog,layerNum)

        td:tabClick(0)
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            showDialog()
        end
    end
    socketHelper:kingBattleOrderInit(requestCallBack)
end

-- 科技
function kingBattleVoApi:showTechDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleTechDialog"
        local td=kingBattleTechDialog:new()
        local tabs = {getlocal("kingBattle_techTab1"),getlocal("kingBattle_techTab2"),getlocal("kingBattle_techTab3")}
        local dialog=td:init("kingBattle_dialogBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(0, 90, G_SW, 20),tabs,nil,{"kingBattle_btnClose.png","kingBattle_btnClose.png"},getlocal("kingBattle_techTitle"),nil,layerNum,{bgUseParam=true,tabPicType=1})
        sceneGame:addChild(dialog,layerNum)

        td:tabClick(0)
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if trioWarVoApi:checkOpen() == true then
                trioWarVoApi:requestGetData(showDialog, true)
            else
                showDialog()
            end
        end
    end
    socketHelper:kingBattleTechInit(requestCallBack)
end

-- 科技升级小界面
function kingBattleVoApi:showTechLevelUpSD(layerNum,techType,techKey,operateCallBack)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleTechLevelUpSD"
        local td = kingBattleTechLevelUpSD:new()
        local height = kingBattleVoApi:checkTechCanLevelUp(techKey) == true and 580 or 400
        local params = {layerNum = layerNum, titleStr = getlocal("kingBattle_techName_"..techKey), width = 538, height = height, techType=techType, techKey=techKey, operateCallBack=operateCallBack}
        td:init(params)
    end
    showDialog()
end

-- 商店
function kingBattleVoApi:showShopDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleShopDialog"
        local td=kingBattleShopDialog:new()
        local tabs = {getlocal("kingBattle_shopTab1"),getlocal("kingBattle_shopTab2"),getlocal("kingBattle_shopTab3")}
        local dialog=td:init("kingBattle_dialogBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(0, 90, G_SW, 20),tabs,nil,{"kingBattle_btnClose.png","kingBattle_btnClose.png"},getlocal("kingBattle_shop"),nil,layerNum,{bgUseParam=true,tabPicType=1})
        sceneGame:addChild(dialog,layerNum)
        td:tabClick(0)
    end
    showDialog()
end

-- 外围 报名
function kingBattleVoApi:requestSignNew(callBack)
    if self:checkHasSignUp() == true then
        G_showTipsDialog(getlocal("kingBattle_matchPrompt3"))
        do return end
    end
    local canSignFlag, limitNum = self:checkAllianceCanSign()
    if canSignFlag > 0 then
        G_showTipsDialog(getlocal("kingBattle_signPrompt"..canSignFlag,{limitNum}))
        do return end
    end
    if allianceVoApi:checkIsAllianceManager() == false then
        G_showTipsDialog(getlocal("kingBattle_matchPrompt4"))
        do return end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("alliance_email_title9"))
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:kingBattleSign(requestCallBack)
end

-- 外围 小组赛赛程表
function kingBattleVoApi:requestScheduleTeam(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    local function realSocket()
        socketHelper2:kingBattle_teamSchedule(requestCallBack,1,self.warCfg.bid,self.battleCfg.session,self.warCfg.et)
    end
    self:checkNeedConnectSocket2(realSocket)
end

-- 外围 淘汰赛赛程表
function kingBattleVoApi:requestScheduleKing(callBack,flag)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    if self.kingScheduleList == nil or flag == true then
        local function realSocket()
            socketHelper2:kingBattle_teamSchedule(requestCallBack,2,self.warCfg.bid,self.battleCfg.session,self.warCfg.et)
        end
        self:checkNeedConnectSocket2(realSocket)
    else
        if callBack then
            callBack()
        end
    end
end

-- 外围 竞猜初始化
function kingBattleVoApi:requestBetInit(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:kingBattleBetInit(requestCallBack)
end

-- 外围 竞猜胜负下注
function kingBattleVoApi:requestBetDown(callBack,turn,tIdx,rIdx,num)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:kingBattleBetDown(requestCallBack,turn,tIdx,rIdx,num)
end

-- 外围 猜冠军下注
function kingBattleVoApi:requestBetVictor(callBack,platid,zid,aid,num)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:kingBattleBetVictor(requestCallBack,platid,zid,aid,num)
end

-- 科技升级
function kingBattleVoApi:requestTechLevelUp(callBack,techType,techId,unum)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.kingBattle.reward then
                FormatItem2(sData.data.kingBattle.reward,nil,true)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:kingBattleTechLevelUp(requestCallBack,techType,techId,unum)
end

-- 科技推荐
function kingBattleVoApi:requestTechFocus(callBack,techId)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:kingBattleTechFocus(requestCallBack,techId)
end

-- 熔炉生产
function kingBattleVoApi:requestHeaterProduce(callBack,num)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:kingBattleTechProduce(requestCallBack,num)
end

-- 熔炉收集
function kingBattleVoApi:requestHeaterGet(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.kingBattle.reward then
                FormatItem2(sData.data.kingBattle.reward,nil,true)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:kingBattleTechGet(requestCallBack)
end

-- 商店兑换
function kingBattleVoApi:requestShopBuy(callBack,i,n)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.reward then
                FormatItem2(sData.data.reward,nil,true)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:kingBattleShopBuy(requestCallBack,i,n)
end

-- 获取荣耀厅数据
function kingBattleVoApi:requestHonorData(callBack)
    local httpUrl="http://"..self:getCrossServerIp().."/tank-server/public/index.php/kingbattle/report/hallfame"
    local reqTb = {}
    local retStr=G_sendHttpRequestPost(G_getIsMustHttps(httpUrl),"",reqTb)
    if(retStr~="")then
        print("retStr===",retStr)
        local retData=G_Json.decode(retStr)
        if retData and retData.ret==0 then
            self.honorData = retData.data.hallfame
            if callBack then
                callBack()
            end
        end
    end
end

function kingBattleVoApi:initKingData(data)
    if data then
        if data.teamschedule then
            self.teamScheduleList = data.teamschedule
        end

        if data.kingschedule then
            self.kingScheduleList = data.kingschedule
        end

        if data.applyRank then
            self.signRankList = data.applyRank
        end

        if data.allGuess then -- 猜胜负 全局数据
            self.betWinAllGuess = data.allGuess
        end

        if data.allBet then -- 猜冠军 全局数据
            self.betVictorAllGuess = data.allBet
        end

        if data.servertech then -- 服务器科技
            self.techServerList = data.servertech
        end
    end
end

-- 获取战令配置
function kingBattleVoApi:getActiveCfg(key)
    if kingBattleActiveCfg == nil then
        require "luascript/script/config/gameconfig/kingBattleActiveCfg"
    end
    if key then
        return kingBattleActiveCfg[key]
    else
        return kingBattleActiveCfg
    end
end

-- 获取科技配置
function kingBattleVoApi:getTechCfg(key)
    if kingBattleTechCfg == nil then
        require "luascript/script/config/gameconfig/kingBattleTechCfg"
    end
    if key then
        return kingBattleTechCfg[key]
    else
        return kingBattleTechCfg
    end
end

-- 获取战场的起始时间戳
function kingBattleVoApi:getMatchSt()
    local bRet = 0
    if self.warCfg and self.warCfg.st then
        bRet = self.warCfg.st
    end
    return bRet
end

-- 获取战场的结束时间戳
function kingBattleVoApi:getMatchEt()
    return self:getMatchSt() + (self:getCfg("allDays") * 86400)
end

function kingBattleVoApi:getOneDayTimes()
    return 3600 * 24
end

function kingBattleVoApi:getSeaTurnDays()
    return self:getCfg("prepareDays") + self:getCfg("fightDays")
end

-- 获取赛程状态
function kingBattleVoApi:getStatus()
    local status, leftTime, totalTime = 0, 0, 0  -- 0=未开启 1=预热 2=报名 3=展示 10=小组赛 20=淘汰赛
    if self:isOpen() == false then
        return status, leftTime, totalTime
    end
    local curTime = base.serverTime
    local oneDayTimes = self:getOneDayTimes()
    local st = self:getMatchSt()
    local time1 = st + self:getCfg("preheatDays") * oneDayTimes -- 预热阶段结束时间戳
    local time2 = time1 + self:getCfg("applicationDays") * oneDayTimes -- 报名阶段结束时间戳
    local time3 = time2 + self:getCfg("teamBattleDays") * oneDayTimes -- 小组赛阶段结束时间戳
    local time4 = time3 + self:getCfg("kingBattleDays") * oneDayTimes -- 淘汰赛阶段结束时间戳
    local time5 = time4 + self:getCfg("showRDays") * oneDayTimes -- 展示阶段结束时间戳(等同于整个战场的结束时间)
    local battleSt = st
    local teamTurnSt = st -- 小组赛每1轮的起始时间
    if curTime < st then
        return status, leftTime, totalTime
    elseif curTime < time1 then -- 预热期
        status = 1
        leftTime = time1 - curTime
        totalTime = time1 - st
    elseif curTime < time2 then -- 报名期
        status = 2
        leftTime = time2 - curTime
        totalTime = time2 - time1
        battleSt = time1
    elseif curTime < time3 then -- 小组赛 3轮
        status = 10
        local turnDays = self:getSeaTurnDays()
        local turnNum = self:getCfg("teamBattleDays") / turnDays
        for turn = 1, turnNum, 1 do
            -- 一轮的起点
            local tmpSt = G_getWeeTs(time2 + (turn - 1) * turnDays * oneDayTimes)
            -- 下一轮的起点
            local tmpEt = tmpSt + turnDays * oneDayTimes
            if curTime >= tmpSt and curTime <= tmpEt then
                status = 10 + turn
                teamTurnSt = tmpSt
            end
        end
        leftTime = time3 - curTime
        totalTime = time3 - time2
        battleSt = time2
    elseif curTime < time4 then -- 淘汰赛 5轮
        status = 20
        -- 淘汰赛进度展示分无论  32进16  16进8  8进4  4进2  2进1
        local turnDays = self:getSeaTurnDays()
        local turnNum = self:getCfg("kingBattleDays") / turnDays
        for turn = 1, turnNum, 1 do
            -- 一轮的起点
            local tmpSt = G_getWeeTs(time3 + (turn - 1) * turnDays * oneDayTimes)
            -- 下一轮的起点
            local tmpEt = tmpSt + turnDays * oneDayTimes
            if curTime >= tmpSt and curTime <= tmpEt then
                status = 20 + turn
                leftTime = tmpEt - curTime
                totalTime = tmpEt - tmpSt
                battleSt = tmpSt
            end
        end
    elseif curTime < time5 then -- 展示期
        status = 3
        leftTime = time5 - curTime
        totalTime = time5 - time4
        battleSt = time4
    end
    return status, leftTime, totalTime, battleSt, teamTurnSt
end

function kingBattleVoApi:getStatusAndTimeStr()
    local status, leftTime, totalTime, battleSt = self:getStatus()
    local bRet = ""
    if status > 0 then
        if status > 3 then
            if status > 20 then -- 淘汰赛特殊处理
                local turn = status % 20
                bRet = getlocal("kingBattle_status"..(5+turn))
            else
                bRet = getlocal("kingBattle_status4")
            end
        else
            bRet = getlocal("kingBattle_status"..status)
        end
        bRet = bRet .. " " .. getlocal("activity_time",{G_getDateStr(battleSt), G_getDateStr(battleSt+totalTime-10)})
    end
    return bRet
end

function kingBattleVoApi:getStatusScheduleList()
    local bRet = {getlocal("kingBattle_status1"),getlocal("kingBattle_status2"),getlocal("kingBattle_status4"),
        getlocal("kingBattle_status6"),getlocal("kingBattle_status7"),getlocal("kingBattle_status8"),
        getlocal("kingBattle_status9"),getlocal("kingBattle_status10"),getlocal("kingBattle_status3"),
        }
    local st = self:getMatchSt()
    for k,v in pairs(bRet) do
        local s,e = 0, 0
        if k == 1 then
            s = st
            e = s + self:getCfg("preheatDays") * self:getOneDayTimes()
        elseif k == 2 then
            s = st + self:getCfg("preheatDays") * self:getOneDayTimes()
            e = s + self:getCfg("applicationDays") * self:getOneDayTimes()
        elseif k == 3 then
            s = st + self:getOneDayTimes() * (self:getCfg("preheatDays") + self:getCfg("applicationDays"))
            e = s + self:getCfg("teamBattleDays") * self:getOneDayTimes()
        elseif k >= 4 and k <= 8 then
            s = st + self:getOneDayTimes() * (self:getCfg("preheatDays") + self:getCfg("applicationDays") + self:getCfg("teamBattleDays"))
            s = s + (k - 4) * self:getSeaTurnDays() * self:getOneDayTimes()
            e = s + self:getSeaTurnDays() * self:getOneDayTimes()
        elseif k == 9 then
            s = st + self:getOneDayTimes() * (self:getCfg("preheatDays") + self:getCfg("applicationDays") + self:getCfg("teamBattleDays") + self:getCfg("kingBattleDays"))
            e = s + self:getCfg("showRDays") * self:getOneDayTimes()
        end
        bRet[k] = bRet[k] .. "\n" .. G_getDateStr(s,false,true) .. "~" .. G_getDateStr(e-100,false,true)
    end
    return bRet
end

-- 获取给后端用的platId
function kingBattleVoApi:getPlatId()
    local bRet = ""
    local localPlat = G_curPlatName()
    if localPlat == nil or type(localPlat) ~= "string" then
        return bRet
    end
    local platId = string.sub(localPlat, 1, 4)
    if platId == "9001" then
        bRet = "ship_3kwan"
    elseif platId == "9002" then
        bRet = "ship_3kwanios"
        if base.curZoneID and tonumber(base.curZoneID) and tonumber(base.curZoneID) >= 211 then -- ios从211服开始，都是混服，都属于3kwan
            bRet = "ship_3kwan"
        end
    elseif platId == "9003" then
        bRet = "ship_android"
    elseif platId == "9004" then
        bRet = "ship_efun_tw"
    elseif platId == "9005" then
        bRet = "ship_ger"
    elseif platId == "9012" then
        bRet = "ship_us"
    end
    if localPlat == "0" then
        bRet = "ship_3kwanios"
    end
    return bRet
end

-- 获取自己的唯一标识 平台key+uid
function kingBattleVoApi:getPlatUid()
    local headStr = self:getPlatId()
    return headStr .. playerVoApi:getUid()
end

-- 检查是否为参与者（名单内包含uid）
function kingBattleVoApi:checkIsMember()
    if allianceVoApi:checkIsHasAlliance() == false then
        return false
    end
    if self:checkMemberInSign(playerVoApi:getUid()) == false then
        return false
    end
    return true
end

function kingBattleVoApi:getPlatListStr()
    local bRet = ""
    if G_isGermony() == true then
        bRet = getlocal("kingBattle_platPkDe")
    else
        if self.warCfg and self.warCfg.plat then
            for k,v in pairs(self.warCfg.plat) do
                bRet = bRet .. getlocal("kingBattle_platName_"..v) .. getlocal("kingBattle_plat") .. " "
            end
            if bRet ~= "" then
                bRet = bRet .. getlocal("kingBattle_platPk")
            end
        end
    end
    return bRet
end

-- 检测是否报名
function kingBattleVoApi:checkHasSignUp()
    if self.allianceData and self.allianceData.apply_at and self.allianceData.apply_at > 0 then
        return true
    end
    return false
end

-- 检测军团是否有资格报名
function kingBattleVoApi:checkAllianceCanSign()
    -- 没有军团
    if allianceVoApi:isHasAlliance() == false then
        return 1
    end
    -- 军团等级
    if allianceVoApi:getAllianceLevel() < self:getCfg("levelLimit") then
        return 2, self:getCfg("levelLimit")
    end
    -- 军团人数
    if allianceMemberVoApi:getMemberCount() < self:getCfg("membersLimit") then
        return 3, self:getCfg("membersLimit")
    end
    -- 军团总战力
    if allianceMemberVoApi:getAllianceTotalPower() < self:getStrengthLimit() then
        return 4, self:getStrengthLimit()
    end
    return 0
end

function kingBattleVoApi:getStrengthLimit()
    local power = 0
    if G_isGermony() then
        power = self:getCfg("strengthLimitDe")
    else
        power = self:getCfg("strengthLimit")
    end
    return power * 1000000000
end

-- 是否已经出局
function kingBattleVoApi:checkIsOut(data)
    local platId, sid, aid = nil, nil, nil
    if data then
        platId, sid, aid = data[1],data[2],data[3]
    else
        platId, sid, aid = self:getPlatId(), base.curZoneID, playerVoApi:getPlayerAid()
    end
    local battleStatus = self:getBattleStatus()
    if G_checkIsSameNumber(battleStatus, 2) == true then -- 淘汰赛才有出局的
        local curTurn = self:getKingScheduleTurn()
        local curList = self:getKingScheduleList(curTurn)
        if curList then
            for kk,vv in pairs(curList) do
                for k,v in pairs(vv) do
                    if G_checkIsSameString(v[1],platId) and G_checkIsSameString(v[2],sid) and G_checkIsSameString(v[3],aid) then
                        return false
                    end
                end
            end
        end
    end
    return true
end

function kingBattleVoApi:getSignUpBtnStatus()
    local bRet = 7 -- 默认已结束
    local status = self:getStatus()
    -- print("status === ",status)
    if status == 1 or status == 2 then -- 预热或报名期
        bRet = 1 -- 报名
        if self:checkHasSignUp() == true then
            bRet = 2 -- 已报名
        end
    elseif status > 10 and status < 30 then -- 小组赛或淘汰赛期
        if self:checkIsMember() == false then
            return 5
        end
        if status > 20 and self:checkIsOut() == true then
            return 6
        end
        local seawarStatus = self:getTimeLV()
        -- print("seawarStatus === ",seawarStatus)
        if seawarStatus == 1 then -- 准备期
            bRet = 3
        elseif seawarStatus > 10 then -- 战斗期
            bRet = 4
        end
    end
    return bRet
end

function kingBattleVoApi:getTeamKeyByIdx(idx)
    return string.char(65+idx)
end

function kingBattleVoApi:getKingAreaByIdx(turn, idx)
    local cfg = self:getCfg("kingBattleList")[turn][idx]
    if cfg then
        return cfg.zone
    end
    return 1
end

function kingBattleVoApi:getTeamScheduleData(turn,idx)
    if self.teamScheduleList then
        return self.teamScheduleList[turn or 1][idx]
    end
end

function kingBattleVoApi:getPlatNameStr(platId)
    return getlocal("kingBattle_platName_"..platId) 
end

function kingBattleVoApi:getPlatAndServer(platId,sid)
    return self:getPlatNameStr(platId) .. "-S" .. sid
end

function kingBattleVoApi:getSignMemberList()
    if self.allianceData and self.allianceData.members then
        return self.allianceData.members or {}
    end
    return {}
end

-- 检测玩家是否在报名成功的名单内，不在没有资格参战
function kingBattleVoApi:checkMemberInSign(uid)
    local targetUid = uid or playerVoApi:getUid()
    local list = self:getSignMemberList()
    for k,v in pairs(list) do
        if v == targetUid then
            return true
        end
    end
    return false
end

function kingBattleVoApi:getScheduleAllianceInfo(data,honorFlag)
    local platSid, name, power, score, flag, turn, tIdx, rIdx, aid = "-", getlocal("kingBattle_scheduleNull"), 0, 0, {1,0,1,0}, 0, 0, 0, 0
    if data ~= nil then
        if data[1] and data[2] then -- 平台名和服务器id
            platSid = self:getPlatNameStr(data[1]) .. "-S" .. data[2] 
        end
        if data[3] then
            aid = data[3]
        end
        if data[4] then -- 军团名
            name = data[4]
        end
        if data[5] and #data[5]>0 then -- 军团旗帜
            flag = data[5]
        end
        if data[6] then -- 战力
            power = tonumber(data[6])
        end
        if data[7] then -- 积分
            score = tonumber(data[7])
        end
        if data[8] then -- turn - tidx - ridx
            local strTb = Split(data[8],"-")
            turn = tonumber(strTb[1])
            tIdx = tonumber(strTb[2])
            rIdx = tonumber(strTb[3])
        end
    else
        name = getlocal("kingBattle_scheduleWait")
    end
    if honorFlag == true then
        if platSid == "-" then
            platSid = ""
        end
    end
    return {platSid, name, power, score, flag, turn, tIdx, rIdx, aid}
end

function kingBattleVoApi:getWinnerData(data1,data2)
    if data1 and data2 then
        if data1[7] == nil and data2[7] == nil then
            return {}
        end
        local score1 = tonumber(data1[7]) or 0
        local score2 = tonumber(data2[7]) or 0
        if score1 > score2 then
            return data1,data2
        elseif score1 == score2 then
            local power1 = tonumber(data1[6]) or 0
            local power2 = tonumber(data2[6]) or 0
            if power1 >= power2 then
                return data1,data2
            else
                return data2,data1
            end
        else
            return data2,data1
        end
    end
end

function kingBattleVoApi:getKingScheduleList(turn)
    if self.kingScheduleList then
        return self.kingScheduleList[turn]
    end
end

function kingBattleVoApi:getKingScheduleShowType(turn)
    local status = self:getStatus()
    if status == 3 then
        return 2
    elseif status > 20 then
        local curTurn = status % 20
        if curTurn > turn then
            return 2
        elseif curTurn == turn then 
            -- 战斗期刚结束，显示结果
            if self:getTimeLV() == 0 then
                return 2
            end
        end
    end
    return 1 -- 未出结果
end

function kingBattleVoApi:getKingScheduleTurn()
    local status = self:getStatus()
    return status % 20
end

function kingBattleVoApi:getTeamScheduleTurn()
    local status = self:getStatus()
    if status > 10 and status < 20 then
        return status % 10
    end
    return 1
end

-- 猜胜负 获取名单
function kingBattleVoApi:getWinBetList()
    local bRet = {}
    local num = 0
    local battleStatus, battleTurn = self:getBattleStatus()
    if battleStatus == 1 then
        for i=1,64,1 do -- 64个军团
            local v = self:getTeamScheduleData(self:getTeamScheduleTurn(),i)
            if v then
                if v[1] and v[2] and v[1][7] and v[2][7] then -- 双方都非空，才可以竞猜
                    v[1][8] = battleTurn.."-"..i.."-1" -- 记录 场次 第几组 第几个
                    v[2][8] = battleTurn.."-"..i.."-2"
                    table.insert(bRet,v)
                    num = num + 1
                end
            end
        end
    else
        local curTurn = self:getKingScheduleTurn()
        local curList = self:getKingScheduleList(curTurn) or {}
        for k,v in pairs(curList) do
            if turn == 5 and k > 1 then -- 决赛只取第一组的两个军团
            else
                if v[1] and v[2] and v[1][7] and v[2][7] then -- 双方都非空，才可以竞猜
                    v[1][8] = battleTurn.."-"..k.."-1" -- 记录 场次 第几组 第几个
                    v[2][8] = battleTurn.."-"..k.."-2"
                    table.insert(bRet,v)
                    num = num + 1
                end
            end
        end
    end
    return bRet, num
end

-- 猜冠军 获取名单
function kingBattleVoApi:getVictorBetList(onlyFlag)
    local curTurn = self:getKingScheduleTurn()
    local curList = self:getKingScheduleList(curTurn) or {}
    local bRet = {}
    local flag = {}

    -- 先添加未淘汰的
    local function addHandler(tb, data, turn, tIdx)
        for k,v in pairs(data) do
            if v[1] and v[2] and v[3] and flag[v[1]..v[2]..v[3]] == nil then
                v[8] = turn.."-"..tIdx.."-"..k -- 记录 场次 第几组 第几个
                table.insert(tb, v)
                flag[v[1]..v[2]..v[3]] = 1
            end
        end
    end

    for k,v in pairs(curList) do
        if curTurn == 5 and k > 1 then -- 决赛只取第一组的两个军团
        else
            addHandler(bRet,v,curTurn,k)
        end
    end

    -- 排序 我押过的大于没押过的
    local function sortFunc(a,b)
        if a and b and a[1] and b[1] then
            local aBetNum = self:getVictorBetMyNum(a)
            local bBetNum = self:getVictorBetMyNum(b)
            return aBetNum > bBetNum
        end
        return false
    end
    table.sort(bRet, sortFunc)

    local allList = self:getKingScheduleList(1) or {} -- 第一轮人最全
    -- 添加已淘汰的
    local tmp = {}
    for k,v in pairs(allList) do
        addHandler(tmp,v,1,k)
    end

    -- 排序  我押过的大于没押过的
    table.sort(tmp, sortFunc)

    for k,v in pairs(tmp) do
        table.insert(bRet, v)
    end

    return bRet
end

function kingBattleVoApi:getBetCoinItem(coinId)
    local cfg = self:getCfg("acProp"..coinId)
    local item = FormatItem(cfg)[1]
    return item
end

function kingBattleVoApi:getBetCoinNum(coinId)
    local item = self:getBetCoinItem(coinId)
    return bagVoApi:getItemNumId(item.id)
end

function kingBattleVoApi:getSignRankList()
    return self.signRankList
end

function kingBattleVoApi:getBetRecordList()
    if self.userData and self.userData.guesslog then
        return self.userData.guesslog
    end
    return {}
end

-- 获取当前战斗期状态，0=不是战斗期 1=小组赛 2=淘汰赛
function kingBattleVoApi:getBattleStatus()
    local status = self:getStatus()
    if status > 10 and status < 20 then
        return 1, status % 10
    elseif status > 20 and status < 30 then
        return 2, status % 20
    end
    return 0
end

-- 获取胜负场 全局竞猜数量
function kingBattleVoApi:getWinBetTotalNum(turn,tIdx,rIdx)
    local status = self:getBattleStatus()
    if status > 0 then
        local key = status.."_"..turn.."_"..tIdx.."_"..rIdx
        return self.betWinAllGuess[key] or 0
    end
    return 0
end

-- 获取胜负场 我的下注数量
function kingBattleVoApi:getWinBetMyNum(turn,tIdx,rIdx)
    local bRet = 0
    if self.userData and self.userData.guess then
        local status = self:getBattleStatus()
        if status > 0 then
            local key = status.."_"..turn.."_"..tIdx.."_"..rIdx
            if self.userData.guess[key] and self.userData.guess[key][1] then
                bRet = self.userData.guess[key][1]
            end
        end
    end
    return bRet
end

function kingBattleVoApi:getBetLimit(gType,isFirst)
    local min,max,per = 0,0,0
    if gType == 1 then
        per = self:getCfg("stakePer")
        min = isFirst == true and self:getCfg("stakeLimit") or per
    else
        per = self:getCfg("addBet")
        min = isFirst == true and self:getCfg("firstBet") or per
    end
    max = math.floor(self:getBetCoinNum(gType) / per)
    return min,max,per
end

function kingBattleVoApi:getVictorRateBetNum(cellData,rate)
    local tmp = self:getVictorBetMyData(cellData)
    if tmp then
        for k,v in pairs(tmp) do
            if v[2] == rate then
                return v[1]
            end
        end
    end
    return 0
end

-- 获取冠军场 全局竞猜数量
function kingBattleVoApi:getVictorBetTotalNum(cellData)
    if self.betVictorAllGuess and cellData then
        local platId = cellData[1] or 0
        local sid = cellData[2] or 0
        local aid = cellData[3] or 0
        local key = platId.."-"..sid.."-"..aid
        return self.betVictorAllGuess[key] or 0
    end
    return 0
end

function kingBattleVoApi:getVictorBetMyData(cellData)
    if self.userData and self.userData.bet and cellData then
        local platId = cellData[1] or 0
        local sid = cellData[2] or 0
        local aid = cellData[3] or 0
        local key = platId.."-"..sid.."-"..aid
        return self.userData.bet[key]
    end
end

-- 获取冠军竞猜 我的下注数量
function kingBattleVoApi:getVictorBetMyNum(cellData)
    local tmp = self:getVictorBetMyData(cellData)
    local bRet = 0
    if tmp then
        for k,v in pairs(tmp) do
            bRet = bRet + v[1]
        end
    end
    return bRet
end

function kingBattleVoApi:showBetCoinGetWay(coinId,layerNum)
    require("luascript/script/game/gamemodel/activity/acFhjtbVoApi")
    acFhjtbVoApi:showPropGetWaysSD(layerNum, getlocal("tactical_getWay"), nil, self:getCfg("getP"..coinId))
end

-- 荣耀厅数据
function kingBattleVoApi:getHonorList()
    return self.honorData
end

function kingBattleVoApi:getTechDetailCfg(techKey)
    local cfg = self:getTechCfg("techList")
    for k,v in pairs(cfg) do
        if v[techKey] ~= nil then
            return v[techKey], k
        end
    end
end

-- 获取某个科技的状态 0=未解锁 1=可升级 2=已升级 3=满级
function kingBattleVoApi:getTechStatus(techKey)
    local cfg, techType = self:getTechDetailCfg(techKey)
    if cfg then
        if techType == 3 then
            if kingBattleVoApi:checkPersonTechUnlock(techKey) == false then
                return 0
            end
        end
        if cfg.preTech then -- 有前置科技
            for k,v in pairs(cfg.preTech) do
                if self:getTechLvAndExp(v) < 1 then
                    return 0
                end
            end
        end
        local lv = self:getTechLvAndExp(techKey)
        if lv >= cfg.maxLv then
            return 3
        end
        if lv > 0 then
            return 2
        end
        return 1
    end
    return 0
end

function kingBattleVoApi:checkTechNoLimit(techKey)
    local cfg = self:getTechDetailCfg(techKey)
    if cfg and cfg.noLimit == 1 then
        return true
    end
    return false
end

function kingBattleVoApi:checkTechCanLevelUp(techKey)
    local status = kingBattleVoApi:getTechStatus(techKey)
    if status > 0 and status < 3 then
        return true
    end
    if status == 3 then
        return self:checkTechNoLimit(techKey)
    end
    return false
end

function kingBattleVoApi:getTechList(techKey)
    local cfg, techType = self:getTechDetailCfg(techKey)
    if techType == 1 then
        if self.allianceData and self.allianceData.tech then
            return self.allianceData.tech[techKey]
        end
    elseif techType == 2 then
        if self.techServerList then
            return self.techServerList[techKey]
        end
    elseif techType == 3 then
        if self.userData and self.userData.tech then
            return self.userData.tech[techKey]
        end
    end
end

function kingBattleVoApi:getTechLvAndExp(techKey)
    local lv, curExp = 0, 0
    local techData = self:getTechList(techKey)
    if techData then
        lv = techData[1] or 0
        curExp = techData[2] or 0
    end
    return lv, curExp
end

function kingBattleVoApi:getTechLevelUpNeedExp(techKey)
    local lv = self:getTechLvAndExp(techKey)
    local cfg = self:getTechDetailCfg(techKey)
    local bRet = 0
    if lv < cfg.maxLv then
        bRet = cfg.upNums[lv+1]
    end
    return bRet
end

function kingBattleVoApi:getTechLevelToMaxNeedExp(techKey)
    local lv, curExp = self:getTechLvAndExp(techKey)
    local cfg = self:getTechDetailCfg(techKey)
    local bRet = 0
    if lv < cfg.maxLv then
        for i = lv + 1, cfg.maxLv, 1 do
            local need = cfg.upNums[i]
            bRet = bRet + need
        end
        bRet = bRet - curExp
    end
    return bRet
end

-- 获取科技加成
function kingBattleVoApi:getTechValue(techKey)
    local techCfg = self:getTechDetailCfg(techKey)
    local lv = self:getTechLvAndExp(techKey)
    return techCfg.value * lv
end

-- 科技对舰队十围属性加成
function kingBattleVoApi:getTechAddAtt()
    local bRet = {}
    bRet.dmg = self:getTechValue("t202")
    bRet.maxhp = self:getTechValue("t203")
    bRet.accuracy = self:getTechValue("t212")
    bRet.evade = self:getTechValue("t213")
    bRet.crit = self:getTechValue("t206")
    bRet.anticrit = self:getTechValue("t207")
    bRet.arp = self:getTechValue("t215")
    bRet.armor = self:getTechValue("t216")
    bRet.critDmg = self:getTechValue("t208")
    bRet.decritDmg = self:getTechValue("t210")
    return bRet
end

function kingBattleVoApi:getTechAddTroopNum(troopType)
    local num = self:getTechValue("t211")
    if troopType == G_FIGHT_TYPE_kingBattle1 or troopType == G_FIGHT_TYPE_kingBattle2 or troopType == G_FIGHT_TYPE_trioWar1 or troopType == G_FIGHT_TYPE_trioWar2 or troopType == G_FIGHT_TYPE_trioWar3 then
        num = num + self:getTechValue("t110") + self:getTechValue("t310")
    end
    return num
end

function kingBattleVoApi:getTechDesc(techKey)
    local techCfg = self:getTechDetailCfg(techKey)
    local bRet = getlocal("kingBattle_techDescRange"..techCfg.effectiveTime)
    local lv = self:getTechLvAndExp(techKey)
    local valueStr = techCfg.value * lv
    if techCfg.valueType == 1 then
        valueStr = (valueStr * 100)
        if techCfg.buffId == nil then
            valueStr = valueStr .. "%"
        end
    end
    if techCfg.buffId then
        bRet = bRet .. getlocal("buff_name_"..techCfg.buffId, {valueStr})
    elseif techCfg.attrType then
        bRet = bRet .. getlocal("property_"..techCfg.attrType)
        bRet = bRet .. "+" .. valueStr
    end
    return bRet
end

function kingBattleVoApi:getFocusTechKey()
    if self.allianceData and self.allianceData.focus then
        return self.allianceData.focus
    end
    return ""
end

function kingBattleVoApi:checkTechIsFocus(techKey)
    return G_checkIsSameString(self:getFocusTechKey(), techKey)
end

function kingBattleVoApi:getTechDonateLimit(techKey,techType)
    local item = self:getTechUsePropItem(techType)
    local min = 0
    local max = math.floor(self:getPropNum(item.key) / item.num)
    if kingBattleVoApi:checkTechNoLimit(techKey) == false then
        local toMaxNeedExp = self:getTechLevelToMaxNeedExp(techKey)
        max = math.min(max, math.ceil(toMaxNeedExp/self:getTechCfg("acRes" .. techType)))
        if max < 0 then
            max = 0
        end
    end
    return min, max, item.num
end

function kingBattleVoApi:getTechPropOwnNum(techType)
    local item = self:getTechUsePropItem(techType)
    return self:getPropNum(item.key)
end

function kingBattleVoApi:getPropNum(key)
    local bRet = 0
    if self.userData and self.userData.info then
        bRet = self.userData.info[key] or 0
    end
    return bRet
end

function kingBattleVoApi:getHeaterData(idx)
    local bRet = 0
    if self.userData and self.userData.produce then
        bRet = self.userData.produce[idx] or 0
    end
    return bRet
end

-- 获取熔炉生产上限(返回已经投放的和上限)
function kingBattleVoApi:getHeaterLimit()
    local has, max = self:getHeaterData(3), self:getTechCfg("produceLimit")
    return has, max
end

-- 获取熔炉当前生产进度
function kingBattleVoApi:getHeaterSchedule()
    local cur, max = 0, self:getHeaterLimit()
    local st = self:getHeaterData(1)
    local gone = base.serverTime - st
    local extra = self:getHeaterData(4)
    local speed = self:getHeaterSpeed()
    cur = cur + math.floor(gone/speed) + extra
    if cur > max then
        cur = max
    end
    return cur, max
end

-- 获取熔炉当前生产剩余时间
function kingBattleVoApi:getHeaterLeftTime()
    local st = self:getHeaterData(1)
    local et = self:getHeaterData(2)
    local total = et - st
    local gone = base.serverTime - st
    local leftTime = total - gone
    return leftTime, gone / total
end

-- 获取熔炉生产一个单位所需的时间
function kingBattleVoApi:getHeaterSpeed()
    local speed = self:getHeaterData(5)
    if speed <= 0 then -- 后端没传，前端自己算，t201有加成
        speed = self:getTechCfg("produceTimeUnit") / (1 + self:getTechValue("t205"))
    end
    return speed
end

-- 获取生产预估时间
function kingBattleVoApi:getHeaterProduceTime(num)
    return num * self:getHeaterSpeed()
end

-- 获取熔炉当前可投放的上限
function kingBattleVoApi:getHeaterPutInLimit()
    local has, max = self:getHeaterLimit()
    return max - has
end

function kingBattleVoApi:getHeaterPutInMinMaxPer()
    local min, max, per = 0, 0, 0
    max = self:getHeaterPutInLimit()
    per = FormatItem(self:getTechCfg("getUnit"),nil,true)[1].num
    return min, max, per
end

-- 能源炉的状态 0=未生产 1=生产中 2=生产完成
function kingBattleVoApi:getHeaterStatus()
    local st = self:getHeaterData(1)
    if st > 0 then
        local cur, max = self:getHeaterSchedule()
        if cur >= max then
            return 2
        end
        return 1
    end
    return 0
end

function kingBattleVoApi:getShopLeftNum(shopType,key)
    local cfg = self:getActiveCfg("shopList")[shopType][key]
    return cfg.limit - self:getShopBuyNum(key)
end

function kingBattleVoApi:getShopStartIdx(shopType)
    if shopType == 2 then
        local cfg = self:getActiveCfg("shopList")
        local num = SizeOfTable(cfg[1] or {})
        return num
    end
    return 0
end

function kingBattleVoApi:getAcVo()
    return self.orderVo
end

function kingBattleVoApi:initOrderVo(data)
    if self.orderVo == nil then
        self.orderVo = {}
    end
    if self.orderVo.acCfg == nil then
        self.orderVo.acCfg = self:getActiveCfg()
    end
    if data.tk then
        self.orderVo.tk =data.tk--任务状态
    end
    if data.taskList2 then
        self.orderVo.tk2 = data.taskList2
    end
     if data.bnum then
        self.orderVo.bnum = data.bnum--购买数量
    end
    if data.score then
        self.orderVo.score = data.score--累计积分
    end
    if data.lv then
        self.orderVo.lv = data.lv--等级奖励状态
    end
    if data.g then
        self.orderVo.g = data.g--荣耀奖励领取数[0,0]
    end
    if data.b then
        self.orderVo.b = data.b--荣耀奖励充值数[0,0]
    end
    if data.big then
        self.orderVo.lk = data.big--解锁标识
    end
    if data.t then -- 周期
        self.orderVo.t = data.t
    end
end

-- 0未解锁 1充值未领取 2充值已经领取，但还有领取 3都领取完了
function kingBattleVoApi:getLockState()
    local vo=self:getAcVo()
    if vo.g[1]==vo.b[1] and vo.g[2]==vo.b[2] and vo.lk==1 then
        return 3
    elseif vo.b[1]==0 and vo.b[2]==0 then
        return 0
    elseif vo.b[1]+vo.b[2]>1 then
        return 2
    else
        return 1
    end
end

function kingBattleVoApi:checkOrderCanReward()
    local vo=self:getAcVo()
    if vo then
        local cfg=vo.acCfg
        local drawedLv=0

        if vo.score==nil or vo.g==nil then
            return false
        end

        for k,v in pairs(cfg.gradeList) do
            if vo.score>=v.exp then
                drawedLv=v.grade
                if vo.lv[k][1]==0 and v.reward1==nil then
                    vo.lv[k][1]=1
                end
            end
        end

        for k,v in pairs(vo.lv) do
            if k<=drawedLv then
                if v[1]==0 then
                    -- print("~~~kingBattleVoApi:canReward: ", k,drawedLv,v[1])
                    return true
                end
                if v[2]==0 and (vo.g[1]>0 or vo.g[2]>0) then
                    -- print("~~~kingBattleVoApi:canReward: ", k,drawedLv,v[2],vo.g[1],vo.g[2])
                    return true
                end
            end
        end
    end

    return false
end

function kingBattleVoApi:getLevel()
    local vo=self:getAcVo()
    local cfg=vo.acCfg
    local curLevel=0
    local curMaxNum=cfg.gradeList[1].exp
    local len=#cfg.gradeList
    for k,v in pairs(cfg.gradeList) do
        if vo.score>=v.exp then
            curLevel=v.grade
            local curIdx=math.min(len,k+1)
            curMaxNum=cfg.gradeList[curIdx].exp
        end
    end
    return curLevel,curMaxNum
end

--获得当前所在等级升级到下一级所需要增加的经验和已经增加的经验
function kingBattleVoApi:getCurNums()
    local vo=self:getAcVo()
    local cfg=vo.acCfg

    --需要增加的经验
    local curMaxNum=cfg.gradeList[1].exp
    --已经增加的经验
    local curNum = vo.score

    local len=#cfg.gradeList
    for k,v in pairs(cfg.gradeList) do
        if vo.score>=v.exp then
            local curIdx=math.min(len,k+1)
            if k == len then
                curMaxNum=v.exp
                curNum = vo.score
            else
                curMaxNum=cfg.gradeList[k+1].exp
                curNum = vo.score
            end
        end
    end
    return curNum,curMaxNum
end

--是否已解锁荣耀
function kingBattleVoApi:checkIfUnlock()
    local vo=self:getAcVo()
    if vo.lk==1 then
        return true
    end
    return false
end

function kingBattleVoApi:getShowList(index)
    local vo=self:getAcVo()
    if vo.acCfg and vo.acCfg.showList and index > 0 and index <= SizeOfTable(vo.acCfg.showList) then
        return FormatItem(vo.acCfg.showList[index].reward,nil,true)
    end
    return {}
end

function kingBattleVoApi:getOrderActiveTime()
    local st = self:getMatchSt() + (self:getActiveCfg("openLimit")-1) * self:getOneDayTimes()
    local et = st + self:getActiveCfg("activeDays") * self:getOneDayTimes()
    return st, et
end

function kingBattleVoApi:checkOrderIsActive()
    local s, e = self:getOrderActiveTime()
    if base.serverTime >= s and base.serverTime < e then
        return true
    end
    return false
end

function kingBattleVoApi:getMoneyLevelCfg()
    local cfg
    if G_isGermony() == true then
        cfg = self:getActiveCfg("needDiamondDe")
    else
        cfg = self:getActiveCfg("needDiamondCN")
    end
    return cfg
end

function kingBattleVoApi:getMoneyLevel()
    local cfg = self:getMoneyLevelCfg()
    return cfg[1], cfg[2]
end

-- 获取小组赛时间戳
-- turn：第几轮
-- getBattle：是否只要战斗期的
function kingBattleVoApi:getTeamMatchDate(turn,getBattle)
    local st = self:getMatchSt()
    local time1 = st + self:getCfg("preheatDays") * self:getOneDayTimes() -- 预热阶段结束时间戳
    local time2 = time1 + self:getCfg("applicationDays") * self:getOneDayTimes() -- 报名阶段结束时间戳
    local time3 
    if turn ~= nil then
        time2 = time2 + (turn - 1) * self:getSeaTurnDays() * self:getOneDayTimes()
        time3 = time2 + self:getSeaTurnDays() * self:getOneDayTimes()
        if getBattle == true then
            time2 = time2 + self:getCfg("prepareDays") * self:getOneDayTimes()
        end
    else
        time3 = time2 + self:getCfg("teamBattleDays") * self:getOneDayTimes() -- 小组赛阶段结束时间戳
    end
    return time2, time3
end

-- 获取淘汰赛时间戳
-- turn：第几轮
-- getBattle：是否只要战斗期的
function kingBattleVoApi:getKingMatchTurnDate(turn,getBattle)
    local tmp, st = self:getTeamMatchDate()
    local s = st + (turn - 1) * self:getSeaTurnDays() * self:getOneDayTimes()
    if getBattle == true then
        s = s + self:getCfg("prepareDays") * self:getOneDayTimes()
    end
    local e = st + turn * self:getSeaTurnDays() * self:getOneDayTimes()
    return s, e
end

-- 获取当前阶段的竞猜时间(胜负竞猜)
function kingBattleVoApi:getBetDate()
    local status = self:getBattleStatus()
    if status > 0 then
        local turnSt = self:getStartTime()
        if turnSt > 0 then
            return turnSt, turnSt + self:getCfg("prepareDays") * self:getOneDayTimes()
        end   
    end
end

-- 检查功能入口图标是否显示红点
function kingBattleVoApi:checkMainShowRedPoint()
    if self:checkBetHasNew() == true then
        return true
    end
    if self:checkOrderCanReward() == true then
        return true
    end
    if self:checkTechCanDonate() > 0 then
        return true
    end
    if self:checkHeaterCanCollet() == true then
        return true
    end
    if self:checkHeaterIsIdle() == true then
        return true
    end
    if self:checkTaskCanReward() == true then
        return true
    end
    return false
end

-- 检查是否有神秘金属可以捐献给科技
function kingBattleVoApi:checkTechCanDonate()
    local cfg = self:getTechCfg("techList")
    for k, v in pairs(cfg) do
        for kk,vv in pairs(v) do
            if (self:getTechStatus(kk) == 1 or self:getTechStatus(kk) == 2) and self:getTechPropOwnNum(k) > 0 then
                return k
            end
        end
    end
    return 0
end

-- 检测能源炉是否有可采集的神秘金属(超过tipsRate)
function kingBattleVoApi:checkHeaterCanCollet()
    local cur,max = self:getHeaterSchedule()
    if (cur / max) >= self:getTechCfg("tipsRate") then
        return true
    else
        return false
    end
end

-- 检测熔炉是否空闲状态
function kingBattleVoApi:checkHeaterIsIdle()
    if self.userData and self.userData.produce and self:getHeaterStatus() == 0 and self.heaterTipFlag == true then
        return true
    end
    return false
end

function kingBattleVoApi:setHeaterTipFlag()
    self.heaterTipFlag = false
end

-- 是否竞猜有新的可竞猜
function kingBattleVoApi:checkBetHasNew()
    local battleStatus = self:getBattleStatus()
    if battleStatus == 1 or battleStatus == 2 then
        local status = self:getStatus()
        local zoneId = base.curZoneID
        local uid = playerVoApi:getUid()
        if G_getCache("kingBattleBet_"..zoneId..uid..self:getMatchSt()..status) ~= "1" then
            return true
        end
    end
    return false
end

-- 更新竞猜红点本地数据
function kingBattleVoApi:setBetHasNew()
    local battleStatus = self:getBattleStatus()
    if battleStatus == 1 or battleStatus == 2 then
        local status = self:getStatus()
        local zoneId = base.curZoneID
        local uid = playerVoApi:getUid()
        G_setCache("kingBattleBet_"..zoneId..uid..self:getMatchSt()..status,"1")
    end
end

-- 当前是否在可竞猜时间
function kingBattleVoApi:checkIsBetStatus()
    if self:getBattleStatus() == 1 or self:getBattleStatus() == 2 then
        if self:checkIsPrepare() == true then
            return true
        end
    end
    return false
end

-- 判断是否轮空，无需进入战场
function kingBattleVoApi:checkHasEnemy()
    if self.scoreData and #self.scoreData[2] <= 0 then
        return false
    end
    return true
end

function kingBattleVoApi:checkShowLoading(callBack)
    
    local time = math.random(5, 25) / 10
    print("time == ",time)

    local bg = G_addScale9Sp(sceneGame, ccp(G_SW/2,G_SH/2), "BlackAlphaBg.png", CCRect(19, 19, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5,0.5), childNum=99, opacity=255, layerNum=99, touchNum=6, callFun=function()end})

    local barBg = G_addSp(bg, ccp(G_SW/2, G_SH/2), "updateLoadingBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    
    local barSp = G_addSp(barBg, ccp(0, G_getH(barBg)/2), "updateLoadingBar.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})
    barSp:setScaleX(0.01)
    
    local shipBgSp = G_addSp(barBg, ccp(0, G_getH(barBg)/2), "loadingBar_shipAction1.png", {noTouch=true, anchorCcp=ccp(0.5,0.22), childNum=3})
    local shipBgAction = G_getImageSequenceAnimate("loadingBar_shipAction", 1, 15, 0.07, true)
    shipBgSp:runAction(shipBgAction)

    local lightSp = G_addSp(shipBgSp, ccp(G_getW(shipBgSp)/2, G_getH(shipBgSp)*0.22), "loadingBar_light.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=-1})
    
    local shipSp = G_addSp(shipBgSp, ccp(G_getW(shipBgSp)/2, G_getH(shipBgSp)/2), "loadingBar_ship.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    G_addWrapLb(barBg, ccp(G_getW(barBg)/2,-15), getlocal("kingBattle_requestMapPrompt2"), G_t4, 400, {fColor=G_ColorWhite,anchorCcp=ccp(0.5,1), childNum=3, lbType="center", lbTypeV="top"})

    local scaleAc1 = CCScaleTo:create(time, 1, 1)
    local function endCallBack()
        bg:removeFromParentAndCleanup(true)
        bg = nil
        callBack()
    end
    local endFunc = CCCallFunc:create(endCallBack)
    local moveAc1 = CCMoveTo:create(time, ccp(G_getW(barBg), G_getH(barBg)/2))

    barSp:runAction(G_getActionSequence({scaleAc1, endFunc}))
    shipBgSp:runAction(moveAc1)

end

function kingBattleVoApi:checkNeedConnectSocket2(callBack)
    if self.socketFlag == true then
        if callBack then
            callBack()
        end
    else
        if self.socketInfo and self.socketInfo[1] and self.socketInfo[2] then
            require "luascript/script/netapi/socketHelper2"
            local function connectHandler(...)
                print("王者之争 成功连接socket2!")
                self.socketFlag = true
                if callBack then
                    callBack()
                end
            end
            socketHelper2:socketConnect(self.socketInfo[1],self.socketInfo[2],connectHandler)
        else
            G_showTipsDialog(getlocal("kingBattle_socketPrompt1"))
        end
    end
end

-- 退出该功能，断开socket2连接
function kingBattleVoApi:removeSocket2()
    if self.socketFlag == true then
        self.socketFlag = nil
        require "luascript/script/netapi/socketHelper2"
        socketHelper2:disConnect()
        socketHelper2:dispose()
    end
end

function kingBattleVoApi:getTechUsePropItem(techType)
    local key = "useProp"
    if techType == 3 then
        key = "pUseProp"
    end
    return FormatItem(self:getTechCfg(key),nil,true)[1]
end

-- 获取个人科技解锁需要3v3的积分
function kingBattleVoApi:getPersonTechUnlockNeedScore(techKey)
    local cfg = self:getTechCfg("persTechList")
    for k, v in pairs(cfg) do
        for kk, vv in pairs(v.tech) do
            if G_checkIsSameString(vv, techKey) == true then
                return v.needScore
            end
        end
    end
    return 0
end

-- 个人科技是否解锁（根据3v3本赛季最高历史积分）
function kingBattleVoApi:checkPersonTechUnlock(techKey)
    local score = trioWarVoApi:getHistoryScore()
    local unlockScore = self:getPersonTechUnlockNeedScore(techKey)
    if score ~= nil and unlockScore ~= nil and score >= unlockScore then
        return true
    end
    return false
end

-- 获取当前是赛季第几天
function kingBattleVoApi:getCurDayIdx()
    local st = self:getMatchSt()
    local time = base.serverTime - st
    local dayIdx = math.floor(time / self:getOneDayTimes()) + 1
    return dayIdx
end

function kingBattleVoApi:checkInit(cb)
    if self.socketInfo == nil then
        self:requestInitData(cb)
    else
        if cb then
            cb()
        end
    end
end

-- 判断当前珍宝箱是否有在售的荣誉对决礼包
function kingBattleVoApi:checkHasTjlb()
    local bRet = false
    if acTjlbVoApi then
        local vo = acTjlbVoApi:getAcVo()
        local cfg = nil
        if vo and vo.acCfg then
            cfg = vo.acCfg
        else
            if tjlbCfg then
                cfg = tjlbCfg.cfg1
            end
        end
        if cfg then
            if cfg.tabIndex and cfg.tabIndex[1] and cfg.shopList[cfg.tabIndex[1]] then
                local rewardCfg = G_clone(cfg.shopList[cfg.tabIndex[1]])
                for k , v in pairs(rewardCfg) do
                    if v.openLv <= playerVoApi:getPlayerLevel() and v.activeId == "kingBattle" and v.aOpen ~= nil and v.aTime ~= nil then
                        if activityVoApi:checkActivityEffective(v.activeId, v) == true then
                            bRet = true
                        end
                    end
                end
            end
        end
    end
    return bRet
end