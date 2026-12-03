-- 平台战 竞拍
platWarAuctionDialog = commonDialog:new()

function platWarAuctionDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/acCpem.plist")
    spriteController:addTexture("public/acCpem.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

function platWarAuctionDialog:dispose()
    
    G_displayAllCommonDialog()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil
    
    spriteController:removeTexture("public/platWar/platWar_auction.jpg")
    
    spriteController:removePlist("public/acCpem.plist")
    spriteController:removeTexture("public/acCpem.png")
end

function platWarAuctionDialog:initTableView()
    
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    
    self.panelLineBg:setVisible(false)
    
    self:initContent()
    
end

function platWarAuctionDialog:tick()
    if self.leftTimeLb then
        local tmp, endTime = platWarVoApi:getAuctionTime()
        local str = getlocal("platWar_auctionEnd")
        local time = endTime - base.serverTime
        if time > 0 then
            str = getlocal("platWar_auctionLeftTime", {GetTimeStr(time)})
        end
        self.leftTimeLb:setString(str)
    end
end

function platWarAuctionDialog:initContent()
    
    if self.contentBg ~= nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0, 0))
    self.contentBg:setPosition(0, 0)
    self.contentBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg, 1)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp = CCSprite:create("public/platWar/platWar_auction.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(bgWidth / 2, bgHeight - 85)
    self.contentBg:addChild(jpgBgSp)
    
    self.leftTimeLb = GetTTFLabelWrap(" ", G_getLS(20, 16), CCSizeMake(G_VisibleSizeWidth - 50, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    self.leftTimeLb:setAnchorPoint(ccp(0.5, 1))
    self.leftTimeLb:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 90)
    self.contentBg:addChild(self.leftTimeLb)
    
    local topDescBg = LuaCCScale9Sprite:createWithSpriteFrameName("warDirect_skillContentBg.png", CCRect(163, 49, 2, 2), function()end)
    topDescBg:setContentSize(CCSizeMake(545, 150))
    topDescBg:setAnchorPoint(ccp(0.5, 1))
    topDescBg:setPosition(bgWidth / 2, bgHeight - 288)
    topDescBg:setOpacity(0)
    self.contentBg:addChild(topDescBg)
    
    local topTitleLb = GetTTFLabelWrap(getlocal("platWar_auctionRule"), G_getLS(20, 16), CCSizeMake(230, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    topTitleLb:setAnchorPoint(ccp(0.5, 0.5))
    topTitleLb:setPosition(topDescBg:getContentSize().width / 2, topDescBg:getContentSize().height - 17)
    topDescBg:addChild(topTitleLb)
    
    local labelViewPosX = 20
    local labelViewPosY = 10
    local topDescLb = G_addLabelView(topDescBg, self.layerNum, ccp(labelViewPosX, labelViewPosY),
    CCSizeMake(500, 90), getlocal("platWar_auctionDesc"), {fontsize = G_getLS(20, 16)})
    topDescLb:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
    
    local function showInfoHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {"\n", getlocal("platWar_auctionInfo3"), "\n", getlocal("platWar_auctionInfo2",{platWarVoApi:getPlatWarCfg("buyOutPrice"),platWarVoApi:getPlatWarCfg("initPrice")}), "\n", getlocal("platWar_auctionInfo1",{platWarVoApi:getPlatWarCfg("auctionLimit")}), "\n"}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, G_t5)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local infoItem = GetButtonItem("new_info_btn.png", "new_info_btn_down.png", "new_info_btn_down.png", showInfoHandler)
    infoItem:setAnchorPoint(ccp(1, 0.5))
    infoItem:setPosition(bgWidth - 15, jpgBgSp:getPositionY() - 55)
    infoItem:setScale(0.9)
    
    local function showRecordHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        platWarVoApi:showAuctionRecordDialog(self.layerNum + 1)
    end
    local recordItem = GetButtonItem6("adj_icon_record.png", showRecordHandler)
    recordItem:setAnchorPoint(ccp(0, 0.5))
    recordItem:setPosition(15, infoItem:getPositionY())
    recordItem:setScale(0.9)
    
    local btnMenu = CCMenu:createWithItem(recordItem)
    btnMenu:addChild(infoItem)
    btnMenu:setPosition(0, 0)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.contentBg:addChild(btnMenu)
    
    self.leftNumLb = GetTTFLabelWrap(" ", G_getLS(22, 18), CCSizeMake(250, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    self.leftNumLb:setAnchorPoint(ccp(0, 1))
    self.leftNumLb:setPosition(20, topDescBg:getPositionY() - topDescBg:getContentSize().height - 5)
    self.contentBg:addChild(self.leftNumLb)
    
    self.leftGemsLb = GetTTFLabel(playerVoApi:getGems(), G_getLS(22, 18))
    self.leftGemsLb:setAnchorPoint(ccp(1, 1))
    self.leftGemsLb:setPosition(bgWidth - 20, self.leftNumLb:getPositionY())
    self.contentBg:addChild(self.leftGemsLb)
    
    self.gemsIconSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    self.gemsIconSp:setAnchorPoint(ccp(1, 0.5))
    self.gemsIconSp:setPosition(self.leftGemsLb:getPositionX() - self.leftGemsLb:getContentSize().width, self.leftGemsLb:getPositionY() - self.leftGemsLb:getContentSize().height / 2)
    self.contentBg:addChild(self.gemsIconSp)
    
    local tvContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    tvContentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self.leftNumLb:getPositionY() - self.leftNumLb:getContentSize().height - 15 - 50))
    tvContentBg:setAnchorPoint(ccp(0.5, 1))
    tvContentBg:setPosition(G_VisibleSizeWidth / 2, self.leftNumLb:getPositionY() - self.leftNumLb:getContentSize().height - 15)
    tvContentBg:setOpacity(100)
    self.contentBg:addChild(tvContentBg)
    
    self.cellWidth = tvContentBg:getContentSize().width
    self.cellHeight = 185
    self.tvNum = platWarVoApi:getPlatWarCfg("auctionLimit")
    
    self:refreshTv()
    
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, tvContentBg:getContentSize().height - 10), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setPosition(ccp(0, 5))
    tvContentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
    
    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth / 2, tvContentBg:getContentSize().height)
    topForbidSp:setVisible(false)
    tvContentBg:addChild(topForbidSp)
    
    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth / 2, 0)
    bottomForbidSp:setVisible(false)
    tvContentBg:addChild(bottomForbidSp)
