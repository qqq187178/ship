-- 军装 套装信息
armyUniformBagDialogTab4 = {}

function armyUniformBagDialogTab4:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.selectSuitId = 1
    
    spriteController:addPlist("public/acTthq/acTthqImage.plist")
    spriteController:addTexture("public/acTthq/acTthqImage.pvr.ccz")
    return nc
end

function armyUniformBagDialogTab4:dispose()
    
    eventDispatcher:removeEventListener("armyUniform.bag.refresh", self.refreshListener)
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil
    
    spriteController:removePlist("public/acTthq/acTthqImage.plist")
    spriteController:removeTexture("public/acTthq/acTthqImage.pvr.ccz")
    
    spriteController:removeTexture("public/allianceDomain/aD_contentBg.jpg")
end

function armyUniformBagDialogTab4:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initContent()
    
    local function refreshListener(event, data)
        if self.bgLayer ~= nil then
            self:refreshTv()
        end
    end
    self.refreshListener = refreshListener
    eventDispatcher:addEventListener("armyUniform.bag.refresh", refreshListener)
    
    return self.bgLayer
end

function armyUniformBagDialogTab4:refreshTv()
    self.dataList = armyUniformVoApi:getUniformByClass({0, 0, 0, self.selectSuitId})
    self.tvNum = #self.dataList
    if self.hasNumLb then
        self.hasNumLb:setString(getlocal("youhua_useHase", {self.tvNum}))
    end
    self.tvNum = math.ceil(self.tvNum / self.oneRowNum)
    if self.bgLayer and self.tv then
        -- local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        -- self.tv:recoverToRecordPoint(recordPoint)
    end
end

