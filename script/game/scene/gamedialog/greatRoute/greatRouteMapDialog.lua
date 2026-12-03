greatRouteMapDialog=commonDialog:new()

function greatRouteMapDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/allianceDomain/allianceDomainMiniMap")

    G_ap("boatImage/pressedPkg/accessoryNew/accessoryImage5")
    return nc
end

-- 初始化地图
function greatRouteMapDialog:initMap()

    self.panelLineBg:setVisible(false)
    self.bgLayer:setOpacity(0)
    self.closeBtn:removeFromParentAndCleanup(true)
    self.closeBtn = nil

    local titleBg = CCSprite:createWithSpriteFrameName("ad_mini_title.png")
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight)
    self.bgLayer:addChild(titleBg,2)

    local titleLb = GetTTFLabel(getlocal("greatRoute_title"),28)
    titleLb:setPosition(getCenterPoint(titleBg))
    titleBg:addChild(titleLb)

    local function close()
        PlayEffect(audioCfg.mouseClick,self.resetVolume)    
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0)) 
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    closeBtn:setPosition(ccp(G_VisibleSizeWidth-closeBtnItem:getContentSize().width,G_VisibleSizeHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(closeBtn,3)

    local stepPointFontLb=GetTTFLabelWrap(getlocal("greatRoute_step_point"),G_t4,CCSizeMake(130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    stepPointFontLb:setAnchorPoint(ccp(0,1))
    stepPointFontLb:setPosition(25,titleBg:getPositionY()-titleBg:getContentSize().height-20)
    self.bgLayer:addChild(stepPointFontLb,5)

    self.stepPointLb=GetTTFLabel(greatRouteVoApi:getActionPoint().."/"..greatRouteCfg.main.initialPoint,G_t5)
    self.stepPointLb:setAnchorPoint(ccp(0,0.5))
    self.stepPointLb:setPosition(stepPointFontLb:getPositionX()+stepPointFontLb:getContentSize().width,stepPointFontLb:getPositionY()-stepPointFontLb:getContentSize().height/2)
    self.bgLayer:addChild(self.stepPointLb,5)

    self.stepPointSp = CCSprite:createWithSpriteFrameName("greatRoute_stepPoint.png")
    self.stepPointSp:setAnchorPoint(ccp(0,0.5))
    self.stepPointSp:setScale(0.9)
    self.stepPointSp:setPosition(self.stepPointLb:getPositionX()+self.stepPointLb:getContentSize().width+12,self.stepPointLb:getPositionY())
    self.bgLayer:addChild(self.stepPointSp,5)

    local function addAcPointHandler()
        PlayEffect(audioCfg.mouseClick)
        local buyCost = greatRouteVoApi:getAcPointBuyCost()
        local function confirm()
            local function buyCallBack()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_goumai_success"),28)
                self:refresh()
                playerVoApi:setGems(playerVoApi:getGems()-buyCost)
            end
            greatRouteVoApi:buyActionPoint(buyCallBack,buyCost)
        end
        local promptStr = ""
        if greatRouteVoApi:getActionPoint()<greatRouteCfg.main.initialPoint then
            promptStr = getlocal("greatRoute_acPoint_prompt1",{GetTimeStrForFleetSlot(greatRouteVoApi:getAcPointLeftTime()),buyCost,greatRouteCfg.main.buyGet})
        else
            promptStr = getlocal("greatRoute_acPoint_prompt2",{buyCost,greatRouteCfg.main.buyGet})
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),promptStr,nil,self.layerNum+1)
    end
    self.addAcPointItem=GetButtonItem("acc_more_btn.png","acc_more_btnDown.png","acc_more_btnDown.png",addAcPointHandler)
    self.addAcPointItem:setAnchorPoint(ccp(0,0.5))
    self.addAcPointItem:setPosition(self.stepPointSp:getPositionX()+self.stepPointSp:getContentSize().width*0.9+10,self.stepPointSp:getPositionY())
    self.addAcPointItem:setScale(0.8)
    local addAcPointBtn = CCMenu:createWithItem(self.addAcPointItem)
    addAcPointBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    addAcPointBtn:setPosition(0,0)
    self.bgLayer:addChild(addAcPointBtn,5)

    local topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    topforbidSp:setContentSize(CCSizeMake(titleBg:getContentSize().width,titleBg:getContentSize().height))
    topforbidSp:setTouchPriority(-(self.layerNum-1)*20-5)
    topforbidSp:setAnchorPoint(ccp(0.5,1))
    topforbidSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight)
    topforbidSp:setVisible(false)
    self.bgLayer:addChild(topforbidSp)

    self.clayer=CCLayer:create()
    self.clayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-4,false)
    self.clayer:setAnchorPoint(ccp(0,0))
    self.clayer:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.clayer,1)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.background=CCSprite:create("public/greatRoute/greatRouteMapBg.jpg")
    self.mapScale = 2
    self.background:setScale(self.mapScale)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.background:setAnchorPoint(ccp(0,0))
    self.background:setPosition(ccp(0,0))
    self.clayer:addChild(self.background)

    self.mapSize = CCSizeMake(self.background:getContentSize().width*self.mapScale,self.background:getContentSize().height*self.mapScale)

    spriteController:addPlist("public/greatRoute/greatRouteLandImage.plist")
    spriteController:addTexture("public/greatRoute/greatRouteLandImage.pvr.ccz")

    local cityTexture=spriteController:getTexture("public/greatRoute/greatRouteLandImage.pvr.ccz")
    self.cityBatchNode=CCSpriteBatchNode:createWithTexture(cityTexture,25)
    self.background:addChild(self.cityBatchNode,3)

    self.cityList = {}
    self.cityIconList = {}
    local cityNum = SizeOfTable(greatRouteCfg.map)

    for i=1,cityNum do
        self:refreshIsland(i,true)
    end

    local touchPriority = -(self.layerNum-1)*20-5
    local bottomBg = G_addBottomBackBtn(self.bgLayer,nil,2,touchPriority,G_VisibleSizeWidth-40)

    local function operateHandler(tag)
        if tag==111 then
            greatRouteVoApi:showMiniMapSmallDialog(self.layerNum+1,self)
        elseif tag==112 then
            greatRouteVoApi:showBattleRecordDialog(self.layerNum+1)
        elseif tag==113 then
            greatRouteVoApi:showOceanRecordDialog(self.layerNum+1,self)
        elseif tag==114 then
            greatRouteVoApi:showRankDialog(self.layerNum+1)
        elseif tag==115 then
            greatRouteVoApi:showHelpDialog(self.layerNum+1,1)
        end
    end

    local posXTb = G_getIconSequencePosx(2,125,bottomBg:getContentSize().width/2,5)
    local operateBtn=CCMenu:create()
    for k=1,5 do
        -- 前往
        
        local operateItem=GetButtonItem6("greatRoute_btn"..k..".png",operateHandler)
        operateItem:setAnchorPoint(ccp(0.5,0.5)) 
        operateItem:setPosition(posXTb[k],bottomBg:getContentSize().height*2/3-5)

        operateBtn:addChild(operateItem)
        operateItem:setTag(k+110)

        local operateLb=GetTTFLabelWrap(getlocal("greatRoute_btn_name"..k),G_getLS(18,16),CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        operateLb:setAnchorPoint(ccp(0.5,0))
        operateLb:setPosition(posXTb[k],5)
        bottomBg:addChild(operateLb,2)
    end

    operateBtn:setTouchPriority(touchPriority)
    operateBtn:setPosition(ccp(0,0))
    bottomBg:addChild(operateBtn,1)

    local function refreshListener(event,data)
        if data then
            for k,v in pairs(data) do
                self:refreshIsland(tonumber(RemoveFirstChar(v)))
            end
        end
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("greatRoute.map.refresh",refreshListener)==false) then
        eventDispatcher:addEventListener("greatRoute.map.refresh",refreshListener)
    end

    base:addNeedRefresh(self)
