
-- 巅峰竞技场 欢迎界面
peakArenaHelloDialog=commonDialog:new()

function peakArenaHelloDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/acTthq/acTthqImage.plist")
    spriteController:addTexture("public/acTthq/acTthqImage.pvr.ccz")

    spriteController:addPlist("public/peakArena/peakArenaImage.plist")
    spriteController:addTexture("public/peakArena/peakArenaImage.pvr.ccz")
    return nc
end

function peakArenaHelloDialog:resetTab()

    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end

    self.panelLineBg:setVisible(false)

    self:initContent()
end

function peakArenaHelloDialog:initContent()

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
    local towerBg=CCSprite:create("public/peakArena/peakArenaHello.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    towerBg:setAnchorPoint(ccp(0.5,1))
    towerBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-84)
    self.contentBg:addChild(towerBg,1)

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function showServerList()
            peakArenaVoApi:showIntroduceDialog(self.layerNum+1)
        end
        peakArenaVoApi:requestServerListData(showServerList)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,11)
    infoItem:setPosition(G_VisibleSizeWidth-65,G_VisibleSizeHeight-145)

    local btnPosX = G_getIconSequencePosx(2,G_VisibleSizeWidth/4,G_VisibleSizeWidth/2,4)

    local function operatorHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag==101 then
            peakArenaVoApi:showArenaDialog(self.layerNum+1)
        elseif tag==102 then
            peakArenaVoApi:showPopularyDialog(self.layerNum+1)
        elseif tag==103 then
            peakArenaVoApi:showRankDialog(self.layerNum+1)
        elseif tag==104 then
            peakArenaVoApi:showShopDialog(self.layerNum+1)
        end
    end
    local arenaItem=GetButtonItem6("peakArena_funcBtn1.png",operatorHandler,getlocal("peakArena_arenaBtn"),G_getLS(23,18),nil,150,1)
    arenaItem:setAnchorPoint(ccp(0.5,0))
    arenaItem:setPosition(btnPosX[1],G_is5x(80,50))

    local popularItem=GetButtonItem6("peakArena_funcBtn2.png",operatorHandler,getlocal("peakArena_popularBtn"),G_getLS(23,18),nil,150,1)
    popularItem:setAnchorPoint(ccp(0.5,0))
    popularItem:setPosition(btnPosX[2],arenaItem:getPositionY())

    local rankItem=GetButtonItem6("peakArena_funcBtn3.png",operatorHandler,getlocal("mainRank"),G_getLS(23,18),nil,150,1)
    rankItem:setAnchorPoint(ccp(0.5,0))
    rankItem:setPosition(btnPosX[3],arenaItem:getPositionY())

    local shopItem=GetButtonItem6("peakArena_funcBtn4.png",operatorHandler,getlocal("market"),G_getLS(23,18),nil,150,1)
    shopItem:setAnchorPoint(ccp(0.5,0))
    shopItem:setPosition(btnPosX[4],arenaItem:getPositionY())
    
    local operatorBtn=CCMenu:createWithItem(infoItem)
    operatorBtn:addChild(arenaItem)
    operatorBtn:addChild(popularItem)
    operatorBtn:addChild(rankItem)
    operatorBtn:addChild(shopItem)
    operatorBtn:setPosition(0,0)
    operatorBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.contentBg:addChild(operatorBtn,2)

    arenaItem:setTag(101)
    popularItem:setTag(102)
    rankItem:setTag(103)
    shopItem:setTag(104)

    local posY = towerBg:getPositionY()-towerBg:getContentSize().height

    local centerInfoBg = LuaCCScale9Sprite:createWithSpriteFrameName("acTthq_highCell.png",CCRect(178, 66, 2, 2),function()end)
    centerInfoBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,posY-arenaItem:getPositionY()-arenaItem:getContentSize().height-40))
    centerInfoBg:setAnchorPoint(ccp(0.5,1))
    centerInfoBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.bgLayer:addChild(centerInfoBg,1)

    self.centerTitleLb = GetTTFLabelWrap("",G_getLS(20,16),CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.centerTitleLb:setAnchorPoint(ccp(0.5,0.5))
    self.centerTitleLb:setPosition(centerInfoBg:getContentSize().width/2,centerInfoBg:getContentSize().height-16)
    centerInfoBg:addChild(self.centerTitleLb)

    G_addLabelView(centerInfoBg, self.layerNum, ccp(35,30), CCSizeMake(centerInfoBg:getContentSize().width-50,centerInfoBg:getContentSize().height-70), getlocal("peakArena_helloCenterDesc",{peakArenaCfg.main.unlocklevel}), {fontsize=G_getLS(23,20)})

    base:addNeedRefresh(self)
end

function peakArenaHelloDialog:tick()
    if self.centerTitleLb then
        local peakStatus,statusLeftTime,statusStr = peakArenaVoApi:getStatusAndLeftTime()
        if peakStatus<100 then
            self.centerTitleLb:setString(statusStr.." "..GetTimeStrForFleetSlot(statusLeftTime))
        else
            self.centerTitleLb:setString(getlocal("serverwarteam_all_end"))
        end
    end
end

function peakArenaHelloDialog:dispose()
    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/peakArena/peakArenaImage.plist")
    spriteController:removeTexture("public/peakArena/peakArenaImage.pvr.ccz")

    spriteController:removePlist("public/acTthq/acTthqImage.plist")
    spriteController:removeTexture("public/acTthq/acTthqImage.pvr.ccz")

    spriteController:removeTexture("public/peakArena/peakArenaHelloBg.jpg")
end
