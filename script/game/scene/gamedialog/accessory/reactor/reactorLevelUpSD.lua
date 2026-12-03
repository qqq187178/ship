-- 配件反应堆 升级
reactorLevelUpSD = smallDialog:new()
function reactorLevelUpSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 530
    nc.dialogHeight = G_getLS(760, 810)
    nc.operateFlag = false
    
    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/aiTroops/aiTroops3.plist")
    spriteController:addTexture("public/aiTroops/aiTroops3.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

function reactorLevelUpSD:dispose()
    
    self.bgLayer = nil
    self = nil
    
    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
    
    spriteController:removePlist("public/aiTroops/aiTroops3.plist")
    spriteController:removeTexture("public/aiTroops/aiTroops3.png")
end

function reactorLevelUpSD:init(layerNum, parent)
    self.layerNum = layerNum
    self.parent = parent
    self.upgradeLockFlag = reactorVoApi:checkUnlockUpgrade()
    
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
        if self.operateFlag == true then
            local typeTb = {110}
            if self.upgradeLockFlag == false and reactorVoApi:checkUnlockUpgrade() == true then
                table.insert(typeTb, 112)
            else
                table.insert(typeTb, 111)
            end
            eventDispatcher:dispatchEvent("reactor.main.refresh", {type = typeTb})
        end
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 5)
    closeBtn:setPosition(ccp(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("upgradeBuild"), G_getLS(22, 18))
    titleLb:setColor(ccc3(183, 247, 255))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)
    
    self:initContent()
    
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

