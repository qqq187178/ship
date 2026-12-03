require "luascript/script/config/gameconfig/fireLandCfg"
-- 火焰岛
fireLandVoApi=
{
    islandList = nil, -- 所有岛数据
    gatherList = {}, -- 军团集结列表
    eventList = nil, -- 集结事件列表
    lastInviteTime = 0, -- 最近一次邀请时间
    waitRemoveList = {}, -- 等待移除的队列

    gatherTimes = {}, -- 已经攻打火焰岛的次数
    exchangeTimes = 0, -- 火焰岛 兑换材料 已经兑换的次数
    aDmgRankReward = 0, -- 军团伤害排行榜领奖标识
    aDmgRankRewardNum = 0, -- 军团伤害排行榜领奖次数

    gatherWaitProcessList = nil, -- 已经出发的队列，待处理
    allGatherSlot = nil, -- 全服的集结出征队列
    myGatherId = nil, -- 我的集结出征队列id

    myQueueId = nil, -- 我的队伍id 用于判断是否已经参与集结队伍

    noticeFlag = nil, -- 系统公告提示标记
    lastInviteTime = 0, -- 上一次邀请时间
    lastRepairTime = nil, -- 上一次发送修复数据请求的时间
}

-- 清理数据
function fireLandVoApi:clear()

    self.islandList = nil
    self.gatherList = {}
    self.eventList = nil
    self.lastInviteTime = 0
    self.waitRemoveList = {}

    self.gatherTimes = {}
    self.exchangeTimes = 0
    self.aDmgRankReward = 0
    self.aDmgRankRewardNum = 0

    self.gatherWaitProcessList = nil
    self.allGatherSlot = nil
    self.myGatherId = nil

    self.myQueueId = nil

    self.noticeFlag = nil
    self.lastInviteTime = 0
    self.lastRepairTime = nil
end

function fireLandVoApi:initData(data)
    if data then
        if data.islands then
            self.islandList = data.islands
        end
        if data.list then
            self.gatherList = data.list
        end
        if data.gtimes then
            self.gatherTimes = data.gtimes
        end
        if data.exc then
            self.exchangeTimes = data.exc
        end
        if data.r3 then
            self.aDmgRankReward = data.r3
        end
        if data.arwdnum then
            self.aDmgRankRewardNum = data.arwdnum
        end
        self.myQueueId = data.qid
    end
end

function fireLandVoApi:initData2(data)
    if data then
        if data.list then
            self.allGatherSlot = data.list
        end
        if data.myid then
            self.myGatherId = data.myid
        end
    end
end

-- 请求军团集结列表
function fireLandVoApi:requestGatherList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:fireLandGatherList(requestCallBack)
end

-- 同步舰队信息模块
function fireLandVoApi:requestGatherTroopSync(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:fireLandGatherTroopSync(requestCallBack)
end

-- 火焰岛初始化
function fireLandVoApi:requestFireLandInit(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:fireLandInit(requestCallBack)
end

-- 创建集结or加入集结
-- pos:目标坐标 oid:目标id tidx:集结时间idx slot:加入哪个队伍
function fireLandVoApi:requestGatherCreate(callBack,targetid,tidx,slot,fleet,hero,equip,plane,equipSkill,aiTroop,heroList)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if slot==nil then -- 创建
                local function showListDialog()
                    local teamInfo = self:getMyTeamInfo(playerVoApi:getUid())
                    self:showAllianceGatherTeamDialog(4,teamInfo.id)
                    self:syncData(130,{ teamInfo=teamInfo })
                    self:inviteUserHandler(teamInfo,true)
                end
                self:showAllianceGatherListDialog(3,showListDialog)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:fireLandGatherCreate(requestCallBack,targetid,tidx,slot,fleet,hero,equip,plane,equipSkill,aiTroop,heroList)
end

-- 集结大队伍加速特殊处理
function fireLandVoApi:gatherSlotSpeedUpHandler(callBack,layerNum,slotVo)
    local prop = fireLandVoApi:getSpeedUpPropInfo()
    local function speedUpHandler(gemsFlag)
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if gemsFlag==1 then
                    playerVoApi:setGems(playerVoApi:getGems() - self:getConfig("gemCost"))
                else
                    bagVoApi:useItemNumId(prop.id,1)
                end
                if slotVo.personal==1 then
                    -- 移除旧的行军路线
                    worldScene:removeTankSlotSp(slotVo.slotId)
                else
                    local slotId = fireLandVoApi:getMyGatherId()
                    self:addAllGatherSlot(slotId,sData.data.qinfo)
                    attackTankSoltVoApi:refreshAllAttackTankSlotsHasGather()
                    -- 移除旧的行军路线
                    worldScene:removeTankSlotSp(tonumber(RemoveFirstChar(slotId)))
                    self:syncData(134,{ gatherId=slotId, gatherVo=sData.data.qinfo})
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                if callBack then
                    callBack()
                end
            end
        end
        if slotVo.personal==1 then
            socketHelper:fireLandGatherPersonalSpeedUp(requestCallBack,"c"..slotVo.slotId,gemsFlag) 
        else
            socketHelper:fireLandGatherSpeedUp(requestCallBack,gemsFlag)
        end
    end
    local leftNum = bagVoApi:getItemNumId(prop.id)
    if leftNum>=prop.num then
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),speedUpHandler,getlocal("dialog_title_prompt"),getlocal("fireLand_aGather_speedUp",{prop.num,prop.name}),nil,layerNum+1)
    else
        local function confirm()
            speedUpHandler(1)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("fireLand_aGather_notEnough",{prop.name,self:getConfig("gemCost")}),nil,layerNum+1)
    end
