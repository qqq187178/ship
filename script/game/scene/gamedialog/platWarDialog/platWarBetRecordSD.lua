
-- 平台战 竞猜记录
platWarBetRecordSD = smallDialog:new()
function platWarBetRecordSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 530
    nc.dialogHeight = 750
    
    return nc
end

function platWarBetRecordSD:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    
    spriteController:removeTexture("public/platWar/platWar_auctionRecord.jpg")
end

function platWarBetRecordSD:init(layerNum, parent, closeCallBack)
    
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
    
    local titleLb = GetTTFLabel(getlocal("platWar_betLog"), G_getLS(22, 16))
    titleLb:setColor(ccc3(183, 247, 255))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp = CCSprite:create("public/platWar/platWar_auctionRecord.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(self.dialogWidth / 2, self.dialogHeight - 50)
    self.bgLayer:addChild(jpgBgSp)
    
    local labelViewPosX = 220
    local labelViewPosY = jpgBgSp:getPositionY() - 160
    G_addLabelView(self.bgLayer, self.layerNum, ccp(labelViewPosX, labelViewPosY),
    CCSizeMake(280, 140), getlocal("platWar_betLogDesc1"), {fontsize = G_getLS(20, 16)})
    
    self.blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth - 4, jpgBgSp:getPositionY() - jpgBgSp:getContentSize().height - 70))
    self.blackBg:setAnchorPoint(ccp(0.5, 1))
    self.blackBg:setPosition(self.dialogWidth / 2, jpgBgSp:getPositionY() - jpgBgSp:getContentSize().height)
    self.bgLayer:addChild(self.blackBg)
    
    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height
    
    local layerTb = {}
    local tabItemTb = {}
    local selectTabIdx = 0
    local function tabClickHandler(tag)
        PlayEffect(audioCfg.mouseClick)
        for k, v in pairs(tabItemTb) do
            if v:getTag() == tag then
                v:setEnabled(false)
                selectTabIdx = tag
                local tabBtnLabel = tolua.cast(v:getChildByTag(31), "CCLabelTTF")
                tabBtnLabel:setColor(G_tabTitleColorSelected)
            else
                v:setEnabled(true)
                local tabBtnLabel = tolua.cast(v:getChildByTag(31), "CCLabelTTF")
                tabBtnLabel:setColor(G_tabTitleColorUnselected)
            end
            for kk, vv in pairs(layerTb) do
                if kk == tag then
                    vv:setPosition(0, 0)
                    vv:setVisible(true)
                else
                    vv:setPosition(-9999, -9999)
                    vv:setVisible(false)
                end
            end
        end
    end
    local tabMenu = CCMenu:create()
    local tabPosX = G_getIconSequencePosx(1, 85, 8, 6)
    local tabBtnPic, tabBtnPicDown = G_getTabPicName(3)
    local betDataList = platWarVoApi:getBetRecordList()
    for k = 1, 6 do
        
        local tabBtnItem = CCMenuItemImage:create(tabBtnPic, tabBtnPicDown, tabBtnPicDown)
        tabBtnItem:setAnchorPoint(CCPointMake(0, 1))
        tabBtnItem:registerScriptTapHandler(tabClickHandler)
        tabBtnItem:setPosition(tabPosX[k], bgHeight - 5)
        local itemScale = 84 / tabBtnItem:getContentSize().width
        tabBtnItem:setScaleX(itemScale)
        tabItemTb[k] = tabBtnItem
        tabMenu:addChild(tabBtnItem)
        tabBtnItem:setTag(k)
        
        local lb = GetTTFLabelWrap(getlocal("platWar_betTabName"..k), G_getLS(20, 16), CCSizeMake(tabBtnItem:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width / 2, tabBtnItem:getContentSize().height / 2))
        lb:setScaleX(1 / itemScale)
        lb:setTag(31)
        tabBtnItem:addChild(lb)
        
        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(bgWidth, bgHeight - 58))
        layer:setAnchorPoint(ccp(0, 0))
        layer:setPosition(-9999, -9999)
        self.blackBg:addChild(layer, 2)
        table.insert(layerTb, layer)
        
        local titleBg = CCSprite:createWithSpriteFrameName("platWar_headerBg.png")
        titleBg:setAnchorPoint(ccp(0.5, 1))
        titleBg:setPosition(bgWidth / 2, layer:getContentSize().height)
        layer:addChild(titleBg)
        
        local hasBetNum, maxBetNum = platWarVoApi:getFlowerBetNumAndRoundMaxNum(k)
        local titleLb = GetTTFLabelWrap(getlocal("platWar_betNum", {maxBetNum}), G_getLS(20, 16), CCSizeMake(titleBg:getContentSize().width - 150, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        titleLb:setPosition(CCPointMake(titleBg:getContentSize().width / 2, titleBg:getContentSize().height / 2))
        titleBg:addChild(titleLb)
        
        local cellWidth = bgWidth - 12
        local cellHeight = 50
        local roundDataList = betDataList[k] or {}
        local cellNum = #roundDataList
        
        local textPosXTb = {100, 250, 350, 450}
        local textWidthTb = {200, 100, 100}
        local headerTextTb = {getlocal("platWar_betRecordTitle1"), getlocal("platWar_betRecordTitle2"), getlocal("platWar_betRecordTitle3")}
        for kk, vv in pairs(headerTextTb) do
            local textLb = GetTTFLabelWrap(vv, G_getLS(20, 16), CCSizeMake(textWidthTb[kk], 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
            textLb:setAnchorPoint(ccp(0.5, 0.5))
            textLb:setPosition(textPosXTb[kk], titleBg:getPositionY() - titleBg:getContentSize().height - 30)
            textLb:setColor(G_littleBtnColor)
            layer:addChild(textLb)
        end
        local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("platWar_line.png", CCRect(0, 0, 14, 1), function()end)
        lineSp:setAnchorPoint(ccp(0.5, 0.5))
        lineSp:setContentSize(CCSizeMake(bgWidth - 12, 3))
        lineSp:setPosition(bgWidth / 2, titleBg:getPositionY() - titleBg:getContentSize().height - 55)
        layer:addChild(lineSp)
        
        if cellNum > 0 then
            
            local function showTvCallBack(handler, fn, idx, cel)
                if fn == "numberOfCellsInTableView" then
                    return cellNum
                elseif fn == "tableCellSizeForIndex" then
                    return CCSizeMake(cellWidth, cellHeight)
                elseif fn == "tableCellAtIndex" then
                    local cell = CCTableViewCell:new()
                    cell:autorelease()
                    
                    local cellIdx = idx + 1
                    local cellData = roundDataList[cellIdx]
                    if cellData then
                        
                        for kk, vv in pairs(cellData) do
                            if kk == 4 then
                                local flagSp = CCSprite:createWithSpriteFrameName("platWar_betFlag"..vv..".png")
                                flagSp:setPosition(textPosXTb[kk], cellHeight / 2)
                                cell:addChild(flagSp)
                            else
                                local str = vv
                                if kk == 1 then
                                    str = vv.name
                                elseif kk == 3 then
                                    str = getlocal("platWar_ratioFont", {vv[1], vv[2]})
                                end
                                local textLb = GetTTFLabelWrap(str, G_getLS(20, 16), CCSizeMake(textWidthTb[kk], 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
                                textLb:setAnchorPoint(ccp(0.5, 0.5))
                                textLb:setPosition(textPosXTb[kk], cellHeight / 2)
                                cell:addChild(textLb)
                            end
                        end
                        
                        local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png", CCRect(9, 0, 2, 2), function()end)
                        lineSp:setContentSize(CCSizeMake(cellWidth - 30, lineSp:getContentSize().height))
                        lineSp:setPosition(cellWidth / 2, 0)
                        cell:addChild(lineSp)
                        
                    end
                    return cell
                elseif fn == "ccTouchBegan" then
                    return true
                elseif fn == "ccTouchMoved" then
                elseif fn == "ccTouchEnded" then
                end
            end
            local hd1 = LuaEventHandler:createHandler(showTvCallBack)
            local listTv = LuaCCTableView:createWithEventHandler(hd1, CCSizeMake(bgWidth, lineSp:getPositionY() - lineSp:getContentSize().height / 2 - 10), nil)
            listTv:setTableViewTouchPriority(-(layerNum - 1) * 20 - 4)
            listTv:setAnchorPoint(ccp(0, 0))
            listTv:setPosition(6, 5)
            listTv:setMaxDisToBottomOrTop(50)
            layer:addChild(listTv)
        else
            local noRecordLb = GetTTFLabelWrap(getlocal("platWar_noRecord"), G_getLS(G_t4, 16), CCSizeMake(bgWidth - 100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
            noRecordLb:setAnchorPoint(ccp(0.5, 0.5))
            noRecordLb:setPosition(bgWidth / 2, bgHeight / 2 - 20)
            layer:addChild(noRecordLb)
        end
    end
    tabMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    tabMenu:setPosition(0, 0)
    self.blackBg:addChild(tabMenu, 1)
    
    tabClickHandler(1)
    
    local bottomDescLb = GetTTFLabelWrap(getlocal("platWar_betLogDesc2"), G_getLS(20, 16), CCSizeMake(self.dialogWidth - 100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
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
