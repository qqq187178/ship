
-- 异能塔 欢迎界面
alienTowerHelloDialog=commonDialog:new()

function alienTowerHelloDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")

    return nc
end

function alienTowerHelloDialog:resetTab()

    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-125))

    self:initContent()

    local function refreshListener(event)
        if self.bgLayer~=nil then
            self:refreshContent()
        end
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("alienTower.hello.refresh",refreshListener)==false) then
        eventDispatcher:addEventListener("alienTower.hello.refresh",refreshListener)
    end

    base:addNeedRefresh(self)
end

function alienTowerHelloDialog:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(ccp(0,0))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg,1)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local towerBg=CCSprite:create("public/alienArms/alienTowerHelloBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    towerBg:setAnchorPoint(ccp(0.5,1))
    towerBg:setScaleX((G_VisibleSizeWidth-50)/towerBg:getContentSize().width)
    towerBg:setScaleY((self.panelLineBg:getContentSize().height-10)/towerBg:getContentSize().height)
    towerBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-98)
    self.contentBg:addChild(towerBg,1)


    local towerWidth = towerBg:getContentSize().width
    local towerHeight = towerBg:getContentSize().height

    local topY = towerHeight-200
    local bottomY = 350
    local initOpacity = 20
    -- 异能塔流光
    for k=1,2 do
        local lightActionSp = CCSprite:createWithSpriteFrameName("alienArms_towerLight0.png")
        if k==1 then
            lightActionSp:setAnchorPoint(ccp(0.5,0.5))
            lightActionSp:setPosition(towerWidth/2,topY)
        else
            lightActionSp:setFlipY(true)
            lightActionSp:setAnchorPoint(ccp(0.5,0.5))
            lightActionSp:setPosition(towerWidth/2,bottomY)
        end
        lightActionSp:setOpacity(initOpacity)
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_SRC_ALPHA
        blendFunc.dst = GL_ONE
        lightActionSp:setBlendFunc(blendFunc)
        towerBg:addChild(lightActionSp)

        local spcArr=CCArray:create()
        for kk=0,9 do
            local nameStr="alienArms_towerLight"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            spcArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(spcArr)
        animation:setDelayPerUnit(0.06)
        local animate=CCAnimate:create(animation)
        local repeatLight=CCRepeatForever:create(animate)
        lightActionSp:runAction(repeatLight)

        local moveTo1 = CCMoveTo:create(2.8,ccp(towerWidth/2,bottomY))
        local moveTo2 = CCMoveTo:create(2.8,ccp(towerWidth/2,topY))

        local function rotationHandler1()
            lightActionSp:setFlipY(true)
        end
        local function rotationHandler2()
            lightActionSp:setFlipY(false)
        end
        local rotateFunc1 = CCCallFunc:create(rotationHandler1)
        local rotateFunc2 = CCCallFunc:create(rotationHandler2)

        local fadeIn = CCFadeTo:create(0.6,255)
        local delayTime = CCDelayTime:create(1.6)
        local fadeOut = CCFadeTo:create(0.6,initOpacity)
        local fadeArr = CCArray:create()
        fadeArr:addObject(fadeIn)
        fadeArr:addObject(delayTime)
        fadeArr:addObject(fadeOut)
        local fadeSeq1 = CCSequence:create(fadeArr)

        local fadeIn1 = CCFadeTo:create(0.6,255)
        local delayTime1 = CCDelayTime:create(1.6)
        local fadeOut1 = CCFadeTo:create(0.6,initOpacity)
        local fadeArr1 = CCArray:create()
        fadeArr1:addObject(fadeIn1)
        fadeArr1:addObject(delayTime1)
        fadeArr1:addObject(fadeOut1)
        local fadeSeq2 = CCSequence:create(fadeArr1)

        local acArr = CCArray:create()
        if k==1 then
            local spawn1 = CCSpawn:createWithTwoActions(moveTo1,fadeSeq1)
            local spawn2 = CCSpawn:createWithTwoActions(moveTo2,fadeSeq2)
            acArr:addObject(spawn1)
            acArr:addObject(rotateFunc1)
            acArr:addObject(spawn2)
            acArr:addObject(rotateFunc2)
            local delayTime2 = CCDelayTime:create(0.2)
            acArr:addObject(delayTime2)
        else
            local spawn1 = CCSpawn:createWithTwoActions(moveTo2,fadeSeq1)
            local spawn2 = CCSpawn:createWithTwoActions(moveTo1,fadeSeq2)
            acArr:addObject(spawn1)
            acArr:addObject(rotateFunc2)
            acArr:addObject(spawn2)
            acArr:addObject(rotateFunc1)
            local delayTime2 = CCDelayTime:create(0.2)
            acArr:addObject(delayTime2)
        end
        local seq=CCSequence:create(acArr)
        local repeatMove=CCRepeatForever:create(seq)
        lightActionSp:runAction(repeatMove)
    end

    local towerNameLb=GetTTFLabelWrap(getlocal("alienTower_name"),40,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    towerNameLb:setAnchorPoint(ccp(0.5,0.5))
    towerNameLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-155)
    self.contentBg:addChild(towerNameLb,2)

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {}
        for i=1,6 do
            if i == 2 then
                table.insert(tabStr,getlocal("alienTower_helloInfo"..i,{alienArmsVoApi:getTowerLayerMax()}))
            elseif i == 3 then
                table.insert(tabStr,getlocal("alienTower_helloInfo"..i,{alienArmsCfg.main.towerTime[1],alienArmsCfg.main.towerTime[2]}))
            else
                table.insert(tabStr,getlocal("alienTower_helloInfo"..i))
            end
        end
        local titleStr=getlocal("shuoming")
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,titleStr,tabStr,nil,25)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11,nil,nil)
    infoItem:setPosition(G_VisibleSizeWidth-100,towerNameLb:getPositionY())

    if base.alienTowerHighSwitch == 1 then
        local highLb = GetTTFLabelWrap(getlocal("alienTower_highLayer",{alienArmsVoApi:getTowerLayerMax()}),G_getLS(20,16),CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        local function nilFunc()
        end
        local highBg = LuaCCScale9Sprite:createWithSpriteFrameName("alienArms_lbBg.png",CCRect(84, 46, 1, 2),function ()end)
        highBg:setAnchorPoint(ccp(1,0))
        highBg:setContentSize(CCSizeMake(highLb:getContentSize().width + 20,highLb:getContentSize().height + 40))
        highBg:setPosition(ccp(self.contentBg:getContentSize().width-30,self.contentBg:getContentSize().height*0.5+100))
        self.contentBg:addChild(highBg,3)

        highLb:setAnchorPoint(ccp(0.5,0.5))
        highLb:setPosition(ccp(highBg:getContentSize().width/2,highBg:getContentSize().height/2))
        highBg:addChild(highLb)
    end

    local function gotoHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local checkFlag = alienArmsVoApi:checkCanFight()
        if checkFlag==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienTower_fightClose_prompt"),28)
            do return end
        end
        if alienArmsVoApi:getRaidLayerNum()>0 and alienArmsVoApi:getTowerLayerNum()<alienArmsVoApi:getRaidLayerNum() then
            local function raidHandler(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    if sData.data.reward then
                        local rewardTb = FormatItem(sData.data.reward)
                        local titleStr = getlocal("activity_tankjianianhua_awardContent")
                        local desStr = getlocal("alienTower_raidOk",{sData.data.raidnum or 0})
                        local function closeHandler()
                            alienArmsVoApi:showTowerBuyBuffSmallDialog(self.layerNum+1,self)
                        end
                        alienArmsVoApi:displayRewardList(self.layerNum+1,rewardTb,titleStr,desStr,nil,closeHandler)
                        self:refreshContent()
                    end
                end
            end
            socketHelper:alienTowerRaid(raidHandler)
        else
            alienArmsVoApi:showTowerMainDialog(self.layerNum+1)
        end
    end
    self.gotoItem=GetButtonItem("newUI_btn8.png","newUI_btn8.png","newUI_btn8.png",gotoHandler,nil,getlocal("alienTower_rush_btn"),G_t8,11)
    self.gotoItem:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2-270)
    -- self.gotoItem:setScale(1.2)

    self.gotoBtnStr = self.gotoItem:getChildByTag(11)
    self.gotoBtnStr:setScale(1/1.2)
    self:tick()

    self.historylayerLb=GetTTFLabelWrap(getlocal("alienArms_history_layerNum",{alienArmsVoApi:getHistoryLayerNum()}),G_t5,CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    self.historylayerLb:setAnchorPoint(ccp(0.5,1))
    self.historylayerLb:setPosition(G_VisibleSizeWidth/2,self.gotoItem:getPositionY()-self.gotoItem:getContentSize().height/2*self.gotoItem:getScale()-5)
    self.contentBg:addChild(self.historylayerLb,2)

    local function showAward()
        alienArmsVoApi:showTowerAwardSmallDialog(self.layerNum+1,self)
    end
    local showAwardItem=GetButtonItem6("alienArms_reward.png",showAward)
    showAwardItem:setAnchorPoint(ccp(0.5,0.5))
    -- showAwardItem:setScale(0.7)
    showAwardItem:setPosition(self.contentBg:getContentSize().width-100,130)
    local showAwardLb = GetTTFLabelWrap(getlocal("tender_preview"),G_getLS(20,16),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    showAwardLb:setAnchorPoint(ccp(0.5,1))
    showAwardLb:setPosition(showAwardItem:getPositionX(),showAwardItem:getPositionY()-showAwardItem:getContentSize().height/2)
    self.contentBg:addChild(showAwardLb,2)

    local function showTask()
        alienArmsVoApi:showTask(self.layerNum+1)
    end
    G_addBtn(self.contentBg,self.layerNum,ccp(self.contentBg:getContentSize().width-180,130),"","alienArms_task.png","alienArms_task.png",showTask,{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.contentBg,ccp(self.contentBg:getContentSize().width-180,90),getlocal("task"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    self.redPoint = G_addSp(self.contentBg,ccp(self.contentBg:getContentSize().width-170,140),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})
    self.redPoint:setVisible(false)
    local task = alienArmsVoApi:getTask()
    for k,v in pairs(task) do
        if v[2] < 1 and v[1] >= alienArmsCfg.taskList[k].need then
            self.redPoint:setVisible(true)
        end
    end

    local infoBtn=CCMenu:createWithItem(infoItem)
    infoBtn:addChild(self.gotoItem)
    infoBtn:addChild(showAwardItem)
    infoBtn:setPosition(0,0)
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)

    local addTouchBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),showInfo)
    addTouchBg:setTouchPriority(-(self.layerNum-1)*20-4)
    addTouchBg:setContentSize(CCSizeMake(100,100))
    addTouchBg:setOpacity(0)
    addTouchBg:setPosition(infoBtn:getPosition())
    self.contentBg:addChild(addTouchBg,2)
    self.contentBg:addChild(infoBtn,2)

    self.starNumLb=GetTTFLabel(getlocal("alienTower_getStar",{alienArmsVoApi:getStarNum()}),25)
    self.starNumLb:setAnchorPoint(ccp(0,0))
    self.starNumLb:setPosition(40,50)
    self.contentBg:addChild(self.starNumLb,2)

    self.starSp = CCSprite:createWithSpriteFrameName("alienArms_star.png")
    self.starSp:setAnchorPoint(ccp(0,0.5))
    self.starSp:setPosition(self.starNumLb:getPositionX()+self.starNumLb:getContentSize().width+5,self.starNumLb:getPositionY()+self.starNumLb:getContentSize().height/2)
    self.contentBg:addChild(self.starSp,2)

    self.layerNumLb=GetTTFLabelWrap(getlocal("alienTower_layerNum",{alienArmsVoApi:getTowerLayerNum()-1,alienArmsVoApi:getTowerLayerMax()}),25,CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    self.layerNumLb:setAnchorPoint(ccp(0,0))
    self.layerNumLb:setPosition(self.starNumLb:getPositionX(),self.starNumLb:getPositionY()+self.starNumLb:getContentSize().height+15)
    self.contentBg:addChild(self.layerNumLb,2)

    self.leftNumLb=GetTTFLabelWrap(getlocal("alienTower_leftNum",{alienArmsVoApi:getCanLoseTimes()<0 and 0 or alienArmsVoApi:getCanLoseTimes(),alienArmsCfg.main.towerChance}),25,CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    self.leftNumLb:setAnchorPoint(ccp(0,0))
    self.leftNumLb:setPosition(self.layerNumLb:getPositionX(),self.layerNumLb:getPositionY()+self.layerNumLb:getContentSize().height+15)
    self.contentBg:addChild(self.leftNumLb,2)

    if alienArmsVoApi:checkTowerEnd()==2 then
        self.gotoItem:setEnabled(false)
    end
end

function alienTowerHelloDialog:refreshContent()
    if self.starNumLb then
        self.starNumLb:setString(getlocal("alienTower_getStar",{alienArmsVoApi:getStarNum()}))
        self.starSp:setPositionX(self.starNumLb:getPositionX()+self.starNumLb:getContentSize().width+5)
    end

    if self.layerNumLb then
        self.layerNumLb:setString(getlocal("alienTower_layerNum",{alienArmsVoApi:getTowerLayerNum()-1,alienArmsVoApi:getTowerLayerMax()}))
    end

    if self.leftNumLb then
        self.leftNumLb:setString(getlocal("alienTower_leftNum",{alienArmsVoApi:getCanLoseTimes()<0 and 0 or alienArmsVoApi:getCanLoseTimes(),alienArmsCfg.main.towerChance}))
    end

    if self.historylayerLb then
        self.historylayerLb:setString(getlocal("alienArms_history_layerNum",{alienArmsVoApi:getHistoryLayerNum()}))
    end

    if alienArmsVoApi:checkTowerEnd()==2 and self.gotoItem then
        self.gotoItem:setEnabled(false)
    end

    self.redPoint:setVisible(false)
    local task = alienArmsVoApi:getTask()
    for k,v in pairs(task) do
        if v[2] < 1 and v[1] >= alienArmsCfg.taskList[k].need then
            self.redPoint:setVisible(true)
        end
    end
end

function alienTowerHelloDialog:tick()
    local checkFlag,leftTime = alienArmsVoApi:checkCanFight()
    if checkFlag==false then
        if self.gotoBtnStr then
            self.gotoBtnStr:setString(getlocal("maintain").." "..GetTimeStrForFleetSlot(leftTime))
        end
        if self.gotoItem and self.gotoItem:isEnabled()==true then
            self.gotoItem:setEnabled(false)
            self.gotoBtnStr:setColor(ccc3(255,145,137))

            G_closeAllSmallDialog()
        end
    else
        if self.gotoBtnStr then
            local btnStr = getlocal("alienTower_rush_btn")
            if alienArmsVoApi:getRaidLayerNum()>0 and alienArmsVoApi:getTowerLayerNum()<alienArmsVoApi:getRaidLayerNum() then
                btnStr = getlocal("alienTower_raidTo",{alienArmsVoApi:getRaidLayerNum()})
            end
            self.gotoBtnStr:setString(btnStr)
        end
        if self.gotoItem and self.gotoItem:isEnabled()==false then
            self.gotoItem:setEnabled(true)
            self.gotoBtnStr:setColor(G_midBtnColor)
        end
    end
end

function alienTowerHelloDialog:dispose()
    
    eventDispatcher:removeEventListener("alienTower.hello.refresh",self.refreshListener)
    
    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.starNumLb = nil
    self.layerNumLb = nil
    self.leftNumLb = nil
    self.gotoItem = nil
    self.gotoBtnStr = nil

    self = nil

    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")

    spriteController:removeTexture("public/alienArms/alienTowerHelloBg.jpg")
end
