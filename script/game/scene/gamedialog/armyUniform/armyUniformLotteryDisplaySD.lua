-- 将领副官 奖励展示
armyUniformLotteryDisplaySD = smallDialog:new()

function armyUniformLotteryDisplaySD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 540
    nc.dialogHeight = 720
    
    return nc
end

function armyUniformLotteryDisplaySD:init(layerNum, parent, closeCallBack)
    self.layerNum = layerNum
    self.parent = parent
    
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
    
    local function closeHandler()
        self:close()
        if closeCallBack then
            closeCallBack()
        end
    end
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        closeHandler()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setScale(1.1)
    closeBtnItem:setAnchorPoint(CCPointMake(1, 1))
    closeBtnItem:setPosition(ccp(self.dialogWidth - 2, self.dialogHeight + 5))
    
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 6)
    self.closeBtn:setPosition(0, 0)
    dialogBg:addChild(self.closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("ac_tzdh_lotteryView_v3"), G_getLS(24, 20))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)
    titleLb:setColor(ccc3(183, 247, 255))
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    local selectBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    selectBg:setContentSize(CCSizeMake(self.dialogWidth - 4, self.dialogHeight - 125))
    selectBg:ignoreAnchorPointForPosition(false)
    selectBg:setAnchorPoint(ccp(0.5, 1))
    selectBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 105))
    dialogBg:addChild(selectBg)
    
    local tabLayerNum = 4
    local stoneTabIdx = 1
    
    local tvLayerTb = {}
    -- 一行显示5个宝石
    local oneRowNum = 3
    local tvWidth = selectBg:getContentSize().width - 10
    local tvHeight = (selectBg:getContentSize().height - 80) / 2
    local cellHeight = 120
    local iconSclae = 1
    -- 4个layer
    for tabIdx = 1, tabLayerNum do
        
        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(selectBg:getContentSize().width, selectBg:getContentSize().height - 50))
        layer:setAnchorPoint(ccp(0, 0))
        layer:setPosition(-9999, 0)
        layer:setVisible(false)
        selectBg:addChild(layer)
        tvLayerTb[tabIdx] = layer
        
        if tabIdx == stoneTabIdx then
            layer:setPositionX(0)
            layer:setVisible(true)
        end
        
        local rewardTb = armyUniformVoApi:getUniformForBook(5 - tabIdx)
        local showStoneNum = SizeOfTable(rewardTb)
        local iconWidth = (tvWidth - 20) / oneRowNum
        local iconPosXTb = G_getIconSequencePosx(1, iconWidth, iconWidth / 2 + 10, oneRowNum)
         -- 所有宝石的tableview
        local allStoneTv = nil
        -- 显示宝石
        local function showStoneTvCallBack(handler, fn, idx, cel)
            if fn == "numberOfCellsInTableView" then
                return math.ceil(showStoneNum / oneRowNum)
            elseif fn == "tableCellSizeForIndex" then
                return CCSizeMake(tvWidth, cellHeight)
            elseif fn == "tableCellAtIndex" then
                local cell = CCTableViewCell:new()
                cell:autorelease()
                
                for index = 1, oneRowNum do
                    local cellIdx = idx * oneRowNum + index
                    local cellData = rewardTb[cellIdx]
                    if cellData then
                        local function checkTvScroll()
                            if self.bgLayer and allStoneTv:getScrollEnable() == true and allStoneTv:getIsScrolled() == false then
                                return true
                            else
                                return false
                            end
                        end
                        local iconSp, iconBgSp = armyUniformVoApi:getIconSp(cellData, {layerNum = self.layerNum + 1, bg = 1, showType = 0, checkTvScroll = checkTvScroll})
                        if iconSp then
                            iconSp:setAnchorPoint(ccp(0.5, 1))
                            iconSp:setPosition(iconPosXTb[index], cellHeight - 5)
                            iconSp:setTouchPriority(-(layerNum - 1) * 20 - 3)
                            cell:addChild(iconSp)
                            
                            iconBgSp:setScale(iconWidth / iconBgSp:getContentSize().width)
                            iconSp:setScale(iconBgSp:getScale() * 0.95)
                            
                            local nameLb = GetTTFLabelWrap(armyUniformVoApi:getUniformNameStr(cellData), G_getLS(20, 16), CCSizeMake(iconWidth, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                            nameLb:setAnchorPoint(ccp(0.5, 1))
                            nameLb:setPosition(iconSp:getPositionX(), iconSp:getPositionY() - iconSp:getContentSize().height * iconSp:getScale() - 5)
                            cell:addChild(nameLb)
                        end
                    end
                end
                
                return cell
            elseif fn == "ccTouchBegan" then
                return true
            elseif fn == "ccTouchMoved" then
            elseif fn == "ccTouchEnded" then
            end
        end
        local hd1 = LuaEventHandler:createHandler(showStoneTvCallBack)
        allStoneTv = LuaCCTableView:createWithEventHandler(hd1, CCSizeMake(tvWidth, selectBg:getContentSize().height - 14), nil)
        allStoneTv:setTableViewTouchPriority(-(layerNum - 1) * 20 - 4)
        allStoneTv:setAnchorPoint(ccp(0, 0))
        allStoneTv:setPosition(ccp(5, 7))
        allStoneTv:setMaxDisToBottomOrTop(80)
        layer:addChild(allStoneTv, 2)
    end
    
    local stoneTabTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        local tabIdx = tag - 10
        for k, v in pairs(stoneTabTb) do
            if v:getTag() == (tabIdx + 10) then
                v:setEnabled(false)
                stoneTabIdx = tabIdx
                local lb = tolua.cast(v:getChildByTag(31), "CCLabelTTF")
                if lb then
                    lb:setColor(G_textColor)
                end
            else
                v:setEnabled(true)
                local lb = tolua.cast(v:getChildByTag(31), "CCLabelTTF")
                if lb then
                    lb:setColor(G_subTabTitleColorUnselected)
                end
            end
        end
        for k, v in pairs(tvLayerTb) do
            if k == tabIdx then
                v:setPositionX(0)
                v:setVisible(true)
            else
                v:setPositionX(-99999)
                v:setVisible(false)
            end
        end
    end
    
    local tabMenu = CCMenu:create()
    local posXTb = G_getIconSequencePosx(2, (self.dialogWidth - 10) / 4, self.dialogWidth / 2, 4)
    for k = 1, tabLayerNum do
        local tabItem = GetButtonItem8("adj_tab_" .. (6 - k) .. ".png", onClickTab, getlocal("adjutant_colorLv_" .. (6 - k)), G_getLS(22, 16), 31)
        tabItem:setAnchorPoint(ccp(0.5, 0))
        tabItem:setPosition(posXTb[k], self.dialogHeight - 104)
        tabMenu:addChild(tabItem)
        tabItem:setTag(k + 10)
        tabItem:setEnabled(true)
        
        stoneTabTb[k] = tabItem
    end
    tabMenu:setPosition(ccp(0, 0))
    tabMenu:setTouchPriority(-(layerNum - 1) * 20 - 6)
    dialogBg:addChild(tabMenu, 1)
    
    onClickTab(stoneTabIdx + 10)
    
    local forbidSpTop = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    forbidSpTop:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    forbidSpTop:setOpacity(0)
    forbidSpTop:setAnchorPoint(ccp(0.5, 0))
    forbidSpTop:setPosition(G_VisibleSizeWidth / 2, selectBg:getPositionY())
    forbidSpTop:setTouchPriority(-(layerNum - 1) * 20 - 5)
    dialogBg:addChild(forbidSpTop, 1)
    
    local forbidSpBottom = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    forbidSpBottom:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    forbidSpBottom:setOpacity(0)
    forbidSpBottom:setAnchorPoint(ccp(0.5, 1))
    forbidSpBottom:setPosition(G_VisibleSizeWidth / 2, selectBg:getPositionY() - selectBg:getContentSize().height)
    forbidSpBottom:setTouchPriority(-(layerNum - 1) * 20 - 5)
    dialogBg:addChild(forbidSpBottom, 1)
    
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
end

function armyUniformLotteryDisplaySD:dispose()
    
    self.bgLayer = nil
    self = nil
end

