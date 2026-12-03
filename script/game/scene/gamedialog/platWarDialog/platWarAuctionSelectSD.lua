-- 平台战 竞拍 选择钻石数量
platWarAuctionSelectSD = smallDialog:new()
function platWarAuctionSelectSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 500
    nc.dialogHeight = 450
    
    return nc
end

function platWarAuctionSelectSD:init(layerNum, parent, sureCallBack, minNum, maxNum)
    
    self.layerNum = layerNum
    self.parent = parent
    
    local nowPrice = minNum
    -- 每次竞拍最低加价数
    local perPrice = platWarVoApi:getPlatWarCfg("increasePrice")
    if minNum <= 0 then
        minNum = platWarVoApi:getPlatWarCfg("initPrice")
    else
        minNum = minNum + perPrice
    end
    if maxNum < minNum then
        maxNum = minNum
    end
    
    local numBgPosY = self.dialogHeight / 2 + 20
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer = dialogBg
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 6)
    closeBtn:setPosition(ccp(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)
    
    local titleFontSize, titleFontColor = 26, ccc3(183, 247, 255)
    
    local titleLb = GetTTFLabel(getlocal("platWar_auction"), titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 25))
    dialogBg:addChild(titleLb)
    
    local topDescLb = GetTTFLabelWrap(getlocal("platWar_auctionName"), G_getLS(G_t4, 18), CCSizeMake(self.dialogWidth - 100, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    topDescLb:setAnchorPoint(ccp(0, 1))
    topDescLb:setPosition(25, self.dialogHeight - 55 - 20)
    dialogBg:addChild(topDescLb)
    
    local priceStatusLb = GetTTFLabel(getlocal("platWar_auctionStatus1",{""}), G_getLS(G_t4, 18))
    priceStatusLb:setAnchorPoint(ccp(0, 1))
    priceStatusLb:setPosition(topDescLb:getPositionX(), topDescLb:getPositionY() - topDescLb:getContentSize().height - 15)
    dialogBg:addChild(priceStatusLb)
    
    if nowPrice > 0 then
        local nowPriceSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        nowPriceSp:setAnchorPoint(ccp(0, 0.5))
        nowPriceSp:setPosition(priceStatusLb:getPositionX() + priceStatusLb:getContentSize().width + 5, priceStatusLb:getPositionY() - priceStatusLb:getContentSize().height / 2)
        dialogBg:addChild(nowPriceSp)
        
        local nowPriceLb = GetTTFLabel(nowPrice, G_t5)
        nowPriceLb:setAnchorPoint(ccp(0, 0.5))
        nowPriceLb:setPosition(nowPriceSp:getPositionX() + nowPriceSp:getContentSize().width * nowPriceSp:getScale() + 5, nowPriceSp:getPositionY())
        dialogBg:addChild(nowPriceLb)
    else
        local nowPriceLb = GetTTFLabel(getlocal("alliance_info_content"), G_t5)
        nowPriceLb:setAnchorPoint(ccp(0, 0.5))
        nowPriceLb:setPosition(priceStatusLb:getPositionX() + priceStatusLb:getContentSize().width + 5, priceStatusLb:getPositionY() - priceStatusLb:getContentSize().height / 2)
        dialogBg:addChild(nowPriceLb)
    end

    local numBgSp = CCSprite:createWithSpriteFrameName("TeamProduceTank_numBg.png")
    numBgSp:setAnchorPoint(ccp(0, 0.5))
    numBgSp:setPosition(self.dialogWidth / 2 - 25, numBgPosY)
    dialogBg:addChild(numBgSp, 1)

    local myPriceLb = GetTTFLabel(getlocal("platWar_myPrice",{""}), G_getLS(G_t5, 18))
    myPriceLb:setAnchorPoint(ccp(1, 0.5))
    myPriceLb:setPosition(numBgSp:getPositionX() - 5, numBgSp:getPositionY())
    dialogBg:addChild(myPriceLb)
    
    local selectNum = maxNum
    local selectNumLb = GetTTFLabel(FormatNumber(maxNum), G_t5)
    selectNumLb:setAnchorPoint(ccp(0.5, 0.5))
    selectNumLb:setPosition(getCenterPoint(numBgSp))
    numBgSp:addChild(selectNumLb)
    
    -- 滑动条
    local function sliderTouch(handler, object)
        local count = math.floor(object:getValue())
        selectNum = count
        selectNumLb:setString(count)
    end
    
    local spBg = CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png")
    local spPr = CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png")
    local slider = LuaCCControlSlider:create(spBg, spPr, spPr1, sliderTouch)
    slider:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    slider:setIsSallow(true)
    slider:setMinimumValue(minNum)
    slider:setMaximumValue(maxNum)
    slider:setValue(selectNum)
    slider:setPosition(self.dialogWidth / 2, numBgSp:getPositionY() - 85)
    slider:setScale(0.8)
    dialogBg:addChild(slider, 6)
    
    local function maxHandler()
        PlayEffect(audioCfg.mouseClick)
        if slider:getValue() < maxNum then
            local num = slider:getValue() + perPrice
            slider:setValue(num)
        end
    end
    local maxItem = GetButtonItem("newUI_moreBtn.png", "newUI_moreBtn_Down.png", "newUI_moreBtn_Down.png", maxHandler)
    maxItem:setAnchorPoint(ccp(0, 0.5))
    maxItem:setPosition(self.dialogWidth / 2 + 160, slider:getPositionY())
    
    local function minHandler()
        PlayEffect(audioCfg.mouseClick)
        if slider:getValue() > minNum then
            local num = slider:getValue() - perPrice
            slider:setValue(num)
        end
    end
    local minItem = GetButtonItem("newUI_lessBtn.png", "newUI_lessBtn_Down.png", "newUI_lessBtn_Down.png", minHandler)
    minItem:setAnchorPoint(ccp(1, 0.5))
    minItem:setPosition(self.dialogWidth / 2 - 160, slider:getPositionY())
    
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if sureCallBack then
            sureCallBack(selectNum)
        end
        self:close()
    end
    local sureItem = GetButtonItem("BtnCancleSmall.png", "BtnCancleSmall_Down.png", "BtnCancleSmall_Down.png", sureHandler, nil, getlocal("confirm"), 26)
    sureItem:setAnchorPoint(ccp(0.5, 0.5))
    sureItem:setPosition(self.dialogWidth / 2, 50)
    sureItem:setScale(0.75)
    
    local sureMenu = CCMenu:createWithItem(sureItem)
    sureMenu:addChild(maxItem)
    sureMenu:addChild(minItem)
    sureMenu:setPosition(0, 0)
    sureMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    dialogBg:addChild(sureMenu)
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
end

function platWarAuctionSelectSD:tick()
end

function platWarAuctionSelectSD:dispose()
    
    self = nil
end
