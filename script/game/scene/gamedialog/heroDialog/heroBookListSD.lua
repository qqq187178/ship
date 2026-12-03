-- 将领图鉴
heroBookListSD = smallDialog:new()

function heroBookListSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 540
    nc.dialogHeight = 630
    
    return nc
end

function heroBookListSD:init(layerNum, parent)
    self.layerNum = layerNum
    self.parent = parent
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 2, 1), function()end)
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
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png", "newUI_closeBtn.png", "newUI_closeBtn.png", close, nil, nil, nil)
    closeBtnItem:setScale(1.1)
    closeBtnItem:setAnchorPoint(CCPointMake(1, 1))
    closeBtnItem:setPosition(ccp(self.dialogWidth - 12, self.dialogHeight-8))
    
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 6)
    self.closeBtn:setPosition(0, 0)
    dialogBg:addChild(self.closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("hero_book_name"), G_getLS(24, 20))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    -- dialogBg:addChild(titleLb)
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
    
    local tabLayerNum = 2
    local stoneTabIdx = 1
    
    local tvLayerTb = {}
    -- 一行显示5个宝石
    local oneRowNum = 3
    local tvWidth = selectBg:getContentSize().width - 10
    local tvHeight = (selectBg:getContentSize().height - 80) / 2
    local cellHeight = 160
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
        
        local heroQuality = 3 - tabIdx
        local heroListTb = heroVoApi:getHeroListByQuality(heroQuality)
        local showStoneNum = SizeOfTable(heroListTb)
        local iconWidth = (tvWidth - 20) / oneRowNum
        local iconPosXTb = G_getIconSequencePosx(1, iconWidth, iconWidth / 2 + 5, oneRowNum)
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
                    local heroKey = heroListTb[cellIdx]
                    if heroKey then
                        local function showHeroInfo()
                            if self.bgLayer and allStoneTv:getScrollEnable() == true and allStoneTv:getIsScrolled() == false then
                                -- 生成将领最高属性
                                local heroVo = heroVoApi:getHeroVoForBest(heroKey)
                                heroVoApi:showHeroDetailsDialog(self.layerNum + 1, nil, heroVo, true)
                            end
                        end

                        local bgSp = LuaCCSprite:createWithSpriteFrameName("hero_book_bg"..heroQuality..".png",showHeroInfo)
                        bgSp:setPosition(iconPosXTb[index], cellHeight / 2)
                        bgSp:setScale(1.2)
                        bgSp:setTouchPriority(-(layerNum - 1) * 20 - 3)
                        cell:addChild(bgSp, 1)
                        
                        local mIcon = heroVoApi:getHeroIcon(heroKey, heroVoApi:getHeroMaxProduct(), nil, showHeroInfo, nil, nil, nil, {showAjt = false})
                        mIcon:setAnchorPoint(ccp(0.5, 1))
                        mIcon:setPosition(bgSp:getPositionX(), bgSp:getPositionY() + bgSp:getContentSize().height*bgSp:getScale()/2-12)
                        cell:addChild(mIcon, 2)
                        mIcon:setScale(0.55)
                        
                        if heroVoApi:isExistHero({hid = heroKey}) == true then
                            local ownSp = CCSprite:createWithSpriteFrameName("hero_own_flag.png")
                            ownSp:setAnchorPoint(ccp(0, 1))
                            ownSp:setPosition( bgSp:getPositionX() - bgSp:getContentSize().width * bgSp:getScale() / 2 + 2, cellHeight - 7)
                            cell:addChild(ownSp, 3)
                        end

                        local heroNameLb = GetTTFLabelWrap(heroVoApi:getHeroName(heroKey),G_getLS(20,16),CCSizeMake(bgSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        heroNameLb:setAnchorPoint(ccp(0.5, 0.5))
                        heroNameLb:setPosition(bgSp:getPositionX(), bgSp:getPositionY() - bgSp:getContentSize().height*bgSp:getScale()/2 + 23)
                        cell:addChild(heroNameLb, 3)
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
        local tabItem = GetButtonItem8("adj_tab_" .. (k == 1 and 5 or 3) .. ".png", onClickTab, getlocal("hero_quality_tab" .. (3 - k)), G_getLS(22, 16), 31)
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

function heroBookListSD:dispose()
    
    self.bgLayer = nil
    self = nil
end

