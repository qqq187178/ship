require "luascript/script/game/gamemodel/oceanExpedition/oceanExpeditionFleet"

-- 远洋出征 战斗中的战场界面
oceanExpeditionBattleDialog=commonDialog:new()

function oceanExpeditionBattleDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.initData = nil

    nc.turnTime = 60 -- 每一轮60秒
    nc.turnSpace = 4
    nc.turnAttack = 14 -- 每一轮攻击10次
    nc.turn = 0 -- 从第一轮开始
    nc.initBlood = 1000 -- 每个舰队血条上限精度

    nc.ourSid = tostring(base.curZoneID) -- 我方serverId
    nc.enemySid = 0  -- 敌方serverId

    nc.ourFleetTb = {} -- 我方所有舰队对象
    nc.enemyFleetTb = {} -- 对方所有舰队对象

    nc.turnIdx = -1 -- 当前播放到第几轮了
    nc.turnIdxMax = 0 -- 最大轮次

    nc.oneFireBlood = nil
    nc.showResultFlag = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/oceanExpedition/oceanExpeditionBattleImage.plist")
    return nc
end

--设置或修改每个Tab页签
function oceanExpeditionBattleDialog:resetTab()
        
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-12)
    end

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-200))

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local mapSp = CCSprite:create("public/oceanExpedition/oceanExpeditionSeaBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    mapSp:setScaleX((G_VisibleSizeWidth-45)/mapSp:getContentSize().width)
    mapSp:setScaleY((G_VisibleSizeHeight-209)/mapSp:getContentSize().height)
    mapSp:setAnchorPoint(ccp(0.5,1))
    mapSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95)
    self.bgLayer:addChild(mapSp,1)

    self:initContent()

    self.matchRound = oceanExpeditionVoApi:getMatchRound()

    if oceanExpeditionVoApi:checkIsFighting()==false or (oceanExpeditionVoApi:checkIsFighting()==true and self:computePlayIndex()>=self.turnIdxMax) then
        self:tick()
    end

    base:addNeedRefresh(self)
end

