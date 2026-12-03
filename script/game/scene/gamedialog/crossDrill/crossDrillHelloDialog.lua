
-- 跨服军演 欢迎界面
crossDrillHelloDialog=commonDialog:new()

function crossDrillHelloDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/crossDrill/crossDrillImage1")
    return nc
end

function crossDrillHelloDialog:resetTab()

    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end

    self.panelLineBg:setVisible(false)

    self:initContent()
end

function crossDrillHelloDialog:initContent()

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
    self.towerBg=CCSprite:create("public/crossDrill/crossDrill_hello.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.towerBg:setAnchorPoint(ccp(0.5,1))
    self.towerBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-81)
    -- if (G_VisibleSizeHeight-84) > self.towerBg:getContentSize().height then
    --     self.towerBg:setScaleY((G_VisibleSizeHeight-84)/self.towerBg:getContentSize().height)
    -- end
    self.contentBg:addChild(self.towerBg,1)

    self:showAction()

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function showServerList()
            crossDrillVoApi:showIntroduceDialog(self.layerNum+1)
        end
        crossDrillVoApi:requestServerListData(showServerList)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11)
    infoItem:setPosition(G_VisibleSizeWidth-65,G_VisibleSizeHeight-145)

    local btnPosX = G_getIconSequencePosx(2,G_VisibleSizeWidth/5,G_VisibleSizeWidth/2,5)

    local function operatorHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag==101 then
            crossDrillVoApi:showSetTroopDialog(self.layerNum + 1)
        elseif tag==102 then
            crossDrillVoApi:showRecordDialog(self.layerNum + 1)
        elseif tag==103 then
            crossDrillVoApi:showGradeRewardSmallDialog(self.layerNum + 1,self)
        elseif tag==104 then
            crossDrillVoApi:showShopDialog(self.layerNum + 1)
        elseif tag==105 then
            crossDrillVoApi:showMainDialog(self.layerNum + 1)
        end
    end
    local arenaItem=GetButtonItem6("crossDrill_troop.png",operatorHandler)--,getlocal("crossDrill_btn1"),G_getLS(23,18),nil,150,1)
    arenaItem:setPosition(btnPosX[1],65)

    local popularItem=GetButtonItem6("adj_icon_record.png",operatorHandler)--,getlocal("crossDrill_btn2"),G_getLS(23,18),nil,150,1)
    popularItem:setPosition(btnPosX[2]-25,arenaItem:getPositionY())

    local joinItem=GetButtonItem6("newUI_btn2.png",operatorHandler,getlocal("crossDrill_btn5"),G_getLS(23,18))
    joinItem:setPosition(btnPosX[3],arenaItem:getPositionY())

    self.redPointSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
    self.redPointSp:setPosition(joinItem:getContentSize().width, joinItem:getContentSize().height)
    self.redPointSp:setVisible(false)
    joinItem:addChild(self.redPointSp,1)

    local rankItem=GetButtonItem6("adj_icon_rewardPreview.png",operatorHandler)--,getlocal("crossDrill_btn3"),G_getLS(23,18),nil,150,1)
    rankItem:setPosition(btnPosX[4]+25,arenaItem:getPositionY())

    local shopItem=GetButtonItem6("crossDrill_market.png",operatorHandler)--,getlocal("crossDrill_btn4"),G_getLS(23,18),nil,150,1)
    shopItem:setPosition(btnPosX[5],arenaItem:getPositionY())
    
    local operatorBtn=CCMenu:createWithItem(infoItem)
    operatorBtn:addChild(arenaItem)
    operatorBtn:addChild(popularItem)
    operatorBtn:addChild(rankItem)
    operatorBtn:addChild(shopItem)
    operatorBtn:addChild(joinItem)
    operatorBtn:setPosition(0,0)
    operatorBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.contentBg:addChild(operatorBtn,10)

    arenaItem:setTag(101)
    popularItem:setTag(102)
    rankItem:setTag(103)
    shopItem:setTag(104)
    joinItem:setTag(105)

    self.leftTimeLb = GetTTFLabelWrap("     ",G_t4,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.leftTimeLb:setAnchorPoint(ccp(0.5,0))
    self.leftTimeLb:setPosition(joinItem:getPositionX(),joinItem:getPositionY()+joinItem:getContentSize().height/2+15)
    self.leftTimeLb:setColor(G_PropertyColor23)
    self.contentBg:addChild(self.leftTimeLb,12)

    self.leftBgSp = CCSprite:createWithSpriteFrameName("crossDrill_timeBg.png")
    self.leftBgSp:setPosition(self.leftTimeLb:getPositionX(),self.leftTimeLb:getPositionY()+self.leftTimeLb:getContentSize().height/2)
    self.leftBgSp:setScale(1.2)
    self.contentBg:addChild(self.leftBgSp,11)

    self.statusLb = GetTTFLabelWrap("     ",G_t4,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.statusLb:setAnchorPoint(ccp(0.5,0))
    self.statusLb:setPosition(self.leftTimeLb:getPositionX(),self.leftTimeLb:getPositionY()+self.leftTimeLb:getContentSize().height+15)
    self.statusLb:setColor(G_strongWarningColor)
    self.contentBg:addChild(self.statusLb,12)

    self.statusBgSp = CCSprite:createWithSpriteFrameName("crossDrill_statusBg.png")
    self.statusBgSp:setPosition(self.statusLb:getPositionX(),self.statusLb:getPositionY()+self.statusLb:getContentSize().height/2)
    self.statusBgSp:setScaleX(1.2)
    self.contentBg:addChild(self.statusBgSp,11)

    self.statusBgSp:setVisible(false)
    self.leftBgSp:setVisible(false)

    base:addNeedRefresh(self)
end

function crossDrillHelloDialog:showAction()

    -- local seaSp = CCSprite:createWithSpriteFrameName("crossDrill_sea1.png")
    -- seaSp:setAnchorPoint(ccp(0.5,1))
    -- seaSp:setPosition(G_VisibleSizeWidth/2,self.towerBg:getPositionY()-765*self.towerBg:getScaleY())
    -- seaSp:setScaleX((G_VisibleSizeWidth)/seaSp:getContentSize().width)
    -- seaSp:setScaleY((512*0.5)/seaSp:getContentSize().height)
    -- self.contentBg:addChild(seaSp,1)

    -- local seaAction = G_getImageSequenceAnimate("crossDrill_sea",1,10,0.2,true)
    -- seaSp:runAction(seaAction)

    -- local shipSp1 = CCSprite:createWithSpriteFrameName("crossDrill_ship1.png")
    -- shipSp1:setAnchorPoint(ccp(0.5,0))
    -- shipSp1:setPosition(G_VisibleSizeWidth/2+50,seaSp:getPositionY()-130)
    -- self.contentBg:addChild(shipSp1,3)

    -- local move1 = CCMoveTo:create(1.2,ccp(shipSp1:getPositionX(),shipSp1:getPositionY()-4))
    -- local move2 = CCMoveTo:create(1.2,ccp(shipSp1:getPositionX(),shipSp1:getPositionY()))
    -- local rotate1 = CCRotateTo:create(1,1)
    -- local rotate2 = CCRotateTo:create(1,-1)
    -- local spawn1 = CCSpawn:createWithTwoActions(move1,rotate1)
    -- local spawn2 = CCSpawn:createWithTwoActions(move2,rotate2)
    -- local seq1 = CCSequence:createWithTwoActions(spawn1,spawn2)
    -- local repeatForever1 = CCRepeatForever:create(seq1)
    -- shipSp1:runAction(repeatForever1)

    -- local shipSp2 = CCSprite:createWithSpriteFrameName("crossDrill_ship2.png")
    -- shipSp2:setAnchorPoint(ccp(0,0))
    -- shipSp2:setPosition(0,shipSp1:getPositionY()+65)
    -- self.contentBg:addChild(shipSp2,2)

    -- local move3 = CCMoveTo:create(1,ccp(shipSp2:getPositionX()-2,shipSp2:getPositionY()-4))
    -- local move4 = CCMoveTo:create(1,ccp(shipSp2:getPositionX(),shipSp2:getPositionY()))
    -- local seq2 = CCSequence:createWithTwoActions(move3,move4)
    -- local repeatForever2 = CCRepeatForever:create(seq2)
    -- shipSp2:runAction(repeatForever2)

    -- local shipSp3 = CCSprite:createWithSpriteFrameName("crossDrill_ship3.png")
    -- shipSp3:setAnchorPoint(ccp(1,0))
    -- shipSp3:setPosition(G_VisibleSizeWidth,shipSp1:getPositionY()+75)
    -- self.contentBg:addChild(shipSp3,2)

    -- local move5 = CCMoveTo:create(1,ccp(shipSp3:getPositionX()-1,shipSp3:getPositionY()-1))
    -- local move6 = CCMoveTo:create(1,ccp(shipSp3:getPositionX(),shipSp3:getPositionY()))
    -- local seq3 = CCSequence:createWithTwoActions(move5,move6)
    -- local repeatForever3 = CCRepeatForever:create(seq3)
    -- shipSp3:runAction(repeatForever3)

    -- local waterSp = CCSprite:createWithSpriteFrameName("crossDrill_water1.png")
    -- waterSp:setAnchorPoint(ccp(0.5,0))
    -- waterSp:setPosition(shipSp1:getPositionX()-55,shipSp1:getPositionY()-35)
    -- waterSp:setScale(2)
    -- self.contentBg:addChild(waterSp,3)

    -- local waterAction = G_getImageSequenceAnimate("crossDrill_water",1,10,0.1,true)
    -- waterSp:runAction(waterAction)

    local startPosY = self.towerBg:getPositionY()-770

    local planeSp1 = CCSprite:createWithSpriteFrameName("crossDrill_plane1.png")
    planeSp1:setAnchorPoint(ccp(0.5,0))
    planeSp1:setPosition(G_VisibleSizeWidth-165,startPosY+275)
    self.contentBg:addChild(planeSp1,4)

    local move9 = CCMoveTo:create(1,ccp(planeSp1:getPositionX()-3,planeSp1:getPositionY()+4))
    local move10 = CCMoveTo:create(1,ccp(planeSp1:getPositionX(),planeSp1:getPositionY()))
    local seq5 = CCSequence:createWithTwoActions(move9,move10)
    local repeatForever5 = CCRepeatForever:create(seq5)
    planeSp1:runAction(repeatForever5)

    for k = 1, 2, 1 do
        local fireSp = CCSprite:createWithSpriteFrameName("crossDrill_air1.png")
        fireSp:setAnchorPoint(ccp(0.5,0))
        fireSp:setPosition(k == 1 and ccp(135,88) or ccp(155,78))
        fireSp:setRotation(240)
        G_setBlendFunc(fireSp, GL_SRC_ALPHA, GL_ONE)
        fireSp:setScale(2)
        planeSp1:addChild(fireSp,1)

        local fireAction = G_getImageSequenceAnimate("crossDrill_air",1,10,0.07,true)
        fireSp:runAction(fireAction)
    end

    local planeSp2 = CCSprite:createWithSpriteFrameName("crossDrill_plane2.png")
    planeSp2:setPosition(155,self.towerBg:getPositionY()-160)
    self.contentBg:addChild(planeSp2,4)

    local move7 = CCMoveTo:create(1,ccp(planeSp2:getPositionX()+6,planeSp2:getPositionY()+10))
    local move8 = CCMoveTo:create(1,ccp(planeSp2:getPositionX(),planeSp2:getPositionY()))
    local seq4 = CCSequence:createWithTwoActions(move7,move8)
    local repeatForever4 = CCRepeatForever:create(seq4)
    planeSp2:runAction(repeatForever4)

    local airShipSp1 = CCSprite:createWithSpriteFrameName("crossDrill_airShip1.png")
    airShipSp1:setPosition(G_VisibleSizeWidth/2+50,self.towerBg:getPositionY()-135)
    self.contentBg:addChild(airShipSp1,4)

    local move11 = CCMoveTo:create(1,ccp(airShipSp1:getPositionX()+1,airShipSp1:getPositionY()+4))
    local move12 = CCMoveTo:create(1,ccp(airShipSp1:getPositionX(),airShipSp1:getPositionY()))
    local seq6 = CCSequence:createWithTwoActions(move11,move12)
    local repeatForever6 = CCRepeatForever:create(seq6)
    airShipSp1:runAction(repeatForever6)

    local airShipSp2 = CCSprite:createWithSpriteFrameName("crossDrill_airShip2.png")
    airShipSp2:setPosition(G_VisibleSizeWidth/2+230,self.towerBg:getPositionY()-200)
    self.contentBg:addChild(airShipSp2,4)

    local move13 = CCMoveTo:create(1,ccp(airShipSp2:getPositionX()+2,airShipSp2:getPositionY()-4))
    local move14 = CCMoveTo:create(1,ccp(airShipSp2:getPositionX(),airShipSp2:getPositionY()))
    local seq7 = CCSequence:createWithTwoActions(move13,move14)
    local repeatForever7 = CCRepeatForever:create(seq7)
    airShipSp2:runAction(repeatForever7)

    local fireSp = CCSprite:createWithSpriteFrameName("crossDrill_air1.png")
    fireSp:setAnchorPoint(ccp(0.5,0))
    fireSp:setPosition(G_VisibleSizeWidth+5,startPosY+265)
    fireSp:setRotation(248)
    G_setBlendFunc(fireSp, GL_SRC_ALPHA, GL_ONE)
    fireSp:setScaleX(2)
    fireSp:setScaleY(2.5)
    self.contentBg:addChild(fireSp,4)

    local fireAction = G_getImageSequenceAnimate("crossDrill_air",1,10,0.07,true)
    fireSp:runAction(fireAction)
end

function crossDrillHelloDialog:tick()
    if self.statusLb and tolua.cast(self.statusLb,"CCLabelTTF") then
        local peakStatus,statusLeftTime,statusStr = crossDrillVoApi:getStatusAndLeftTime()
        self.statusLb:setString(statusStr)
        self.statusBgSp:setVisible(true)
    end

    if self.leftTimeLb and tolua.cast(self.leftTimeLb,"CCLabelTTF") then
        local peakStatus,statusLeftTime,statusStr = crossDrillVoApi:getStatusAndLeftTime()
        if peakStatus<100 then
            self.leftTimeLb:setString(GetTimeStrForDayAndFleetSlot(statusLeftTime))
            self.leftBgSp:setVisible(true)
        else
            self.leftTimeLb:removeFromParentAndCleanup(true)
            self.leftTimeLb = nil
            self.leftBgSp:removeFromParentAndCleanup(true)
            self.leftBgSp = nil
        end
    end

    if self.redPointSp and tolua.cast(self.redPointSp,"CCSprite") then
        if crossDrillVoApi:getLeftTimes() > 0 then
            self.redPointSp:setVisible(true)
        else
            self.redPointSp:setVisible(false)
        end
    end
end

function crossDrillHelloDialog:dispose()
    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/crossDrill/crossDrillImage1")

    G_rj("public/crossDrill/crossDrill_hello.jpg")
end
