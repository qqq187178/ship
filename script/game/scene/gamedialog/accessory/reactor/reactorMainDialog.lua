-- 配件反应堆
reactorMainDialog = commonDialog:new()

function reactorMainDialog:new(changeflag)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.changeflag = changeflag
    
    spriteController:addPlist("public/reactor/reactorImage.plist")
    spriteController:addTexture("public/reactor/reactorImage.pvr.ccz")
    
    spriteController:addPlist("public/reactor/reactorBestActionImage.plist")
    spriteController:addTexture("public/reactor/reactorBestActionImage.pvr.ccz")
    
    spriteController:addPlist("public/armyUniform/armyUniformImage3.plist")
    spriteController:addTexture("public/armyUniform/armyUniformImage3.pvr.ccz")
    return nc
end

function reactorMainDialog:dispose()
    
    eventDispatcher:removeEventListener("reactor.main.refresh", self.refreshListener)
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil
    
    spriteController:removePlist("public/reactor/reactorImage.plist")
    spriteController:removeTexture("public/reactor/reactorImage.pvr.ccz")
    
    spriteController:removePlist("public/reactor/reactorBestActionImage.plist")
    spriteController:removeTexture("public/reactor/reactorBestActionImage.pvr.ccz")
    
    spriteController:removeTexture("public/reactor/reactor_indexBg1.jpg")
    spriteController:removeTexture("public/reactor/reactor_indexBg2.jpg")
    
    spriteController:removePlist("public/armyUniform/armyUniformImage3.plist")
    spriteController:removeTexture("public/armyUniform/armyUniformImage3.pvr.ccz")
end

function reactorMainDialog:initTableView()
    
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    
    self.panelLineBg:setVisible(false)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/reactor/reactor_indexBg1.jpg")
    local bottomBg = CCSprite:create("public/reactor/reactor_indexBg2.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5, 1))
    topBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 83)
    self.bgLayer:addChild(topBg)
    
    bottomBg:setAnchorPoint(ccp(0.5, 1))
    bottomBg:setPosition(G_VisibleSizeWidth / 2, topBg:getPositionY() - topBg:getContentSize().height)
    G_setIphoneXBgScale(bottomBg)
    self.bgLayer:addChild(bottomBg)
    
    reactorVoApi:getReactorIconAndEffect(self.bgLayer, 120, G_VisibleSizeHeight - 100 - 71, 0.8)
    
    self.powerLb = GetTTFLabelWrap("", G_getLS(20, 16), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    self.powerLb:setAnchorPoint(ccp(0.5, 1))
    self.powerLb:setPosition(120, G_VisibleSizeHeight - 100 - 142 - 5)
    self.bgLayer:addChild(self.powerLb)
    
    self.levelLb = GetTTFLabelWrap("", G_getLS(20, 16), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    self.levelLb:setAnchorPoint(ccp(0.5, 1))
    self.levelLb:setPosition(self.powerLb:getPositionX(), self.powerLb:getPositionY() - self.powerLb:getContentSize().height - 5)
    self.bgLayer:addChild(self.levelLb)
    
    self:initAttContent()
    
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth - 20, G_VisibleSizeHeight - 100), 3, "reactor_info", {paramTb = {}, anchorCcp = ccp(1, 1)})
    
    self:initContent()
    
    self:refreshLabel()
    
    local function refreshListener(event, data)
        if self.bgLayer and self:checkCanRefresh() == true then
            if data and type(data.type) == "table" then
                for k, v in pairs(data.type) do
                    if v == 110 then
                        self:refreshTop()
                    elseif v == 111 or v == 112 then
                        if v == 112 then
                            self.changeflag = true
                        end
                        self:initContent()
                    end
                end
            end
        end
    end
    self.refreshListener = refreshListener
    eventDispatcher:addEventListener("reactor.main.refresh", refreshListener)
end

function reactorMainDialog:refreshLabel()
    
    if self.powerLb then
        self.powerLb:setString(getlocal("reactor_power", {FormatNumber(reactorVoApi:getPower())}))
    end

    if self.levelLb then
        local str = getlocal("world_war_level", {reactorVoApi:getReactorLv()})
        if reactorVoApi:checkLevelMax() == true then
            str = str .. "  " .. getlocal("donatePointMax")
        end
        self.levelLb:setString(str)
        self.levelLb:setPositionY(self.powerLb:getPositionY() - self.powerLb:getContentSize().height - 5)
    end

end