function reactorLevelUpSD:initContent()
    
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4, self.dialogHeight - 50 - 80))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(self.dialogWidth / 2, self.dialogHeight - 50)
    self.bgLayer:addChild(self.contentBg)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/reactor/reactor_levelUpBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5, 1))
    topBg:setPosition(bgWidth / 2, bgHeight)
    self.contentBg:addChild(topBg)
    
    reactorVoApi:getReactorIconAndEffect(self.contentBg, bgWidth / 2, bgHeight - 115)

    local isMaxLv = reactorVoApi:checkLevelMax()
    
    local lvUpStr = G_LV() .. reactorVoApi:getReactorLv()
    if isMaxLv == false then
        lvUpStr = lvUpStr .. " -> " .. G_LV() .. (reactorVoApi:getReactorLv() + 1)
    else
        lvUpStr = lvUpStr .. " " .. getlocal("donatePointMax")
    end
    local lvUpLb = GetTTFLabelWrap(lvUpStr, G_getLS(22, 16), CCSizeMake(self.dialogWidth - 50 - 142, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    lvUpLb:setAnchorPoint(ccp(0.5, 1))
    lvUpLb:setPosition(bgWidth / 2, bgHeight - 130 - 71 - 10)
    self.contentBg:addChild(lvUpLb)

    if isMaxLv == true then
        local isMaxLvLb = GetTTFLabelWrap(getlocal("alien_tech_level_max_title"), 26, CCSizeMake(self.dialogWidth - 50, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        isMaxLvLb:setAnchorPoint(ccp(0.5, 0.5))
        isMaxLvLb:setPosition(bgWidth / 2, (topBg:getPositionY() - topBg:getContentSize().height - 15) / 2)
        isMaxLvLb:setColor(G_PropertyColor22)
        self.contentBg:addChild(isMaxLvLb)
        do return end
    end
    
    local diffY = G_getLS(20, 10)
    local lvUpCfg = reactorVoApi:getLvUpCfg()
    if lvUpCfg == nil then
        do return end
    end
    
    local effectTitleBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
    effectTitleBg:setAnchorPoint(ccp(0.5, 1))
    effectTitleBg:setPosition(topBg:getPositionX(), topBg:getPositionY() - topBg:getContentSize().height - 10)
    self.contentBg:addChild(effectTitleBg)
    
    local effectTitleLb = GetTTFLabelWrap(getlocal("aiTroops_lb46"), G_getLS(22, 18), CCSizeMake(effectTitleBg:getContentSize().width - 40, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    effectTitleLb:setAnchorPoint(ccp(0.5, 0.5))
    effectTitleLb:setPosition(getCenterPoint(effectTitleBg))
    effectTitleLb:setColor(G_orangeBtnColor)
    effectTitleBg:addChild(effectTitleLb)
    
    local unlockContentLb = GetTTFLabelWrap(reactorVoApi:getLvUpEffectStr(), G_getLS(20, 16), CCSizeMake(bgWidth - 60, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    unlockContentLb:setAnchorPoint(ccp(0.5, 1))
    unlockContentLb:setPosition(bgWidth / 2, effectTitleBg:getPositionY() - effectTitleBg:getContentSize().height - diffY)
    self.contentBg:addChild(unlockContentLb)
    
    local upNeedTitleBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
    upNeedTitleBg:setAnchorPoint(ccp(0.5, 1))
    upNeedTitleBg:setPosition(topBg:getPositionX(), unlockContentLb:getPositionY() - unlockContentLb:getContentSize().height - diffY)
    self.contentBg:addChild(upNeedTitleBg)
    
    local upNeedTitleLb = GetTTFLabelWrap(getlocal("allianceDomain_upgrade_need"), G_getLS(22, 18), CCSizeMake(upNeedTitleBg:getContentSize().width - 40, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    upNeedTitleLb:setAnchorPoint(ccp(0.5, 0.5))
    upNeedTitleLb:setPosition(getCenterPoint(upNeedTitleBg))
    upNeedTitleLb:setColor(G_orangeBtnColor)
    upNeedTitleBg:addChild(upNeedTitleLb)
    
    local propNeedTb = FormatItem(lvUpCfg.needProps)
    local propNeedNum = SizeOfTable(propNeedTb)
    local iconHeight = 80
    local resOk = true
    local posX = 30
    local propDiffY = G_getLS(15, 5)
    local posY = upNeedTitleBg:getPositionY() - upNeedTitleBg:getContentSize().height - propDiffY
    for k, v in pairs(propNeedTb) do
        
        local iconSp = G_getItemIcon(v, nil, true, self.layerNum + 1)
        local iconScale = iconHeight / iconSp:getContentSize().height
        iconSp:setScale(iconScale)
        iconSp:setAnchorPoint(ccp(0, 1))
        iconSp:setPosition(posX, posY)
        iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        self.contentBg:addChild(iconSp)
        
        local nameLb = GetTTFLabelWrap(v.name, G_getLS(19, 16), CCSizeMake(150, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        nameLb:setAnchorPoint(ccp(0, 0.5))
        nameLb:setPosition(iconSp:getPositionX() + iconSp:getContentSize().width * iconSp:getScale() + 20, iconSp:getPositionY() - iconSp:getContentSize().height * iconSp:getScale() / 2)
        self.contentBg:addChild(nameLb)
        
        local resNum = reactorVoApi:getPropNum(v.key)
        local numLb = GetTTFLabelWrap(FormatNumber(resNum) .. "/"..FormatNumber(v.num), G_getLS(18, 16), CCSizeMake(120, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        numLb:setAnchorPoint(ccp(0, 0.5))
        numLb:setPosition(nameLb:getPositionX() + nameLb:getContentSize().width + 20, nameLb:getPositionY())
        self.contentBg:addChild(numLb)
        
        local checkSp = nil
        if resNum < v.num then
            numLb:setColor(G_ColorRedFlower)
            resOk = false
            checkSp = CCSprite:createWithSpriteFrameName("aD_iconFault.png")
        else
            checkSp = CCSprite:createWithSpriteFrameName("aD_iconCheck.png")
        end
        checkSp:setAnchorPoint(ccp(0, 0.5))
        checkSp:setPosition(numLb:getPositionX() + numLb:getContentSize().width + 20, nameLb:getPositionY())
        self.contentBg:addChild(checkSp)
        
        posY = posY - iconHeight - propDiffY
    end
    
    local function upgradeFun()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if resOk == false then
            do return end
        end
        local function requestCallBack(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                self.operateFlag = true
                reactorVoApi:playOperateActionTip(self.bgLayer, 1, self.dialogWidth / 2, self.dialogHeight / 2)
                if self:checkCanRefresh() then
                    self:initContent()
                end
            end
        end
        socketHelper:reactorLevelUp(requestCallBack)
    end
    
    local createItem = GetButtonItem("dailyTask3_btn.png", "dailyTask3_btnDown.png", "dailyTask3_btnDown.png", upgradeFun, 11, getlocal("upgradeBuild"), G_getLS(22, 16))
    createItem:setPosition(self.dialogWidth / 2, -40)
    createItem:setEnabled(resOk)
    
    local createMenu = CCMenu:createWithItem(createItem)
    createMenu:setPosition(0, 0)
    createMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.contentBg:addChild(createMenu)
end
