
-- 大洋牛仔（赛船）
boatRaceDialog=commonDialog:new()

function boatRaceDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    -- nc.armsType = armsType -- 系别
    -- nc.equipPos = equipPos -- 非空则为镶嵌界面，空为升级界面

    -- nc.operateFlag = false
    -- nc.closeCallBack = closeCallBack

    base.pauseSync = true -- 暂停同步

    nc.raceStart = false

    nc.nowStatus = 0 -- 当前状态
    nc.raceEnd = false -- 已经有人抵达终点

    nc.showRewardSD = false 

    nc.chatBgTb = {} -- 距离第一名多少m

    nc.troubleFlag = {}

    nc.initFlag = false

    spriteController:addPlist("public/miniGame/miniGameImage.plist")
    spriteController:addTexture("public/miniGame/miniGameImage.pvr.ccz")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/boatRace/boatRaceImage1.plist")
    spriteController:addTexture("public/boatRace/boatRaceImage1.png")

    spriteController:addPlist("public/boatRace/boatRaceImage2.plist")
    spriteController:addTexture("public/boatRace/boatRaceImage2.png")

    spriteController:addPlist("public/aclphm.plist")
    spriteController:addTexture("public/aclphm.png")

    spriteController:addPlist("public/serverCompetition/serverCompetitionImage.plist")
    spriteController:addTexture("public/serverCompetition/serverCompetitionImage.pvr.ccz")



    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    return nc
end

function boatRaceDialog:initTableView()

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    if self:checkCanReward()==true then
    else
        self:initRace()
        self:refreshBtn()
    end
    
    base:addNeedRefresh(self)

    local function refreshListener(event,data)
        if self.bgLayer~=nil then
            if data.boatId then
                self:showAction(data.boatId)
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("boatRace.trouble.refresh",refreshListener)
end