end

-- 军团集结 队伍列表
function fireLandVoApi:showAllianceGatherListDialog(layerNum,callBack)
    if self:checkOpen(true)==false then
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceGather/allianceGatherListDialog"
        local td=allianceGatherListDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("fireLand_aGather"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
        if callBack then
            callBack()
        end
    end
    if self.gatherTimes.n==nil and (fireLandVoApi:checkShowFireLandIcon() == 1 or fireLandVoApi:checkShowFireLandIcon() == 2) then
        local function requestCallBack()
            fireLandVoApi:requestGatherList(showDialog)
        end
        fireLandVoApi:requestFireLandInit(requestCallBack)
    else
        fireLandVoApi:requestGatherList(showDialog)
    end
end

-- 军团集结 队伍详情
-- needRequest:需要刷新数据
function fireLandVoApi:showAllianceGatherTeamDialog(layerNum,teamId,needRequest)
    if self:checkOpen(true)==false then
        do return end
    end
    local function showDialog()
        local teamInfo = fireLandVoApi:getGatherTeamInfo(teamId)
        if teamInfo then
            require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceGather/allianceGatherTeamDialog"
            local td=allianceGatherTeamDialog:new(teamInfo)
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("oceanExpedition_manage_btn_2"),true,layerNum)
            sceneGame:addChild(dialog,layerNum)
        else
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage30828"), 28)
        end
    end
    if needRequest==true then
        fireLandVoApi:requestGatherList(showDialog)
    else
        showDialog()
    end
end

-- 军团集结事件
function fireLandVoApi:showAllianceGatherEventDialog(layerNum)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self.eventList = sData.data.events
            require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceGather/allianceGatherEventDialog"
            local td=allianceGatherEventDialog:new()
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("fireLand_aGather_event"),nil,layerNum)
            sceneGame:addChild(dialog,layerNum)
        end
    end
    socketHelper:fireLandGatherEvent(requestCallBack)
end

