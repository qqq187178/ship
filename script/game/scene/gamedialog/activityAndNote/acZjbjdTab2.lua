acZjbjdTab2 = {}
function acZjbjdTab2:new(callFun)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.gboxSp = {}
    self.boxSp = {}
    self.boxSign = {}
    self.lightSp = {}
    self.lightSp1 = {}
    
    self.award = {}
    
    self.callFun = callFun
    return nc;
end

function acZjbjdTab2:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acZjbjdTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self.isToday = acZjbjdVoApi:isToday()
    self:initTableView()
    return self.bgLayer
end

function acZjbjdTab2:initTableView()
    self:initTitle()
end

function acZjbjdTab2:initTitle()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bg = CCSprite:create("public/acFlyskill_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 170)--- yPosOffset / 2)-- - yPosOffset / 2)
    bg:setScaleY((G_VisibleSizeHeight - 170 - 20) / bg:getContentSize().height)
    self.bgLayer:addChild(bg, -1)
    
    local function touchDialog()
        if(next(self.award) ~= nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")
            
            G_showRewardTip(self.award, true)
            self.btnItem:setEnabled(true)
            self.btnItem1:setEnabled(true)
            self:updateUI()
            self.award = {}
            
            local sp = tolua.cast(self.bgLayer:getChildByTag(50000), "CCSprite")
            if(sp)then
                sp:removeFromParentAndCleanup(true)
            end
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
    local rect = CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setIsSallow(false) -- 点击事件透下去
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg, 10)
    
    local function bgClick(...)
    end
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("acZjbjd_mid_bg.png", CCRect(2, 2, 6, 6), function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 50, self:getYPos(80, 108)))
    backSprie:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 145 - 20))
    backSprie:setAnchorPoint(ccp(0.5, 1))
    backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.bgLayer:addChild(backSprie)
    
    local acVo = acZjbjdVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel")..timeStr, G_t23)
    messageLabel:setAnchorPoint(ccp(0.5, 0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(160, 173) - 20))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setFontSize(20)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(520, self:getYPos(45, 55)), getlocal("activity_zjbjd_tab2_desc", {acVo.tokenPro}), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60, G_VisibleSizeHeight - self:getYPos(220, 245) - 20))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(18)
    
    local function touch(tag, object)
        local sd = smallDialog:new()
        local tabStr = {" ", getlocal("activity_zjbjd_tab1_notice4"), " ", getlocal("activity_zjbjd_tab1_notice3", {acVo.tokenPro}), " ", getlocal("activity_zjbjd_tab1_notice2"), " ", getlocal("activity_zjbjd_tab1_notice1"), " "}
        if base.harmonyversion == 1 then
            tabStr = {" ", getlocal("activity_zjbjd_tab1_notice5"), " ", getlocal("activity_zjbjd_tab1_notice4"), " ", getlocal("activity_zjbjd_tab1_notice3", {acVo.tokenPro}), " ", getlocal("activity_zjbjd_tab1_notice2"), " ", getlocal("activity_zjbjd_tab1_notice1"), " "}
        end
        local dialogLayer = sd:init("TankInforPanel.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 25, nil, nil, nil, true)
        sceneGame:addChild(dialogLayer, self.layerNum + 1)
        dialogLayer:setPosition(ccp(0, 0))
    end
    local menuItemDesc = GetButtonItem("ac_common_info.png", "ac_common_info_down.png", "ac_common_info_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - 173 - 20))
    self.bgLayer:addChild(menuDesc, 1)
    
    -----------------------------------------------------------------------------------
    local barBg = CCSprite:createWithSpriteFrameName("acZjbjd_bar_bg.png")
    barBg:setPosition(25, G_VisibleSizeHeight - self:getYPos(225, 265) - 20)
    barBg:setAnchorPoint(ccp(0, 1))
    self.bgLayer:addChild(barBg)
    
    local leftGemsSp = CCSprite:createWithSpriteFrameName("acZjbjd_zjbjd_pz2.png")
    leftGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(leftGemsSp)
    leftGemsSp:setPosition(ccp(73, G_VisibleSizeHeight - self:getYPos(240, 280) - 20))
    leftGemsSp:setScale(40 / leftGemsSp:getContentSize().width)
    
    local leftCostLb = GetTTFLabel("x"..acVo.tokenPro, 22)
    leftCostLb:setAnchorPoint(ccp(0, 0.5))
    leftCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(leftCostLb)
    leftCostLb:setPosition(ccp(73, G_VisibleSizeHeight - self:getYPos(240, 280) - 20))
    
    local rightGemsSp = CCSprite:createWithSpriteFrameName("acZjbjd_zjbjd_pz1.png")
    rightGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(rightGemsSp)
    rightGemsSp:setPosition(ccp(200, G_VisibleSizeHeight - self:getYPos(240, 280) - 20))
    rightGemsSp:setScale(40 / rightGemsSp:getContentSize().width)
    
    local rightCostLb = GetTTFLabel("x1", 22)
    rightCostLb:setAnchorPoint(ccp(0, 0.5))
    rightCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(rightCostLb)
    rightCostLb:setPosition(ccp(200, G_VisibleSizeHeight - self:getYPos(240, 280) - 20))
    
    local arrowSp = CCSprite:createWithSpriteFrameName("acZjbjd_arrow.png")
    arrowSp:setPosition(130, G_VisibleSizeHeight - self:getYPos(240, 280) - 20)
    arrowSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(arrowSp)
    
    -----------------------------------------------------------------------------------
    local midBg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnni_commonBg.png", CCRect(24, 24, 54, 4), function()end)
    midBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self:getYPos(92, 115)))
    midBg:setAnchorPoint(ccp(0.5, 1))
    midBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(253, 298) - 20))
    midBg:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    midBg:setIsSallow(true)
    self.bgLayer:addChild(midBg)
    
    local pz1NumLb = GetTTFLabel(getlocal("activity_zjbjd_item_num1", {acVo.zjbjd_pz1}), 22)
    pz1NumLb:setAnchorPoint(ccp(0, 0.5))
    pz1NumLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(pz1NumLb)
    self.pz1NumLb = pz1NumLb
    pz1NumLb:setPosition(ccp(G_VisibleSizeWidth / 2 - 100, G_VisibleSizeHeight - self:getYPos(283, 336) - 20))
    pz1NumLb:setFontSize(18)
    
    local pz1IconSp = CCSprite:createWithSpriteFrameName("acZjbjd_zjbjd_pz1.png")
    pz1IconSp:setPosition(G_VisibleSizeWidth / 2 - 100 + pz1NumLb:getContentSize().width + 20, G_VisibleSizeHeight - self:getYPos(283, 336) - 20)
    pz1IconSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(pz1IconSp)
    self.pz1IconSp = pz1IconSp
    pz1IconSp:setScale(40 / pz1IconSp:getContentSize().width)
    
    local pz2NumLb = GetTTFLabel(getlocal("activity_zjbjd_item_num2", {acVo.zjbjd_pz2}), 22)
    pz2NumLb:setAnchorPoint(ccp(0, 0.5))
    pz2NumLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(pz2NumLb)
    self.pz2NumLb = pz2NumLb
    pz2NumLb:setPosition(ccp(G_VisibleSizeWidth / 2 - 100, G_VisibleSizeHeight - self:getYPos(318, 372) - 20))
    pz2NumLb:setFontSize(18)
    
    local pz2IconSp = CCSprite:createWithSpriteFrameName("acZjbjd_zjbjd_pz2.png")
    pz2IconSp:setPosition(G_VisibleSizeWidth / 2 - 100 + pz2NumLb:getContentSize().width + 20, G_VisibleSizeHeight - self:getYPos(318, 372) - 20)
    pz2IconSp:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(pz2IconSp)
    self.pz2IconSp = pz2IconSp
    pz2IconSp:setScale(40 / pz2IconSp:getContentSize().width)
    
    local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(G_VisibleSizeWidth - 92, G_VisibleSizeHeight - self:getYPos(274, 326) - 20))
    
    local oneCostLb = GetTTFLabel(acVo.cost, 22)
    oneCostLb:setAnchorPoint(ccp(0, 0.5))
    oneCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(G_VisibleSizeWidth - 92, G_VisibleSizeHeight - self:getYPos(274, 326) - 20))
    
    local function btnCallback(...)
        PlayEffect(audioCfg.mouseClick)
        
        if acVo.zjbjd_pz2 < acVo.tokenPro then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notEnoughNow"), 30)
            do return end
        end
        
        local function getRewardCallback(fn, serverdata)
            local ret, sData = base:checkServerData(serverdata)
            print_r(sData, "zjbjd_compose")
            if ret == true then
                acVo:updateSpecialData(sData.data.zjbjd)
                FormatItem2(sData.data.zjbjd.reward, true, true)
                playerVoApi:setGems(playerVoApi:getGems() - acVo.cost)
                acZjbjdVoApi:daDian(#acVo.task * 2 + #acVo.gift * 2 + 1)
                self:updateUI()
            end
        end
        socketHelper:zjbjd_compose(1, getRewardCallback)
    end
    local btnItem = GetButtonItem("acZjbjd_btn1.png", "acZjbjd_btn2.png", "acZjbjd_btn1.png", btnCallback, nil, getlocal("alienWeapon_compose"), G_getLS(22,16))
    btnItem:setScaleX(110 / btnItem:getContentSize().width)
    btnItem:setScaleY(44 / btnItem:getContentSize().height)
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(G_VisibleSizeWidth - 92, G_VisibleSizeHeight - self:getYPos(311, 364) - 20))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu)
    -----------------------------------------------------------------------------------
    local midBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("acZjbjd_mid_bg.png", CCRect(2, 2, 6, 6), function () end)
    midBg1:setContentSize(CCSizeMake(G_VisibleSizeWidth - 50, self:getYPos(175, 228)))
    midBg1:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(344, 418) - 20))
    midBg1:setAnchorPoint(ccp(0.5, 1))
    midBg1:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.bgLayer:addChild(midBg1)
    
    local giftDescLabel = GetTTFLabelWrap(getlocal("activity_zjbjd_mid_desc"), G_getLS(G_t28,18), CCSizeMake(580, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    giftDescLabel:setAnchorPoint(ccp(0.5, 0.5))
    giftDescLabel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(500, 605) - 20))
    self.bgLayer:addChild(giftDescLabel)
    -- giftDescLabel:setColor(ccc3(255, 255, 255))
    giftDescLabel:setFontSize(18)
    
    local giftTimesLabel = GetTTFLabel(getlocal("activity_zjbjd_use_times"), G_t23)
    giftTimesLabel:setAnchorPoint(ccp(0, 0.5))
    giftTimesLabel:setPosition(ccp(30, G_VisibleSizeHeight - self:getYPos(371, 463) - 20))
    self.bgLayer:addChild(giftTimesLabel)
    -- giftTimesLabel:setColor(ccc3(255, 255, 255))
    
    -- local timesLabel = GetTTFLabel(acVo.cn, G_t23)
    -- timesLabel:setAnchorPoint(ccp(0, 0.5))
    -- timesLabel:setPosition(ccp(150, G_VisibleSizeHeight - 371 - 20))
    -- self.bgLayer:addChild(timesLabel)
    -- -- timesLabel:setColor(ccc3(135, 151, 176))
    local timesLabel = GetBMLabel(acVo.cn, G_GoldFontSrc2, 25)
    timesLabel:setAnchorPoint(ccp(0, 0.5))
    timesLabel:setScale(30 / timesLabel:getContentSize().height)
    timesLabel:setPosition(ccp(giftTimesLabel:getPositionX()+giftTimesLabel:getContentSize().width, G_VisibleSizeHeight - self:getYPos(371, 460) - 20 - 5))
    self.bgLayer:addChild(timesLabel)
    self.timesLabel = timesLabel
    
    AddProgramTimer(self.bgLayer, ccp(G_VisibleSizeWidth / 2 - 10, G_VisibleSizeHeight - self:getYPos(428, 531) - 20), 101, 102, nil, "acGqlh_bar2.png", "acGqlh_bar1.png", 103)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    -- timerLabel:setFontSize(12)
    -- timerLabel:setColor(G_ColorWhite)
    timerSprite:setPercentage(acVo.cn / acVo.gift[#acVo.gift].needPz * 100)
    -- timerSprite:setScaleX(570/timerSprite:getContentSize().width)
    
    local function boxClickHandler(object, name, tag)
        local idx = tag - 1000
        local function getBoxReward()
            local function gqlhRewardCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                print_r(sData, "zjbjd_gift")
                if ret == true then
                    acVo:updateSpecialData(sData.data.zjbjd)
                    FormatItem2(sData.data.zjbjd.reward, true, true)
                    acZjbjdVoApi:daDian(#acVo.task * 2 + #acVo.gift + idx)
                    self:updateUI()
                end
            end
            socketHelper:zjbjd_gift(tag - 1000, gqlhRewardCallback)
        end
        
        if(acVo.cn >= acVo.gift[idx].needPz and acVo.exlog[idx] == 0)then
            G_showReward(acVo.gift[tag - 1000].reward, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("activity_zjbjd_reward_title", {acVo.gift[idx].needPz}), getlocal("alliance_rewardlist_pro"), getlocal("ac_Gqlh_reward_title"), getBoxReward)
        else
            acZjbjdVoApi:daDian(#acVo.task * 2 + idx)
            G_showReward(acVo.gift[tag - 1000].reward, self.layerNum + 1, CCSizeMake(600, 550), _, getlocal("activity_zjbjd_reward_title", {acVo.gift[idx].needPz}), getlocal("alliance_rewardlist_pro"))
        end
    end
    -- print_r(acVo.gift)
    local scale = {1, 0.9, 0.88, 0.85, 1}
    for i = 1, #acVo.gift do
        local gboxSp = GraySprite:createWithSpriteFrameName("daily_active_box_"..i..".png")
        gboxSp:setPosition(ccp(120 + (i - 1) * 112 - 10, G_VisibleSizeHeight - self:getYPos(420, 523) - 20))
        self.bgLayer:addChild(gboxSp, 2)
        self.gboxSp[i] = gboxSp
        gboxSp:setScale(scale[i])
        
        local boxSp = LuaCCSprite:createWithSpriteFrameName("daily_active_box_"..i..".png", boxClickHandler)
        boxSp:setTag(1000 + i)
        boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        boxSp:setPosition(ccp(120 + (i - 1) * 112 - 10, G_VisibleSizeHeight - self:getYPos(420, 523) - 20))
        self.bgLayer:addChild(boxSp, 2)
        self.boxSp[i] = boxSp
        boxSp:setScale(scale[i])
        
        local boxSign = CCSprite:createWithSpriteFrameName("acGqlh_sign.png")
        boxSign:setAnchorPoint(ccp(1, 0))
        boxSign:setPosition(ccp(160 + (i - 1) * 112 - 10, G_VisibleSizeHeight - self:getYPos(451, 563) - 20))
        self.bgLayer:addChild(boxSign, 2)
        boxSign:setVisible(false)
        self.boxSign[i] = boxSign
        
        -- local numBg = CCSprite:createWithSpriteFrameName("acGqlh_numBg.png")
        -- numBg:setAnchorPoint(ccp(0.5, 1))
        -- numBg:setPosition(ccp(120 + (i - 1) * 112 - 10, G_VisibleSizeHeight -449 -20))
        -- self.bgLayer:addChild(numBg, 2)
        
        -- local numLb = GetTTFLabel(acVo.gift[i].needPz, G_t23)
        -- numLb:setAnchorPoint(ccp(0.5, 1))
        -- numLb:setPosition(ccp(120 + (i - 1) * 112 - 10, G_VisibleSizeHeight -455 -20))
        -- self.bgLayer:addChild(numLb, 3)
        -- numLb:setColor(ccc3(243, 209, 92))
        local numLb = GetBMLabel(acVo.gift[i].needPz, G_GoldFontSrc2, 25)
        numLb:setAnchorPoint(ccp(0.5, 1))
        numLb:setScale(22 / numLb:getContentSize().height)
        numLb:setPosition(ccp(120 + (i - 1) * 112 - 10, G_VisibleSizeHeight - self:getYPos(455, 562) - 20))
        self.bgLayer:addChild(numLb)
        
        --可领取特效
        local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        lightSp:setAnchorPoint(ccp(0.5, 0.5))
        lightSp:setPosition(ccp(120 + (i - 1) * 112 - 10, G_VisibleSizeHeight - self:getYPos(420, 523) - 20))
        self.bgLayer:addChild(lightSp, 1)
        -- 缩放
        local lightScale = boxSp:getContentSize().width / lightSp:getContentSize().width
        if i == 5 then
            lightScale = (boxSp:getContentSize().width + 20) / lightSp:getContentSize().width
        end
        lightSp:setScale(lightScale)
        local acRotate = CCRotateBy:create(1, 90)
        local acForever = CCRepeatForever:create(acRotate)
        lightSp:runAction(acForever)
        lightSp:setVisible(false)
        self.lightSp[i] = lightSp
        
        local lightSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        lightSp1:setAnchorPoint(ccp(0.5, 0.5))
        lightSp1:setPosition(ccp(120 + (i - 1) * 112 - 10, G_VisibleSizeHeight - self:getYPos(420, 523) - 20))
        self.bgLayer:addChild(lightSp1, 1)
        lightSp1:setScale(boxSp:getContentSize().width / lightSp1:getContentSize().width)
        local acRotate1 = CCRotateBy:create(1, -90)
        local acForever1 = CCRepeatForever:create(acRotate1)
        lightSp1:runAction(acForever1)
        lightSp1:setVisible(false)
        self.lightSp1[i] = lightSp1
    end
    
    -----------------------------------------------------------------------------------
    local bottomBg = CCSprite:createWithSpriteFrameName("acZjbjd_bg.png")
    bottomBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(518, 660) - 20))
    bottomBg:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(bottomBg)
    
    local function clickBoxHandler()
        G_showReward(acVo.showReward[1], self.layerNum + 1, CCSizeMake(600, 650), true)
    end
    local boxSp = LuaCCSprite:createWithSpriteFrameName("acXpzp_reward_box.png", clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    boxSp:setAnchorPoint(ccp(0.5, 0))
    boxSp:setPosition(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - self:getYPos(740, 870) - 20)
    self.bgLayer:addChild(boxSp, 1)
    boxSp:setScale(0.6)
    
    local awardLb = GetTTFLabelWrap(getlocal("activity_bzdh_award"), 18, CCSizeMake(100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    awardLb:setAnchorPoint(ccp(0.5, 1))
    -- awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb, 1)
    awardLb:setPosition(ccp(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - self:getYPos(740, 870) - 20))
    
    local function clickLogHandler()
        local function getReportLogCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                print_r(sData, "getReportLog")
                if sData.data.report == nil or #sData.data.report == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_huoxianmingjiang_log_tip0"), 30)
                    do return end
                end
                
                local record = {}
                if sData.data.report then
                    for k, v in pairs(sData.data.report) do
                        local desc
                        if v[3] --[[and v[3] == 1]] then
                            --     if(base.harmonyversion == 1)then
                            --         desc = getlocal("sh_activity_cleanmirror_one")
                            --     else
                            desc = getlocal("activity_zjbjd_bottom_btn_txt", {v[3]})
                            --     end
                            -- elseif(v[3] and v[3] == 0)then
                            --     desc = getlocal("activity_cleanmirror_big")
                            -- else
                            --     if(base.harmonyversion == 1)then
                            --         desc = getlocal("sh_activity_cleanmirror_multi", {v[3]})
                            --     else
                            --         desc = getlocal("activity_cleanmirror_multi", {v[3]})
                            --     end
                        end
                        -- desc = desc.. "("..getlocal("activity_cleanmirror_log", {v[5]}) .. ")"
                        reward = {}
                        -- if v[4] then
                        --     table.insert(reward, FormatItem(v[4][1])[1])
                        -- end
                        for m, n in pairs(v[2]) do
                            if n.se then
                                n.se2 = n.se
                                n.se = nil
                            end
                            table.insert(reward, FormatItem(n)[1])
                        end
                        local colorTb = {nil, G_ColorYellowPro, nil}
                        table.insert(record, {award = reward, time = v[1], desc = desc, colorTb = colorTb})
                    end
                end
                local function sortFunc(a, b)
                    if a and b and a.time and b.time then
                        return tonumber(a.time) > tonumber(b.time)
                    end
                end
                table.sort(record, sortFunc)
                local recordCount = SizeOfTable(record)
                if recordCount == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_huoxianmingjiang_log_tip0"), 30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png", CCSizeMake(550, G_VisibleSizeHeight - 300), CCRect(130, 50, 1, 1), getlocal("activity_customLottery_RewardRecode"), record, false, self.layerNum + 1, confirmHandler, true, 10)
            end
        end
        socketHelper:zjbjd_getReportLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("acCollect_history.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    logSp:setScale(0.6)
    logSp:setAnchorPoint(ccp(0.5, 0))
    logSp:setPosition(60, G_VisibleSizeHeight - self:getYPos(740, 870) - 20)
    self.bgLayer:addChild(logSp, 1)
    
    local logLb = GetTTFLabel(getlocal("activity_bzdh_log"), 18)
    logLb:setAnchorPoint(ccp(0.5, 1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb, 1)
    logLb:setPosition(ccp(60, G_VisibleSizeHeight - self:getYPos(740, 870) - 20))
    
    -----------------------------------------------------------------------------------
    local bottomDescLb = GetTTFLabel(getlocal("activity_zjbjd_bottom_desc", {1, 1}), G_t17)
    bottomDescLb:setAnchorPoint(ccp(0.5, 0.5))
    bottomDescLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(830, 970) - 20))
    self.bgLayer:addChild(bottomDescLb)
    bottomDescLb:setFontSize(18)
    
    local oneGemsSp = CCSprite:createWithSpriteFrameName("acZjbjd_zjbjd_pz1.png")
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(G_VisibleSizeWidth / 2 - 150, G_VisibleSizeHeight - self:getYPos(858, 1014) - 20))
    oneGemsSp:setScale(40 / oneGemsSp:getContentSize().width)
    
    local oneCostLb = GetTTFLabel(1, 22)
    oneCostLb:setAnchorPoint(ccp(0, 0.5))
    oneCostLb:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(G_VisibleSizeWidth / 2 - 150, G_VisibleSizeHeight - self:getYPos(858, 1014) - 20))
    
    local function btnCallback(...)
        PlayEffect(audioCfg.mouseClick)
        
        if acVo.zjbjd_pz1 < 1 then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notEnoughNow"), 30)
            do return end
        end
        
        self.btnItem:setEnabled(false)
        self.btnItem1:setEnabled(false)
        local function getRewardCallback(fn, serverdata)
            local ret, sData = base:checkServerData(serverdata)
            print_r(sData, "zjbjd_lottery")
            if ret == true then
                acVo:updateSpecialData(sData.data.zjbjd)
                -- FormatItem2(sData.data.zjbjd.reward, true, true)
                self.award = {}
                for k, v in pairs(sData.data.zjbjd.reward) do
                    local obj = FormatItem(v)[1]
                    table.insert(self.award, obj)
                    G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                end
                acZjbjdVoApi:daDian(#acVo.task * 2 + #acVo.gift * 2 + 2)
                
                local function callback(...)
                    G_showRewardTip(self.award, true)
                    self.btnItem:setEnabled(true)
                    self.btnItem1:setEnabled(true)
                    self:updateUI()
                    self.award = {}
                end
                
                self:play(callback)
            end
        end
        socketHelper:zjbjd_lottery(1, getRewardCallback)
    end
    local btnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", btnCallback, nil, getlocal("activity_zjbjd_bottom_btn_txt", {1}), G_t8)
    btnItem:setScaleX(145 / btnItem:getContentSize().width)
    btnItem:setScaleY(62 / btnItem:getContentSize().height)
    self.btnItem = btnItem
    local btnMenu = CCMenu:createWithItem(btnItem);
    btnMenu:setPosition(ccp(G_VisibleSizeWidth / 2 - 150, G_VisibleSizeHeight - self:getYPos(900, 1062) - 20))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu)
    
    local oneGemsSp1 = CCSprite:createWithSpriteFrameName("acZjbjd_zjbjd_pz1.png")
    oneGemsSp1:setAnchorPoint(ccp(1, 0.5))
    self.bgLayer:addChild(oneGemsSp1)
    oneGemsSp1:setPosition(ccp(G_VisibleSizeWidth / 2 + 150, G_VisibleSizeHeight - self:getYPos(858, 1014) - 20))
    oneGemsSp1:setScale(40 / oneGemsSp1:getContentSize().width)
    
    local oneCostLb1 = GetTTFLabel(acVo.drawNum, 22)
    oneCostLb1:setAnchorPoint(ccp(0, 0.5))
    oneCostLb1:setColor(ccc3(255, 255, 255))
    self.bgLayer:addChild(oneCostLb1)
    oneCostLb1:setPosition(ccp(G_VisibleSizeWidth / 2 + 150, G_VisibleSizeHeight - self:getYPos(858, 1014) - 20))
    
    local function btnCallback(...)
        PlayEffect(audioCfg.mouseClick)
        
        if acVo.zjbjd_pz1 < acVo.drawNum then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("notEnoughNow"), 30)
            do return end
        end
        
        self.btnItem:setEnabled(false)
        self.btnItem1:setEnabled(false)
        local function getRewardCallback(fn, serverdata)
            local ret, sData = base:checkServerData(serverdata)
            print_r(sData, "zjbjd_lottery")
            if ret == true then
                acVo:updateSpecialData(sData.data.zjbjd)
                -- FormatItem2(sData.data.zjbjd.reward, true, true)
                self.award = {}
                for k, v in pairs(sData.data.zjbjd.reward) do
                    local obj = FormatItem(v)[1]
                    table.insert(self.award, obj)
                    G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                end
                acZjbjdVoApi:daDian(#acVo.task * 2 + #acVo.gift * 2 + 3)
                
                local function callback(...)
                    G_showRewardTip(self.award, true)
                    self.btnItem:setEnabled(true)
                    self.btnItem1:setEnabled(true)
                    self:updateUI()
                    self.award = {}
                end
                
                self:play(callback)
            end
        end
        socketHelper:zjbjd_lottery(acVo.drawNum, getRewardCallback)
    end
    local btnItem1 = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", btnCallback, nil, getlocal("activity_zjbjd_bottom_btn_txt", {acVo.drawNum}), G_t8)
    btnItem1:setScaleX(145 / btnItem1:getContentSize().width)
    btnItem1:setScaleY(62 / btnItem1:getContentSize().height)
    self.btnItem1 = btnItem1
    local btnMenu1 = CCMenu:createWithItem(btnItem1);
    btnMenu1:setPosition(ccp(G_VisibleSizeWidth / 2 + 150, G_VisibleSizeHeight - self:getYPos(900, 1062) - 20))
    btnMenu1:setTouchPriority(-(self.layerNum - 1) * 20 - 5);
    self.bgLayer:addChild(btnMenu1)
    
    self:updateUI()
end

function acZjbjdTab2:play(callback)
    local acVo = acZjbjdVoApi:getAcVo()
    
    -- 动画
    local boxSp = CCSprite:createWithSpriteFrameName("acZjbjd_play.png")
    boxSp:setAnchorPoint(ccp(0.5, 1))
    boxSp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(540, 672) - 20))
    self.bgLayer:addChild(boxSp, 10)
    boxSp:setTag(50000)
    boxSp:setScale(0)
    
    local function handCallback()
        boxSp:removeFromParentAndCleanup(true)
        callback()
    end
    
    local acArr = CCArray:create()
    local scale = CCScaleTo:create(1, 1)
    acArr:addObject(scale)
    local move = CCMoveBy:create(0.5, ccp(0, -50))
    acArr:addObject(move)
    local fade = CCFadeOut:create(0.5)
    acArr:addObject(fade)
    local callFunc2 = CCCallFuncN:create(handCallback)
    acArr:addObject(callFunc2)
    local seq = CCSequence:create(acArr)
    boxSp:runAction(seq)
