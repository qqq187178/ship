
-- 联合军演 欢迎界面
unionDrillHelloDialog=commonDialog:new()

function unionDrillHelloDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/unionDrill/unionDrillImage.plist")
    spriteController:addTexture("public/unionDrill/unionDrillImage.pvr.ccz")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/aliencampsite2.plist")
    spriteController:addTexture("public/aliencampsite2.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    return nc
end

function unionDrillHelloDialog:resetTab()

    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end

    self.panelLineBg:setVisible(false)

    self:initContent()
end

function unionDrillHelloDialog:initContent()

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
    local towerBg=CCSprite:create("public/unionDrill/unionDrill_hello.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    towerBg:setAnchorPoint(ccp(0.5,1))
    towerBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-83)
    local bgScaleY = G_is5x(G_VisibleSizeHeight/2,400)/towerBg:getContentSize().height
    towerBg:setScaleY(bgScaleY)
    self.contentBg:addChild(towerBg)

    local mainIconSp = CCSprite:createWithSpriteFrameName("unionDrill_icon.png")
    mainIconSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-G_is5x(300,230))
    self.contentBg:addChild(mainIconSp)

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {}
        for i=1,5 do
            local params = {}
            if i==3 then    
                table.insert(params,unionDrillCfg.main.rechallengeLimit)
            end
            table.insert(tabStr,getlocal("unionDrill_info"..i,params))
        end
        local titleStr=getlocal("shuoming")
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,titleStr,tabStr,nil,25)
    end
    local infoItem=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo)
    infoItem:setPosition(G_VisibleSizeWidth-50,G_VisibleSizeHeight-135)
    infoItem:setScale(1.1)

    local function gotoHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        unionDrillVoApi:checkShowListOrInfo(self.layerNum+1)
    end
    local gotoItem=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",gotoHandler,nil,getlocal("unionDrill_goto"),G_t8)
    gotoItem:setPosition(G_VisibleSizeWidth/4 + 10,65)

    local function raidHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        unionDrillVoApi:showRaidSmallDialog(self.layerNum + 1)
    end
    local raidItem=GetButtonItem("BigBtnGreen.png","BigBtnGreen_Down.png","BigBtnGreen_Down.png",raidHandler,nil,getlocal("elite_challenge_raid_btn"),G_t8)
    raidItem:setPosition(G_VisibleSizeWidth/4*3 - 10,65)

    local infoBtn=CCMenu:createWithItem(infoItem)
    infoBtn:addChild(gotoItem)
    infoBtn:addChild(raidItem)
    infoBtn:setPosition(0,0)
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.contentBg:addChild(infoBtn,2)

    local function taskHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        unionDrillVoApi:showTaskDialog(self.layerNum+1)
    end
    local taskItem=GetButtonItem6("tacLottery_btn2.png",taskHandler)
    taskItem:setPosition(100,towerBg:getPositionY()-towerBg:getContentSize().height*bgScaleY-10)
    infoBtn:addChild(taskItem)

    local taskBtnLb = GetTTFLabelWrap(getlocal("unionDrill_task"),G_getLS(22,16),CCSizeMake(taskItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    taskBtnLb:setAnchorPoint(ccp(0.5,0.5))
    taskBtnLb:setPosition(getCenterPoint(taskItem))
    taskItem:addChild(taskBtnLb)

    local function shopHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        unionDrillVoApi:showShopDialog(self.layerNum+1)
    end
    local shopItem=GetButtonItem6("tacLottery_btn2.png",shopHandler)
    shopItem:setPosition(G_VisibleSizeWidth-100,taskItem:getPositionY())
    infoBtn:addChild(shopItem)

    local taskBtnLb = GetTTFLabelWrap(getlocal("superEquipLimit_tab2"),G_getLS(22,16),CCSizeMake(shopItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    taskBtnLb:setAnchorPoint(ccp(0.5,0.5))
    taskBtnLb:setPosition(getCenterPoint(shopItem))
    shopItem:addChild(taskBtnLb)

    local descBg =LuaCCScale9Sprite:createWithSpriteFrameName("aliencampsite_titleBkg_v2.png",CCRect(181,31,1,1),function()end)
    descBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,250))
    descBg:setAnchorPoint(ccp(0.5,1))
    descBg:setPosition(G_VisibleSizeWidth/2,shopItem:getPositionY()-shopItem:getContentSize().height/2)
    self.contentBg:addChild(descBg)

    local descTitleLb = GetTTFLabelWrap(getlocal("serverWarLocal_desc_title"),G_t4,CCSizeMake(280,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descTitleLb:setAnchorPoint(ccp(0.5,1))
    descTitleLb:setPosition(descBg:getContentSize().width/2,descBg:getContentSize().height-15)
    descBg:addChild(descTitleLb)

    local descLb = GetTTFLabelWrap(getlocal("unionDrill_desc"),G_getLS(22,18),CCSizeMake(G_VisibleSizeWidth-190,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5,1))
    descLb:setPosition(descTitleLb:getPositionX(),descTitleLb:getPositionY()-descTitleLb:getContentSize().height-25)
    descBg:addChild(descLb)

    local openDateLb = GetTTFLabelWrap(unionDrillVoApi:getOpenDateStr(),G_t5,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    openDateLb:setAnchorPoint(ccp(0.5,1))
    openDateLb:setPosition(descBg:getPositionX(),descBg:getPositionY()-descBg:getContentSize().height-35)
    self.contentBg:addChild(openDateLb)
end

function unionDrillHelloDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/unionDrill/unionDrillImage.plist")
    spriteController:removeTexture("public/unionDrill/unionDrillImage.pvr.ccz")

    spriteController:removePlist("public/aliencampsite2.plist")
    spriteController:removeTexture("public/aliencampsite2.png")

    spriteController:removeTexture("public/unionDrill/unionDrill_hello.jpg")
end