-- 军团集结创建队伍时选择集结时间
function fireLandVoApi:showGatherCreateSmallDialog(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceGather/allianceGatherCreateSD"
    local td=allianceGatherCreateSD:new()
    td:init(layerNum,parent)
end

-- 火焰岛主界面
function fireLandVoApi:showFireLandMainDialog(layerNum)
    if self:checkOpen(true)==false then
        do return end
    end
    if fireLandVoApi:checkShowFireLandIcon()<=0 then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("fireLand_status_prompt"), 28)
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/fireLand/fireLandMainDialog"
        local td=fireLandMainDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("fireLand_title"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestFireLandInit(showDialog)
end

-- 火焰岛 全体战报
function fireLandVoApi:showFireLandReportDialog(layerNum)
    local function showDialog(data)
        require "luascript/script/game/scene/gamedialog/fireLand/fireLandReportDialog"
        local td=fireLandReportDialog:new(data)
        local tabStr = {getlocal("fireLand_reportTab1"),getlocal("fireLand_reportTab2")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("fireLand_reportBtn"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            showDialog(sData.data.reports)
        end
    end
    socketHelper:fireLandReportList(requestCallBack)
end

-- 火焰岛 兑换材料
function fireLandVoApi:showFireLandExchangeSD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/fireLand/fireLandExchangeSD"
    local td=fireLandExchangeSD:new()
    td:init(layerNum,parent)
end

-- 火焰岛 兑换材料 选择军舰
function fireLandVoApi:showSelectFleetSmallDialog(layerNum,callback,selectedTid)
    require "luascript/script/game/scene/gamedialog/fireLand/fireLandSelectFleetDialog"
    local td=fireLandSelectFleetDialog:new()
    td:init(layerNum,callback,selectedTid)
end

-- 火焰岛 岛屿信息小界面
function fireLandVoApi:showFireLandSmallDialog(layerNum,parent,landVo)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/fireLand/fireLandInfoSD"
        local td=fireLandInfoSD:new()
        td:init(layerNum,parent,landVo)
    end
    self:requestFireLandInit(showDialog)
end

-- 火焰岛 军团伤害排名奖励领取小面板
function fireLandVoApi:showFireLandRankRewardDialog(layerNum,parent,params)
    if allianceVoApi:checkIsHasAlliance(layerNum)==false then
        do return end
    end
    require "luascript/script/game/scene/gamedialog/fireLand/fireLandRankRewardSD"
    local td=fireLandRankRewardSD:new()
    td:init(layerNum,parent,params)
end

-- 火焰岛 活动介绍及奖励展示
function fireLandVoApi:showInfoAndRewardDialog(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/fireLand/fireLandInfoAndRewardSD"
    local td=fireLandInfoAndRewardSD:new()
    td:init(layerNum,parent)
end

-- 是否开启
function fireLandVoApi:checkOpen(showTips)
    if base.fireLandSwitch~=1 then
        if showTips==true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("not_open"), 28)
        end
        return false
    end
    if playerVoApi:getPlayerLevel()<self:getConfig()["openLv"] then
        if showTips==true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("tactical_lvNotEnought",{fireLandVoApi:getConfig()["openLv"]}), 28)
        end
        return false
    end
    return true
end

-- 只读，禁止修改
function fireLandVoApi:getConfig(param)
    if param then
        return fireLandCfg[param]
    else
        return fireLandCfg
    end
end

function fireLandVoApi:getGatherList()
    return self.gatherList
end

function fireLandVoApi:getEventList()
    return self.eventList
end

-- 获取目标的icon
-- landType: 102=火焰岛
function fireLandVoApi:getLandSp(landType,handler)
    local sp
    if handler then
        sp = LuaCCSprite:createWithSpriteFrameName("fireLandBuild.png",handler)
    else
        sp = CCSprite:createWithSpriteFrameName("fireLandBuild.png")
    end
    self:addActionToLandSp(sp)
    return sp
end

function fireLandVoApi:addActionToLandSp(sp)
    local headPic = { "fireLandBuild_fire" , "fireLandBuild_radar" , "fireLandBuild_light"} 
    for k=1,3 do
        local fireSp = CCSprite:createWithSpriteFrameName(headPic[k].."1.png")
        fireSp:setAnchorPoint(ccp(0.5, 0.5))
        fireSp:setPosition(sp:getContentSize().width/2,sp:getContentSize().height/2+(k==3 and -9 or 0))
        sp:addChild(fireSp)

        if k==3 then
            G_setBlendFunc(fireSp,GL_SRC_ALPHA,GL_ONE)
        end

        local pzArr = CCArray:create()
        local pzNum = k==3 and 15 or 8
        for i = 1, pzNum do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(headPic[k]..i..".png")
            if frame then
                pzArr:addObject(frame)
            end
        end
        local animation = CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(k == 3 and 0.08 or 0.3)
        local animate = CCAnimate:create(animation)
        if k==3 then
            local repeatEver = CCRepeatForever:create(animate)
            fireSp:runAction(repeatEver)
        else
            local animateReverse = animate:reverse()
            local seq = G_getActionSequence({animate,animateReverse})
            local repeatEver = CCRepeatForever:create(seq)
            fireSp:runAction(repeatEver)
        end
    end
end

-- 获取目标的名字
function fireLandVoApi:getLandName(landType)
    return getlocal("fireLand_title")
end

-- 获取集结队伍的状态和剩余时间
function fireLandVoApi:getTeamStatusAndLeftTime(landVo)
    local status,str,leftTime = 1,"",0
    if landVo.et>base.serverTime then
        status = 1
        leftTime = landVo.et - base.serverTime
    else
        status = 2
    end
    str = getlocal("fireLand_aGather_status"..status)
    return status,str,leftTime
end

-- 是否为军团集结
function fireLandVoApi:checkIsAllianceGather(landType,params)
    if landType==G_landType_fireLand then
        if params and params.aGatherTeamId==false then
            return false
        end
        return true
    else
        return false
    end
end

-- 获取集结队列
function fireLandVoApi:getGatherTeamInfo(id)
    for k,v in pairs(self.gatherList) do
        if v.id==id then
            return v
        end
    end
end

-- 同步或添加集结队伍数据
function fireLandVoApi:setGatherTeamInfo(data)
    for k,v in pairs(self.gatherList) do
        if v.id==data.id then
            self.gatherList[k] = data
            do return end
        end
    end
    table.insert(self.gatherList,data)
end

function fireLandVoApi:removeGatherTeam(id)
    if id then
        local idx = nil
        for k,v in pairs(self.gatherList) do
            if v.id==id then
                idx = k
                do break end
            end
        end
        if idx then
            table.remove(self.gatherList,idx)
        end
    end
end

-- 通过uid找队伍信息
function fireLandVoApi:getMyTeamInfo(uid)
    for k,v in pairs(self.gatherList) do
        for kk,vv in pairs(v.u) do
            if vv[1]==uid then
                return v,vv,kk
            end
        end
    end
end

function fireLandVoApi:getMyTeamId()
    local myTeamInfo = fireLandVoApi:getMyTeamInfo(playerVoApi:getUid())
    if myTeamInfo then
        return myTeamInfo.id
    end
end

-- 移除某个队伍
function fireLandVoApi:removeTeamInfoFromList(id)
    if G_checkIsSameString(id,self:getQueueId()) == true then
        self:clearQueueId()
    end
    if id then
        table.insert(self.waitRemoveList,id)
        if #self.waitRemoveList>1 then
            do return end
        end
    end
    local removeIdx = nil
    for k,v in pairs(self.gatherList) do
        if v.id==self.waitRemoveList[1] then
            removeIdx = k
            do break end
        end
    end
    table.remove(self.gatherList,removeIdx)
    table.remove(self.waitRemoveList,1)
    if #self.waitRemoveList>0 then
        self:removeTeamInfoFromList()
    else
        eventDispatcher:dispatchEvent("aGather.teamInfo.refresh",{sType=131})
        eventDispatcher:dispatchEvent("aGather.teamList.refresh",{})
    end
end

function fireLandVoApi:getLandInfo(landType)
    if self.islandList then
        return self.islandList[tostring(landType)]
    end
end

function fireLandVoApi:getLifeInfoValue(landType)
    local info = self:getLandInfo(landType)
    -- 1管血是多少
    local oneBarBlood = info.life / self:getConfig("bloodNums")
    -- 剩多少管血
    local leftBloodNum = math.ceil(info.curlife / oneBarBlood)
    -- 这一管剩多少血
    local leftBlood = info.curlife % oneBarBlood
    if leftBlood==0 and info.curlife>0 then
        leftBlood = oneBarBlood
    end
    return leftBlood,oneBarBlood,leftBloodNum
end

-- 军团内邀请玩家
function fireLandVoApi:inviteUserHandler(teamInfo,isNew)
    local roomId = teamInfo.id
    local function sendHandler(channelType)
        local sender=playerVoApi:getUid()
        local senderName=playerVoApi:getPlayerName()
        base.lastSendTime=base.serverTime
        local message = getlocal("fireLand_aGather_invite",{teamInfo.u[1][2]})
        local params = playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
        params.aGatherRoomId = roomId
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
    if isNew==nil and self.lastInviteTime>0 and (base.serverTime-self.lastInviteTime)<60 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_invitePrompt",{60-(base.serverTime-self.lastInviteTime)}),28)
    elseif allianceVoApi:isHasAlliance()==true then
        sendHandler(3)
    else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4005"),28)
    end
end

-- 获取队伍内成员信息
function fireLandVoApi:getMemberInfoFromTeamInfo(uid)
    local teamInfo,memberInfo,memberIdx = self:getMyTeamInfo(uid)
    return memberInfo,memberIdx
end

-- 添加队伍成员
function fireLandVoApi:addMemberInfoToTeamInfo(callBack,teamId,memberIdx,memberInfo)
    local teamInfo = self:getGatherTeamInfo(teamId)
    if teamInfo.u[memberIdx]==nil then
        teamInfo.u[memberIdx] = memberInfo 
        self:setGatherTeamInfo(teamInfo)
        callBack()
    else -- 此位置有人了，说明数据异常，重新请求数据
        self:requestGatherList(callBack)
    end
end

-- 移除队伍成员
function fireLandVoApi:removeMemberInfoToTeamInfo(callBack,teamId,memberIdx,memberUid)
    local teamInfo = self:getGatherTeamInfo(teamId)
    if teamInfo.u[memberIdx] and teamInfo.u[memberIdx][1]==memberUid then -- 确实存在此人
        teamInfo.u[memberIdx] = nil
        self:setGatherTeamInfo(teamInfo)
        callBack()
    end
end

-- 前端发送同步消息
function fireLandVoApi:syncData(sType,paramTb)
    -- 给军团其他玩家同步数据
    local params={aid=playerVoApi:getPlayerAid(),uid=playerVoApi:getUid()}
    if sType==130 then -- 创建队伍
        params.teamInfo = paramTb.teamInfo
    elseif sType==131 then -- 解散队伍
        params.teamId = paramTb.teamInfo.id
    elseif sType==132 then -- 加入队伍
        local memberInfo,memberIdx = fireLandVoApi:getMemberInfoFromTeamInfo(playerVoApi:getUid())
        if memberInfo==nil then
            do return end
        end
        params.teamId = paramTb.teamInfo.id
        params.memberInfo = memberInfo
        params.memberIdx = memberIdx
    elseif sType==133 then -- 离开队伍 踢出队伍
        local targetIdx = nil
        for k,v in pairs(paramTb.teamInfo.u) do
            if v[1]==paramTb.targetUid then
                targetIdx = k
                do break end
            end
        end
        params.teamId = paramTb.teamInfo.id
        params.targetUid = paramTb.targetUid
        params.targetIdx = targetIdx
    elseif sType==134 then -- 军团集结队列 同步一条队列数据
        params.gatherId = paramTb.gatherId
        params.gatherVo = paramTb.gatherVo
    elseif sType==135 then -- 海域科技 升级数据同步
        params.techKey = paramTb.techKey
        params.techQueue = paramTb.techQueue
        params.startFlag = paramTb.startFlag -- 是否为开启升级
        params.speedTimes = paramTb.speedTimes
        params.userName = playerVoApi:getPlayerName()
    end
    local channelType = 1
    if sType~=134 then -- 只有134是全服同步,其余为军团内同步数据
        channelType = playerVoApi:getPlayerAid()+1
    end
    chatVoApi:sendUpdateMessage(sType,params,channelType)
end

-- 前端收取同步消息
function fireLandVoApi:reciveData(sType,params)
    print("军团集结 收到消息",sType)
    G_dayin(params)
    if sType~=134 and G_checkIsSameNumber(params.aid,playerVoApi:getPlayerAid())==false then
        do return end
    end
    if G_checkIsSameNumber(params.uid,playerVoApi:getUid())==true then
        do return end
    end
    if sType==130 then -- 创建队伍
        if params.teamInfo then
            fireLandVoApi:setGatherTeamInfo(params.teamInfo)
            eventDispatcher:dispatchEvent("aGather.teamList.refresh",{})
        end
    elseif sType==131 then -- 解散队伍
        if params.teamId then
            self:removeTeamInfoFromList(params.teamId)
        end
    elseif sType==132 then -- 加入队伍
        if params.teamId then
            local function callBack()
                if fireLandVoApi:getMyTeamId()==params.teamId then
                    eventDispatcher:dispatchEvent("aGather.teamInfo.refresh",{sType=sType,teamId=params.teamId})
                end
                eventDispatcher:dispatchEvent("aGather.teamList.refresh")
            end
            fireLandVoApi:addMemberInfoToTeamInfo(callBack,params.teamId,params.memberIdx,params.memberInfo)
        end
    elseif sType==133 then -- 离开或踢出队伍
        if params.teamId then
            local function callBack()
                eventDispatcher:dispatchEvent("aGather.teamInfo.refresh",{sType=sType,teamId=params.teamId,targetUid=params.targetUid})
                eventDispatcher:dispatchEvent("aGather.teamList.refresh")
                if params.targetUid==playerVoApi:getUid() then
                    self:requestGatherTroopSync()
                end
            end
            fireLandVoApi:removeMemberInfoToTeamInfo(callBack,params.teamId,params.targetIdx,params.targetUid)
        end
    elseif sType==134 then -- 军团集结队列数据同步
        if params.gatherId and params.gatherVo then
            -- 更新集结队列数据
            self:addAllGatherSlot(params.gatherId, params.gatherVo)
            -- 刷新包含全服集结队列的所有队列
            attackTankSoltVoApi:refreshAllAttackTankSlotsHasGather()
            -- 移除旧的行军路线
            worldScene:removeTankSlotSp(tonumber(RemoveFirstChar(params.gatherId)))
        end
    elseif sType==135 then -- 海域科技 升级数据同步
        if params.techKey then
            domainTechVoApi:syncAllianceTechQueue(params.techKey,params.techQueue)
            eventDispatcher:dispatchEvent("domainTech.aTechList.refresh",{sType=sType,params=params})
        end
    end 
end

-- 查看出征队列是否为军团集结
function fireLandVoApi:checkAllianceGatherSlotFlag(slotVo)
    if slotVo and slotVo.allianceGather then
        if slotVo.allianceGather==1 then
            if slotVo.personal==1 then -- 个人单独攻打火焰岛
                return 1
            elseif slotVo.isGather==6 then
                return 2 -- 队员到达队长基地 待命
            end
        elseif slotVo.allianceGather==2 then
            return 1 -- 大队伍向目标(火焰岛) 前进
        end
    end
    return 0
end

-- 集结队列 添加到待处理列表
function fireLandVoApi:addWaitProcessSlot(vo)
    self.gatherWaitProcessList = vo
end

-- 获取出征的集结待处理列表
function fireLandVoApi:getWaitProcessSlot()
    return self.gatherWaitProcessList
end

function fireLandVoApi:checkRequestGatherQueues(callBack)
    if fireLandVoApi:getWaitProcessSlot()==nil then
        do return end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:fireLandGatherGetQueues(requestCallBack)
end

function fireLandVoApi:getOpenDate()
    local weekCfg = self:getConfig("openWeek")
    local len = #weekCfg
    local startDate = G_getWeekDayZeroTime(weekCfg[1])
    local endDate = G_getWeekDayZeroTime(weekCfg[len-1])
    return startDate, endDate
end

function fireLandVoApi:getBattleOpenTime()
    local time = self:getConfig("openTime")
    local zeroTime = G_getWeeTs(base.serverTime)
    return zeroTime+time[1]*3600,zeroTime+time[2]*3600,zeroTime
end

-- 火焰岛开始状态
-- 0=未开启 1=即将开始 2=战斗期 3=领奖期
function fireLandVoApi:checkShowFireLandIcon()
    if self:checkOpen()==false then
        return 0
    end
    -- 今天星期几
    local weekIdx = G_getFormatWeekDay()
    local weekCfg = self:getConfig("openWeek")
    local openDayNum = #weekCfg 
    local st,et = self:getBattleOpenTime()
    for k,v in pairs(weekCfg) do
        if v==(weekIdx%7) then -- 配置里面0为周日
            if k==openDayNum then -- 最后一天为领奖期
                return 3,(G_getWeeTs(base.serverTime+24*3600)-base.serverTime)
            elseif k==(openDayNum-1) then
                if base.serverTime>=(et) then
                    return 3,(G_getWeeTs(base.serverTime+48*3600)-base.serverTime)
                elseif base.serverTime>=st and base.serverTime<et then
                    return 2,(et-base.serverTime)
                else
                    return 1
                end
            else
                if base.serverTime>=st and base.serverTime<et then
                    return 2,(et-base.serverTime)
                elseif base.serverTime>=(G_getWeeTs(base.serverTime)+4*3600) then
                    return 1
                else 
                    return 0
                end
            end            
        end
    end
    return 0
end

-- 兑换材料 获取此军舰需要消耗多少一次
function fireLandVoApi:getExchangeCostAndIndex(fleetId)
    if fleetId==nil then
        return 0,0
    end
    local fleetCfg = G_getFleetCfgById(fleetId)
    local cfg = self:getConfig("exchangeList")
    for k,v in pairs(cfg) do
        if v.shipLv==fleetCfg.level then
            return v.needNums,v.index
        end
    end
    return 0,0
end

function fireLandVoApi:getExchangeTimes()
    return self.exchangeTimes
end

function fireLandVoApi:setExchangeTimes(value)
    self.exchangeTimes = value
end

-- 获取剩余的兑换次数
function fireLandVoApi:getExchangeLeftTimes()
    return self:getConfig("exchangeLimit")-self:getExchangeTimes()
end

-- 获取火焰岛参与攻打次数（剩余）
function fireLandVoApi:getLeftJoinTimes()
    return self.gatherTimes.n or 0
end

function fireLandVoApi:getAllianceDmgRankReward(rank)
    local cfg = fireLandVoApi:getConfig("rankRewardList")
    for k,v in pairs(cfg) do
        if rank>=v.rank[1] and rank<=v.rank[2] then
            return v.reward
        end
    end
end

function fireLandVoApi:checkADmgRankRewarded()
    if self.aDmgRankReward>0 then
        return true
    else
        return false
    end
end

function fireLandVoApi:setADmgRankRewarded()
    self.aDmgRankReward = 1
end

-- 获取我的出征集结队列id
function fireLandVoApi:getMyGatherId()
    return self.myGatherId
end

function fireLandVoApi:setADmgRankRewardNum(num)
    self.aDmgRankRewardNum = num
end

function fireLandVoApi:getADmgRankRewardNum()
    return self.aDmgRankRewardNum
end

-- 获取集结出征队列
function fireLandVoApi:getAllGatherSlot(id)
    if id then
        return self.allGatherSlot[id]
    else
        return self.allGatherSlot
    end
end

-- 更新集结队列(原始数据)中的数据
function fireLandVoApi:addAllGatherSlot(id,vo)
    if self.allGatherSlot==nil then
        do return end
    end
    -- 先判断是否延时推送，如果当前数据中此id队列的出发时间早于vo，则vo数据已过期，不需要再同步
    local slotVo = attackTankSoltVoApi:newAttackSlotVo(tonumber(RemoveFirstChar(id)),vo)
    if self.allGatherSlot[id] then
        local tmp = self.allGatherSlot[id]
        if tmp.st<slotVo.st then
            do return end
        end
    end
    -- 再更新行军队列里面vo
    self.allGatherSlot[id] = vo
    attackTankSoltVoApi:updateSlotByIdAndVo(id,vo)
end

-- 将全服所有的集结出征队列添加到tb(不包括自己的队列)
function fireLandVoApi:addAllGatherSlotToAttackSlot(tb)
    local tmp = self:getAllGatherSlot()
    if tmp then
        for k,v in pairs(tmp) do
            if k~=self:getMyGatherId() then
                local vo = attackTankSoltVoApi:newAttackSlotVo(k,v)
                table.insert(tb,vo)
            end
        end
    end
    return tb
end

-- 战报标题颜色分类 1=我的队伍 2=军团其它队伍 3=其它军团队伍
function fireLandVoApi:getReportHeaderType(data)
    if data[6]==playerVoApi:getPlayerAid() then -- 本军团
        if type(data[1])=="table" then -- 队伍
            for k,v in pairs(data[1]) do
                if v[5]==playerVoApi:getUid() then
                    return 1
                end
            end
            return 2
        else -- 个人
            if data[7]==playerVoApi:getUid() then
                return 1
            else
                return 2
            end
        end
    else
        return 3
    end
end

-- 获取加速道具的信息
function fireLandVoApi:getSpeedUpPropInfo()
    local prop = FormatItem(self:getConfig("prop1"))[1]
    return prop
end

-- 检查是否可以攻打火焰岛
function fireLandVoApi:checkHasAllianceGatherSlot(showTips)
    if fireLandVoApi:checkShowFireLandIcon()~=2 then
        if showTips==true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("fireLand_statusPrompt1"), 28)
        end
        return false
    end
    if fireLandVoApi:checkQueueId()==true then
        if showTips==true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("fireLand_gatherCreatePrompt1"), 28)
        end
        return false
    end
    local tb = attackTankSoltVoApi:getAllAttackTankSlots()
    for k,v in pairs(tb) do
        if v.type==G_landType_fireLand and v.bs==nil then -- 返航状态  不算集结队列
            if showTips==true then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("fireLand_gatherCreatePrompt2"), 28)
            end
            return false
        end
    end
    if fireLandVoApi:getLeftJoinTimes()<=0 then
        if showTips==true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage30826"), 28)
        end
        return false
    end
    local fireLandInfo = fireLandVoApi:getLandInfo(G_landType_fireLand)
    if fireLandInfo then
        if fireLandVoApi:getLifeInfoValue(G_landType_fireLand)<=0 then
            if showTips==true then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage30820"), 28)
            end
            return false
        end
    end
    return true
