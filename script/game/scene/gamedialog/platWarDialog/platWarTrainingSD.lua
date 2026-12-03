
-- 平台战 战术集训
platWarTrainingSD = smallDialog:new()
function platWarTrainingSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 550
    nc.dialogHeight = 800
    
    return nc
end

function platWarTrainingSD:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    
end

function platWarTrainingSD:init(layerNum, parent, closeCallBack)
    
    self.layerNum = layerNum
    self.parent = parent
    self.closeCallBack = closeCallBack
    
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
        self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self.closeBtn:setPosition(ccp(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("platWar_training"), G_getLS(22, 16))
    titleLb:setColor(ccc3(183, 247, 255))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)

    local function showInfo()
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {" "}
        for k = 1, 3 do
            local params = {}
            if k == 1 then
                table.insert(params, platWarVoApi:getPlatWarCfg("trainLvLimit"))
            elseif k == 2 then
                local tmp = platWarVoApi:getPlatWarCfg("trainCost")
                table.insert(params, tmp[#tmp])
            end
            table.insert(tabStr, getlocal("platWar_exerciseInfo" .. k,params))
            table.insert(tabStr," ")
        end
        tabStr = G_reverseTable(tabStr)
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, G_t5)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local infoItem = GetButtonItem("new_info_btn.png", "new_info_btn_down.png", "new_info_btn_down.png", showInfo, 11, nil, nil)
    infoItem:setAnchorPoint(ccp(0, 0.5))
    infoItem:setPosition(15, self.dialogHeight - 80)
    infoItem:setScale(0.85)
    
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(0, 0)
    infoBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    dialogBg:addChild(infoBtn)
    
    local topDescLb = GetTTFLabelWrap(getlocal("platWar_trainingNum", {platWarVoApi:getTrainingLevelTotal(), platWarVoApi:getPlatWarCfg("trainLvLimit")}), G_getLS(20, 16), CCSizeMake(300, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    topDescLb:setAnchorPoint(ccp(0, 0.5))
    topDescLb:setPosition(infoItem:getPositionX() + infoItem:getContentSize().width + 5, infoItem:getPositionY())
    dialogBg:addChild(topDescLb)
    
    self.leftGemsLb = GetTTFLabel("", G_getLS(22, 18))
    self.leftGemsLb:setAnchorPoint(ccp(1, 0.5))
    self.leftGemsLb:setPosition(self.dialogWidth - topDescLb:getPositionX(), topDescLb:getPositionY())
    dialogBg:addChild(self.leftGemsLb)
    
    self.gemsIconSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    self.gemsIconSp:setAnchorPoint(ccp(1, 0.5))
    self.gemsIconSp:setPosition(self.leftGemsLb:getPositionX() - self.leftGemsLb:getContentSize().width, self.leftGemsLb:getPositionY())
    dialogBg:addChild(self.gemsIconSp)
    
    local function refreshLeftGems()
        if self.bgLayer then
            if self.leftGemsLb then
                self.leftGemsLb:setString(FormatNumber(playerVoApi:getGems()))
                if self.gemsIconSp then
                    self.gemsIconSp:setPosition(self.leftGemsLb:getPositionX() - self.leftGemsLb:getContentSize().width, self.leftGemsLb:getPositionY())
                end
            end
            if topDescLb then
                topDescLb:setString(getlocal("platWar_trainingNum", {platWarVoApi:getTrainingLevelTotal(), platWarVoApi:getPlatWarCfg("trainLvLimit")}))
            end
        end
    end
    refreshLeftGems()
    
    local myOwnLb = GetTTFLabel(getlocal("propOwned", {""}), G_getLS(22, 18))
    myOwnLb:setAnchorPoint(ccp(1, 0.5))
    myOwnLb:setPosition(self.gemsIconSp:getPositionX() - self.gemsIconSp:getContentSize().width, self.leftGemsLb:getPositionY())
    dialogBg:addChild(myOwnLb)
    
    self.blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth - 4, topDescLb:getPositionY() - topDescLb:getContentSize().height / 2 - 15 - 70))
    self.blackBg:setAnchorPoint(ccp(0.5, 1))
    self.blackBg:setPosition(self.dialogWidth / 2, topDescLb:getPositionY() - topDescLb:getContentSize().height - 15)
    self.bgLayer:addChild(self.blackBg)
    
    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height
    
    local cellWidth = bgWidth - 12
    local cellHeight = 180
    local rewardList = platWarVoApi:getPlatWarCfg("trainList")
    local cellNum = #rewardList
    
    local listTv
    local function showTvCallBack(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return cellNum
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            
            local cellIdx = idx + 1
            local cellData = rewardList[cellIdx]
            if cellData then
                
                local backBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("platWar_blueCellBg.png", CCRect(393, 0, 2, 152), function()end)
                backBgSp:setContentSize(CCSizeMake(cellWidth, cellHeight - 8))
                backBgSp:setAnchorPoint(ccp(0.5, 0.5))
                backBgSp:setPosition(bgWidth / 2, cellHeight / 2)
                cell:addChild(backBgSp)
                
                local level = platWarVoApi:getTrainingLevel(cellData.type)
                local isMaxLv = level >= cellData.maxLv and true or false
                local nameStr = getlocal("platWar_trainingName"..cellData.type) .. " "..G_LV()..level
                if isMaxLv == false then
                    nameStr = nameStr.." -> "..G_LV() .. (level + 1)
                end
                local nameLb = GetTTFLabelWrap(nameStr, G_getLS(20, 16), CCSizeMake(cellWidth - 50, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                nameLb:setAnchorPoint(ccp(0, 0.5))
                nameLb:setPosition(25, backBgSp:getContentSize().height - 15)
                backBgSp:addChild(nameLb)
                
                local iconSp = CCSprite:createWithSpriteFrameName(cellData.icon)
                iconSp:setAnchorPoint(ccp(0, 0.5))
                iconSp:setPosition(nameLb:getPositionX()-5, (backBgSp:getContentSize().height - 30) / 2)
                backBgSp:addChild(iconSp)
                
                local nowValue = (cellData.paramType == 2 and cellData.paramPerLv or (cellData.paramPerLv * 100)) * level
                local descStr = getlocal("platWar_trainingDesc"..cellData.type, {nowValue})
                local descLb = GetTTFLabelWrap(descStr, G_getLS(20, 16), CCSizeMake(cellWidth - 260, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                descLb:setAnchorPoint(ccp(0, 1))
                descLb:setPosition(iconSp:getPositionX() + iconSp:getContentSize().width + 8, iconSp:getPositionY() + iconSp:getContentSize().height / 2)
                descLb:setColor(G_subTitleColor)
                backBgSp:addChild(descLb)
                
                if isMaxLv == false then
                    local nextValue = (cellData.paramType == 2 and cellData.paramPerLv or (cellData.paramPerLv * 100)) * (level + 1)
                    local effectStr = getlocal("platWar_trainingEffect", {nowValue, nextValue})
                    local effectLb = GetTTFLabelWrap(effectStr, G_getLS(20, 16), CCSizeMake(descLb:getContentSize().width, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom)
                    effectLb:setAnchorPoint(ccp(0, 0))
                    effectLb:setPosition(descLb:getPositionX(), iconSp:getPositionY() - iconSp:getContentSize().height / 2 + 5)
                    effectLb:setColor(G_PropertyColor18)
                    backBgSp:addChild(effectLb)
                end
                
                local costGems = platWarVoApi:getTrainingCostGems()
                local function trainHandler()
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if isMaxLv == true then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("platWar_trainingPrompt1"), 28)
                        do return end
                    end
                    if platWarVoApi:getTrainingLevelTotal() >= platWarVoApi:getPlatWarCfg("trainLvLimit") then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("platWar_trainingPrompt2"), 28)
                        do return end
                    end
                    if costGems > playerVoApi:getGems() then
                        GemsNotEnoughDialog(nil, nil, costGems - playerVoApi:getGems(), self.layerNum + 2, costGems)
                    else
                        local function confirm()
                            local function requestCallBack(fn, data)
                                local ret, sData = base:checkServerData(data)
                                if ret == true then
                                    playerVoApi:setGems(playerVoApi:getGems() - costGems)
                                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
                                    platWarVoApi:initWarInfoData(sData)
                                    local recordPoint = listTv:getRecordPoint()
                                    listTv:reloadData()
                                    listTv:recoverToRecordPoint(recordPoint)
                                    refreshLeftGems()
                                end
                            end
                            socketHelper:platWarTraining(requestCallBack, cellData.type)
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirm, getlocal("dialog_title_prompt"), getlocal("platWar_trainingPrompt0", {costGems}), nil, self.layerNum + 1)
                    end
                end
                
                local trainItem = GetButtonItem("eliteShip_goldBtn.png", "eliteShip_goldBtnDown.png", "eliteShip_goldBtnDown.png", trainHandler, nil, getlocal("platWar_training"), G_getLS(22, 16))
                trainItem:setAnchorPoint(ccp(0.5, 0.5))
                trainItem:setPosition(backBgSp:getContentSize().width - 75, iconSp:getPositionY())
                
                -- 已满级
                if isMaxLv == true then
                    trainItem:setEnabled(false)
                end
                
                local btnMenu = CCMenu:createWithItem(trainItem)
                btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                btnMenu:setPosition(ccp(0, 0))
                backBgSp:addChild(btnMenu)
                
                if level > 0 then
                    local function resetHandler()
                        if G_checkClickEnable() == false then
                            do return end
                        else
                            base.setWaitTime = G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local function confirm()
                            local function requestCallBack(fn, data)
                                local ret, sData = base:checkServerData(data)
                                if ret == true then
                                    playerVoApi:setGems(playerVoApi:getGems() - platWarVoApi:getPlatWarCfg("resetCost"))
                                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
                                    platWarVoApi:initWarInfoData(sData)
                                    local recordPoint = listTv:getRecordPoint()
                                    listTv:reloadData()
                                    listTv:recoverToRecordPoint(recordPoint)
                                    refreshLeftGems()
                                end
                            end
                            socketHelper:platWarTrainingReset(requestCallBack, cellData.type)
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirm, getlocal("dialog_title_prompt"), getlocal("platWar_trainingPrompt", {platWarVoApi:getPlatWarCfg("resetCost")}), nil, self.layerNum + 1)
                    end
                    
                    trainItem:setPositionY(backBgSp:getContentSize().height - 60)
                    
                    local resetItem = GetButtonItem("dailyTask3_btn.png", "dailyTask3_btnDown.png", "dailyTask3_btnDown.png", resetHandler, nil, getlocal("dailyTaskReset"), G_getLS(22, 16))
                    resetItem:setAnchorPoint(ccp(0.5, 0.5))
                    resetItem:setPosition(trainItem:getPositionX(), trainItem:getPositionY() - trainItem:getContentSize().height - 30)
                    btnMenu:addChild(resetItem)
                    
                    local resetPriceSp = CCSprite:createWithSpriteFrameName("IconGold.png")
                    resetPriceSp:setAnchorPoint(ccp(1, 0))
                    resetPriceSp:setPosition(resetItem:getContentSize().width / 2 - 10, resetItem:getContentSize().height)
                    resetItem:addChild(resetPriceSp)
                    
                    local resetPriceLb = GetTTFLabel(platWarVoApi:getPlatWarCfg("resetCost"), G_getLS(G_t5, 16))
                    resetPriceLb:setAnchorPoint(ccp(0, 0.5))
                    resetPriceLb:setPosition(resetPriceSp:getPositionX() + 5, resetPriceSp:getPositionY()+resetPriceSp:getContentSize().height/2)
                    resetItem:addChild(resetPriceLb)
                end
                
                local trainPriceSp = CCSprite:createWithSpriteFrameName("IconGold.png")
                trainPriceSp:setAnchorPoint(ccp(1, 0))
                trainPriceSp:setPosition(trainItem:getContentSize().width / 2 - 10, trainItem:getContentSize().height)
                trainItem:addChild(trainPriceSp)
                
                local trainPriceLb = GetTTFLabel(costGems, G_getLS(G_t5, 16))
                trainPriceLb:setAnchorPoint(ccp(0, 0.5))
                trainPriceLb:setPosition(trainPriceSp:getPositionX() + 5, trainPriceSp:getPositionY()+trainPriceSp:getContentSize().height/2)
                trainItem:addChild(trainPriceLb)
            end
            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd1 = LuaEventHandler:createHandler(showTvCallBack)
    listTv = LuaCCTableView:createWithEventHandler(hd1, CCSizeMake(bgWidth, bgHeight - 10), nil)
    listTv:setTableViewTouchPriority(-(layerNum - 1) * 20 - 4)
    listTv:setAnchorPoint(ccp(0, 0))
    listTv:setPosition(0, 5)
    listTv:setMaxDisToBottomOrTop(50)
    self.blackBg:addChild(listTv)
    
    G_addTouchForbidForSD(self.bgLayer, self.blackBg:getPositionY(), self.blackBg:getPositionY() - self.blackBg:getContentSize().height, -(self.layerNum - 1) * 20 - 5, close)
    
    local bottomDescLb = GetTTFLabelWrap(getlocal("platWar_trainingBottomDesc"), G_getLS(20, 16), CCSizeMake(self.dialogWidth - 100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    bottomDescLb:setAnchorPoint(ccp(0.5, 0.5))
    bottomDescLb:setPosition(self.dialogWidth / 2, 35)
    bottomDescLb:setColor(G_subTitleColor)
    dialogBg:addChild(bottomDescLb)
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
end
