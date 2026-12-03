require "luascript/script/config/gameconfig/unionDrillCfg"

unionDrillVoApi=
{   
    initTime = 0, -- 是否初始化

    roomList = nil, -- 房间列表
    roomInfo = nil, -- 房间信息（有房间）
    lastInviteTime = 0, -- 最近一次发送军团邀请

    score = 0, -- 积分
    attlog = nil, -- 副本日志
    fubenDiff = nil, -- 当前已通过最大副本难度 

    battleInitData = nil, -- 战场副本数据
    myIslandKey = nil, -- 我的海岛key
    myFleetPool = nil, -- 我的所有船镜像
    myFleetPoolNum = 0, -- 我带了多少船

    returnWindowSD = nil, -- 当前显示的小浮窗
    showRoomInfoOrMapSceneFlag = false, -- 当前是否显示组队界面或者战场界面

    scoutReportList = {}, -- 存储战报数据
    quitCdTime = 0, -- 上次强制退出的时间戳
    lastLeaveTime =0, -- 上次主动离开房间的时间戳

    raidFlag = 0, -- 扫荡标识
}

-- 清理数据
function unionDrillVoApi:clear()

    self.initTime = 0

    self.roomList = nil
    self.roomInfo = nil
    self.lastInviteTime = 0

    self.score = 0
    self.attlog = nil
    self.fubenDiff = nil

    self.battleInitData = nil
    self.myIslandKey = nil
    self.myFleetPool = nil
    self.myFleetPoolNum = 0
    
    self.showRoomInfoOrMapSceneFlag = false

    self.scoutReportList = {}
    self.quitCdTime = 0
    self.lastLeaveTime = 0

    self:closeWindowSD()
    self.returnWindowSD = nil

    self.raidFlag = nil
end

function unionDrillVoApi:initData(data)
    if data then

        self.initTime = base.serverTime

        if data.maxlv then
            self.fubenDiff = data.maxlv
        end

        if data.list then
            self.roomList = data.list
        end

        if data.roominfo then
            self.roomInfo = data.roominfo
        else
            self.roomInfo = nil
        end

        if data.battledata then
            self.roomInfo = nil
            self.battleInitData = data.battledata
            self:initTroopData()
        else
            self.battleInitData = nil
        end

        if data.attlog then
            self.battleLog = data.attlog
        end

        if data.quitCD then
            self.quitCdTime = data.quitCD
        end

        if data.raid then
            self.raidFlag = data.raid
        end

        self:initMyIslandKey()

        self.myFleetPool = nil
        self:getAllMyFleets()
    end
end

-- 请求房间列表
function unionDrillVoApi:requestRoomListData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if callBack then
            callBack(ret)
        end
    end
    socketHelper:unionDrillRoomList(requestCallBack)
end

-- 加入房间
function unionDrillVoApi:requestJoinRoom(callBack,roomId)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.uniondrill and sData.data.uniondrill.roominfo then
                self:sendSyncData(162, {teamInfo = sData.data.uniondrill.roominfo, time = sData.ts})
            end
            if callBack then
                callBack(true)
            end
        else
            if callBack then
                callBack(false)
            end
        end
    end
    socketHelper:unionDrillJoinRoom(requestCallBack,roomId)
end

-- 刷新自己出征队列的数据
function unionDrillVoApi:requestTroopQueueRefresh(callBack)
    local function requestCallBack(fn,data)
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("回调方法！！！！！！！！！！！！！！"),28)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if self.battleInitData then
                if sData.data.troops then
                    self.battleInitData.troops = sData.data.troops
                end
                if sData.data.queue then
                    self.battleInitData.queue = sData.data.queue
                end
                self.myFleetPool = nil
                self:getAllMyFleets()
                self:initTroopData()
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:unionDrillTroopQueueRefresh(requestCallBack)
end