end

function fireLandVoApi:clearQueueId()
    self.myQueueId = nil
end

function fireLandVoApi:getQueueId()
    return self.myQueueId or ""
end

function fireLandVoApi:checkQueueId()
    if string.len(self:getQueueId())>0 then
        return true
    else
        return false
    end
end

function fireLandVoApi:getMemberSlotStatus(time,noNextLine)
    local status = 2
    local leftTime = 0
    if time>base.serverTime then
        leftTime = time - base.serverTime
    else
        status = 1
    end
    local str = getlocal("fireLand_aGather_status"..status)
    if leftTime>0 then
        str = str..(noNextLine==true and " " or "\n")..GetTimeStrForFleetSlot(leftTime)
    end
    return str,status,leftTime
end

function fireLandVoApi:tick()
    self:sendPromptChatMessage()
    self:checkNeedRefreshGatherList()
    self:checkHasErrorAttackSlot()
end

function fireLandVoApi:setChatNoticeFlag(timeIdx)
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local key = "fireLandNoticeFlag@"..zoneId.."@"..uid.."@"..G_getWeeTs(base.serverTime).."@"..timeIdx
    CCUserDefault:sharedUserDefault():setStringForKey(key,"1")
    CCUserDefault:sharedUserDefault():flush()
end

function fireLandVoApi:getChatNoticeFlag(timeIdx)
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local key = "fireLandNoticeFlag@"..zoneId.."@"..uid.."@"..G_getWeeTs(base.serverTime).."@"..timeIdx
    local valueStr = CCUserDefault:sharedUserDefault():getStringForKey(key)
    if valueStr=="1" then
        return false
    else
        return true
    end
