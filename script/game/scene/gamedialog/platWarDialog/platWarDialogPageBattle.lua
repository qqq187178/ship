-- 平台战 积分赛
platWarDialogPageBattle = {}
function platWarDialogPageBattle:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    nc.rootTv = nil
    nc.rootCell = nil
    nc.rootCellHeight = G_VisibleSizeHeight - 215
    nc.tvAll = nil
    nc.tvP = nil
    nc.tvTabs = {}
    nc.recordsAll = {}
    nc.recordsP = {}
    nc.curRecordType = 1
    nc.callbackNum = 0
    nc.refreshingRecord = false
    
    spriteController:addPlist("public/platWar/platWarActionImage2.plist")
    spriteController:addTexture("public/platWar/platWarActionImage2.pvr.ccz")
    return nc
end

function platWarDialogPageBattle:init(layerNum)
    self.layerNum = layerNum
    self.bgLayer = CCLayer:create()
    
    self:initContent()
    
    return self.bgLayer
end

function platWarDialogPageBattle:initContent()
    
    local titleLb = GetTTFLabel(getlocal("world_war_sub_title11"), G_getLS(23, 18))
    titleLb:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 240)
    self.bgLayer:addChild(titleLb, 2)
    
    self:initRootTv()
    
    local function refreshListener(event, data)
        if self.bgLayer and self.userInfoBg then
            if platWarVoApi:getSignStatus() == nil then
                self.userInfoBg:setVisible(false)
            else
                self.userInfoBg:setVisible(true)
            end
        end
    end
    self.refreshListener = refreshListener
    if(eventDispatcher:hasEventHandler("platWar.pmatch.refresh", refreshListener) == false) then
        eventDispatcher:addEventListener("platWar.pmatch.refresh", refreshListener)
    end
end

function platWarDialogPageBattle:initRootTv()
    local function callback(...)
        return self:eventHandlerRoot(...)
    end
    local hd = LuaEventHandler:createHandler(callback)
    self.rootTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, self.rootCellHeight), nil)
    self.rootTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.rootTv:setPosition(0, 0)
    self.rootTv:setMaxDisToBottomOrTop(0)
    self.bgLayer:addChild(self.rootTv)
end