function boatRaceDialog:initRace()

    if self.contentBg~=nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil

        self.rewardBtnFlagSp = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.contentBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg,1)

    self.shipSpTb = {}
    self.startPosY = 250 -- 起点
    self.endPosY = 0
    self.promptNum = nil -- 提示里程
    self.firstOne = nil
    self.raceLength = boatRaceVoApi:getRoadLength()
    self.cellWidth = G_VisibleSizeWidth
    self.cellHeight = boatRaceVoApi:getRoadLength()
    self.tvHeight = G_VisibleSizeHeight-165
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,self.tvHeight),nil)
    self.tv:setPosition(0,80)
    self.contentBg:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(0)

    local point = self.tv:getRecordPoint()
    point.y = 0
    self.tv:recoverToRecordPoint(point)

    local bottomBg = CCSprite:createWithSpriteFrameName("boatRace_bottomBg.png")
    bottomBg:setAnchorPoint(ccp(0.5,0))
    bottomBg:setPosition(G_VisibleSizeWidth/2,20)
    self.contentBg:addChild(bottomBg,1)

    local topBlackSp = LuaCCScale9Sprite:createWithSpriteFrameName("boatRace_blackAlpha.png",CCRect(5,0,2,1),function()end)
    topBlackSp:setContentSize(CCSize(self.cellWidth,topBlackSp:getContentSize().height))
    topBlackSp:setAnchorPoint(ccp(0.5,1))
    topBlackSp:setPosition(self.cellWidth/2,G_VisibleSizeHeight-83)
    self.contentBg:addChild(topBlackSp,2)

    local bottomBlackSp = LuaCCScale9Sprite:createWithSpriteFrameName("boatRace_blackAlpha.png",CCRect(5,0,2,1),function()end)
    bottomBlackSp:setContentSize(CCSize(self.cellWidth,topBlackSp:getContentSize().height))
    bottomBlackSp:setAnchorPoint(ccp(0.5,1))
    bottomBlackSp:setPosition(self.cellWidth/2,bottomBg:getPositionY()+bottomBg:getContentSize().height)
    bottomBlackSp:setRotation(180)
    self.contentBg:addChild(bottomBlackSp,2)

    local lbBkg =LuaCCScale9Sprite:createWithSpriteFrameName("ac_lphm_bkg.png",CCRect(34, 34, 1, 1),function()end)
    lbBkg:setContentSize(CCSizeMake(350, 80))
    lbBkg:setAnchorPoint(ccp(0.5,1))
    lbBkg:setPosition(self.contentBg:getContentSize().width/2+5,G_VisibleSizeHeight-120)
    self.contentBg:addChild(lbBkg,3)

    local function showTargetHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        boatRaceVoApi:showRaceTaskSmallDialog(self.layerNum+1,self)
    end
    self.rewardItem = GetButtonItem6("miniGame_rewardIcon.png",showTargetHandler)
    self.rewardItem:setAnchorPoint(ccp(1,0.5))
    self.rewardItem:setPosition(-10,lbBkg:getContentSize().height/2)
    self.rewardItem:setScale(0.85)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local time1 = boatRaceCfg.main.betOpen[1][1]..":"..boatRaceCfg.main.betOpen[1][2]
        local time2 = boatRaceCfg.main.betOpen[2][1]..":"..boatRaceCfg.main.betOpen[2][2]
        local time3 = boatRaceCfg.main.betOpen[1][1]*3600 + boatRaceCfg.main.betOpen[1][2]*60 + boatRaceCfg.main.betTime + boatRaceCfg.main.prepareTime
        time3 = math.floor(time3/3600)..":"..math.floor((time3%3600)/60)
        local time4 = boatRaceCfg.main.betOpen[2][1]*3600 + boatRaceCfg.main.betOpen[2][2]*60 + boatRaceCfg.main.betTime + boatRaceCfg.main.prepareTime
        time4 = math.floor(time4/3600)..":"..math.floor((time4%3600)/60)
        local strTb = {getlocal("boatRace_info1",{boatRaceCfg.main.courseLength}),
            getlocal("boatRace_info2"),
            getlocal("boatRace_info3",{boatRaceCfg.main.luckyInterval}),
            getlocal("boatRace_info4",{time1,time2,time3,time4,boatRaceCfg.main.maxBet}),
            getlocal("boatRace_info5"),
            getlocal("boatRace_info6",{boatRaceCfg.main.refreshShop[1]..":"..boatRaceCfg.main.refreshShop[2]})}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(lbBkg:getContentSize().width-10,lbBkg:getContentSize().height/2)

    local function shareHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if boatRaceVoApi:checkCanShare()==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boatRace_shareTip"),28)
            do return end
        end
        if boatRaceVoApi:getStatus()>=1 and boatRaceVoApi:getStatus()<=3 then
            boatRaceVoApi:shareMyBetInfo(self.layerNum+1)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boatRace_sharePrompt2"),28)
            do return end
        end
    end
    local shareItem = GetButtonItem("rebel_shareBtn.png","rebel_shareBtn_down.png","rebel_shareBtn_down.png",shareHandler)
    shareItem:setAnchorPoint(ccp(0,0.5))
    shareItem:setPosition(10,lbBkg:getContentSize().height/2)
    shareItem:setScale(0.73)

    local function logHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        boatRaceVoApi:showBetRewardLog(self.layerNum+1)
    end
    local logItem = GetButtonItem6("ac_common_log2.png",logHandler)
    logItem:setAnchorPoint(ccp(0,0.5))
    logItem:setPosition(lbBkg:getContentSize().width+10,lbBkg:getContentSize().height/2)

    local btnMenu = CCMenu:createWithItem(self.rewardItem)
    btnMenu:addChild(infoItem)
    btnMenu:addChild(shareItem)
    btnMenu:addChild(logItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    lbBkg:addChild(btnMenu)


    local status,leftTime = boatRaceVoApi:getStatus()
    self.nowStatus = status
    self.statusLb = GetTTFLabelWrap(getlocal("boatRace_status"..status),G_getLS(G_t4,18),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    self.statusLb:setAnchorPoint(ccp(0.5,1))
    self.statusLb:setPosition(lbBkg:getContentSize().width/2,lbBkg:getContentSize().height-10)
    self.statusLb:setColor(G_subTitleColor)
    lbBkg:addChild(self.statusLb)

    self.statusLeftLb = GetTTFLabelWrap(GetTimeStrForFleetSlot(leftTime),G_t5,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.statusLeftLb:setAnchorPoint(ccp(0.5,0))
    self.statusLeftLb:setPosition(lbBkg:getContentSize().width/2,10)
    lbBkg:addChild(self.statusLeftLb)

    local function showFlagAction(actionSp,flag)
        local fadeMax = 255
        if flag==1 then
            fadeMax = 180
        end
        local scaleTo1 = CCScaleTo:create(0.07,1.2,1.2)
        local fadeTo1 = CCFadeTo:create(0.07,fadeMax)
        local spawn1 = CCSpawn:createWithTwoActions(scaleTo1,fadeTo1)
        local scaleTo2 = CCScaleTo:create(0.26,1,1)
        local fadeTo2 = CCFadeTo:create(0.26,51)
        local spawn2 = CCSpawn:createWithTwoActions(scaleTo2,fadeTo2)
        local scaleTo3 = CCScaleTo:create(0.07,1,1)
        local fadeTo3 = CCFadeTo:create(0.07,76)
        local spawn3 = CCSpawn:createWithTwoActions(scaleTo3,fadeTo3)
        local scaleTo4 = CCScaleTo:create(0.07,1.2,1.2)
        local fadeTo4 = CCFadeTo:create(0.07,fadeMax)
        local spawn4 = CCSpawn:createWithTwoActions(scaleTo4,fadeTo4)
        local scaleTo5 = CCScaleTo:create(0.33,1,1)
        local fadeTo5 = CCFadeTo:create(0.33,0)
        local spawn5 = CCSpawn:createWithTwoActions(scaleTo5,fadeTo5)
        local function startHandler()
            actionSp:setOpacity(76)
        end
        local startFunc = CCCallFunc:create(startHandler)
        local acArr = CCArray:create()
        acArr:addObject(startFunc)
        acArr:addObject(spawn1)
        acArr:addObject(spawn2)
        acArr:addObject(spawn3)
        acArr:addObject(spawn4)
        acArr:addObject(spawn5)
        local seq = CCSequence:create(acArr)
        local repeatForever1 = CCRepeatForever:create(seq)
        actionSp:runAction(repeatForever1)

        local posX = actionSp:getPositionX()
        local posY = actionSp:getPositionY()
        local moveTo1 = CCMoveTo:create(0.39,ccp(posX,posY+87*flag))
        local moveTo2 = CCMoveTo:create(0.01,ccp(posX,posY))
        local moveTo3 = CCMoveTo:create(0.4,ccp(posX,posY+87*flag))
        local function endHandler1()
            if actionSp then
                actionSp:setPosition(posX,posY)
            end
        end
        local endFunc1 = CCCallFunc:create(endHandler1)
        local acArr2 = CCArray:create()
        acArr2:addObject(moveTo1)
        acArr2:addObject(moveTo2)
        acArr2:addObject(moveTo3)
        acArr2:addObject(endFunc1)
        local seq2 = CCSequence:create(acArr2)
        local repeatForever2 = CCRepeatForever:create(seq2)
        actionSp:runAction(repeatForever2)
    end

    self.flagSpTb = {}
    for k=1,4 do
        self.flagSpTb[k] = {}

        local upFlagSp = CCSprite:createWithSpriteFrameName("boatRace_speedUp.png")
        upFlagSp:setAnchorPoint(ccp(0.5,0.5))
        upFlagSp:setPosition(bottomBg:getPositionX()-bottomBg:getContentSize().width/2+12+(k-1)*140+73,G_VisibleSizeHeight-355)
        self.contentBg:addChild(upFlagSp,1)
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_ONE
        blendFunc.dst = GL_ONE
        upFlagSp:setBlendFunc(blendFunc)
        upFlagSp:setVisible(false)
        self.flagSpTb[k].up = upFlagSp

        showFlagAction(upFlagSp,1)

        local lowFlagSp = CCSprite:createWithSpriteFrameName("boatRace_speedLow.png")
        lowFlagSp:setAnchorPoint(ccp(0.5,0.5))
        lowFlagSp:setPosition(upFlagSp:getPositionX(),upFlagSp:getPositionY()+100)
        self.contentBg:addChild(lowFlagSp,1)
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_ONE
        blendFunc.dst = GL_ONE
        lowFlagSp:setBlendFunc(blendFunc)
        lowFlagSp:setVisible(false)
        self.flagSpTb[k].low = lowFlagSp

        showFlagAction(lowFlagSp,-1)
    end

    self.initFlag = true
end

function boatRaceDialog:showSpeedLowAction(boatId,flag)
    self.troubleFlag[boatId] = true
    if self.flagSpTb and self.flagSpTb[boatId] then
        if self.flagSpTb[boatId].low then
            self.flagSpTb[boatId].low:setVisible(flag)
        end
    end
    if self.shipSpTb and self.shipSpTb[boatId] then
        if self.shipSpTb[boatId].endSp then
            self.shipSpTb[boatId].endSp:setVisible(not flag)
        end
        if self.shipSpTb[boatId].lowSp then
            self.shipSpTb[boatId].lowSp:setVisible(flag)
        end
    end
end

function boatRaceDialog:showSpeedUpAction(boatId,flag)
    if self.flagSpTb and self.flagSpTb[boatId] then
        if self.flagSpTb[boatId].up then
            self.flagSpTb[boatId].up:setVisible(flag)
        end
    end
    if self.shipSpTb and self.shipSpTb[boatId] then
        if self.shipSpTb[boatId].headSp then
            self.shipSpTb[boatId].headSp:setVisible(flag)
        end
    end
end

function boatRaceDialog:refreshBtn()

    if self.betMenu then
        self.betMenu:removeFromParentAndCleanup(true)
        self.betMenu = nil
    end

    local function betHandler(tag)
        local nowStatus,leftTime,roudTick = boatRaceVoApi:getStatus()
        if nowStatus>3 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boatRace_status4"),28)
            do return end
        end
        if nowStatus<=1 then
            local function betCallBack()
                self:refreshBtn()
            end
            boatRaceVoApi:showBetSmallDialog(self.layerNum+1,self,betCallBack,tag)
        else
            local myBetId = boatRaceVoApi:getMyBetBoatId()
            if boatRaceVoApi:getMyBetBoatId()==tag then
                do return end
            end
            if myBetId==nil then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boatRace_troublePrompt2"),28)
                do return end
            end
            if nowStatus~=3 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boatRace_troublePrompt"),28)
                do return end
            end
            if leftTime<boatRaceCfg.main.trickEnd then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boatRace_endTrouble"),28)
                do return end
            end
            if boatRaceVoApi:getTroubleId()>0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boatRace_troublePrompt3"),28)
                do return end
            end
            if self.troubleFlag[tag]==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boatRace_troublePrompt4"),28)
                do return end
            end
            local function confirm()
                local function troubleCallBack(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                        boatRaceVoApi:setTroubleId(tag)
                    end
                end
                socketHelper:boatRaceTrick(troubleCallBack,boatRaceVoApi:getRaceId(),tag)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("boatRace_troublePrompt1",{tag}),nil,self.layerNum+1)
        end
    end

    local roadBgSp = CCSprite:createWithSpriteFrameName("boatRace_road.jpg")
    local roadBgWidth = roadBgSp:getContentSize().width
    self.betMenu = CCMenu:create()
    local myBetId,myBetNum = boatRaceVoApi:getMyBetBoatId()
    local nowStatus = boatRaceVoApi:getStatus()
    for k=1,4 do
        local btmItem = nil
        if (nowStatus==2 or nowStatus==3) and myBetId~=k then
            btmItem = GetButtonItem4("boatRace_troubleBtn.png","boatRace_troubleBtn_down.png",nil,betHandler)
        else
            local btnPicName1 = "boatRace_betBtn"..k..".png"
            local btnPicName2 = "boatRace_num"..k..".png"
            if myBetId==k then
                btnPicName2 = myBetNum
            end
            local selectN = CCSprite:createWithSpriteFrameName(btnPicName1)
            local selectS = CCSprite:createWithSpriteFrameName(btnPicName1)
            selectS:setScale(0.9)
            selectS:setPosition(selectS:getContentSize().width*0.05,selectS:getContentSize().height*0.05)
            local selectD = CCSprite:createWithSpriteFrameName(btnPicName1)
            -- 按钮中间的图案
            if type(btnPicName2)=="string" then
                local iconSp = CCSprite:createWithSpriteFrameName(btnPicName2)
                iconSp:setPosition(selectN:getContentSize().width/2,selectN:getContentSize().height/2+12)
                selectN:addChild(iconSp,1)

                iconSp = CCSprite:createWithSpriteFrameName(btnPicName2)
                iconSp:setPosition(selectS:getContentSize().width/2,selectS:getContentSize().height/2+12)
                selectS:addChild(iconSp,1)

                iconSp = CCSprite:createWithSpriteFrameName(btnPicName2)
                iconSp:setPosition(selectD:getContentSize().width/2,selectD:getContentSize().height/2+12)
                selectD:addChild(iconSp,1)
            else
                local betNumLb = GetTTFLabelWrap(btnPicName2,20,CCSizeMake(50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                betNumLb:setAnchorPoint(ccp(0.5,0.5))
                betNumLb:setPosition(selectN:getContentSize().width/2-1,selectN:getContentSize().height/2+14)
                betNumLb:setColor(G_ColorBlack)
                selectN:addChild(betNumLb,1)

                betNumLb = GetTTFLabelWrap(btnPicName2,20,CCSizeMake(50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                betNumLb:setAnchorPoint(ccp(0.5,0.5))
                betNumLb:setPosition(selectS:getContentSize().width/2-1,selectS:getContentSize().height/2+14)
                betNumLb:setColor(G_ColorBlack)
                selectS:addChild(betNumLb,1)
                selectS:setScale(0.9)

                betNumLb = GetTTFLabelWrap(btnPicName2,20,CCSizeMake(50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                betNumLb:setAnchorPoint(ccp(0.5,0.5))
                betNumLb:setPosition(selectD:getContentSize().width/2-1,selectD:getContentSize().height/2+14)
                betNumLb:setColor(G_ColorBlack)
                selectD:addChild(betNumLb,1)
            end  
            btmItem = CCMenuItemSprite:create(selectN,selectS,selectD)
            btmItem:registerScriptTapHandler(betHandler)
        end
        btmItem:setPosition((self.cellWidth-roadBgWidth)/2+12+(k-1)*140+70,35+btmItem:getContentSize().height/2)
        self.betMenu:addChild(btmItem)
        btmItem:setTag(k)

        local chatBg = CCSprite:createWithSpriteFrameName("boatRace_chatBg.png")
        chatBg:setAnchorPoint(ccp(0.5,0))
        chatBg:setPosition(btmItem:getContentSize().width/2,btmItem:getContentSize().height+5)
        btmItem:addChild(chatBg)
        chatBg:setVisible(false)
        self.chatBgTb[k] = chatBg

        local chatLb = GetTTFLabelWrap("",G_getLS(22,18),CCSizeMake(chatBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        chatLb:setAnchorPoint(ccp(0.5,0.5))
        chatLb:setPosition(chatBg:getContentSize().width/2,chatBg:getContentSize().height/2+3)
        chatBg:addChild(chatLb)
        self.chatBgTb[k].label = chatLb
    end
    self.betMenu:setPosition(0.5,0.5)
    self.betMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(self.betMenu,3)
end

function boatRaceDialog:showKmPrompt()
    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boatRace_kmPrompt",{FormatNumber(boatRaceCfg.main.courseLength-self.promptNum*5000)}),28)
    self.promptNum = self.promptNum + 1
end

function boatRaceDialog:showAction(boatId,initFlag,resetAction)
    if self.shipSpTb then
        local function playAction(k,v,stopFlag)
            if v then
                local actionData = boatRaceVoApi:getBoatActionNow(k)
                if actionData then
                    print("playAction -- ",k,actionData.time,v:getPositionY(),self.startPosY+actionData.ePos)
                    if initFlag==true then
                        if self.promptNum==nil and self.firstOne==k then
                            self.promptNum = math.ceil(actionData.sPos/5000)
                        end
                        v:setPositionY(self.startPosY+actionData.sPos)
                    end
                    local moveTo = CCMoveTo:create(actionData.time,ccp(v:getPositionX(),self.startPosY+actionData.ePos))
                    local function completeHandler()
                        if actionData.action==1 then
                            self:showSpeedUpAction(k,false)
                        elseif actionData.action==2 then
                            self:showSpeedLowAction(k,false)
                        else
                            self.troubleFlag[k] = false
                        end
                        self:showAction(k)
                    end
                    local endFunc = CCCallFunc:create(completeHandler)
                    local seq = CCSequence:createWithTwoActions(moveTo,endFunc)
                    if stopFlag==true then
                        v:stopAllActions()
                    end
                    v:runAction(seq)
                    if actionData.action==1 then
                        self:showSpeedUpAction(k,true)
                    elseif actionData.action==2 then
                        self:showSpeedLowAction(k,true)
                    else
                        self.troubleFlag[k] = false
                    end
                end
            end
        end
        if boatId then
            playAction(boatId,self.shipSpTb[boatId],true)
        else
            for k,v in pairs(self.shipSpTb) do
                playAction(k,v,resetAction)
            end
        end
    end
end

function boatRaceDialog:checkCanReward()
    if self.showRewardSD==false and boatRaceVoApi:checkHasReward()==true then
        self.showRewardSD = true
        local function closeCallBack(flag)
            if flag==true then
                self:close()
            else
                self.showRewardSD = false
                self:initRace()
                self:refreshBtn()
            end
        end
        boatRaceVoApi:showRaceResultSmallDialog(self.layerNum+1,self,closeCallBack)
        return true
    end
end

function boatRaceDialog:refreshDistance()
    local firstOnePos = 0
    if self.firstOne and self.shipSpTb[self.firstOne] then
        firstOnePos = self.shipSpTb[self.firstOne]:getPositionY()
    end
    if firstOnePos>0 then
        for k,v in pairs(self.shipSpTb) do
            if k~=self.firstOne then
                local pos = v:getPositionY()
                if (firstOnePos-pos)>(self.tvHeight*2/3) then
                    if self.chatBgTb[k] then
                        self.chatBgTb[k]:setVisible(true)
                        if self.chatBgTb[k].label then
                            self.chatBgTb[k].label:setString(FormatNumber(math.floor(firstOnePos-pos)).."m")
                        end
                    end
                else
                    if self.chatBgTb[k] then
                        self.chatBgTb[k]:setVisible(false)
                    end
                end
            else
                if self.chatBgTb[k] then
                    self.chatBgTb[k]:setVisible(false)
                end
            end
        end
    end
end

-- 检查是否有任务可以领奖
function boatRaceDialog:checkTaskCanReward()
    local flag = boatRaceVoApi:checkTaskCanReward()
    if self.rewardItem then
        if flag==true and self.rewardBtnFlagSp==nil then
            self.rewardBtnFlagSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
            self.rewardBtnFlagSp:setAnchorPoint(ccp(0.5,0.5))
            self.rewardBtnFlagSp:setPosition(75,65)
            self.rewardItem:addChild(self.rewardBtnFlagSp)
        elseif flag==false and self.rewardBtnFlagSp~=nil then
            self.rewardBtnFlagSp:removeFromParentAndCleanup(true)
            self.rewardBtnFlagSp = nil
        end
    end
end

function boatRaceDialog:tick()

    self:checkCanReward()

    local status,leftTime = boatRaceVoApi:getStatus()

    if self.nowStatus==3 and (status==0 or status==4) then
        local function requestCallBack()
            self:checkCanReward()
        end
        boatRaceVoApi:requestInitData(requestCallBack)
    end

    local function requestCallBack()
        if status==3 then
            self:showAction(nil,nil,true)
        end
    end
    boatRaceVoApi:checkRequestReportData(requestCallBack)

    if self.statusLb and self.statusLeftLb then
        self.statusLb:setString(getlocal("boatRace_status"..boatRaceVoApi:getStatus()))
        if status==3 then
            self.statusLeftLb:setString(GetTimeStrForFleetSlot(base.serverTime-boatRaceVoApi:getRaceStartTime()))
        else
            self.statusLeftLb:setString(GetTimeStrForFleetSlot(leftTime))
        end
    end

    if self.raceStart==false and boatRaceVoApi:getStatus()==3 then
        self.raceStart = true
        self:showBoatEndAction()
        self:showAction(nil,true)
    end

    if self.nowStatus~=status then
        self.nowStatus = status
        if self.initFlag==true then
            self:refreshBtn()
        end
    end

    self:refreshDistance()

    self:checkTaskCanReward()
end

-- 显示船尾浪花
function boatRaceDialog:showBoatEndAction()
    if self.shipSpTb then
        for k,v in pairs(self.shipSpTb) do
            if v.endSp then
                v.endSp:setVisible(true)
            end
        end
    end
end

function boatRaceDialog:fastTick()
    if self.raceStart~=true then
        do return end
    end
    if self.shipSpTb then
        local maxPosY = 0
        local firstOneTmp = nil
        for k,v in pairs(self.shipSpTb) do
            if v:getPositionY()>maxPosY then
                maxPosY = v:getPositionY()
                firstOneTmp = k
            end
        end
        self.firstOne = firstOneTmp
        if maxPosY>self.tvHeight*2/3 then
            local point = self.tv:getRecordPoint()
            point.y = 0 - (maxPosY - self.tvHeight*2/3)
            local nowKm = maxPosY - self.startPosY
            if self.promptNum and nowKm>self.promptNum*5000 and nowKm<self.raceLength then
                self:showKmPrompt()
            elseif nowKm>=self.raceLength then
                self.raceStart = false
                self:raceEndHandler()
                self.firstOne = nil
                self.promptNum = nil
            end
            self.tv:recoverToRecordPoint(point)
        end
    end
end

function boatRaceDialog:raceEndHandler()
    local function showEndAction(boatId)
        if self.shipSpTb and self.shipSpTb[boatId] then
            self.shipSpTb[boatId]:stopAllActions()
            local moveBy = CCMoveBy:create(1,ccp(0,200))
            local function moveEndHandler()
                if self.shipSpTb[boatId].endSp then
                    self.shipSpTb[boatId].endSp:setVisible(false)
                end
            end
            local endFunc = CCCallFunc:create(moveEndHandler)
            local seq = CCSequence:createWithTwoActions(moveBy,endFunc)
            self.shipSpTb[boatId]:runAction(seq)

            if self.flagSpTb and self.flagSpTb[boatId] then
                if self.flagSpTb[boatId].up then
                    self.flagSpTb[boatId].up:setVisible(false)
                end
            end
            if self.flagSpTb and self.flagSpTb[boatId] then
                if self.flagSpTb[boatId].low then
                    self.flagSpTb[boatId].low:setVisible(false)
                end
            end
            if self.shipSpTb[boatId].endSp then
                self.shipSpTb[boatId].endSp:setVisible(true)
            end
            if self.shipSpTb[boatId].lowSp then
                self.shipSpTb[boatId].lowSp:setVisible(false)
            end
            if self.shipSpTb[boatId].headSp then
                self.shipSpTb[boatId].headSp:setVisible(false)
            end
        end
    end
    showEndAction(self.firstOne)
    for k,v in pairs(self.shipSpTb) do
        if k~=self.firstOne then
            showEndAction(k)
        end
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function boatRaceDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
        blackBg:setContentSize(CCSize(self.cellWidth,self.cellHeight))
        blackBg:setAnchorPoint(ccp(0,0))
        blackBg:setPosition(0,0)
        blackBg:setOpacity(0)
        cell:addChild(blackBg)

        local raceBatchNode = CCSpriteBatchNode:create("public/boatRace/boatRaceImage2.png")
        blackBg:addChild(raceBatchNode,1)

        local totalLength = 0 -- 记录长度
        local speedUpNum = 1 -- 加速点数量
        
        local roadBgSp = CCSprite:createWithSpriteFrameName("boatRace_road.jpg")
        local roadBgWidth = roadBgSp:getContentSize().width
        local roadBgHeight = roadBgSp:getContentSize().height
        local bgNum = math.ceil(self.cellHeight/roadBgHeight)+1
        for k=1,bgNum do
            local roadBgSp = CCSprite:createWithSpriteFrameName("boatRace_road.jpg")
            roadBgSp:setAnchorPoint(ccp(0.5,0))
            roadBgSp:setPosition(self.cellWidth/2,(k-1)*roadBgHeight)
            raceBatchNode:addChild(roadBgSp,1)

            if k==1 then -- 起点
                local startSp = CCSprite:createWithSpriteFrameName("boatRace_start.png")
                local startSpNum = math.floor(roadBgWidth/startSp:getContentSize().width)
                for kk=1,startSpNum do
                    local startSp = CCSprite:createWithSpriteFrameName("boatRace_start.png")
                    startSp:setAnchorPoint(ccp(0,0))
                    startSp:setPosition(roadBgSp:getPositionX()-roadBgSp:getContentSize().width/2+12+(kk-1)*startSp:getContentSize().width,self.startPosY)
                    raceBatchNode:addChild(startSp,2)
                end
                totalLength = roadBgHeight - self.startPosY
            else
                if (totalLength+roadBgHeight)>self.raceLength then
                    if self.endPosY<=0 then
                        self.endPosY = self.startPosY+self.raceLength
                        local endSp = CCSprite:createWithSpriteFrameName("boatRace_end.png")
                        local endSpNum = math.floor(roadBgWidth/endSp:getContentSize().width)
                        for kk=1,endSpNum do
                            local endSp = CCSprite:createWithSpriteFrameName("boatRace_end.png")
                            endSp:setAnchorPoint(ccp(0,0))
                            endSp:setPosition(roadBgSp:getPositionX()-roadBgSp:getContentSize().width/2+12+(kk-1)*endSp:getContentSize().width,self.endPosY)
                            raceBatchNode:addChild(endSp,2)
                        end
                    end
                else
                    totalLength = totalLength + roadBgHeight
                end
                local speedUp
                -- 加速点
                if totalLength>=speedUpNum*boatRaceCfg.main.luckyInterval and totalLength<self.raceLength then
                    for shipIdx=1,4 do
                        local speedUpSp = CCSprite:createWithSpriteFrameName("boatRace_speedUpPos.png")
                        speedUpSp:setAnchorPoint(ccp(0.5,1))
                        speedUpSp:setPosition((self.cellWidth-roadBgWidth)/2+12+(shipIdx-1)*140+70,self.startPosY+(speedUpNum*boatRaceCfg.main.luckyInterval))
                        raceBatchNode:addChild(speedUpSp,2)
                    end
                    speedUpNum = speedUpNum + 1
                end
            end
        end

        for k=1,4 do
            local shipSp = CCSprite:createWithSpriteFrameName("boatRace_"..k..".png")
            shipSp:setAnchorPoint(ccp(0.5,1))
            shipSp:setPosition((self.cellWidth-roadBgWidth)/2+12+(k-1)*140+75,self.startPosY)
            raceBatchNode:addChild(shipSp,3)

            local upAcLowSp = CCSprite:createWithSpriteFrameName("boatRace_lowBorder.png")
            upAcLowSp:setAnchorPoint(ccp(0.5,1))
            upAcLowSp:setPosition(shipSp:getContentSize().width/2-8,shipSp:getContentSize().height+41)
            shipSp:addChild(upAcLowSp,1)
            upAcLowSp:setVisible(false)
            shipSp.lowSp = upAcLowSp

            local fadeTo1 = CCFadeTo:create(0.67,76)
            local fadeTo2 = CCFadeTo:create(0.67,255)
            local seq = CCSequence:createWithTwoActions(fadeTo1,fadeTo2)
            local repeatForever = CCRepeatForever:create(seq)
            upAcLowSp:runAction(repeatForever)

            local upAcHeadSp = CCSprite:createWithSpriteFrameName("boatRace_upAcHead0.png")
            upAcHeadSp:setAnchorPoint(ccp(0.5,1))
            upAcHeadSp:setPosition(shipSp:getContentSize().width/2-7,shipSp:getContentSize().height+27)
            shipSp:addChild(upAcHeadSp,1)
            upAcHeadSp:setVisible(false)
            shipSp.headSp = upAcHeadSp

            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_ONE
            blendFunc.dst = GL_ONE
            upAcHeadSp:setBlendFunc(blendFunc)

            local rewardArr=CCArray:create()
            for kk=0,9 do
                local nameStr="boatRace_upAcHead"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                rewardArr:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(rewardArr)
            animation:setDelayPerUnit(0.07)
            local animate2=CCAnimate:create(animation)
            local repeatForever=CCRepeatForever:create(animate2)
            upAcHeadSp:runAction(repeatForever)

            local upAcEndSp = CCSprite:createWithSpriteFrameName("boatRace_upAcEnd0.png")
            upAcEndSp:setAnchorPoint(ccp(0.5,1))
            upAcEndSp:setPosition(shipSp:getContentSize().width/2-7,20)
            upAcEndSp:setVisible(false)
            shipSp:addChild(upAcEndSp,-1)
            shipSp.endSp = upAcEndSp

            upAcEndSp:setBlendFunc(blendFunc)

            local rewardArr=CCArray:create()
            for kk=0,9 do
                local nameStr="boatRace_upAcEnd"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                rewardArr:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(rewardArr)
            animation:setDelayPerUnit(0.07)
            local animate2=CCAnimate:create(animation)
            local repeatForever=CCRepeatForever:create(animate2)
            upAcEndSp:runAction(repeatForever)

            table.insert(self.shipSpTb,shipSp)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function boatRaceDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function boatRaceDialog:dispose()
    eventDispatcher:removeEventListener("boatRace.trouble.refresh",self.refreshListener)
    
    G_displayAllCommonDialog()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/boatRace/boatRaceImage1.plist")
    spriteController:removeTexture("public/boatRace/boatRaceImage1.png")

    spriteController:removePlist("public/boatRace/boatRaceImage2.plist")
    spriteController:removeTexture("public/boatRace/boatRaceImage2.png")

    spriteController:removePlist("public/aclphm.plist")
    spriteController:removeTexture("public/aclphm.png")

    spriteController:removePlist("public/miniGame/miniGameImage.plist")
    spriteController:removeTexture("public/miniGame/miniGameImage.pvr.ccz")

    spriteController:removePlist("public/serverCompetition/serverCompetitionImage.plist")
    spriteController:removeTexture("public/serverCompetition/serverCompetitionImage.pvr.ccz")

    base.pauseSync = false

    boatRaceVoApi.startTime = nil

    boatRaceVoApi:requestLeaveRace()
end
