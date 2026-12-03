require "luascript/script/config/gameconfig/serverSeaWarTeamCfg"
-- 海域争霸战
serverSeaWarTeamVoApi=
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
}

-- 清理数据
function serverSeaWarTeamVoApi:clear()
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
end

function serverSeaWarTeamVoApi:initData(data)

    if data then

        self.initTime = base.serverTime

        if data.seawarteamcfg then
            self.warCfg = data.seawarteamcfg
        end

        if data.seawarteamalliance then
            self.allianceData = data.seawarteamalliance
        end

        if data.userseawarteam then
            self.userData = data.userseawarteam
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
    end
end

-- 请求初始化数据
function serverSeaWarTeamVoApi:requestInitData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:serverSeaWarTeamInit(requestCallBack)
end

-- 保存舰队
function serverSeaWarTeamVoApi:requestSetTroop(callBack,tIdx,fleetInfo,hero,equipId,planePos,equipSkillStr,aiTb,heroList)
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
        socketHelper:serverSeaWarTeamSetTroop1(requestCallBack,fleetInfo,hero,equipId,planePos,equipSkillStr,aiTb,heroList)
    elseif tIdx==2 then
        socketHelper:serverSeaWarTeamSetTroop2(requestCallBack,fleetInfo,hero,equipId,planePos,equipSkillStr,aiTb,heroList)
    elseif tIdx==3 then
        socketHelper:serverSeaWarTeamSetTroop3(requestCallBack,fleetInfo)
    end
end

-- 操作技能
-- opt: 1=装备技能 0=卸载技能 2=使用技能 
function serverSeaWarTeamVoApi:requestSkill(callBack,sid,opt,buildKey,road)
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
                    eventDispatcher:dispatchEvent("sswt.map.refresh",{flag=1, buildList=buildList})
                end
                self:requestInitMap(mapCallback,realRoad,nil,tType==2 and 1 or nil)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:serverSeaWarTeamSkill(requestCallBack,"s"..sid,opt,buildKey,realRoad)
end

-- 地图初始化
function serverSeaWarTeamVoApi:requestInitMap(callBack,line,build,d)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:serverSeaWarMapInit(requestCallBack,line,build,d)
end

-- 获取本军团成员列表
function serverSeaWarTeamVoApi:requestMemberList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:serverSeaWarMapMemberList(requestCallBack)
end

-- 钻石恢复进攻部队的消耗
function serverSeaWarTeamVoApi:getRecoverCost()
    local st = self:getStartTime()
    local reduceRate = warTechVoApi:getAddNumByDes(24, st)
    return math.ceil(self:getCfg("recoverCost") * (1-reduceRate))
end

