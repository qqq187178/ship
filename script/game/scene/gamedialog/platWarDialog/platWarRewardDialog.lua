-- 平台战 国内最强奖励展示
platWarRewardDialog = commonDialog:new()

function platWarRewardDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function platWarRewardDialog:dispose()
    
    G_displayAllCommonDialog()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil

    spriteController:removeTexture("public/platWar/platWar_rewardBg.jpg")
end

function platWarRewardDialog:initTableView()
    
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    
    self.panelLineBg:setVisible(false)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp = CCSprite:create("public/platWar/platWar_rewardBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 85)
    self.bgLayer:addChild(jpgBgSp)
    
    local symbolSp = CCSprite:createWithSpriteFrameName("platWar_bigIcon.png")
    symbolSp:setAnchorPoint(ccp(0, 1))
    symbolSp:setPosition(15, jpgBgSp:getPositionY())
    self.bgLayer:addChild(symbolSp)
    
    local titleBg = CCSprite:createWithSpriteFrameName("platWar_rewardTitleBg.png")
    titleBg:setAnchorPoint(ccp(0, 0.5))
    titleBg:setPosition(symbolSp:getPositionX() + symbolSp:getContentSize().width + 15, symbolSp:getPositionY() - symbolSp:getContentSize().height / 2)
    self.bgLayer:addChild(titleBg)
    
    local titleLb = GetTTFLabelWrap(getlocal("platWar_rewardTopDesc"), G_getLS(22, 18), CCSizeMake(titleBg:getContentSize().width - 50, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(getCenterPoint(titleBg))
    titleLb:setColor(G_PropertyColor23)
    titleBg:addChild(titleLb)
    
    local tvContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    tvContentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, jpgBgSp:getPositionY() - 115 - 25))
    tvContentBg:setAnchorPoint(ccp(0.5, 1))
    tvContentBg:setPosition(G_VisibleSizeWidth / 2, jpgBgSp:getPositionY() - 115)
    tvContentBg:setOpacity(0)
    self.bgLayer:addChild(tvContentBg)
    
    self.cellWidth = tvContentBg:getContentSize().width - 20
    self.cellHeight = 159
    self.rewardList = platWarVoApi:getPlatWarCfg("rankReward")
    self.tvNum = SizeOfTable(self.rewardList)
    
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, tvContentBg:getContentSize().height - 10), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setPosition(ccp(10, 5))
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

function platWarRewardDialog:getRankStr(cfg)
    return getlocal("ac_xrqd_lab7", {cfg.rank[1]})
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function platWarRewardDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("platWar_rewardCell.png", CCRect(10, 0, 10, 151), function()end)
        backSprie:setContentSize(CCSizeMake(self.cellWidth, self.cellHeight - 8))
        backSprie:setAnchorPoint(ccp(0.5, 0.5))
        backSprie:setPosition(self.cellWidth / 2, self.cellHeight / 2)
        cell:addChild(backSprie)
        
        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height
        
        local cellIdx = idx + 1
        local cellData = self.rewardList[cellIdx]
        
        local rankBgSp = CCSprite:createWithSpriteFrameName("invader_rank_bg" .. (cellIdx < 4 and cellIdx or 4) .. ".png")
        rankBgSp:setAnchorPoint(ccp(0, 1))
        rankBgSp:setPosition(0, bgHeight)
        backSprie:addChild(rankBgSp)
        
        if cellIdx < 4 then
            local rankSp = CCSprite:createWithSpriteFrameName("top"..cellIdx..".png")
            rankSp:setPosition(25, rankBgSp:getContentSize().height - 17)
            rankSp:setScale(0.75)
            rankBgSp:addChild(rankSp)
            
            local indexLb = GetTTFLabelWrap(getlocal("platWar_rewardRank"..cellIdx), G_getLS(G_t5, 16), CCSizeMake(rankBgSp:getContentSize().width - 90, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
            indexLb:setAnchorPoint(ccp(0, 0.5))
            indexLb:setPosition(rankSp:getPositionX() + rankSp:getContentSize().width / 2 + 5, rankSp:getPositionY())
            rankBgSp:addChild(indexLb)
        else
            local rankLb = GetTTFLabelWrap(self:getRankStr(cellData), G_getLS(G_t5, 16), CCSizeMake(rankBgSp:getContentSize().width - 40, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
            rankLb:setAnchorPoint(ccp(0, 0.5))
            rankLb:setPosition(25, rankBgSp:getContentSize().height - 20)
            rankBgSp:addChild(rankLb)
        end
        
        local rewardTb = FormatItem(cellData.reward, nil, true)
        local rewardNum = SizeOfTable(rewardTb)
        local posXTb = G_getIconSequencePosx(1, 120, 40, rewardNum)
        
        local function checkTv()
            if self.tv and self.tv:getIsScrolled() == false then
                return true
            else
                return false
            end
        end
        
        for k, v in pairs(rewardTb) do
            local iconSp = G_getItemIcon(v, 95, true, self.layerNum + 1, checkTv, nil, nil, nil, nil, true, 100, 18, true, true)
            iconSp:setAnchorPoint(ccp(0, 0.5))
            iconSp:setPosition(posXTb[k], (self.cellHeight - rankBgSp:getContentSize().height)/2 - 3)
            iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
            backSprie:addChild(iconSp)
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function platWarRewardDialog:showCompleted()
    G_hideAllCommonDialog(self)
end