function platWarDialogPageBattle:eventHandlerRoot(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return 1
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth, self.rootCellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        self.rootCell = cell
        
        local posY = self.rootCellHeight
        
        posY = posY - 65
        
        local timeStr = G_getDataTimeStr(platWarVoApi:getStarttime() + platWarCfg.signuptime * 86400, true, true) .. " - "..G_getDataTimeStr(platWarVoApi:getStarttime() + platWarCfg.signuptime * 86400 + platWarCfg.pmatchdays * 86400 - 1, true, true)
        timeStr = timeStr .. getlocal("world_war_everyDayTime", {G_getTimeStr(platWarVoApi:getPMatchStartTime(1) * 60 + platWarVoApi:getPMatchStartTime(2), 1), G_getTimeStr(platWarVoApi:getPMatchEndTime(1) * 60 + platWarVoApi:getPMatchEndTime(2), 1)})
        local battleTimeLb1 = GetTTFLabel(timeStr, G_getLS(G_t5, 16))
        battleTimeLb1:setPosition(G_VisibleSizeWidth / 2, posY + 2)
        cell:addChild(battleTimeLb1)
        
        local function showInfo()
            PlayEffect(audioCfg.mouseClick)
            local tabStr = {"\n", getlocal("platWar_pointInfo7"), "\n", getlocal("platWar_pointInfo6"), "\n", getlocal("platWar_pointInfo5"), "\n", getlocal("platWar_pointInfo4"), "\n", getlocal("platWar_pointInfo3"), "\n", getlocal("platWar_pointInfo2",{platWarVoApi:getPlatWarCfg("breaktime") / 60,platWarVoApi:getPlatWarCfg("pmatchendtime")[1] - platWarVoApi:getPlatWarCfg("pmatchstarttime")[1]}), "\n", getlocal("platWar_pointInfo1"), "\n"}
            local td = smallDialog:new()
            local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, G_t5)
            sceneGame:addChild(dialog, self.layerNum + 1)
        end
        local infoItem = GetButtonItem("new_info_btn.png", "new_info_btn_down.png", "new_info_btn_down.png", showInfo, 11, nil, nil)
        infoItem:setPosition(G_VisibleSizeWidth - 50, G_VisibleSizeHeight - 240)
        infoItem:setScale(0.9)
        
        local infoBtn = CCMenu:createWithItem(infoItem)
        infoBtn:setPosition(0, 0)
        infoBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        cell:addChild(infoBtn)
        
        posY = posY - 55
        
        self.bigFlagSp = CCSprite:createWithSpriteFrameName("platWar_bigIcon.png")
        self.bigFlagSp:setAnchorPoint(ccp(0.5, 1))
        self.bigFlagSp:setPosition(G_VisibleSizeWidth / 2, posY)
        cell:addChild(self.bigFlagSp)
        
        local function nilFunc() end
        
        self.battleStatusLb = GetTTFLabelWrap("", 26, CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
        self.battleStatusLb:setAnchorPoint(ccp(0.5, 1))
        self.battleStatusLb:setPosition(self.bigFlagSp:getPositionX(), self.bigFlagSp:getPositionY() - self.bigFlagSp:getContentSize().height - 20)
        cell:addChild(self.battleStatusLb)
        
        self.userInfoBg = LuaCCScale9Sprite:createWithSpriteFrameName("warDirect_skillContentBg.png", CCRect(163, 49, 2, 2), function()end)
        self.userInfoBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 50, 175))
        self.userInfoBg:setAnchorPoint(ccp(0.5, 1))
        self.userInfoBg:setPosition(G_VisibleSizeWidth / 2, self.rootCellHeight - G_is5x(500, 380))
        cell:addChild(self.userInfoBg)
        
        if platWarVoApi:getSignStatus() == nil then
            self.userInfoBg:setVisible(false)

            local promptLb = GetTTFLabelWrap(getlocal("platWar_signPrompt3"), G_t4, CCSizeMake(400, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
            promptLb:setAnchorPoint(ccp(0.5, 0))
            promptLb:setPosition(G_VisibleSizeWidth / 2, self.userInfoBg:getPositionY() - self.userInfoBg:getContentSize().height + 10)
            cell:addChild(promptLb)
        end
        
        local userBgWidth = self.userInfoBg:getContentSize().width
        local userBgHeight = self.userInfoBg:getContentSize().height
        
        local archivesTitle = GetTTFLabelWrap(getlocal("platWar_pointPersonTitle"), G_getLS(24, 20), CCSizeMake(userBgWidth - 20, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
        archivesTitle:setAnchorPoint(ccp(0.5, 0.5))
        archivesTitle:setPosition(userBgWidth / 2, userBgHeight - 16)
        self.userInfoBg:addChild(archivesTitle)

        local posX = 20
        posY = userBgHeight - 45
        
        local space = 30
        
        local fontSize = G_getLS(20, 16)
        local fontWidth = 120
        local fontColor = G_littleBtnColor
        
        local nameLb1 = GetTTFLabelWrap(getlocal("alliance_scene_button_info_name"), fontSize, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        nameLb1:setColor(fontColor)
        nameLb1:setAnchorPoint(ccp(0, 1))
        nameLb1:setPosition(posX, posY)
        self.userInfoBg:addChild(nameLb1)
        
        local nameLb2 = GetTTFLabelWrap(G_getShowNameForGm(playerVoApi:getUid(), playerVoApi:getPlayerName()), fontSize, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        nameLb2:setAnchorPoint(ccp(0, 0.5))
        nameLb2:setPosition(posX + nameLb1:getContentSize().width + 5, nameLb1:getPositionY() - nameLb1:getContentSize().height / 2)
        self.userInfoBg:addChild(nameLb2)

        posY = posY - space
        
        local powerLb1 = GetTTFLabelWrap(getlocal("city_info_power"), fontSize, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        powerLb1:setColor(fontColor)
        powerLb1:setAnchorPoint(ccp(0, 1))
        powerLb1:setPosition(posX, posY)
        self.userInfoBg:addChild(powerLb1)
        
        local powerLb2 = GetTTFLabelWrap(FormatNumber(playerVoApi:getPlayerPower()), fontSize, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        powerLb2:setAnchorPoint(ccp(0, 0.5))
        powerLb2:setPosition(posX + powerLb1:getContentSize().width + 5, powerLb1:getPositionY() - powerLb1:getContentSize().height / 2)
        self.userInfoBg:addChild(powerLb2)

        posY = posY - space
        
        local serverLb1 = GetTTFLabelWrap(getlocal("serverwar_server_name"), fontSize, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        serverLb1:setColor(fontColor)
        serverLb1:setAnchorPoint(ccp(0, 1))
        serverLb1:setPosition(posX, posY)
        self.userInfoBg:addChild(serverLb1)

        local serverLb2 = GetTTFLabelWrap(platWarVoApi:getServerName(base.curZoneID), fontSize, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        serverLb2:setAnchorPoint(ccp(0, 0.5))
        serverLb2:setPosition(posX + serverLb1:getContentSize().width + 5, serverLb1:getPositionY() - serverLb1:getContentSize().height / 2)
        self.userInfoBg:addChild(serverLb2)

        posX = userBgWidth / 2 + 20
        posY = userBgHeight - 45
        
        local recordLb1 = GetTTFLabelWrap(getlocal("alliance_war_record_title"), fontSize, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        recordLb1:setColor(fontColor)
        recordLb1:setAnchorPoint(ccp(0, 1))
        recordLb1:setPosition(posX, posY)
        self.userInfoBg:addChild(recordLb1)
        
        if(base.serverTime >= platWarVoApi:getDetailExpireTime())then
            self.recordLb2 = GetTTFLabelWrap(getlocal("alliance_info_content"), fontSize, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        else
            self.recordLb2 = GetTTFLabelWrap(getlocal("world_war_winLoseNum", {platWarVoApi:getPMatchWinMatch(), platWarVoApi:getPMatchLoseMatch()}), fontSize, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        end
        self.recordLb2:setAnchorPoint(ccp(0, 0.5))
        self.recordLb2:setPosition(posX + recordLb1:getContentSize().width + 5, recordLb1:getPositionY() - recordLb1:getContentSize().height / 2)
        self.userInfoBg:addChild(self.recordLb2)

        posY = posY - space
        
        local pointLb1 = GetTTFLabelWrap(getlocal("world_war_rank_point"), fontSize, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        pointLb1:setColor(fontColor)
        pointLb1:setAnchorPoint(ccp(0, 1))
        pointLb1:setPosition(posX, posY)
        self.userInfoBg:addChild(pointLb1)
        
        if(base.serverTime >= platWarVoApi:getDetailExpireTime())then
            self.pointLb2 = GetTTFLabelWrap(getlocal("alliance_info_content"), fontSize, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        else
            self.pointLb2 = GetTTFLabelWrap(platWarVoApi:getPMatchScore(), fontSize, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        end
        self.pointLb2:setAnchorPoint(ccp(0, 0.5))
        self.pointLb2:setPosition(posX + pointLb1:getContentSize().width + 5, pointLb1:getPositionY() - pointLb1:getContentSize().height / 2)
        self.userInfoBg:addChild(self.pointLb2)
        
        posY = posY - space
        
        local rankingLb1 = GetTTFLabelWrap(getlocal("rank"), fontSize, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        rankingLb1:setColor(fontColor)
        rankingLb1:setAnchorPoint(ccp(0, 1))
        rankingLb1:setPosition(posX, posY)
        self.userInfoBg:addChild(rankingLb1)
        
        if(base.serverTime >= platWarVoApi:getDetailExpireTime())then
            self.rankingLb2 = GetTTFLabelWrap(getlocal("alliance_info_content"), fontSize, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        else
            self.rankingLb2 = GetTTFLabelWrap(platWarVoApi:getPMatchRank(), fontSize, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        end
        self.rankingLb2:setAnchorPoint(ccp(0, 0.5))
        self.rankingLb2:setPosition(posX + rankingLb1:getContentSize().width + 5, rankingLb1:getPositionY() - rankingLb1:getContentSize().height / 2)
        self.userInfoBg:addChild(self.rankingLb2)
        
        local function viewRecord()
            if self.rootTv:getScrollEnable() == true and self.rootTv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                platWarVoApi:showReportListDialog(1, self.layerNum)
            end
        end

        local recordItem = GetButtonItem("platWar_pointRecordBtn1.png", "platWar_pointRecordBtn2.png", "platWar_pointRecordBtn2.png", viewRecord, 11, getlocal("arena_fightRecord"), G_getLS(20, 16), 37)
        recordItem:setPosition(userBgWidth / 2, 10)
        local recordBtn = CCMenu:createWithItem(recordItem)
        recordBtn:setPosition(0, 0)
        recordBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        self.userInfoBg:addChild(recordBtn)
        
        local btnLb = tolua.cast(recordItem:getChildByTag(37), "CCLabelTTF")
        btnLb:setColor(G_PropertyColor29)
        
        local endPosY = self.userInfoBg:getPositionY() - self.userInfoBg:getContentSize().height - G_is5x(30, 20)
        -- if platWarVoApi:getSignStatus() == nil then
        -- endPosY = self.userInfoBg:getPositionY() - 100
        -- end
        self:initTv(endPosY)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function platWarDialogPageBattle:initChat(posY)
    local chatBg, chatMenu = G_initChat(self.rootCell, self.layerNum + 1, true, 1, 12, posY, G_VisibleSizeWidth - 40, 0)
    chatBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    chatMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    chatMenu:setPosition(ccp(chatMenu:getPositionX(), chatMenu:getPositionY() + 4))
    self.chatBg = chatBg
end

function platWarDialogPageBattle:initTv(posY)
    
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("platWar_blueBorder2.png", CCRect(17, 9, 2, 2), function(...)end)
    tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 50 - 70, 160))
    tvBg:setAnchorPoint(ccp(0.5, 1))
    tvBg:setPosition(G_VisibleSizeWidth / 2 - 35, posY)
    self.rootCell:addChild(tvBg)
    
    local function tabSubClick(idx)
        return self:switchRecordPage(idx)
    end
    local tabStr = {getlocal("world_war_all"), getlocal("alliance_war_personal")}
    local subTabBtn = CCMenu:create()
    for k, v in pairs(tabStr) do
        
        local selectN = CCSprite:createWithSpriteFrameName("platWar_pointTab1.png")
        local selectS = CCSprite:createWithSpriteFrameName("platWar_pointTab2.png")
        local selectD = CCSprite:createWithSpriteFrameName("platWar_pointTab2.png")
        local spTb = {}
        table.insert(spTb, selectN)
        table.insert(spTb, selectS)
        table.insert(spTb, selectD)
        
        for kk, vv in pairs(spTb) do
            local iconSp = CCSprite:createWithSpriteFrameName("platWar_pointTabIcon"..k..(kk < 3 and kk or 2) .. ".png")
            iconSp:setAnchorPoint(ccp(0.5, 1))
            iconSp:setPosition(vv:getContentSize().width / 2, vv:getContentSize().height - 10)
            vv:addChild(iconSp, 1)
        end
        
        local subTabItem = CCMenuItemSprite:create(selectN, selectS, selectD)
        subTabItem:registerScriptTapHandler(tabSubClick)
        subTabItem:setAnchorPoint(ccp(0, 1))
        subTabItem:setPosition(tvBg:getPositionX() + tvBg:getContentSize().width / 2 - 2, tvBg:getPositionY() - (k - 1) * (subTabItem:getContentSize().height - 4) + 5)
        
        local lb = GetTTFLabelWrap(v, G_getLS(20, 16), CCSizeMake(subTabItem:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
        lb:setAnchorPoint(ccp(0.5, 0))
        lb:setPosition(subTabItem:getContentSize().width / 2, 5)
        subTabItem:addChild(lb)
        
        self.tvTabs[k] = subTabItem
        subTabBtn:addChild(subTabItem)
        subTabItem:setTag(k)
    end
    subTabBtn:setPosition(0, 0)
    subTabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.rootCell:addChild(subTabBtn)
    
    self:initMessageData()
    
    local function callback(...)
        return self:eventHandlerAll(...)
    end
    local hd = LuaEventHandler:createHandler(callback)
    self.tvAll = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(tvBg:getContentSize().width, tvBg:getContentSize().height - 20), nil)
    self.tvAll:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.tvAll:setPosition(0, 10)
    self.tvAll:setMaxDisToBottomOrTop(50)
    tvBg:addChild(self.tvAll)
    
    self.tvAllNoDataLb = GetTTFLabelWrap(getlocal("platWar_noRecord"), G_getLS(G_t4, 16), CCSizeMake(300, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    self.tvAllNoDataLb:setAnchorPoint(ccp(0.5, 0.5))
    self.tvAllNoDataLb:setPosition(tvBg:getContentSize().width / 2, tvBg:getContentSize().height / 2)
    if self.messageNum1 > 0 then
        self.tvAllNoDataLb:setVisible(false)
    end
    tvBg:addChild(self.tvAllNoDataLb, 1)
    
    local function callback(...)
        return self:eventHandlerP(...)
    end
    local hd = LuaEventHandler:createHandler(callback)
    self.tvP = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(tvBg:getContentSize().width, tvBg:getContentSize().height - 20), nil)
    self.tvP:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.tvP:setPosition(0, 10)
    self.tvP:setMaxDisToBottomOrTop(50)
    tvBg:addChild(self.tvP)
    
    self.tvPNoDataLb = GetTTFLabelWrap(getlocal("platWar_noRecord"), G_getLS(G_t4, 16), CCSizeMake(300, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    self.tvPNoDataLb:setAnchorPoint(ccp(0.5, 0.5))
    self.tvPNoDataLb:setPosition(tvBg:getContentSize().width / 2, tvBg:getContentSize().height / 2)
    if self.messageNum2 > 0 then
        self.tvPNoDataLb:setVisible(false)
    end
    tvBg:addChild(self.tvPNoDataLb, 1)
    
    self:switchRecordPage(self.curRecordType)
end

function platWarDialogPageBattle:initMessageData()
    self.messageList1 = platWarVoApi:getMessageTab(1)
    self.messageNum1 = SizeOfTable(self.messageList1)
    self.messageList2 = platWarVoApi:getMessageTab(2)
    self.messageNum2 = SizeOfTable(self.messageList2)
end

function platWarDialogPageBattle:switchRecordPage(pageIndex)
    for k, v in pairs(self.tvTabs) do
        if k == pageIndex then
            self.curRecordType = pageIndex
            v:setEnabled(false)
        else
            v:setEnabled(true)
        end
    end
    if(pageIndex == 1)then
        self.tvAll:setVisible(true)
        self.tvAll:setPositionX(0)
        if self.messageNum1 > 0 then
            self.tvAllNoDataLb:setVisible(false)
        else
            self.tvAllNoDataLb:setVisible(true)
        end
        
        self.tvP:setVisible(false)
        self.tvP:setPositionX(999333)
        self.tvPNoDataLb:setVisible(false)
    else
        self.tvAll:setVisible(false)
        self.tvAll:setPositionX(999333)
        self.tvAllNoDataLb:setVisible(false)
        
        self.tvP:setVisible(true)
        self.tvP:setPositionX(0)
        if self.messageNum2 > 0 then
            self.tvPNoDataLb:setVisible(false)
        else
            self.tvPNoDataLb:setVisible(true)
        end
    end
end

function platWarDialogPageBattle:eventHandlerAll(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.messageNum1
    elseif fn == "tableCellSizeForIndex" then
        local msgTab = self.messageList1
        local masData = msgTab[idx + 1]
        local height = masData[2]
        return CCSizeMake(550, height)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local msgTab = self.messageList1
        local masData = msgTab[idx + 1]
        local msg = masData[1]
        local height = masData[2]
        local color = masData[3]
        local msgLabel = GetTTFLabelWrap(msg, G_getLS(20, 16), CCSizeMake(500, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        msgLabel:setAnchorPoint(ccp(0, 1))
        cell:addChild(msgLabel, 2)
        msgLabel:setPosition(15, height)
        if color then
            msgLabel:setColor(color)
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function platWarDialogPageBattle:eventHandlerP(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.messageNum2
    elseif fn == "tableCellSizeForIndex" then
        local msgTab = self.messageList2
        local masData = msgTab[idx + 1]
        local height = masData[2]
        return CCSizeMake(550, height)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local msgTab = self.messageList2
        local masData = msgTab[idx + 1]
        local msg = masData[1]
        local height = masData[2]
        local color = masData[3]
        local msgLabel = GetTTFLabelWrap(msg, G_getLS(20, 16), CCSizeMake(500, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        msgLabel:setAnchorPoint(ccp(0, 1))
        cell:addChild(msgLabel, 2)
        msgLabel:setPosition(15, height)
        if color then
            msgLabel:setColor(color)
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function platWarDialogPageBattle:tick()
    if platWarVoApi:getSignStatus() == nil then
        do return end
    end
    -- if self.chatBg then
    -- G_setLastChat(self.chatBg,false,1,12)
    -- end
    local eventType = self.curRecordType
    local messageExpireTime = platWarVoApi:getMessageExpireTime(eventType)
    if self.callbackNum < 3 and messageExpireTime >= 0 and base.serverTime > messageExpireTime then
        local function callback(isSuccess)
            if isSuccess and isSuccess == true then
                self:initMessageData()
                if eventType == 1 then
                    if self.tvAll then
                        self.tvAll:reloadData()
                    end
                    if self.messageNum1 > 0 then
                        self.tvAllNoDataLb:setVisible(false)
                    else
                        self.tvAllNoDataLb:setVisible(true)
                    end
                else
                    if self.tvP then
                        self.tvP:reloadData()
                    end
                    if self.messageNum2 > 0 then
                        self.tvPNoDataLb:setVisible(false)
                    else
                        self.tvPNoDataLb:setVisible(true)
                    end
                end
                self.callbackNum = 0
            end
        end
        platWarVoApi:formatMessageTab(eventType, callback)
        self.callbackNum = self.callbackNum + 1
    end
    if(base.serverTime >= platWarVoApi:getDetailExpireTime() and self.refreshingRecord == false)then
        self.refreshingRecord = true
        platWarVoApi:setPointDetailFlag(-1)
        local function callback()
            self.refreshingRecord = false
            if self.recordLb2 then
                self.recordLb2:setString(getlocal("world_war_winLoseNum", {platWarVoApi:getPMatchWinMatch(), platWarVoApi:getPMatchLoseMatch()}))
            end
            if self.pointLb2 then
                self.pointLb2:setString(platWarVoApi:getPMatchScore())
            end
            if self.rankingLb2 then
                self.rankingLb2:setString(platWarVoApi:getPMatchRank())
            end
        end
        platWarVoApi:formatPointDetail(callback)
    end
    
    self.matchStatus = platWarVoApi:checkPMatchStatus()
    if(self.matchStatus < 20)then
        if self.battleStatusLb then
            self.battleStatusLb:setString(getlocal("world_war_matchStatus1"))
            self:showBattleAction(true)
        end
    elseif(self.matchStatus >= 30)then
        if self.battleStatusLb then
            self.battleStatusLb:setString(getlocal("platWar_matchStatus2"))
            self:showBattleAction(true)
        end
    else
        if self.battleStatusLb then
            self.battleStatusLb:setString(getlocal("serverwarteam_battleing"))
            self.battleStatusLb:setColor(G_PropertyColor23)
            self:showBattleAction()
        end
    end
end

function platWarDialogPageBattle:showBattleAction(notShow)
    if notShow == true then
        if self.battleActionBg then
            self.battleActionBg:removeFromParentAndCleanup(true)
            self.battleActionBg = nil
        end
        do return end
    end
    if self.battleActionBg == nil and self.bigFlagSp then
        
        self.battleActionBg = CCSprite:createWithSpriteFrameName("platWar_bigIcon.png")
        self.battleActionBg:setPosition(getCenterPoint(self.bigFlagSp))
        self.bigFlagSp:addChild(self.battleActionBg)

        local timePer = 0.067
        
        local actionSp2 = CCSprite:createWithSpriteFrameName("platWar_ac_1_2_1.png")
        actionSp2:setScale(2)
        actionSp2:setPosition(self.battleActionBg:getContentSize().width/2+4,self.battleActionBg:getContentSize().height/2+4)
        self.battleActionBg:addChild(actionSp2)
        G_setBlendFunc(actionSp2, GL_SRC_ALPHA, GL_ONE)
        local action2 = G_getImageSequenceAnimate("platWar_ac_1_2_", 1, 10, timePer, true, 10)
        actionSp2:runAction(action2)
        
        local actionSp1 = CCSprite:createWithSpriteFrameName("platWar_ac_1_1_1.png")
        actionSp1:setScale(2)
        actionSp1:setPosition(self.battleActionBg:getContentSize().width/2-3,self.battleActionBg:getContentSize().height/2+2)
        self.battleActionBg:addChild(actionSp1)
        G_setBlendFunc(actionSp1, GL_SRC_ALPHA, GL_ONE)
        local action1 = G_getImageSequenceAnimate("platWar_ac_1_1_", 1, 11, timePer, true, 9)
        actionSp1:runAction(action1)
        
        local actionSp3 = CCSprite:createWithSpriteFrameName("platWar_ac_1_3_1.png")
        actionSp3:setScale(2)
        actionSp3:setPosition(self.battleActionBg:getContentSize().width/2-3,self.battleActionBg:getContentSize().height/2+2)
        self.battleActionBg:addChild(actionSp3)
        G_setBlendFunc(actionSp3, GL_SRC_ALPHA, GL_ONE)
        local action3 = G_getImageSequenceAnimate("platWar_ac_1_3_", 1, 8, timePer)
        local delayTime1 = CCDelayTime:create(timePer * 7)
        local delayTime2 = CCDelayTime:create(timePer * 5)
        local seq = G_getActionSequence({delayTime1, action3, delayTime2})
        local repeatFoever = CCRepeatForever:create(seq)
        actionSp1:runAction(repeatFoever)
    end
end

function platWarDialogPageBattle:dispose()
    eventDispatcher:removeEventListener("platWar.pmatch.refresh", self.refreshListener)
    
    self.curRecordType = 1
    self.bgLayer:removeFromParentAndCleanup(true)
    self.layerNum = nil
    self.bgLayer = nil
    self.callbackNum = 0
    
    spriteController:removePlist("public/platWar/platWarActionImage2.plist")
    spriteController:removeTexture("public/platWar/platWarActionImage2.pvr.ccz")
end
