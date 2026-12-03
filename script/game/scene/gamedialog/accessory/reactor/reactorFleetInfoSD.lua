-- 配件反应堆 最强位信息
reactorFleetInfoSD = smallDialog:new()
function reactorFleetInfoSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 530
    nc.dialogHeight = 475
    
    return nc
end

function reactorFleetInfoSD:dispose()
    
    self.bgLayer = nil
    self = nil
    
end

function reactorFleetInfoSD:init(layerNum, parent, posIdx)
    self.layerNum = layerNum
    self.parent = parent
    self.posIdx = posIdx
    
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
    closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 5)
    closeBtn:setPosition(ccp(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("reactor_pos"..(self.posIdx == 1 and 1 or 2)), G_getLS(22, 18))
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

function reactorFleetInfoSD:initContent()
    
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4, self.dialogHeight - 50 - 10))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(self.dialogWidth / 2, self.dialogHeight - 50)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local fleetId = reactorVoApi:getReactorFleet(self.posIdx)

    local fleetSp = CCSprite:createWithSpriteFrameName("reactor_fleet_" .. fleetId .. ".png")
    fleetSp:setPosition(100, bgHeight - 90)
    self.contentBg:addChild(fleetSp)

    fleetId = tonumber(RemoveFirstChar(fleetId))

    local fleetTypeLb = GetTTFLabelWrap(getlocal("reactor_fleetName_t" .. fleetId), G_t5, CCSizeMake(250, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    fleetTypeLb:setAnchorPoint(ccp(0, 1))
    fleetTypeLb:setPosition(fleetSp:getPositionX() + fleetSp:getContentSize().width/2 + 25, fleetSp:getPositionY() + fleetSp:getContentSize().height/2)
    self.contentBg:addChild(fleetTypeLb)

    local fleetPowerLb = GetTTFLabelWrap(getlocal("reactor_shakeTitle1", {reactorVoApi:getReactorFleetPower(self.posIdx)}), G_t5, CCSizeMake(fleetTypeLb:getContentSize().width, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom)
    fleetPowerLb:setAnchorPoint(ccp(0, 0))
    fleetPowerLb:setPosition(fleetTypeLb:getPositionX(), fleetSp:getPositionY() - fleetSp:getContentSize().height/2)
    self.contentBg:addChild(fleetPowerLb)

    local infoBlackBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    infoBlackBg:setContentSize(CCSize(bgWidth, fleetSp:getPositionY() - fleetSp:getContentSize().height / 2 - 35))
    infoBlackBg:setAnchorPoint(ccp(0.5, 1))
    infoBlackBg:setPosition(bgWidth / 2, fleetSp:getPositionY() - fleetSp:getContentSize().height / 2 - 35)
    self.contentBg:addChild(infoBlackBg)

    local succinctPowerLb = GetTTFLabelWrap(getlocal("reactor_shakeTitle3", {reactorVoApi:getSuccinctPower(fleetId)}), G_t5, CCSizeMake(450, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    succinctPowerLb:setAnchorPoint(ccp(0, 1))
    succinctPowerLb:setPosition(30, infoBlackBg:getContentSize().height - 20)
    self.contentBg:addChild(succinctPowerLb)

    local accColorNumLb = GetTTFLabelWrap(getlocal("reactor_shakeTitle2"), G_t5, CCSizeMake(177, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    accColorNumLb:setAnchorPoint(ccp(0, 1))
    accColorNumLb:setPosition(succinctPowerLb:getPositionX(), succinctPowerLb:getPositionY() - succinctPowerLb:getContentSize().height - 55)
    self.contentBg:addChild(accColorNumLb)

    local tmpPosX = accColorNumLb:getPositionX() + accColorNumLb:getContentSize().width
    local tmpPosY = accColorNumLb:getPositionY() - accColorNumLb:getContentSize().height/2
    for k = accessoryVoApi:getMaxQuality(), 3, -1 do
        
        local iconSp = CCSprite:createWithSpriteFrameName("reactor_accIcon"..k..".png")
        iconSp:setAnchorPoint(ccp(0, 0.5))
        iconSp:setPosition(tmpPosX, tmpPosY)
        self.contentBg:addChild(iconSp)
        
        local numLb = GetTTFLabel(accessoryVoApi:getQualityNums(k, fleetId), G_getLS(20, 16))
        numLb:setAnchorPoint(ccp(0, 0.5))
        numLb:setPosition(iconSp:getPositionX() + iconSp:getContentSize().width + 15, iconSp:getPositionY())
        self.contentBg:addChild(numLb)

        tmpPosX = numLb:getPositionX() + numLb:getContentSize().width + 65
        if k == 5 then
            tmpPosX = accColorNumLb:getPositionX() + accColorNumLb:getContentSize().width
            tmpPosY = tmpPosY - 65
        end
    end
    
    -- local bestFleetKey = reactorVoApi:getBestAccFleet()
    -- local bestFleetId = reactorVoApi:getBestAccFleet(true)
    -- local iconHeight = 100
    -- local accVo = accessoryVoApi:getAccessoryByPart(bestFleetId, self.accIdx)
    -- if accVo then
    --     local aIconSp = accessoryVoApi:getAccessoryIcon(accVo.type, iconHeight, iconHeight, function()end)
    --     aIconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    --     aIconSp:setTag(self.accIdx)
    --     aIconSp:setAnchorPoint(ccp(0, 1))
    --     aIconSp:setPosition(30, bgHeight - 30)
    --     self.contentBg:addChild(aIconSp)
        
    --     local shareBestLb = GetTTFLabelWrap(getlocal("reactor_share_best", {getlocal("reactor_fleetName_"..bestFleetKey)}), G_getLS(20, 16), CCSizeMake(bgWidth - 200, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    --     shareBestLb:setAnchorPoint(ccp(0, 1))
    --     shareBestLb:setPosition(aIconSp:getPositionX() + iconHeight + 15, aIconSp:getPositionY())
    --     self.contentBg:addChild(shareBestLb)
        
    --     local accPosLb = GetTTFLabelWrap(getlocal("reactor_share_accPos", {self.accIdx}), G_getLS(20, 16), CCSizeMake(shareBestLb:getContentSize().width, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom)
    --     accPosLb:setAnchorPoint(ccp(0, 0))
    --     accPosLb:setPosition(aIconSp:getPositionX() + iconHeight + 15, aIconSp:getPositionY() - iconHeight)
    --     self.contentBg:addChild(accPosLb)
        
    --     local posY = aIconSp:getPositionY() - iconHeight - G_getLS(40, 20)
    --     for k = 1, 2 do
            
    --         local upgradeStr, upgradeColor = nil, nil
    --         local upgradeUnlock, unlockLv = reactorVoApi:checkAccIdxShare(k, self.accIdx)
    --         if upgradeUnlock == true then
    --             upgradeStr = k == 1 and accVo.lv or accVo.rank
    --             upgradeColor = G_PropertyColor18
    --         else
    --             upgradeStr = getlocal("reactor_sharePrompt1", {G_LV()..unlockLv})
    --             upgradeColor = G_PropertyColor22
    --         end
    --         local upgradeShareLb = GetTTFLabelWrap(getlocal("reactor_shareType"..k, {upgradeStr}), G_getLS(20, 16), CCSizeMake(bgWidth - 100, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    --         upgradeShareLb:setAnchorPoint(ccp(0, 1))
    --         upgradeShareLb:setPosition(aIconSp:getPositionX(), posY)
    --         upgradeShareLb:setColor(upgradeColor)
    --         self.contentBg:addChild(upgradeShareLb)
            
    --         posY = upgradeShareLb:getPositionY() - upgradeShareLb:getContentSize().height - 15
    --     end
    -- end
    
    -- local bottomDescLb = GetTTFLabelWrap(getlocal("reactor_share_bottomDesc"), G_t15, CCSizeMake(bgWidth - 100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    -- bottomDescLb:setAnchorPoint(ccp(0.5, 0))
    -- bottomDescLb:setPosition(bgWidth / 2, 15)
    -- self.contentBg:addChild(bottomDescLb)
    
end