end

function greatRouteMapDialog:refreshIsland(i,initFlag)

    if self.cityIconList and self.cityIconList[i] then
        self.cityIconList[i].icon:removeFromParentAndCleanup(true)
        self.cityIconList[i].icon = nil
        self.cityIconList[i].nameBg:removeFromParentAndCleanup(true)
        self.cityIconList[i].nameBg = nil
        self.cityIconList[i].nameLb:removeFromParentAndCleanup(true)
        self.cityIconList[i].nameLb = nil
    end

    local function onClickCity(object,target,tag)
        if self.isMoved==true then
            do return end
        end
        if tag<2 then
            do return end
        end
        local cityId = "f"..tag
        local cityStatus = greatRouteVoApi:getIslandStatus(cityId)
        if cityStatus<1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8484"),28)
            do return end
        end
        greatRouteVoApi:showIslandSmallDialog(self.layerNum+1,self,cityId)
    end

    local cityId = "f"..i
    local cityCfg = greatRouteVoApi:getIslandCfg(cityId)
    local cityStatus = greatRouteVoApi:getIslandStatus(cityId)
    local cityType = cityCfg.type
    local cityVo = greatRouteVoApi:getIslandVo(cityId)

    local cityIcon=LuaCCSprite:createWithSpriteFrameName("greatRoute_island"..cityType..".png",onClickCity)
    local cityIconScale = 1/self.mapScale
    cityIcon:setScale(cityIconScale)
    cityIcon:setTouchPriority(-(self.layerNum-1)*20-2)
    cityIcon:setTag(i)
    cityIcon:setPosition(cityCfg.location[1],cityCfg.location[2])
    self.cityBatchNode:addChild(cityIcon,2)

    self.cityIconList[i] = {}
    self.cityIconList[i].icon = cityIcon

    local cityNameBg=LuaCCSprite:createWithSpriteFrameName("greatRoute_nameBg"..cityStatus..".png",function()end)
    cityNameBg:setTag(101)
    cityNameBg:setPosition(cityIcon:getPositionX(),cityIcon:getPositionY()-cityIcon:getContentSize().height*cityIconScale/2+10)
    cityNameBg:setScale(1.1/self.mapScale)
    self.cityBatchNode:addChild(cityNameBg,4)
    self.cityIconList[i].nameBg = cityNameBg

    local cityNameLb=GetTTFLabelWrap(getlocal("greatRoute_island_name"..cityType)..G_LV()..(cityCfg.fortLevel or 0),G_getLS(22,18),CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    cityNameLb:setPosition(cityNameBg:getPositionX(),cityNameBg:getPositionY())
    cityNameLb:setScale(1/self.mapScale)
    self.background:addChild(cityNameLb,4)
    self.cityIconList[i].nameLb = cityNameLb

    if cityStatus<1 then -- lock
        local lockSp=CCSprite:createWithSpriteFrameName("greatRoute_lock.png")
        lockSp:setAnchorPoint(ccp(0.5,0.5))
        lockSp:setPosition(cityIcon:getContentSize().width/2,cityIcon:getContentSize().height+10)
        lockSp:setScale(0.75/cityIconScale)
        cityIcon:addChild(lockSp,4)
    end

    if cityType==6 and cityStatus==3 and cityVo.leftEnemy and cityVo.leftEnemy>0 then -- 矿场有敌军来袭
        local enemySp=CCSprite:createWithSpriteFrameName("greatRoute_enemy.png")
        enemySp:setAnchorPoint(ccp(0.5,0.5))
        enemySp:setPosition(cityIcon:getContentSize().width,cityIcon:getContentSize().height/2+10)
        enemySp:setScale(1/cityIconScale)
        cityIcon:addChild(enemySp,4)

        local fadeIn = CCFadeTo:create(0.6,255)
        local delayTime1 = CCDelayTime:create(0.5)
        local fadeOut = CCFadeTo:create(0.6,150)
        local acArr = CCArray:create()
        acArr:addObject(fadeIn)
        acArr:addObject(delayTime1)
        acArr:addObject(fadeOut)
        local fadeSeq = CCSequence:create(acArr)
        local scaleBig = CCScaleTo:create(0.6,1.2,1.2)
        local delayTime2 = CCDelayTime:create(0.5)
        local scaleSmall = CCScaleTo:create(0.6,1,1)
        acArr = CCArray:create()
        acArr:addObject(scaleBig)
        acArr:addObject(delayTime2)
        acArr:addObject(scaleSmall)
        local scaleSeq = CCSequence:create(acArr)
        local spawn = CCSpawn:createWithTwoActions(fadeSeq,scaleSeq)
        enemySp:runAction(CCRepeatForever:create(spawn))
    end

    if i==1 and initFlag==true then
        self:focus(cityCfg.location[1],cityCfg.location[2])
    end

end

function greatRouteMapDialog:focus(x,y)
    if self.clayer then
        self.clayer:setPosition(-x*2+G_VisibleSizeWidth/2,-y*2+55+G_VisibleSizeHeight/2)
        self:checkBound()
    end
end

function greatRouteMapDialog:refresh()

    if self.stepPointLb then
        self.stepPointLb:setString(greatRouteVoApi:getActionPoint().." / "..greatRouteCfg.main.initialPoint)
    end

    if self.stepPointSp then
        self.stepPointSp:setPosition(self.stepPointLb:getPositionX()+self.stepPointLb:getContentSize().width+12,self.stepPointLb:getPositionY())
        if self.addAcPointItem then
           self.addAcPointItem:setPosition(self.stepPointSp:getPositionX()+self.stepPointSp:getContentSize().width*0.9+10,self.stepPointSp:getPositionY()) 
        end
    end
end

function greatRouteMapDialog:tick()
    self:refresh()
end

function greatRouteMapDialog:touchEvent(fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or self.firstOldPos~=nil then
            return 0
        end
        self.isMoved=false
        self.firstOldPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        return 1
    elseif fn=="moved" then
        if self.touchEnable==false then
            do return end
        end
        self.isMoved=true
        local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        local moveDisPos=ccpSub(curPos,self.firstOldPos)
        if (math.abs(moveDisPos.y)+math.abs(moveDisPos.x))<5 then
            self.isMoved=false
            do return end
        end
        self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x),(curPos.y-self.firstOldPos.y)*3)
        local tmpPos=ccpAdd(ccp(self.clayer:getPosition()),moveDisPos)
        self.clayer:setPosition(ccp(tmpPos.x,tmpPos.y))
        self:checkBound()
        self.firstOldPos=curPos
        self.isMoving=true
    elseif fn=="ended" then
        if self.touchEnable==false then
            do return end
        end
        self.firstOldPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        if self.isMoving==true then

            self.isMoving=false
            local tmpToPos=ccpAdd(ccp(self.clayer:getPosition()),self.autoMoveAddPos)
            tmpToPos=self:checkBound(tmpToPos)

            local ccmoveTo=CCMoveTo:create(0.15,ccp(tmpToPos.x,tmpToPos.y))
            local cceaseOut=CCEaseOut:create(ccmoveTo,3)
            self.clayer:runAction(cceaseOut)
        end
        self.firstOldPos = nil
    end
