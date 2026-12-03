acVIPlbDialog = commonDialog:new()

function acVIPlbDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    
    self.gboxSp = {{}, {}, {}, {}}
    self.boxSp = {{}, {}, {}, {}}
    self.boxSign = {{}, {}, {}, {}}
    self.lightSp = {{}, {}, {}, {}}
    self.lightSp1 = {{}, {}, {}, {}}
    self.dayDescLbs = {}
    self.frameSps = {}
    
    return nc;
end

function acVIPlbDialog:getYPos(s4, s5)
    if G_isIphone5() == true or G_isIphoneX() == true then
        return s5
    else
        return s4
    end
end

function acVIPlbDialog:initTableView()
    if(self.bgLayer == nil)then
        return
    end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bottomBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bottomBg:setAnchorPoint(ccp(0.5, 1))
    bottomBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 90))
    bottomBg:setScaleX((G_VisibleSizeWidth - 50) / bottomBg:getContentSize().width)
    self.bgLayer:addChild(bottomBg)
    
    local picSp = CCSprite:createWithSpriteFrameName("acVIPlb_pic.png")
    picSp:setAnchorPoint(ccp(1, 0.5))
    picSp:setPosition(ccp(245, G_VisibleSizeHeight - 200))
    self.bgLayer:addChild(picSp)
    
    local acVo = acVIPlbVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(getlocal("activity_timeLabel") .. " "..timeStr, G_getLS(G_t23,18))
    messageLabel:setAnchorPoint(ccp(0, 0.5))
    messageLabel:setPosition(ccp(G_getLS(220,235), G_VisibleSizeHeight - 155))
    self.bgLayer:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(330, 90), getlocal("activity_VIPlb_desc"), G_t5, kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(257, G_VisibleSizeHeight - 270))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)
    -------------------------------------------------------------------
    
    local function VIPlbRefreshCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        print_r(sData, "VIPlbRefreshCallback")
        if ret == true then
            local acVo = acVIPlbVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.VIPlb)
            self:initVIPlbDialog()
        end
    end
    socketHelper:VIPlb_refresh(VIPlbRefreshCallback)
end

function acVIPlbDialog:initVIPlbDialog()
    local acVo = acVIPlbVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    
    local timesLb = GetTTFLabel(getlocal("activity_VIPlb_times", {acVo.buyLimit - acVo.times, acVo.buyLimit}), G_t5)
    timesLb:setAnchorPoint(ccp(0.5, 0.5))
    timesLb:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 310))
    self.bgLayer:addChild(timesLb)
    self.timesLb = timesLb
    
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(25, 25, 5, 5), function () end)
    tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 330 - 30 + 10))
    tvBg:setPosition(ccp(G_VisibleSizeWidth / 2, 25))
    tvBg:setAnchorPoint(ccp(0.5, 0))
    tvBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.bgLayer:addChild(tvBg)
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 60, G_VisibleSizeHeight - 330 - 30), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(30, 30))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    
    self.tvOriginPoint = self.tv:getRecordPoint()
    self:updateUI()
end