function oceanExpeditionBattleDialog:initContent()
        
    if self.topLayer~=nil then
        self.topLayer:removeFromParentAndCleanup(true)
        self.topLayer = nil
    end

    self.topLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    self.topLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.topLayer:setAnchorPoint(ccp(0.5,0.5))
    self.topLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.topLayer:setOpacity(0)
    self.bgLayer:addChild(self.topLayer,2)

    local vsBg = CCSprite:createWithSpriteFrameName("oe_vs_bg.png")
    vsBg:setAnchorPoint(ccp(0.5,1))
    vsBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-93)
    self.topLayer:addChild(vsBg)

    local posY = 235
    local diffY = 500
    if G_VisibleSizeHeight==960 then
        posY = 180
        diffY = 360
    end
    
    self.initData = oceanExpeditionVoApi:getBattingData()

    self.formationTb = self.initData.formation or {}
    self.serverTeamTb = self.initData.server or {}
    self.group = self.initData.group -- 当前战斗是第几组
    self.battleData = self.initData.battleIdx or {}

    self.turnIdxMax = SizeOfTable(self.battleData)

    for k,v in pairs(self.formationTb) do
        local formationId = 1
        local teamIdxTb = {}
        for kk,vv in pairs(v) do
            if kk==1 then
                formationId = vv
            else
                table.insert(teamIdxTb,vv)
            end
        end
        if k==self.ourSid then
            self:initFormation(1,formationId,teamIdxTb,posY)
        else
            self.enemySid = k
            self:initFormation(2,formationId,teamIdxTb,diffY+150)
        end
    end

    local serverNameLb1 = GetTTFLabelWrap(GetServerNameByID(self.ourSid),G_t5,CCSizeMake(vsBg:getContentSize().width/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    serverNameLb1:setAnchorPoint(ccp(0.5,0.5))
    serverNameLb1:setPosition(vsBg:getContentSize().width/4,vsBg:getContentSize().height/2)
    vsBg:addChild(serverNameLb1)

    local serverNameLb2 = GetTTFLabelWrap(GetServerNameByID(self.enemySid),G_t5,CCSizeMake(vsBg:getContentSize().width/2,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    serverNameLb2:setAnchorPoint(ccp(0.5,0.5))
    serverNameLb2:setPosition(vsBg:getContentSize().width*3/4,vsBg:getContentSize().height/2)
    vsBg:addChild(serverNameLb2)

    local vsSp = CCSprite:createWithSpriteFrameName("oe_vs_flag.png")
    vsSp:setAnchorPoint(ccp(0.5,0.5))
    vsSp:setPosition(vsBg:getContentSize().width/2,vsBg:getContentSize().height/2)
    vsBg:addChild(vsSp)

    local function moraleHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        oceanExpeditionVoApi:showMoraleDialog(self.layerNum+1)
    end
    local moraleItem = GetButtonItem("oe_morale_btn.png","oe_morale_btn_down.png","oe_morale_btn_down.png",moraleHandler)
    moraleItem:setAnchorPoint(ccp(0,1))
    moraleItem:setPosition(50,vsBg:getPositionY()-vsBg:getContentSize().height-15)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        oceanExpeditionVoApi:openHelpDialog(self.layerNum+1,2)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,1))
    infoItem:setPosition(G_VisibleSizeWidth-50,moraleItem:getPositionY())

    local function battleReportHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:showReportDialog()
    end
    local battleReportItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",battleReportHandler,nil,getlocal("fight_content_fight_title"),25)
    battleReportItem:setAnchorPoint(ccp(0.5,0.5))
    battleReportItem:setPosition(G_VisibleSizeWidth/4+25,60)
    battleReportItem:setScale(0.85)

    local function membersHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        oceanExpeditionVoApi:showFeatsDialog(self.layerNum+1)
    end
    local membersItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",membersHandler,nil,getlocal("oceanExpedition_member"),25)
    membersItem:setAnchorPoint(ccp(0.5,0.5))
    membersItem:setPosition(G_VisibleSizeWidth*3/4-25,60)
    membersItem:setScale(0.85)

    local allMenu = CCMenu:createWithItem(moraleItem)
    allMenu:addChild(infoItem)
    allMenu:addChild(battleReportItem)
    allMenu:addChild(membersItem)
    allMenu:setPosition(0,0)
    allMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.topLayer:addChild(allMenu)

end

function oceanExpeditionBattleDialog:initFormation(idx,formationId,teamIdxTb,posYDiff)
    
    local batchLayer = CCSpriteBatchNode:create("public/oceanExpedition/oceanExpeditionBattleImage.pvr.ccz")
    self.topLayer:addChild(batchLayer,2)
    local posTb = oceanExpeditionVoApi:getFormationPos()

    for k,v in pairs(posTb[formationId]) do

        local cellBg = CCSprite:createWithSpriteFrameName("oe_formation_bg_"..idx..".png")
        cellBg:setAnchorPoint(ccp(0.5,0.5))
        cellBg:setPosition(v.x,v.y+posYDiff)
        self.topLayer:addChild(cellBg,1)

        local indexSp = CCSprite:createWithSpriteFrameName("oe_index_"..k..".png")
        indexSp:setAnchorPoint(ccp(1,0.5))
        indexSp:setPosition(cellBg:getContentSize().width-6,cellBg:getContentSize().height/2-1)
        cellBg:addChild(indexSp)

        local data = {}
        data.area = idx
        data.pos = k
        data.serverId = idx==1 and self.ourSid or self.enemySid
        data.teamId = self.formationTb[data.serverId][k+1]
        local nowNum = self.serverTeamTb[data.serverId][data.pos]
        local maxNum = self.serverTeamTb[data.serverId][data.pos]
        local turn = self:computePlayIndex()
        if turn>0 and turn<self.turnIdxMax then
            if self.battleData[turn][data.serverId][tostring(data.pos)] then
                nowNum = self.battleData[turn][data.serverId][tostring(data.pos)]
            else
                for tmpTurn=turn-1,1,-1 do
                    if self.battleData[tmpTurn] and self.battleData[tmpTurn][data.serverId][tostring(data.pos)] then
                        nowNum = self.battleData[tmpTurn][data.serverId][tostring(data.pos)]
                        do break end
                    end
                end
            end
        end
        data.num = math.floor(self:computeNowBlood(nowNum,maxNum))
        data.maxNum = self.initBlood
        if nowNum<=0 then
            data.isDead = true
        end
        local fleet = oceanExpeditionFleet:new(self)
        fleet:init(data,self.topLayer,ccp(cellBg:getPositionX(),cellBg:getPositionY()),batchLayer)
        if idx==1 then
            table.insert(self.ourFleetTb,fleet)
        else
            table.insert(self.enemyFleetTb,fleet)
        end

        local flagPic = "oe_team_id_bg.png"
        if teamIdxTb[k]==0 then
            flagPic = "oe_job_1.png"
        end

        local flagSp = CCSprite:createWithSpriteFrameName(flagPic)
        flagSp:setAnchorPoint(ccp(0.5,0))
        flagSp:setPosition(cellBg:getContentSize().width/2,cellBg:getContentSize().height+5)
        cellBg:addChild(flagSp)

        if teamIdxTb[k] and teamIdxTb[k]>0 then
            local teamIdLb = GetTTFLabelWrap(teamIdxTb[k],G_t5,CCSizeMake(flagSp:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            teamIdLb:setAnchorPoint(ccp(0.5,0.5))
            teamIdLb:setPosition(flagSp:getContentSize().width/2,flagSp:getContentSize().height/2+2)
            flagSp:addChild(teamIdLb)
        end
    end
end

function oceanExpeditionBattleDialog:refreshFleetData()

end

--设置对话框里的tableView
function oceanExpeditionBattleDialog:initTableView()
end

function oceanExpeditionBattleDialog:computePlayIndex()
    local time = base.serverTime - G_getWeeTs(base.serverTime)
    local time1 = oceanExpeditionCfg.matchTime[1][1]*3600 + oceanExpeditionCfg.matchTime[1][2]*60
    local time2 = oceanExpeditionCfg.matchTime[2][1]*3600 + oceanExpeditionCfg.matchTime[2][2]*60
    local turnIdx = -1
    if time>=time1 and time<time2 then
        time = time - time1
        turnIdx = math.floor(time/self.turnTime)
    end
    return turnIdx,time
end

function oceanExpeditionBattleDialog:computeNowBlood(nowNum,maxNum)
    local bRet = 0
    if maxNum>0 then
        bRet = tonumber(nowNum/maxNum)*self.initBlood
    end
    return bRet
end

function oceanExpeditionBattleDialog:formatData(turn,attackNum)
    -- 当前轮次数据
    if self.battleData[turn+1] then
        self.oneFireBlood = {}
        for k,v in pairs(self.battleData[turn+1]) do
            for kk,vv in pairs(v) do
                local pos = tonumber(kk)
                -- 初始舰队人数
                local totalNum = self.serverTeamTb[k][pos] or oceanExpeditionCfg.tpNum
                -- 剩余人数
                local leftNum = totalNum
                if turn>0 then
                    leftNum = self.battleData[turn][k][kk]
                end
                -- 更新剩余血量，防止数据溢出 血量=(当前人数/起始人数)*初始血量
                local leftBlood = math.floor(self:computeNowBlood(leftNum,totalNum))
                local isDead = false
                if leftBlood<=0 then
                    isDead = true
                end
                local bloodData = {num=leftBlood,isDead=isDead}
                if k==self.ourSid then
                    self.ourFleetTb[pos]:refreshData(bloodData)
                else
                    self.enemyFleetTb[pos]:refreshData(bloodData)
                end
                local changeNum = 0
                if turn==0 then
                    changeNum = totalNum-vv
                else
                    changeNum = self.battleData[turn][k][kk]-vv
                end
                local changBlood = 0
                if totalNum>0 then
                    changBlood = math.ceil(self:computeNowBlood(changeNum,totalNum))
                end
                if self.oneFireBlood[k]==nil then
                    self.oneFireBlood[k] = {}
                end
                self.oneFireBlood[k][pos] = math.ceil(changBlood/attackNum)
            end
        end
    end
end

function oceanExpeditionBattleDialog:tick()
    local isFighting,leftTime = oceanExpeditionVoApi:checkIsFighting()
    if isFighting==true then
        if self.blackBg then
            self.blackBg:removeFromParentAndCleanup(true)
            self.blackBg = nil
        end
        -- 刷新动画轮次
        local turnIdx,pastTime = self:computePlayIndex()
        -- 播放动画逻辑
        if turnIdx<self.turnIdxMax then
            if self.turnIdx~=turnIdx then
                print("turnIdx change",turnIdx,self.turnIdx,self.turnIdxMax)
                self.turnIdx = turnIdx
                local needAttackNum = self.turnAttack
                pastTime = pastTime%60
                local diffAttackNum = needAttackNum-math.ceil(pastTime/self.turnSpace)
                if diffAttackNum>0 then
                    -- 整理数据
                    self:formatData(self.turnIdx,diffAttackNum)
                    -- 逐次攻击、掉血
                    if self.oneFireBlood then
                        -- 1~6号位逐次攻击
                        for pos=1,6 do
                            local fleet1 = self.ourFleetTb[pos]
                            local fleet2 = self.enemyFleetTb[pos]
                            local fleetLoseBlood1 = self.oneFireBlood[fleet1:getServer()][pos]
                            local fleetLoseBlood2 = self.oneFireBlood[fleet2:getServer()][pos]
                            -- 双方都未阵亡，开炮！
                            if fleet1:checkDead()~=true and fleet2:checkDead()~=true and fleetLoseBlood1 and fleetLoseBlood2 then
                                for attackIdx=1,diffAttackNum do
                                    fleet1:fire(fleet2,fleetLoseBlood2,(attackIdx-1)*self.turnSpace+0.1*(pos-1))
                                    fleet2:fire(fleet1,fleetLoseBlood1,(attackIdx-1)*self.turnSpace+0.1*(pos-1)+0.5)
                                end
                            end
                        end
                        self.oneFireBlood = nil
                    end
                end
            end
        else
            if self.blackBg==nil then
                self.blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
                self.blackBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,self.panelLineBg:getContentSize().height))
                self.blackBg:setAnchorPoint(ccp(0.5,1))
                self.blackBg:setPosition(self.panelLineBg:getPositionX(),self.panelLineBg:getPositionY())
                self.blackBg:setTouchPriority(-(self.layerNum-1)*20-11)
                self.bgLayer:addChild(self.blackBg,100)

                local leftTimeLb = GetTTFLabelWrap(getlocal("world_war_matchStatus2"),25,CCSizeMake(self.blackBg:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                leftTimeLb:setAnchorPoint(ccp(0.5,0.5))
                leftTimeLb:setPosition(self.blackBg:getContentSize().width/2,self.blackBg:getContentSize().height/2)
                leftTimeLb:setTag(222)
                leftTimeLb:setColor(G_ColorGreen)
                self.blackBg:addChild(leftTimeLb)

                if self.showResultFlag==nil then
                    self.showResultFlag = true
                    oceanExpeditionVoApi:showServerResultSmallDialog(self.layerNum+1,self,self.matchRound,self.group)
                end
            end
        end
    else
        if self.blackBg==nil then
            self.blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
            self.blackBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,self.panelLineBg:getContentSize().height))
            self.blackBg:setAnchorPoint(ccp(0.5,1))
            self.blackBg:setPosition(self.panelLineBg:getPositionX(),self.panelLineBg:getPositionY())
            self.blackBg:setTouchPriority(-(self.layerNum-1)*20-11)
            self.bgLayer:addChild(self.blackBg,100)

            local leftTimeLb = GetTTFLabelWrap(getlocal("serverwar_battleCountDown").."：\n"..GetTimeStrForFleetSlot(leftTime),25,CCSizeMake(self.blackBg:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            leftTimeLb:setAnchorPoint(ccp(0.5,0.5))
            leftTimeLb:setPosition(self.blackBg:getContentSize().width/2,self.blackBg:getContentSize().height/2)
            leftTimeLb:setTag(222)
            leftTimeLb:setColor(G_ColorGreen)
            self.blackBg:addChild(leftTimeLb)
        else
            local leftTimeLb = tolua.cast(self.blackBg:getChildByTag(222),"CCLabelTTF")
            if leftTimeLb then
                leftTimeLb:setString(getlocal("serverwar_battleCountDown").."：\n"..GetTimeStrForFleetSlot(leftTime))
            end
        end
    end
end

function oceanExpeditionBattleDialog:showReportDialog()
    local isFighting,leftTime = oceanExpeditionVoApi:checkIsFighting()
    
    local initData = G_clone(self.initData)
    initData.round = self.matchRound
    initData.group = self.group
    initData.ourSid = self.ourSid
    initData.enemySid = self.enemySid
    initData.turn = self.turnIdx
    if isFighting==true and self.turnIdx<0 then
        initData.turn = self.turnIdxMax
    end
    oceanExpeditionVoApi:showBattleReportDialog(self.layerNum+2,initData)
end

function oceanExpeditionBattleDialog:dispose()

    base:removeFromNeedRefresh(self)  

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil    

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/oceanExpedition/oceanExpeditionBattleImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/oceanExpedition/oceanExpeditionBattleImage.pvr.ccz")
end


    