end

-- 聊天界面添加火焰岛公告
function fireLandVoApi:sendPromptChatMessage()
    -- 即将开始的时候提示
    local status = self:checkShowFireLandIcon()
    if status==1 or status==2 then
        if self.noticeFlag==nil then
            self.noticeFlag = {}
            local timeCfg = self:getConfig("noticeTime")
            for k,v in pairs(timeCfg) do
                self.noticeFlag[k] = self:getChatNoticeFlag(k)==true and 0 or 1
            end
        end
        local st = self:getBattleOpenTime()
        local timeCfg = self:getConfig("noticeTime")
        local lastIdx = #timeCfg
        local noticeIdx = nil
        for k=lastIdx,1,-1 do
            if self.noticeFlag[k]==0 then
                local timePoint = st-timeCfg[k]
                if base.serverTime>=timePoint and (base.serverTime-timePoint)<=60 then 
                    self.noticeFlag[k] = 1
                    self:setChatNoticeFlag(k)
                    if noticeIdx==nil then
                        noticeIdx = k
                    end
                end
            end
        end
        -- 需要提示
        if noticeIdx then
            local params = {subType=4, contentType=3, ts=base.serverTime, isSystem=1}
            if noticeIdx==lastIdx then
                local function sendHandler()
                    local targetInfo = self:getLandInfo(G_landType_fireLand)
                    params.message = {key="chatSystemMessage29", param={targetInfo.x, targetInfo.y}}
                    chatVoApi:addChat(1,0,"",0,"",params,base.serverTime)
                end
                if self:getLandInfo(G_landType_fireLand)==nil then
                    local function requestCallBack()
                        sendHandler()
                    end
                    self:requestFireLandInit(requestCallBack)
                else
                    sendHandler()
                end
            else
                params.message = {key="chatSystemMessage28", param={self:getConfig("openTime")[1]}}
                chatVoApi:addChat(1,0,"",0,"",params,base.serverTime)
            end
        end
    end
