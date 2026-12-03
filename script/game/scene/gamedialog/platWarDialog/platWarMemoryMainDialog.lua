-- 平台战 纪念碑
platWarMemoryMainDialog = commonDialog:new()

function platWarMemoryMainDialog:new(data)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.memoryData = data
    
    spriteController:addPlist("public/platWar/platWarImage.plist")
    spriteController:addTexture("public/platWar/platWarImage.pvr.ccz")
    return nc
end

function platWarMemoryMainDialog:initTableView()
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp = CCSprite:create("public/platWar/platWar_pointMatch.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 83)
    self.bgLayer:addChild(jpgBgSp)
    
    self.panelLineBg:setVisible(false)
    
    local panelLineBg = LuaCCScale9Sprite:createWithSpriteFrameName("platWar_blueBorder1.png",CCRect(17, 9, 2, 2), function()end)
    panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, G_VisibleSizeHeight - 95 - 100))
    panelLineBg:setAnchorPoint(ccp(0.5, 1))
    panelLineBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 95)
    self.bgLayer:addChild(panelLineBg)
    
    self.playerList, self.matchId = platWarVoApi:getLastMemoryPlayerList()

    platWarVoApi:initMemoryPlayerBattleLog(self.playerList)
    
    local matchIdLb = GetTTFLabelWrap(getlocal("platWar_listTitle", {self.matchId}), 30, CCSizeMake(200, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    matchIdLb:setAnchorPoint(ccp(0, 0.5))
    matchIdLb:setPosition(55, G_VisibleSizeHeight - 150)
    self.bgLayer:addChild(matchIdLb)
    
    local picHeight = 0
    local picPosYDiff = 0
    local labelPosYDiff = 0
    local rankColor = G_ColorWhite
    local posYDiff = 7
    -- 前三名 大图显示
    for k = 1, 3 do
        
        local topBgSp
        if k == 1 then
            topBgSp = CCSprite:createWithSpriteFrameName("platWar_topBg"..k..".png")
        else
            topBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("platWar_topBg"..k..".png",CCRect(0, 279, k == 2 and 153 or 151, 1), function()end)
            topBgSp:setContentSize(CCSizeMake(topBgSp:getContentSize().width, topBgSp:getContentSize().height + 46))
        end
        topBgSp:setAnchorPoint(ccp(0.5, 1))

        local bgWidth = topBgSp:getContentSize().width
        local bgHeight = topBgSp:getContentSize().height

        local fontWidth = bgWidth - 50
        if k == 1 then
            picHeight = 100
            picPosYDiff = 43
            labelPosYDiff = 210
            topBgSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 118)
        elseif k == 2 then
            picHeight = 70
            picPosYDiff = 33
            labelPosYDiff = 140
            rankColor = G_weakWarningColor
            fontWidth = bgWidth - 20
            topBgSp:setPosition(G_VisibleSizeWidth / 2 - 190, G_VisibleSizeHeight - 115 - 90)
        elseif k == 3 then
            picHeight = 70
            picPosYDiff = 33
            labelPosYDiff = 140
            rankColor = G_weakWarningColor
            fontWidth = bgWidth - 20
            topBgSp:setPosition(G_VisibleSizeWidth / 2 + 190, G_VisibleSizeHeight - 115 - 90)
        end
        self.bgLayer:addChild(topBgSp)
        
        local rankFontSize = k == 1 and G_getLS(30, 22) or G_getLS(24, 20)
        -- 排名
        local rankLb = GetTTFLabelWrap(getlocal("serverwar_rank_"..k), rankFontSize, CCSizeMake(bgWidth - 10, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
        rankLb:setAnchorPoint(ccp(0.5, 1))
        rankLb:setPosition(bgWidth / 2, bgHeight - labelPosYDiff)
        rankLb:setColor(rankColor)
        topBgSp:addChild(rankLb)

        local powerPosY = rankLb:getPositionY() - 63 - posYDiff
        if k ~= 1 then
            powerPosY = powerPosY + 18
        end
        
        local playerData = self.playerList[tostring(k)]
        if playerData then
            
            local params = {}
            params.posX = topBgSp:getContentSize().width / 2 - picHeight / 2
            params.posY = topBgSp:getContentSize().height - picPosYDiff
            params.headWidth = picHeight
            params.parent = topBgSp
            params.pic = playerData.pic
            params.border = playerData.bpic == nil and "" or playerData.bpic
            params.add = playerData.apic == nil and "" or playerData.apic
            G_addPhotoCommon(params)

            -- 名称
            local nameLb = GetTTFLabelWrap(playerData.nickname, G_getLS(20, 16), CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(ccp(0.5, 1))
            nameLb:setPosition(bgWidth / 2, powerPosY)
            
            nameLb:setColor(rankColor)
            topBgSp:addChild(nameLb)
            
            -- 战力
            local powerLb = GetTTFLabelWrap(getlocal("platWar_power", {FormatNumber(playerData.fc)}), G_getLS(20, 16), CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            powerLb:setAnchorPoint(ccp(0.5, 1))
            powerLb:setPosition(bgWidth / 2, nameLb:getPositionY() - nameLb:getContentSize().height - posYDiff)
            powerLb:setColor(rankColor)
            topBgSp:addChild(powerLb)
            
            -- 平台
            local platLb = GetTTFLabelWrap(getlocal("platWar_name", {platWarVoApi:getPlatNameStr(playerData.plat)}), G_getLS(20, 16), CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            platLb:setAnchorPoint(ccp(0.5, 1))
            platLb:setPosition(bgWidth / 2, powerLb:getPositionY() - powerLb:getContentSize().height - posYDiff)
            platLb:setColor(rankColor)
            topBgSp:addChild(platLb)
            
            -- 服务器
            local serverLb = GetTTFLabelWrap(getlocal("serverWarLocal_server", {platWarVoApi:getServerName(playerData.zid)}), G_getLS(20, 16), CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            serverLb:setAnchorPoint(ccp(0.5, 1))
            serverLb:setPosition(bgWidth / 2, platLb:getPositionY() - platLb:getContentSize().height - posYDiff)
            serverLb:setColor(rankColor)
            topBgSp:addChild(serverLb)
            
            local function showBattleHandler()
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                platWarVoApi:showMemoryReportDialog(self.layerNum + 1, k)
            end
            local btnItem = GetButtonItem("platWar_cameraBtn1.png", "platWar_cameraBtn2.png", "platWar_cameraBtn2.png", showBattleHandler)
            btnItem:setAnchorPoint(ccp(1, 0.5))
            btnItem:setPosition(bgWidth - 5, bgHeight * 2 / 3)
            btnItem:setScale(0.9)
            
            local btnMenu = CCMenu:createWithItem(btnItem)
            btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
            btnMenu:setPosition(0, 0)
            topBgSp:addChild(btnMenu, 5)
        else
            -- 暂无数据
            local noDataLb = GetTTFLabelWrap(getlocal("serverWarLocal_noData"), G_getLS(20, 16), CCSizeMake(bgWidth - 10, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
            noDataLb:setAnchorPoint(ccp(0.5, 0.5))
            noDataLb:setPosition(bgWidth / 2, bgHeight / 3 - 30)
            topBgSp:addChild(noDataLb)
        end
    end
    
    self.cellWidth = G_VisibleSizeWidth - 50
    self.cellHeight = 60

    self.tvNum = SizeOfTable(self.playerList) - 1
    local tvHeight = G_VisibleSizeHeight - 115 - 420 - 10 - 100
    
    local function callBack3(...)
        return self:eventHandler3(...)
    end
    local hd3 = LuaEventHandler:createHandler(callBack3)
    self.tv = LuaCCTableView:createWithEventHandler(hd3, CCSizeMake(self.cellWidth, tvHeight), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setPosition(ccp(25, 105))
    self.bgLayer:addChild(self.tv, 2)
    self.tv:setMaxDisToBottomOrTop(50)
    
    if self.tvNum <= 0 then
        local noEventLabel = GetTTFLabel(getlocal("serverWarLocal_noData"), G_t4)
        noEventLabel:setAnchorPoint(ccp(0.5, 0.5))
        noEventLabel:setPosition(G_VisibleSizeWidth / 2, 105 + tvHeight / 2)
        self.bgLayer:addChild(noEventLabel, 3)
    end
    
    local bottomDescLb = GetTTFLabelWrap(getlocal("platWar_memoryNum"), G_t4, CCSizeMake(300, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    bottomDescLb:setAnchorPoint(ccp(0, 0.5))
    bottomDescLb:setPosition(25, 50)
    self.bgLayer:addChild(bottomDescLb)
    
    local function showListHandler()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        platWarVoApi:showMemoryPlayerListDialog(self.layerNum + 1)
    end
    local btnItem = GetButtonItem("common_cb_btn.png", "common_cb_btnDown.png", "common_cb_btnDown.png", showListHandler, nil, getlocal("platWar_listBtn"), G_getLS(20, 16))
    btnItem:setAnchorPoint(ccp(1, 0.5))
    btnItem:setPosition(G_VisibleSizeWidth - bottomDescLb:getPositionX(), bottomDescLb:getPositionY())
    
    local btnMenu = CCMenu:createWithItem(btnItem)
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    btnMenu:setPosition(0, 0)
    self.bgLayer:addChild(btnMenu)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function platWarMemoryMainDialog:eventHandler3(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        local num = self.tvNum - 3
        if num < 0 then
            num = 0
        end
        return num
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local cellBg = CCSprite:createWithSpriteFrameName("platWar_topCell.png")
        cellBg:setPosition(self.cellWidth / 2, self.cellHeight / 2)
        cell:addChild(cellBg)
        
        local cellIdx = idx + 4
        local cellData = self.playerList[tostring(cellIdx)]
        if cellData then
            
            local strTb = {cellIdx, cellData.nickname, platWarVoApi:getPlatNameStr(cellData.plat), platWarVoApi:getServerName(cellData.zid), FormatNumber(cellData.fc)}
            local textPosXTb = {25, 145, 280, 360, 450}
            local textWidthTb = {50, 180, 80, 80, 100}
            
            for k, v in pairs(strTb) do
                local textLb = GetTTFLabelWrap(v, G_getLS(20, 16), CCSizeMake(textWidthTb[k], 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
                textLb:setAnchorPoint(ccp(0.5, 0.5))
                textLb:setPosition(textPosXTb[k], cellBg:getContentSize().height / 2)
                textLb:setColor(G_littleBtnColor)
                cellBg:addChild(textLb)
            end
            
            local function showBattleHandler()
                if self and self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    platWarVoApi:showMemoryReportDialog(self.layerNum + 1, cellIdx)
                end
            end
            local btnItem = GetButtonItem("platWar_cameraBtn1.png", "platWar_cameraBtn2.png", "platWar_cameraBtn2.png", showBattleHandler)
            btnItem:setAnchorPoint(ccp(1, 0.5))
            btnItem:setPosition(cellBg:getContentSize().width - 5, cellBg:getContentSize().height / 2)
            btnItem:setScale(0.9)
            
            local btnMenu = CCMenu:createWithItem(btnItem)
            btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
            btnMenu:setPosition(0, 0)
            cellBg:addChild(btnMenu)
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    elseif fn == "ccScrollEnable" then
    end
end

function platWarMemoryMainDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removeTexture("public/platWar/platWar_pointMatch.jpg")
    
    spriteController:removePlist("public/platWar/platWarImage.plist")
    spriteController:removeTexture("public/platWar/platWarImage.pvr.ccz")
    
end
