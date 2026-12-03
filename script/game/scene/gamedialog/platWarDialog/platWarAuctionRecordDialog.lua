-- 平台战 个人竞拍记录
platWarAuctionRecordDialog = commonDialog:new()

function platWarAuctionRecordDialog:new(list)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    nc.eventList = list
    
    return nc
end

function platWarAuctionRecordDialog:initTableView()
    
    self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width - 40, self.bgLayer:getContentSize().height - 120 - 60))
    self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
    self.panelLineBg:setPosition(self.bgLayer:getContentSize().width / 2, 85)
    
    self.cellWidth = self.bgLayer:getContentSize().width - 50
    self.eventNum = SizeOfTable(self.eventList)
    -- 整理出文字与高度
    self:formatData()
    
    local function callBack3(...)
        return self:eventHandler3(...)
    end
    local hd3 = LuaEventHandler:createHandler(callBack3)
    self.tv = LuaCCTableView:createWithEventHandler(hd3, CCSizeMake(self.cellWidth, G_VisibleSizeHeight - 120-75), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(25, 90))
    self.bgLayer:addChild(self.tv, 2)
    self.tv:setMaxDisToBottomOrTop(50)
    
    local noEventLabel = GetTTFLabel(getlocal("noEventDesc"), G_t4)
    noEventLabel:setAnchorPoint(ccp(0.5, 0.5))
    noEventLabel:setPosition(self.bgLayer:getContentSize().width / 2, G_VisibleSizeHeight / 2)
    self.bgLayer:addChild(noEventLabel, 1)
    if self.eventNum > 0 then
        noEventLabel:setVisible(false)
    end

    local bottomDescLb = GetTTFLabelWrap(getlocal("platWar_auctionBottomDesc"), G_getLS(20, 16), CCSizeMake(G_VisibleSizeWidth - 100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    bottomDescLb:setAnchorPoint(ccp(0.5, 0.5))
    bottomDescLb:setPosition(G_VisibleSizeWidth / 2, 45)
    self.bgLayer:addChild(bottomDescLb)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function platWarAuctionRecordDialog:eventHandler3(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.eventNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight[idx + 1])
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local cellData = self.dataList[idx + 1]
        
        local timeStr = G_getDataTimeStr(cellData.time, true, false)
        local timeLabel = GetTTFLabel(timeStr, G_getLS(20, 18))
        timeLabel:setAnchorPoint(ccp(0, 1))
        timeLabel:setPosition(15, self.cellHeight[idx + 1] - 10)
        cell:addChild(timeLabel)
        
        local textLabel = GetTTFLabelWrap(cellData.text, G_getLS(20, 16), CCSizeMake(self.cellWidth - 30, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        textLabel:setAnchorPoint(ccp(0, 0.5))
        textLabel:setPosition(timeLabel:getPositionX(), (timeLabel:getPositionY() - timeLabel:getContentSize().height) / 2)
        cell:addChild(textLabel)
        
        local lineSp = CCSprite:createWithSpriteFrameName("rewardPanelLine2.png")
        lineSp:setAnchorPoint(ccp(0.5, 0))
        lineSp:setPosition(self.cellWidth / 2, 0)
        cell:addChild(lineSp)
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    elseif fn == "ccScrollEnable" then
    end
end

function platWarAuctionRecordDialog:formatData()
    self.dataList = {}
    self.cellHeight = {}
    for k, v in pairs(self.eventList) do
        local vo = {}
        vo.time = v[1]
        vo.text = getlocal("platWar_auctionRecord"..v[2], {v[3]})
        table.insert(self.dataList, vo)
        local lb = GetTTFLabelWrap(vo.text, G_getLS(20, 16), CCSizeMake(self.cellWidth - 30, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        table.insert(self.cellHeight, math.max(lb:getContentSize().height + 30, 100))
    end
end

function platWarAuctionRecordDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function platWarAuctionRecordDialog:dispose()
    G_displayAllCommonDialog()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end
