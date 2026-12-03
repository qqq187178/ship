
-- 异能塔 主界面
alienTowerMainDialog=commonDialog:new()

function alienTowerMainDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.showData = nil
    nc.listTv = nil
    nc.tvNum = 0
    
    return nc
end

function alienTowerMainDialog:refreshList()
    self.showData = alienArmsVoApi:getTowerLayerCfg()
    self.tvNum = SizeOfTable(self.showData)
    if alienArmsVoApi:checkTowerEnd()==1 then
        self.tvNum = 0
    end
end

--设置对话框里的tableView
function alienTowerMainDialog:initTableView()

    self:refreshList()

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-125))

    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local towerBg=CCSprite:create("public/alienArms/alienTowerMainBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    towerBg:setScaleX((G_VisibleSizeWidth-50)/towerBg:getContentSize().width)
    towerBg:setAnchorPoint(ccp(0.5,1))
    towerBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-98)
    self.bgLayer:addChild(towerBg)

    local landDescTv,landDescLb = G_LabelTableView(CCSizeMake(towerBg:getContentSize().width-185,150),getlocal("alienTower_rush_desc"),G_t5,kCCTextAlignmentLeft)
    towerBg:addChild(landDescTv)
    landDescTv:setAnchorPoint(ccp(0,0))
    landDescTv:setPosition(35,towerBg:getContentSize().height-30-115)
    landDescTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    landDescTv:setMaxDisToBottomOrTop(50)

    G_addSp(towerBg,ccp(10,34),"alienArms_wordBg.png",{anchorCcp=ccp(0,0.5),childNum=1})

    local redPromptLb = GetTTFLabelWrap(getlocal("alienTower_rwdBox_prompt"),G_t4,CCSizeMake(towerBg:getContentSize().width-185,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    redPromptLb:setAnchorPoint(ccp(0,0.5))
    redPromptLb:setPosition(35,20+redPromptLb:getContentSize().height/2)
    redPromptLb:setColor(ccc3(255,145,137))
    towerBg:addChild(redPromptLb,2)

    local function rewardHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        alienArmsVoApi:showTowerRewardSmallDialog(self.layerNum+1,self)
    end
    self.rewardBox = GetButtonItem6("alienArms_towerBox.png",rewardHandler)
    self.rewardBox:setAnchorPoint(ccp(0.5,0.5))
    self.rewardBox:setPosition(towerBg:getContentSize().width-80,60)
    self.rewardBox:setScale(1.2)

    G_addSp(towerBg,ccp(towerBg:getContentSize().width-80,130),"alienArms_bubble.png",{anchorCcp=ccp(0.5,0.5)})

    G_addSp(towerBg,ccp(towerBg:getContentSize().width-110,155),"alienArms_num6.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
    G_addSp(towerBg,ccp(towerBg:getContentSize().width-80,155),"alienArms_num0.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
    G_addSp(towerBg,ccp(towerBg:getContentSize().width-50,155),"alienArms_percent.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
    G_addSp(towerBg,ccp(towerBg:getContentSize().width-80,115),"alienArms_off.png",{anchorCcp=ccp(0.5,0.5),scale=0.6})

    local btnMenu=CCMenu:createWithItem(self.rewardBox)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    towerBg:addChild(btnMenu,2)
    
    self.lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    self.lightSp:setAnchorPoint(ccp(0.5,0.5))
    self.lightSp:setPosition(self.rewardBox:getPositionX(),self.rewardBox:getPositionY())
    towerBg:addChild(self.lightSp,1)
    self.lightSp:setScale((self.rewardBox:getContentSize().width*self.rewardBox:getScale()+20)/self.lightSp:getContentSize().width)
    self.lightSp:setVisible(false)

    local acRotate = CCRotateBy:create(1,90)
    local acForever = CCRepeatForever:create(acRotate)
    self.lightSp:runAction(acForever)

    self.lightSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    self.lightSp1:setAnchorPoint(ccp(0.5,0.5))
    self.lightSp1:setPosition(self.lightSp:getPositionX(),self.lightSp:getPositionY())
    towerBg:addChild(self.lightSp1,1)
    self.lightSp1:setScale(self.rewardBox:getContentSize().width*self.rewardBox:getScale()/self.lightSp1:getContentSize().width)
    self.lightSp1:setVisible(false)

    local acRotate1 = CCRotateBy:create(1,-90)
    local acForever1 = CCRepeatForever:create(acRotate1)
    self.lightSp1:runAction(acForever1)

    self:refreshBoxState()

    local layerNumBg = CCSprite:createWithSpriteFrameName("ladder_title_bg.png")
    layerNumBg:setAnchorPoint(ccp(0.5,1))
    layerNumBg:setPosition(G_VisibleSizeWidth/2,towerBg:getPositionY()-towerBg:getContentSize().height-20)
    self.bgLayer:addChild(layerNumBg)

    -- 当前层数
    self.layerNumLb = GetTTFLabelWrap(getlocal("alienTower_rush_layer",{alienArmsVoApi:getTowerLayerNumForShow()}),25,CCSizeMake(layerNumBg:getContentSize().width-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.layerNumLb:setAnchorPoint(ccp(0.5,0.5))
    self.layerNumLb:setPosition(layerNumBg:getContentSize().width/2,layerNumBg:getContentSize().height/2)
    layerNumBg:addChild(self.layerNumLb)

    self.tvBgWidth = G_VisibleSizeWidth-50
    self.cellHeight = 150
    local tvHeight = layerNumBg:getPositionY() - layerNumBg:getContentSize().height - 5 - 35

    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    tvBg:setContentSize(CCSizeMake(self.tvBgWidth,tvHeight))
    tvBg:setAnchorPoint(ccp(0,0))
    tvBg:setPosition(ccp(25,35))
    self.bgLayer:addChild(tvBg,1)

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBg:getContentSize().width,tvBg:getContentSize().height-10),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.listTv:setPosition(ccp(0,5))
    tvBg:addChild(self.listTv,2)
    self.listTv:setMaxDisToBottomOrTop(80)

    self.noCellLb = GetTTFLabelWrap(getlocal("alienTower_loseTimes_prompt1"),28,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noCellLb:setAnchorPoint(ccp(0.5,0.5))
    self.noCellLb:setPosition(tvBg:getContentSize().width/2,tvHeight/2)
    self.noCellLb:setVisible(false)
    self.noCellLb:setColor(G_subTitleColor)
    tvBg:addChild(self.noCellLb,1)
    if self.tvNum<=0 then
        self.noCellLb:setVisible(true)
    end

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,tvBg:getPositionY()+tvHeight)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    
    local function refreshListener(event)
        if self.bgLayer~=nil then
            self:refreshContent()
        end
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("alienTower.main.refresh",refreshListener)==false) then
        eventDispatcher:addEventListener("alienTower.main.refresh",refreshListener)
    end

    base:addNeedRefresh(self)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function alienTowerMainDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvBgWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local shelfId = idx+1
        local shelfData = self.showData[shelfId]
        if shelfData then

            local function clickBackBg()
                if self.listTv and self.listTv:getScrollEnable()==true and self.listTv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    alienArmsVoApi:setSelectedDifficult(shelfData.difficult)
                    alienArmsVoApi:showTroopInfoSmallDialog(self.layerNum+1,self)
                end
            end
            local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("medal_fuben_bar.png",CCRect(245, 70, 2, 2),function()end)
            backSprie:setContentSize(CCSizeMake(self.tvBgWidth-2,self.cellHeight-6))
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setPosition(ccp(1,3))
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(backSprie)

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            local flagSp = LuaCCSprite:createWithSpriteFrameName("alienArms_difficult_"..shelfId..".png",clickBackBg)
            flagSp:setAnchorPoint(ccp(0,0.5))
            flagSp:setPosition(20,bgHeight/2+15)
            flagSp:setTouchPriority(-(self.layerNum-1)*20-3)
            backSprie:addChild(flagSp)
            
            local mirrorSp = CCSprite:createWithSpriteFrameName("datebaseShow2.png")
            mirrorSp:setAnchorPoint(ccp(1,0))
            mirrorSp:setPosition(flagSp:getContentSize().width,5)
            flagSp:addChild(mirrorSp)

            local paramTb,shipNumMax = alienArmsVoApi:getForbidPosTb(shelfData.difficult)
            local shipNumLb = GetTTFLabelWrap(getlocal("alienTower_shipNum_desc",{shipNumMax}),G_t5,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            shipNumLb:setAnchorPoint(ccp(0,0.5))
            shipNumLb:setPosition(flagSp:getPositionX()+flagSp:getContentSize().width+10,backSprie:getContentSize().height/2)
            backSprie:addChild(shipNumLb)

            local starSp = CCSprite:createWithSpriteFrameName("alienArms_star.png")
            starSp:setAnchorPoint(ccp(1,0.5))
            starSp:setPosition(flagSp:getPositionX()+flagSp:getContentSize().width/2,15+starSp:getContentSize().height/2)
            backSprie:addChild(starSp)

            local starNumLb = GetTTFLabel("x"..shelfData.starMul,G_t5)
            starNumLb:setAnchorPoint(ccp(0,0.5))
            starNumLb:setPosition(starSp:getPositionX()+7,starSp:getPositionY())
            backSprie:addChild(starNumLb)
            
            -- 挑战
            local function fightHandler()
                if self.listTv and self.listTv:getScrollEnable()==true and self.listTv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if alienArmsVoApi:checkFightAndPrompt()==false then
                        do return end
                    end
                    alienArmsVoApi:setSelectedDifficult(shelfData.difficult)
                    alienArmsVoApi:showTowerSetTroopDialog(self.layerNum+1)
                end
            end
            local btnStr = getlocal("alliance_challenge_fight")
            local fightItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",fightHandler,nil,btnStr,23)
            fightItem:setAnchorPoint(ccp(1,0.5))
            fightItem:setPosition(bgWidth-20,bgHeight/2)
            local fightBtn=CCMenu:createWithItem(fightItem)
            fightBtn:setTouchPriority(-(self.layerNum-1)*20-3)
            fightBtn:setPosition(0,0)
            backSprie:addChild(fightBtn)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function alienTowerMainDialog:refreshBoxState()

    local showAction = alienArmsVoApi:checkCanReward()

    if self.lightSp then
        self.lightSp:setVisible(showAction)
    end

    if self.lightSp1 then
        self.lightSp1:setVisible(showAction)
    end

    if showAction==false then
        self.rewardBox:stopAllActions()
    else
        local time = 0.1
        local rotate1=CCRotateTo:create(time, 30)
        local rotate2=CCRotateTo:create(time, -30)
        local rotate3=CCRotateTo:create(time, 20)
        local rotate4=CCRotateTo:create(time, -20)
        local rotate5=CCRotateTo:create(time, 0)
        local delay=CCDelayTime:create(1)
        local acArr=CCArray:create()
        acArr:addObject(rotate1)
        acArr:addObject(rotate2)
        acArr:addObject(rotate3)
        acArr:addObject(rotate4)
        acArr:addObject(rotate5)
        acArr:addObject(delay)
        local seq=CCSequence:create(acArr)
        local repeatForever=CCRepeatForever:create(seq)
        self.rewardBox:runAction(repeatForever)
    end
end

function alienTowerMainDialog:refreshContent()

    if alienArmsVoApi:checkCanFight()==false then
        do return end
    end

    if self.layerNumLb then
        self.layerNumLb:setString(getlocal("alienTower_rush_layer",{alienArmsVoApi:getTowerLayerNumForShow()}))
    end

    if self.listTv then
        self:refreshList()
        self.listTv:reloadData()
    end

    if self.noCellLb and self.tvNum>0 then
        self.noCellLb:setVisible(true)
    end

    self:refreshBoxState()
end

function alienTowerMainDialog:tick()
    if alienArmsVoApi:checkCanFight()==false then
        base:removeFromNeedRefresh(self)
        self:close()
    end
end

function alienTowerMainDialog:dispose()

    eventDispatcher:removeEventListener("alienTower.main.refresh",self.refreshListener)

    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    eventDispatcher:dispatchEvent("alienTower.hello.refresh")

    self = nil    

    spriteController:removeTexture("public/alienArms/alienTowerMainBg.jpg")
end