-- 刷新战场数据
function unionDrillVoApi:requestTroopQueueRefresh(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack(true)
            end
        else
            if callBack then
                callBack(false)
            end
        end
    end
    socketHelper:unionDrillBattleDataRefresh(requestCallBack, self:getMyRoomId())
end

-- 扫荡
function unionDrillVoApi:raidHandler()
    local function raidRequestCallBack(fn, data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData.data.useruniondrill then
                self.raidFlag = sData.data.useruniondrill.raid or self.raidFlag
            end
            if sData.data.reward and sData.data.reward.scores then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("super_weapon_challenge_raid_complete"),28)
                unionDrillVoApi:showUnionDrillScoreReward(sData.data.reward.scores, sData.data.reward.score1)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_raidPrompt1"),28)
            end
        end
    end
    socketHelper:unionDrillRaid(raidRequestCallBack)
end

-- 联合军演 欢迎界面
function unionDrillVoApi:showMainDialog(layerNum)
    if self:isOpen()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_unlockTip",{getlocal("unionDrill_title"),unionDrillCfg.main.unlocklevel}),28)
        do return end
    end
    -- if allianceVoApi:isHasAlliance()==false then
    --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_alliancePrompt"),28)
    --     do return end
    -- end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillHelloDialog"
        local td=unionDrillHelloDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("unionDrill_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 房间列表
function unionDrillVoApi:showRoomListDialog(layerNum)
    if unionDrillVoApi:checkFuncOpen()==false then
        do return end
    end
    require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillRoomListDialog"
    local td=unionDrillRoomListDialog:new()
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("unionDrill_roomList"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 房间信息
function unionDrillVoApi:showRoomInfoDialog(layerNum)
    self:closeWindowSD()
    self:setRoomOrMapFlag(true)
    require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillRoomInfoDialog"
    local td=unionDrillRoomInfoDialog:new()
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("unionDrill_roomInfo"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 商店界面
function unionDrillVoApi:showShopDialog(layerNum)
    local function showDialog(data)
        require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillShopDialog"
        local td=unionDrillShopDialog:new(data)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("superEquipLimit_tab2"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.useruniondrill then
                showDialog(sData.data.useruniondrill)
            end
        end
    end
    socketHelper:unionDrillShopInit(requestCallBack)
end

-- 战场界面
function unionDrillVoApi:showBattleMapDialog(layerNum)
    if unionDrillVoApi:checkFuncOpen()==false then
        do return end
    end
    self:closeWindowSD()
    self:setRoomOrMapFlag(true)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillMapScene"
        local td=unionDrillMapScene:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("superEquipLimit_tab2"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 防守部队
function unionDrillVoApi:showDefenseTroopDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillDefenseDialog"
    local td=unionDrillDefenseDialog:new()
    local tabStr = {getlocal("fleetInfoTitle2"),getlocal("fight_scene_repaire")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("unionDrill_defenseTroop"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 出征设置部队
function unionDrillVoApi:showAttackSetTroopDialog(layerNum,key,callBack)
    require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillSetTroopDialog"
    local td=unionDrillSetTroopDialog:new(key,callBack)
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("fleetCard"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 选择难度
function unionDrillVoApi:showSelectDiffSmallDialog(layerNum,callBack)
    require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillSelectDiffSD"
    local td=unionDrillSelectDiffSD:new()
    local params = {width = 560, height = 680, layerNum = layerNum, selectCallBack = callBack, titleStr = getlocal("unionDrill_selectDiff")}
    td:init(params)
end

-- 扫荡小界面
function unionDrillVoApi:showRaidSmallDialog(layerNum,callBack)
    if unionDrillVoApi:checkFuncOpen()==false then
        do return end
    end
    local function showDialog()
        if unionDrillVoApi:getUnlockFubenDiff() == nil or unionDrillVoApi:getUnlockFubenDiff() <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_raidPrompt2"),28)
            do return end
        end
        require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillRaidSD"
        local td = unionDrillRaidSD:new()
        local params = {layerNum = layerNum, closeCallBack = callBack, titleStr = getlocal("elite_challenge_raid_btn"), width = 560, height = 460}
        td:init(params)
    end
    unionDrillVoApi:requestRoomListData(showDialog)
end

-- 任务界面
function unionDrillVoApi:showTaskDialog(layerNum)
    local function showDialog(data)
        require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillTaskSD"
        local td=unionDrillTaskSD:new()
        td:init(layerNum,data)
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.useruniondrill then
                self.fubenDiff = sData.data.useruniondrill.maxlv
                showDialog(sData.data.useruniondrill)
            end
        end
    end
    socketHelper:unionDrillTaskInit(requestCallBack)
end

-- 点击战场海岛
function unionDrillVoApi:showIslandInfoSmallDialog(layerNum,key)
    local function callBack()
        require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillIslandInfoSD"
        local td=unionDrillIslandInfoSD:new()
        td:init(layerNum,key)
    end
    local isNpcFlag = unionDrillVoApi:checkIslandIsNpc(key)
    if isNpcFlag==false then
        local islandVo = unionDrillVoApi:getMemberData(key)
        local userId = islandVo[1]
        armyUniformVoApi:requestUserArmyUniformData(callBack, userId)
    else
        callBack()
    end
end

-- 实时战况
function unionDrillVoApi:showActualSmallDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillActualBattleSD"
    local td=unionDrillActualBattleSD:new()
    td:init(layerNum,key)
end

-- 部队详情
function unionDrillVoApi:showTroopDetailSmallDialog(layerNum,parent,troop)
    require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillTroopDetailSD"
    local td=unionDrillTroopDetailSD:new()
    td:init(layerNum,parent,troop)
end

-- 结算小面板
function unionDrillVoApi:showResultSmallDialog(layerNum,parent,data)
    require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillResultSD"
    local td=unionDrillResultSD:new()
    td:init(layerNum,parent,data)
end

-- 灭火小面板
function unionDrillVoApi:showOutFireDialog(layerNum,parent,islandKey)
    require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillOutFireSD"
    local td=unionDrillOutFireSD:new()
    td:init(layerNum,parent,islandKey)
end

-- 浮窗小面板
function unionDrillVoApi:showWindowSmallDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillReturnWindowSD"
    local td=unionDrillReturnWindowSD:new()
    td:init(layerNum)
    self:setWindowSD(td)
end

-- 侦查战报
function unionDrillVoApi:showScoutReportDialog(layerNum,eid)
    require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillScoutReportDialog"
    local td=unionDrillScoutReportDialog:new(eid)
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("unionDrill_scoutTitle"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

function unionDrillVoApi:showIntroduce(layerNum)
    if self:checkFirstIntroduceFlag()==true then
        self:setFirstIntroduceFlag()
        local pageData = {}
        local page1 = { pic="public/unionDrill/unionDrill_introduce1.jpg", centerDesc=getlocal("unionDrill_introduceCenter1") }
        table.insert(pageData,page1)
        local page2 = { pic="public/unionDrill/unionDrill_introduce2.jpg", topDesc=getlocal("unionDrill_introduceTop2"), centerDesc=getlocal("unionDrill_introduceCenter2") }
        table.insert(pageData,page2)
        local params = {}
        params.pageData = pageData
        params.bottomDesc = getlocal("unionDrill_initTroopNum",{unionDrillVoApi:getMyFleetNum()})
        self:showGameIntroduceSmallDialog(layerNum,params)
    end
end

-- 副本玩法介绍
-- 通用方法，通过params控制
function unionDrillVoApi:showGameIntroduceSmallDialog(layerNum,params)
    require "luascript/script/game/scene/gamedialog/unionDrill/unionDrillGameIntroduceSD"
    local td=unionDrillGameIntroduceSD:new()
    td:init(layerNum,params)
end

function unionDrillVoApi:getOpenLevel()
    return unionDrillCfg.main.unlocklevel
end

function unionDrillVoApi:isOpen()
    if base.unionDrillSwitch==1 and playerVoApi:getPlayerLevel()>=unionDrillCfg.main.unlocklevel then
        return true
    else
        return false
    end
end

function unionDrillVoApi:getRoomList()
    return self.roomList
end

function unionDrillVoApi:formatRoomListData(roomInfo,refreshTime)
    local vo = {}
    table.insert(vo, roomInfo.roomid)
    table.insert(vo, roomInfo.members)
    table.insert(vo, roomInfo.lv)
    table.insert(vo, roomInfo.status)
    table.insert(vo, SizeOfTable(roomInfo.members))
    table.insert(vo, roomInfo.st)
    if refreshTime then
        table.insert(vo, refreshTime)
    end
    return vo
end

function unionDrillVoApi:addRoomList(roomInfo)
    if roomInfo then
        if self.roomList == nil then
            self.roomList = {}
        end
        table.insert(self.roomList, self:formatRoomListData(roomInfo))
    end
end

function unionDrillVoApi:refreshRoomInfo(params)
    if params.teamInfo then
        local newVo = self:formatRoomListData(params.teamInfo, params.refreshTime)
        if G_checkIsSameString(params.teamInfo.roomid, self:getMyRoomId()) == true then
            self.roomInfo = params.teamInfo
        end
        if self.roomList then
            for k, v in pairs(self.roomList) do
                if G_checkIsSameString(v[1], newVo[1]) == true then
                    if v[7] == nil or tonumber(v[7]) <= tonumber(newVo[7]) then
                        self.roomList[k] = newVo
                    end
                    do return end
                end
            end
        end
    end
end

function unionDrillVoApi:removeUserFromRoom(roomid, uid, key)
    if G_checkIsSameString(roomid, self:getMyRoomId()) == true then
        if self.roomInfo and self.roomInfo.members then
            if self.roomInfo.members[key] and G_checkIsSameNumber(self.roomInfo.members[key][1], uid) == true then
                self.roomInfo.members[key] = nil
            else
                for k, v in pairs(self.roomInfo.members) do
                    if G_checkIsSameNumber(v[1], uid) == true then
                        self.roomInfo.members[k] = nil
                        do break end
                    end
                end
            end
        end
    else
        if self.roomList then
            for k, v in pairs(self.roomList) do
                if G_checkIsSameString(v[1], roomid) == true then
                    if v[2] then
                        if v[2][key] and G_checkIsSameNumber(v[2][key][1], uid) == true then
                            self.roomList[k][2][key] = nil
                        else
                            for kk, vv in pairs(v[2]) do
                                if G_checkIsSameNumber(vv[1], uid) == true then
                                    self.roomList[k][2][kk] = nil
                                    do break end
                                end
                            end
                        end
                    end
                    do return end
                end
            end
        end
    end
end

function unionDrillVoApi:removeRoomList(roomid)
    -- 移除需要排队
    if self.rmRoomQue == nil then
        self.rmRoomQue = {}
    end

    if #self.rmRoomQue <= 0 and self.removeRoomFlag == nil then
        self:removeRoomReal(roomid)
    else
        table.insert(self.rmRoomQue, roomid)
    end
end

function unionDrillVoApi:removeRoomReal(roomid)
    self.removeRoomFlag = true
    if self.deleteRoomList == nil then
        self.deleteRoomList = {}
    end
    self.deleteRoomList[roomid] = true
    for k, v in pairs(self.roomList) do
        if G_checkIsSameString(v[1], roomid) == true then
            table.remove(self.roomList, k)
            do break end
        end
    end
    if #self.rmRoomQue > 0 then
        self:removeRoomReal(self.rmRoomQue[1])
        table.remove(self.rmRoomQue, 1)
        do return end
    end
    self.removeRoomFlag = nil
    -- 全部移除结束，刷新列表
    if self:getMyRoomId() and self.deleteRoomList[self:getMyRoomId()] == true then
        eventDispatcher:dispatchEvent("unionDrill.room.refresh",{flag = 6, rid = self:getMyRoomId()})
        eventDispatcher:dispatchEvent("unionDrill.window.refresh",{flag = 6, rid = self:getMyRoomId()})
    end
    self.deleteRoomList = nil
    eventDispatcher:dispatchEvent("unionDrill.roomList.refresh",{})
end

function unionDrillVoApi:getRoomInfo()
    return self.roomInfo or self:getBattleInitData()
end

function unionDrillVoApi:checkShowListOrInfo(layerNum)
    if unionDrillVoApi:checkFuncOpen()==false then
        do return end
    end
    local function callBack(flag)
        if flag==true then
            self:closeWindowSD()
            if self:getBattleInitData()~=nil then
                self:showBattleMapDialog(layerNum)
            elseif self:getRoomInfo()~=nil then
                self:showRoomInfoDialog(layerNum)
            else
                self:showRoomListDialog(layerNum)
            end
        end
    end
    self:requestRoomListData(callBack)
end

function unionDrillVoApi:checkCaptainIsMe()
    local bRet = false
    local roomInfo = self:getRoomInfo()
    if roomInfo and roomInfo.owner then
        if G_checkIsSameNumber(roomInfo.owner,playerVoApi:getUid())==true then
            bRet = true
        end
    end
    return bRet
end

function unionDrillVoApi:checkDiffUnlock(diff)
    local bRet = true
    local cfg = unionDrillCfg.fight[diff]
    local str = nil
    if playerVoApi:getPlayerLevel()<cfg.levelLimit then
        bRet = false
        str = getlocal("port_scene_building_unlockTip",{"",cfg.levelLimit})
    elseif self:getUnlockFubenDiff() and self:getUnlockFubenDiff()<(diff-1) then
        bRet = false
        str = getlocal("unionDrill_fubenUnlockPrompt")
    end
    return bRet,str
end

function unionDrillVoApi:invitedHandler(callBack,diffLv,roomId)
    if unionDrillVoApi:checkFuncOpen()==false then
        do return end
    end
    local lockFlag,lockStr = self:checkDiffUnlock(diffLv)
    if lockFlag==false then
        local showStr = getlocal("unionDrill_lockPrompt",{lockStr})
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),showStr,28)
        do return end
    end
    local quitCdFlag,hasTime = self:checkQuitCdTime()
    if quitCdFlag==true then
        local showStr = getlocal("unionDrill_quitCdTime",{hasTime})
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),showStr,28)
        do return end
    end
    if (base.serverTime-self:getLastLeaveRoomTime())<unionDrillCfg.main.rejoinInterval then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_leaveTimePrompt",{self:getLastLeaveRoomTime()+unionDrillCfg.main.rejoinInterval-base.serverTime}),28)
        do return end
    end
    local function invitedCallBack(flag)
        if callBack then
            callBack(flag)
        end
    end
    self:requestJoinRoom(invitedCallBack,roomId)
end

-- 军团内邀请玩家
function unionDrillVoApi:inviteUserHandler(roomData, layerNum)
    local roomId = roomData.roomid
    local diff = roomData.lv
    local function sendHandler(tag,object)
        local channelType=tag or 1
        local sender=playerVoApi:getUid()
        local senderName=playerVoApi:getPlayerName()
        base.lastSendTime=base.serverTime
        local message=""--getlocal("unionDrill_inviteWords",{getlocal("unionDrill_diff"..diff)})
        local params = playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
        params.unionDrillRoomId = roomId
        params.unionDrillDiff = diff
        if channelType==1 then
            chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
        else
            local aid=playerVoApi:getPlayerAid()
            if aid then
                chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
            end
        end
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_movgazh1_sendSuccess"),28)
        self.lastInviteTime = base.serverTime
    end
    if self.lastInviteTime>0 and (base.serverTime-self.lastInviteTime)<60 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_invitePrompt",{60-(base.serverTime-self.lastInviteTime)}),28)
    elseif allianceVoApi:isHasAlliance()==true then
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
        allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,layerNum+1,sendHandler)
    end
end

function unionDrillVoApi:getOpenDateStr()
    local dayStr = ""
    for k,v in pairs(unionDrillCfg.main.openDays) do
        dayStr = dayStr..G_weekDayStr(v)..", "
    end
    local timeStr1 = unionDrillCfg.main.openTime[1]..":00"
    local timeStr2 = unionDrillCfg.main.openTime[2]..":00"
    return getlocal("unionDrill_openDate",{dayStr,timeStr1,timeStr2})
end

function unionDrillVoApi:getMyRoomId()
    local roomInfo = self:getRoomInfo()
    if roomInfo and roomInfo.roomid then
        return roomInfo.roomid
    end
end

----------------------  战场相关  ------------------------
function unionDrillVoApi:getEnemyLeftLifePercent(key)
    local leftLife = self:getMemberDataByKeyAndIdx(key,13)
    local maxLife = self:getMemberDataByKeyAndIdx(key,9)
    return leftLife/maxLife
end

-- 获取我的部队 按类型取
-- 1=全部船 2=待修理船 3=防守队列 4=出征队列key
function unionDrillVoApi:getTroopByType(tType)
    local data = self:getBattleInitData()
    local tb = {}
    if data and data.troops and data.troops[tType] then
        tb = data.troops[tType]
    end
    return tb
end

-- 副本中 舰队池（创建副本时所有船的镜像）
function unionDrillVoApi:getAllMyFleets()
    if self.myFleetPool==nil then
        local tb = self:getTroopByType(1)
        if tb==nil or SizeOfTable(tb)<=0 then
            do return end
        end
        self.myFleetPool = {}
        self.myFleetPoolNum = 0
        for k,v in pairs(tb) do
            self.myFleetPoolNum = self.myFleetPoolNum + v
            self.myFleetPool[tonumber(RemoveFirstChar(k))] = {v}
        end
    end
    return self.myFleetPool
end

-- 副本中 需要修理的船
function unionDrillVoApi:getNeedRepairFleets()
    local tb = self:getTroopByType(2)
    local bRet = {}
    for k,v in pairs(tb) do
        table.insert(bRet,{tonumber(RemoveFirstChar(k)),v})
    end
    return bRet
end

-- 副本中 获取我的出征队列
function unionDrillVoApi:getMyTroopQueueData(myTroopNum)
    local list = self:getTroopByType(4)
    local bRet = {}
    local tmpNum = 0
    for k,v in pairs(list) do
        local troop = self:getTroopQueue(v)
        if troop then
            troop.tid = v
            table.insert(bRet,troop)
            if troop.attacker==self:getMyIslandKey() then
                tmpNum = tmpNum + 1
            end
        end
    end
    if myTroopNum==true then
        return tmpNum
    end
    local function sortAsc(a, b)
        if a.t1 and b.t1 then
            return a.t1 > b.t1
        end
    end
    table.sort(bRet,sortAsc)
    return bRet
end

function unionDrillVoApi:getGroundCfg()
    return unionDrillCfg.groundList.g1
end

-- 副本数据
function unionDrillVoApi:getBattleInitData()
    return self.battleInitData
end

-- 获取副本中玩家与npc集合
function unionDrillVoApi:getMemberList()
    local data = self:getBattleInitData()
    if data and data.members then
        return data.members
    end
end

-- 获取副本中玩家或者npc数据
function unionDrillVoApi:getMemberData(key)
    local list = self:getMemberList()
    if list then
        return list[key]
    end
end

-- 获取副本难度等级
function unionDrillVoApi:getFubenDifficultLv()
    local data = self:getRoomInfo()
    local lv = 1
    if data and data.lv then
        lv = data.lv
    end
    return lv
end

function unionDrillVoApi:getIslandTypeAndId(key)
    local retType = string.sub(key,1,1)
    local retId = tonumber(RemoveFirstChar(key))
    return retType,retId
end

function unionDrillVoApi:getIslandPic(key)
    local lType,lId = self:getIslandTypeAndId(key)
    if self:checkMemberDead(key)==true and self:checkIslandIsNpc(key)==true then
        return "unionDrill_badLand"..lId..".png"
    end
    if lType=="n" then
        return "unionDrill_island"..lId..".png"
    else
        local skinId = self:getMemberDataByKeyAndIdx(key,15)
        if skinId and skinId>0 and baseSkinCfg[skinId] then
            return baseSkinCfg[skinId].pic,true
        else
            return "world_island_6.png"
        end
    end
end

function unionDrillVoApi:checkIslandIsNpc(key)
    if self:getIslandTypeAndId(key)=="n" then
        return true
    else
        return false
    end
end

function unionDrillVoApi:getIslandPos(key)
    local members = self:getMemberList()
    if members and members[key] and members[key][8] then
        local x = members[key][8][1] or 0
        local y = members[key][8][2] or 0
        return ccp(x,y)
    end
end

-- tid: 队列key 如果为空返回整个队列
function unionDrillVoApi:getTroopQueue(tid)
    local data = self:getBattleInitData()
    if data and data.queue then
        if tid then
            return data.queue[tid]
        else
            return data.queue
        end
    end
end

-- 获取整个副本所有行军队列
function unionDrillVoApi:getAllTroopQueue(noHelp,getNum)
    local queue = self:getTroopQueue()
    if queue then
        local list = {}
        for k,v in pairs(queue) do
            if noHelp==true and self:checkTroopIsHelp(v)==true then
            else
                v.tid = k
                table.insert(list,v)
            end
        end
        if getNum==true then
            return #list
        end
        local function sortAsc(a, b)
            if a.t1 and b.t1 then
                return a.t1 > b.t1
            end
        end
        table.sort(list,sortAsc)
        return list
    end
end

function unionDrillVoApi:checkTroopIsHelp(vo)
    if vo.status==3 then
        return true
    else
        return false
    end
end

function unionDrillVoApi:getTroopIconPic(x1,y1,x2,y2)
    local distanceX = x2 - x1
    local distanceY = y2 - y1
    -- 旋转弧度
    local radian = math.atan(distanceY / distanceX)
    -- 转换成旋转角度
    local angle = math.deg(radian)
    if distanceX>0 then
        angle = angle+180
    end
    local picType = 1
    local flipX = false
    -- 视野在左上角
    if angle >= -75 and angle <= -15 then
        picType = 4
        flipX = true
    -- 视野在右上角
    elseif angle >= 195 and angle < 255 then
        picType = 4
    -- 视野在左下角
    elseif angle >= 15 and angle <= 75 then
        picType = 5
        flipX = true
    -- 视野在右下角
    elseif angle >= 105 and angle <= 165 then
        picType = 5
    elseif angle > -75 and angle < 15 then -- 想左
        picType = 3
        flipX = true
    elseif angle > 165 and angle < 195 then -- 向右
        picType = 3
    elseif angle==-90 or (angle>75 and angle<90) or (angle>90 and angle<105) then -- 向下
        picType = 2
    end
    return picType,flipX
end

function unionDrillVoApi:getTargetDistance(key)
    local myPos = self:getIslandPos(self:getMyIslandKey())
    local targetPos = self:getIslandPos(key)
    local distance = math.ceil(worldScene:getDistance(myPos,targetPos))
    return distance
end

function unionDrillVoApi:initMyIslandKey()
    local memberList = self:getMemberList()
    if memberList then
        for k,v in pairs(memberList) do
            if G_checkIsSameNumber(v[1],playerVoApi:getUid())==true then
                self.myIslandKey = k
                do return end
            end
        end
    end
end

function unionDrillVoApi:getMapMidX()
    local memberList = self:getMemberList()
    local minX=9999999
    local maxX=0
    if memberList then
        for k,v in pairs(memberList) do
            if string.sub(k, 1, 1)=="p" then
                local px = v[8][1]
                if px>maxX then
                    maxX = px
                end
                if px<minX then
                    minX = px
                end
            end
        end
    end
    local midX = minX + (maxX-minX)*0.5
    print("uniondrillPos...", minX, maxX, midX)
    return midX
end

function unionDrillVoApi:getMyIslandKey()
    return self.myIslandKey
end

-- member数据格式(自然table)
-- key：玩家key idx：第几位数据
-- 1=uid 2=昵称 3=等级 4=战斗力 5=头像 6=头像框 7=挂件 8=坐标 9=总血量 10=海区 
-- 11=加速次数 12=撤回次数 13=当前血量 14=着火等级 15=基地皮肤
function unionDrillVoApi:getMemberDataByKeyAndIdx(key,idx)
    local members = self:getMemberList()
    if members and members[key] and members[key][idx] then
        return members[key][idx]
    end
end

-- 获取撤并需要消耗的钻石
function unionDrillVoApi:getReturnCostGems()
    local times = self:getMemberDataByKeyAndIdx(self:getMyIslandKey(),12)
    local cfg = unionDrillCfg.main.retreatPrice
    local len = #cfg
    return cfg[times+1] or cfg[len]
end

-- 获取出征加速需要消耗的钻石
function unionDrillVoApi:getSpeedUpCostGems()
    local times = self:getMemberDataByKeyAndIdx(self:getMyIslandKey(),11)
    local cfg = unionDrillCfg.main.acceleratePrice
    local len = #cfg
    return cfg[times+1] or cfg[len]
end

-- 收到后端推送操作
function unionDrillVoApi:recivePushOperate(pushData)
    local data = pushData.data
    -- if data.flag==1 then -- 副本开启推送
    --     eventDispatcher:dispatchEvent("unionDrill.room.refresh",data)
    --     eventDispatcher:dispatchEvent("unionDrill.window.refresh",data)
    if data.flag==2 then -- 其他人行军路线刷新
        if self.battleInitData then
            self.battleInitData.queue = data.queue
            -- -- 同步自己的队列key集合
            if data.t1 then
                if data.uid and G_checkIsSameNumber(data.uid,playerVoApi:getUid())==true then
                    if self.battleInitData.troops then
                        self.battleInitData.troops = data.t1
                        self.myFleetPool = nil
                        self:getAllMyFleets()
                    end
                end
            end
            if data.t2 then
                if data.uid2 and G_checkIsSameNumber(data.uid2,playerVoApi:getUid())==true then
                    if self.battleInitData.troops then
                        self.battleInitData.troops = data.t2
                        self.myFleetPool = nil
                        self:getAllMyFleets()
                    end
                end
            end
        end
        eventDispatcher:dispatchEvent("unionDrill.map.refresh",data)
    
    elseif data.flag==9 then -- 显示战斗结果
        if G_checkIsSameString(data.rid,self:getMyRoomId())==true and G_checkIsSameNumber(data.uid,playerVoApi:getUid())==true then
            if self.battleInitData then
                if data.troops then
                    self.battleInitData.troops[1] = data.troops
                end
                if data.damg then
                    self.battleInitData.troops[2] = data.damg
                end
                self.myFleetPool = nil
                self:getAllMyFleets()
            end
            eventDispatcher:dispatchEvent("unionDrill.map.refresh",data)  
        end
    end

end

function unionDrillVoApi:getIslandFireStatus(key)
    local fireFlag = self:getMemberDataByKeyAndIdx(key,14)
    return fireFlag
end

function unionDrillVoApi:getOutFireNeedGems(level)
    return unionDrillCfg.main.fireCost[level] or unionDrillCfg.main.fireCost[#unionDrillCfg.main.fireCost]
end

-- 获取已经通关的副本最大难度
function unionDrillVoApi:getUnlockFubenDiff()
    return self.fubenDiff
end

-- 更新防守部队
function unionDrillVoApi:initTroopData()
    local troop = self:getTroopByType(3) -- 我自己设置的防守部队
    local troopType = G_troopType_unionDrill1

    -- 先清数据
    tankVoApi:clearTanksTbByType(troopType)
    heroVoApi:clearUnionDrillHeros()
    superEquipVoApi:setBattleEquip(troopType,nil)
    planeVoApi:setBattleEquip(troopType,nil)
    redEquipVoApi:setBattleEquipSkill(troopType,nil)

    -- 已设置的部队
    if troop then
        -- 更新舰队信息
        if troop.troops then
            for kk,vv in pairs(troop.troops) do
                if vv and vv[1] and vv[2] then
                    local id=(tonumber(vv[1]) or tonumber(RemoveFirstChar(vv[1])))
                    local num=tonumber(vv[2])
                    tankVoApi:setTanksByType(troopType,kk,id,num)
                else
                    tankVoApi:deleteTanksTbByType(troopType,kk)
                end
            end
        end
        -- 更新将领信息
        if troop.heros then
            heroVoApi:setUnionDrillHeroList(troop.heros)
        end
        -- 更新超级装备信息
        if troop.equip then
            superEquipVoApi:setBattleEquip(troopType,troop.equip)
        end
        -- 更新飞机
        if troop.plane then
            planeVoApi:setBattleEquip(troopType,troop.plane)
        end
        -- 更新超级装备信息
        if troop.equipSkill then
            redEquipVoApi:setBattleEquipSkill(troopType,troop.equipSkill)
        end
        -- ai
        if troop.aitroops then
            AITroopsFleetVoApi:setAITroopsByType(troopType, troop.aitroops)
        end
        GF_setTroops(troopType, troop)
    end
end

function unionDrillVoApi:getTroopLineColor(troopVo)
    local retColor = G_ColorGreenLine
    if troopVo.attacker==unionDrillVoApi:getMyIslandKey() then
    elseif self:checkIslandIsNpc(troopVo.attacker)==true then
        retColor = G_ColorRedFlower
    else
        retColor = G_ColorEquipBlue
    end
    return retColor
end

function unionDrillVoApi:getFubenNpcNum()
    local diff = unionDrillVoApi:getFubenDifficultLv()
    local cfg = unionDrillCfg.fight[diff]
    return cfg.enemyNum
end

function unionDrillVoApi:getFubenAlive()
    local list = self:getMemberList()
    local num = 0
    if list then
        for k,v in pairs(list) do
            if self:checkIslandIsNpc(k)==true and v[13]>0 then
                num = num + 1
            end
        end
    end
    return num
end

function unionDrillVoApi:checkFubenIsEnd()
    if base.serverTime>=unionDrillVoApi:getFubenEndTime() then
        return true
    else
        return false
    end
end

function unionDrillVoApi:getFubenStartTime()
    local data = self:getBattleInitData()
    if data and data.st then
        return data.st
    end
    return 0
end

function unionDrillVoApi:getFubenEndTime()
    local data = self:getBattleInitData()
    if data and data.et then
        return data.et
    end
    return 0
end

-- 检查岛屿是否已毁
function unionDrillVoApi:checkMemberDead(key)
    local memberVo = self:getMemberData(key)
    if memberVo and memberVo[13]<=0 then
        return true
    else
        return false
    end
end

-- 检查队友是否已经强制退出副本
function unionDrillVoApi:checkPartnerExit(key)
    local memberVo = self:getMemberData(key)
    if memberVo and memberVo[16]==1 then
        return true
    else
        return false
    end
end

-- 获取剩余的复活次数
function unionDrillVoApi:getReviveTimes()
    local data = self:getBattleInitData()
    if data.resurgence then
        return data.resurgence
    end
    return 0
end

function unionDrillVoApi:getTroopStatus(key)
    local troop = self:getTroopQueue(key)
    local status = troop.status
    if troop.scout==1 then -- 侦查队列
        status = 5
    else
        if status==1 then
            if self:checkIslandIsNpc(troop.targetid)==false then
                status = 4
            end
        end
    end
    return status
end

function unionDrillVoApi:getTroopStatusStr(key)
    return getlocal("unionDrill_statusFont"..unionDrillVoApi:getTroopStatus(key))
end

function unionDrillVoApi:getNpcName(key,name)
    if self:checkIslandIsNpc(key)==true then
        local iType,id = self:getIslandTypeAndId(key)
        return getlocal("alienWeapon_npc_name_"..id.."_"..name)
    else
        return name
    end
end

function unionDrillVoApi:getWindowFlag()
    if self.roomInfo~=nil then
        return 1
    elseif self.battleInitData~=nil then
        return 2
    end
    do return 0 end
end

function unionDrillVoApi:checkShowWindow(needRequest)
    if self:getWindowSD()==nil and self:getRoomOrMapFlag()==false then
        local function requestCallBack()
            if self:getWindowFlag()>0 then
                self:showWindowSmallDialog(25)
            end
        end
        if needRequest==true then
            self:requestRoomListData(requestCallBack)
        else
            requestCallBack()
        end
    end
end

function unionDrillVoApi:setWindowSD(td)
    self.returnWindowSD = td
end

function unionDrillVoApi:getWindowSD()
    return self.returnWindowSD
end

function unionDrillVoApi:closeWindowSD()
    if self.returnWindowSD then
        self.returnWindowSD:close()
        self:setWindowSD(nil)
    end
end

function unionDrillVoApi:clearRoomInfo()
    self.roomInfo = nil
end

function unionDrillVoApi:setRoomOrMapFlag(flag)
    self.showRoomInfoOrMapSceneFlag = flag
end

function unionDrillVoApi:getRoomOrMapFlag()
    return self.showRoomInfoOrMapSceneFlag
end

-- 判断是否为联合军演侦查战报
function unionDrillVoApi:checkIsUnionDrillReport(data)
    if data.title and string.sub(data.title,1,5)=="2-10-" then
        return true
    else
        return false
    end
end

-- 临时存储侦查战报
function unionDrillVoApi:addScoutReportData(data)
    self.scoutReportList[tostring(data.eid)] = data
end

-- 获取临时侦查战报
function unionDrillVoApi:getScoutReportData(eid)
    return self.scoutReportList[tostring(eid)]
end

-- 检查行军队列是否达到上限
function unionDrillVoApi:checkTroopNumMax()
    local num = self:getMyTroopQueueData(true)
    if num>=unionDrillCfg.main.queueMaxNum then
        return true
    else
        return false
    end
end

function unionDrillVoApi:addPhoto(params)
    local photoBg = playerVoApi:getPlayerPhotoSpGroup(params.pic,{params.border,params.add},"unionDrill_picBg.png",nil,nil,"unionDrill_picBoxBg.png")
    photoBg:setScale((params.headWidth)/photoBg:getContentSize().height)
    photoBg:setAnchorPoint(ccp(0.5,0.5))
    photoBg:setPosition(params.posX+params.headWidth/2,params.posY-params.headWidth/2)
    params.parent:addChild(photoBg,1)
    return photoBg
end

function unionDrillVoApi:getQuitCdTime()
    return self.quitCdTime
end

-- 强制退出冷却中
function unionDrillVoApi:checkQuitCdTime()
    if self:getQuitCdTime()>0 and base.serverTime<self:getQuitCdTime() then
        return true,self:getQuitCdTime()-base.serverTime
    else
        return false
    end
end

function unionDrillVoApi:setLastLeaveRoomTime()
    self.lastLeaveTime = base.serverTime
end

function unionDrillVoApi:getLastLeaveRoomTime()
    return self.lastLeaveTime or 0
end

function unionDrillVoApi:setFirstIntroduceFlag()
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local key = "unionDrillIntroduce@"..zoneId.."@"..uid.."@"..self:getMyRoomId()
    CCUserDefault:sharedUserDefault():setStringForKey(key,"1")
    CCUserDefault:sharedUserDefault():flush()
end

function unionDrillVoApi:checkFirstIntroduceFlag()
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local key = "unionDrillIntroduce@"..zoneId.."@"..uid.."@"..self:getMyRoomId()
    local valueStr = CCUserDefault:sharedUserDefault():getStringForKey(key)
    if valueStr=="1" then
        return false
    else
        return true
    end
end

function unionDrillVoApi:checkShowNoDefense()
    local troop = self:getTroopByType(3)
    local num = 0
    if troop.troops then
        for k,v in pairs(troop.troops) do
            if v and v[1] and v[2] and v[2]>0 then
                num = num + 1
            end
        end
    end
    if num<=0 then
        return true
    else
        return false
    end
end

-- 我的镜像船数量
function unionDrillVoApi:getMyFleetNum()
    return self.myFleetPoolNum
end

function unionDrillVoApi:checkFuncOpen()
    local today = G_getFormatWeekDay()
    local dayOk = false
    for k,v in pairs(unionDrillCfg.main.openDays) do
        if today==v then
            dayOk = true
        end
    end
    if dayOk==true then
        local zeroTime = G_getWeeTs(base.serverTime)
        local time1 = zeroTime + unionDrillCfg.main.openTime[1]*3600
        local time2 = zeroTime + unionDrillCfg.main.openTime[2]*3600
        if base.serverTime>=time1 and base.serverTime<time2 then
            return true
        end
    end
    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_funcOpenPrompt"),28)
    return false
end

function unionDrillVoApi:getCfgResurgenceNum(diff)
    local cfg = unionDrillCfg.fight[diff]
    return cfg.resurgenceNum
end

-- 出征检测
function unionDrillVoApi:checkCanAttackTroop()
    if self:checkTroopNumMax()==true then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_troopNumMax"),28)
        do return false end
    end
    if self:checkMemberDead(self:getMyIslandKey())==true then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_deadNoOperate"),28)
        do return false end
    end
    do return true end
end

-- 前端发送同步消息
function unionDrillVoApi:sendSyncData(sType,paramTb)
    -- 给军团其他玩家同步数据
    local params={aid=playerVoApi:getPlayerAid(),uid=playerVoApi:getUid()}
    if sType==160 then -- 创建队伍
        params.teamInfo = paramTb.teamInfo
        if paramTb.teamInfo then
            params.teamId = paramTb.teamInfo.roomid
        end
    elseif sType==161 then -- 解散队伍
        params.teamId = paramTb.id
    elseif sType==162 then -- 加入队伍
        params.teamInfo = paramTb.teamInfo
        params.refreshTime = paramTb.time
        if paramTb.teamInfo then
            params.teamId = paramTb.teamInfo.roomid
        end
    elseif sType==163 then -- 离开队伍 踢出队伍
        params.targetKey = paramTb.targetKey
        params.targetUid = paramTb.targetUid
        params.teamId = paramTb.roomid
    elseif sType==164 then -- 开启副本，进入战斗
        params.teamId = paramTb.id
    elseif sType==165 then -- 复活队友
        params.teamId = paramTb.id
        params.ukey = paramTb.ukey
        params.hero = paramTb.hero
        params.life = paramTb.life
    elseif sType==166 then -- 强制退出
        params.teamId = paramTb.id
        params.ukey = paramTb.ukey
    end
    -- 军团内同步数据
    chatVoApi:sendUpdateMessage(sType, params, playerVoApi:getPlayerAid() + 1)
end

-- 前端收取同步消息
function unionDrillVoApi:reciveData(sType,params)
    print("联合军演 收到消息",sType)
    G_dayin(params)
    if G_checkIsSameNumber(params.aid, playerVoApi:getPlayerAid()) == false then
        print("联合军演 不是同军团的消息 out",sType)
        do return end
    end
    if G_checkIsSameNumber(params.uid, playerVoApi:getUid()) == true then
        print("联合军演 自己发的消息 out",sType)
        do return end
    end
    
    if sType == 160 then -- 创建队伍
        if params.teamInfo then
            unionDrillVoApi:addRoomList(params.teamInfo)
            eventDispatcher:dispatchEvent("unionDrill.roomList.refresh",{})
        end
    elseif sType==161 then -- 解散队伍
        if params.teamId then
            self:removeRoomList(params.teamId)
        end
    elseif sType==162 then -- 加入队伍
        if params.teamInfo then
            self:refreshRoomInfo(params)
            if G_checkIsSameString(params.teamInfo.roomid, self:getMyRoomId()) == true then
                eventDispatcher:dispatchEvent("unionDrill.room.refresh",{flag = 5, rid = params.teamInfo.roomid, isAdd = true})
                eventDispatcher:dispatchEvent("unionDrill.window.refresh",{flag = 5, rid = params.teamInfo.roomid, isAdd = true})
            end
            eventDispatcher:dispatchEvent("unionDrill.roomList.refresh",{})
        end
    elseif sType==163 then -- 离开、踢出队伍
        if params.teamId then
            self:removeUserFromRoom(params.teamId, params.targetUid, params.targetKey)
            if G_checkIsSameString(params.teamId, self:getMyRoomId()) == true then
                eventDispatcher:dispatchEvent("unionDrill.room.refresh",{flag = 5, rid = params.teamId, uid = params.targetUid})
                eventDispatcher:dispatchEvent("unionDrill.window.refresh",{flag = 5, rid = params.teamId, uid = params.targetUid})
            end
            eventDispatcher:dispatchEvent("unionDrill.roomList.refresh",{})
        end
    elseif sType==164 then -- 开启副本，进入战斗
        if params.teamId then
            if G_checkIsSameString(params.teamId, self:getMyRoomId()) == true then
                eventDispatcher:dispatchEvent("unionDrill.room.refresh",{flag = 1, rid = params.teamId})
                eventDispatcher:dispatchEvent("unionDrill.window.refresh",{flag = 1, rid = params.teamId})
            end
            self:removeRoomList(params.teamId)
            eventDispatcher:dispatchEvent("unionDrill.roomList.refresh",{})
        end
    elseif sType==165 then -- 复活队友
        if G_checkIsSameString(params.teamId, self:getMyRoomId())==true then
            if params.ukey and self.battleInitData.members[params.ukey] then
                if params.life then
                    self.battleInitData.members[params.ukey][13] = params.life
                    self.battleInitData.members[params.ukey][14] = 0
                    params.flag = 7
                    eventDispatcher:dispatchEvent("unionDrill.map.refresh",params)
                end
            end
        end
    elseif sType==166 then -- 强制退出
        if G_checkIsSameString(params.teamId, self:getMyRoomId())==true then
            if params.ukey and self.battleInitData.members[params.ukey] then
                self.battleInitData.members[params.ukey][16] = 1
                params.flag = 7
                eventDispatcher:dispatchEvent("unionDrill.map.refresh",params)
            end
        end
    end 
end

-- 复活队友发送同步数据
function unionDrillVoApi:reviveSendMessage(key)
    self:sendSyncData(165, {id = self:getMyRoomId(), ukey=key, hero=self:getMyIslandKey(), life=self:getMemberDataByKeyAndIdx(key, 13) })
end

-- 是否已经扫荡过
function unionDrillVoApi:checkRaidFlag()
    if self.raidFlag == 1 then
        return true
    else
        return false
    end
end

-- 显示联合军演积分获得
function unionDrillVoApi:showUnionDrillScoreReward(score, score1)
    local rewardInfo = {uniondrill={score = score}}
    if score1 and score1>0 then
        rewardInfo = {uniondrill={score = score, s1=score1}}
    end
    FormatItem2(rewardInfo, nil, true)
end