-- 钻石恢复进攻部队
function serverSeaWarTeamVoApi:requestRecover(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            playerVoApi:setGems(playerVoApi:getGems() - self:getRecoverCost())
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:serverSeaWarTeamResume(requestCallBack)
end

-- 设置 取消 防守成员
-- uidOldBuildKey：mid这个玩家之前所在建筑key
function serverSeaWarTeamVoApi:requestSetDefender(callBack,bid,mid,rg,uidOldBuildKey)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local list = {bid}
            if rg == 1 and uidOldBuildKey and uidOldBuildKey ~= "" then 
                table.insert(list, uidOldBuildKey)
                self:removeBuildDefender(uidOldBuildKey)
            end
            eventDispatcher:dispatchEvent("sswt.map.refresh",{flag=1, buildList=list})
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:serverSeaWarTeamSetDefender(requestCallBack,bid,mid,rg)
end

-- 攻击
function serverSeaWarTeamVoApi:requestAttack(callBack,bid)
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
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local report = sData.data.sswt.report
            if report and SizeOfTable(report) ~= {} then
                local battleData={data={report=report},isAttacker=true}
                battleData.battleType=G_FIGHT_TYPE_ServerSea1
                battleScene:initData(battleData)
            end
            if self:getBuildStatus(bid) == 3 then -- 打完之后燃烧了，说明被此玩家击毁
                local paramTb = {mapInfo={}}
                local buildData = self:getBuildData(bid)
                paramTb.mapInfo[bid] = buildData
                -- 通知军团成员
                self:syncData(200,paramTb)
            end
            eventDispatcher:dispatchEvent("sswt.map.refresh",{flag=1, buildList={bid}})
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:serverSeaWarAttack(requestCallBack,bid)
    return true
end

-- 我方所有buff
function serverSeaWarTeamVoApi:requestBuffList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:serverSeaWarBuffList(requestCallBack)
end

-- 获取战报列表
function serverSeaWarTeamVoApi:requestRecordListData(callBack,zoneid,aid,daid)
    local httpUrl="http://"..self:getCrossServerIp().."/tank-server/public/index.php/seawarteam/report/list"
    local reqTb = {bid=self.warCfg.bid,zoneid=zoneid,aid=aid,uid=playerVoApi:getUid(),daid=daid}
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
function serverSeaWarTeamVoApi:requestRecordDetailData(callBack,zoneid,aid,buildKey)
    local httpUrl="http://"..self:getCrossServerIp().."/tank-server/public/index.php/seawarteam/report/detail"
    local reqTb = {bid=self.warCfg.bid,zoneid=zoneid,aid=aid,build=buildKey,uid=playerVoApi:getUid()}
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

function serverSeaWarTeamVoApi:showMainDialog(layerNum)
    if self:isOpen()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_unlockTip",{getlocal("unionDrill_title"),unionDrillCfg.main.unlocklevel}),28)
        do return end
    end
    if allianceVoApi:isHasAlliance()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_alliancePrompt"),28)
        do return end
    end

    local function showDialog()
        require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamDialog"
        local td=serverSeaWarTeamDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("serverSeaWarTeam_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    serverSeaWarTeamVoApi:requestInitData(showDialog)
end

-- 海域争霸积分界面
function serverSeaWarTeamVoApi:showJFPanel(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamJFPanel"
        local td = serverSeaWarTeamJFPanel:new()
        local params = {width = 600, height = 700, layerNum = layerNum, titleStr = getlocal("serverSeaWarTeam_main_rankBtn")}
        td:init(params)
    end

    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            showDialog()
        end
    end
    socketHelper:serverSeaWarRankList(requestCallBack)
end

-- 海域争霸战线选择界面
function serverSeaWarTeamVoApi:showFightLineSelectPanel(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamFightLineSelectPanel"
        local td = serverSeaWarTeamFightLineSelectPanel:new()
        local params = {needRefresh=true, width = 538, height = 660, layerNum = layerNum, titleStr = getlocal("serverSeaWarTeam_main_fightLineSelectTitle"), noTouch=true}
        td:init(params)
    end

    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            showDialog()
        end
    end
    socketHelper:serverSeaWarRoadInfo(requestCallBack)
end

-- 海域争霸战报列表界面
function serverSeaWarTeamVoApi:showReportPanel(layerNum)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamReportDialog"
        local td=serverSeaWarTeamReportDialog:new(list)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("serverSeaWarTeam_reportList"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    local function requestCallBack(list)
        showDialog(self:formatReportList(list))
    end
    local selfData,otherData = self:getAllianceInfo()
    local daid = 0
    if otherData and otherData[2] then
        daid = otherData[2]
    end
    self:requestRecordListData(requestCallBack,base.curZoneID,playerVoApi:getPlayerAid(),daid)
end

-- 海域争霸战报详细界面
function serverSeaWarTeamVoApi:showReportDetailSD(layerNum,zoneid,aid,buildKey,tType)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamReportDetailSD"
        local td = serverSeaWarTeamReportDetailSD:new(list,tType)
        local params = {width = 560, height = 700, layerNum = layerNum, titleStr = getlocal("serverSeaWarTeam_reportDetail")}
        td:init(params)
    end
    local function requestCallBack(list)
        showDialog(list)
    end
    self:requestRecordDetailData(requestCallBack,zoneid,aid,buildKey)
end

-- 海域争霸技能界面
function serverSeaWarTeamVoApi:showSkillPanel(layerNum,useSkillCallBack,road)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamSkillPanel"
        local td = serverSeaWarTeamSkillPanel:new()
        local params = {width = 540, height = 680, layerNum = layerNum, titleStr = getlocal("serverSeaWarTeam_skill_title"), useSkillCallBack=useSkillCallBack, noTouch=true, jpgBg=true, sswtRoad=road}
        td:init(params)
    end

    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            showDialog()
        end
    end
    socketHelper:serverSeaWarGetSkill(requestCallBack)
end

-- 海域争霸奖励界面
function serverSeaWarTeamVoApi:showRewardDialog(layerNum)
    local function showDialog( ... )
        require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamRewardDialog"
        local td=serverSeaWarTeamRewardDialog:new()
        local tabTb = {getlocal("serverSeaWarTeam_main_reawardTab1"),getlocal("serverSeaWarTeam_main_reawardTab2")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("serverSeaWarTeam_main_reawardBtn"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
        td:tabClick(0)
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            showDialog()
        end
    end
    socketHelper:serverSeaWarTaskInit(requestCallBack)
end

-- 海域争霸设置部队界面
function serverSeaWarTeamVoApi:showSetTroopDialog(layerNum)
    local function showDialog( ... )
        require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamSetTroopDialog"
        local td=serverSeaWarTeamSetTroopDialog:new()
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
    socketHelper:serverSeaWarTeamGetTroop(requestCallBack)
end

-- 海域争霸商店界面
function serverSeaWarTeamVoApi:showShopDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamShopDialog"
    local td=serverSeaWarTeamShopDialog:new()
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("serverSeaWarTeam_shop"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 显示兑换信息
function serverSeaWarTeamVoApi:showFleetPoolSD(layerNum,troopType)
    local data = self:getFleetPoolForDisplay(troopType)
    G_showRewardSmallDialog2(layerNum, data, nil, getlocal("serverSeaWarTeam_poolTitle"), nil, getlocal("serverSeaWarTeam_poolTopDesc",{getlocal("serverSeaWarTeam_troopTab"..(troopType-74))}), 650, {lType=kCCTextAlignmentCenter,showName=true,cellHeight = 160})
end

-- 海域争霸战斗地图界面
function serverSeaWarTeamVoApi:showMapDialog(layerNum,road)
    local initData = {road = road}
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamMapDialog"
        local td=serverSeaWarTeamMapDialog:new(initData)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("serverSeaWarTeam_main_reawardBtn"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    local tType, realRoad = self:getTypeByRoad(road)
    self:requestInitMap(showDialog,realRoad,nil,tType==2 and 1 or nil)
end

-- 显示建筑信息小面板
function serverSeaWarTeamVoApi:showBuildInfoSD(layerNum,tType,buildKey)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamBuildInfoDialog"
        local td = serverSeaWarTeamBuildInfoDialog:new()
        local params = {layerNum = layerNum, width = 568, height = 840, sswtBuildInfo = {tType=tType,buildKey=buildKey}}
        td:init(params)
    end
    self:requestInitMap(showDialog,self:getBuildCfg(buildKey).route,buildKey,tType==2 and 1 or nil)
end

-- 选择驻守玩家
function serverSeaWarTeamVoApi:showSelectDefenderSD(layerNum,buildKey,closeCallBack)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamSelectDefenderDialog"
        local td = serverSeaWarTeamSelectDefenderDialog:new()
        local params = {layerNum = layerNum, titleStr = getlocal("serverSeaWarTeam_selectDefender"), width = 540, height = 660, memberList = self:getMemberList(), buildKey=buildKey, closeCallBack=closeCallBack}
        td:init(params)
    end
    self:requestMemberList(showDialog)
end

-- （规则和参赛服务器）
function serverSeaWarTeamVoApi:showIntroduceDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamIntroduceDialog"
        local td=serverSeaWarTeamIntroduceDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("peakArena_introduce"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

function serverSeaWarTeamVoApi:showSelfAllBuffSD(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/serverSeaWarTeam/serverSeaWarTeamBuffListSD"
        local td = serverSeaWarTeamBuffListSD:new()
        local params = {width = 540, height = 680, layerNum = layerNum, titleStr = getlocal("serverSeaWarTeam_buffBtn",{serverSeaWarTeamVoApi:getSelfBuffNum()}), noTouch=true,}
        td:init(params)
    end
    self:requestBuffList(showDialog)
end

-- 显示建筑的buff
function serverSeaWarTeamVoApi:showBuildBuffSD(layerNum,buffList)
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

function serverSeaWarTeamVoApi:refreshMapData(mapData)
    if self.mapData == nil then
        self.mapData = {}
    end
    for k, v in pairs(mapData) do
        self.mapData[k] = v
    end
end

function serverSeaWarTeamVoApi:initTroopInfo()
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
            end

            if tmpTroop.hero then
                for k, v in pairs(tmpTroop.hero) do
                    heroVoApi:setTroopsByPos(k,v,troopType)
                end
            end

            if tmpTroop.heroList then
                heroVoApi:setHeroListForDisplay(troopType,tmpTroop.heroList)
            end

            if tmpTroop.equip then
                superEquipVoApi:setBattleEquip(troopType,tmpTroop.equip)
            end

            if tmpTroop.plane then
                planeVoApi:setBattleEquip(troopType,tmpTroop.plane)
            end

            if tmpTroop.sequipSkill then
                redEquipVoApi:setBattleEquipSkill(troopType,tmpTroop.sequipSkill)
            end

            if tmpTroop.aitroops then
                AITroopsFleetVoApi:setAITroopsByType(troopType, tmpTroop.aitroops)
            end

            GF_setTroops(troopType, tmpTroop)

            if tmpTroop.airship == nil then
                warAirShipTroopsVoApi:setAirShipId(troopType, nil)
            end

            if tmpTroop.mecha == nil then
                warAirShipTroopsVoApi:setAirShipId(troopType, nil)
            end
        end

        -- 攻击部队
        if self.userData.atroops then
            setHandler(G_FIGHT_TYPE_ServerSea1, self.userData.atroops)
        end

        -- 防守部队
        if self.userData.dtroops then
            setHandler(G_FIGHT_TYPE_ServerSea2, self.userData.dtroops)

            -- 初始化后备部队
            local tmp = {}
            tmp.fleetInfo = self.userData.dtroops.fleetInfo
            setHandler(G_FIGHT_TYPE_ServerSea3, tmp)
        end
        
        -- 防守后备部队
        if self.userData.reserve then
            local tmp = tankVoApi:getTanksTbByType(G_FIGHT_TYPE_ServerSea3)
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
            setHandler(G_FIGHT_TYPE_ServerSea3, troop)
        end

    end
end

function serverSeaWarTeamVoApi:getCfg(key)
    if key then
        return serverSeaWarTeamCfg[key]
    else
        return serverSeaWarTeamCfg
    end
end

function serverSeaWarTeamVoApi:getStartTime()
    local bRet = 0
    if self.warCfg and self.warCfg.st then
        bRet = self.warCfg.st
    end
    return bRet
end

-- 是否开启
function serverSeaWarTeamVoApi:isOpen()
    return G_checkSwitchOpen("serverSeaWarTeam")
end

-- 是否进行中
function serverSeaWarTeamVoApi:isStart()
    return self:getTimeLV() > 0
end

-- 当前阶段 0未开启 1准备期 2展示期 大于10为战斗期
function serverSeaWarTeamVoApi:getTimeLV()
    if self:isOpen() == false then
        return 0, 0
    end
    local cfg=self:getCfg()
    local oneDayTimes = 3600 * 24
    local curTime = base.serverTime
    local time1 = self:getStartTime() + cfg.prepareDays * oneDayTimes -- 准备期截止时间
    local time2 = time1 + (cfg.fightDays - 1) * oneDayTimes + cfg.fightTime[2][1] * 3600 + cfg.fightTime[2][2] * 60 -- 战斗期截止时间(最后一天的22点)
    local time3 = time1 + cfg.fightDays * oneDayTimes + cfg.showDays * oneDayTimes -- 展示期截止时间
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
    elseif curTime < time3 then -- 展示期
        status = 2
        leftTime = time3 - curTime
        totalTime = time3 - time2
    end
    -- print(" 海域争霸 当前赛场状态 = ",status,GetTimeStrForFleetSlot(leftTime))
    return status, leftTime, totalTime
end

function serverSeaWarTeamVoApi:getTimeScheduleTotal()
    return (self:getCfg("fightDays") + 1 + 1) -- 准备期压缩到一个格子
end

function serverSeaWarTeamVoApi:getTimeSchedule()
    local oneDayTimes = 3600 * 24
    local total = self:getTimeScheduleTotal() * oneDayTimes -- 准备期压缩到一个格子
    local status, leftTime, totalTime = self:getTimeLV()
    local bRet = 0
    if status and status > 0 then
        if status == 1 then -- 准备期
            local time = base.serverTime - self:getStartTime()
            time = time / 2
            bRet = time / total
        elseif status == 2 then
            local goneTime = (totalTime - leftTime) / totalTime * oneDayTimes
            bRet = (oneDayTimes * 4 + goneTime) / (oneDayTimes * 5)
        else
            -- 准备期减去1天，对应格子数量
            bRet = (base.serverTime - self:getStartTime() - oneDayTimes) / total
        end
    end
    return bRet
end

function serverSeaWarTeamVoApi:getStatusStr()
    local bRet = ""
    local status, leftTime = serverSeaWarTeamVoApi:getTimeLV()
    if status > 0 then
        bRet = getlocal("serverSeaWarTeam_timeLeft", {GetTimeStrForFleetSlot(leftTime)})
    else
        bRet = getlocal("serverSeaWarTeam_notOpen")
    end
    return bRet
end

function serverSeaWarTeamVoApi:checkIsPrepare()
    if self:getTimeLV() == 1 then
        return true
    else
        return false
    end
end

-- 是否进入战斗期 战斗期分 1休战期 2开战期
function serverSeaWarTeamVoApi:checkIsBattle()
    if self:getTimeLV() > 10 then
        return true
    else
        return false
    end
end

-- 是否可以攻击 判断开战期和休战期  休战期无法进攻
function serverSeaWarTeamVoApi:checkCanAttack()
    local status = self:getTimeLV() % 10
    if status == 2 then
        return true
    else
        return false
    end
end

-- 获取当前为战斗期第几天,如果不是战斗期返回1
function serverSeaWarTeamVoApi:getBattleCurDay()
    if self:checkIsBattle() then
        return math.floor(self:getTimeLV() / 10)
    end
    return 0
end

-- 是否进入展示期
function serverSeaWarTeamVoApi:checkIsDisplay()
    if self:getTimeLV() == 2 then
        return true
    else
        return false
    end
end

-- 在玩法开启，匹配完成，战斗开启，这三个阶段会播放一个的特效提示
function serverSeaWarTeamVoApi:getBtnEffState()
    return nil
end

function serverSeaWarTeamVoApi:getSelfTotalScore()
    local bRet = 0
    for i=1,3 do
        bRet = bRet + self:getDayScore(1, i)
    end
    return bRet
end

-- 获取攻击部队预设的船数量 idx为空则返回6个位置的船数量
function serverSeaWarTeamVoApi:getSetTroopNum(targetTime,idx)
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
function serverSeaWarTeamVoApi:getLastRepairTime()
    local bRet = 0
    if self.userData and self.userData.repair then
        bRet = self.userData.repair
    end
    return bRet
end

-- 获取进攻部队恢复的时间周期 (全局生效，所以不用判断生效时间)
function serverSeaWarTeamVoApi:getRecoverTime()
    local time = self:getCfg("recoverTroops")[1]
    if self:checkBuffActive("bf222") then
        local cfg = self:getBuffCfg("bf222")
        time = time - cfg.value[1]
    end

    -- 天梯科技buff
    local st = self:getStartTime()
    local speedAdd = warTechVoApi:getAddNumByDes(25, st)
    time = math.ceil(time/(1+speedAdd)) 

    return time
end

function serverSeaWarTeamVoApi:getRecoverMaxNum()
    local cfgNum = self:getCfg("recoverTroops")[2]
    return math.ceil(1 / cfgNum)
end

-- 获取进攻部队目标时间的恢复量
-- troopIdx:阵型几号位 
-- targetTime:目标时间
function serverSeaWarTeamVoApi:getRecoverNum(troopIdx,targetTime,prepareSet)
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

function serverSeaWarTeamVoApi:getAddTroopsNum(targetTime)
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
function serverSeaWarTeamVoApi:checkShowTroopResume(targetTroops)
    local time = self:getLastRepairTime()
    if time > 0 and self:checkCanSetTroops(true) == false then
        -- 距离战损的时间间隔
        local goneTime = base.serverTime - time
        -- 恢复一次需要的时间
        local recoverTime = self:getRecoverTime()
        -- 恢复的次数
        local resumeTimes = math.floor(goneTime / recoverTime)
        -- 当前的部队数量
        local curTroops = targetTroops or tankVoApi:getTankTroopsByType(G_FIGHT_TYPE_ServerSea1, true)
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
function serverSeaWarTeamVoApi:getAddTroopNum(targetTime)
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
function serverSeaWarTeamVoApi:getResumeTroopTime()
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

function serverSeaWarTeamVoApi:checkCanSetTroops(noTip)
    if self:checkIsPrepare() == false then
        if noTip ~= true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_autoDefenderPrompt"),28)
        end
        return false
    end
    return true
end

function serverSeaWarTeamVoApi:initTroopPool()
    if self.userData and self.userData.atpool then
        tankVoApi:setFleetBuyPool(G_FIGHT_TYPE_ServerSea1,self.userData.atpool)
    end
    if self.userData and self.userData.dtpool then
        tankVoApi:setFleetBuyPool(G_FIGHT_TYPE_ServerSea2,self.userData.dtpool)
    end
    if self.userData and self.userData.respool then
        tankVoApi:setFleetBuyPool(G_FIGHT_TYPE_ServerSea3,self.userData.respool)
    end
end

-- 获取防守后备可以使用的所有舰队
function serverSeaWarTeamVoApi:getTroop3CanUseFleets()
    local bRet = {}
    local rate = self:getCfg("exchangeTroops")
    local all = tankVoApi:getAllTanks()
    local pool = tankVoApi:getFleetBuyPool(G_FIGHT_TYPE_ServerSea3) -- 防守后备部队池，已经兑换过的，不需要再消耗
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
function serverSeaWarTeamVoApi:getFleetPoolForDisplay(troopType)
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
function serverSeaWarTeamVoApi:getAllianceInfo(checkFlag)
    local selfData, otherData = nil, nil
    if self.scoreData then
        for k,v in pairs(self.scoreData) do
            if G_checkIsSameString(v[1], base.curZoneID) and G_checkIsSameNumber(v[2], playerVoApi:getPlayerAid()) then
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
        if otherData == nil or self:checkIsPrepare() == true then
            otherData = self:getNullData()
        end
    end
    return selfData, otherData
end

-- 活动不可参加的状态码
function serverSeaWarTeamVoApi:getUnlockStatus()
    local bRet = 0
    if self:isStart() == false then -- 未到开启时间
        bRet = 1
    elseif self:getAllianceInfo() == nil then
        bRet = 2
    end
    local promptStr = getlocal("serverSeaWarTeam_lockPrompt"..bRet)
    return bRet, promptStr
end

function serverSeaWarTeamVoApi:checkShow(showTip)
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

function serverSeaWarTeamVoApi:addBuiding(parent, info, clickBuildHandler, layerNum, beKilled)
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
function serverSeaWarTeamVoApi:getCurSelectRoad()
    local bRet = 0
    if self.userData and self.userData.line and self.userData.line[1] then
        bRet = self.userData.line[1]
    end
    return bRet
end

-- 获取上次选择路线的cd结束时间
function serverSeaWarTeamVoApi:getLastSelectRoadTime()
    local bRet = 0
    if self.userData and self.userData.line and self.userData.line[2] then
        bRet = self.userData.line[2]
    end
    return bRet
end

function serverSeaWarTeamVoApi:getSelectRoadLeftTime()
    local last = self:getLastSelectRoadTime()
    local bRet = last - base.serverTime
    return bRet
end

function serverSeaWarTeamVoApi:getAllianceCitySchedule(data)
    local selfData, otherData = self:getAllianceInfo()
    local function handler(target)
        local cur,total = 0,0
        if target and target[6] then
            total = SizeOfTable(target[6])
            cur = total
            for k, v in pairs(target[6]) do
                if v[1] and v[1] > 0 and v[1] < base.serverTime then
                    cur = cur - 1
                end
            end
        end
        return cur, total
    end
    if selfData and data[1] == selfData[1] and data[2] == selfData[2] then
        return handler(selfData)
    else
        return handler(otherData)
    end
end

function serverSeaWarTeamVoApi:getEquipSkillList()
    local bRet = {}
    if self.allianceData and self.allianceData.skill then
        bRet = self.allianceData.skill
    end
    return bRet
end

function serverSeaWarTeamVoApi:getSkillSelected(sid)
    local equip = self:getEquipSkillList()
    local key = tonumber(sid) == nil and sid or "s"..sid
    if equip[key] then
        return true
    else
        return false
    end
end

function serverSeaWarTeamVoApi:getCurEnergy()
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

function serverSeaWarTeamVoApi:getEnergyLastTime()
    local bRet = 0
    if self.allianceData and self.allianceData.energycd then
        bRet = self.allianceData.energycd
    end
    return bRet
end

function serverSeaWarTeamVoApi:getEnergySchedule()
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

function serverSeaWarTeamVoApi:getSkillStatus(sid)
    local list = self:getEquipSkillList()
    local key = tonumber(sid) == nil and sid or "s"..sid
    local skill = list[key]
    if skill and skill[1] and skill[1]>0 and skill[1]>base.serverTime then
        return 1, skill[1]-base.serverTime
    end
    return 0 -- 未使用
end

function serverSeaWarTeamVoApi:getSkillCfg(sid)
    local cfg = self:getCfg("skillList")
    if cfg[1][sid] then
        return cfg[1][sid]
    end
    if cfg[2][sid] then
        return cfg[2][sid]
    end
end

function serverSeaWarTeamVoApi:getSkillNameStr(sid)
    return getlocal("serverSeaWarTeam_skillName_"..sid)
end

function serverSeaWarTeamVoApi:getShopResetTime()
    local time = 0
    if self.userData and self.userData.shopt then
        time = self.userData.shopt + self:getCfg("shopRefreshDays") * 86400
    end
    return time
end

function serverSeaWarTeamVoApi:getShopRefreshLeftTime()
    local time = self:getShopResetTime()
    local bRet = time - base.serverTime
    if bRet < 0 then
        bRet = 0
    end
    return bRet
end

function serverSeaWarTeamVoApi:refreshShopResetTime()
    if self:getShopResetTime() < base.serverTime then
        self.userData.shopt = self.userData.shopt + self:getCfg("shopRefreshDays") * 86400
        self.userData.shop = {}
    end
end

function serverSeaWarTeamVoApi:getCoinNum()
    local coins = 0
    if self.userData and self.userData.coins then
        coins = self.userData.coins
    end
    return coins
end

function serverSeaWarTeamVoApi:getShopBuyNum(key)
    local num = 0
    if self.userData and self.userData.shop and self.userData.shop[key] then
        num = self.userData.shop[key]
    end
    return num
end

function serverSeaWarTeamVoApi:getShopLeftNum(key)
    local cfg = self:getCfg("shopList")[key]
    if cfg.limit then
        return cfg.limit - self:getShopBuyNum(key)
    end
    return 99999999
end

function serverSeaWarTeamVoApi:getBothData(tType)
    local data1, data2 = self:getAllianceInfo()
    if tType == 1 then
        return data1
    else
        return data2
    end
end

-- 获取路线内据点战败情况数字
function serverSeaWarTeamVoApi:getCityNumStatus(tType,road)
    local roadCfg = self:getCfg("overviewMap")[road]
    local total = roadCfg.buildingNums
    local cur = total
    local function checkFire(buildKey)
        local data = self:getBothData(tType)
        local bRet = false
        if data and data[6] then
            local cityData = data[6][buildKey]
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
function serverSeaWarTeamVoApi:getBuildData(buildKey, idx)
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

function serverSeaWarTeamVoApi:setBuildData(buildKey,idx,value)
    if self.mapData and self.mapData[buildKey] and self.mapData[buildKey][idx] then
        self.mapData[buildKey][idx] = value
    end
end

-- 获取建筑的显示状态，0=未解锁 1=守军 2=漂雷 3=燃烧 4=摧毁
function serverSeaWarTeamVoApi:getBuildStatus(buildKey)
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
function serverSeaWarTeamVoApi:getBuildStatusStr(buildKey)
    local status = self:getBuildStatus(buildKey)
    return getlocal("serverSeaWarTeam_buildStatus"..status)
end

function serverSeaWarTeamVoApi:getLineShow(buildKey)
    if self:getBuildStatus(buildKey) == 4 then
        return true
    else
        return false
    end
end

function serverSeaWarTeamVoApi:getMapHeadBgType(buildKey)
    local uid = self:getBuildData(buildKey, 2)
    if uid == 0 then
        return 1
    end
    if uid == playerVoApi:getUid() then
        return 2
    end
    return 3
end

function serverSeaWarTeamVoApi:getBuildCfg(buildKey)
    return self:getCfg("buildingList")[buildKey]
end

function serverSeaWarTeamVoApi:getBuildType(buildKey)
    local cfg = self:getBuildCfg(buildKey)
    return cfg.bType
end

function serverSeaWarTeamVoApi:getSelfBuffNum()
    local tmp = self:getCurBuffList()
    if tmp then
        return SizeOfTable(tmp)
    end
    return 0
end

function serverSeaWarTeamVoApi:getBuildName(buildKey)
    return getlocal("serverSeaWarTeam_mapBuildName_"..buildKey)
end

function serverSeaWarTeamVoApi:getBuildTypeStr(buildType)
    return getlocal("serverSeaWarTeam_buildType_"..buildType)
end

function serverSeaWarTeamVoApi:setDisplayTroopData(tmpTroop)
    if tmpTroop == nil then
        tmpTroop = {}
    end
    if tmpTroop then 
        if tmpTroop.fleetInfo then
            for k, v in pairs(tmpTroop.fleetInfo) do
                if v and v[1] and v[2] then
                    local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                    local num=tonumber(v[2])
                    tankVoApi:setTanksByType(G_troopType_serverSeaWarTeam_other,k,tid,num)
                else
                    tankVoApi:deleteTanksTbByType(G_troopType_serverSeaWarTeam_other,k)
                end
            end
        else
            for k=1,6,1 do
                tankVoApi:deleteTanksTbByType(G_troopType_serverSeaWarTeam_other,k)
            end
        end
        if tmpTroop.hero then
            for k, v in pairs(tmpTroop.hero) do
                heroVoApi:setTroopsByPos(k,v,G_troopType_serverSeaWarTeam_other)
            end
        else
            for k=1,6,1 do
                heroVoApi:deletTroopsByPos(k,G_troopType_serverSeaWarTeam_other)
            end
        end
        if tmpTroop.heroList then
            heroVoApi:setHeroListForDisplay(G_troopType_serverSeaWarTeam_other,tmpTroop.heroList)
        end
        if tmpTroop.se then
            superEquipVoApi:setBattleEquip(G_troopType_serverSeaWarTeam_other,tmpTroop.se)
        else
            superEquipVoApi:setBattleEquip(G_troopType_serverSeaWarTeam_other,nil)
        end
        if tmpTroop.plane then
            planeVoApi:setBattleEquip(G_troopType_serverSeaWarTeam_other,tmpTroop.plane)
        else
            planeVoApi:setBattleEquip(G_troopType_serverSeaWarTeam_other,nil)
        end
        if tmpTroop.sequipSkill then
            redEquipVoApi:setBattleEquipSkill(G_troopType_serverSeaWarTeam_other,tmpTroop.sequipSkill)
        else
            redEquipVoApi:setBattleEquipSkill(G_troopType_serverSeaWarTeam_other,nil)
        end
        if tmpTroop.aitroops then
            AITroopsFleetVoApi:setAITroopsByType(G_troopType_serverSeaWarTeam_other, tmpTroop.aitroops)
        else
            AITroopsFleetVoApi:deleteAITroopsByType(G_troopType_serverSeaWarTeam_other)
        end

        GF_setTroops(G_troopType_serverSeaWarTeam_other, tmpTroop)

        if tmpTroop.airship == nil then
            warAirShipTroopsVoApi:setAirShipId(G_troopType_serverSeaWarTeam_other, nil)
        end
        if tmpTroop.mecha == nil then
            mechaTroopsVoApi:setMechaId(G_troopType_serverSeaWarTeam_other, nil)
        end
    end
end

function serverSeaWarTeamVoApi:getBuildSp(buildKey,callFunc)
    local buildCfg = self:getBuildCfg(buildKey)
    local buildSp = nil
    if callFunc then
        buildSp = LuaCCSprite:createWithSpriteFrameName("seaWar_mapBuild"..buildCfg.bPic..".png",callFunc)
    else
        buildSp = CCSprite:createWithSpriteFrameName("seaWar_mapBuild"..buildCfg.bPic..".png")
    end
    return buildSp
end

function serverSeaWarTeamVoApi:getMemberList()
    return self.memberList
end

function serverSeaWarTeamVoApi:getBuffCfg(buffKey)
    return self:getCfg("buffList")[buffKey]
end

function serverSeaWarTeamVoApi:getBuffValueStr(buffKey)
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

function serverSeaWarTeamVoApi:getBuffDescStr(buffKey,paramTb)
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

function serverSeaWarTeamVoApi:getSkillDescStr(skillKey)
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

function serverSeaWarTeamVoApi:checkShowBuffBtnForBuildInfo(buffList)
    for k,v in pairs(buffList) do
        if self:getBuffCfg(v) ~= nil then
            return true
        end
    end
    return false
end

function serverSeaWarTeamVoApi:getCrossServerIp()
    return self.crossIp
end

function serverSeaWarTeamVoApi:formatReportList(list)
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

function serverSeaWarTeamVoApi:getCoinItem()
    local item = FormatItem(self:getCfg("shopProp"))[1]
    return item
end

function serverSeaWarTeamVoApi:getTaskData()
    return self.taskData
end

function serverSeaWarTeamVoApi:checkTaskCompleted(key,idx)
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
function serverSeaWarTeamVoApi:getTaskStatus(key,idx)
    local bRet = 0
    -- 先判断是否已领奖
    if self.userData and self.userData.task[key] and #self.userData.task[key] > 0 then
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

function serverSeaWarTeamVoApi:checkTaskHasReward(key)
    local list = self:getCfg("taskList")[key]
    for k,v in pairs(list) do
        if self:getTaskStatus(key,v.index) == 1 then
            return true
        end
    end
    return false
end

function serverSeaWarTeamVoApi:checkTaskCanReward()
    local list = self:getCfg("taskList")
    for k,v in pairs(list) do
        if self:checkTaskHasReward(k) == true then
            return true
        end
    end
    return false
end

-- 获取积分
-- 123天 4=总和
-- isAlliance：是否为军团
function serverSeaWarTeamVoApi:getDayScore(tType, day, isAlliance)
    local bRet = 0
    local data = serverSeaWarTeamVoApi:getTaskData()
    local dataIdx = isAlliance == true and 4 or 5
    if data and data[tType] then
        if day == 4 then
            for i=1,3,1 do
                bRet = bRet + data[tType][dataIdx][i]
            end
        else
            bRet = data[tType][dataIdx][day]
        end
    end
    return bRet
end

function serverSeaWarTeamVoApi:getRankList(tType,idx)
    local bRet = {}
    if self.rankList and self.rankList[tType] and self.rankList[tType][idx] then
        bRet = self.rankList[tType][idx]
    end
    return bRet
end

function serverSeaWarTeamVoApi:getMyRankData()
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
function serverSeaWarTeamVoApi:getRankVsScore(tType,idx,mySelf)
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

-- 获取参赛服务器列表
function serverSeaWarTeamVoApi:getServerList()
    local bRet = {}
    if self:isStart() == true then
        bRet = self.warCfg.servers
    end
    return bRet
end

-- 帮助文字
function serverSeaWarTeamVoApi:getHelpContentList(showType)
    local list = {}
    local colorList = {}
    local temNum = 20
    local headStr = "serverSeaWarTeam_help"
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
                            elseif titleIndex==1 and subtitleIndex==2 and contentIndex==1 then
                                param = {self:getCfg("joinLimit")}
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
function serverSeaWarTeamVoApi:checkCanBeSkilled(buildKey)
    if self:getBuildStatus(buildKey) == 1 or self:getBuildStatus(buildKey) == 2 then
        return true
    end
    return false
end

-- 设置攻击部队  是否兑换
function serverSeaWarTeamVoApi:checkRate()
    if self:getCfg("exchangeATroops") == -1 then
        return false
    else
        return true
    end
end

-- 过滤掉5.5级以下的船
-- troopType:此参数非空，则需要增加已兑换的船
function serverSeaWarTeamVoApi:fleetFilter(troop,troopType)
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
function serverSeaWarTeamVoApi:refreshCurBuffList()
    self.curBuffList = {}
    local tmp = self:getBuffList()
    for k, v in pairs(tmp) do
        if self:checkBuffActive(k) == true then
            self.curBuffList[k] = v
        end
    end  
end

-- 获取原始buff数据
function serverSeaWarTeamVoApi:getBuffList(buffKey)
    if self.buffList then
        if buffKey then
            return self.buffList[buffKey]
        else
            return self.buffList
        end
    end
end

-- 获取当前生效的buff
function serverSeaWarTeamVoApi:getCurBuffList(buffKey)
    if buffKey then
        return self.curBuffList[buffKey]
    else
        return self.curBuffList
    end
end

-- 获取buff配置的持续时间
function serverSeaWarTeamVoApi:getBuffDuration(buffKey)
    local cfg = self:getBuffCfg(buffKey)
    return cfg.duration
end

function serverSeaWarTeamVoApi:getBuffStartTime(buffKey)
    local vo = self:getBuffList(buffKey)
    if vo then
        return vo[1]
    end
end

-- 获取buff结束时间，如果是永久生效则返回nil
function serverSeaWarTeamVoApi:getBuffEndTime(buffKey,st)
    local d = self:getBuffDuration(buffKey)
    if d then
        return st + d
    end
end

-- 判断buff是否生效
function serverSeaWarTeamVoApi:checkBuffActive(buffKey, targetTime)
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

function serverSeaWarTeamVoApi:checkCanUseSkill(sid,noTips)
    local skillKey = "s" .. sid
    local cfg = self:getSkillCfg(skillKey)
    if cfg.isActive ~= 1 then
        return false
    end
    if cfg.needEnergy and serverSeaWarTeamVoApi:getCurEnergy() < cfg.needEnergy then
        if noTips ~= true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_skillPrompt2"),28)
        end
        return false
    else
        return true
    end
end

function serverSeaWarTeamVoApi:removeBuildDefender(buildKey)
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

function serverSeaWarTeamVoApi:addMainBuildData(data)   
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

function serverSeaWarTeamVoApi:getBuildRoad(buildKey)
    return self:getBuildCfg(buildKey)["route"]
end

-- 前端发送同步消息 200
function serverSeaWarTeamVoApi:syncData(sType,paramTb)
    -- 给军团其他玩家同步数据
    local params={aid=playerVoApi:getPlayerAid(),uid=playerVoApi:getUid()}
    if sType==200 then -- 建筑燃烧
        params.mapInfo = paramTb.mapInfo
    end
    local channelType = playerVoApi:getPlayerAid()+1
    chatVoApi:sendUpdateMessage(sType,params,channelType)
end

-- 前端收取同步消息 200
function serverSeaWarTeamVoApi:reciveData(sType,params)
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
    if sType==200 then -- 建筑燃烧
        if params.mapInfo then
            self:refreshMapData(params.mapInfo)
            local buildList = {}
            for k,v in pairs(params.mapInfo) do
                table.insert(buildList,k)
            end
            local data = {flag=1, buildList=buildList}
            eventDispatcher:dispatchEvent("sswt.map.refresh",data)
        end
    end 
end

function serverSeaWarTeamVoApi:getBattleEnemyName(name)
    if string.sub(name,1,4) == "sswt" then
        return getlocal("serverSeaWarTeam_battleNpc"),true
    else
        return name
    end
end

-- 准备期不显示对手数据，用空对手
function serverSeaWarTeamVoApi:getNullData()
    return { 0, 0, getlocal("world_war_landType_unknow"), {1,1,1,1}, 0, "-/-" }
end

function serverSeaWarTeamVoApi:getAllianceNameStr(data)
    local bRet = ""
    if data then
        if data[1] and data[1] ~= 0 then
            bRet = "S"..data[1].." "
        end
        if data[3] then
            bRet = bRet..data[3]
        end
    end
    return bRet
end

-- 获取没条路线选择的人数和上限
function serverSeaWarTeamVoApi:getRoadMemberNum(road)
    local bRet1, bRet2 = 0, 0
    if road < 4 then
        if self.roadMemberNum and self.roadMemberNum[road] then
            bRet1 = self.roadMemberNum[road]
        end
        bRet2 = self:getCfg("overviewMap")[road]["memberLimit"]
    end
    return bRet1, bRet2
end

function serverSeaWarTeamVoApi:getBuffIconPic(buffkey)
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


function serverSeaWarTeamVoApi:checkBuildInMyRoad(buildKey)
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

function serverSeaWarTeamVoApi:setTroop3RefreshFlag(flag)
    self.troopNeedRefresh = flag
end

function serverSeaWarTeamVoApi:getTroop3RefreshFlag()
    return self.troopNeedRefresh
end

function serverSeaWarTeamVoApi:addTroopInfoBtn(parent,layerNum,pos)
    local rate1=serverSeaWarTeamVoApi:getCfg("bdRate")*100
    local rate2=serverSeaWarTeamVoApi:getCfg("singleAddRate1")*100
    local rate3=serverSeaWarTeamVoApi:getCfg("singleAddRate2")*100
    local rate4=serverSeaWarTeamVoApi:getCfg("exchangeATroops")
    local rate5=serverSeaWarTeamVoApi:getCfg("exchangeTroops")
    local maxTroopNum = serverSeaWarTeamVoApi:getCfg("addLimit")
    local paramTb = {nil, {rate1}, nil, {rate2,rate3}, {maxTroopNum},{rate4,rate5,rate5}}
    G_addInfoBtn(parent, layerNum, pos, 7, "serverSeaWarTeam_setTroop3Info", {paramTb = paramTb, anchorCcp = ccp(0, 1)})
end

-- 通过路线id计算出当前地图的归属方
function serverSeaWarTeamVoApi:getTypeByRoad(road)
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
function serverSeaWarTeamVoApi:getRoadAllFireBuildKey(road)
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
function serverSeaWarTeamVoApi:fireEndToDestroy(buildKey)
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
function serverSeaWarTeamVoApi:checkEnemyRoadPass(road)
    local data = self:getBothData(2)
    local bRet = false
    if data and data[6] then
        local mainBuild = self:getCfg("overviewMap")[road]["mainBuilding"]
        local cityData = data[6][mainBuild]
        if cityData and cityData[1] and cityData[1] > 0 and cityData[1] < base.serverTime then
            bRet = true
        end
    end
    return bRet
end

-- 目标建筑摧毁，判断后置建筑是否需要解锁，返回需要的建筑
function serverSeaWarTeamVoApi:getTargetUnlockBuilds(buildKey)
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
function serverSeaWarTeamVoApi:checkSetAllTroops()
    local function checkFunc(troopType)
        local troops = tankVoApi:getTanksTbByType(troopType,{noCheck=true})
        for k,v in pairs(troops) do
            if v and type(v) == "table" and #v > 0 then
                return true
            end
        end
        return false
    end
    local flag1 = checkFunc(G_FIGHT_TYPE_ServerSea1)
    local flag2 = checkFunc(G_FIGHT_TYPE_ServerSea2)
    return flag1 and flag2
end









