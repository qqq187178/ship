acTyczsdTab1 = commonDialog:new()

function acTyczsdTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.page = 1
    
    return nc
end

function acTyczsdTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    local acVo = acTyczsdVoApi:getAcVo()
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acTyczsdTab1:initView()
    local acVo = acTyczsdVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local xxBkg = CCSprite:create("public/acAnniversary_Bigbg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    xxBkg:setAnchorPoint(ccp(0.5, 1))
    -- xxBkg:setScaleY((G_VisibleSizeHeight - 82) / xxBkg:getContentSize().height)
    xxBkg:setPosition(ccp(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight - 160))
    self.bgLayer:addChild(xxBkg, -1)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bottomBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bottomBg:setAnchorPoint(ccp(0.5, 0))
    bottomBg:setPosition(ccp(G_VisibleSizeWidth/ 2, 12))
    self.bgLayer:addChild(bottomBg)
    
    local function bgClick(...)
    end
    local backSprite = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    backSprite:setScaleY(120 / backSprite:getContentSize().height)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acTyczsdVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t23)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_tyczsd_tab1_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    
    -- local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 1, 1), function () end)
    -- backSprie:setAnchorPoint(ccp(0.5, 1))
    -- backSprie:setContentSize(CCSizeMake(598, 630))
    -- backSprie:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 305 - yPosOffset / 2))
    -- self.bgLayer:addChild(backSprie)
    
    local listBg = CCSprite:createWithSpriteFrameName("acFightRank_header.png")
    listBg:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(listBg)
    listBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 350 - yPosOffset / 4))
    
    local midLb = GetTTFLabelWrap(getlocal("activity_tyczsd_tab1_mid_title"), G_getLS(G_t21,18),CCSize(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    midLb:setAnchorPoint(ccp(0.5, 0.5))
    midLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 350 - yPosOffset / 4))
    self.bgLayer:addChild(midLb)
    
    local desc1Lb = GetTTFLabel(getlocal("activity_tyczsd_bottom_desc1", {acVo.rechargeNum}), G_t5)
    desc1Lb:setAnchorPoint(ccp(0.5, 0.5))
    desc1Lb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 460 - yPosOffset / 4))
    self.bgLayer:addChild(desc1Lb)
    
    AddProgramTimer(self.bgLayer, ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 685 - yPosOffset / 4), 101, 102, acVo.gems % acVo.rechargeNum .. "/" .. acVo.rechargeNum, "acPjdhk_bar2.png", "acPjdhk_bar1.png", 103)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(103), "CCProgressTimer")
    timerSprite:setPercentage(acVo.gems % acVo.rechargeNum / acVo.rechargeNum * 100)
    timerSprite:setScaleX(330 / timerSprite:getContentSize().width)
    timerSprite:setScaleY(25 / timerSprite:getContentSize().height)
    timerSpriteBg:setScaleX(330 / timerSpriteBg:getContentSize().width)
    timerSpriteBg:setScaleY(25 / timerSpriteBg:getContentSize().height)
    timerLabel:setScaleX(1 / (330 / timerSprite:getContentSize().width))
    timerLabel:setScaleY(1 / (25 / timerSprite:getContentSize().height))
    
    local bkg_top = LuaCCScale9Sprite:createWithSpriteFrameName("acJhxg_bkg1.png", CCRect(15, 20, 1, 10), function()end)
    bkg_top:setContentSize(CCSizeMake(590, 290))
    bkg_top:setAnchorPoint(ccp(0.5, 1))
    bkg_top:setPosition(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight - 430- yPosOffset / 4)
    self.bgLayer:addChild(bkg_top, -1)
    
    local itemBg = CCSprite:createWithSpriteFrameName("Icon_BG.png")
    itemBg:setAnchorPoint(ccp(0.5, 0.5))
    itemBg:setScale(120 / itemBg:getContentSize().width)
    self.bgLayer:addChild(itemBg)
    itemBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 580 - yPosOffset / 4))
    
    local itemIcon = CCSprite:createWithSpriteFrameName("acTyczsd_money.png")
    itemIcon:setAnchorPoint(ccp(0.5, 0.5))
    itemIcon:setScale(120 / itemIcon:getContentSize().width)
    self.bgLayer:addChild(itemIcon)
    itemIcon:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 580 - yPosOffset / 4))
    
    local desc2Lb = GetTTFLabel(getlocal("activity_tyczsd_bottom_desc2"), 18)
    desc2Lb:setAnchorPoint(ccp(0.5, 0.5))
    desc2Lb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 765 - yPosOffset / 4))
    self.bgLayer:addChild(desc2Lb)
    desc2Lb:setColor(ccc3(99, 156, 165))
    
    local desc3Lb = GetTTFLabel(getlocal("activity_tyczsd_bottom_desc3", {acVo.sq}), G_t18)
    desc3Lb:setAnchorPoint(ccp(0.5, 0.5))
    desc3Lb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 790 - yPosOffset / 4))
    self.bgLayer:addChild(desc3Lb)
    self.desc3Lb = desc3Lb
    
    local function goHandler(tag, object)
        PlayEffect(audioCfg.mouseClick)
        G_goToDialog("gb", self.layerNum + 1, true)
    end
    
    local goBtn = GetButtonItem("acTyczsd_btn1.png", "acTyczsd_btn2.png", "acTyczsd_btn1.png", goHandler, 1, getlocal("ac_anniversary2_btn_gocharge"), 25)
    goBtn:setAnchorPoint(ccp(0.5, 0))
    local goMenu = CCMenu:createWithItem(goBtn);
    goMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2);
    goMenu:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 890 - yPosOffset / 4))
    self.bgLayer:addChild(goMenu)
end

function acTyczsdTab1:updateUI()
    local acVo = acTyczsdVoApi:getAcVo()
    self.desc3Lb:setString(getlocal("activity_tyczsd_bottom_desc3", {acVo.sq}))
end

function acTyczsdTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
