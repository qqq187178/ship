-- 配件反应堆 分享效果
reactorShareDialog = commonDialog:new()

function reactorShareDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function reactorShareDialog:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil
    
    spriteController:removeTexture("public/reactor/reactor_shareBg.jpg")
    spriteController:removeTexture("public/reactor/reactor_indexBg2.jpg")
    
end

function reactorShareDialog:initTableView()
    
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    
    self.panelLineBg:setVisible(false)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/reactor/reactor_shareBg.jpg")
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
    
    local topDescLb = GetTTFLabelWrap(getlocal("reactor_shareContent"), G_getLS(22, 18), CCSizeMake(G_VisibleSizeWidth - 100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    topDescLb:setAnchorPoint(ccp(0.5, 0.5))
    topDescLb:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 85 - 260)
    self.bgLayer:addChild(topDescLb)
    
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth - 20, G_VisibleSizeHeight - 120), 4, "reactor_shareInfo", {paramTb = {}, anchorCcp = ccp(1, 1)})
    
    local function operateHandler(tag)
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.parent and self.parent.close then
            self.parent:close()
        end
        self:close()
        accessoryVoApi:showAccessoryDialog(sceneGame, self.layerNum - 1)
    end
    
    local gotoItem = GetButtonItem("eliteShip_goldBtn.png", "eliteShip_goldBtnDown.png", "eliteShip_goldBtnDown.png", operateHandler, nil, getlocal("reactor_goToAccessory"), G_getLS(20, 16))
    gotoItem:setAnchorPoint(ccp(0.5, 0.5))
    gotoItem:setPosition(G_VisibleSizeWidth / 2, G_is5x(60, 40))
    
    local btnMenu = CCMenu:createWithItem(gotoItem)
    btnMenu:setPosition(0, 0)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.bgLayer:addChild(btnMenu)
    
    self:initContent()
end

function reactorShareDialog:initContent()
    
    if self.contentBg ~= nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 390))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 390)
    self.contentBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    local bestFleet = reactorVoApi:getReactorFleet()
    
    local titleLb = GetTTFLabelWrap(getlocal("reactor_fleetName_"..bestFleet), G_getLS(20, 16), CCSizeMake(160, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(G_VisibleSizeWidth / 2, bgHeight - 20)
    self.contentBg:addChild(titleLb)
    
    local posX = 30
    local posY = bgHeight - 50
    
    local function onClickIcon(p1, p2, tag)
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        reactorVoApi:showShareInfoSmallDialog(self.layerNum + 1, self, tag)
    end
    
    for accIdx = 1, accessoryCfg.unLockPart do
        
        local indexSp = CCSprite:createWithSpriteFrameName("troops_pos_"..accIdx..".png")
        indexSp:setAnchorPoint(ccp(0.5, 1))
        indexSp:setPosition(((accIdx - 1) % 2) * bgWidth + math.pow(-1, accIdx - 1) * posX, posY)
        self.contentBg:addChild(indexSp)
        
        local fleetId = RemoveFirstChar(bestFleet)
        local accVo = accessoryVoApi:getAccessoryByPart(fleetId, accIdx)
        if accVo then
            local aIconSp = accessoryVoApi:getAccessoryIcon(accVo.type, 100, 100, onClickIcon)
            aIconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
            aIconSp:setTag(accIdx)
            aIconSp:setAnchorPoint(ccp(0.5, 1))
            aIconSp:setPosition(indexSp:getPositionX() + ((indexSp:getContentSize().width / 2 + 70) * math.pow(-1, accIdx - 1)), posY)
            self.contentBg:addChild(aIconSp, 1)

            -- 生效
            if reactorVoApi:checkAccIdxShare(1, accIdx) or reactorVoApi:checkAccIdxShare(2, accIdx) then
                local activeSp = CCSprite:createWithSpriteFrameName("reactor_shareFlag1.png")
                activeSp:setAnchorPoint(ccp((accIdx - 1) % 2, 0.5))
                activeSp:setPosition(aIconSp:getPositionX() + math.pow(-1,accIdx-1)*65, aIconSp:getPositionY() - 50)
                self.contentBg:addChild(activeSp, 1)
            else
                local lockSp = CCSprite:createWithSpriteFrameName("seMaster_lock.png")
                lockSp:setAnchorPoint(ccp((accIdx - 1) % 2, 0.5))
                lockSp:setPosition(aIconSp:getPositionX() + math.pow(-1,accIdx-1)*65, aIconSp:getPositionY() - 50)
                lockSp:setScale(0.8)
                self.contentBg:addChild(lockSp, 1)
            end
        else
            local iconBgSp = GraySprite:createWithSpriteFrameName("accessoryIconBg_1.png")
            iconBgSp:setAnchorPoint(ccp(0.5, 1))
            iconBgSp:setPosition(indexSp:getPositionX() + ((indexSp:getContentSize().width / 2 + 70) * math.pow(-1, accIdx - 1)), posY)
            self.contentBg:addChild(iconBgSp, 1)
            
            local borderSp = GraySprite:createWithSpriteFrameName("accessoryBox_"..fleetId..".png")
            borderSp:setPosition(getCenterPoint(iconBgSp))
            iconBgSp:addChild(borderSp)
            
            local iconSp = GraySprite:createWithSpriteFrameName("tank"..fleetId.."accessory_"..accIdx..".png")
            iconSp:setPosition(getCenterPoint(iconBgSp))
            iconBgSp:addChild(iconSp)
        end
        
        if accIdx % 2 == 0 then
            posY = posY - G_is5x(140, 120)
        end
    end
    
end

function reactorShareDialog:tick()
    
end