end

-- 检查集结队列出发之前是否可以到达
function fireLandVoApi:checkGatherAttackTimeEnough(data,targetid)
    if data and data.gatherEndTime then 
        local selfCoord = {playerVoApi:getMapX(), playerVoApi:getMapY()}
        local moveTime = MarchTimeConsume(selfCoord,targetid,false,2)
        if (base.serverTime + moveTime) > data.gatherEndTime then
            return false
        end
    end
    do return true end
end

-- 获取队员到队长基地的航行时间
function fireLandVoApi:getMemberGotoCaptainTime(time,gahterType)
    local rate = gahterType==1 and self:getConfig("speedRate") or self:getConfig("massSpeedRate")
    local time = time/rate
    if gahterType==2 then
        local buffData90 = G_addBuff("b90") or 0
        time = time / (1 + buffData90)
        time = math.ceil(time)
    else
        time = math.ceil(time)
        time = time + self:getConfig("baseTime")
    end
    return time
end

-- 获取火焰岛等级 100为固定显示
function fireLandVoApi:getFireLandLevel(vo)
    return (vo.level or 0) + 100
end

-- 是否是自己的集结队伍
function fireLandVoApi:checkIsMyGatherSlot(vo)
    local bRet = true
    if vo and vo.aGatherUid then
        bRet = false
        for k,v in pairs(vo.aGatherUid) do
            if G_checkIsSameNumber(v,playerVoApi:getUid())==true then
                bRet = true
                do break end
            end
        end
    end
    return bRet