function armyUniformBagDialogTab4:refreshSuitInfo()
    
    local infoBgWidth = G_VisibleSizeWidth - 30
    local numLbWidth = 100
    local fontWidth = infoBgWidth - 40 - numLbWidth
    self.infoHeight = armyUniformVoApi:getSuitInfoStrHeight(self.selectSuitId, fontWidth)
    
    if self.suitInfoBg == nil then
        
        self.suitInfoBg = LuaCCScale9Sprite:createWithSpriteFrameName("acTthq_highCell.png", CCRect(178, 66, 2, 2), function()end)
        self.suitInfoBg:setContentSize(CCSize(infoBgWidth, 300))
        self.suitInfoBg:setAnchorPoint(ccp(0.5, 1))
        self.suitInfoBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 250)
        self.bgLayer:addChild(self.suitInfoBg)
        
        local bgWidth = self.suitInfoBg:getContentSize().width
        local bgHeight = self.suitInfoBg:getContentSize().height
        
        self.suitTitleLb = GetTTFLabelWrap(armyUniformVoApi:getSuitName(self.selectSuitId), G_getLS(20, 16), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        self.suitTitleLb:setAnchorPoint(ccp(0.5, 0.5))
        self.suitTitleLb:setPosition(self.suitInfoBg:getContentSize().width / 2, self.suitInfoBg:getContentSize().height - 16)
        self.suitInfoBg:addChild(self.suitTitleLb)
        
        -- 显示部队列表
        local function showTvCallBack(handler, fn, idx, cel)
            if fn == "numberOfCellsInTableView" then
                return 1
            elseif fn == "tableCellSizeForIndex" then
                return CCSizeMake(bgWidth, self.infoHeight)
            elseif fn == "tableCellAtIndex" then
                local cell = CCTableViewCell:new()
                cell:autorelease()
                
                local startPosY = self.infoHeight - 10
                local suitCfg = armyUniformVoApi:getSuitCfg(self.selectSuitId)
                for num, numCfg in pairs(suitCfg) do
                    local startPosX = 20
                    local colorNum = #numCfg
                    for color, colorCfg in pairs(numCfg) do
                        local quality = colorCfg.needQuality
                        local nameStr, valueStr = armyUniformVoApi:getSuitAtt(self.selectSuitId, num, quality, true, true)
                        if quality == 1 or (quality==3 and num == 4 and armyUniformTechVoApi:checkSwitchOpen() == true) then -- num == 4是7件套效果
                            
                            local numLb = GetTTFLabelWrap(armyUniformVoApi:getSuitNeedStr(num) .. getlocal("armyUniform_maohao"), G_getLS(20, 16), CCSizeMake(numLbWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                            numLb:setAnchorPoint(ccp(0, 1))
                            numLb:setPosition(startPosX, startPosY)
                            cell:addChild(numLb)
                            
                            startPosX = startPosX + numLb:getContentSize().width
                            
                            local nameLb = GetTTFLabelWrap(nameStr, G_getLS(20, 16), CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                            nameLb:setAnchorPoint(ccp(0, 1))
                            nameLb:setPosition(startPosX, startPosY)
                            cell:addChild(nameLb)
                            
                            startPosY = startPosY - nameLb:getContentSize().height - 5 - 12
                        end

                        if num == 4 and armyUniformTechVoApi:checkSwitchOpen() == false then
                            valueStr = ""
                        end

                        local valueLb = GetTTFLabel(valueStr, G_getLS(20, 16))
                        valueLb:setAnchorPoint(ccp(0, 0.5))
                        valueLb:setPosition(startPosX, startPosY)
                        valueLb:setColor(G_AccessoryColorTb[quality])
                        cell:addChild(valueLb)
                        
                        startPosX = startPosX + valueLb:getContentSize().width + 1
                        
                        if color < colorNum then
                            local symbolStr = getlocal("activity_fqdzz_num", {"", ""})
                            if num == 4 and armyUniformTechVoApi:checkSwitchOpen() == false then
                                symbolStr = ""
                            end

                            local symbolLb = GetTTFLabel(symbolStr, G_getLS(20, 16))
                            symbolLb:setAnchorPoint(ccp(0, 0.5))
                            symbolLb:setPosition(startPosX, startPosY)
                            cell:addChild(symbolLb)
                            
                            startPosX = startPosX + symbolLb:getContentSize().width + 1
                        else
                            startPosY = startPosY - valueLb:getContentSize().height / 2 - 10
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
        local hd1 = LuaEventHandler:createHandler(showTvCallBack)
        self.infoTv = LuaCCTableView:createWithEventHandler(hd1, CCSizeMake(bgWidth, self.suitInfoBg:getContentSize().height - 55), nil)
        self.infoTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
        self.infoTv:setAnchorPoint(ccp(0, 0))
        self.infoTv:setPosition(ccp(0, 20))
        self.infoTv:setMaxDisToBottomOrTop(50)
        self.suitInfoBg:addChild(self.infoTv)
    else
        if self.bgLayer then
            if self.suitTitleLb then
                self.suitTitleLb:setString(armyUniformVoApi:getSuitName(self.selectSuitId))
            end
            if self.infoTv then
                self.infoTv:reloadData()
            end
        end
    end
    
end

function armyUniformBagDialogTab4:initContent()
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.contentBg:setContentSize(CCSize(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0, 0))
    self.contentBg:setPosition(0, 0)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)
    
    self.suitList = armyUniformVoApi:getSuitCfg()
    local btnPosXTb = G_getIconSequencePosx(2, (G_VisibleSizeWidth - 30) / #self.suitList, G_VisibleSizeWidth / 2, #self.suitList)
    local suitMenu = CCMenu:create()
    local function clickSuitHandler(tag)
        if self.selectSuitId ~= (tag - 100) then
            local suitItem = tolua.cast(suitMenu:getChildByTag(100 + self.selectSuitId), "CCMenuItemSprite")
            suitItem:setEnabled(true)
            suitItem = tolua.cast(suitMenu:getChildByTag(tag), "CCMenuItemSprite")
            suitItem:setEnabled(false)
            self.selectSuitId = tag - 100
            self:refreshSuitInfo()
            self:refreshTv()
        end
    end
    -- 套装按钮
    for k, v in pairs(self.suitList) do
        local suitItem = GetButtonItem9("aum_suitTabBg1.png", "aum_suitTabBg2.png", "aum_suitIcon_"..k..".png", clickSuitHandler)
        suitItem:setAnchorPoint(ccp(0.5, 1))
        suitItem:setPosition(btnPosXTb[k], G_VisibleSizeHeight - 150)
        suitMenu:addChild(suitItem)
        suitItem:setTag(100 + k)
        if self.selectSuitId == k then
            suitItem:setEnabled(false)
        end
    end
    suitMenu:setPosition(0, 0)
    suitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.contentBg:addChild(suitMenu)
    
    self:refreshSuitInfo()
    
    local lineSp = CCSprite:createWithSpriteFrameName("aD_line2.png")
    lineSp:setAnchorPoint(ccp(0.5, 1))
    lineSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 580)
    self.contentBg:addChild(lineSp, 3)
    
    -- 当前数量
    self.hasNumLb = GetTTFLabelWrap("", G_getLS(20, 16), CCSizeMake(250, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    self.hasNumLb:setAnchorPoint(ccp(0.5, 0.5))
    self.hasNumLb:setPosition(lineSp:getPositionX(), lineSp:getPositionY() + 18)
    self.contentBg:addChild(self.hasNumLb)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5, 0))
    topBg:setPosition(G_VisibleSizeWidth / 2, 0)
    self.contentBg:addChild(topBg, 1)
    
    self.cellWidth = self.contentBg:getContentSize().width
    self.cellHeight = 156
    self.oneRowNum = 3
    self.iconWidth = (self.cellWidth - 30) / self.oneRowNum
    self.posXTb = G_getIconSequencePosx(1, self.iconWidth, 15, self.oneRowNum)
    
    self:refreshTv()
    
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, lineSp:getPositionY() - lineSp:getContentSize().height - 5 - 25), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setPosition(0, 25)
    self.tv:setMaxDisToBottomOrTop(50)
    self.contentBg:addChild(self.tv, 2)
    
    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(self.contentBg:getContentSize().width / 2, lineSp:getPositionY() - lineSp:getContentSize().height - 5)
    topForbidSp:setVisible(false)
    self.contentBg:addChild(topForbidSp)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function armyUniformBagDialogTab4:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local function checkTvScroll()
            if self.bgLayer and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        for k = 1, self.oneRowNum do
            local cellIdx = idx * self.oneRowNum + k
            local cellData = self.dataList[cellIdx]
            if cellData then
                local iconSp = armyUniformVoApi:getIconSp(cellData, {layerNum = self.layerNum + 1, parent = self, bg = 1, showType = 1, checkTvScroll = checkTvScroll})
                iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                iconSp:setAnchorPoint(ccp(0.5, 1))
                iconSp:setPosition(self.posXTb[k] + self.iconWidth / 2, self.cellHeight - 3)
                cell:addChild(iconSp)
                
                local nameLb = GetTTFLabelWrap(armyUniformVoApi:getUniformNameStr(cellData), G_getLS(20, 16), CCSizeMake(self.iconWidth, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0.5, 1))
                nameLb:setPosition(iconSp:getPositionX(), iconSp:getPositionY() - iconSp:getContentSize().height - 10)
                cell:addChild(nameLb)
            end
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end