function reactorMainDialog:initAttContent()
    
    if self.attContentBg ~= nil then
        self.attContentBg:removeFromParentAndCleanup(true)
        self.attContentBg = nil
    end
    
    self.attContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.attContentBg:setContentSize(CCSizeMake(320, 200))
    self.attContentBg:setAnchorPoint(ccp(0, 1))
    self.attContentBg:setPosition(G_VisibleSizeWidth / 2 - 100, G_VisibleSizeHeight - 100)
    self.attContentBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.attContentBg:setOpacity(0)
    self.bgLayer:addChild(self.attContentBg)
    
    local bgWidth = self.attContentBg:getContentSize().width
    local bgHeight = self.attContentBg:getContentSize().height
    
    local attKeyCfg = reactorVoApi:getConfig("trainList")
    local attKeyList = superEquipVoApi:getEquipAttUpForShow(attKeyCfg)
    self.attBarTimer = {}
    for k, v in pairs(attKeyList) do
        
        local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]), G_getLS(20, 16), CCSizeMake(G_getLS(70, 110), 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentTop)
        attNameLb:setAnchorPoint(ccp(1, 1))
        attNameLb:setPosition(G_getLS(90, 100), bgHeight - 10 - 45 * (k - 1))
        -- attNameLb:setColor(G_subTitleColor)
        self.attContentBg:addChild(attNameLb)
        
        local attValueStr, attStatus, attValue = reactorVoApi:getAttValueAndStatus(v[1], true)
        local attMaxValue, needLevel = reactorVoApi:getAttMaxValue(v[1])
        
        local valueTimerSp = AddProgramTimer(self.attContentBg, ccp(G_getLS(210, 220), attNameLb:getPositionY() - attNameLb:getContentSize().height / 2), 11, 12, nil, "reactor_attBarBg.png", "reactor_attBar.png", 13, 1, 1)
        valueTimerSp:setPercentage((attValue or 0) / attMaxValue * 100)
        
        local valueStrLb = GetTTFLabelWrap(attValueStr or getlocal("reactor_att_lock", {needLevel}), G_getLS(18, 15), CCSizeMake(180, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        valueStrLb:setPosition(valueTimerSp:getPositionX(), valueTimerSp:getPositionY())
        if attStatus == 0 then
            valueStrLb:setColor(G_PropertyColor22)
        end
        self.attContentBg:addChild(valueStrLb, 3)
        
    end
    
    local function operateHandler(tag)
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 102 then
            reactorVoApi:showLevelUpSmallDialog(self.layerNum + 1, self)
        elseif tag == 103 then
            reactorVoApi:showFosterSmallDialog(self.layerNum + 1, self)
        end
    end
    
    local levelUpItem = GetButtonItem("dailyTask3_btn.png", "dailyTask3_btnDown.png", "dailyTask3_btnDown.png", operateHandler, nil, getlocal("upgradeBuild"), G_getLS(20, 16))
    levelUpItem:setAnchorPoint(ccp(0.5, 1))
    levelUpItem:setPosition(-60, bgHeight - 215)
    
    local upgradeItem = GetButtonItem("eliteShip_goldBtn.png", "eliteShip_goldBtnDown.png", "eliteShip_goldBtnDown.png", operateHandler, nil, getlocal("reactor_foster"), G_getLS(20, 16))
    upgradeItem:setAnchorPoint(ccp(0.5, 1))
    upgradeItem:setPosition(bgWidth /2 + G_getLS(100, 110), levelUpItem:getPositionY())
    
    local btnMenu = CCMenu:createWithItem(upgradeItem)
    if reactorVoApi:checkLevelMax() == false then
        btnMenu:addChild(levelUpItem)
    else
        upgradeItem:setPositionX(100)
    end
    btnMenu:setPosition(0, 0)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.attContentBg:addChild(btnMenu, 5)
    
    levelUpItem:setTag(102)
    upgradeItem:setTag(103)
end

function reactorMainDialog:refreshTop()
    self:refreshLabel()
    self:initAttContent()
end

function reactorMainDialog:initContent()
    
    if self.contentBg ~= nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 395))
    self.contentBg:setAnchorPoint(ccp(0, 0))
    self.contentBg:setPosition(0, 0)
    self.contentBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg, 1)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    local firstLb = GetTTFLabel(getlocal("reactor_pos1"), G_t5)
    firstLb:setAnchorPoint(ccp(0.5, 1))
    firstLb:setPosition(bgWidth / 2, bgHeight)
    self.contentBg:addChild(firstLb)
    
    local firstPowerLb = GetTTFLabel(getlocal("alliance_boss_degree", {reactorVoApi:getReactorFleetPower()}), G_t5)
    firstPowerLb:setAnchorPoint(ccp(0.5, 1))
    firstPowerLb:setPosition(bgWidth / 2, firstLb:getPositionY() - firstLb:getContentSize().height - 10)
    self.contentBg:addChild(firstPowerLb)
    
    local sPosY = firstPowerLb:getPositionY() - firstPowerLb:getContentSize().height - 120
    local posTb = {
        ccp(bgWidth / 2, sPosY),
        ccp(bgWidth / 2 - 210, sPosY),
        ccp(bgWidth / 2, sPosY - 175),
        ccp(bgWidth / 2 + 210, sPosY),
    }
    
    local showNum = reactorVoApi:getConfig("topAccessoryNums") + reactorVoApi:getConfig("otherAccessoryNums")

    local function touchFleetHandler(p1, p2, tag)
        if reactorVoApi:getReactorFleet(tag) == nil or reactorVoApi:checkUnlockUpgrade() == false then
            do return end
        end
        reactorVoApi:showFleetInfoSmallDialog(self.layerNum + 1, self, tag)
    end

    for k = 1, showNum do
        
        local posBg = LuaCCSprite:createWithSpriteFrameName("reactor_posBg" .. (k == 1 and 1 or 2) .. ".png", touchFleetHandler)
        posBg:setPosition(posTb[k])
        posBg:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        posBg:setTag(k)
        self.contentBg:addChild(posBg)
        if k == 1 then
            self.bestFleetSp = posBg
        end
        
        local aKey = reactorVoApi:getReactorFleet(k)
        if aKey == nil or reactorVoApi:checkUnlockUpgrade() == false then
            local unKnownSp = CCSprite:createWithSpriteFrameName("reactor_unknown.png")
            unKnownSp:setPosition(getCenterPoint(posBg))
            posBg:addChild(unKnownSp, 1)
            if k == 1 then
                firstPowerLb:setVisible(false)
            end
        else
            local fleetSp = CCSprite:createWithSpriteFrameName("reactor_fleet_" .. aKey .. ".png")
            fleetSp:setPosition(getCenterPoint(posBg))
            posBg:addChild(fleetSp, 2)
            
            if k ~= 1 then
                local powerLb = GetTTFLabelWrap(getlocal("alliance_boss_degree", {reactorVoApi:getReactorFleetPower(k)}), G_getLS(20, 16), CCSizeMake(posBg:getContentSize().width - 10, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentBottom)
                powerLb:setAnchorPoint(ccp(0.5, 0))
                powerLb:setPosition(posBg:getContentSize().width / 2, 5)
                posBg:addChild(powerLb, 3)
                
                fleetSp:setScale(0.8)
            else
                -- 添加特效
                local actionSp = CCSprite:createWithSpriteFrameName("reactor_bestAction1.png")
                actionSp:setPosition(getCenterPoint(posBg))
                posBg:addChild(actionSp, 1)
                
                G_setBlendFunc(actionSp, GL_SRC_ALPHA, GL_ONE)
                
                local pfAction = G_getImageSequenceAnimate("reactor_bestAction", 1, 15, 0.11, true)
                actionSp:runAction(pfAction)
                
                local circleSp1 = CCSprite:createWithSpriteFrameName("reactor_bestCircle1.png")
                circleSp1:setPosition(getCenterPoint(posBg))
                posBg:addChild(circleSp1, 1)
                
                G_setBlendFunc(circleSp1, GL_SRC_ALPHA, GL_ONE)
                
                local rotate1 = CCRotateBy:create(1.5, 90)
                circleSp1:runAction(CCRepeatForever:create(rotate1))
                
                local circleSp2 = CCSprite:createWithSpriteFrameName("reactor_bestCircle2.png")
                circleSp2:setPosition(getCenterPoint(posBg))
                posBg:addChild(circleSp2, 1)
                
                G_setBlendFunc(circleSp2, GL_SRC_ALPHA, GL_ONE)
                
                local rotate2 = CCRotateBy:create(3, -90)
                circleSp2:runAction(CCRepeatForever:create(rotate2))
            end
        end
    end
    
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(firstPowerLb:getPositionX() + firstPowerLb:getContentSize().width / 2 + 55, firstPowerLb:getPositionY() - firstPowerLb:getContentSize().height / 2), 3, "reactor_upgradeInfo", {paramTb = {{reactorVoApi:getConfig("transformUnlockLv")}}, anchorCcp = ccp(0, 0.5)})
    
    local function operateHandler(tag)
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 105 then
            reactorVoApi:showUpgradeSmallDialog(self.layerNum + 1, self)
        elseif tag == 106 then
            reactorVoApi:showShakeDialog(self.layerNum + 1, self)
        elseif tag == 107 then
            reactorVoApi:showShareDialog(self.layerNum + 1, self)
        end
    end
    
    local remakeItem = GetButtonItem("eliteShip_goldBtn.png", "eliteShip_goldBtnDown.png", "eliteShip_goldBtnDown.png", operateHandler, nil, getlocal("reactor_upgrade"), G_getLS(20, 16))
    remakeItem:setAnchorPoint(ccp(0.5, 1))
    remakeItem:setPosition(bgWidth / 2, sPosY - 175 - G_is5x(100, 95))
    
    local shakeStr
    local shakeFlag, shakeNeedLv = reactorVoApi:checkShakeUnlock()
    if shakeFlag == true then
        shakeStr = getlocal("reactor_power1", {FormatNumber(reactorVoApi:getShakePower())})
    else
        shakeStr = getlocal("reactor_shakeEffect", {G_LV()..shakeNeedLv})
    end
    local shakeItem = GetButtonItem6("reactor_funcIcon1.png", operateHandler, shakeStr, G_t5, 11, 180, 1)
    shakeItem:setAnchorPoint(ccp(0.5, 1))
    shakeItem:setPosition(120, remakeItem:getPositionY() - G_is5x(90, -30))
    
    local shareStr
    local shareFlag, shareNeedLv = reactorVoApi:checkShakeUnlock()
    if shareFlag == true then
        shareStr = getlocal("reactor_power2", {(reactorVoApi:getSharePower() * 100) .. "%%"})
    else
        shareStr = getlocal("reactor_shareEffect")
    end
    local shareItem = GetButtonItem6("reactor_funcIcon2.png", operateHandler, shareStr, G_t5, 11, 190, 1)
    shareItem:setAnchorPoint(ccp(0.5, 1))
    shareItem:setPosition(bgWidth - 120, shakeItem:getPositionY())
    
    local btnMenu = CCMenu:createWithItem(shakeItem)
    if reactorVoApi:checkUpgradeLvMax() == false then
        btnMenu:addChild(remakeItem)
    end
    btnMenu:addChild(shareItem)
    btnMenu:setPosition(0, 0)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.contentBg:addChild(btnMenu, 5)
    
    remakeItem:setTag(105)
    shakeItem:setTag(106)
    shareItem:setTag(107)
    
    local str = getlocal("reactor_upgrade")..G_LV()..reactorVoApi:getUpgradeLv()
    if reactorVoApi:checkUpgradeLvMax() == true then
        str = str .. "  " .. getlocal("donatePointMax")
    end
    local remakeLvLb = GetTTFLabelWrap(str, G_t5, CCSizeMake(400, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    remakeLvLb:setAnchorPoint(ccp(0.5, 0))
    remakeLvLb:setPosition(remakeItem:getPositionX(), remakeItem:getPositionY() + 5)
    self.contentBg:addChild(remakeLvLb)
    
    if self.changeflag == true then
        self.changeflag = nil
        self:showNewBestAction()
    end
end

-- 最强位置更新，播放动画
function reactorMainDialog:showNewBestAction()
    if self.bestFleetSp then
        local effectSp = CCSprite:createWithSpriteFrameName("aum_lotteryAc_1_1.png")
        effectSp:setAnchorPoint(ccp(0.5, 0.5))
        effectSp:setPosition(self.bestFleetSp:getContentSize().width / 2 + 8, self.bestFleetSp:getContentSize().height / 2 - 127)
        effectSp:setOpacity(0)
        self.bestFleetSp:addChild(effectSp, 10)
        effectSp:setScale(2)
        G_setBlendFunc(effectSp, GL_SRC_ALPHA, GL_ONE)
        
        local animate = G_getImageSequenceAnimate("aum_lotteryAc_1_", 1, 15, 1 / 15)
        local function effectEndHandler()
            if self:checkCanRefresh() == true and effectSp ~= nil then
                effectSp:removeFromParentAndCleanup(true)
                effectSp = nil
            end
        end
        local effectEndFunc = CCCallFunc:create(effectEndHandler)
        local fadeIn = CCFadeIn:create(0.5)
        local fadeOut = CCFadeOut:create(0.1)
        local seq = G_getActionSequence({fadeIn, animate, fadeOut, effectEndFunc})
        effectSp:runAction(seq)
    end
end

function reactorMainDialog:tick()
    
end