end

function acZjbjdTab2:updateUI()
    local acVo = acZjbjdVoApi:getAcVo()
    
    self.pz1NumLb:setString(getlocal("activity_zjbjd_item_num1", {acVo.zjbjd_pz1}))
    self.pz1IconSp:setPosition(G_VisibleSizeWidth / 2 - 100 + self.pz1NumLb:getContentSize().width + 20, G_VisibleSizeHeight - self:getYPos(283, 336) - 20)
    self.pz2NumLb:setString(getlocal("activity_zjbjd_item_num2", {acVo.zjbjd_pz2}))
    self.pz2IconSp:setPosition(G_VisibleSizeWidth / 2 - 100 + self.pz2NumLb:getContentSize().width + 20, G_VisibleSizeHeight - self:getYPos(318, 372) - 20)
    self.timesLabel:setString(acVo.cn)
    
    for i = 1, #acVo.gift do
        local gboxSp = self.gboxSp[i]
        local boxSp = self.boxSp[i]
        local boxSign = self.boxSign[i]
        local lightSp = self.lightSp[i]
        local lightSp1 = self.lightSp1[i]
        
        if(acVo.cn >= acVo.gift[i].needPz)then
            gboxSp:setVisible(false)
            boxSp:setVisible(true)
        else
            gboxSp:setVisible(true)
            boxSp:setVisible(false)
        end
        
        if(acVo.exlog[i] == 1)then
            boxSign:setVisible(true)
        end
        
        if(acVo.exlog[i] == 0 and acVo.cn >= acVo.gift[i].needPz)then
            local time = 0.1
            local rotate1 = CCRotateTo:create(time, 30)
            local rotate2 = CCRotateTo:create(time, -30)
            local rotate3 = CCRotateTo:create(time, 20)
            local rotate4 = CCRotateTo:create(time, -20)
            local rotate5 = CCRotateTo:create(time, 0)
            local delay = CCDelayTime:create(1)
            local acArr = CCArray:create()
            acArr:addObject(rotate1)
            acArr:addObject(rotate2)
            acArr:addObject(rotate3)
            acArr:addObject(rotate4)
            acArr:addObject(rotate5)
            acArr:addObject(delay)
            local seq = CCSequence:create(acArr)
            local repeatForever = CCRepeatForever:create(seq)
            boxSp:runAction(repeatForever)
            
            lightSp:setVisible(true)
            lightSp1:setVisible(true)
        else
            boxSp:stopAllActions()
            lightSp:setVisible(false)
            lightSp1:setVisible(false)
            boxSp:setRotation(0)
        end
    end
    
    ----------------------------------------------------
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101), "CCProgressTimer")
    -- timerSprite:setPercentage(acVo.cn / acVo.gift[#acVo.gift].needPz * 100)
    
    local curInterval = 0
    for i = 1, #acVo.gift do
        if(acVo.cn > acVo.gift[i].needPz)then -- 获取当前位于第几个间隔
            curInterval = i
        else
            break
        end
    end
    local a, b = 0, 0
    if(curInterval == 0)then -- 未到达第一个节点
        a = acVo.cn
        b = acVo.gift[curInterval + 1].needPz
    elseif(curInterval == #acVo.gift)then --已到达最后一个节点
    else -- 中间某两个节点之间
        a = acVo.cn - acVo.gift[curInterval].needPz
        b = acVo.gift[curInterval + 1].needPz - acVo.gift[curInterval].needPz
    end
    local curInterval = curInterval + a / b
    timerSprite:setPercentage(curInterval / #acVo.gift * 100)
end

function acZjbjdTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
