acXpzpTab2 = commonDialog:new()

function acXpzpTab2:new(gotoHandler)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    self.gotoHandler = gotoHandler
    return nc
end

function acXpzpTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent

    self:initTableView()
    return self.bgLayer
end
function acXpzpTab2:updateUI()
    local acVo = acXpzpVoApi:getAcVo()

    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    timerSprite:setPercentage(acVo.gems / acVo.rechargeNum * 100)
    timerLabel:setString(acVo.gems.. "/" ..acVo.rechargeNum)

    self.timesLb:setString(getlocal("activity_xpzp_tab2_times", {acVo.buyLimit - acVo.buynum, acVo.buyLimit}))
    if(acVo.buyLimit - acVo.buynum<1)then
        self.timesLb:setColor(G_notOwnedColor)
    else
        self.timesLb:setColor(G_textColor)
    end

    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acXpzpTab2:initTableView()
    local yScreenPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yScreenPosOffset = 1136 - 960
    end

    local function bgClick(...)
    end
    local backSprite = CCSprite:createWithSpriteFrameName("acXpzp_upBg.png")
    -- backSprite:setContentSize(CCSizeMake(590, 130))
    backSprite:setAnchorPoint(ccp(0.5, 1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 160))
    self.bgLayer:addChild(backSprite)

    local acVo = acXpzpVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, 65), getlocal("activity_xpzp_tab2_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - 275))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    -------------------------------------------------------------------
    local blackBg = CCSprite:createWithSpriteFrameName("acXpzp_black.jpg")
    blackBg:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(blackBg,-1)
    blackBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight-160))
    blackBg:setScaleX(640/blackBg:getContentSize().width)
    blackBg:setScaleY((G_VisibleSizeHeight)/blackBg:getContentSize().height)

    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bg = CCSprite:createWithSpriteFrameName("acXpzp_tab2_bg.png")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 300 - yScreenPosOffset / 2)
    -- bg:setScaleY((550 + yPosOffset) / bg:getContentSize().height)
    self.bgLayer:addChild(bg, -1)

    local yPosOffset = 15+yScreenPosOffset/2

    local midDescLb = GetTTFLabelWrap(getlocal("activity_xpzp_tab2_mid_desc"), G_t5,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    midDescLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(midDescLb)
    midDescLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 340-yPosOffset))

    local goldSp = CCSprite:createWithSpriteFrameName("acXpzp_gold.png")
    goldSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(goldSp)
    goldSp:setPosition(ccp(145,  G_VisibleSizeHeight-380-yPosOffset))
    goldSp:setScale(0.7)

    AddProgramTimer(self.bgLayer, ccp(G_VisibleSizeWidth / 2+30, G_VisibleSizeHeight - 380-yPosOffset), 101, 102, "nil", "acXpzp_bar2.png", "acXpzp_bar1.png", 103)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(103), "CCProgressTimer")
    timerSprite:setPercentage(acVo.gems / acVo.rechargeNum * 100)
    -- timerSprite:setScaleX(timerSpriteBg:getContentSize().width / timerSprite:getContentSize().width)
    timerLabel:setString(acVo.gems.. "/" ..acVo.rechargeNum)

    local function touch(tag, object)
        G_closeAllCommonDialog()
        vipVoApi:showRechargeDialog(self.layerNum + 1)
    end
    local payBtn = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall_Down.png", touch, nil, getlocal("recharge"), 25, 0)
    payBtn:setAnchorPoint(ccp(0.5, 0.5))
    payBtn:setScale(0.8)
    local payMenu = CCMenu:createWithItem(payBtn)
    payMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    payMenu:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 440-yPosOffset))
    self.bgLayer:addChild(payMenu)
    -------------------------------------------------------------------

    local originPriceDescLb = GetTTFLabel(getlocal("activity_xpzp_tab2_origin_price"), G_t5)
    originPriceDescLb:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(originPriceDescLb)
    originPriceDescLb:setPosition(ccp(290, G_VisibleSizeHeight-710-yPosOffset))

    local originGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    originGemsSp:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(originGemsSp)
    originGemsSp:setPosition(ccp(290,  G_VisibleSizeHeight-710-yPosOffset))

    local originPriceLb = GetTTFLabel(acVo.price, G_t5)
    originPriceLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(originPriceLb)
    originPriceLb:setPosition(ccp(322,  G_VisibleSizeHeight-710-yPosOffset))

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
    spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local lineSp =CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
    lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setPosition(ccp(G_VisibleSizeWidth/2-15,G_VisibleSizeHeight-710-yPosOffset))
    self.bgLayer:addChild(lineSp,2)
    lineSp:setColor(G_ColorRed)
    lineSp:setScaleX((originPriceDescLb:getContentSize().width+10+originGemsSp:getContentSize().width+10+originPriceLb:getContentSize().width)/lineSp:getContentSize().width)
    -------------------------------------------------------------------
    local newPriceDescLb = GetTTFLabel(getlocal("activity_xpzp_tab2_new_price"), G_t5)
    newPriceDescLb:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(newPriceDescLb)
    newPriceDescLb:setPosition(ccp(290, G_VisibleSizeHeight-745-yPosOffset))
    
    local newGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    newGemsSp:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(newGemsSp)
    newGemsSp:setPosition(ccp(290, G_VisibleSizeHeight-745-yPosOffset))

    local newPriceLb = GetTTFLabel(acVo.value, 30)
    newPriceLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(newPriceLb)
    newPriceLb:setColor(G_PropertyColor23)
    newPriceLb:setPosition(ccp(322, G_VisibleSizeHeight-745-yPosOffset))

    local newPriceDesc2Lb = GetTTFLabel(getlocal("activity_xpzp_tab2_new_price2"), G_t5)
    newPriceDesc2Lb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(newPriceDesc2Lb)
    newPriceDesc2Lb:setPosition(ccp(390, G_VisibleSizeHeight-745-yPosOffset))
    -------------------------------------------------------------------
    local itemSp = G_getItemIcon(FormatItem(acVo.buyItem)[1], 140, true, self.layerNum + 1)
    itemSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(itemSp)
    itemSp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 595-yScreenPosOffset/2))
    itemSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)

    local timesLb = GetTTFLabel(getlocal("activity_xpzp_tab2_times", {acVo.buyLimit - acVo.buynum, acVo.buyLimit}), G_t5)
    timesLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(timesLb)
    timesLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight-790-yPosOffset))
    self.timesLb = timesLb

    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        local pid = "p"..FormatItem(acVo.buyItem)[1].id
        local prop2 = propCfg[pid]
        local buyNum = 1
        local activeName = "xpzp"

        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end

        -- 是否有权限购买
        if(acVo.gems < acVo.rechargeNum)then
            local num = acVo.rechargeNum - acVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("activity_xpzp_tab2_gems_not_enough", {num}), nil, self.layerNum + 1)
            return
        end

        -- 是否有存货
        if(acVo.buynum >= acVo.buyLimit)then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_xpzp_tab2_prop_not_enough"), 28)
            return
        end

        -- 钻石是否够用
        if playerVo.gems < acVo.value then
            local num = acVo.value - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {acVo.value, playerVo.gems, num}), nil, self.layerNum + 1)
            return
        end

        local function callbackBuyprop(fn, data)
            local ret, sData = base:checkServerData(data)
            print_r(sData, "xpzp_callbackBuyprop")
            if ret == true then
                acXpzpVoApi:daDian(4)
                --统计购买物品
                statisticsHelper:buyItem(pid, prop2.gemCost, buyNum, prop2.gemCost)
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("buyPropPrompt", {getlocal(prop2.name)}), 28)
                acVo.buynum = acVo.buynum + buyNum
                self:updateUI()
            end
        end
        socketHelper:buyProc(FormatItem(acVo.buyItem)[1].id, callbackBuyprop, buyNum, activeName)
    end
    local buyBtn = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", touch, nil, getlocal("buy"), 25, 0)
    buyBtn:setAnchorPoint(ccp(0.5, 0.5))
    buyBtn:setScale(0.8)
    local buyMenu = CCMenu:createWithItem(buyBtn)
    buyMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    buyMenu:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight-835-yPosOffset))
    self.bgLayer:addChild(buyMenu)

    self:updateUI()
end

function acXpzpTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