function acVIPlbDialog:eventHandler(handler, fn, idx, cel)
    local cellHeght = 93
    local acVo = acVIPlbVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return SizeOfTable(acVo.shopList)
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth - 60, cellHeght)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local bkg = CCSprite:createWithSpriteFrameName("acVIPlb_line.png")
        bkg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 60, cellHeght))
        bkg:setPosition(ccp(10, 0))
        bkg:setAnchorPoint(ccp(0, 0))
        bkg:setScaleX(530)
        cell:addChild(bkg)
        
        local acVo = acVIPlbVoApi:getAcVo()
        local cfg = acVo.shopList[idx + 1]
        
        local vipSp = CCSprite:createWithSpriteFrameName("Vip" .. cfg.vip .. ".png")
        vipSp:setPosition(ccp(60, cellHeght / 2))
        vipSp:setAnchorPoint(ccp(0.5, 0.5))
        cell:addChild(vipSp)
        
        local signSp = CCSprite:createWithSpriteFrameName("acVIPlb_sign.png")
        signSp:setPosition(ccp(60, cellHeght / 2 - 10))
        signSp:setAnchorPoint(ccp(0.5, 0.5))
        cell:addChild(signSp)
        signSp:setVisible(false)
        
        local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        oneGemsSp:setAnchorPoint(ccp(1, 0.5))
        cell:addChild(oneGemsSp)
        oneGemsSp:setPosition(ccp(490, 79))
        
        local oneCostLb = GetTTFLabel(cfg.value, 22)
        oneCostLb:setAnchorPoint(ccp(0, 0.5))
        oneCostLb:setColor(ccc3(255, 255, 255))
        cell:addChild(oneCostLb)
        oneCostLb:setPosition(ccp(490, 79))
        
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        local rd = cfg.r
        for k2, v2 in pairs(FormatItem(rd, true, true)) do
            local icon, iconScale
            icon, iconScale = G_getItemIcon(v2, 75, true, self.layerNum, checkTvScroll)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(115 + (k2 - 1) * 80, cellHeght / 2)
            cell:addChild(icon)
            local numLb = GetTTFLabel("x"..FormatNumber(v2.num), 20)
            numLb:setAnchorPoint(ccp(1, 0))
            numLb:setScale(1 / iconScale)
            numLb:setPosition(icon:getContentSize().width - 5, 0)
            icon:addChild(numLb)
        end
        
        local function drawHandler()
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.VIPlb then
                    print_r(sData, "VIPlb_VIPlb")
                    acVIPlbVoApi:updata(sData.data.VIPlb)
                    FormatItem2(sData.data.VIPlb.r, true, true)
                    playerVoApi:setGems(playerVoApi:getGems() - cfg.value)
                    self:updateUI()
                end
            end
            
            if(acVo.times <= 0)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_VIPlb_times_notice"), 30)
                return
            end
            
            local function buyGems()
                G_closeAllCommonDialog()
                vipVoApi:showRechargeDialog(self.layerNum + 1)
            end
            
            if(playerVoApi:getVipLevel() < cfg.vip)then
                local smallD = smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("chooseTypeiswrong"), nil, self.layerNum + 1)
                return
            end
            
            if playerVo.gems < cfg.value then
                local num = cfg.value - playerVo.gems
                local smallD = smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {cfg.value, playerVo.gems, num}), nil, self.layerNum + 1)
                return
            end
            
            local function confirmBuy()
                socketHelper:VIPlb_viplb(idx + 1, realSwitchSubTab)
            end
            smallDialog:new():initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirmBuy, getlocal("dialog_title_prompt"), getlocal("activity_tyczsd_confirm_buy"), nil, self.layerNum + 1)
        end
        
        local buyItem2 = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall.png", drawHandler, 1, getlocal("buy", {}), 30)
        if acVo.rd[idx + 1] == 1 then
            buyItem2 = GetButtonItem("BtnRechargeSmall.png", "BtnRechargeSmall_Down.png", "BtnRechargeSmall_Down.png", drawHandler, 1, getlocal("hasBuy"), 30)
            buyItem2:setEnabled(false)
            signSp:setVisible(true)
        end
        buyItem2:setScaleX(115 / buyItem2:getContentSize().width)
        buyItem2:setScaleY(55 / buyItem2:getContentSize().height)
        buyItem2:setAnchorPoint(ccp(0.5, 0.5))
        local buyBtn2 = CCMenu:createWithItem(buyItem2)
        buyBtn2:setPosition(ccp(500, 38))
        buyBtn2:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        cell:addChild(buyBtn2)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        local recordPoint = self.tv:getRecordPoint()
        print (recordPoint.y)
    end
end

function acVIPlbDialog:updateUI()
    local acVo = acVIPlbVoApi:getAcVo()
    self.timesLb:setString(getlocal("activity_VIPlb_times", {acVo.buyLimit - acVo.times, acVo.buyLimit}))
    
    local vipLevel = playerVoApi:getVipLevel()

    local hideNum = math.ceil((-self.tvOriginPoint.y) / 93)
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    -- print("cjlaaa ",vipLevel,12-hideNum,hideNum,self.tvOriginPoint.y)
    if(vipLevel>12-hideNum)then
        recordPoint.y = self.tvOriginPoint.y + (12 - vipLevel) * 93
        self.tv:recoverToRecordPoint(recordPoint)
    else
        recordPoint.y = 0
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acVIPlbDialog:dispose()
    if self.bgLayer then
        self.award = {}
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

function acVIPlbDialog:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_duijinjiyu_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end