end

-- 获取集结队伍的伤害加成
function fireLandVoApi:getGahterTeamDmgPercent(teamInfo)
    local personNum = #teamInfo.u
    return self:getConfig("dmgPercent")[personNum] or self:getConfig("dmgPercent")[1]
end

-- 显示集结队伍中队长的舰队
function fireLandVoApi:showGatherPartnerTroop(layerNum,parent,targetUid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            greatRouteVoApi:showTroopInfoSD(layerNum,parent,sData.data.info)
        end
    end
    socketHelper:fireLandGatherTroopInfo(requestCallBack,targetUid)
end

-- 检查是否需要刷新集结队列
function fireLandVoApi:checkNeedRefreshGatherList()
    if self.needRefreshList == 1 then
        self.needRefreshList = 2
        local function refreshCallBack()
            self.needRefreshList = nil
            eventDispatcher:dispatchEvent("aGather.teamList.refresh")
            eventDispatcher:dispatchEvent("aGather.teamInfo.refresh",{refreshFlag=1})
        end
        self:requestGatherList(refreshCallBack)
    end
end

-- 标记状态，需要刷新集结队列
function fireLandVoApi:addNeedRefreshGatherList(flag)
    if self.needRefreshList then
        do return end
    end
    self.needRefreshList = 1
end

-- 战斗期，检查是否有异常的集结队列
function fireLandVoApi:checkHasErrorAttackSlot()
    if self:checkShowFireLandIcon() == 2 then
        local needCheck = nil
        local slotTb = attackTankSoltVoApi:getAllAttackTankSlots()
        if slotTb then
            for k,v in pairs(slotTb) do
                if v.allianceGather == 2 and v.isGather == 0 and v.dist and v.dist > 0 then -- 集结大队伍
                    if (v.dist - base.serverTime) < (-3) then -- 剩余时间小于-3，异常
                        needCheck = v.slotId
                        do break end
                    end
                end
            end
        end
        if needCheck ~= nil and self.lastRepairTime == nil then
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    self.lastRepairTime = nil
                end
            end
            self.lastRepairTime = base.serverTime
            socketHelper:fireLandGatherErrorCheck(requestCallBack, needCheck)
        end
    end
end