end

function greatRouteMapDialog:checkBound(pos)
    local tmpPos
    if pos==nil then
        tmpPos= ccp(self.clayer:getPosition())
    else
        tmpPos=pos
    end
    if tmpPos.x>0 then
        tmpPos.x=0
    elseif tmpPos.x<G_VisibleSizeWidth - self.mapSize.width then
        tmpPos.x=G_VisibleSizeWidth - self.mapSize.width
    end
    if tmpPos.y>=92 then
        tmpPos.y=92
    elseif tmpPos.y<G_VisibleSizeHeight-77-self.mapSize.height then
        tmpPos.y=G_VisibleSizeHeight-77-self.mapSize.height
    end
    if pos==nil then
        self.clayer:setPosition(tmpPos)
    else
        return tmpPos
    end
end

--设置对话框里的tableView
function greatRouteMapDialog:initTableView()
    self:initMap()
end

function greatRouteMapDialog:dispose()
    eventDispatcher:removeEventListener("greatRoute.map.refresh",self.refreshListener)
    base:removeFromNeedRefresh(self)
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil

    G_rp("public/allianceDomain/allianceDomainMiniMap")

    G_rp("boatImage/pressedPkg/accessoryNew/accessoryImage5")

    spriteController:removePlist("public/greatRoute/greatRouteLandImage.plist")
    spriteController:removeTexture("public/greatRoute/greatRouteLandImage.pvr.ccz")
end




