--世界争霸献花面板
platWarFlowerDialog = smallDialog:new()

function platWarFlowerDialog:new(battleData)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 530
    nc.dialogHeight = 600
    
    -- 两个人player的数据
    nc.battleData = battleData
    
    return nc
end

function platWarFlowerDialog:init(layerNum)
    
    self.isTouch = nil
    self.layerNum = layerNum
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self:refreshBetData()
    
    self:initContent()
    
    local function close()
        self:close()
    end
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(touchDialogBg)
    
    self:show()
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

function platWarFlowerDialog:initContent()
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:addChild(self.bgLayer, 1)
    
    local function close()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.dialogWidth, self.dialogHeight)
    
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.closeBtn:setPosition(0, 0)
    dialogBg:addChild(self.closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("platWar_bet"), G_getLS(23, 18))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb, 1)
    
    self.countDown = platWarVoApi:getBattleTimeList()[self.battleData.roundID] - platWarCfg.betTime - base.serverTime
    if self.countDown > 0 then
        base:addNeedRefresh(self)
    end
    
    self.countDownLb = GetTTFLabelWrap(getlocal("platWar_betLeftTime", {GetTimeStr(self.countDown)}), G_getLS(20, 16), CCSizeMake(self.dialogWidth - 100, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    self.countDownLb:setColor(G_ColorGreen)
    self.countDownLb:setAnchorPoint(ccp(0, 1))
    self.countDownLb:setPosition(20, self.dialogHeight - 65)
    self.bgLayer:addChild(self.countDownLb)
    
    -- 剩余可竞猜数量
    self.leftFlowerNumLb = GetTTFLabelWrap("", G_getLS(20, 16), CCSizeMake(self.countDownLb:getContentSize().width, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
    self.leftFlowerNumLb:setAnchorPoint(ccp(0, 1))
    self.leftFlowerNumLb:setPosition(self.countDownLb:getPositionX(), self.countDownLb:getPositionY() - self.countDownLb:getContentSize().height - 15)
    self.bgLayer:addChild(self.leftFlowerNumLb)
    
    self:refreshBetNum()
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp = CCSprite:create("public/platWar/platWar_betVsBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(self.dialogWidth / 2, self.leftFlowerNumLb:getPositionY() - self.leftFlowerNumLb:getContentSize().height - 10)
    self.bgLayer:addChild(jpgBgSp)
    
    local function showInfo()
        PlayEffect(audioCfg.mouseClick)
        local strTb = {"\n", getlocal("platWar_betInfo3"), "\n", getlocal("platWar_betInfo2"), "\n", getlocal("platWar_betInfo1"), "\n"}
        local colorTb = {G_ColorWhite, G_ColorWhite, G_ColorWhite, G_ColorGreen, G_ColorWhite}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, strTb, G_t5, colorTb)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    
    local infoItem = GetButtonItem("new_info_btn.png", "new_info_btn_down.png", "new_info_btn_down.png", showInfo, 11, nil, nil)
    infoItem:setAnchorPoint(ccp(1, 0.5))
    infoItem:setPosition(self.dialogWidth - 15, self.dialogHeight - 95)
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(0, 0)
    infoBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.bgLayer:addChild(infoBtn)
    
    for k = 1, 2 do
        
        local playerBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function ()end)
        playerBg:setContentSize(CCSizeMake(self.dialogWidth / 2, 170))
        playerBg:setOpacity(0)
        local params = {}
        if k == 1 then
            playerBg:setAnchorPoint(ccp(0, 1))
            playerBg:setPosition(10, jpgBgSp:getPositionY() - 35)
            params.posX = 15
        else
            playerBg:setAnchorPoint(ccp(1, 1))
            playerBg:setPosition(self.dialogWidth - 10, jpgBgSp:getPositionY() - 35 - 15)
            params.posX = playerBg:getContentSize().width - 95
        end
        self.bgLayer:addChild(playerBg)
        
        local playerData = self.battleData["player"..k]
        
        if playerData then
            
            params.posY = playerBg:getContentSize().height - 10
            params.headWidth = 80
            params.parent = playerBg
            params.pic = playerData.pic
            params.border = playerData.bpic == nil and "" or playerData.bpic
            params.add = playerData.apic == nil and "" or playerData.apic
            G_addPhotoCommon(params)
            
            local alignTmp = kCCTextAlignmentLeft
            local anchorTmp = ccp(0, 1)
            local posTmp = {ccp(params.posX + params.headWidth + 5, params.posY), ccp(params.posX, params.posY - params.headWidth - 5)}
            local fontWidth = {100, 220}
            if k == 2 then
                alignTmp = kCCTextAlignmentRight
                anchorTmp = ccp(1, 1)
                posTmp = {ccp(params.posX - 5, params.posY), ccp(params.posX + params.headWidth, params.posY - params.headWidth - 5)}
            end
            
            -- 战力
            local powerLb = GetTTFLabelWrap(getlocal("activity_fightRank_fight_num", {""}) .. "\n"..FormatNumber(playerData.power), G_getLS(20, 16), CCSizeMake(fontWidth[1], 0), alignTmp, kCCVerticalTextAlignmentTop)
            powerLb:setAnchorPoint(anchorTmp)
            powerLb:setPosition(posTmp[1])
            playerBg:addChild(powerLb)
            
            -- 名字
            local nameLb = GetTTFLabelWrap(playerData.name, G_getLS(20, 16), CCSizeMake(fontWidth[2], 0), alignTmp, kCCVerticalTextAlignmentTop)
            nameLb:setAnchorPoint(anchorTmp)
            nameLb:setPosition(posTmp[2])
            playerBg:addChild(nameLb)
            
            -- 平台 服务器名
            local platServerLb = GetTTFLabelWrap(platWarVoApi:getPlatNameStr(playerData.platId) .. " - "..platWarVoApi:getServerName(playerData.serverID), G_getLS(20, 16), CCSizeMake(fontWidth[2], 0), alignTmp, kCCVerticalTextAlignmentTop)
            platServerLb:setAnchorPoint(anchorTmp)
            platServerLb:setPosition(nameLb:getPositionX(), nameLb:getPositionY() - nameLb:getContentSize().height - 5)
            playerBg:addChild(platServerLb)
        end
    end
    
    self:initFlowerContent()
    
end

function platWarFlowerDialog:refreshBetData()
    -- 这场押注的数据
    self.betData = platWarVoApi:getBetData(self.battleData.roundID, self.battleData.battleID)
    if self.betData then
        if self.betData.playerID == self.battleData.id1 and self.battleData.player1.platId == self.betData.platId then
            self.betRatioIdx = self.betData.ratioIdx
        elseif self.betData.playerID == self.battleData.id2 and self.battleData.player2.platId == self.betData.platId then
            self.betRatioIdx = 2 + self.betData.ratioIdx
        end
    end
end

function platWarFlowerDialog:refreshBetNum()
    local roundTimes = 64 / math.pow(2, self.battleData.roundID)
    local hasBetNum, maxBetNum = platWarVoApi:getFlowerBetNumAndRoundMaxNum(self.battleData.roundID)
    if self.leftFlowerNumLb then
        self.leftFlowerNumLb:setString(getlocal("platWar_betLeftNum", {roundTimes, hasBetNum, maxBetNum}))
    end
end

function platWarFlowerDialog:initFlowerContent()
    
    self:refreshBetNum()
    
    if self.flowerBg then
        self.flowerBg:removeFromParentAndCleanup(true)
        self.flowerBg = nil
    end
    
    local posY = self.leftFlowerNumLb:getPositionY() - self.leftFlowerNumLb:getContentSize().height - 15 - 225 - 15
    
    self.flowerBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function ()end)
    self.flowerBg:setContentSize(CCSizeMake(self.dialogWidth, posY))
    self.flowerBg:setAnchorPoint(ccp(0.5, 1))
    self.flowerBg:setPosition(self.dialogWidth / 2, posY)
    self.flowerBg:setOpacity(0)
    self.bgLayer:addChild(self.flowerBg)
    
    local playerFlower1 = self.battleData.player1.betNum < 0 and 0 or self.battleData.player1.betNum
    local playerFlower2 = self.battleData.player2.betNum < 0 and 0 or self.battleData.player2.betNum
    
    local flowerTimer = AddProgramTimer(self.flowerBg, ccp(self.dialogWidth / 2, self.flowerBg:getContentSize().height - 35), 11, 12, nil, "platWar_betRedBar.png", "platWar_betBlueBar.png", 13)
    if playerFlower1 == 0 and playerFlower2 == 0 then
        flowerTimer:setPercentage(50)
    else
        flowerTimer:setPercentage((playerFlower1 / (playerFlower1 + playerFlower2)) * 100)
    end
    
    local playerFlower1Str = ""
    local playerFlower2Str = ""
    
    if playerFlower1 > 0  then
        local flower1Percent = playerFlower1 / (playerFlower1 + playerFlower2)
        if flower1Percent >= 1 then
            flower1Percent = 0.99
        end
        playerFlower1Str = string.format("%.2f",flower1Percent * 100) .. "%"
        playerFlower2Str = string.format("%.2f",(1 - flower1Percent) * 100) .. "%"
    elseif playerFlower2 > 0  then
        local flower2Percent = 0.99
        playerFlower2Str = string.format("%.2f",flower2Percent * 100) .. "%"
        playerFlower1Str = string.format("%.2f",(1 - flower2Percent) * 100) .. "%"
    end
    
    local playerFlowerLb1 = GetTTFLabelWrap(playerFlower1Str, G_getLS(20, 16), CCSizeMake(200, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom, "Helvetica-Bold")
    playerFlowerLb1:setAnchorPoint(ccp(0, 0))
    playerFlowerLb1:setPosition(flowerTimer:getPositionX() - flowerTimer:getContentSize().width / 2, flowerTimer:getPositionY() + flowerTimer:getContentSize().height / 2 + 5)
    playerFlowerLb1:setColor(ccc3(178, 250, 255))
    self.flowerBg:addChild(playerFlowerLb1)
    
    local playerFlowerLb2 = GetTTFLabelWrap(playerFlower2Str, G_getLS(20, 16), CCSizeMake(200, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentBottom, "Helvetica-Bold")
    playerFlowerLb2:setAnchorPoint(ccp(1, 0))
    playerFlowerLb2:setPosition(flowerTimer:getPositionX() + flowerTimer:getContentSize().width / 2, playerFlowerLb1:getPositionY())
    playerFlowerLb2:setColor(ccc3(230, 141, 125))
    self.flowerBg:addChild(playerFlowerLb2)
    
    local flowerMenu = CCMenu:create()
    
    local function operateHandler(tag)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local hasBetNum, maxBetNum = platWarVoApi:getFlowerBetNumAndRoundMaxNum(self.battleData.roundID)
        if hasBetNum >= maxBetNum then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("platWar_betPrompt2"), 28)
            do return end
        end
        self:bet(tag)
    end
    
    self.betItemList = {}
    local btnPosX = G_getIconSequencePosx(2, (self.flowerBg:getContentSize().width - 10) / 4, self.flowerBg:getContentSize().width / 2, 4)
    for k = 1, 4 do
        local flag = k < 3 and k or (k - 2)
        local btnPicFlag = k < 3 and 1 or 2
        local playerData = self.battleData["player" .. (k < 3 and 1 or 2)]
        local btnStr = getlocal("platWar_bet")
        local btnItem = GetButtonItem("platWar_betBtn"..btnPicFlag..flag..".png", "platWar_betBtn"..btnPicFlag..flag..".png", "platWar_betBtn"..btnPicFlag..flag..".png", operateHandler, nil, btnStr, G_getLS(20, 16), 37)
        btnItem:setAnchorPoint(ccp(0.5, 0.5))
        btnItem:setPosition(btnPosX[k], flowerTimer:getPositionY() - flowerTimer:getContentSize().height - 60)
        flowerMenu:addChild(btnItem)
        btnItem:setTag(k)
        table.insert(self.betItemList, btnItem)
        
        local ratioData = platWarVoApi:getPlatWarCfg("guessRate")[flag]
        local ratioLb = GetTTFLabel(getlocal("platWar_ratioFont", {ratioData[1], ratioData[2]}), G_getLS(20, 16))
        ratioLb:setAnchorPoint(ccp(0.5, 0))
        ratioLb:setPosition(btnItem:getPositionX(), btnItem:getPositionY() + btnItem:getContentSize().height / 2 + 5)
        self.flowerBg:addChild(ratioLb)
        
        if self.betRatioIdx then -- 此场次已押注
            if self.betRatioIdx == k then -- 显示押注标志
                
                btnItem:getChildByTag(37):removeFromParentAndCleanup(true)
                
                local flagSp = CCSprite:createWithSpriteFrameName("platWar_betFlag1.png")
                flagSp:setPosition(getCenterPoint(btnItem))
                btnItem:addChild(flagSp)
            else
                btnItem:setEnabled(false)
            end
        end
    end
    
    flowerMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    flowerMenu:setPosition(0, 0)
    self.flowerBg:addChild(flowerMenu)
    
    local bottomDescLb = GetTTFLabelWrap(getlocal("platWar_betBottomDesc", {platWarVoApi:getPlatWarCfg("guessCost")}), G_getLS(20, 16), CCSizeMake(self.flowerBg:getContentSize().width - 100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    bottomDescLb:setColor(G_subTitleColor)
    bottomDescLb:setAnchorPoint(ccp(0.5, 0.5))
    bottomDescLb:setPosition(self.flowerBg:getContentSize().width / 2, 30)
    self.flowerBg:addChild(bottomDescLb)
    
end

function platWarFlowerDialog:bet(btnTag)
    
    if self.betRatioIdx == btnTag then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("platWar_betPrompt1"), 28)
        do return end
    end
    
    local playerIdx = btnTag < 3 and 1 or 2
    
    local coinCost = platWarVoApi:getPlatWarCfg("guessCost")
    if playerVoApi:getGems() < coinCost then
        GemsNotEnoughDialog(nil, nil, coinCost - playerVoApi:getGems(), self.layerNum + 1, coinCost)
        do return end
    end
    local function onConfirm()
        local function betCallBack()
            
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
            
            playerVoApi:setGems(playerVoApi:getGems() - coinCost)
            
            self:refreshBetData()
            self:initFlowerContent()
        end
        platWarVoApi:bet(self.battleData.roundID, self.battleData.battleID, self.battleData["id"..playerIdx], betCallBack, btnTag < 3 and btnTag or (btnTag - 2), self.battleData["player"..playerIdx].platId)
    end
    local platId = self.battleData["player"..playerIdx].platId
    local serverName = platWarVoApi:getServerName(self.battleData["player"..playerIdx].serverID)
    local playerName = self.battleData["player"..playerIdx].name
    local str = getlocal("platWar_betPrompt", {coinCost, platWarVoApi:getPlatNameStr(platId), serverName, playerName})
    smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), onConfirm, getlocal("dialog_title_prompt"), str, nil, self.layerNum + 1)
end

function platWarFlowerDialog:tick()
    self.countDown = platWarVoApi:getBattleTimeList()[self.battleData.roundID] - platWarCfg.betTime - base.serverTime
    if self.countDownLb then
        self.countDownLb:setString(getlocal("platWar_betLeftTime", {GetTimeStr(self.countDown)}))
    end
    if(self.countDown <= 0)then
        base:removeFromNeedRefresh(self)
        for k, v in pairs(self.betItemList) do
            v:setEnabled(false)
        end
    end
end

function platWarFlowerDialog:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    
    spriteController:removeTexture("public/platWar/platWar_betVsBg.jpg")
end