end

function platWarAuctionDialog:refreshTv()
    
    self.auctionData = platWarVoApi:getAuctionData()

    G_dayin(self.auctionData)
    
    if self.leftNumLb then
        local leftNum = self.tvNum
        local matchStatus = platWarVoApi:checkStatus()
        for k, v in pairs(self.auctionData) do
            if v[3] == 2 or (v[3] == 1 and matchStatus >= 20) then
                leftNum = leftNum - 1
            end
        end
        self.leftNumLb:setString(getlocal("platWar_auctionLeft", {leftNum, self.tvNum}))
    end
    
    if self.leftGemsLb then
        self.leftGemsLb:setString(playerVoApi:getGems())
        
        if self.gemsIconSp then
            self.gemsIconSp:setPosition(self.leftGemsLb:getPositionX() - self.leftGemsLb:getContentSize().width, self.leftGemsLb:getPositionY() - self.leftGemsLb:getContentSize().height / 2)
        end
    end
    
    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function platWarAuctionDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_cpem_bkg2.png", CCRect(25, 25, 5, 5), function()end)
        backSprie:setContentSize(CCSizeMake(self.cellWidth - 5, self.cellHeight - 10))
        backSprie:setAnchorPoint(ccp(0.5, 0.5))
        backSprie:setIsSallow(false)
        backSprie:setPosition(self.cellWidth / 2, self.cellHeight / 2)
        cell:addChild(backSprie)
        
        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height
        
        local cellData = self.auctionData[idx + 1] or {}
        local nowPrice = cellData[2]
        local auctionStatus = cellData[3]
        local auctionIdx = cellData[4]
        
        local indexLb = GetTTFLabelWrap(auctionIdx .. "."..getlocal("platWar_auctionName"), G_getLS(G_t4, 16), CCSizeMake(300, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        indexLb:setAnchorPoint(ccp(0, 1))
        indexLb:setPosition(15, bgHeight - 15)
        backSprie:addChild(indexLb)
        
        local statusStr
        local statusFlag = auctionStatus
        if statusFlag == 1 and platWarVoApi:checkStatus() >= 20 then
            statusFlag = 3
            statusStr = getlocal("platWar_auctionStatus"..statusFlag, {nowPrice})
        elseif statusFlag == 2 then
            statusStr = getlocal("platWar_auctionStatus"..statusFlag, {nowPrice})
        else
            local nowPriceStr = nowPrice
            if nowPrice <= 0 then
                nowPriceStr = getlocal("alliance_info_content")
            end
            statusStr = getlocal("platWar_auctionStatus1", {nowPriceStr})
        end
        
        local statusLb = GetTTFLabelWrap(statusStr, G_getLS(G_t5, 16), CCSizeMake(indexLb:getContentSize().width, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        statusLb:setAnchorPoint(ccp(0, 0.5))
        statusLb:setPosition(indexLb:getPositionX(), bgHeight / 2)
        backSprie:addChild(statusLb)
        
        local priceUserStr
        local userFlag = auctionStatus
        local userName = getlocal("alliance_info_content")
        if cellData[1] and cellData[1].nickname then
            userName = cellData[1].nickname
        end
        if userFlag == 1 and platWarVoApi:checkStatus() >= 20 then
            userFlag = 2
            priceUserStr = getlocal("platWar_auctionGet"..userFlag, {userName})
        elseif userFlag == 2 then
            priceUserStr = getlocal("platWar_auctionGet"..userFlag, {userName})
        else
            local nowUserStr = userName
            if nowPrice <= 0 then
                nowUserStr = getlocal("alliance_info_content")
            end
            priceUserStr = getlocal("platWar_auctionGet1", {nowUserStr})
        end
        local priceUserLb = GetTTFLabelWrap(priceUserStr, G_getLS(G_t5, 16), CCSizeMake(indexLb:getContentSize().width, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom)
        priceUserLb:setAnchorPoint(ccp(0, 0))
        priceUserLb:setPosition(indexLb:getPositionX(), 15)
        backSprie:addChild(priceUserLb)
        
        local function requestCallBack()
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
            self:refreshTv()
            eventDispatcher:dispatchEvent("platWar.pmatch.refresh")
        end
        
        -- 竞拍
        local function auctionHandler()
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if platWarVoApi:checkCanAuction(cellData[3]) == false then
                    do return end
                end
                local function selectCallBack(price)
                    if price > playerVoApi:getGems() then
                        GemsNotEnoughDialog(nil, nil, price - playerVoApi:getGems(), self.layerNum + 2, price)
                    else
                        local function callBackTmp()
                            playerVoApi:setGems(playerVoApi:getGems() - price)
                            if price >= platWarVoApi:getPlatWarCfg("buyOutPrice") then -- 相当于一口价
                                local function infoRefreshHandler()
                                    requestCallBack()
                                end
                                platWarVoApi:getWarInfo(infoRefreshHandler, true)
                            else
                                requestCallBack()
                            end
                        end
                        platWarVoApi:requestAuction(callBackTmp, auctionIdx, price, 0)
                    end
                end
                local maxPrice = math.max(playerVoApi:getGems(), nowPrice)
                maxPrice = math.min(maxPrice, platWarVoApi:getPlatWarCfg("buyOutPrice"))
                platWarVoApi:showSelectGemsSmallDialog(self.layerNum + 1, self, selectCallBack, nowPrice, maxPrice)
            end
        end
        local auctionItem = GetButtonItem("dailyTask3_btn.png", "dailyTask3_btnDown.png", "dailyTask3_btnDown.png", auctionHandler, nil, getlocal("platWar_auctionBtn2"), G_getLS(20, 16))
        auctionItem:setAnchorPoint(ccp(1, 0))
        auctionItem:setPosition(bgWidth - 15, 10)
        
        -- 一口价
        local function oneTimesHandler()
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if platWarVoApi:checkCanAuction() == false then
                    do return end
                end
                local needGems = platWarVoApi:getPlatWarCfg("buyOutPrice")
                if needGems > playerVoApi:getGems() then
                    GemsNotEnoughDialog(nil, nil, needGems - playerVoApi:getGems(), self.layerNum + 2, needGems)
                else
                    local function confirm()
                        local function oneTimesCallBack()
                            playerVoApi:setGems(playerVoApi:getGems() - needGems)
                            local function infoRefreshHandler()
                                requestCallBack()
                            end
                            platWarVoApi:getWarInfo(infoRefreshHandler, true)
                        end
                        platWarVoApi:requestAuction(oneTimesCallBack, auctionIdx, needGems, 1)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirm, getlocal("dialog_title_prompt"), getlocal("platWar_auctionPrompt1", {needGems}), nil, self.layerNum + 1)
                end
            end
        end
        local oneTimesItem = GetButtonItem("eliteShip_goldBtn.png", "eliteShip_goldBtnDown.png", "eliteShip_goldBtnDown.png", oneTimesHandler, nil, getlocal("platWar_auctionBtn1"), G_getLS(20, 16))
        oneTimesItem:setAnchorPoint(ccp(1, 0))
        oneTimesItem:setPosition(auctionItem:getPositionX(), auctionItem:getPositionY() + auctionItem:getContentSize().height + 10)
        
        if auctionStatus == 2 or statusFlag == 3 then
            auctionItem:setEnabled(false)
            oneTimesItem:setEnabled(false)
        end
        
        local oneTimesPriceSp = CCSprite:createWithSpriteFrameName("IconGold.png")
        oneTimesPriceSp:setAnchorPoint(ccp(1, 0))
        oneTimesPriceSp:setPosition(oneTimesItem:getContentSize().width / 2 - 13, oneTimesItem:getContentSize().height + 5)
        oneTimesItem:addChild(oneTimesPriceSp)
        
        local oneTimesPriceLb = GetTTFLabel(platWarVoApi:getPlatWarCfg("buyOutPrice"), G_getLS(G_t5, 16))
        oneTimesPriceLb:setAnchorPoint(ccp(0, 0))
        oneTimesPriceLb:setPosition(oneTimesPriceSp:getPositionX() + 5, oneTimesPriceSp:getPositionY())
        oneTimesItem:addChild(oneTimesPriceLb)
        
        local btnMenu = CCMenu:create()
        btnMenu:addChild(auctionItem)
        btnMenu:addChild(oneTimesItem)
        btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        btnMenu:setPosition(ccp(0, 0))
        backSprie:addChild(btnMenu)
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function platWarAuctionDialog:showCompleted()
    G_hideAllCommonDialog(self)
end
